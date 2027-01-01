"""Makes the demo's and the tests' .riv files (our own drawings: no file of anybody else is in this repository).
   python tools/riv/make_files.py       needs fontTools and Pillow"""
import io, pathlib
from fontTools import subset
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw
from board import Board, enum, font, image, view_model
from cockpit import cockpit
from dragon import dragon
from monsters import monsters
from riv import File

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[1] / 'source/GMRive_gml/datafiles'
OUT.mkdir(parents=True, exist_ok=True)


def small_font():
    """Noto Sans (OFL), only Latin letters and digits"""
    f = TTFont(HERE / 'notosans-regular.ttf')
    s = subset.Subsetter(subset.Options(layout_features=['kern'], hinting=False, name_IDs=[0, 1, 2, 13, 14]))
    s.populate(unicodes=list(range(32, 127)) + [0xe1, 0xe9, 0xed, 0xf3, 0xfa, 0xf1, 0x2026])
    s.subset(f)
    b = io.BytesIO()
    f.save(b)
    return b.getvalue()


def picture(kind):
    p = Image.new('RGBA', (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(p)
    for i, c in enumerate([(255, 0, 0, 255), (0, 255, 0, 255), (0, 0, 255, 255), (255, 255, 0, 255)]):
        d.rectangle([i % 2 * 16, i // 2 * 16, i % 2 * 16 + 15, i // 2 * 16 + 15], fill=c)
    b = io.BytesIO()
    if kind == 'jpg': p.convert('RGB').save(b, 'JPEG', quality=95, subsampling=0)
    elif kind == 'webp': p.save(b, 'WEBP', lossless=True)
    else: p.save(b, 'PNG', optimize=True)
    return b.getvalue()


FONT = small_font()


def test_file():
    """Every feature that the tests look at"""
    f = File()
    f.add('Backboard')
    font(f, 0, 'Noto', FONT)
    image(f, 1, 'tiles', 32, 32, picture('png'))
    image(f, 2, 'later', 32, 32, None)
    enum(f, 'Mood', ['calm', 'angry', 'asleep'])
    view_model(f, 0, 'Player', {'health': 'Number', 'title': 'String', 'alive': 'Boolean', 'tint': 'Color', 'hit': 'Trigger', 'mood': ('EnumCustom', 0), 'face': 'AssetImage'},
               {'Hero': {'health': 80, 'title': 'Hero', 'alive': True, 'tint': 0xff00ff00, 'mood': 0}, 'Villain': {'health': 40, 'title': 'Villain', 'alive': True, 'tint': 0xffff0000, 'mood': 1}})

    # 0: shapes, animations and a state machine
    b = Board(f, 'Shapes', 200, 200)
    r = b.shape(50, 50, rect=(60, 40), color=0xffff0000, name='box')
    e = b.shape(150, 50, ellipse=(60, 60), color=0xff00ff00, name='ball')
    b.shape(50, 150, rect=(80, 60), gradient=('linear', -40, 0, 40, 0, [(0, 0xffff0000), (1, 0xff0000ff)]))
    b.shape(150, 150, points=[(-35, 30), (0, -35), (35, 30)], color=0x80ffffff, stroke=(6, 0xffffff00))
    b.event('Done', num=2.5, text='hi "there"', yes=True)
    b.event('Page', url='https://example.com/')
    ez = b.ease()
    x = (r['shape'], 'Shape', 'x')
    b.animation('Rest', 1, {x: [(0, 50)]})
    b.animation('Slide', 1, {x: [(0, 50), (1, 150)]}, loop=1)
    b.animation('Once', .5, {x: [(0, 50), (.5, 100)]})
    b.animation('Ease', 1, {x: [(0, 50, ez), (1, 150)]})
    b.animation('Grow', 1, {(e['shape'], 'Shape', 'scaleX'): [(0, 1), (1, 2)], (e['shape'], 'Shape', 'scaleY'): [(0, 1), (1, 2)]})
    b.animation('Green', .01, {(e['color'], 'SolidColor', 'colorValue'): [(0, 0xff00ff00)]})
    b.animation('Blue', .01, {(e['color'], 'SolidColor', 'colorValue'): [(0, 0xff0000ff)]})
    b.machine('Main', {'speed': 0, 'on': False, 'go': None, 'pressed': False}, [
        {'entry': [('Rest', [])], 'Rest': [('Slide', [('speed', '>', 1)]), ('Once', [('go',)])], 'Slide': [('Rest', [('speed', '<=', 1)])],
         'Once': ['event:Done', ('Rest', [], {'exit': .5})]},
        {'entry': [('Green', [])], 'Green': [('Blue', [('on', True)]), ('Blue2#Blue', [('pressed', True)])], 'Blue': [('Green', [('on', False)])],
         'Blue2#Blue': [('Green', [('pressed', False)])]},
    ], [(e['shape'], 'down', [('pressed', True)]), (e['shape'], 'up', [('pressed', False)]), (e['shape'], 'click', ['event:Page'])])

    # 1: text
    b = Board(f, 'Text', 300, 100)
    b.text(10, 20, [('label', 'Hello')], 0, 40, 0xffffffff)
    b.write()

    # 2: data binding
    b = Board(f, 'Data', 200, 100, viewModelId=0)
    b.shape(100, 25, rect=(100, 30), color=0xffffffff, bind=(0, 3), bind_width=(0, 0))
    b.text(10, 55, [('title', '')], 0, 24, 0xffffffff, bind=(0, 1))
    b.animation('Nothing', 1, {})
    b.machine('Main', {}, [{'entry': [('Nothing', [])], 'Nothing': []}])

    # 3: pictures
    b = Board(f, 'Pictures', 128, 64)
    b.add('Image', x=32, y=32, assetId=1, name='inside')
    b.add('Image', x=96, y=32, assetId=2, name='later')
    b.write()

    # 4: an artboard in another
    b = Board(f, 'Nested', 200, 200)
    n = b.add('NestedArtboard', x=0, y=0, artboardId=0, name='inner')
    m = b.add('NestedStateMachine', n, animationId=0)
    b.add('NestedNumber', m, inputId=0, nestedValue=0)
    b.add('NestedBool', m, inputId=1, nestedValue=False)
    b.animation('Nothing', 1, {})
    b.machine('Main', {}, [{'entry': [('Nothing', [])], 'Nothing': []}])

    # 5: bones
    b = Board(f, 'Bones', 200, 200)
    a = b.add('RootBone', x=100, y=100, length=50, name='arm')
    h = b.add('Bone', a, length=30, name='hand')
    b.shape(0, 0, parent=h, rect=(20, 20), color=0xffff00ff)
    b.write()
    print('gmrive_test.riv', f.save(OUT / 'gmrive_test.riv'))


def button():
    """A button that feels the pointer by itself. Text run: label. Event: Clicked"""
    f = File()
    f.add('Backboard')
    font(f, 0, 'Noto', FONT)
    b = Board(f, 'Button', 320, 110)
    ez, back = b.ease(), b.ease(.3, 1.6, .5, 1)
    allof = b.node(160, 55)
    glow = b.shape(0, 0, allof, 0x00ffffff, rect=(304, 94), radius=47)
    b.shape(0, 7, allof, 0xff3a2a8c, rect=(288, 78), radius=39)
    top = b.node(0, 0, allof)
    face = b.shape(0, 0, top, rect=(288, 78), radius=39, gradient=('linear', 0, -39, 0, 39, [(0, 0xff9a7bff), (1, 0xff5b3fe0)]))
    b.shape(0, -19, top, 0x33ffffff, rect=(240, 20), radius=10)
    b.text(0, 0, [('label', 'Play')], 0, 40, 0xffffffff, parent=top, align=2, origin=(.5, .5))
    b.event('Clicked', source='button')
    sx, sy, gl = (allof, 'Node', 'scaleX'), (allof, 'Node', 'scaleY'), (glow['color'], 'SolidColor', 'colorValue')
    b.animation('Idle', .2, {sx: [(0, 1)], sy: [(0, 1)], gl: [(0, 0x00ffffff)]})
    b.animation('Over', .2, {sx: [(0, 1.04)], sy: [(0, 1.04)], gl: [(0, 0x66c9b8ff)]})
    b.animation('Up', .2, {(top, 'Node', 'y'): [(0, 0)]})
    b.animation('Down', .1, {(top, 'Node', 'y'): [(0, 6)]})
    b.machine('Main', {'over': False, 'down': False}, [
        {'entry': [('Idle', [])], 'Idle': [('Over', [('over', True)], {'duration': 120})], 'Over': [('Idle', [('over', False)], {'duration': 160})]},
        {'entry': [('Up', [])], 'Up': [('Down', [('down', True)], {'duration': 40})], 'Down': [('Up', [('down', False)], {'duration': 120})]},
    ], [(face['shape'], 'enter', [('over', True)]), (face['shape'], 'exit', [('over', False), ('down', False)]), (face['shape'], 'down', [('down', True)]),
        (face['shape'], 'up', [('down', False)]), (face['shape'], 'click', ['event:Clicked'])])
    print('gmrive_button.riv', f.save(OUT / 'gmrive_button.riv'))


def hero():
    """A character. Inputs: speed (0 to 100), jump (trigger), happy (bool). The eyes follow the pointer"""
    f = File()
    f.add('Backboard')
    b = Board(f, 'Hero', 400, 400)
    ez = b.ease()
    skin, dark, belly = [(0, 0xff4fe0c0), (1, 0xff1f9f9a)], 0xff17706f, 0xffd8fff0
    shadow = b.shape(200, 352, color=0x40000000, ellipse=(170, 26))
    look = b.node(200, 190)
    jump = b.node(200, 340)                       # stands on the ground: scales from there
    legs = []
    for x in (-38, 38):
        hip = b.node(x, -62, jump)
        b.shape(0, 30, hip, dark, rect=(30, 60), radius=15)
        b.shape(6, 56, hip, dark, rect=(48, 22), radius=11)
        legs.append(hip)
    body = b.node(0, -130, jump)
    arms = []
    for x, side in ((-84, 1), (84, -1)):
        s = b.node(x, -6, body, rotation=.5 * side)
        b.shape(0, 32, s, 0xff24a8a2, rect=(28, 72), radius=14)
        arms.append(s)
    tail = b.node(0, -80, body)
    b.shape(0, 0, tail, points=[(0, 0), (6, -26, 14), (20, -44)], closed=False, stroke=(8, dark))
    b.shape(22, -48, tail, 0xffffd34d, ellipse=(24, 24))
    b.shape(0, 0, body, ellipse=(190, 176), gradient=('linear', 0, -88, 0, 88, skin))
    b.shape(0, 34, body, belly, ellipse=(118, 92), opacity=.55)
    pupils, lids = [], []
    for x in (-36, 36):
        eye = b.node(x, -26, body)
        lids.append(eye)
        b.shape(0, 0, eye, 0xffffffff, ellipse=(48, 54))
        p = b.node(0, 0, eye)
        b.add('TranslationConstraint', p, targetId=look, strength=.12, doesCopy=True, doesCopyY=True)
        b.add('DistanceConstraint', p, targetId=eye, distance=9, modeValue=0)
        b.shape(0, 0, p, 0xff14263a, ellipse=(26, 28))
        b.shape(5, -6, p, 0xffffffff, ellipse=(9, 9))
        pupils.append(p)
    calm = b.shape(0, 22, body, points=[(-16, 0), (0, 7, 10), (16, 0)], closed=False, stroke=(6, dark))
    smile = b.shape(0, 20, body, 0xff7a2440, points=[(-30, 0, 4), (30, 0, 4), (22, 26, 16), (-22, 26, 16)], opacity=0)
    area = b.shape(200, 200, color=0x00000000, rect=(400, 400))
    b.event('Landed')
    rot, sx, sy, y = 'rotation', 'scaleX', 'scaleY', 'y'
    N = 'Node'
    def swing(o, a, t): return {(o, N, rot): [(0, a, ez), (t / 2, -a, ez), (t, a)]}
    still = {(o, N, rot): [(0, 0)] for o in legs}
    b.animation('Stand', 2, {**still, (body, N, sy): [(0, 1, ez), (1, 1.03, ez), (2, 1)], (body, N, y): [(0, -130, ez), (1, -133, ez), (2, -130)], (tail, N, rot): [(0, -.08, ez), (1, .08, ez), (2, -.08)],
                (arms[0], N, rot): [(0, .5, ez), (1, .42, ez), (2, .5)], (arms[1], N, rot): [(0, -.5, ez), (1, -.42, ez), (2, -.5)]}, loop=1)
    b.animation('Run', .5, {**swing(legs[0], .8, .5), **swing(legs[1], -.8, .5), (body, N, sy): [(0, 1, ez), (.125, .96, ez), (.25, 1, ez), (.375, .96, ez), (.5, 1)],
                (body, N, y): [(0, -134, ez), (.125, -122, ez), (.25, -134, ez), (.375, -122, ez), (.5, -134)], (tail, N, rot): [(0, -.35, ez), (.25, -.15, ez), (.5, -.35)],
                (arms[0], N, rot): [(0, -.5, ez), (.25, 1.1, ez), (.5, -.5)], (arms[1], N, rot): [(0, -1.1, ez), (.25, .5, ez), (.5, -1.1)]}, loop=1)
    b.animation('Ground', .1, {(jump, N, y): [(0, 340)], (jump, N, sx): [(0, 1)], (jump, N, sy): [(0, 1)], (shadow['shape'], 'Shape', sx): [(0, 1)]})
    b.animation('Jump', .8, {(jump, N, y): [(0, 340), (.12, 340, ez), (.4, 250, ez), (.66, 340), (.8, 340)], (jump, N, sx): [(0, 1), (.12, 1.12), (.25, .94), (.6, .96), (.7, 1.12), (.8, 1)],
                (jump, N, sy): [(0, 1), (.12, .82), (.25, 1.1), (.6, 1.06), (.7, .84), (.8, 1)], (shadow['shape'], 'Shape', sx): [(0, 1), (.12, 1.05, ez), (.4, .6, ez), (.66, 1), (.8, 1)]})
    op = 'opacity'
    b.animation('Calm', .1, {(calm['shape'], 'Shape', op): [(0, 1)], (smile['shape'], 'Shape', op): [(0, 0)]})
    b.animation('Happy', .1, {(calm['shape'], 'Shape', op): [(0, 0)], (smile['shape'], 'Shape', op): [(0, 1)]})
    b.animation('Blink', 3, {(e, N, sy): [(0, 1), (2.7, 1), (2.78, .08), (2.86, 1), (3, 1)] for e in lids}, loop=1)
    b.machine('Main', {'speed': 0, 'jump': None, 'happy': False}, [
        {'entry': [('Move', [])], 'Move': {'blend': ('speed', {'Stand': 0, 'Run': 100})}},
        {'entry': [('Ground', [])], 'Ground': [('Jump', [('jump',)])], 'Jump': [('Land#Ground', [], {'exit': .8})], 'Land#Ground': ['event:Landed', ('Ground', [])]},
        {'entry': [('Calm', [])], 'Calm': [('Happy', [('happy', True)], {'duration': 100})], 'Happy': [('Calm', [('happy', False)], {'duration': 100})]},
        {'entry': [('Blink', [])], 'Blink': []},
    ], [(area['shape'], 'move', [('follow', look)])])
    print('gmrive_hero.riv', f.save(OUT / 'gmrive_hero.riv'))


def health():
    """A health bar with data binding. View model Player: health (0 to 100), title, tint. Input: hit (trigger)"""
    f = File()
    f.add('Backboard')
    font(f, 0, 'Noto', FONT)
    view_model(f, 0, 'Player', {'health': 'Number', 'title': 'String', 'tint': 'Color'}, {'Default': {'health': 100, 'title': 'Hero', 'tint': 0xff57d977}})
    b = Board(f, 'Health', 420, 110, viewModelId=0)
    ez = b.ease()
    allof = b.node(210, 55)
    b.shape(0, 0, allof, 0xe0202a44, rect=(412, 102), radius=20)
    b.text(-186, -44, [('title', '')], 0, 30, 0xffffffff, parent=allof, bind=(0, 1))
    frame = b.shape(0, 22, allof, 0xff101728, rect=(372, 36), radius=18)
    inside = b.node(-186, 22, allof, scaleX=3.72)
    b.add('ClippingShape', inside, sourceId=frame['shape'], fillRule=0)
    s = b.add('Shape', inside, x=0, y=0)
    b.add('Rectangle', s, width=100, height=36, originX=0, originY=.5)
    b.bind('Rectangle', 'width', 0, 0)
    b.paint(s, 0xff57d977, bind=(0, 2))
    b.shape(50, -9, inside, 0x44ffffff, rect=(100, 10))
    flash = b.shape(0, 0, allof, 0x00ffffff, rect=(412, 102), radius=20)
    b.animation('Rest', .1, {(allof, 'Node', 'x'): [(0, 210)], (flash['color'], 'SolidColor', 'colorValue'): [(0, 0x00ffffff)]})
    b.animation('Hit', .35, {(allof, 'Node', 'x'): [(0, 210), (.05, 200), (.12, 218), (.2, 204), (.28, 213), (.35, 210)], (flash['color'], 'SolidColor', 'colorValue'): [(0, 0x99ffffff, ez), (.35, 0x00ffffff)]})
    b.machine('Main', {'hit': None}, [{'entry': [('Rest', [])], 'any': [('Hit', [('hit',)])], 'Rest': [], 'Hit': [('Rest', [], {'exit': .35})]}])
    print('gmrive_health.riv', f.save(OUT / 'gmrive_health.riv'))


def loading():
    """A loading ring. Input: progress (0 to 100)"""
    f = File()
    f.add('Backboard')
    b = Board(f, 'Loading', 240, 240)
    ez = b.ease()
    b.shape(120, 120, ellipse=(180, 180), stroke=(16, 0x30ffffff))
    turn = b.node(120, 120, rotation=-1.5707963)
    ring = b.add('Shape', turn)
    b.add('Ellipse', ring, width=180, height=180)
    st, _ = b.paint(ring, stroke=16, gradient=('linear', -90, 0, 90, 0, [(0, 0xffffd34d), (1, 0xffff5e8a)]))
    trim = b.add('TrimPath', st, start=0, end=0, modeValue=1)
    wheel = b.node(120, 120)
    dots = []
    for i, (x, y) in enumerate([(0, -40), (35, 20), (-35, 20)]): dots.append(b.shape(x, y, wheel, [0xff9a7bff, 0xff4fe0c0, 0xffffd34d][i], ellipse=(30, 30))['shape'])
    b.animation('Turn', 1.6, {(wheel, 'Node', 'rotation'): [(0, 0, ez), (1.6, 6.2831853)], **{(d, 'Shape', p): [(0, 1, ez), (.8, .6, ez), (1.6, 1)] for d in dots for p in ('scaleX', 'scaleY')}}, loop=1)
    b.animation('Empty', .1, {(trim, 'TrimPath', 'end'): [(0, 0)]})
    b.animation('Full', .1, {(trim, 'TrimPath', 'end'): [(0, 1)]})
    b.machine('Main', {'progress': 0}, [{'entry': [('Turn', [])], 'Turn': []}, {'entry': [('Bar', [])], 'Bar': {'blend': ('progress', {'Empty': 0, 'Full': 100})}}])
    print('gmrive_loading.riv', f.save(OUT / 'gmrive_loading.riv'))


def dragon_file():
    f = File()
    f.add('Backboard')
    dragon(f)
    print('gmrive_dragon.riv', f.save(OUT / 'gmrive_dragon.riv'))


def cockpit_file():
    f = File()
    f.add('Backboard')
    font(f, 0, 'Noto', FONT)
    cockpit(f)
    print('gmrive_cockpit.riv', f.save(OUT / 'gmrive_cockpit.riv'))


def monsters_file():
    f = File()
    f.add('Backboard')
    font(f, 0, 'Noto', FONT)
    monsters(f)
    print('gmrive_monsters.riv', f.save(OUT / 'gmrive_monsters.riv'))


button()
cockpit_file()
dragon_file()
hero()
health()
loading()
monsters_file()
test_file()
(OUT / 'gmrive_test.png').write_bytes(picture('png'))
(OUT / 'gmrive_test.jpg').write_bytes(picture('jpg'))
(OUT / 'gmrive_test.webp').write_bytes(picture('webp'))
