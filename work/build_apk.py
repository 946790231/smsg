import zipfile, os, sys

BASE = os.path.dirname(os.path.abspath(__file__))
orig = sys.argv[2] if len(sys.argv) > 2 else os.path.join(BASE, '..', '神魔三国.apk.1.1')
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(BASE, 'ext_build', 'shenmo_ext_unsigned.apk')
new_dex = os.path.join(BASE, 'ext_build', 'classes.dex')
dex2 = os.path.join(BASE, 'ext_build', 'classes2.dex')

zin = zipfile.ZipFile(orig, 'r')
zout = zipfile.ZipFile(out, 'w')
for item in zin.infolist():
    name = item.filename
    if name.startswith('META-INF/') and (name.endswith('.RSA') or name.endswith('.SF') or name.endswith('.MF') or name.endswith('.DSA')):
        continue
    if name == 'classes.dex':
        data = open(new_dex, 'rb').read()
    else:
        data = zin.read(name)
    zi = zipfile.ZipInfo(name, date_time=item.date_time)
    zi.compress_type = item.compress_type
    zi.external_attr = item.external_attr
    zi.internal_attr = item.internal_attr
    zi.create_system = item.create_system
    zout.writestr(zi, data)
zi = zipfile.ZipInfo('classes2.dex', date_time=(2026, 1, 1, 0, 0, 0))
zi.compress_type = zipfile.ZIP_DEFLATED
zout.writestr(zi, open(dex2, 'rb').read())
zout.close()
zin.close()
print('built', out, os.path.getsize(out))
