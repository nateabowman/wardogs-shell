#!/usr/bin/env python3
"""Package a reproducible source release, excluding caches and test-only guest files."""
from pathlib import Path
import tarfile,hashlib,json,io,gzip,subprocess
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT.parent/'desktop-releases/releases';OUT.mkdir(parents=True,exist_ok=True)
version=(ROOT/'VERSION').read_text().strip();prefix='wardogs-'+version;archive=OUT/(prefix+'.tar.gz')
# The acceptance controller injects hooks only into disposable guest copies.
assert 'target:"acceptance"' not in (ROOT/'shell/shell.qml').read_text()
assert 'target:"acceptance"' not in (ROOT/'greeter/shell.qml').read_text()
if (ROOT/'.git').exists():
 names=subprocess.check_output(['git','ls-files','-z','--cached','--others','--exclude-standard'],cwd=ROOT).decode().split('\0')
else:
 names=json.loads((ROOT/'SOURCE_MANIFEST.json').read_text()).keys()
files=sorted(ROOT/name for name in names if name and (ROOT/name).is_file())
manifest={str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
with archive.open('wb') as raw, gzip.GzipFile(filename='',mode='wb',fileobj=raw,mtime=0) as compressed, tarfile.open(fileobj=compressed,mode='w') as t:
 for p in files:
  info=t.gettarinfo(str(p),arcname=prefix+'/'+str(p.relative_to(ROOT)));info.uid=info.gid=0;info.uname=info.gname='root';info.mtime=1791356400
  with p.open('rb') as f:t.addfile(info,f)
 data=json.dumps(manifest,indent=2).encode();info=tarfile.TarInfo(prefix+'/SOURCE_MANIFEST.json');info.size=len(data);info.mode=0o644;info.mtime=1791356400;t.addfile(info,io.BytesIO(data))
checksum=hashlib.sha256(archive.read_bytes()).hexdigest();(OUT/(archive.name+'.sha256')).write_text(checksum+'  '+archive.name+'\n');(OUT/'source-manifest.json').write_text(json.dumps(manifest,indent=2));print(archive)
