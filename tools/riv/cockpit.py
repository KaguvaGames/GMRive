"""Makes gmrive_cockpit.riv, the living instruments of the demo's first page. Seven artboards, each with the state machine Main:
   Speed    speed 0-100, boost (bool); text value
   Radar    text count; nodes b0 to b11 are the dots, moved by the game
   Shield   shield 0-100, hit (trigger), charging (bool); text value
   Warnings danger, low, lock (bools)
   Robot    mood 0 calm 1 scared 2 happy, hurt (trigger); its eyes follow the pointer; text say
   Target   locked (bool), fire (trigger); text range
   Button   charge 0-100, tint 0-1; event Clicked; text label"""
import math
from board import Board
from dragon import Scene, linear, radial

N, S, C, OP, ROT, SX, SY = 'Node', 'Shape', 'SolidColor', 'opacity', 'rotation', 'scaleX', 'scaleY'
CYAN, ICE, AMBER, RED, GREEN, DARK, GLASS = 0xff39d8ff, 0xffd6f6ff, 0xffffb23e, 0xffff3f4e, 0xff4ff0a0, 0xff07111f, 0xff0c1d33
TAU = math.tau


def alpha(c, a): return int(a * 255) << 24 | c & 0xffffff


def screen(b, w, h, top=0xff123252, low=0xff050d1a):
    """The glass every instrument sits on"""
    b.box(w / 2, h / 2, w, h, gradient=radial(0, -h * .08, max(w, h) * .62, (0, top), (1, low)))


def arc(b, parent, r, width, start, sweep, color=None, gradient=None, x=0, y=0, **p):
    """Part of a ring as a polyline of curves: start and sweep in degrees, 0 is up, clockwise. Returns the numbers of its parts"""
    n = max(2, math.ceil(abs(sweep) / 30)); pts = []
    s = b.add('Shape', parent, x=x, y=y, **p); path = b.add('PointsPath', s, isClosed=False); step = math.radians(sweep / n); d = 4 / 3 * math.tan(step / 4) * r
    for i in range(n + 1):
        a = math.radians(start - 90) + step * i; t = a + math.pi / 2
        b.add('CubicDetachedVertex', path, x=math.cos(a) * r, y=math.sin(a) * r, inRotation=t + math.pi, inDistance=d, outRotation=t, outDistance=d)
    st, c = b.paint(s, color, stroke=width, gradient=gradient)
    return {'shape': s, 'stroke': st, 'color': c}


def ticks(b, x, y, r, n, start, sweep, long=16, every=5, color=ICE):
    for i in range(n + 1):
        a = math.radians(start - 90 + sweep * i / n); big = i % every == 0; q = r - (long if big else long * .55)
        b.shape(x, y, points=[(math.cos(a) * r, math.sin(a) * r), (math.cos(a) * q, math.sin(a) * q)], closed=False, stroke=(4 if big else 2, alpha(color, .9 if big else .4)))


def number(b, x, y, size, name, text, color=0xffffffff, width=300, parent=0):
    return b.text(x, y, [(name, text)], 0, size, color, parent=parent, align=2, width=width, origin=(.5, .5))


def speed(f):
    b = Scene(f, 'Speed', 480, 480); ez = b.ease()
    screen(b, 480, 480)
    hot = b.glow(240, 240, 470, 470, 0, 0xc0ff7a1e, opacity=0)
    arc(b, 0, 196, 26, -130, 260, 0xff0a2036, x=240, y=240)
    bar = arc(b, 0, 196, 26, -130, 260, gradient=linear(-190, 0, 190, 0, (0, 0xff2f8cff), (.45, 0xff39e0ff), (.72, 0xffffc13e), (1, 0xffff4050)), x=240, y=240)
    trim = b.add('TrimPath', bar['stroke'], start=0, end=0, modeValue=1)
    ticks(b, 240, 240, 172, 40, -130, 260)
    for i in range(6):
        a = math.radians(-130 - 90 + 52 * i); number(b, 240 + math.cos(a) * 126, 240 + math.sin(a) * 126, 25, None, str(i * 2), alpha(ICE, .85), 60)
    needle = b.node(240, 240)
    b.shape(0, 0, needle, points=[(-9, 24), (-4, -168), (0, -178), (4, -168), (9, 24)], gradient=linear(-9, 0, 9, 0, (0, 0xffffffff), (.5, 0xffff8a5a), (1, 0xffd02840)))
    b.oval(240, 240, 74, 74, gradient=radial(-8, -12, 60, (0, 0xff4a6e9c), (1, 0xff0a1728)), stroke=(4, 0xff6fa6d8))
    number(b, 240, 372, 74, 'value', '0'); number(b, 240, 424, 22, None, 'KM / S', alpha(CYAN, .9))
    wings = []
    for i in range(3):
        w = b.node(240, 188 - i * 20, opacity=0); wings.append(w)
        b.shape(0, 0, w, points=[(-20, 9), (0, -8), (20, 9)], closed=False, stroke=(8, AMBER))
    b.animation('Slow', .1, {(needle, N, ROT): [(0, math.radians(-130))], (trim, 'TrimPath', 'end'): [(0, .001)]})
    b.animation('Fast', .1, {(needle, N, ROT): [(0, math.radians(130))], (trim, 'TrimPath', 'end'): [(0, 1)]})
    b.animation('Cruise', .1, {(hot['shape'], S, OP): [(0, 0)], **{(w, N, OP): [(0, 0)] for w in wings}})
    b.animation('Boost', .6, {(hot['shape'], S, OP): [(0, .55, ez), (.3, .8, ez), (.6, .55)], **{(w, N, OP): [(0, .15), (.12 + i * .12, 1), (.6, .15)] for i, w in enumerate(wings)}}, loop=1)
    b.machine('Main', {'speed': 0, 'boost': False}, [{'entry': [('Go', [])], 'Go': {'blend': ('speed', {'Slow': 0, 'Fast': 100})}},
        {'entry': [('Cruise', [])], 'Cruise': [('Boost', [('boost', True)], {'duration': 250})], 'Boost': [('Cruise', [('boost', False)], {'duration': 500})]}])


def radar(f):
    b = Scene(f, 'Radar', 480, 480); ez = b.ease()
    screen(b, 480, 480, 0xff0d3f48, 0xff040f14)
    for r, a in ((206, .75), (138, .35), (70, .35)): b.oval(240, 240, r * 2, r * 2, stroke=(3 if r > 200 else 2, alpha(GREEN, a)))
    for a in range(0, 180, 45): b.shape(240, 240, points=[(math.cos(math.radians(a)) * 206, math.sin(math.radians(a)) * 206), (-math.cos(math.radians(a)) * 206, -math.sin(math.radians(a)) * 206)], closed=False, stroke=(1.5, alpha(GREEN, .2)))
    ticks(b, 240, 240, 206, 72, 0, 360, 12, 6, GREEN)
    sweep = b.node(240, 240); k = 22
    for i in range(k):                      # a wedge that fades: thin slices, each a little weaker
        a0, a1 = math.radians(-90 - i * 3.6), math.radians(-90 - (i + 1) * 3.6 - .25)
        b.shape(0, 0, sweep, alpha(GREEN, .42 * (1 - i / k) ** 1.6), points=[(0, 0), (math.cos(a0) * 204, math.sin(a0) * 204), (math.cos(a1) * 204, math.sin(a1) * 204)])
    b.shape(0, 0, sweep, points=[(0, 0), (0, -204)], closed=False, stroke=(3, 0xffb6ffdc))
    keys = {}
    for i in range(12):
        n = b.node(240, 240, name=f'b{i}', scaleX=0, scaleY=0)
        ring = b.oval(0, 0, 26, 26, n, stroke=(3, RED))
        b.shape(0, 0, n, RED, points=[(0, -9), (9, 0), (0, 9), (-9, 0)])
        t = (i * .37) % 1.2
        for q in (SX, SY): keys[(ring['shape'], S, q)] = [(0, .5 + t / 1.2 * 1.3), (1.2 - t, 1.8), (1.2 - t + .01, .5), (1.2, .5 + t / 1.2 * 1.3)]
        keys[(ring['shape'], S, OP)] = [(0, 1 - t / 1.2), (1.2 - t, 0), (1.2 - t + .01, 1), (1.2, 1 - t / 1.2)]
    b.shape(240, 240, color=0xffeafff6, points=[(0, -16), (11, 13), (0, 6), (-11, 13)])
    b.box(240, 452, 150, 34, color=0xd0062028, radius=10, stroke=(2, alpha(GREEN, .6)))
    number(b, 240, 452, 23, 'count', 'CLEAR', GREEN, 150)
    b.animation('Sweep', 2.8, {(sweep, N, ROT): [(0, 0), (2.8, TAU)]}, loop=1); b.animation('Pulse', 1.2, keys, loop=1)
    b.machine('Main', {}, [{'entry': [('Sweep', [])], 'Sweep': []}, {'entry': [('Pulse', [])], 'Pulse': []}])


def shield(f):
    b = Scene(f, 'Shield', 480, 480); ez = b.ease(); n = 10
    screen(b, 480, 480)
    allof = b.node(240, 226)
    glow = b.glow(0, 0, 440, 440, allof, 0x9039d8ff)
    for i in range(n): arc(b, allof, 186, 24, 5.5 + i * 36, 25, 0xff0c2440)
    segs = [arc(b, allof, 186, 24, 5.5 + i * 36, 25, CYAN) for i in range(n)]
    thin = b.oval(0, 0, 318, 318, allof, stroke=(2, alpha(CYAN, .5)))
    # the ship from above
    ship = b.node(0, -4, allof)
    hull = linear(-60, 0, 60, 0, (0, 0xff7f9cc0), (.5, 0xffeef6ff), (1, 0xff6c88ac)); line = (3, 0xff14263c)
    for s in (-1, 1):
        b.shape(0, 0, ship, points=[(s * 20, -6, 4), (s * 104, 52, 6), (s * 104, 78, 6), (s * 22, 62, 4)], gradient=linear(0, 0, s * 104, 60, (0, 0xffb4c8e0), (1, 0xff4b6688)), stroke=line)
        b.shape(0, 0, ship, points=[(s * 92, 30, 3), (s * 104, 30, 3), (s * 104, 84, 3), (s * 92, 84, 3)], color=0xffe23a4a, stroke=line)
        b.shape(0, 0, ship, points=[(s * 12, 70, 3), (s * 34, 64, 3), (s * 32, 92, 3), (s * 14, 92, 3)], color=0xff33465e, stroke=line)
    b.curve([(0, -112, 's'), (20, -60), (30, 10), (24, 74), (0, 84), (-24, 74), (-30, 10), (-20, -60)], parent=ship, gradient=hull, stroke=line)
    b.curve([(0, -62), (12, -36), (10, -8), (0, 0), (-10, -8), (-12, -36)], parent=ship, gradient=linear(0, -62, 0, 0, (0, 0xff8ff0ff), (1, 0xff1668a8)), stroke=line)
    flames = [b.curve([(-8, 0, 's'), (0, 44, 's'), (8, 0, 's')], x=s * 23, y=92, parent=ship, gradient=linear(0, 0, 0, 44, (0, 0xffe8fbff), (.4, 0xff39c8ff), (1, 0x0039c8ff))) for s in (-1, 1)]
    # cracks: glowing red lines over the ship when the shield is low
    crack = b.node(0, 0, allof, opacity=0)
    for q in ([(-52, -120), (-30, -86), (-44, -58), (-14, -34), (-26, -8)], [(88, -76), (56, -52), (62, -24), (30, -10), (36, 24), (14, 40)], [(-96, 40), (-60, 36), (-48, 60), (-18, 52)], [(20, 112), (24, 84), (6, 66)]):
        b.shape(0, 0, crack, points=q, closed=False, stroke=(11, alpha(RED, .3))); b.shape(0, 0, crack, points=q, closed=False, stroke=(4, 0xffff8a7a))
    flash = b.oval(0, 0, 400, 400, allof, gradient=radial(0, 0, 200, (0, 0x00ffffff), (.7, 0x60ff6a5a), (1, 0x00ff3040)), opacity=0)
    wave = b.oval(0, 0, 330, 330, allof, stroke=(10, 0xff9af4ff), opacity=0)
    number(b, 240, 452, 46, 'value', '100 %')
    keys = {q: {} for q in range(n + 1)}
    for q in range(n + 1):
        col = CYAN if q > 5 else AMBER if q > 3 else RED
        for i, s in enumerate(segs):
            keys[q][(s['color'], C, 'colorValue')] = [(0, col)]; keys[q][(s['shape'], S, OP)] = [(0, 1 if i < q else 0)]
        keys[q][(crack, N, OP)] = [(0, max(0, 1 - q / 5))]; keys[q][(glow['shape'], S, OP)] = [(0, q / n)]
        b.animation(f'L{q}', .1, keys[q])
    b.animation('Fly', .3, {(x['shape'], S, SY): [(0, .8, ez), (.15, 1.2, ez), (.3, .8)] for x in flames}, loop=1)
    b.animation('Rest', .1, {(allof, N, 'x'): [(0, 240)], (flash['shape'], S, OP): [(0, 0)]})
    b.animation('Hit', .6, {(allof, N, 'x'): [(0, 240), (.05, 222), (.12, 256), (.2, 229), (.3, 247), (.42, 237), (.6, 240)], (flash['shape'], S, OP): [(0, 1, ez), (.6, 0)]})
    b.animation('Still', .1, {(wave['shape'], S, OP): [(0, 0)]})
    b.animation('Charge', .9, {(wave['shape'], S, OP): [(0, 0), (.2, .9), (.9, 0)], (wave['shape'], S, SX): [(0, .1), (.9, 1.15)], (wave['shape'], S, SY): [(0, .1), (.9, 1.15)]}, loop=1)
    b.machine('Main', {'shield': 100, 'hit': None, 'charging': False}, [{'entry': [('Level', [])], 'Level': {'blend': ('shield', {f'L{q}': q * 100 / n for q in range(n + 1)})}},
        {'entry': [('Fly', [])], 'Fly': []}, {'entry': [('Rest', [])], 'any': [('Hit', [('hit',)])], 'Rest': [], 'Hit': [('Rest', [], {'exit': .6})]},
        {'entry': [('Still', [])], 'Still': [('Charge', [('charging', True)])], 'Charge': [('Still', [('charging', False)], {'duration': 200})]}])


def warnings(f):
    b = Scene(f, 'Warnings', 900, 200); ez = b.ease()
    b.box(450, 100, 900, 200, gradient=linear(0, 0, 0, 200, (0, 0xff0c1a2c), (1, 0xff050b14)))
    machine, inputs = [], {'danger': False, 'low': False, 'lock': False}
    for i, (key, label, col) in enumerate((('danger', 'IMPACT', RED), ('low', 'SHIELD', AMBER), ('lock', 'TARGET', GREEN))):
        c = b.node(153 + i * 297, 100)
        b.box(0, 0, 274, 156, c, 0xff0e1b2c, radius=22, stroke=(3, 0xff27405e))
        lit = b.node(0, 0, c, opacity=.12)
        b.glow(0, 0, 330, 220, lit, alpha(col, .8)); b.box(0, 0, 274, 156, lit, alpha(col, .3), radius=22, stroke=(6, col))
        icon = b.node(0, -26, lit)
        if i == 0:
            b.shape(0, 0, icon, points=[(0, -36, 6), (42, 34, 6), (-42, 34, 6)], stroke=(8, 0xffffffff)); b.box(0, 4, 8, 24, icon, 0xffffffff, radius=4); b.oval(0, 24, 9, 9, icon, 0xffffffff)
        elif i == 1: b.curve([(0, -38, 's'), (34, -26, 's'), (30, 10), (0, 36, 's'), (-30, 10), (-34, -26, 's')], parent=icon, stroke=(8, 0xffffffff)); b.shape(0, 0, icon, points=[(4, -26), (-9, -2), (8, 2), (-4, 24)], closed=False, stroke=(6, 0xffffffff))
        else:
            b.oval(0, 0, 50, 50, icon, stroke=(7, 0xffffffff))
            for a in range(4): b.shape(0, 0, b.node(0, 0, icon, rotation=a * TAU / 4), points=[(0, -14), (0, -38)], closed=False, stroke=(7, 0xffffffff))
        number(b, 0, 50, 30, None, label, 0xffffffff, 260, lit)
        machine.append((key, lit, icon))
    for key, lit, icon in machine:
        b.animation('Off_' + key, .1, {(lit, N, OP): [(0, .12)], (icon, N, SX): [(0, 1)], (icon, N, SY): [(0, 1)]})
        p = 1 if key != 'lock' else 1.6
        b.animation('On_' + key, p, {(lit, N, OP): [(0, 1, ez), (p / 2, .55, ez), (p, 1)], **{(icon, N, q): [(0, 1.15, ez), (p / 2, .95, ez), (p, 1.15)] for q in (SX, SY)}}, loop=1)
    b.machine('Main', inputs, [{'entry': [('Off_' + k, [])], 'Off_' + k: [('On_' + k, [(k, True)], {'duration': 90})], 'On_' + k: [('Off_' + k, [(k, False)], {'duration': 350})]} for k, _, _ in machine])


def robot(f):
    b = Scene(f, 'Robot', 480, 480); ez = b.ease()
    screen(b, 480, 480, 0xff3a3f8c, 0xff0d1030)
    look = b.node(240, 220)
    for i in range(4): b.oval(240, 250, 300 + i * 90, 300 + i * 90, stroke=(2, alpha(0xff9aa8ff, .16)))
    line = (5, 0xff1a2036)
    bob = b.node(240, 262)
    body = b.node(0, 104, bob)
    b.curve([(-128, 110, 's'), (-108, 10), (-46, -24), (46, -24), (108, 10), (128, 110, 's')], parent=body, gradient=linear(-120, 0, 120, 0, (0, 0xffff9a3e), (.5, 0xffffc46a), (1, 0xffd86a1c)), stroke=line)
    b.oval(0, 44, 50, 50, body, 0xff1c2946, stroke=(5, 0xffeef4ff)); heart = b.oval(0, 44, 26, 26, body, 0xff6ff0ff)
    b.box(0, -28, 60, 30, body, 0xff43506e, radius=8, stroke=line)
    head = b.node(0, 10, bob)
    ant = b.node(0, -176, head)
    b.shape(0, 0, ant, points=[(0, 26), (0, -22)], closed=False, stroke=(8, 0xff5a6884)); b.glow(0, -34, 90, 90, ant, 0xb0ff5a6a); bulb = b.oval(0, -34, 32, 32, ant, 0xffff5a6a, stroke=line)
    for s in (-1, 1): b.box(s * 146, -62, 34, 86, head, gradient=linear(-17, 0, 17, 0, (0, 0xffffb45a), (1, 0xffd86a1c)), radius=14, stroke=line)
    turn = b.follow(0, 0, head, 7, look)
    b.box(0, -62, 276, 206, turn, gradient=linear(0, -100, 0, 100, (0, 0xffffffff), (.6, 0xffdfe8f6), (1, 0xffa4b4d0)), radius=70, stroke=line)
    b.curve([(-100, -92), (-60, -112), (0, -116), (60, -112), (100, -92)], y=-42, parent=turn, closed=False, stroke=(9, 0xccffffff))
    face = b.follow(0, 0, turn, 7, look)
    b.box(0, -56, 224, 146, face, gradient=linear(0, -70, 0, 70, (0, 0xff101a34), (1, 0xff1c2f58)), radius=48, stroke=(5, 0xff2c3c60))
    eyes, faces = b.follow(0, -70, face, 16, look), {}
    def expression(name): faces[name] = b.node(0, 0, eyes, opacity=1 if name == 'Calm' else 0); return faces[name]
    k = expression('Calm'); lids = []
    for s in (-1, 1): e = b.node(s * 46, 0, k); lids.append(e); b.glow(0, 0, 96, 110, e, 0x8039d8ff); b.box(0, 0, 34, 50, e, 0xff7fefff, radius=16); b.oval(6, -12, 10, 12, e, 0xffffffff)
    b.curve([(-20, 42), (0, 50), (20, 42)], parent=k, closed=False, stroke=(7, 0xff7fefff))
    k = expression('Scared'); wob = []
    for s in (-1, 1): b.oval(s * 48, -4, 66, 72, k, stroke=(8, 0xffffe07a)); w = b.oval(s * 48, -4, 18, 18, k, 0xffffe07a); wob.append(w['shape'])
    b.shape(0, 0, k, points=[(-34, 50, 4), (-20, 40, 4), (-7, 50, 4), (7, 40, 4), (20, 50, 4), (34, 40, 4)], closed=False, stroke=(7, 0xffffe07a))
    k = expression('Happy')
    for s in (-1, 1): b.glow(s * 48, 0, 100, 90, k, 0x704ff0a0); b.curve([(-24, 14), (0, -16), (24, 14)], x=s * 48, parent=k, closed=False, stroke=(11, 0xff8affc4))
    b.curve([(-30, 32, 's'), (30, 32, 's'), (18, 54), (0, 60), (-18, 54)], parent=k, color=0xff8affc4)
    k = expression('Hurt')
    for s in (-1, 1):
        for q in (-1, 1): b.shape(s * 48, 0, k, points=[(-20, -20 * q), (20, 20 * q)], closed=False, stroke=(10, 0xffff7a86))
    b.oval(0, 46, 26, 22, k, stroke=(7, 0xffff7a86))
    drops = []
    for x, y in ((-126, -150), (130, -136)):
        d = b.node(x, y, head, opacity=0); drops.append(d); b.curve([(0, -22, 's'), (11, 2), (0, 13), (-11, 2)], parent=d, color=0xff9ae6ff, stroke=(3, 0xff3a78b8))
    b.box(240, 446, 420, 46, color=0xd8080f24, radius=14, stroke=(2, 0x809aa8ff))
    number(b, 240, 446, 27, 'say', 'All good, captain', 0xffffffff, 412)
    area = b.shape(240, 240, color=0x00000000, rect=(480, 480))
    b.animation('Idle', 3, {(bob, N, 'y'): [(0, 262, ez), (1.5, 254, ez), (3, 262)], (head, N, ROT): [(0, -.02, ez), (1.5, .02, ez), (3, -.02)], (heart['shape'], S, OP): [(0, 1, ez), (1.5, .5, ez), (3, 1)]}, loop=1)
    b.animation('Panic', .36, {(bob, N, 'y'): [(0, 264, ez), (.18, 258, ez), (.36, 264)], (head, N, ROT): [(0, -.05, ez), (.18, .05, ez), (.36, -.05)], (heart['shape'], S, OP): [(0, 1)]}, loop=1)
    b.animation('Dance', .7, {(bob, N, 'y'): [(0, 268, ez), (.175, 236, ez), (.35, 268, ez), (.525, 236, ez), (.7, 268)], (head, N, ROT): [(0, -.13, ez), (.35, .13, ez), (.7, -.13)], (heart['shape'], S, OP): [(0, 1)]}, loop=1)
    def show(n): return {(v, N, OP): [(0, 1 if q == n else 0)] for q, v in faces.items()}
    dry = {(d, N, OP): [(0, 0)] for d in drops}
    for n in faces: b.animation(n, .1, {**show(n), **(dry if n != 'Scared' else {(d, N, OP): [(0, 1)] for d in drops})})
    b.animation('Blink', 3.4, {(e, N, SY): [(0, 1), (2.9, 1), (2.98, .08), (3.06, 1), (3.4, 1)] for e in lids}, loop=1)
    b.animation('Small', .5, {**{(d, N, 'y'): [(0, y), (.5, y + 34)] for d, y in zip(drops, (-150, -136))}, **{(w, S, 'x'): [(0, s * 48 - 3), (.12, s * 48 + 4), (.25, s * 48 - 4), (.37, s * 48 + 2), (.5, s * 48 - 3)] for w, s in zip(wob, (-1, 1))}, (ant, N, ROT): [(0, -.12, ez), (.25, .12, ez), (.5, -.12)]}, loop=1)
    fade = {'duration': 120}
    moods = {m: [('Hurt', [('hurt',)])] + [(o, [('mood', '==', i)], fade) for i, o in enumerate(('Calm', 'Scared', 'Happy')) if o != m] for m in ('Calm', 'Scared', 'Happy')}
    ways = {m: [(o, [('mood', '==', i)], {'duration': 200}) for i, o in enumerate(('Idle', 'Panic', 'Dance')) if o != m] for m in ('Idle', 'Panic', 'Dance')}
    b.machine('Main', {'mood': 0, 'hurt': None}, [{'entry': [('Idle', [])], **ways}, {'entry': [('Calm', [])], **moods, 'Hurt': [('Calm', [], {'exit': .1, 'duration': 700})]},
        {'entry': [('Blink', [])], 'Blink': []}, {'entry': [('Small', [])], 'Small': []}], [(area['shape'], 'move', [('follow', look)])])


def target(f):
    b = Scene(f, 'Target', 600, 600); ez = b.ease()
    whole = b.node(300, 300)
    outer, inner = b.node(0, 0, whole), b.node(0, 0, whole)
    cold, hot = [], []
    for i in range(3): cold.append(arc(b, outer, 220, 7, i * 120 + 12, 74, CYAN)); arc(b, outer, 240, 2, i * 120, 100, alpha(CYAN, .5))
    for i in range(4):
        c = b.node(0, 0, inner, rotation=i * TAU / 4)
        hot.append(b.shape(0, 0, c, points=[(-150, -96), (-150, -150), (-96, -150)], closed=False, stroke=(12, CYAN)))
        b.shape(0, 0, c, points=[(0, -168), (0, -190)], closed=False, stroke=(5, alpha(ICE, .8)))
    b.oval(0, 0, 10, 10, whole, 0xffffffff)
    tag = b.node(0, 0, whole, opacity=0)
    b.box(0, 268, 330, 50, tag, 0xc0300a12, radius=12, stroke=(3, 0xffff6a5a)); number(b, 0, 268, 32, 'range', 'LOCK', 0xffffffff, 320, tag)
    shot = b.oval(0, 0, 300, 300, whole, stroke=(14, 0xffffffff), opacity=0)
    cols = lambda c: {**{(x['color'], C, 'colorValue'): [(0, c)] for x in cold}, **{(x['stroke_color'], C, 'colorValue'): [(0, c)] for x in hot}}
    b.animation('Turn', 6, {(outer, N, ROT): [(0, 0), (6, TAU)]}, loop=1)
    b.animation('Seek', .1, {**cols(CYAN), (inner, N, ROT): [(0, .6)], (inner, N, SX): [(0, 1.35)], (inner, N, SY): [(0, 1.35)], (tag, N, OP): [(0, 0)], (whole, N, OP): [(0, .55)]})
    b.animation('Locked', .1, {**cols(0xffff5a4a), (inner, N, ROT): [(0, 0)], (inner, N, SX): [(0, .8)], (inner, N, SY): [(0, .8)], (tag, N, OP): [(0, 1)], (whole, N, OP): [(0, 1)]})
    b.animation('Rest', .1, {(shot['shape'], S, OP): [(0, 0)]})
    b.animation('Fire', .5, {(shot['shape'], S, OP): [(0, 1), (.5, 0)], (shot['shape'], S, SX): [(0, .2, ez), (.5, 1.8)], (shot['shape'], S, SY): [(0, .2, ez), (.5, 1.8)]})
    b.machine('Main', {'locked': False, 'fire': None}, [{'entry': [('Turn', [])], 'Turn': []}, {'entry': [('Seek', [])], 'Seek': [('Locked', [('locked', True)], {'duration': 260})], 'Locked': [('Seek', [('locked', False)], {'duration': 260})]},
        {'entry': [('Rest', [])], 'any': [('Fire', [('fire',)])], 'Rest': [], 'Fire': [('Rest', [], {'exit': .5})]}])


def button(f):
    b = Scene(f, 'Button', 300, 300); ez = b.ease()
    b.box(150, 150, 300, 300, gradient=radial(0, 0, 210, (0, 0xff14243a), (1, 0xff070d18)))
    ring = b.node(150, 150)
    b.oval(0, 0, 250, 250, ring, stroke=(16, 0xff101c2e))
    a = arc(b, ring, 125, 16, 0, 359.9, AMBER); trim = b.add('TrimPath', a['stroke'], start=0, end=0, modeValue=1)
    cap = b.node(150, 150)
    shade = b.oval(0, 8, 204, 204, cap, 0xff04070e)
    glow = b.glow(0, 0, 320, 320, cap, 0x90ffb23e)
    top = b.node(0, 0, cap)
    warm, cool = b.node(0, 0, top), b.node(0, 0, top, opacity=0)
    b.oval(0, 0, 196, 196, warm, gradient=radial(-30, -50, 150, (0, 0xffffe2a0), (.5, 0xffffa42e), (1, 0xffc05a10)), stroke=(5, 0xfffff0cc))
    b.oval(0, 0, 196, 196, cool, gradient=radial(-30, -50, 150, (0, 0xffc8f8ff), (.5, 0xff36bcff), (1, 0xff1058b8)), stroke=(5, 0xffe0faff))
    b.curve([(-62, -34), (-36, -66), (0, -78), (36, -66), (62, -34)], parent=top, closed=False, stroke=(9, 0x90ffffff))
    dark = b.oval(0, 0, 200, 200, top, 0xa0060a14)
    b.box(0, 8, 172, 58, top, 0xd0101828, radius=29)
    number(b, 0, 8, 42, 'label', 'BOOST', 0xffffffff, 190, top)
    area = b.oval(150, 150, 250, 250, color=0x00000000)
    b.event('Clicked')
    b.animation('Empty', .1, {(trim, 'TrimPath', 'end'): [(0, .001)], (dark['shape'], S, OP): [(0, 1)], (glow['shape'], S, OP): [(0, 0)]})
    b.animation('Nearly', .1, {(trim, 'TrimPath', 'end'): [(0, .99)], (dark['shape'], S, OP): [(0, .8)], (glow['shape'], S, OP): [(0, 0)]})
    b.animation('Full', .1, {(trim, 'TrimPath', 'end'): [(0, 1)], (dark['shape'], S, OP): [(0, 0)], (glow['shape'], S, OP): [(0, 1)]})
    b.animation('Warm', .1, {(cool, N, OP): [(0, 0)], (warm, N, OP): [(0, 1)], (a['color'], C, 'colorValue'): [(0, AMBER)]})
    b.animation('Cool', .1, {(cool, N, OP): [(0, 1)], (warm, N, OP): [(0, 0)], (a['color'], C, 'colorValue'): [(0, CYAN)]})
    def size(v, y): return {(top, N, SX): [(0, v)], (top, N, SY): [(0, v)], (top, N, 'y'): [(0, y)]}
    b.animation('Up', .1, size(1, 0)); b.animation('Over', .1, size(1.05, -4)); b.animation('Down', .1, size(.93, 9))
    b.machine('Main', {'charge': 100, 'tint': 0, 'over': False, 'down': False}, [{'entry': [('Fill', [])], 'Fill': {'blend': ('charge', {'Empty': 0, 'Nearly': 99, 'Full': 100})}},
        {'entry': [('Colour', [])], 'Colour': {'blend': ('tint', {'Warm': 0, 'Cool': 1})}},
        {'entry': [('Up', [])], 'Up': [('Down', [('down', True)], {'duration': 50}), ('Over', [('over', True)], {'duration': 120})], 'Over': [('Down', [('down', True)], {'duration': 50}), ('Up', [('over', False)], {'duration': 160})], 'Down': [('Up', [('down', False)], {'duration': 160})]}],
        [(area['shape'], 'enter', [('over', True)]), (area['shape'], 'exit', [('over', False), ('down', False)]), (area['shape'], 'down', [('down', True), 'event:Clicked']), (area['shape'], 'up', [('down', False)])])


def cockpit(f):
    for make in (speed, radar, shield, warnings, robot, target, button): make(f)
