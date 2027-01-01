"""Makes gmrive_monsters.riv, for three pages of the demo: a furry monster, what it eats and plays with, and a playing card with one on it.
   The colours, the names and the numbers are data binding: one file, as many different ones as the game wants."""
import math, random
from board import view_model
from dragon import Scene, linear, radial

N, S, RED = 'Node', 'Shape', 0xffff5a78
INK, CREAM = 0xff2a1738, 0xfffff1d0


class Monster:
    """Its parts under `parent`: it stands at 0, 0 and is 400 high. look: what the eyes follow. vm: number of the view model; its properties tint and trim are its colours.
    anims: name -> (seconds, keys, loop)"""
    def __init__(self, b, parent, look, vm, tint, trim, ez, out):
        rnd = random.Random(3)
        self.b, self.anims = b, {}
        col = lambda p: lambda shape: b.paint(shape, 0xff8844ff, bind=(vm, p))
        body_c, trim_c = col(tint), col(trim)

        def tinted(r, fill): fill(r['shape']); return r
        feet = []
        for side in (-1, 1):
            f = b.node(74 * side, 0, parent)
            tinted(b.oval(0, -14, 118, 62, f), body_c)
            b.oval(0, -14, 118, 62, f, 0x50200030)
            tinted(b.oval(6 * side, -20, 104, 46, f), body_c)
            for k in (-1, 0, 1): b.oval(6 * side + k * 30, -8, 26, 20, f, CREAM)
            feet.append(f)
        self.poke = b.node(0, -14, parent)
        self.lean = b.node(0, 0, self.poke)
        body = self.body = b.node(0, 0, self.lean)
        arms = []
        for side in (-1, 1):
            a = b.node(150 * side, -190, body, scaleX=side)
            a = b.node(0, 0, a, rotation=.5)
            pts = [(-26, -10), (34, -26), (110, -14), (150, 16), (126, 52), (80, 38), (20, 30)]
            s = b.curve(pts, parent=a); body_c(s['shape'])
            b.curve(pts, parent=a, color=0x38200030)
            for k, (x, y) in enumerate([(152, 4), (156, 26), (142, 46)]): b.oval(x, y, 22, 22, a, CREAM)
            arms.append(a)
        # the horns of each kind, behind the fur
        self.kinds = []
        for kind in range(3):
            g = b.node(0, 0, body)
            for side in (-1, 1):
                h = b.node((104, 40, 120)[kind] * side, (-318, -352, -318)[kind], g, scaleX=side)
                if kind == 0:
                    b.curve([(-34, 22), (-10, -50), (46, -92, 's'), (44, -28), (24, 26)], parent=h, gradient=linear(0, -90, 0, 20, (0, 0xffffffff), (1, 0xffffc875)))
                    for k in (0, 1): b.curve([(-18 + k * 8, -12 - k * 26), (8 + k * 8, -6 - k * 28), (34 + k * 5, -14 - k * 28)], parent=h, closed=False, stroke=(7, 0xa0d98a4a))
                elif kind == 1:
                    b.curve([(0, 30), (8, -30), (34, -66)], parent=h, closed=False, stroke=(13, INK))
                    t = tinted(b.oval(36, -76, 54, 54, h), trim_c); b.oval(28, -84, 18, 14, h, 0xb0ffffff)
                else:
                    s = b.curve([(-40, 30), (-22, -44), (30, -98, 's'), (60, -30), (40, 30)], parent=h); body_c(s['shape'])
                    s = b.curve([(-14, 16), (-4, -30), (26, -66, 's'), (40, -22), (26, 20)], parent=h); trim_c(s['shape'])
            self.kinds.append([g])
        # the fur: points all around
        pts = []
        n = 44
        for i in range(n * 2):
            a = math.pi * i / n - math.pi / 2
            r = (1 if i % 2 == 0 else .925) + rnd.uniform(-.012, .012)
            x, y = math.cos(a) * 186 * r, -192 + math.sin(a) * 184 * r
            if i % 2 == 0: y += 9; x *= 1.01
            pts.append((x, y, 's') if i % 2 == 0 else (x, y))
        skin = b.curve(pts, parent=body); body_c(skin['shape'])
        self.skin = skin['shape']
        b.curve(pts, parent=body, gradient=radial(-60, -290, 340, (0, 0x70ffffff), (.35, 0x18ffffff), (.62, 0x10200040), (1, 0x90200040)))
        for x, y, w, h in [(-118, -96, 46, 38), (-138, -150, 26, 24), (122, -112, 50, 42), (134, -166, 26, 26), (92, -60, 26, 20), (-84, -54, 24, 18)]: tinted(b.oval(x, y, w, h, body, opacity=.85), trim_c)
        b.oval(0, -84, 190, 128, body, 0x3cffffff)
        for x, y in [(-60, -44), (-20, -32), (24, -36), (62, -50), (-40, -70), (44, -74), (0, -56)]: b.curve([(x - 11, y - 9), (x, y), (x + 11, y - 9)], parent=body, closed=False, stroke=(5, 0x30200030))
        # eyes
        self.lids, self.glad, self.awake = [], [], []
        sets = [[(-62, -252, 96), (62, -252, 96)], [(0, -262, 150)], [(-90, -246, 76), (0, -282, 84), (90, -246, 76)]]
        for kind, eyes in enumerate(sets):
            face = b.follow(0, 0, body, 10, look)
            self.kinds[kind].append(face)
            open_, shut = b.node(0, 0, face), b.node(0, 0, face, opacity=0)
            self.awake.append(open_); self.glad.append(shut)
            for x, y, d in eyes:
                e = b.node(x, y, open_)
                b.oval(0, 5, d * 1.06, d * 1.06, e, 0x48200030)
                b.oval(0, 0, d, d, e, gradient=radial(-d * .1, -d * .14, d * .72, (0, 0xffffffff), (.7, 0xfff6f4ff), (1, 0xffbcb4dc)))
                p = b.follow(0, 0, e, d * .2, look)
                i = tinted(b.oval(0, 0, d * .60, d * .60, p), trim_c)
                b.oval(0, 0, d * .60, d * .60, p, gradient=radial(0, 0, d * .32, (0, 0x00200030), (.7, 0x10200030), (1, 0x90200030)))
                b.oval(0, 0, d * .36, d * .36, p, 0xff140a20)
                b.oval(-d * .11, -d * .13, d * .17, d * .17, p, 0xffffffff)
                b.oval(d * .1, d * .11, d * .08, d * .08, p, 0xb0ffffff)
                self.lids.append(e)
                b.curve([(x - d * .36, y + d * .12), (x, y - d * .22), (x + d * .36, y + d * .12)], parent=shut, closed=False, stroke=(d * .13, INK))
        for side in (-1, 1): b.glow(122 * side, -192, 74, 50, body, 0xb0ff5a8c)
        # the mouth
        m = self.mouth = b.follow(0, -176, body, 7, look)
        self.smile = b.node(0, 0, m)
        b.curve([(-54, -8), (-26, 12), (0, 17), (26, 12), (54, -8)], parent=self.smile, closed=False, stroke=(8, INK))
        for x in (-22, 22): b.curve([(x - 9, 11, 's'), (x, 30, 's'), (x + 9, 11, 's')], parent=self.smile, color=0xffffffff)
        self.jaw = b.node(0, -10, m, scaleY=.05, opacity=0)
        hole = b.curve([(-78, 0), (-40, -8), (0, -10), (40, -8), (78, 0), (64, 66), (0, 104), (-64, 66)], parent=self.jaw, gradient=linear(0, 0, 0, 104, (0, 0xff2c0c26), (1, 0xff7c1c44)), stroke=(7, INK))
        inside = b.node(0, 0, self.jaw)
        b.add('ClippingShape', inside, sourceId=hole['shape'], fillRule=0)
        b.oval(0, 92, 96, 66, inside, RED)
        b.oval(0, 84, 20, 46, inside, 0x40801030)
        for x in (-48, -16, 16, 48): b.curve([(x - 15, -12, 's'), (x, 20, 's'), (x + 15, -12, 's')], parent=inside, color=0xffffffff)
        A = self.anims
        sx, sy, rot, op = 'scaleX', 'scaleY', 'rotation', 'opacity'
        A['Idle'] = (2, {(body, N, sy): [(0, 1, ez), (1, 1.035, ez), (2, 1)], (body, N, sx): [(0, 1, ez), (1, .985, ez), (2, 1)]}, 1)
        A['ArmsDown'] = (2, {(a, N, rot): [(0, .62 + .1 * i, ez), (1, .74, ez), (2, .62 + .1 * i)] for i, a in enumerate(arms)}, 1)
        A['ArmsUp'] = (.5, {(a, N, rot): [(0, -.95, ez), (.25, -.45, ez), (.5, -.95)] for a in arms}, 1)
        A['Blink'] = (3, {(e, N, sy): [(0, 1), (2.66, 1), (2.74, .06), (2.84, 1), (3, 1)] for e in self.lids}, 1)
        A['Awake'] = (.1, {**{(e, N, op): [(0, 1)] for e in self.awake}, **{(e, N, op): [(0, 0)] for e in self.glad}}, 0)
        A['Glad'] = (.1, {**{(e, N, op): [(0, 0)] for e in self.awake}, **{(e, N, op): [(0, 1)] for e in self.glad}}, 0)
        for k in range(3): A[f'Kind{k}'] = (.1, {(o, N, op): [(0, 1 if i == k else 0)] for i, g in enumerate(self.kinds) for o in g}, 0)
        A['MouthShut'] = (.1, {(self.jaw, N, sy): [(0, .05)], (self.jaw, N, op): [(0, 0)], (self.smile, N, op): [(0, 1)]}, 0)
        A['MouthAjar'] = (.1, {(self.jaw, N, sy): [(0, .30)], (self.jaw, N, op): [(0, 1)], (self.smile, N, op): [(0, 0)]}, 0)
        A['MouthWide'] = (.1, {(self.jaw, N, sy): [(0, 1.22)], (self.jaw, N, op): [(0, 1)], (self.smile, N, op): [(0, 0)]}, 0)
        A['Still'] = (.1, {(self.poke, N, sx): [(0, 1)], (self.poke, N, sy): [(0, 1)], (self.poke, N, rot): [(0, 0)]}, 0)
        A['Poke'] = (.9, {(self.poke, N, sx): [(0, 1), (.08, 1.22), (.2, .88), (.34, 1.12), (.48, .95), (.64, 1.03), (.9, 1)],
                          (self.poke, N, sy): [(0, 1), (.08, .78), (.2, 1.14), (.34, .9), (.48, 1.05), (.64, .98), (.9, 1)],
                          (self.poke, N, rot): [(0, 0), (.1, .06), (.26, -.06), (.44, .04), (.62, -.02), (.9, 0)]}, 0)
        A['Chew'] = (1.2, {(self.poke, N, sy): [(0, 1, ez)] + [(t / 10, v, ez) for t, v in zip(range(1, 12), [.93, 1.03] * 6)] + [(1.2, 1)],
                           (self.poke, N, sx): [(0, 1, ez)] + [(t / 10, v, ez) for t, v in zip(range(1, 12), [1.05, .98] * 6)] + [(1.2, 1)],
                           (self.jaw, N, sy): [(0, .5, ez)] + [(t / 10, v, ez) for t, v in zip(range(1, 12), [.12, .42] * 6)] + [(1.2, .2)]}, 0)

    def write(self, *names):
        for n in names: s, keys, loop = self.anims[n]; self.b.animation(n, s, keys, loop=loop)


def monster(f):
    """Inputs: kind (0 to 2), mouth (0 to 100), jump and eat (triggers), cheer (bool). Events: Landed, Giggle. It feels the pointer by itself: the eyes follow, it smiles when it is touched, a click makes it wobble"""
    b = Scene(f, 'Monster', 760, 760, viewModelId=0)
    ez, out, fall = b.ease(), b.ease(.2, .7, .3, 1), b.ease(.7, 0, .8, .3)
    look = b.node(380, 410)
    shadow = b.node(380, 720)
    b.glow(0, 0, 470, 84, shadow, 0xb0140828)
    jump = b.node(380, 720)
    m = Monster(b, jump, look, 0, 0, 1, ez, out)
    area = b.box(380, 380, 760, 760, color=0x00000000)
    b.event('Landed'); b.event('Giggle')
    m.write('Idle', 'ArmsDown', 'ArmsUp', 'Blink', 'Awake', 'Glad', 'Kind0', 'Kind1', 'Kind2', 'MouthShut', 'MouthAjar', 'MouthWide', 'Still', 'Poke', 'Chew')
    b.animation('Ground', .1, {(jump, N, 'y'): [(0, 720)], (jump, N, 'scaleX'): [(0, 1)], (jump, N, 'scaleY'): [(0, 1)], (shadow, N, 'scaleX'): [(0, 1)], (shadow, N, 'opacity'): [(0, 1)]})
    b.animation('Jump', .9, {(jump, N, 'y'): [(0, 720), (.12, 720, out), (.42, 520, fall), (.70, 720), (.9, 720)], (jump, N, 'scaleX'): [(0, 1), (.12, 1.14), (.22, .9), (.62, .95), (.74, 1.16), (.9, 1)],
                             (jump, N, 'scaleY'): [(0, 1), (.12, .78), (.22, 1.14), (.62, 1.08), (.74, .8), (.9, 1)], (shadow, N, 'scaleX'): [(0, 1), (.12, 1.05, ez), (.42, .6, ez), (.7, 1), (.9, 1)],
                             (shadow, N, 'opacity'): [(0, 1), (.12, 1, ez), (.42, .5, ez), (.7, 1), (.9, 1)]})
    b.machine('Main', {'kind': 0, 'mouth': 0, 'jump': None, 'eat': None, 'cheer': False, 'over': False, 'poke': None}, [
        {'entry': [('Idle', [])], 'Idle': []},
        {'entry': [('Blink', [])], 'Blink': []},
        {'entry': [('Kind0', [])], 'any': [('Kind0', [('kind', '==', 0)]), ('Kind1', [('kind', '==', 1)]), ('Kind2', [('kind', '==', 2)])], 'Kind0': [], 'Kind1': [], 'Kind2': []},
        {'entry': [('Ground', [])], 'Ground': [('Jump', [('jump',)])], 'Jump': [('Land#Ground', [], {'exit': .9})], 'Land#Ground': ['event:Landed', ('Ground', [])]},
        {'entry': [('ArmsDown', [])], 'ArmsDown': [('ArmsUp', [('cheer', True)], {'duration': 120})], 'ArmsUp': [('ArmsDown', [('cheer', False)], {'duration': 250})]},
        {'entry': [('Awake', [])], 'Awake': [('Glad', [('over', True)]), ('Glad2#Glad', [('eat',)])], 'Glad': [('Awake', [('over', False)])], 'Glad2#Glad': [('Awake', [], {'exit': 1.5})]},
        {'entry': [('Mouth', [])], 'Mouth': {'blend': ('mouth', {'MouthShut': 0, 'MouthAjar': 12, 'MouthWide': 100})}},
        {'entry': [('Still', [])], 'Still': [('Poke', [('poke',)]), ('Chew', [('eat',)])], 'Poke': ['event:Giggle', ('Again#Poke', [('poke',)]), ('Still', [], {'exit': .9})],
         'Again#Poke': ['event:Giggle', ('Poke', [('poke',)]), ('Still', [], {'exit': .9})], 'Chew': [('Still', [], {'exit': 1.2})]},
    ], [(area['shape'], 'move', [('follow', look)]), (m.skin, 'enter', [('over', True)]), (m.skin, 'exit', [('over', False)]), (m.skin, 'down', [('poke',)])])


def still(b):
    """A picture that doesn't move. A player wants a state machine"""
    b.animation('Rest', 1, {})
    b.machine('Main', {}, [{'entry': [('Rest', [])], 'Rest': []}])


def things(f):
    """Ball, Cookie, Crumb, Hand: pictures without a state machine"""
    b = Scene(f, 'Ball', 300, 300)
    c = b.oval(150, 150, 280, 280, 0, 0xffffffff)
    clip = b.node(150, 150)
    b.add('ClippingShape', clip, sourceId=c['shape'], fillRule=0)
    for k, colour in enumerate([0xffff4b5c, 0xffffffff, 0xffffc928, 0xffffffff, 0xff2f9bff, 0xffffffff]):
        a0, a1 = k * math.pi / 3, (k + 1) * math.pi / 3
        b.curve([(-26, -30, 's'), (170 * math.cos(a0), 170 * math.sin(a0), 's'), (210 * math.cos((a0 + a1) / 2), 210 * math.sin((a0 + a1) / 2), 's'), (170 * math.cos(a1), 170 * math.sin(a1), 's')], parent=clip, color=colour)
    b.oval(-26, -30, 44, 44, clip, 0xffffffff)
    still(b)
    b = Scene(f, 'Shade', 300, 300)
    b.oval(150, 150, 282, 282, 0, gradient=radial(-50, -60, 230, (0, 0x90ffffff), (.3, 0x10ffffff), (.6, 0x18201050), (1, 0x90201050)))
    still(b)
    b = Scene(f, 'Cookie', 240, 240)
    rnd = random.Random(5)
    ring = lambda r: [(120 + math.cos(k * math.pi / 9) * r * (1 + rnd.uniform(-.025, .025)), 120 + math.sin(k * math.pi / 9) * r * (1 + rnd.uniform(-.025, .025))) for k in range(18)]
    b.curve(ring(108), color=0xff8a4a1c)
    b.curve([(x, y - 6) for x, y in ring(102)], gradient=radial(90, 70, 170, (0, 0xffffd58a), (.6, 0xffeaa24c), (1, 0xffc06f2a)))
    for x, y, s in [(78, 74, 34), (142, 62, 28), (168, 112, 36), (112, 120, 32), (68, 138, 30), (134, 168, 34), (88, 180, 22), (176, 158, 20)]:
        b.oval(x + 2, y + 4, s, s * .88, 0, 0x60703010)
        b.oval(x, y, s, s * .86, 0, gradient=radial(-s * .15, -s * .2, s * .6, (0, 0xff8a5230), (1, 0xff3d1c10)))
    still(b)
    # a white glove that points
    b = Scene(f, 'Hand', 220, 260)
    pts = [(48, 10), (66, 2), (82, 14), (88, 84), (104, 78), (122, 88), (140, 84), (156, 98), (174, 98), (188, 116), (190, 168), (176, 214), (96, 216), (66, 176), (30, 134), (18, 112), (34, 98), (56, 112)]
    b.curve([(x + 5, y + 8) for x, y in pts], color=0x50140828)
    b.curve(pts, gradient=linear(0, 0, 60, 220, (0, 0xffffffff), (1, 0xffd6d0ee)), stroke=(7, INK))
    for x, y in [(104, 92), (136, 98), (168, 110)]: b.curve([(x, y), (x + 3, y + 36)], closed=False, stroke=(6, 0xff6a5a8c))
    b.box(134, 228, 104, 34, 0, RED, radius=14, stroke=(7, INK))
    still(b)


def places(f):
    """Room, Meadow, Table: what is behind them, 1280 x 720"""
    rnd = random.Random(11)
    b = Scene(f, 'Room', 1280, 720)
    b.box(640, 360, 1290, 730, gradient=radial(0, -60, 820, (0, 0xffffd9a0), (.35, 0xffff9a8c), (.7, 0xffb0509c), (1, 0xff4a2474)))
    rays = b.node(640, 300)
    for k in range(18):
        a = k * math.pi / 9
        b.curve([(0, 0, 's'), (math.cos(a - .085) * 900, math.sin(a - .085) * 900, 's'), (math.cos(a + .085) * 900, math.sin(a + .085) * 900, 's')], parent=rays, color=0x1effffff)
    for _ in range(46): d = rnd.uniform(8, 46); b.oval(rnd.uniform(0, 1280), rnd.uniform(0, 480), d, d, 0, 0xffffffff, opacity=rnd.uniform(.05, .22))
    b.oval(640, 860, 2100, 620, gradient=linear(0, -310, 0, 0, (0, 0xffc8508c), (.3, 0xff8a3a84), (1, 0xff3c1c5c)))
    b.oval(640, 858, 2050, 600, 0, 0x18ffffff)
    b.animation('Turn', 40, {(rays, N, 'rotation'): [(0, 0), (40, math.pi * 2)]}, loop=1)
    b.machine('Main', {}, [{'entry': [('Turn', [])], 'Turn': []}])
    b = Scene(f, 'Meadow', 1280, 720)
    ez = b.ease()
    b.box(640, 360, 1290, 730, gradient=linear(0, -360, 0, 60, (0, 0xff2f8cf0), (.6, 0xff8ad4ff), (1, 0xffe8fbff)))
    b.glow(1030, 90, 620, 620, 0, 0xe0fff6c0)
    b.oval(1030, 90, 96, 96, 0, 0xfffffbe0)
    move = {}
    for x, y, z in [(180, 110, 1.1), (560, 70, .8), (860, 170, .7), (1180, 210, 1), (370, 200, .6)]:
        c = b.node(x, y, scaleX=z, scaleY=z)
        for dx, dy, d in [(-70, 10, 70), (-26, -14, 96), (34, -6, 82), (80, 14, 58)]: b.oval(dx, dy, d, d, c, 0xffffffff)
        b.box(0, 30, 210, 36, c, 0xffffffff, radius=18)
        move[(c, N, 'x')] = [(0, x, ez), (6, x + 50, ez), (12, x)]
    b.oval(250, 470, 1100, 440, gradient=linear(0, -220, 0, 0, (0, 0xff9ae86a), (1, 0xff3ca85a)))
    b.oval(1060, 480, 1100, 420, gradient=linear(0, -210, 0, 0, (0, 0xffb4f07a), (1, 0xff48b45c)))
    b.box(640, 560, 1290, 330, gradient=linear(0, -165, 0, 165, (0, 0xff58c060), (1, 0xff1c6c48)))
    b.animation('Air', 12, move, loop=1)
    b.machine('Main', {}, [{'entry': [('Air', [])], 'Air': []}])
    b = Scene(f, 'Table', 1280, 720)
    b.box(640, 360, 1290, 730, gradient=radial(0, 40, 800, (0, 0xff2fb0a4), (.45, 0xff146c78), (1, 0xff08203c)))
    for k in range(9): b.oval(640, 430, 300 + k * 170, 220 + k * 120, 0, stroke=(3, 0x16ffffff))
    for _ in range(40): d = rnd.uniform(4, 30); b.oval(rnd.uniform(0, 1280), rnd.uniform(0, 720), d, d, 0, 0xffffe8a0, opacity=rnd.uniform(.04, .2))
    still(b)


def card(f):
    """A playing card. Everything on it comes from the game: name, attack, life, its colours and how the monster looks. Inputs: open (bool), kind (0 to 2), lean (-100 to 100), flash (trigger). It comes up when the pointer is over it"""
    b = Scene(f, 'Card', 1000, 860, viewModelId=1)
    ez, out, back = b.ease(), b.ease(.2, .7, .3, 1), b.ease(.3, 1.7, .5, 1)
    look = b.node(500, 430)
    fan = b.node(500, 1030)                      # the cards turn around a point below them, as in a hand
    lift = b.node(0, -600, fan)
    b.glow(8, 26, 620, 760, lift, 0xa0080414)
    turn = b.node(0, 0, lift)
    W, H = 400, 560
    halo = b.box(0, 0, W + 26, H + 26, turn, 0xffffffff, radius=44, opacity=0)
    edge = b.box(0, 0, W, H, turn, gradient=linear(-200, -280, 200, 280, (0, 0xfffff3c4), (.3, 0xffd89a3c), (.5, 0xfffff0b8), (.75, 0xffb8742c), (1, 0xffffe29a)), radius=34)
    front = b.node(0, 0, turn)
    face = b.box(0, 0, W - 26, H - 26, front, radius=24)
    b.paint(face['shape'], 0xff5060c0, bind=(1, 3))
    b.box(0, 0, W - 26, H - 26, front, gradient=linear(0, -267, 0, 267, (0, 0x60ffffff), (.5, 0x00ffffff), (1, 0x80100828)), radius=24)
    frame = b.box(0, -64, 336, 300, front, gradient=radial(0, -20, 260, (0, 0xfffff4d8), (.5, 0xffffc888), (1, 0xffb0528c)), radius=22)
    inside = b.node(0, -64, front)
    b.add('ClippingShape', inside, sourceId=frame['shape'], fillRule=0)
    rays = b.node(0, 30, inside)
    for k in range(12):
        a = k * math.pi / 6
        b.curve([(0, 0, 's'), (math.cos(a - .12) * 320, math.sin(a - .12) * 320, 's'), (math.cos(a + .12) * 320, math.sin(a + .12) * 320, 's')], parent=rays, color=0x48ffffff)
    b.glow(0, 142, 330, 60, inside, 0x90401040)
    m = Monster(b, b.node(0, 146, inside, scaleX=.68, scaleY=.68), look, 1, 4, 5, ez, out)
    b.box(0, -64, 336, 300, front, radius=22, stroke=(7, 0xffffe6a0))
    b.box(0, 128, 352, 62, front, gradient=linear(0, -31, 0, 31, (0, 0xfffffaf0), (1, 0xffe8d0a8)), radius=18, stroke=(5, 0xffa0642c))
    t = b.text(0, 128, [('name', '')], 0, 42, 0xff3a1c40, parent=front, align=2, origin=(.5, .5), bind=(1, 0))
    b.paint(t['style'], 0xff3a1c40, stroke=1.6)
    numbers = []
    for x, prop, c0, c1 in [(-118, 1, 0xffffc43c, 0xffe8481c), (118, 2, 0xffff7c9c, 0xffc01c50)]:
        n = b.node(x, 212, front)
        if x < 0: b.curve([(math.cos(k * math.pi / 8 - math.pi / 2) * (54 if k % 2 == 0 else 40), math.sin(k * math.pi / 8 - math.pi / 2) * (54 if k % 2 == 0 else 40), 's') for k in range(16)], parent=n, gradient=linear(0, -50, 0, 50, (0, c0), (1, c1)), stroke=(6, 0xfffff0c8))
        else: b.curve([(0, -26, 's'), (22, -46), (52, -34), (50, -2), (0, 50, 's'), (-50, -2), (-52, -34), (-22, -46)], parent=n, gradient=linear(0, -50, 0, 50, (0, c0), (1, c1)), stroke=(6, 0xfffff0c8))
        t = b.text(0, -3, [('number', '')], 0, 46, 0xffffffff, parent=n, align=2, origin=(.5, .5), bind=(1, prop))
        b.paint(t['style'], 0xffffffff, stroke=2.4)
        numbers.append(n)
    sheet = b.node(0, 0, front)
    b.add('ClippingShape', sheet, sourceId=face['shape'], fillRule=0)
    shine = b.node(-420, 0, sheet, rotation=.4)
    b.box(0, 0, 70, 1000, shine, gradient=linear(-35, 0, 35, 0, (0, 0x00ffffff), (.5, 0xa0ffffff), (1, 0x00ffffff)))
    rear = b.node(0, 0, turn)
    b.box(0, 0, W - 26, H - 26, rear, gradient=radial(0, 0, 380, (0, 0xff7c4cf0), (.6, 0xff44249c), (1, 0xff24104c)), radius=24)
    for k in range(8): b.curve([(0, -70, 's'), (24, -112), (0, -168, 's'), (-24, -112)], parent=rear, color=0x50ffd27a, rotation=k * math.pi / 4)
    b.box(0, 0, W - 62, H - 62, rear, radius=16, stroke=(5, 0xffe0aa4c))
    b.oval(0, 0, 120, 120, rear, gradient=radial(-16, -20, 80, (0, 0xffffffff), (.7, 0xfff2ecff), (1, 0xffb0a4dc)), stroke=(7, 0xffe0aa4c))
    b.oval(0, 4, 64, 64, rear, 0xffff9a2c); b.oval(0, 4, 36, 44, rear, 0xff1c0c30); b.oval(-12, -10, 16, 16, rear, 0xffffffff)
    area = b.box(0, 0, W, H, lift, 0x00000000, radius=34)
    b.event('Opened')
    m.write('Idle', 'ArmsDown', 'ArmsUp', 'Blink', 'Awake', 'Glad', 'Kind0', 'Kind1', 'Kind2', 'MouthShut', 'MouthAjar', 'MouthWide', 'Still', 'Poke')
    op, sx, sy, rot = 'opacity', 'scaleX', 'scaleY', 'rotation'
    b.animation('Rays', 12, {(rays, N, rot): [(0, 0), (12, math.pi * 2)]}, loop=1)
    b.animation('Closed', .1, {(turn, N, sx): [(0, 1)], (turn, N, sy): [(0, 1)], (front, N, op): [(0, 0)], (rear, N, op): [(0, 1)], (shine, N, 'x'): [(0, -420)]})
    b.animation('Opening', .9, {(turn, N, sx): [(0, 1, ez), (.16, .02, 'hold'), (.17, .02, back), (.42, 1)], (turn, N, sy): [(0, 1, ez), (.16, 1.08, ez), (.42, 1)], (front, N, op): [(0, 0, 'hold'), (.165, 1)], (rear, N, op): [(0, 1, 'hold'), (.165, 0)], (shine, N, 'x'): [(0, -420), (.3, -420, ez), (.9, 420)]})
    b.animation('Open', .1, {(turn, N, sx): [(0, 1)], (turn, N, sy): [(0, 1)], (front, N, op): [(0, 1)], (rear, N, op): [(0, 0)], (shine, N, 'x'): [(0, -420)]})
    b.animation('Closing', .4, {(turn, N, sx): [(0, 1, ez), (.16, .02, 'hold'), (.17, .02, out), (.36, 1)], (front, N, op): [(0, 1, 'hold'), (.165, 0)], (rear, N, op): [(0, 0, 'hold'), (.165, 1)]})
    b.animation('Low', .1, {(lift, N, 'y'): [(0, -600)], (lift, N, sx): [(0, 1)], (lift, N, sy): [(0, 1)]})
    b.animation('High', .1, {(lift, N, 'y'): [(0, -660)], (lift, N, sx): [(0, 1.12)], (lift, N, sy): [(0, 1.12)]})
    b.animation('Dark', .1, {(halo['shape'], S, op): [(0, 0)]})
    b.animation('Flash', .7, {(halo['shape'], S, op): [(0, 1, ez), (.7, 0)], **{(n, N, p): [(0, 1), (.12, 1.5, ez), (.5, 1), (.7, 1)] for n in numbers for p in (sx, sy)}})
    b.animation('LeanLeft', .1, {(fan, N, rot): [(0, -.5)]})
    b.animation('LeanRight', .1, {(fan, N, rot): [(0, .5)]})
    b.machine('Main', {'kind': 0, 'open': False, 'lean': 0, 'flash': None, 'over': False, 'mouth': 0}, [
        {'entry': [('Idle', [])], 'Idle': []},
        {'entry': [('Blink', [])], 'Blink': []},
        {'entry': [('Rays', [])], 'Rays': []},
        {'entry': [('Kind0', [])], 'any': [('Kind0', [('kind', '==', 0)]), ('Kind1', [('kind', '==', 1)]), ('Kind2', [('kind', '==', 2)])], 'Kind0': [], 'Kind1': [], 'Kind2': []},
        {'entry': [('Closed', [])], 'Closed': [('Opening', [('open', True)])], 'Opening': ['event:Opened', ('Open', [], {'exit': .9})], 'Open': [('Closing', [('open', False)])], 'Closing': [('Closed', [], {'exit': .4})]},
        {'entry': [('Low', [])], 'Low': [('High', [('over', True)], {'duration': 140})], 'High': [('Low', [('over', False)], {'duration': 220})]},
        {'entry': [('ArmsDown', [])], 'ArmsDown': [('ArmsUp', [('over', True)], {'duration': 120})], 'ArmsUp': [('ArmsDown', [('over', False)], {'duration': 250})]},
        {'entry': [('Mouth', [])], 'Mouth': {'blend': ('mouth', {'MouthShut': 0, 'MouthAjar': 12, 'MouthWide': 100})}},
        {'entry': [('Dark', [])], 'any': [('Flash', [('flash',)])], 'Dark': [], 'Flash': [('Dark', [], {'exit': .7})]},
        {'entry': [('Lean', [])], 'Lean': {'blend': ('lean', {'LeanLeft': -100, 'LeanRight': 100})}},
    ], [(area['shape'], 'move', [('follow', look)]), (area['shape'], 'enter', [('over', True)]), (area['shape'], 'exit', [('over', False)])])


def monsters(f):
    """After the font"""
    view_model(f, 0, 'Monster', {'tint': 'Color', 'trim': 'Color'}, {'Default': {'tint': 0xff8a5cff, 'trim': 0xff43e8c8}})
    view_model(f, 1, 'Card', {'name': 'String', 'attack': 'String', 'life': 'String', 'face': 'Color', 'tint': 'Color', 'trim': 'Color'}, {'Default': {'name': 'Bobo', 'attack': '3', 'life': '5', 'face': 0xff3c6cf0, 'tint': 0xff8a5cff, 'trim': 0xff43e8c8}})
    monster(f)
    things(f)
    places(f)
    card(f)
