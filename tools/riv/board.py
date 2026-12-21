"""Artboards, shapes, animations, state machines and view models on top of riv.py"""
from riv import CLASSES, key, prop, varuint

OPS = {'==': 0, '!=': 1, '<=': 2, '>=': 3, '<': 4, '>': 5}
LISTEN = {'enter': 0, 'exit': 1, 'down': 2, 'up': 3, 'move': 4, 'click': 6}


class Board:
    """An artboard. add() returns a number for the object; 0 is the artboard. What is added later is drawn over the earlier
    things. (In the file it is the other way round: write() turns the order round and gives the final numbers.)"""
    def __init__(self, file, name, w, h, **props):
        self.f, self.n, self.anims, self.events = file, 1, [], {}
        self.waiting, self.at = [], None
        file.add('Artboard', name=name, width=w, height=h, **props)

    def add(self, cls, parent=0, **props):
        if 'parentId' in all_props(cls): props = {'parentId': parent, **props}
        self.waiting.append((self.n, [(cls, props)]))
        self.n += 1
        return self.n - 1

    def write(self):
        """Called by animation(); by hand when an artboard has none"""
        if self.at is not None: return
        plain, groups, inside = [], [], set()
        for number, rows in self.waiting:
            cls, props = rows[0]
            if cls in ('Shape', 'Text', 'Image', 'NestedArtboard'): groups.append([]); inside = {number}
            elif props.get('parentId') in inside: inside.add(number)
            else: plain.append((number, rows)); continue
            groups[-1].append((number, rows))
        order = plain + [x for g in reversed(groups) for x in g]
        self.at = {0: 0, **{number: i + 1 for i, (number, _) in enumerate(order)}}
        for number, rows in order:
            for cls, props in rows: self.f.add(cls, **{k: self.at[v] if k in ('parentId', 'targetId', 'sourceId', 'styleId') and v is not None else v for k, v in props.items()})

    def node(self, x=0, y=0, parent=0, **p): return self.add('Node', parent, x=x, y=y, **p)

    def bind(self, cls, prop_name, *path, flags=0):
        """Data binding of the object that was added last. path: number of the view model, number of its property"""
        self.waiting[-1][1].append(('DataBindContext', dict(propertyKey=key(cls, prop_name), flags=flags, sourcePathIds=b''.join(varuint(i) for i in path))))

    def paint(self, shape, color=None, stroke=0, gradient=None, bind=None):
        """color, or gradient (kind, x1, y1, x2, y2, [(position, color)]). Returns the numbers of the paint and of its colour"""
        s = self.add('Stroke', shape, thickness=stroke, cap=1, join=1) if stroke else self.add('Fill', shape)
        if gradient:
            kind, x1, y1, x2, y2, stops = gradient
            c = self.add('LinearGradient' if kind == 'linear' else 'RadialGradient', s, startX=x1, startY=y1, endX=x2, endY=y2)
            for pos, col in stops: self.add('GradientStop', c, position=pos, colorValue=col)
        else:
            c = self.add('SolidColor', s, colorValue=color)
            if bind: self.bind('SolidColor', 'colorValue', *bind)
        return s, c

    def shape(self, x=0, y=0, parent=0, color=None, stroke=None, gradient=None, name=None, rect=None, ellipse=None, points=None,
              closed=True, radius=0, bind=None, bind_width=None, **p):
        """rect or ellipse: (width, height), its middle at x, y. points: [(x, y)] or [(x, y, corner radius)].
        stroke: (thickness, color). bind: path of the fill's colour in a view model. Returns a dict of numbers"""
        r = {'shape': self.add('Shape', parent, name=name, x=x, y=y, **p)}
        if rect:
            r['path'] = self.add('Rectangle', r['shape'], width=rect[0], height=rect[1], cornerRadiusTL=radius, linkCornerRadius=True)
            if bind_width: self.bind('Rectangle', 'width', *bind_width)
        if ellipse: r['path'] = self.add('Ellipse', r['shape'], width=ellipse[0], height=ellipse[1])
        if points:
            r['path'] = self.add('PointsPath', r['shape'], isClosed=closed)
            for q in points: self.add('StraightVertex', r['path'], x=q[0], y=q[1], radius=q[2] if len(q) > 2 else radius)
        if color is not None or gradient: r['paint'], r['color'] = self.paint(r['shape'], color, gradient=gradient, bind=bind)
        if stroke: r['stroke'], r['stroke_color'] = self.paint(r['shape'], stroke[1], stroke=stroke[0])
        return r

    def text(self, x, y, runs, font, size, color, parent=0, name=None, align=0, width=None, origin=(0, 0), bind=None):
        """runs: [(name, text)]. font: number of the asset. align: 0 left, 1 right, 2 centre. bind: path of a text in a view model"""
        t = self.add('Text', parent, name=name, x=x, y=y, alignValue=align, sizingValue=1 if width else 0, width=width, originX=origin[0], originY=origin[1])
        s = self.add('TextStylePaint', t, fontSize=size, fontAssetId=font)
        c = self.paint(s, color)[1]
        r = []
        for n, v in runs:
            r.append(self.add('TextValueRun', t, name=n, styleId=s, text=v))
            if bind: self.bind('TextValueRun', 'text', *bind)
        return {'text': t, 'style': s, 'color': c, 'runs': r}

    def ease(self, x1=.42, y1=0, x2=.58, y2=1): return self.add('CubicEaseInterpolator', x1=x1, y1=y1, x2=x2, y2=y2)

    def event(self, name, url=None, **props):
        e = self.add('OpenUrlEvent', url=url, targetValue=0, name=name) if url else self.add('Event', name=name)
        for k, v in props.items():
            self.add('CustomProperty' + ('Boolean' if isinstance(v, bool) else 'String' if isinstance(v, str) else 'Number'), e, name=k, propertyValue=v)
        self.events[name] = e
        return e

    # after all objects: animations, then state machines
    def animation(self, name, seconds, keys, loop=0, fps=60):
        """keys: {(number, class, property): [(seconds, value, ease)]}. ease: number of an ease(), none: linear, 'hold'.
        loop: 0 once, 1 again and again, 2 there and back"""
        self.write()
        self.f.add('LinearAnimation', name=name, fps=fps, duration=round(seconds * fps), loopValue=loop)
        for (obj, cls, prop_name), frames in keys.items():
            k, kind = prop(cls, prop_name)
            self.f.add('KeyedObject', objectId=self.at[obj])
            self.f.add('KeyedProperty', propertyKey=k)
            for fr in frames:
                e = fr[2] if len(fr) > 2 else None
                self.f.add('KeyFrame' + kind, frame=round(fr[0] * fps), interpolationType=0 if e == 'hold' else 2 if e is not None else 1,
                           interpolatorId=self.at[e] if isinstance(e, int) else None, value=fr[1])
        self.anims.append(name)

    def machine(self, name, inputs, layers, listeners=()):
        """inputs: {name: start value; None is a trigger}
        layers: [{state: [...]}]. A state is 'entry', 'any', 'exit', an animation's name or 'name#animation'; or its value is
        {'blend': (input, {animation: value}), 'to': [...]}. In the list: 'event:Name' (fired when the state starts) and transitions
        (state, [condition], {'duration': ms, 'exit': seconds}). A condition: (input, op, value), (bool, value) or (trigger,)
        listeners: [(object, 'click', [action])]. An action: (input, value), (trigger,), 'event:Name' or ('follow', object)"""
        f, names = self.f, list(inputs)
        f.add('StateMachine', name=name)
        for n, v in inputs.items():
            if v is None: f.add('StateMachineTrigger', name=n)
            elif isinstance(v, bool): f.add('StateMachineBool', name=n, value=v)
            else: f.add('StateMachineNumber', name=n, value=v)
        fixed = {'any': 'AnyState', 'entry': 'EntryState', 'exit': 'ExitState'}
        for ln, layer in enumerate(layers):
            f.add('StateMachineLayer', name=f'Layer {ln + 1}')
            order = list(fixed) + [s for s in layer if s not in fixed]
            for s in order:
                v = layer.get(s, [])
                blend = v.get('blend') if isinstance(v, dict) else None
                if blend: v = v.get('to', [])
                if s in fixed: f.add(fixed[s])
                elif blend:
                    f.add('BlendState1DInput', inputId=names.index(blend[0]))
                    for a, at in blend[1].items(): f.add('BlendAnimation1D', animationId=self.anims.index(a), value=at)
                else: f.add('AnimationState', animationId=self.anims.index(s.split('#')[-1]))
                for e in [x for x in v if isinstance(x, str)]: f.add('StateMachineFireEvent', eventId=self.at[self.events[e[6:]]], occursValue=0)
                for to, conds, *more in [x for x in v if not isinstance(x, str)]:
                    m = more[0] if more else {}
                    f.add('StateTransition', stateToId=order.index(to), flags=4 if 'exit' in m else 0, duration=m.get('duration', 0),
                          exitTime=round(m.get('exit', 0) * 1000))
                    for c in conds:
                        i = names.index(c[0])
                        if len(c) == 1: f.add('TransitionTriggerCondition', inputId=i)
                        elif len(c) == 2: f.add('TransitionBoolCondition', inputId=i, opValue=0 if c[1] else 1)
                        else: f.add('TransitionNumberCondition', inputId=i, opValue=OPS[c[1]], value=c[2])
        for obj, kind, actions in listeners:
            f.add('StateMachineListenerSingle', targetId=self.at[obj], listenerTypeValue=LISTEN[kind])
            for a in actions:
                if a[0] == 'follow': f.add('ListenerAlignTarget', targetId=self.at[a[1]])
                elif isinstance(a, str): f.add('ListenerFireEvent', eventId=self.at[self.events[a[6:]]])
                elif len(a) == 1: f.add('ListenerTriggerChange', inputId=names.index(a[0]))
                elif isinstance(a[1], bool): f.add('ListenerBoolChange', inputId=names.index(a[0]), value=int(a[1]))
                else: f.add('ListenerNumberChange', inputId=names.index(a[0]), value=a[1])


def all_props(cls):
    r = {}
    while cls in CLASSES: r, cls = {**CLASSES[cls][2], **r}, CLASSES[cls][1]
    return r


def view_model(f, index, name, props, instances):
    """Before the artboards. props: {name: kind}: Number, String, Boolean, Color, Trigger, AssetImage, or ('EnumCustom', number of
    the enum). instances: {name: {prop: value}}"""
    f.add('ViewModel', name=name)
    for n, k in props.items():
        if isinstance(k, tuple): f.add('ViewModelProperty' + k[0], name=n, enumId=k[1])
        else: f.add('ViewModelProperty' + k, name=n)
    for iname, vals in instances.items():
        f.add('ViewModelInstance', name=iname, viewModelId=index)
        for i, (n, k) in enumerate(props.items()):
            k = 'Enum' if isinstance(k, tuple) else k
            f.add('ViewModelInstance' + k, viewModelPropertyId=i, **({'propertyValue': vals[n]} if n in vals else {}))


def enum(f, name, choices):
    f.add('DataEnumCustom', name=name)
    for c in choices: f.add('DataEnumValue', key=c, value=c)


def font(f, number, name, data):
    """data None: the game gives the font"""
    f.add('FontAsset', name=name, assetId=number)
    if data: f.add('FileAssetContents', bytes=data)


def image(f, number, name, w, h, data):
    f.add('ImageAsset', name=name, assetId=number, width=w, height=h)
    if data: f.add('FileAssetContents', bytes=data)
