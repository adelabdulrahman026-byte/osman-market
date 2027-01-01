"""Print the app id and package name of a Huawei configuration file.

The workflow calls this after decoding agconnect-services.json out of the
repository secret, so a build log says which AppGallery app it was built for
without ever printing the secret that sits beside them.
"""
import json
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "android/app/agconnect-services.json"
with open(path, encoding="utf-8") as handle:
    config = json.load(handle)
client = config.get("client", {})
print("Huawei app id:", client.get("app_id"))
print("Huawei package:", client.get("package_name"))
