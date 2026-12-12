"""Remove alert sounds the app no longer references.

Layers are applied as tarball overlays, so a file added by an earlier layer
cannot be removed by a later one. This runs after the layer that carries the
chosen order alert and deletes the leftovers, so they do not ride in the APK.
"""
import os

RAW = "osman_market/android/app/src/main/res/raw"
UNUSED = [
    "alert_loop.wav",           # the old 12 second loop, replaced
    "order_alert_doorbell.wav",  # candidate 1, not chosen
    "order_alert_kaching.wav",   # candidate 2, not chosen
    "order_alert_marimba.wav",   # candidate 3, promoted to order_alert.wav
]

for name in UNUSED:
    path = os.path.join(RAW, name)
    if os.path.exists(path):
        os.remove(path)
        print("removed", path)

print("sounds in the build:", sorted(os.listdir(RAW)))
