"""Verify the owner-supplied .3106 originals and regenerate their catalog.
Run: python3 scripts/prepare_menu_packages.py (requires cryptography).
Legacy conversion helpers remain for historical tooling; main never re-encodes a package.
"""
from pathlib import Path, PurePosixPath
import datetime, hashlib, json, os, plistlib, re, stat, uuid, zipfile
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ROOT = Path(__file__).resolve().parents[1]
NORMAL_BUNDLE = 'com.dts.freefireth'
NAMESPACE = uuid.UUID('4BF49B60-D8B8-40B9-97C3-98A49BFA239B')
MAGIC = b'3105PATCH\0'
# Current catalog: originals supplied by the owner; never re-encode their payloads.
SPECS = [
 ('HEAD', 'HEAD', 'aimbot', 'head', 'fxicv58rv53tlp6/HEAD.3106', None),
 ('NECK', 'NECK', 'aimbot', 'neck', 'rida0m56acm7l1a/NECK.3106', None),
 ('CHEST', 'CHEST', 'aimbot', 'chest', 'ubmh8220jacx14v/CHEST.3106', None),
 ('DRAG', 'DRAG', 'aimbot', 'drag', 'z00pkmm8tdrwbvw/DRAG.3106', None),
 ('BALAS_MAGICAS', 'BALAS MEGICA', 'aimbot', 'magic', 'yr85f2pkhg05yjz/BALAS+MEGICA.3106', None),
 ('HOLO_ARMA_AZUL', 'HOLO_RADIOACTIVO', 'hologram', 'holo_arma_azul',
  'g18m9yt4cghdrc4/HOLO_ARMA_AZUL.3106', 'ROJ4HologramArmaAzul'),
]
# Free Fire MAX package shown only in 'Paquetes incluidos'; never part of catalog.json.
MAX_BUNDLE = 'com.dts.freefiremax'
MAX_INCLUDED = ('FLOURITE', 'ROJAS FLOURITE.3106', '95ba40c80a056ebc66ab4e394a33bd8a8d4641c198bc70542df691061ed9a5a8')
SOURCE_SHA256 = {
 'DRAG': '54ea67ec2679b95b427cb8dd80f55d7f8e37f46c0f053fe4a3b9a385cd7611f3',
 'BALAS_MAGICAS': '063d6d58d1fe72e7015a987b4396048e870ecad7b2140f6e745049f9c161a85d',
 'HEAD': '793b445c14f8e709728ca33025c58b5fc6615159a3f68b4f567eb096b1168389',
 'NECK': '9b91a60d3330d8b2cad6a1944181688d19eec043ca62559031cc196c47c9bd20',
 'CHEST': '60a1f29e140d773c18d782986974bac1aa320a90fc12e28c851ee11ac1722e54',
 'HOLO_ARMA_AZUL': '5e63f8735938b003f5ea29061978dc0fa7bf59a5060823f4fb043ace0a9de849',
}

def safe_path(value):
 p=PurePosixPath(value)
 if not value or value.startswith('/') or '\\' in value or any(s in ('', '.', '..') for s in value.split('/')):
  raise ValueError('Unsafe archive/target path')
 return p

def project_from_dm(path, code, title):
 project_id=str(uuid.uuid5(NAMESPACE, code)).upper()
 with zipfile.ZipFile(path) as archive:
  entries=archive.infolist()
  if len(entries)>256 or sum(i.file_size for i in entries)>64*1024*1024: raise ValueError('Archive limit')
  names=set()
  for entry in entries:
   safe_path(entry.filename.rstrip('/'))
   if stat.S_ISLNK(entry.external_attr>>16) or entry.filename.casefold() in names: raise ValueError('Unsafe entry')
   names.add(entry.filename.casefold())
  manifests=[i.filename for i in entries if i.filename.endswith('/patch.json') or i.filename=='patch.json']
  if len(manifests)!=1: raise ValueError('Expected one patch.json')
  manifest=json.loads(archive.read(manifests[0])); parent=PurePosixPath(manifests[0]).parent
  if manifest['bundleID']!=NORMAL_BUNDLE: raise ValueError('Wrong game')
  if not manifest['files']: raise ValueError('Empty manifest')
  rules=[];targets=set()
  for item in manifest['files']:
   target=str(safe_path(item['target']));source=parent/safe_path(item['source'])
   if target in targets:raise ValueError('Duplicate target')
   targets.add(target)
   rules.append(dict(id=str(uuid.uuid5(uuid.UUID(project_id), target)).upper(),bundleID=NORMAL_BUNDLE,
    relativePath=target,replacementFilename=source.name,replacementData=archive.read(str(source))))
 now=datetime.datetime(2026,12,5,tzinfo=None)
 return dict(id=project_id,name=title,createdAt=now,updatedAt=now,bundleIdentifiers=[NORMAL_BUNDLE],directories=[],rules=rules)

def write_package(project,path):
 payload=dict(project=project,replacementDigests={r['id']:hashlib.sha256(r['replacementData']).digest() for r in project['rules']})
 key=os.urandom(32);nonce=os.urandom(12)
 aad=f"3105PATCH/v2/payload/{project['id']}".encode()
 sealed=nonce+AESGCM(key).encrypt(nonce,plistlib.dumps(payload,fmt=plistlib.FMT_BINARY),aad)
 envelope=dict(schemaVersion=2,packageID=project['id'],isPasswordProtected=False,publicContentKey=key,
  keyFingerprint=hashlib.sha256(key).digest(),encryptedPayload=sealed)
 path.write_bytes(MAGIC+plistlib.dumps(envelope,fmt=plistlib.FMT_BINARY))

def container_key():
 source = (ROOT / 'ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift').read_text()
 values = re.search(r'containerKeyBytes: \[UInt8\] = \[([^]]+)\]', source)[1]
 return bytes(int(v.strip()) for v in values.split(','))

def package_bytes(path):
 data=path.read_bytes()
 if data.startswith(b'SENSIBIN1'):
  # The AAD is the unchanged uppercase package UUID, also used as the container filename.
  sealed=data[9:]
  return AESGCM(container_key()).decrypt(sealed[:12],sealed[12:],path.stem.upper().encode())
 return data

def read_package(path):
 data=package_bytes(path)
 if not data.startswith(MAGIC): raise ValueError('Package magic')
 e=plistlib.loads(data[len(MAGIC):]);key=e['publicContentKey'];sealed=e['encryptedPayload']
 if hashlib.sha256(key).digest()!=e['keyFingerprint']:raise ValueError('Fingerprint')
 aad=f"3105PATCH/v{e['schemaVersion']}/payload/{e['packageID']}".encode()
 payload=plistlib.loads(AESGCM(key).decrypt(sealed[:12],sealed[12:],aad))
 for r in payload['project']['rules']:
  if hashlib.sha256(r['replacementData']).digest()!=payload['replacementDigests'][r['id']]:raise ValueError('Payload digest')
 return e,payload

def main():
 output=ROOT/'ThreeOneOSSix/MenuPackages'
 catalog=[]
 for code,title,group,slot,link,image in SPECS:
  path=ROOT/'SourcePackages'/('BALAS MEGICA.3106' if code == 'BALAS_MAGICAS' else f'{code}.3106')
  digest=hashlib.sha256(path.read_bytes()).hexdigest()
  if digest!=SOURCE_SHA256[code]:raise ValueError(f'Original package changed: {code}')
  envelope,payload=read_package(path);project=payload['project']
  if envelope['schemaVersion']!=3 or envelope['isPasswordProtected']:raise ValueError('Unsupported original package')
  if project['id']!=envelope['packageID']:raise ValueError('Project identity mismatch')
  if project['bundleIdentifiers']!=[NORMAL_BUNDLE] or any(rule['bundleID']!=NORMAL_BUNDLE for rule in project['rules']):raise ValueError('Wrong game')
  for rule in project['rules']:safe_path(rule['relativePath'])
  filename=project['id']+'.bin'
  nonce=os.urandom(12)
  (output/filename).write_bytes(b'SENSIBIN1'+nonce+AESGCM(container_key()).encrypt(nonce,path.read_bytes(),project['id'].encode()))
  entry=dict(id=project['id'],code=code,title=title,group=group,slot=slot,filename=filename,
   bundleID=NORMAL_BUNDLE,sourceSHA256=digest,sha256=digest)
  if image:entry['imageAsset']=image
  catalog.append(entry)
 code,original,expected=MAX_INCLUDED
 path=ROOT/'SourcePackages'/original
 digest=hashlib.sha256(path.read_bytes()).hexdigest()
 if digest!=expected:raise ValueError(f'Original package changed: {code}')
 envelope,payload=read_package(path);project=payload['project']
 if project['id']!=envelope['packageID'] or project['bundleIdentifiers']!=[MAX_BUNDLE]:raise ValueError('Wrong MAX package')
 nonce=os.urandom(12)
 (output/(project['id']+'.bin')).write_bytes(b'SENSIBIN1'+nonce+AESGCM(container_key()).encrypt(nonce,path.read_bytes(),project['id'].encode()))
 print(f'MAX incluido {code}: id={project["id"]} sha256={digest}')
 (output/'catalog.json').write_text(json.dumps(catalog,ensure_ascii=False,indent=2)+'\n')
 print(f'Empaquetados {len(catalog)} contenedores binarios. Los originales se conservan en SourcePackages, fuera del target.')

if __name__=='__main__': main()
