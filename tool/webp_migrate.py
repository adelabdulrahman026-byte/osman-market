#!/usr/bin/env python3
"""Turn the images already in a Supabase storage bucket into WebP, in place.

Every object keeps its own path, so every link that works today keeps working:
the bytes behind the link change, the URL does not. Images that are already
WebP are skipped, and anything that cannot be decoded is left exactly as it is.

    SUPABASE_URL=... SUPABASE_SERVICE_KEY=... python3 tool/webp_migrate.py \
        --bucket product-images --prefix products/ --max-width 1200 --limit 50

Run it without --limit to do the whole prefix; it is safe to run again, since
converted files are skipped the second time.
"""
import argparse
import io
import json
import os
import sys
import time
import urllib.parse
import urllib.request

from PIL import Image


def api(url, key, path, body=None, method='POST'):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(
        url.rstrip('/') + path,
        data=data,
        headers={
            'apikey': key,
            'Authorization': 'Bearer ' + key,
            'Content-Type': 'application/json',
        },
        method=method,
    )
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()


def list_objects(url, key, bucket, prefix, limit=1000, offset=0):
    body = {'prefix': prefix, 'limit': limit, 'offset': offset,
            'sortBy': {'column': 'name', 'order': 'asc'}}
    for attempt in range(5):
        try:
            return json.loads(api(url, key, f'/storage/v1/object/list/{bucket}', body))
        except Exception as error:  # noqa: BLE001
            wait = 2 + attempt * 3
            print(f'  listing failed ({error}), retrying in {wait}s')
            time.sleep(wait)
    raise SystemExit('storage listing keeps failing; stopping')


def fetch(url, key, bucket, name):
    public = f"{url.rstrip('/')}/storage/v1/object/public/{bucket}/{urllib.parse.quote(name)}"
    req = urllib.request.Request(public, headers={'apikey': key,
                                                 'Authorization': 'Bearer ' + key})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read(), r.headers.get('Content-Type', '')


def upload(url, key, bucket, name, data):
    req = urllib.request.Request(
        f"{url.rstrip('/')}/storage/v1/object/{bucket}/{urllib.parse.quote(name)}",
        data=data,
        headers={'apikey': key, 'Authorization': 'Bearer ' + key,
                 'Content-Type': 'image/webp', 'x-upsert': 'true'},
        method='POST',
    )
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.status


def to_webp(raw, max_width):
    image = Image.open(io.BytesIO(raw))
    image.load()
    had_alpha = image.mode in ('RGBA', 'LA') or (
        image.mode == 'P' and 'transparency' in image.info)
    if had_alpha:
        image = image.convert('RGBA')
    else:
        image = image.convert('RGB')
    if max(image.size) > max_width:
        image.thumbnail((max_width, max_width), Image.LANCZOS)
    out = io.BytesIO()
    image.save(out, 'WEBP', quality=88, method=4)
    return out.getvalue()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--bucket', required=True)
    ap.add_argument('--prefix', default='')
    ap.add_argument('--max-width', type=int, default=1200)
    ap.add_argument('--limit', type=int, default=0, help='0 = everything')
    ap.add_argument('--offset', type=int, default=0,
                    help='skip this many objects first, so a long run can be '
                         'done in batches without re-walking what is done')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    url = os.environ.get('SUPABASE_URL')
    key = os.environ.get('SUPABASE_SERVICE_KEY')
    if not url or not key:
        sys.exit('SUPABASE_URL and SUPABASE_SERVICE_KEY must be set')

    done = skipped = failed = 0
    before = after = 0
    offset = args.offset
    while True:
        rows = [r for r in list_objects(url, key, args.bucket, args.prefix, 100, offset)
                if r.get('id')]
        if not rows:
            break
        for row in rows:
            # The list returns names relative to the prefix it was asked for.
            name = args.prefix + row['name']
            if args.limit and done + skipped >= args.limit:
                print(f'stopping at the limit: {done} converted, {skipped} skipped, '
                      f'{failed} failed, {before} -> {after} bytes')
                return
            try:
                raw, _ = fetch(url, key, args.bucket, name)
            except Exception as error:  # noqa: BLE001
                failed += 1
                print(f'  {name}: download failed ({error})')
                time.sleep(1)
                continue
            if raw[:4] == b'RIFF' and raw[8:12] == b'WEBP':
                skipped += 1
                continue
            try:
                out = to_webp(raw, args.max_width)
            except Exception as error:  # noqa: BLE001
                failed += 1
                print(f'  {name}: not an image we can convert ({error})')
                continue
            if len(out) >= len(raw):
                skipped += 1
                print(f'  {name}: already smaller than WebP would make it, left alone')
                continue
            if not args.dry_run:
                upload(url, key, args.bucket, name, out)
            done += 1
            before += len(raw)
            after += len(out)
            print(f'  {name}: {len(raw)} -> {len(out)} bytes')
        offset += len(rows)
    print(f'done: {done} converted, {skipped} skipped, {failed} failed, '
          f'{before} -> {after} bytes')


if __name__ == '__main__':
    main()
