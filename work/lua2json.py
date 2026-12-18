import sys, os, json, re
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__))))
import dec_lua

class Parser:
    def __init__(self, s):
        self.s = s
        self.i = 0
        self.n = len(s)

    def ws(self):
        while self.i < self.n and self.s[self.i] in ' \t\r\n':
            self.i += 1

    def parse(self):
        self.ws()
        v = self.value()
        return v

    def value(self):
        self.ws()
        c = self.s[self.i]
        if c == '{':
            return self.table()
        if c in ('"', "'"):
            return self.string()
        if c == '[':
            # maybe [[ string ]] or [=[ ... ]=]
            m = re.match(r'\[(=*)\[', self.s[self.i:])
            if m:
                eq = m.group(1)
                end = ']' + eq + ']'
                j = self.s.index(end, self.i + len(m.group(0)))
                out = self.s[self.i + len(m.group(0)):j]
                self.i = j + len(end)
                return out
            # fallthrough unexpected
        # literal: number / true / false / nil
        m = re.match(r'-?(0x[0-9a-fA-F]+|\d+(\.\d+)?([eE][+-]?\d+)?)', self.s[self.i:])
        if m:
            self.i += len(m.group(0))
            if m.group(0).lower().startswith('0x') or m.group(0).lower().startswith('-0x'):
                return int(m.group(0), 16)
            if '.' in m.group(0) or 'e' in m.group(0).lower():
                return float(m.group(0))
            return int(m.group(0))
        for kw, val in (('true', True), ('false', False), ('nil', None)):
            if self.s.startswith(kw, self.i):
                self.i += len(kw)
                return val
        raise ValueError('unexpected char %r at %d: %r' % (c, self.i, self.s[self.i:self.i + 40]))

    def string(self):
        q = self.s[self.i]
        i = self.i + 1
        out = []
        while i < self.n:
            c = self.s[i]
            if c == '\\':
                nx = self.s[i + 1]
                if nx == 'n': out.append('\n'); i += 2
                elif nx == 't': out.append('\t'); i += 2
                elif nx == 'r': out.append('\r'); i += 2
                elif nx == '\\': out.append('\\'); i += 2
                elif nx == q: out.append(q); i += 2
                elif nx == "'": out.append("'"); i += 2
                elif nx == '"': out.append('"'); i += 2
                elif nx.isdigit():
                    m = re.match(r'\d{1,3}', self.s[i + 1:])
                    out.append(chr(int(m.group(0)))); i += 1 + len(m.group(0))
                else:
                    out.append(nx); i += 2
            elif c == q:
                self.i = i + 1
                return ''.join(out)
            else:
                out.append(c); i += 1
        raise ValueError('unterminated string')

    def table(self):
        self.i += 1  # {
        arr = []
        d = {}
        key_order = []
        is_dict = False
        while True:
            self.ws()
            if self.i >= self.n:
                raise ValueError('unterminated table')
            if self.s[self.i] == '}':
                self.i += 1
                break
            # check key
            if self.s[self.i] == '[' and not re.match(r'\[(=*)\[', self.s[self.i:]):
                self.i += 1
                k = self.value()
                self.ws()
                if self.s[self.i] != ']':
                    raise ValueError('expected ] at %d' % self.i)
                self.i += 1
                self.ws()
                if self.s[self.i] != '=':
                    raise ValueError('expected = at %d' % self.i)
                self.i += 1
                v = self.value()
                is_dict = True
                d[str(k)] = v
            else:
                # could be bare identifier = value
                m = re.match(r'([A-Za-z_][A-Za-z0-9_]*)\s*=', self.s[self.i:])
                if m and self.s[self.i] != '"' and self.s[self.i] != "'":
                    k = m.group(1)
                    self.i += len(m.group(0))
                    v = self.value()
                    is_dict = True
                    d[k] = v
                else:
                    v = self.value()
                    arr.append(v)
            self.ws()
            if self.i < self.n and self.s[self.i] in ',;':
                self.i += 1
                continue
            self.ws()
            if self.i < self.n and self.s[self.i] == '}':
                self.i += 1
                break
        if is_dict:
            # if array part also exists, keep under numeric keys
            for idx, v in enumerate(arr, 1):
                d[str(idx)] = v
            return d
        return arr


def decrypt_table(path):
    data = open(path, 'rb').read()
    out, pad = dec_lua.file_decrypt(data)
    s = out.rstrip(b'\x00').decode('utf-8', 'replace')
    return Parser(s).parse()


if __name__ == '__main__':
    src = sys.argv[1]
    dst = sys.argv[2]
    os.makedirs(dst, exist_ok=True)
    for f in sorted(os.listdir(src)):
        if not f.endswith('.json'):
            continue
        try:
            v = decrypt_table(os.path.join(src, f))
            with open(os.path.join(dst, f), 'w', encoding='utf-8') as fp:
                json.dump(v, fp, ensure_ascii=False)
            print('OK', f, type(v).__name__, len(v))
        except Exception as e:
            print('FAIL', f, repr(e))
