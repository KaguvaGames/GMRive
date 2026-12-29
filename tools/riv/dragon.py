"""Makes gmrive_dragon.riv, the scene of the demo's first page: a dragon on its treasure, drawn here in code.
   State machine Main. Inputs: fire (trigger), stare (bool: it holds its breath and doesn't blink). Events: Flame (it begins), Lit (both bowls burn).
   Everything follows the pointer a little, the parts in front more than those behind: so the head seems to turn."""
import math, random
from board import Board


class Scene(Board):
    def curve(self, pts, x=0, y=0, parent=0, color=None, gradient=None, stroke=None, closed=True, soft=1.0, **p):
        """A smooth line through points (x, y) or (x, y, 's') for a sharp corner"""
        s = self.add('Shape', parent, x=x, y=y, **p)
        path = self.add('PointsPath', s, isClosed=closed)
        n = len(pts)
        for i, q in enumerate(pts):
            a, b = pts[(i - 1) % n] if closed or i else q, pts[(i + 1) % n] if closed or i < n - 1 else q
            if len(q) > 2: self.add('StraightVertex', path, x=q[0], y=q[1], radius=0); continue
            t = math.atan2(b[1] - a[1], b[0] - a[0])
            d1, d2 = math.hypot(q[0] - a[0], q[1] - a[1]) * .36 * soft, math.hypot(b[0] - q[0], b[1] - q[1]) * .36 * soft
            self.add('CubicDetachedVertex', path, x=q[0], y=q[1], inRotation=t + math.pi, inDistance=d1, outRotation=t, outDistance=d2)
        r = {'shape': s}
        self.fill(s, r, color, gradient, stroke)
        return r

    def glow(self, x, y, w, h, parent, color, **p):
        """A soft light: a gradient that fades out (Rive's Feather is not drawn on every graphics card)"""
        a, c = color >> 24, color & 0xffffff
        n = self.node(x, y, parent, scaleX=w / 200, scaleY=h / 200)
        return self.oval(0, 0, 200, 200, n, gradient=radial(0, 0, 100, *[(k / 6, int(a * (1 - k / 6) ** 1.8) << 24 | c) for k in range(7)]), **p)

    def fill(self, s, r, color=None, gradient=None, stroke=None):
        if color is not None or gradient: r['paint'], r['color'] = self.paint(s, color, gradient=gradient)
        if stroke: r['stroke'], r['stroke_color'] = self.paint(s, stroke[1], stroke=stroke[0])

    def oval(self, x, y, w, h, parent=0, color=None, gradient=None, stroke=None, **p):
        s = self.add('Shape', parent, x=x, y=y, **p)
        self.add('Ellipse', s, width=w, height=h)
        r = {'shape': s}
        self.fill(s, r, color, gradient, stroke)
        return r

    def box(self, x, y, w, h, parent=0, color=None, gradient=None, stroke=None, radius=0, **p):
        s = self.add('Shape', parent, x=x, y=y, **p)
        self.add('Rectangle', s, width=w, height=h, cornerRadiusTL=radius, linkCornerRadius=True)
        r = {'shape': s}
        self.fill(s, r, color, gradient, stroke)
        return r

    def follow(self, x, y, parent, far, look):
        """A node that moves with the pointer, at most `far`"""
        base = self.node(x, y, parent)
        n = self.node(0, 0, base)
        self.add('TranslationConstraint', n, targetId=look, strength=far / 420, doesCopy=True, doesCopyY=True)
        self.add('DistanceConstraint', n, targetId=base, distance=far, modeValue=0)
        return n


def radial(x, y, r, *stops): return ('radial', x, y, x + r, y, list(stops))
def linear(x1, y1, x2, y2, *stops): return ('linear', x1, y1, x2, y2, list(stops))


def dragon(f):
    b = Scene(f, 'Dragon', 1280, 720)
    rnd = random.Random(7)
    ez, out = b.ease(), b.ease(.2, .7, .3, 1)
    look = b.node(640, 330, name='look')
    keys = {'Breathe': {}, 'Air': {}, 'Blink': {}, 'Burn': {}, 'Cold': {}, 'Lit': {}, 'Fire': {}, 'Stare': {}}
    N, S = 'Node', 'Shape'

    def swing(name, obj, prop, a, c, seconds, start=0.0, cls=N):
        """There and back, a whole number of times in the animation (8 seconds)"""
        keys[name][(obj, cls, prop)] = k = []
        t = 0
        while t < 8 - 1e-6: k += [(t, a, ez), (t + seconds / 2, c, ez)]; t += seconds
        k.append((8, a))

    # ---- the sky
    b.box(640, 360, 1500, 860, gradient=linear(0, -400, 0, 330, (0, 0xff0a0a2c), (.38, 0xff2a1a63), (.68, 0xff8a2f7c), (1, 0xffff8a5e)))
    twinkle = [b.node() for _ in range(3)]
    for i in range(70):
        x, y, r = rnd.uniform(-20, 1300), rnd.uniform(-10, 380), rnd.choice([1.6, 2, 2.6, 3.6])
        b.oval(x, y, r, r, twinkle[i % 3], 0xffffffff, opacity=rnd.uniform(.4, 1))
    for i, n in enumerate(twinkle): swing('Air', n, 'opacity', 1 if i != 1 else .3, .3 if i != 1 else 1, [2, 4, 8 / 3][i])
    moon = b.follow(640, 262, 0, 7, look)
    b.glow(0, 0, 1000, 1000, moon, 0xd0ffb890)
    b.oval(0, 0, 452, 452, moon, gradient=radial(-60, -70, 330, (0, 0xfffffbe6), (.55, 0xffffe3a8), (1, 0xffffb676)))
    for x, y, r in [(-130, -60, 64), (-60, -150, 40), (120, -110, 54), (150, 30, 80), (-150, 60, 46), (40, -170, 24), (176, -60, 22), (-96, 130, 60)]:
        b.oval(x, y, r, r * .94, moon, 0x2ec46a4a)
        b.oval(x + r * .05, y + r * .07, r * .84, r * .78, moon, 0x40fff0c0)
    clouds = []
    for x, y, s, o in [(150, 230, 1.2, .55), (1090, 190, 1.4, .5), (930, 330, .9, .5), (330, 340, 1, .45)]:
        c = b.node(x, y, scaleX=s, scaleY=s * .8, opacity=o)
        for dx, dy, w, h in [(0, 0, 230, 34), (-50, -14, 120, 40), (30, -22, 130, 50), (90, 4, 120, 24)]: b.box(dx, dy, w, h * .7, c, 0xffd8608c, radius=h * .35)
        clouds.append((c, x))
    for i, (c, x) in enumerate(clouds): swing('Air', c, 'x', x - 26, x + 26, 8)

    # ---- mountains, and the castle of those who would like their gold back
    far = b.follow(640, 360, 0, 11, look)
    b.curve([(-720, 330, 's'), (-720, 90), (-600, 20, 's'), (-520, 80), (-430, -10, 's'), (-330, 90), (-210, 40, 's'), (-90, 120), (60, 70, 's'), (190, 120), (330, 10, 's'), (420, 70), (520, -20, 's'), (640, 80), (720, 50), (720, 330, 's')],
            parent=far, gradient=linear(0, -20, 0, 250, (0, 0xff7a3580), (1, 0xffd8607c)))
    near = b.follow(640, 360, 0, 17, look)
    b.curve([(-740, 360, 's'), (-740, 150), (-560, 100), (-430, 64), (-300, 110), (-160, 190), (0, 200), (160, 190), (330, 120), (500, 150), (740, 90), (740, 360, 's')], parent=near,
            gradient=linear(0, 60, 0, 260, (0, 0xff4a2468), (1, 0xff7c2f6c)))
    castle = b.node(-430, 78, near)
    stone, roof = 0xff38204f, 0xff5a2a6c
    windows = []
    for x, w, h in [(-74, 34, 92), (-30, 46, 66), (22, 42, 138), (66, 50, 72), (108, 30, 104)]:
        b.box(x, -h / 2 + 12, w, h, castle, gradient=linear(-w / 2, 0, w / 2, 0, (0, 0xff4b2b68), (1, stone)))
        if w < 45: b.curve([(-w * .72, 0, 's'), (0, -w * 1.5, 's'), (w * .72, 0, 's')], x=x, y=-h + 13, parent=castle, gradient=linear(-w * .7, 0, w * .7, 0, (0, 0xffa03a72), (1, roof)))
        else:
            for k in range(4): b.box(x - w / 2 + 6 + k * (w - 12) / 3, -h + 8, 8, 10, castle, stone)
        for k in range(int(h / 34)):
            windows.append(b.box(x, -h + 32 + k * 30, 7, 12, castle, 0xffffd86a, radius=3.5)['shape'])
    b.curve([(0, 0, 's'), (0, -26, 's'), (24, -19), (40, -24, 's'), (40, -10, 's'), (22, -6), (0, -12, 's')], x=22, y=-186, parent=castle, color=0xffff5a6e)
    for i, w in enumerate(windows): swing('Air', w, 'opacity', 1, .55, [4, 8 / 3, 2][i % 3], cls=S)

    # ---- the dragon
    all_of = b.follow(640, 606, 0, 9, look)
    dr = b.node(0, 0, all_of)
    skin = lambda x, y, r: radial(x, y, r, (0, 0xff7dffcf), (.32, 0xff2fd0a4), (.72, 0xff0f8683), (1, 0xff0b4c63))
    dark, cream = 0xff07384d, linear(0, 0, 0, -120, (0, 0xffd89a6a), (.5, 0xffffe9c0), (1, 0xffffffff))
    skin_line = (4, 0xff083c50)
    wings = []
    for side in (1, -1):
        w = b.node(66 * side, -206, dr, scaleX=side)
        w = b.node(0, 0, w)
        wings.append(w)
        b.curve([(0, 0, 's'), (40, -96), (104, -168), (214, -214), (360, -218, 's'), (300, -140), (300, -84), (392, -36, 's'), (310, -14), (262, 22), (300, 116, 's'), (214, 84), (130, 92), (60, 140, 's')], parent=w,
                gradient=radial(90, -130, 330, (0, 0xffff9a5a), (.45, 0xffe8486a), (1, 0xff6a1a5e)), stroke=(5, 0xff4a1450))
        for tip in [((214, -196), (360, -218)), ((224, -120), (392, -36)), ((180, -40), (300, 116))]:
            b.curve([(104, -164), tip[0], tip[1]], parent=w, closed=False, stroke=(9, 0xff0b5a68))
            b.curve([(104, -167), (tip[0][0], tip[0][1] - 3), (tip[1][0], tip[1][1] - 2)], parent=w, closed=False, stroke=(3, 0xff2fc0a0))
        b.curve([(0, 20), (34, -92), (104, -166)], parent=w, closed=False, stroke=(26, 0xff0b5a68))
        b.curve([(-2, 14), (28, -92), (98, -166)], parent=w, closed=False, stroke=(12, 0xff25b498))
        b.curve([(-10, 4), (0, -34, 's'), (12, 4)], x=106, y=-172, parent=w, color=0xffffe9c0)
        swing('Breathe', w, 'rotation', -.05, .07, 4)
        swing('Breathe', w, 'scaleX', 1, .965, 4)
    tail = b.node(84, -34, dr)
    b.curve([(-30, -34), (70, -8), (170, -8), (236, -44), (252, -106), (238, -142), (276, -118), (284, -52), (240, 12), (150, 40), (40, 40), (-30, 34)], parent=tail, gradient=skin(120, -60, 230), stroke=skin_line)
    b.curve([(0, 26, 's'), (-40, -8), (-34, -44, 's'), (0, -78, 's'), (34, -44, 's'), (40, -8)], x=250, y=-142, parent=tail, gradient=radial(0, -30, 60, (0, 0xffff9a5a), (1, 0xffd23a64)), stroke=(4, 0xff5a1650), rotation=.18)
    swing('Breathe', tail, 'rotation', -.05, .05, 8 / 3)
    for side in (1, -1):
        leg = b.node(98 * side, -8, dr, scaleX=side)
        b.oval(-6, -40, 130, 118, leg, gradient=skin(-20, -74, 130), stroke=skin_line)
        b.oval(18, 6, 118, 46, leg, gradient=skin(0, -10, 100), stroke=skin_line)
        for x in (-14, 16, 46): b.curve([(-11, -6), (0, 17, 's'), (11, -6), (0, -12)], x=x + 8, y=20, parent=leg, color=0xffffecc8, stroke=(2, 0xffb07a52))
    chest = b.node(0, 0, dr)
    b.curve([(0, -262), (74, -226), (112, -150), (128, -62), (92, 6), (0, 20), (-92, 6), (-128, -62), (-112, -150), (-74, -226)], parent=chest, gradient=skin(-46, -176, 250), stroke=skin_line)
    belly = b.node(0, 0, chest)
    form = b.curve([(0, -250), (52, -214), (76, -140), (80, -60), (56, 4), (0, 14), (-56, 4), (-80, -60), (-76, -140), (-52, -214)], parent=belly, gradient=linear(0, -230, 0, 20, (0, 0xffffe0a0), (1, 0xffff9d5c)))
    b.add('ClippingShape', belly, sourceId=form['shape'], fillRule=0)
    for y in range(-220, 30, 27): b.curve([(-100, -8), (0, 8), (100, -8)], y=y, parent=belly, closed=False, stroke=(5, 0x66c25a3a))
    for y in range(-220, 30, 27): b.curve([(-100, -3), (0, 13), (100, -3)], y=y, parent=belly, closed=False, stroke=(3, 0x88fff2cc))
    swing('Breathe', chest, 'scaleX', 1, 1.03, 4)
    swing('Breathe', chest, 'scaleY', 1, 1.018, 4)
    # a ruby as big as a head, held tight
    gem = b.follow(0, -66, dr, 4, look)
    shine = b.glow(0, 0, 330, 330, gem, 0xf0ff3a60)
    b.curve([(-48, -18, 's'), (-26, -44, 's'), (26, -44, 's'), (48, -18, 's'), (0, 48, 's')], parent=gem, gradient=linear(-40, -40, 40, 40, (0, 0xffff6a86), (1, 0xffb0083a)), stroke=(3, 0xff6a0430))
    for tri, c in [([(-48, -18), (-26, -44), (-18, -18)], 0xffff9fb0), ([(-26, -44), (26, -44), (18, -18), (-18, -18)], 0xffff5878), ([(26, -44), (48, -18), (18, -18)], 0xffd41c4c), ([(-48, -18), (-18, -18), (0, 48)], 0xffe02050),
                   ([(-18, -18), (18, -18), (0, 48)], 0xffff3a64), ([(18, -18), (48, -18), (0, 48)], 0xff96052f)]:
        b.curve([(x, y, 's') for x, y in tri], parent=gem, color=c)
    b.curve([(-20, -38, 's'), (-2, -38, 's'), (-10, -22, 's'), (-22, -22, 's')], parent=gem, color=0xccffffff)
    swing('Breathe', shine['shape'], 'opacity', .45, 1, 4, cls=S)
    for side in (1, -1):
        arm = b.node(98 * side, -168, dr, scaleX=side)
        b.curve([(-14, -28), (22, -8), (30, 44), (4, 96), (-44, 118), (-60, 100), (-24, 68), (-14, 30), (-28, 0)], parent=arm, gradient=skin(-6, 4, 130), stroke=skin_line)
        for k, (x, y) in enumerate([(-52, 90), (-58, 104), (-52, 117)]): b.curve([(8, -8), (-18, 1, 's'), (8, 8)], x=x, y=y, parent=arm, color=0xffffecc8, stroke=(2, 0xffb07a52), rotation=.35 - .3 * k)

    head = b.node(0, -318, dr)
    swing('Breathe', head, 'y', -318, -324, 4)
    back = b.follow(0, 0, head, 5, look)
    for side in (1, -1):
        h = b.node(0, 0, back, scaleX=side)
        # horns
        b.curve([(44, -64), (92, -72), (132, -112), (140, -168), (122, -216, 's'), (168, -180), (186, -118), (164, -58), (112, -22), (62, -26)], parent=h, gradient=linear(70, -30, 150, -200, (0, 0xffc9825e), (.4, 0xffffdfae), (1, 0xffffffff)), stroke=(4, 0xff6a3a50))
        for q in [((92, -72), (112, -26)), ((118, -92), (150, -44)), ((134, -122), (176, -84)), ((140, -152), (182, -130))]: b.curve([q[0], ((q[0][0] + q[1][0]) / 2 + 6, (q[0][1] + q[1][1]) / 2 + 2), q[1]], parent=h, closed=False, stroke=(4, 0x889a5a52))
        # ears
        ear = b.node(92, 6, h)
        b.curve([(-14, -26), (50, -58), (104, -62, 's'), (84, -22), (112, 8, 's'), (72, 16), (70, 50, 's'), (28, 34), (-12, 32)], parent=ear, gradient=radial(0, 0, 120, (0, 0xffff9a5a), (1, 0xffc62e62)), stroke=(4, 0xff5a1650))
        for t in [(104, -62), (112, 8), (70, 50)]: b.curve([(0, 0), (t[0] * .5, t[1] * .46), (t[0] * .94, t[1] * .94)], parent=ear, closed=False, stroke=(5, 0xff0f7c7c))
        swing('Breathe', ear, 'rotation', -.06, .08, 8 / 3)
    skull = b.follow(0, 0, head, 11, look)
    for x, y, s in [(0, -92, 1.25), (-34, -84, .9), (34, -84, .9)]: b.curve([(-20, 18), (0, -40, 's'), (20, 18), (0, 26)], x=x, y=y, parent=skull, scaleX=s, scaleY=s, gradient=linear(0, -40, 0, 20, (0, 0xffff9a5a), (1, 0xffd23a64)), stroke=(4, 0xff5a1650))
    b.curve([(0, -104), (66, -94), (112, -50), (122, 6), (100, 58), (50, 92), (0, 98), (-50, 92), (-100, 58), (-122, 6), (-112, -50), (-66, -94)], parent=skull, gradient=skin(-44, -60, 230), stroke=skin_line)
    for x, y, w in [(0, -72, 26), (-24, -62, 18), (24, -62, 18), (0, -48, 18), (-84, 34, 14), (-94, 16, 11), (84, 34, 14), (94, 16, 11)]: b.oval(x, y, w, w * .7, skull, 0x5a0b5f6c)
    for side in (1, -1): b.glow(80 * side, 42, 78, 54, skull, 0xf0ff7a7a)

    # ---- the eyes. In each pupil stands what the dragon looks at: a knight who hasn't thought this through
    face = b.follow(0, 0, head, 17, look)
    lids, brows = [], []
    for side in (1, -1):
        e = b.node(56 * side, -14, face)
        b.oval(0, 2, 88, 96, e, 0xff07384d)
        ball = b.node(0, 0, e)
        white = b.oval(0, 0, 76, 84, ball, gradient=radial(0, 0, 46, (0, 0xfffff6c0), (.75, 0xffffd76a), (1, 0xffd98a2a)))
        b.add('ClippingShape', ball, sourceId=white['shape'], fillRule=0)
        iris = b.follow(0, 0, ball, 11, look)
        b.oval(0, 0, 62, 70, iris, gradient=radial(0, 0, 36, (0, 0xffffee7a), (.5, 0xffff9a1f), (.86, 0xffd9381e), (1, 0xff5a0f28)))
        for i in range(56):
            a, r1, r2 = i / 56 * math.tau + rnd.uniform(-.03, .03), rnd.uniform(12, 17), rnd.uniform(25, 32)
            c, s, w = math.cos(a), math.sin(a) * 1.12, rnd.uniform(.35, .9)
            b.curve([(c * r1, s * r1, 's'), (c * (r1 + r2) / 2 - s * w, s * (r1 + r2) / 2 + c * w, 's'), (c * r2, s * r2, 's'), (c * (r1 + r2) / 2 + s * w, s * (r1 + r2) / 2 - c * w, 's')], parent=iris, color=rnd.choice([0xccfff3a0, 0xccffc247, 0x99a01c1c, 0xb3ffe27a]))
        pupil = b.node(0, 0, iris)
        hole = b.curve([(0, -29, 's'), (10, -14), (12, 0), (10, 14), (0, 29, 's'), (-10, 14), (-12, 0), (-10, -14)], parent=pupil, gradient=linear(0, -26, 0, 26, (0, 0xff0a0620), (.55, 0xff2a1450), (.8, 0xff7a2a5c)), stroke=(1.2, 0xff2a0818))
        small = b.node(0, 0, pupil)
        b.add('ClippingShape', small, sourceId=hole['shape'], fillRule=0)
        tiny_scene(b, small, swing)
        b.oval(-14, -19, 16, 20, iris, 0xf2ffffff, rotation=.5)
        b.oval(13, 17, 8, 9, iris, 0xb3ffffff)
        lid = b.node(0, -96, ball)
        b.box(0, 0, 96, 98, lid, gradient=linear(0, -50, 0, 50, (0, 0xff2fd0a4), (1, 0xff0f8683)), radius=20)
        b.curve([(-40, 44), (0, 52), (40, 44)], parent=lid, closed=False, stroke=(5, 0xff07384d))
        lids.append(lid)
        brow = b.node(4 * side, -54, e, scaleX=side)
        b.curve([(-40, 16), (-20, -4), (20, -16), (52, -12), (30, 2), (-8, 10)], parent=brow, gradient=linear(0, -16, 0, 16, (0, 0xff8dffd8), (1, 0xff138a86)), stroke=(3.5, 0xff083c50))
        brows.append(brow)
    blink = [(0, -96), (2.9, -96), (2.98, 0), (3.08, -96), (3.3, -96), (3.38, 0), (3.48, -96), (6.6, -96), (6.68, 0), (6.8, -96), (8, -96)]
    keys['Hold'] = {k: [(0, v[0][1])] for k, v in keys['Breathe'].items()}
    for lid in lids: keys['Blink'][(lid, N, 'y')] = blink; keys['Stare'][(lid, N, 'y')] = [(0, -96)]

    # ---- the mouth
    snout = b.follow(0, 52, head, 24, look)
    jaw = b.node(0, 34, snout)
    b.curve([(-58, -20), (-40, 22), (0, 34), (40, 22), (58, -20)], parent=jaw, gradient=skin(0, -10, 90), stroke=skin_line)
    b.curve([(-48, -22), (-32, 12), (0, 21), (32, 12), (48, -22)], parent=jaw, gradient=radial(0, 0, 50, (0, 0xffffc04a), (.5, 0xffd2264a), (1, 0xff4a0a2c)))
    b.oval(0, 12, 44, 18, jaw, 0xffff7a8a)
    b.curve([(0, -44), (54, -38), (88, -6), (80, 26), (40, 40), (0, 36), (-40, 40), (-80, 26), (-88, -6), (-54, -38)], parent=snout, gradient=skin(-26, -30, 150), stroke=skin_line)
    b.curve([(-74, 20), (-40, 33), (0, 24), (40, 33), (74, 20)], parent=snout, closed=False, stroke=(4.5, 0xff07384d))
    for side in (1, -1):
        b.curve([(-7, -2), (0, 18, 's'), (7, -2)], x=52 * side, y=30, parent=snout, color=0xffffffff, stroke=(2, 0xffb0a090))
        n = b.node(32 * side, -16, snout, scaleX=side)
        b.curve([(-12, 4), (-2, -9), (13, -4), (9, 7), (-2, 9)], parent=n, color=0xff06303f)
        b.curve([(-13, 0), (-2, -13), (14, -8)], parent=n, closed=False, stroke=(3.5, 0xff8dffd8))
    b.glow(-26, -30, 80, 22, snout, 0xe0f0fff8)
    puffs = []
    for side in (1, -1):
        for k in range(2):
            p = b.oval(34 * side, -18, 20, 20, snout, 0x77ffffff, opacity=0)['shape']
            t = 1.2 * k + (0 if side > 0 else .5)
            keys['Air'][(p, S, 'opacity')] = [(0, 0), (t + .01, 0), (t + .4, .55), (t + 2.2, 0), (8, 0)]
            keys['Air'][(p, S, 'y')] = [(0, -18), (t, -18, out), (t + 2.2, -120), (8, -120)]
            keys['Air'][(p, S, 'x')] = [(0, 34 * side), (t, 34 * side, out), (t + 2.2, 96 * side), (8, 96 * side)]
            for q in ('scaleX', 'scaleY'): keys['Air'][(p, S, q)] = [(0, .5), (t, .5), (t + 2.2, 2.6), (8, 2.6)]

    # ---- the treasure
    gold = b.follow(640, 640, 0, 15, look)
    b.curve([(-780, 150, 's'), (-780, 20), (-560, -30), (-400, -8), (-240, -52), (-90, -36), (60, -30), (230, -56), (400, -10), (560, -34), (780, 10), (780, 150, 's')], parent=gold, gradient=linear(0, -60, 0, 100, (0, 0xffffd86a), (.5, 0xffe08a24), (1, 0xff7a2c2c)))
    top = lambda x: -34 - 16 * math.cos(x / 120) + abs(x) * .02
    rows = sorted([(top(x) + rnd.uniform(-8, 112), x) for x in [rnd.uniform(-740, 740) for _ in range(150)]])
    for y, x in rows:
        w, a = rnd.uniform(26, 40), rnd.uniform(-.5, .5)
        c = b.node(x, y, gold, rotation=a, scaleY=rnd.uniform(.35, .8))
        b.oval(0, 5, w, w, c, 0xff9a4a1c)
        b.oval(0, 0, w, w, c, gradient=linear(-w / 2, -w / 2, w / 2, w / 2, (0, 0xfffff3b0), (.5, 0xffffc93e), (1, 0xffe08a24)))
        b.oval(0, 0, w * .66, w * .66, c, stroke=(2.2, 0xffc9781e))
    treasure(b, gold)
    for i in range(12):
        x = rnd.uniform(-600, 600)
        g = b.curve([(0, -15, 's'), (2.4, -2.4, 's'), (15, 0, 's'), (2.4, 2.4, 's'), (0, 15, 's'), (-2.4, 2.4, 's'), (-15, 0, 's'), (-2.4, -2.4, 's')], x=x, y=top(x) + rnd.uniform(0, 80), parent=gold, color=0xffffffff, scaleX=0, scaleY=0)['shape']
        t = i * .62 + .1
        for q in ('scaleX', 'scaleY'): keys['Air'][(g, S, q)] = [(0, 0), (t, 0, ez), (t + .25, 1.1, ez), (t + .5, 0), (8, 0)]

    # ---- two bowls on stone posts: the dragon lights them
    flames = []
    glows = []
    for x in (178, 1102):
        p = b.follow(x, 560, 0, 13, look)
        glows.append(b.glow(0, -90, 900, 760, p, 0xd8ff9a3a, opacity=0)['shape'])
        b.box(0, 60, 54, 150, p, gradient=linear(-27, 0, 27, 0, (0, 0xff8a6a8c), (.4, 0xff5a4068), (1, 0xff2c1c40)), radius=6)
        for y in (10, 50, 90): b.box(0, y, 54, 4, p, 0x66200f30)
        b.box(0, -14, 78, 18, p, gradient=linear(-39, 0, 39, 0, (0, 0xffa07ea0), (1, 0xff3a2650)), radius=6)
        fl = b.node(0, -44, p, scaleX=0, scaleY=0)
        flames.append(fl)
        tongues(b, fl, keys, swing, x)
        b.curve([(-52, -20, 's'), (52, -20, 's'), (38, 6), (16, 20), (-16, 20), (-38, 6)], y=-34, parent=p, gradient=linear(-50, 0, 50, 0, (0, 0xffc79a6a), (.4, 0xff7a4a3c), (1, 0xff34182c)), stroke=(3, 0xff28122a))
        b.oval(0, -54, 104, 15, p, 0xff2a1020, stroke=(4, 0xffb98a5c))
    for i in range(16):
        x, t0 = rnd.uniform(60, 1220), rnd.uniform(0, 4)
        s = b.oval(x, 640, 6, 6, 0, 0xffffd070, opacity=0)['shape']
        keys['Air'][(s, S, 'opacity')] = [(0, 0), (t0, 0), (t0 + .5, .9), (t0 + 3, .6), (t0 + 3.9, 0), (8, 0)]
        keys['Air'][(s, S, 'y')] = [(0, 650), (t0, 650), (t0 + 3.95, rnd.uniform(120, 330)), (8, 200)]
        keys['Air'][(s, S, 'x')] = [(0, x), (t0, x, ez), (t0 + 2, x + rnd.uniform(-60, 60), ez), (t0 + 3.95, x + rnd.uniform(-60, 60)), (8, x)]

    # ---- the fire: over everything, from the mouth
    warm = b.box(640, 360, 1500, 860, 0, gradient=radial(0, 60, 760, (0, 0xb0ffb04a), (.5, 0x70ff6a2a), (1, 0x20c02a4a)), opacity=0)['shape']
    breath = b.node(0, 96, head, scaleX=0, scaleY=0)
    b.glow(330, 0, 1100, 620, breath, 0xe0ff6a2a)
    for k, (length, wide, colour) in enumerate([(700, 300, 0xffd8301c), (650, 226, 0xffff6a1a), (570, 158, 0xffffa51f), (460, 96, 0xffffdc50), (310, 46, 0xfffffbe0)]):
        t = b.node(0, 0, breath)
        up, down = [], []
        for i in range(7):       # tongues that point forward along both edges
            d = length * (.16 + .115 * i)
            h = wide * (.10 + .42 * math.sin(min(1, i / 5) * math.pi * .56))
            up += [(d, -h * .8), (d + length * .085, -h * (1.16 + .12 * (i * 5 % 3)), 's')]
            down += [(d + length * .03, h * .8), (d + length * .115, h * (1.14 + .12 * (i * 4 % 3)), 's')]
        b.curve([(0, -wide * .05), *up, (length * .97, -wide * .2), (length * 1.08, 0, 's'), (length * .97, wide * .16), *reversed(down), (0, wide * .05)], parent=t, color=colour, soft=.8)
        swing('Air', t, 'scaleY', .86, 1.12, [.25, .2, 4 / 15, .16, .2][k])
        swing('Air', t, 'scaleX', 1.03, .95, [.4, .25, .2, .25, .16][k])
    for i in range(18):
        a, d0, d1 = rnd.uniform(-.24, .24), rnd.uniform(120, 260), rnd.uniform(520, 760)
        s = b.oval(0, 0, rnd.uniform(5, 13), rnd.uniform(5, 10), breath, 0xffffe58a)['shape']
        n, k1, k2 = 0, [], []
        step = rnd.choice([.4, .5, .8])
        while n * step < 8 - 1e-6: k1 += [(n * step, math.cos(a) * d0), (n * step + step - 1 / 60, math.cos(a) * d1)]; k2 += [(n * step, math.sin(a) * d0), (n * step + step - 1 / 60, math.sin(a) * d1)]; n += 1
        keys['Air'][(s, S, 'x')], keys['Air'][(s, S, 'y')] = k1, k2
    area = b.box(640, 360, 1280, 720, 0, 0x00000000)
    b.event('Flame')
    b.event('Lit')

    fire = keys['Fire']
    rad = math.radians
    for q in ('scaleX', 'scaleY'): fire[(breath, N, q)] = [(0, 0), (.62, 0, out), (.86, 1), (2.0, 1, ez), (2.34, 0), (2.8, 0)]
    fire[(breath, N, 'rotation')] = [(0, rad(161)), (.95, rad(161), ez), (1.85, rad(19)), (2.8, rad(19))]
    fire[(head, N, 'rotation')] = [(0, 0, ez), (.5, -.05, ez), (.75, .16), (1.0, .16, ez), (1.85, -.16), (2.05, -.16, ez), (2.6, 0), (2.8, 0)]
    fire[(head, N, 'scaleY')] = [(0, 1, ez), (.5, 1.05, ez), (.72, .97), (2.0, .97, ez), (2.4, 1), (2.8, 1)]
    fire[(dr, N, 'scaleY')] = [(0, 1, ez), (.5, 1.06, ez), (.8, .97), (2.0, .985, ez), (2.4, 1), (2.8, 1)]
    fire[(jaw, N, 'y')] = [(0, 0), (.5, 0, ez), (.68, 34), (2.0, 34, ez), (2.3, 0), (2.8, 0)]
    fire[(warm, S, 'opacity')] = [(0, 0), (.62, 0), (.85, .5), (1.9, .5, ez), (2.4, 0), (2.8, 0)]
    for br in brows: fire[(br, N, 'y')] = [(0, -54, ez), (.45, -62, ez), (.7, -46), (2.0, -46, ez), (2.4, -54), (2.8, -54)]
    keys['Again'] = dict(fire)
    for i, (fl, gl) in enumerate(zip(flames, glows)):
        t = (.95, 1.8)[i]
        for q in ('scaleX', 'scaleY'): fire[(fl, N, q)] = [(0, 0), (t, 0, out), (t + .5, 1.25, ez), (t + .9, 1), (2.8, 1)]; keys['Lit'][(fl, N, q)] = [(0, 1)]; keys['Cold'][(fl, N, q)] = [(0, 0)]
        fire[(gl, S, 'opacity')] = [(0, 0), (t, 0), (t + .5, 1), (2.8, .9)]
        keys['Lit'][(gl, S, 'opacity')] = [(0, .9)]
        keys['Cold'][(gl, S, 'opacity')] = [(0, 0)]
    for o, c, q, v in [(breath, N, 'scaleX', 0), (breath, N, 'scaleY', 0), (head, N, 'rotation', 0), (head, N, 'scaleY', 1), (dr, N, 'scaleY', 1), (jaw, N, 'y', 0), (warm, S, 'opacity', 0)] + [(br, N, 'y', -54) for br in brows]:
        keys['Cold'][(o, c, q)] = [(0, v)]
        keys['Lit'][(o, c, q)] = [(0, v)]
    for n, sec, loop in [('Breathe', 8, 1), ('Air', 8, 1), ('Blink', 8, 1), ('Stare', .1, 0), ('Hold', .1, 0), ('Cold', .1, 0), ('Lit', .1, 0), ('Fire', 2.8, 0), ('Again', 2.8, 0)]: b.animation(n, sec, keys[n], loop)
    b.machine('Main', {'fire': None, 'stare': False}, [
        {'entry': [('Breathe', [])], 'Breathe': [('Hold', [('stare', True)], {'duration': 500})], 'Hold': [('Breathe', [('stare', False)], {'duration': 900})]},
        {'entry': [('Air', [])], 'Air': []},
        {'entry': [('Blink', [])], 'Blink': [('Stare', [('stare', True)], {'duration': 100})], 'Stare': [('Blink', [('stare', False)], {'duration': 100})]},
        {'entry': [('Cold', [])], 'Cold': [('Fire', [('fire',)])], 'Fire': ['event:Flame', ('Lit', [], {'exit': 2.8})], 'Lit': ['event:Lit', ('Again', [('fire',)])], 'Again': ['event:Flame', ('Lit', [], {'exit': 2.8})]},
    ], [(area['shape'], 'move', [('follow', look)]), (area['shape'], 'click', [('fire',)])])
    return {'eye': (640 - 56, 606 - 318 - 14)}


def tongues(b, fl, keys, swing, seed):
    for k, (w, h, c) in enumerate([(104, 168, 0xffd8381c), (84, 134, 0xffff7a1f), (60, 98, 0xffffb52e), (34, 60, 0xfffff0a0)]):
        t = b.node(0, 0, fl)
        m = -1 if k % 2 else 1
        b.curve([(m * w * .06, -h, 's'), (w * .16, -h * .66), (w * .34, -h * .72, 's'), (w * .46, -h * .3), (w * .34, 0), (0, h * .06), (-w * .34, 0), (-w * .48, -h * .3), (-w * .4, -h * .6, 's'), (-w * .16, -h * .58)], parent=t, color=c, soft=.85)
        swing('Air', t, 'scaleY', .84, 1.14, [.5, .4, 1 / 3, .25][k])
        swing('Air', t, 'rotation', -.07, .07, [.8, .5, .4, 1 / 3][(k + seed) % 4])


def tiny_scene(b, at, swing):
    """What is reflected in a pupil, 24 units wide: hills, a castle, a knight. Seen only when the camera goes very close"""
    b.glow(0, -2, 30, 24, at, 0x90ff90c0)
    b.oval(4.2, -11, 5.4, 5.4, at, 0xffffeec2)
    for x, y in [(-6, -12), (-3, -18), (1, -20), (-8, -5), (7, -4), (-1.4, -13)]: b.oval(x, y, .35, .35, at, 0xffffffff)
    b.curve([(-14, 6), (-8, 1), (-2, 4), (5, 0), (14, 5), (14, 30, 's'), (-14, 30, 's')], parent=at, color=0xff4c1f5c)
    for x, w, h in [(6.2, 1.5, 4.4), (8, 2, 3), (9.6, 1.3, 5)]:
        b.box(x, 2 - h / 2, w, h, at, 0xff2c1240)
        b.curve([(-w * .8, 0, 's'), (0, -w * 1.5, 's'), (w * .8, 0, 's')], x=x, y=2 - h, parent=at, color=0xff8a2f64)
        b.box(x, 2 - h * .6, .32, .6, at, 0xffffd86a, radius=.16)
    b.curve([(-14, 12), (-5, 9.4), (3, 10.6), (14, 8.6), (14, 30, 's'), (-14, 30, 's')], parent=at, gradient=linear(0, 9, 0, 22, (0, 0xffb0582c), (1, 0xff4a1a34)))
    k = b.node(-.4, 10.4, at)
    swing('Air', k, 'x', -.45, -.35, .1)      # his knees
    b.oval(0, .2, 7, 1.2, k, 0x66200a20)
    steel = linear(-2, 0, 2, 0, (0, 0xfff4f8ff), (.5, 0xffb4c0d8), (1, 0xff5a6488))
    line = (.16, 0xff20243c)
    b.curve([(-1.6, -5.6), (-3.8, -3.4), (-4.2, -.4, 's'), (-2, -.9), (0, -.3, 's')], parent=k, color=0xffd22a4a, stroke=line)
    for x in (-.85, .85):
        b.box(x, -1.2, 1.1, 2.4, k, gradient=steel, stroke=line, radius=.3)
        b.box(x + .16, -.2, 1.5, .7, k, gradient=steel, stroke=line, radius=.3)
    b.curve([(-1.7, -5.4), (0, -5.8), (1.7, -5.4), (1.4, -2.2), (0, -1.8), (-1.4, -2.2)], parent=k, gradient=steel, stroke=line)
    b.curve([(-.7, -4.7, 's'), (.7, -4.7, 's'), (.6, -3.3), (0, -2.6, 's'), (-.6, -3.3)], parent=k, color=0xff2a6ad2, stroke=(.12, 0xffffd34d))
    # the shield in front of him is not very large
    b.curve([(-1.2, -1.5, 's'), (0, -1.8), (1.2, -1.5, 's'), (1, .4), (0, 1.6, 's'), (-1, .4)], x=-2.4, y=-3.4, parent=k, color=0xff2a6ad2, stroke=(.24, 0xffffd34d))
    b.curve([(0, -.9, 's'), (.24, -.24, 's'), (.8, 0, 's'), (.24, .24, 's'), (0, 1, 's'), (-.24, .24, 's'), (-.8, 0, 's'), (-.24, -.24, 's')], x=-2.4, y=-3.5, parent=k, color=0xffffd34d)
    sword = b.node(2.3, -3.6, k, rotation=.32)
    swing('Air', sword, 'rotation', .24, .4, .2)
    b.box(.3, .35, .4, 1.3, sword, 0xff7a4a2c, radius=.15)
    b.box(.3, -.35, 1.7, .32, sword, 0xffffd34d, radius=.15)
    b.curve([(-.34, 0, 's'), (-.34, -4.4), (0, -5.3, 's'), (.34, -4.4), (.34, 0, 's')], x=.3, y=-.5, parent=sword, gradient=linear(-.4, 0, .4, 0, (0, 0xffffffff), (1, 0xff8a98bc)), stroke=(.1, 0xff20243c))
    b.oval(2.35, -3.5, 1, 1, k, gradient=steel, stroke=line)
    h = b.node(0, -6.9, k)
    swing('Air', h, 'rotation', -.04, .05, .4)
    b.curve([(-1.35, 1, 's'), (-1.5, -.4), (-.9, -1.5), (0, -1.8), (.9, -1.5), (1.5, -.4), (1.35, 1, 's'), (0, 1.4)], parent=h, gradient=steel, stroke=line)
    b.box(0, -.15, 2.1, .52, h, 0xff14101e, radius=.26)
    for x in (-.45, .45):
        b.oval(x, -.15, .5, .46, h, 0xffffffff)
        b.oval(x, -.15, .22, .24, h, 0xff14101e)
    for x in (-.5, 0, .5): b.box(x, .65, .1, .5, h, 0xff39405c)
    plume = b.node(0, -1.7, h)
    swing('Air', plume, 'rotation', -.1, .16, 2)
    b.curve([(0, 0, 's'), (.6, -1.7), (2.1, -1.8), (3, -.5, 's'), (1.6, -.9), (.5, .1)], parent=plume, color=0xffff4a5e, stroke=(.12, 0xff7a1030))
    # two drops of sweat
    for x, y, t in [(-2.1, -1.2, 1), (2.2, -.7, 4 / 3)]:
        d = b.node(x, y, h)
        b.curve([(0, -.55, 's'), (.24, 0), (0, .24), (-.24, 0)], parent=d, color=0xff9ae0ff)
        swing('Air', d, 'y', y - .2, y + .5, t)


def treasure(b, gold):
    # a crown
    c = b.node(-336, 6, gold, rotation=-.2)
    b.curve([(-44, 20, 's'), (-52, -34, 's'), (-24, -8, 's'), (0, -46, 's'), (24, -8, 's'), (52, -34, 's'), (44, 20, 's')], parent=c, gradient=linear(-50, -40, 50, 20, (0, 0xfffff3b0), (.5, 0xffffc02e), (1, 0xffb45f16)), stroke=(3, 0xff7a3a14))
    b.box(0, 16, 90, 14, c, gradient=linear(-45, 0, 45, 0, (0, 0xffffe58a), (1, 0xffb45f16)), radius=5, stroke=(3, 0xff7a3a14))
    for x, y, k in [(-52, -36, 0xffff4a6a), (0, -48, 0xff4ab0ff), (52, -36, 0xffff4a6a), (-26, 16, 0xff5fe08a), (0, 16, 0xffff4a6a), (26, 16, 0xff5fe08a)]: b.oval(x, y, 11, 11, c, k, stroke=(2, 0xff7a3a14))
    # a chest
    c = b.node(352, 2, gold, rotation=.1)
    b.curve([(-62, -30, 's'), (-56, -62), (0, -74), (56, -62), (62, -30, 's')], parent=c, gradient=linear(0, -74, 0, -30, (0, 0xffb06a3a), (1, 0xff6a3322)), stroke=(4, 0xff351524))
    b.box(0, 4, 124, 66, c, gradient=linear(0, -30, 0, 36, (0, 0xff8a4a2c), (1, 0xff4a2020)), stroke=(4, 0xff351524), radius=4)
    for x in (-42, 42): b.box(x, -18, 14, 110, c, gradient=linear(-7, 0, 7, 0, (0, 0xffffe08a), (1, 0xffb8701c)), stroke=(2.5, 0xff5a2c14), radius=3)
    b.box(0, -26, 30, 32, c, gradient=linear(-15, 0, 15, 0, (0, 0xffffe08a), (1, 0xffb8701c)), stroke=(3, 0xff5a2c14), radius=5)
    b.oval(0, -28, 8, 8, c, 0xff351524)
    b.box(0, -21, 4, 11, c, 0xff351524)
    # a goblet and stones
    c = b.node(-214, 10, gold, rotation=.24)
    b.curve([(-24, -50, 's'), (24, -50, 's'), (20, -22), (5, -8), (5, 14), (20, 24, 's'), (-20, 24, 's'), (-5, 14), (-5, -8), (-20, -22)], parent=c, gradient=linear(-24, 0, 24, 0, (0, 0xfffff3b0), (.5, 0xffffc02e), (1, 0xffb45f16)), stroke=(3, 0xff7a3a14))
    b.oval(0, -50, 48, 10, c, 0xff8a4a18, stroke=(3, 0xff7a3a14))
    for x, y, s, k1, k2 in [(-470, 20, 1, 0xff8ae8ff, 0xff1a6ad2), (232, 30, .8, 0xffa8ffc0, 0xff128a5a), (500, 26, 1.1, 0xfff0a8ff, 0xff8a2ad2), (-96, 44, .8, 0xffffb0c0, 0xffd2184a), (96, 50, .7, 0xff8ae8ff, 0xff1a6ad2)]:
        g = b.node(x, y, gold, rotation=x * .01, scaleX=s, scaleY=s)
        b.curve([(-26, -6, 's'), (-14, -24, 's'), (14, -24, 's'), (26, -6, 's'), (0, 28, 's')], parent=g, gradient=linear(-20, -20, 20, 20, (0, k1), (1, k2)), stroke=(3, 0xff28143c))
        b.curve([(-26, -6, 's'), (26, -6, 's'), (0, 28, 's')], parent=g, color=k2 & 0x55ffffff)
        b.curve([(-12, -20, 's'), (2, -20, 's'), (-4, -9, 's'), (-14, -9, 's')], parent=g, color=0xaaffffff)
