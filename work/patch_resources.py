import os, sys, zipfile, struct, shutil

BASE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
import dec_lua

KEY = dec_lua.KEY
K = struct.unpack('<4I', KEY)


def tea_enc(v0, v1):
    s = 0
    delta = 0x9e3779b9
    for _ in range(32):
        s = (s + delta) & 0xffffffff
        v0 = (v0 + ((((v1 << 4) + K[0]) & 0xffffffff) ^ ((v1 + s) & 0xffffffff) ^ (((v1 >> 5) + K[1]) & 0xffffffff))) & 0xffffffff
        v1 = (v1 + ((((v0 << 4) + K[2]) & 0xffffffff) ^ ((v0 + s) & 0xffffffff) ^ (((v0 >> 5) + K[3]) & 0xffffffff))) & 0xffffffff
    return v0, v1


def swapnib(b):
    return ((b & 0x0f) << 4) | ((b & 0xf0) >> 4)


def encrypt_lua(plain):
    pad = len(plain) % 8
    n = len(plain) + ((8 - pad) % 8)
    buf = bytearray(plain + b'\x00' * (n - len(plain)))
    for off in range(0, n, 8):
        for j in range(8):
            buf[off + j] = swapnib(buf[off + j])
        v0, v1 = struct.unpack_from('<II', buf, off)
        v0, v1 = tea_enc(v0, v1)
        struct.pack_into('<II', buf, off, v0, v1)
    return bytes([pad]) + bytes(buf)


def patch_net_response(plain):
    if b'TaskPanel_showRewardFlash' in plain:
        return plain
    eol = b'\r\n' if b'\r\n' in plain else b'\n'
    lines = [
        b'        if toolList then DataManager.insertToolsWithoutTranslate(toolList) end',
        b'        if LayerManager.IsLayerActive("TaskPanel") and TaskPanel_showRewardFlash then',
        b'            TaskPanel_showRewardFlash(msgObj.dt)',
        b'        end',
    ]
    needle = eol.join(lines[:1]) + eol
    insert = eol.join(lines) + eol
    # Only the first occurrence right after Task_receiveRq header
    marker = b'function Callback.Task_receiveRq(msgObj)'
    pos = plain.find(marker)
    if pos < 0:
        raise SystemExit('Task_receiveRq not found')
    idx = plain.find(needle, pos)
    if idx < 0:
        raise SystemExit('task insert point not found')
    return plain[:idx] + insert + plain[idx + len(needle):]


REPLACE_FILES = [
    'TaskPanel.lua',
    'EffectUtils.lua',
    'FightResultUIPanel.lua',
    'UserGuideManager.lua',
    'ConditionGuideManager.lua',
]


def main():
    rz = os.path.join(BASE, 'apktool_test', 'assets', 'resources.zip')
    tmp = rz + '.tmp'
    replacements = {}
    for name in REPLACE_FILES:
        path = os.path.join(BASE, 'client_src', name)
        if not os.path.isfile(path):
            raise SystemExit('missing client_src/' + name)
        replacements[name] = open(path, 'rb').read()

    zin = zipfile.ZipFile(rz, 'r')
    items = []
    changed = 0
    replaced = set()
    for info in zin.infolist():
        data = zin.read(info.filename)
        if info.filename in replacements:
            dec_lua.file_decrypt(data)
            data = encrypt_lua(replacements[info.filename])
            changed += 1
            replaced.add(info.filename)
        elif info.filename == 'NetResponseHelper.lua':
            old, _ = dec_lua.file_decrypt(data)
            old = old.rstrip(b'\x00')
            patched = patch_net_response(old)
            if patched != old:
                data = encrypt_lua(patched)
                changed += 1
        items.append((info, data))
    zin.close()

    zout = zipfile.ZipFile(tmp, 'w')
    for info, data in items:
        zi = zipfile.ZipInfo(info.filename, date_time=info.date_time)
        zi.compress_type = info.compress_type
        zi.external_attr = info.external_attr
        zi.internal_attr = info.internal_attr
        zi.create_system = info.create_system
        zout.writestr(zi, data)
    zout.close()
    os.replace(tmp, rz)
    print('patched resources.zip entries:', changed)

    # verify roundtrip
    z = zipfile.ZipFile(rz, 'r')
    for name in REPLACE_FILES:
        plain, _ = dec_lua.file_decrypt(z.read(name))
        ok = plain.rstrip(b'\x00') == replacements[name]
        print(name, 'matches:', ok)
        if not ok:
            raise SystemExit('verify failed: ' + name)
    n, _ = dec_lua.file_decrypt(z.read('NetResponseHelper.lua'))
    print('NetResponseHelper patched:', b'TaskPanel_showRewardFlash' in n)
    z.close()


if __name__ == '__main__':
    main()
