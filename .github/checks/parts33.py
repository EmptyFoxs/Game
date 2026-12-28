import base64
import json
import sys
import zlib
from pathlib import Path

base = Path("unsigned.apk").read_bytes()
delta = Path(sys.argv[1]).read_bytes()
operations = json.loads(zlib.decompress(base64.b64decode(delta)))
with Path(sys.argv[2]).open("xb") as output:
    for operation in operations:
        if isinstance(operation, list):
            offset, length = operation
            if offset < 0 or length <= 0 or offset + length > len(base):
                raise ValueError("Invalid source range")
            output.write(base[offset:offset + length])
        else:
            output.write(base64.b64decode(operation, validate=True))
