#!/usr/bin/env python3
"""Build the bundled road-limit asset for one city from a Geofabrik extract.

The delivery app reads the road's own speed limit to decide when a nudge is
worth showing. No paid service, no key, no per-position call: the limits are
extracted once, at build time, and shipped inside the app.

Reproduce the Alexandria asset from scratch:

    curl -O https://download.geofabrik.de/africa/egypt-latest.pbf
    pip install osmium
    python3 tool/road_limits/build_road_limits.py \
        --pbf egypt-latest.pbf \
        --city alexandria \
        --bbox 30.85,29.55,31.32,30.15 \
        --out assets/road_limits/alexandria.json

What goes in: every car road that carries a signed `maxspeed` tag, plus the
motorway and trunk roads that do not (so the class default applies to them
instead of the city default). Local streets without a tag are left out on
purpose: they resolve to the same 60 km/h default and would only add megabytes.
Ramps (*_link) go in only when tagged: their geometry hugs the parent road and
an untagged ramp would otherwise inherit 100 km/h.

Measured on the 2026-12-12 extract: Alexandria has 15,608 km of car road and
only 380 km carry a maxspeed tag (2.4%), but that tagged part is 80% of the
motorway and 44% of the trunk road. The tags present are exactly the Egyptian
law numbers (60/70/80/90/100/120), which is what makes a class default
defensible where the tag is missing.
"""

from __future__ import annotations

import argparse
import json
import math
import sys

try:
    import osmium
except ImportError:  # pragma: no cover - build-time helper
    sys.exit("needs pyosmium: pip install osmium")

# Highway classes a delivery car actually drives on.
CAR_CLASSES = {
    "motorway", "motorway_link",
    "trunk", "trunk_link",
    "primary", "primary_link",
    "secondary", "secondary_link",
    "tertiary", "tertiary_link",
    "residential", "unclassified", "service", "living_street",
}

# Classes kept in the asset even without a signed limit, so the class default
# can beat the city default on the fast roads.
ALWAYS_KEEP = {"motorway", "trunk"}

# Egyptian law, private car (Traffic Law 66/1973, MOI page "السرعة على الطرق
# المختلفة"): 60 inside cities, 90 on inter-governorate main roads, 100 on
# desert roads (120 on the three named 120 routes). Class defaults below sit
# under those numbers so a missing tag never invents a higher limit.
CLASS_DEFAULTS = {
    "motorway": 100,
    "motorway_link": 100,
    "trunk": 90,
    "trunk_link": 90,
    "primary": 60,
    "primary_link": 60,
    "secondary": 60,
    "secondary_link": 60,
    "tertiary": 60,
    "tertiary_link": 60,
    "residential": 60,
    "unclassified": 60,
    "service": 40,
    "living_street": 30,
}
CITY_DEFAULT = 60

EARTH_R = 6371000.0


def _meters(lat1, lng1, lat2, lng2):
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = p2 - p1
    dl = math.radians(lng2 - lng1)
    h = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_R * math.asin(math.sqrt(h))


def _numeric_limit(raw):
    """OSM maxspeed values we trust: a bare number. 'signals', 'EG:urban',
    '50 mph' and friends are skipped rather than guessed at."""
    if raw is None:
        return None
    try:
        value = float(str(raw).strip())
    except ValueError:
        return None
    if not (0 < value <= 200):
        return None
    return int(round(value))


class _Collector(osmium.SimpleHandler):
    def __init__(self, bbox):
        super().__init__()
        self.south, self.west, self.north, self.east = bbox
        self.ways = []
        self.dropped_no_limit = 0
        self.km = 0.0
        self.tagged_km = 0.0

    def way(self, w):
        tags = w.tags
        highway = tags.get("highway")
        if highway not in CAR_CLASSES:
            return
        nodes = w.nodes
        if len(nodes) < 2:
            return
        try:
            lat0 = nodes[0].location.lat
            lng0 = nodes[0].location.lon
        except osmium.InvalidLocationError:
            return
        if not (self.south <= lat0 <= self.north and self.west <= lng0 <= self.east):
            return

        points = []
        length = 0.0
        previous = None
        for node in nodes:
            try:
                loc = node.location
            except osmium.InvalidLocationError:
                return
            if loc.lat == 0 and loc.lon == 0:
                continue
            if previous is not None:
                length += _meters(previous[0], previous[1], loc.lat, loc.lon)
            previous = (loc.lat, loc.lon)
            points.append([round(loc.lat, 5), round(loc.lon, 5)])
        if len(points) < 2:
            return

        limit = _numeric_limit(tags.get("maxspeed"))
        if limit is None and highway not in ALWAYS_KEEP:
            self.dropped_no_limit += 1
            return

        entry = {"c": highway, "p": points}
        if limit is not None:
            entry["l"] = limit
            self.tagged_km += length / 1000.0
        self.km += length / 1000.0
        self.ways.append(entry)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pbf", required=True)
    parser.add_argument("--city", required=True)
    parser.add_argument("--bbox", required=True, help="south,west,north,east")
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    bbox = tuple(float(part) for part in args.bbox.split(","))
    if len(bbox) != 4:
        sys.exit("--bbox wants south,west,north,east")

    collector = _Collector(bbox)
    collector.apply_file(args.pbf, locations=True, idx="flex_mem")

    import osmium as _osmium  # header needs a reader

    header = _osmium.io.Reader(args.pbf).header()
    source_ts = header.get("osmosis_replication_timestamp") or ""

    payload = {
        "city": args.city,
        "source": "Geofabrik " + args.pbf.rsplit("/", 1)[-1],
        "source_timestamp": str(source_ts),
        "bbox": list(bbox),
        "city_default_kmh": CITY_DEFAULT,
        "class_defaults": CLASS_DEFAULTS,
        "ways": collector.ways,
    }

    text = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
    with open(args.out, "w", encoding="utf-8") as handle:
        handle.write(text)

    points = sum(len(w["p"]) for w in collector.ways)
    tagged = sum(1 for w in collector.ways if "l" in w)
    print(
        f"{args.city}: {len(collector.ways)} ways ({tagged} with a signed limit), "
        f"{collector.km:.0f} km kept, {points} points, {len(text) / 1024:.0f} KB "
        f"-> {args.out}"
    )
    print(
        f"  left out {collector.dropped_no_limit} untagged local ways "
        f"(they resolve to the {CITY_DEFAULT} km/h city default)"
    )


if __name__ == "__main__":
    main()
