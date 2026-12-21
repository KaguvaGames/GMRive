"""Writes .riv files from Python, without the Rive editor: the demo's and the tests' files are made with it (make_files.py).
Which objects and properties exist is read from Rive's own headers in third_party."""
import pathlib, re, struct
HEAD = pathlib.Path(__file__).resolve().parents[2] / 'source/GMRive_gml/extensions/GMRive/source/third_party/rive/include/rive/generated'
CLASSES = {}   # name: (type key, parent, {property: (key, type)})


def read_headers():
    if CLASSES: return CLASSES
    for p in HEAD.rglob('*_base.hpp'):
        t = p.read_text(encoding='utf-8')
        m = re.search(r'class (\w+)Base : public (\w+)', t)
        k = re.search(r'static const uint16_t typeKey = (\d+);', t)
        if not m or not k: continue
        props = {}
        for n, key in re.findall(r'static const uint16_t (\w+)PropertyKey = (\d+);', t):
            body = re.search(r'case %sPropertyKey:(.*?)return true;' % n, t, re.S)   # callbacks and computed ones have none
            c = re.search(r'Core(\w+)Type::(?:runtimeD|d)eserialize', body.group(1)) if body else None
            b = body and 'decode' in body.group(1)
            props[n] = (int(key), 'Bytes' if b else c.group(1) if c else '')
        CLASSES[m.group(1)] = (int(k.group(1)), m.group(2), props)
    return CLASSES


def prop(cls, name):
    c = cls
    while c in CLASSES:
        _, parent, props = CLASSES[c]
        if name in props: return props[name]
        c = parent
    raise KeyError(f'{cls} has no property {name}')


def key(cls, name): return prop(cls, name)[0]


def varuint(v):
    v = int(v)
    assert v >= 0
    o = bytearray()
    while True:
        o.append(v & 127 | (128 if v > 127 else 0))
        v >>= 7
        if not v: return bytes(o)


class File:
    def __init__(self): read_headers(); self.out = bytearray()

    def add(self, cls, **props):
        """One object; the order of the calls is the order in the file"""
        self.out += varuint(CLASSES[cls][0])
        for n, v in props.items():
            if v is None: continue
            k, t = prop(cls, n)
            self.out += varuint(k)
            if t in ('Uint', 'Id'): self.out += varuint(v if v >= 0 else v & 0xffffffff)
            elif t == 'Bool': self.out.append(1 if v else 0)
            elif t == 'Double': self.out += struct.pack('<f', v)
            elif t == 'Color': self.out += struct.pack('<I', v)
            elif t in ('String', 'Bytes'):
                b = v.encode() if isinstance(v, str) else v
                self.out += varuint(len(b)) + b
            else: raise TypeError(f'{cls}.{n}: {t}')
        self.out.append(0)

    def save(self, path):
        data = b'RIVE' + varuint(7) + varuint(0) + varuint(0) + varuint(0) + bytes(self.out)
        pathlib.Path(path).write_bytes(data)
        return len(data)


if __name__ == '__main__':
    import sys
    read_headers()
    for n in sys.argv[1:]:
        c, all_ = n, []
        while c in CLASSES:
            all_.append(' '.join(f'{a}:{k}/{t}' for a, (k, t) in CLASSES[c][2].items()) + f' <{c}>')
            c = CLASSES[c][1].replace('Base', '') if CLASSES[c][1] not in CLASSES else CLASSES[c][1]
        print(n, CLASSES[n][0], '|', ' '.join(reversed(all_)))
