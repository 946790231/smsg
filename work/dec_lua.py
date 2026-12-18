import struct, sys

KEY = struct.pack('<4I', 0x5131fbb9, 0xd7e7f13d, 0x4ffeb70f, 0xcbe74298)

def tea_decrypt_block(v0, v1):
    k = struct.unpack('<4I', KEY)
    s = (0xc6ef3720) & 0xffffffff
    delta = 0x9e3779b9
    for _ in range(32):
        v1 = (v1 - ((((v0 << 4) + k[2]) & 0xffffffff) ^ ((v0 + s) & 0xffffffff) ^ ((v0 >> 5) + k[3]))) & 0xffffffff
        v0 = (v0 - ((((v1 << 4) + k[0]) & 0xffffffff) ^ ((v1 + s) & 0xffffffff) ^ ((v1 >> 5) + k[1]))) & 0xffffffff
        s = (s - delta) & 0xffffffff
    return v0, v1

def swapnib(b):
    return ((b & 0x0f) << 4) | ((b & 0xf0) >> 4)

def file_decrypt(data, pad_trim=True):
    size = len(data)
    buf = bytearray(size)
    pad = data[0]
    buf[0:size-1] = data[1:size]
    buf[size-1] = 0
    i = 7
    while i < size - 1:
        v0, v1 = struct.unpack_from('<II', buf, i-7)
        v0, v1 = tea_decrypt_block(v0, v1)
        struct.pack_into('<II', buf, i-7, v0, v1)
        for j in range(8):
            buf[i-j] = swapnib(buf[i-j])
        i += 8
    if pad_trim and pad > 0:
        start = size + pad - 9
        for k in range(start, size):
            if k >= 0: buf[k] = 0
    # actual content length?
    return bytes(buf), pad

if __name__ == '__main__':
    for fn in sys.argv[1:]:
        data = open(fn,'rb').read()
        out, pad = file_decrypt(data)
        print('==', fn, len(data), 'pad', pad, 'first bytes:', out[:64])

def decrypt_all(src, dst):
    import os
    for root, dirs, files in os.walk(src):
        for f in files:
            if f.endswith('.lua'):
                p = os.path.join(root,f); rel = os.path.relpath(p, src)
                out, pad = file_decrypt(open(p,'rb').read())
                q = os.path.join(dst, rel); os.makedirs(os.path.dirname(q), exist_ok=True)
                if pad:
                    print('nonzero pad', rel, pad)
                # trim trailing NULs
                out = out.rstrip(b'\x00')
                open(q,'wb').write(out)
