import base64,json,zlib,sys
from pathlib import Path
base=Path('unsigned.apk').read_bytes()
ops=json.loads(zlib.decompress(base64.b64decode(Path(sys.argv[1]).read_bytes())))
with Path(sys.argv[2]).open('xb') as out:
 for op in ops:
  if isinstance(op,list):
   i,size=op
   out.write(base[i:i+size])
  else:out.write(base64.b64decode(op))
