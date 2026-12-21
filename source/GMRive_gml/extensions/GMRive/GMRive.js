/* GMRive for HTML5: the same functions as the C++ of the other platforms (source/src), on top of Rive's own web runtime. That
 * runtime is in the Included Files rive.js and rive.wasm, and is fetched when rive_init is called.
 *
 * Rive draws on a canvas of its own that nobody sees; the picture is copied into the texture of the surface that is
 * GameMaker's target.
 */
var GMRive_web = (function () {
    'use strict';
    var OK = 0, NOT_READY = -1, INVALID_HANDLE = -2, NOT_FOUND = -3, WRONG_TYPE = -4, INVALID_DATA = -5, INVALID_ARGUMENT = -6, NOT_SUPPORTED = -7, GRAPHICS = -8;
    var TOLD_FILE = 0, TOLD_EVENT = 1, TOLD_DATA = 2;
    var DEG = 180 / Math.PI;
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    var api = {}, error = '';
    var rive = null;        // the runtime, when it is there
    var state = 0;          // 0 rive_init was not called, 1 fetching, 2 ready, -1 failed
    var turn = 0;           // counts rive_init and rive_shutdown: what was started before is not ours any more
    var files = {}, players = {}, next = 0;
    var canvas = null, renderer = null, matrix = null, frame = null, gl = null, checked = false, flat = null;
    var listener = null, told = [], queued = [];

    function fail(code, why) { error = why; return code; }
    function finite(v) { return typeof v === 'number' && isFinite(v); }
    function has(o, k) { return Object.prototype.hasOwnProperty.call(o, k); }
    // GameMaker's numbers can be objects { type, value } or 64-bit ones
    function num(v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); }

    // The folder this file is in: the Included Files are beside it
    var home = (function () {
        if (typeof document === 'undefined') return '';
        var s = document.currentScript && document.currentScript.src;
        if (!s) {
            var all = document.getElementsByTagName('script');
            for (var i = 0; i < all.length; i++) if (/GMRive\.js([?#]|$)/.test(all[i].src)) s = all[i].src;
        }
        return s ? s.replace(/[?#].*$/, '').replace(/[^\/]*$/, '') : new URL('html5game/', document.baseURI).href;
    })();

    // ------------------------------------------------------------------------------------------------- telling the game
    // One call of the game's function, as code_gen/core/GMExtWire.h writes it: handle, "run", an array of 4 tagged values
    var TAG_ARRAY = 254, TAG_S32 = 6, TAG_STRING = 11, RUN = 1;
    function put_u32(o, v) { o.push(v & 255, v >> 8 & 255, v >> 16 & 255, v >>> 24); }
    function put_text(o, s) {
        var b = enc.encode(s);
        o.push(TAG_STRING);
        put_u32(o, b.length);
        for (var i = 0; i < b.length; i++) o.push(b[i]);
        o.push(0);
    }
    function tell(what, id, name, json) {
        if (!listener) return;
        var o = Array.prototype.slice.call(listener);
        o.push(RUN, TAG_ARRAY, 4, 0, TAG_S32);
        put_u32(o, what);
        o.push(TAG_S32);
        put_u32(o, id);
        put_text(o, name);
        put_text(o, json);
        told.push(o);
    }

    // ----------------------------------------------------------------------------------------------------- the runtime
    function script(url) {
        return new Promise(function (done, failed) {
            if (window.GMRive_runtime) { done(); return; }
            var s = document.createElement('script');
            s.src = url;
            s.onload = function () { if (window.GMRive_runtime) done(); else failed(new Error(url + ' is not Rive\'s runtime')); };
            s.onerror = function () { failed(new Error(url + ' was not found')); };
            document.head.appendChild(s);
        });
    }
    function begin(runtime, mine) {
        rive = runtime;
        if (mine !== turn) return;
        var c = document.createElement('canvas');
        c.width = c.height = 16;
        renderer = rive.makeRenderer(c, false);
        if (!renderer) throw new Error('this browser has no WebGL 2');
        canvas = c;
        if (!matrix) {
            matrix = new rive.Mat2D();
            // pictures are decoded by the browser, some time after they were given
            var was = rive.finishImageDecode;
            rive.finishImageDecode = function () {
                was.apply(this, arguments);
                for (var p in players) players[p].changed = true;
            };
        }
        state = 2;
        for (var id in files) if (files[id].state === 1) read(+id);
    }
    function broken(e, mine) {
        if (mine !== turn) return;
        state = -1;
        error = 'Rive\'s web runtime did not start: ' + (e && e.message || e);
        console.error('GMRive: ' + error);
        for (var id in files) if (files[id].state === 1) { files[id].state = 3; files[id].bytes = null; tell(TOLD_FILE, +id, error, ''); }
    }

    api.__rive_set_listener = function (b) { listener = new Uint8Array(b.slice(0, 8)); return OK; };
    api.__rive_set_graphics = function () { return OK; };
    api.__rive_init = function (folder) {
        if (state > 0) return OK;
        if (typeof WebAssembly === 'undefined') { state = -1; return fail(NOT_SUPPORTED, 'this browser has no WebAssembly'); }
        folder = folder ? new URL(folder.replace(/\/?$/, '/'), document.baseURI).href : home;
        state = 1;
        var mine = ++turn;
        var start = function (file) { return window.GMRive_runtime({ locateFile: function () { return folder + file; } }); };
        (rive ? Promise.resolve(rive) : script(folder + 'rive.js').then(function () {
            // the second one is for older browsers
            return start('rive.wasm').catch(function () { return start('rive_fallback.wasm'); });
        })).then(function (r) { begin(r, mine); }).catch(function (e) { broken(e, mine); });
        return OK;
    };
    api.rive_shutdown = function () {
        if (state === 0) return OK;
        turn++;
        for (var p in players) api.rive_player_destroy(+p);
        for (var f in files) api.rive_file_destroy(+f);
        if (canvas) {
            // the browser only allows a few of them
            var x = canvas.getContext('webgl2'), lose = x && x.getExtension('WEBGL_lose_context');
            try { renderer.delete(); } catch (e) { /* already gone */ }
            if (lose) lose.loseContext();
        }
        canvas = renderer = frame = null;
        state = 0;
        return OK;
    };
    api.rive_is_ready = function () { return state === 2 ? 1 : 0; };
    api.rive_get_version = function () { return '1.0.0'; };
    api.rive_get_runtime_version = function () { return '2.61.0 (web)'; };
    api.rive_get_renderer = function () { return state === 2 ? 'Rive Renderer, WebGL 2 (Rive\'s web runtime)' : ''; };
    api.rive_last_error = function () { return error; };

    // ----------------------------------------------------------------------------------------------------------- files
    function file(id) {
        var f = files[id];
        if (!f) { fail(INVALID_HANDLE, 'there is no file ' + id); return null; }
        return f;
    }
    // size -1: up to the end
    function bytes(b, offset, size) {
        var have = b ? Math.min(b.size, b.ab.byteLength) : 0;
        if (size < 0) size = have - offset;
        if (b && offset >= 0 && size > 0 && offset + size <= have) return new Uint8Array(b.ab, offset, size).slice();
        fail(INVALID_ARGUMENT, size + ' bytes at ' + offset + ' don\'t fit in a buffer of ' + have);
        return null;
    }
    function read(id) {
        var f = files[id], b = f.bytes, mine = turn;
        f.bytes = null;
        var loader = new rive.CustomFileAssetLoader({
            loadContents: function (a, inside) {
                f.assets.push({ asset: a, name: a.name, file: a.uniqueFilename, type: a.isImage ? 'image' : a.isFont ? 'font' : a.isAudio ? 'audio' : '', inside: inside.length > 0 });
                return false;   // Rive decodes what is in the file
            }
        });
        // false: nothing is fetched from Rive's servers
        Promise.resolve().then(function () { return rive.load(b, loader, false); }).then(function (r) {
            if (mine !== turn || files[id] !== f) { if (r) r.unref(); return; }
            if (!r) throw new Error();
            f.rive = r;
            f.state = 2;
            tell(TOLD_FILE, id, '', '');
        }).catch(function (e) {
            if (mine !== turn || files[id] !== f) return;
            f.state = 3;
            error = 'not a .riv file, or damaged' + (e && e.message ? ': ' + e.message : '');
            tell(TOLD_FILE, id, error, '');
        });
    }
    api.__rive_file_open = function (ab) {
        var v = new DataView(ab), b = bytes(queued.shift(), v.getInt32(0, true), v.getInt32(4, true));
        if (state <= 0) { fail(NOT_READY, 'rive_init was not called, or failed'); return 0; }
        if (!b) return 0;
        if (b.length < 8 || b[0] !== 82 || b[1] !== 73 || b[2] !== 86 || b[3] !== 69) { fail(INVALID_DATA, 'not a .riv file, or damaged'); return 0; }
        if (b[4] !== 7) { fail(INVALID_DATA, 'the file is of another major version of Rive than this extension'); return 0; }
        var id = ++next;
        files[id] = { state: 1, bytes: b, rive: null, assets: [], used: 0, ended: false };
        if (state === 2) read(id);
        return id;
    };
    function release(f) { if (f.ended && f.used === 0 && f.rive) { f.rive.unref(); f.rive = null; } }
    api.rive_file_destroy = function (id) {
        var f = file(id);
        if (!f) return INVALID_HANDLE;
        delete files[id];
        f.ended = true;
        release(f);
        return OK;
    };
    api.rive_file_get_state = function (id) { return files[id] ? files[id].state : 0; };
    var KINDS = { string: 1, number: 2, boolean: 3, color: 4, list: 5, enumType: 6, trigger: 7, viewModel: 8, integer: 9, listIndex: 10, symbolListIndex: 10, image: 11, assetImage: 11, artboard: 12, font: 13, assetFont: 13 };
    function ready(f) {
        if (f.state === 2) return true;
        fail(NOT_READY, f.state === 3 ? 'the file could not be loaded' : 'the file is still loading');
        return false;
    }
    api.__rive_file_describe = function (id) {
        var f = file(id), o = { artboards: [], view_models: [], assets: [] }, i, k;
        if (!f || !ready(f)) return '{}';
        for (i = 0; i < f.rive.artboardCount(); i++) {
            var a = f.rive.artboardByIndex(i), b = { name: a.name, width: a.width, height: a.height, animations: [], state_machines: [] };
            for (k = 0; k < a.animationCount(); k++) {
                var l = a.animationByIndex(k);
                b.animations.push({ name: l.name, duration: l.duration / l.fps, fps: l.fps, loop: l.loopValue });
            }
            for (k = 0; k < a.stateMachineCount(); k++) {
                var m = a.stateMachineByIndex(k), s = new rive.StateMachineInstance(m, a), inputs = [];
                for (var n = 0; n < s.inputCount(); n++) { var x = s.input(n); inputs.push({ name: x.name, type: ['', 'number', 'bool', 'trigger'][kind(x)] }); }
                b.state_machines.push({ name: m.name, inputs: inputs });
                s.delete();
            }
            a.delete();
            o.artboards.push(b);
        }
        for (i = 0; i < f.rive.viewModelCount(); i++) {
            var v = f.rive.viewModelByIndex(i);
            o.view_models.push({ name: v.name, instances: v.getInstanceNames(), properties: v.getProperties().map(function (p) { return { name: p.name, type: KINDS[p.type] || 0 }; }) });
        }
        f.assets.forEach(function (q) { if (q.type) o.assets.push({ name: q.name, file: q.file, type: q.type, inside: q.inside }); });
        return JSON.stringify(o);
    };
    function is_picture(b) {
        return b[0] === 137 && b[1] === 80 && b[2] === 78 || b[0] === 255 && b[1] === 216 || b[0] === 82 && b[1] === 73 && b[8] === 87 && b[9] === 69;
    }
    function is_font(b) {
        var t = b[0] << 24 | b[1] << 16 | b[2] << 8 | b[3];
        return t === 0x00010000 || t === 0x4F54544F || t === 0x74727565 || t === 0x74746366;
    }
    // number, text, and the place after them, of an argument buffer
    function head(ab) {
        var v = new DataView(ab), n = v.getUint32(4, true), at = 9 + n;
        return { id: v.getInt32(0, true), name: dec.decode(new Uint8Array(ab, 8, n)), bytes: bytes(queued.shift(), v.getInt32(at, true), v.getInt32(at + 4, true)) };
    }
    api.__rive_file_set_asset = function (ab) {
        var h = head(ab), b = h.bytes;
        if (!b) return INVALID_ARGUMENT;
        var f = file(h.id);
        if (!f) return INVALID_HANDLE;
        if (!ready(f)) return NOT_READY;
        for (var i = 0; i < f.assets.length; i++) {
            var a = f.assets[i];
            if (a.name !== h.name && a.file !== h.name && a.file.replace(/\.[^.]*$/, '') !== h.name) continue;
            if (a.type === 'image') { if (!is_picture(b)) return fail(INVALID_DATA, 'not a picture that Rive can read (PNG, JPEG, WebP)'); }
            else if (a.type === 'font') { if (!is_font(b)) return fail(INVALID_DATA, 'not a font that Rive can read (TTF, OTF)'); }
            else return fail(NOT_SUPPORTED, 'only pictures and fonts can be given to a file');
            a.asset.decode(b);
            for (var p in players) players[p].changed = true;
            return OK;
        }
        return fail(NOT_FOUND, 'the file has no asset "' + h.name + '"');
    };

    // --------------------------------------------------------------------------------------------------------- players
    function player(id) {
        var p = players[id];
        if (!p) { fail(INVALID_HANDLE, 'there is no player ' + id); return null; }
        return p;
    }
    function create(id, board, scene, animation) {
        var f = file(id);
        if (!f || !ready(f)) return 0;
        var a = board ? f.rive.artboardByName(board) : f.rive.defaultArtboard();
        if (!a) { fail(NOT_FOUND, board ? 'the file has no artboard "' + board + '"' : 'the file has no artboard'); return 0; }
        var p = { file: f, artboard: a, machine: null, animation: null, inputs: {}, data: null, values: {}, watched: [], changed: true, moving: true, picture: 0, told: 0 }, m = null, l = null;
        if (animation) {
            l = scene ? a.animationByName(scene) : a.animationCount() ? a.animationByIndex(0) : null;
            if (!l) { a.delete(); fail(NOT_FOUND, 'the artboard has no animation "' + scene + '"'); return 0; }
        } else if (scene) {
            m = a.stateMachineByName(scene);
            if (!m) { a.delete(); fail(NOT_FOUND, 'the artboard has no state machine "' + scene + '"'); return 0; }
        } else if (a.stateMachineCount()) m = a.stateMachineByIndex(0);
        else if (a.animationCount()) l = a.animationByIndex(0);
        if (m) {
            p.machine = new rive.StateMachineInstance(m, a);
            for (var i = 0; i < p.machine.inputCount(); i++) { var x = p.machine.input(i); p.inputs[x.name] = x; }
        }
        if (l) p.animation = new rive.LinearAnimationInstance(l, a);
        f.used++;
        players[++next] = p;
        return next;
    }
    api.rive_player_create = function (f, a, s) { return create(f, a, s, false); };
    api.rive_player_create_animation = function (f, a, s) { return create(f, a, s, true); };
    api.rive_player_destroy = function (id) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        delete players[id];
        if (p.machine) p.machine.delete();
        if (p.animation) p.animation.delete();
        p.artboard.delete();
        if (p.data) p.data.unref();
        p.file.used--;
        release(p.file);
        return OK;
    };
    api.rive_player_exists = function (id) { return players[id] ? 1 : 0; };
    // Rive keeps events until the next step. The pointer makes some between two steps: they are gone after it
    function tell_events(id, p) {
        var n = p.machine.reportedEventCount();
        for (var i = p.told; i < n; i++) {
            var e = p.machine.reportedEventAt(i);
            if (!e) continue;
            var o = { delay: e.delay || 0 };
            if (e.url !== undefined) { o.url = e.url; o.target = e.target || '_blank'; }
            o.properties = e.properties || {};
            tell(TOLD_EVENT, id, e.name, JSON.stringify(o));
        }
        p.told = n;
    }
    api.rive_player_advance = function (id, seconds) {
        var p = player(id), moves, i;
        if (!p) return 0;
        if (!(seconds >= 0)) seconds = 0;
        if (p.machine) {
            tell_events(id, p);
            moves = p.machine.advanceAndApply(seconds);
            p.told = 0;
            tell_events(id, p);
        } else if (p.animation) {
            moves = p.animation.advance(seconds);
            p.animation.apply(1);
            p.artboard.advance(seconds);
        } else moves = p.artboard.advance(seconds);
        for (i = 0; i < p.watched.length; i++) {
            var w = p.watched[i];
            if (!w.value.hasChanged) continue;
            w.value.clearChanges();
            tell(TOLD_DATA, id, w.path, '');
        }
        var changed = moves || p.moving || p.changed || p.artboard.didChange();
        p.moving = moves;
        p.changed = false;
        if (changed) p.picture++;
        return changed ? 1 : 0;
    };
    api.__rive_player_picture = function (id) { return players[id] ? players[id].picture : 0; };
    api.rive_player_get_width = function (id) { var p = player(id); return p ? p.artboard.width : 0; };
    api.rive_player_get_height = function (id) { var p = player(id); return p ? p.artboard.height : 0; };
    api.rive_player_set_size = function (id, w, h) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!(w > 0 && h > 0 && w <= 1e6 && h <= 1e6)) return fail(INVALID_ARGUMENT, 'the size of an artboard has to be above 0');
        p.artboard.width = w;
        p.artboard.height = h;
        p.changed = true;
        return OK;
    };
    api.rive_player_reset_size = function (id) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        p.artboard.resetArtboardSize();
        p.changed = true;
        return OK;
    };

    function kind(x) { return x.type === rive.SMIInput.number ? 1 : x.type === rive.SMIInput.bool ? 2 : x.type === rive.SMIInput.trigger ? 3 : 0; }
    function as_kind(x) { var k = kind(x); return k === 1 ? x.asNumber() : k === 2 ? x.asBool() : x.asTrigger(); }
    function input(p, name, path) { return (path ? p.artboard.inputByPath(name, path) : has(p.inputs, name) ? p.inputs[name] : null) || null; }
    function no_input(name) { return fail(NOT_FOUND, 'the state machine has no input "' + name + '"'); }
    api.__rive_player_input_set = function (id, name, path, value) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!finite(value)) return fail(INVALID_ARGUMENT, 'not a number');
        var x = input(p, name, path);
        if (!x) return no_input(name);
        var k = kind(x), y = as_kind(x);
        if (k === 1) y.value = value;
        else if (k === 2) y.value = value > 0.5;
        else if (value > 0.5) y.fire();
        p.changed = true;
        return OK;
    };
    api.__rive_player_input_get = function (id, name, path) {
        var p = player(id);
        if (!p) return 0;
        var x = input(p, name, path);
        if (!x) { no_input(name); return 0; }
        return kind(x) === 3 ? 0 : Number(as_kind(x).value);
    };
    api.__rive_player_input_type = function (id, name, path) {
        var p = player(id), x = p ? input(p, name, path) : null;
        return x ? kind(x) : 0;
    };
    api.rive_player_pointer = function (id, what, x, y, finger) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (what < 0 || what > 3) return fail(INVALID_ARGUMENT, 'an unknown RivePointer');
        if (!finite(x) || !finite(y)) return fail(INVALID_ARGUMENT, 'the place of the pointer is not a number');
        if (!p.machine) return OK;
        if (what === 0) p.machine.pointerMove(x, y, finger);   // didChange says whether that moved anything
        else {
            if (what === 1) p.machine.pointerDown(x, y, finger);
            else if (what === 2) p.machine.pointerUp(x, y, finger);
            else p.machine.pointerExit(x, y, finger);
            p.changed = true;
        }
        return OK;
    };
    api.rive_player_hit_test = function (id, x, y) { var p = player(id); return p && p.machine && p.machine.listensToButtonAt(x, y, 0) ? 1 : 0; };

    function run(p, name, path) {
        var r = path ? p.artboard.textByPath(name, path) : p.artboard.textRun(name);
        if (!r) fail(NOT_FOUND, 'the artboard has no text run "' + name + '"');
        return r || null;
    }
    api.__rive_player_text_set = function (id, name, path, value) {
        var p = player(id), r = p ? run(p, name, path) : null;
        if (!p) return INVALID_HANDLE;
        if (!r) return NOT_FOUND;
        r.text = value;
        p.changed = true;
        return OK;
    };
    api.__rive_player_text_get = function (id, name, path) { var p = player(id), r = p ? run(p, name, path) : null; return r ? r.text : ''; };

    function node(p, name) {
        var n = p.artboard.node(name) || p.artboard.rootBone(name) || p.artboard.transformComponent(name);
        if (!n) fail(NOT_FOUND, 'the artboard has no node "' + name + '"');
        return n || null;
    }
    api.rive_player_node_set = function (id, name, what, value) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!finite(value)) return fail(INVALID_ARGUMENT, 'not a number');
        var n = node(p, name);
        if (!n) return NOT_FOUND;
        if (what === 0 || what === 1) {
            if (n.x === undefined) return fail(WRONG_TYPE, 'only nodes and root bones can be moved');
            if (what) n.y = value; else n.x = value;
        } else if (what === 2) n.rotation = value / DEG;
        else if (what === 3) n.scaleX = value;
        else if (what === 4) n.scaleY = value;
        else return fail(INVALID_ARGUMENT, 'this RiveNode can only be read');
        p.changed = true;
        return OK;
    };
    api.rive_player_node_get = function (id, name, what) {
        var p = player(id), n = p ? node(p, name) : null, m, v;
        if (!n) return 0;
        switch (what) {
            case 0: return n.x || 0;
            case 1: return n.y || 0;
            case 2: return n.rotation * DEG;
            case 3: return n.scaleX;
            case 4: return n.scaleY;
            case 5: case 6:
                m = n.worldTransform();
                v = what === 5 ? m.tx : m.ty;
                m.delete();
                return v;
        }
        fail(INVALID_ARGUMENT, 'an unknown RiveNode');
        return 0;
    };
    api.rive_player_apply_animation = function (id, name, time, mix) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!finite(time) || !finite(mix)) return fail(INVALID_ARGUMENT, 'not a number');
        var a = p.artboard.animationByName(name);
        if (!a) return fail(NOT_FOUND, 'the artboard has no animation "' + name + '"');
        var i = new rive.LinearAnimationInstance(a, p.artboard);
        i.time = time;
        i.apply(Math.min(Math.max(mix, 0), 1));
        i.delete();
        p.artboard.advance(0);
        p.picture++;
        return OK;
    };
    api.rive_player_get_time = function (id) { var p = player(id); return p && p.animation ? p.animation.time : 0; };
    api.rive_player_set_time = function (id, time) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!p.animation) return fail(WRONG_TYPE, 'only players of one animation have a time');
        if (!finite(time)) return fail(INVALID_ARGUMENT, 'not a number');
        p.animation.time = time;
        p.changed = true;
        return OK;
    };

    // ----------------------------------------------------------------------------------------------------- view models
    api.rive_player_bind = function (id, model, instance) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        var v = model ? p.file.rive.viewModelByName(model) : p.file.rive.defaultArtboardViewModel(p.artboard);
        if (!v) return fail(NOT_FOUND, model ? 'the file has no view model "' + model + '"' : 'the artboard has no view model');
        var i = instance ? v.instanceByName(instance) : v.defaultInstance() || v.instance();
        if (!i) return fail(NOT_FOUND, 'the view model has no instance "' + instance + '"');
        p.watched = [];
        p.values = {};
        (p.machine || p.artboard).bindViewModelInstance(i);
        if (p.data) p.data.unref();
        p.data = i;
        p.changed = true;
        return OK;
    };
    var GET = { 1: 'string', 2: 'number', 3: 'boolean', 4: 'color', 6: 'enum', 7: 'trigger', 11: 'image' };
    // { kind, value } of a path, or null
    function value(p, path) {
        if (!p.data) { fail(NOT_READY, 'rive_player_bind first'); return null; }
        if (has(p.values, path)) return p.values[path];
        var parts = path.split('/'), name = parts.pop(), model = p.data, found = null;
        for (var i = 0; i < parts.length && model; i++) model = model.viewModel(parts[i]);
        if (model) model.getProperties().forEach(function (q) { if (q.name === name) found = q; });
        if (!found) { fail(NOT_FOUND, 'the view model has no value "' + path + '"'); return null; }
        var k = KINDS[found.type] || 0;
        return p.values[path] = { kind: k, value: GET[k] ? p.data[GET[k]](path) : null };
    }
    api.rive_player_data_type = function (id, path) { var p = player(id), v = p ? value(p, path) : null; return v ? v.kind : 0; };
    api.__rive_player_data_set_number = function (id, path, x) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        var v = value(p, path);
        if (!v) return p.data ? NOT_FOUND : NOT_READY;
        if (!finite(x)) return fail(INVALID_ARGUMENT, 'not a number');
        if (v.kind === 2) v.value.value = x;
        else if (v.kind === 3) v.value.value = x > 0.5;
        else if (v.kind === 4) v.value.value = x | 0;
        else if (v.kind === 7) { if (x > 0.5) v.value.trigger(); }
        else if (v.kind === 6) {
            if (x < 0 || x >= v.value.values.length) return fail(INVALID_ARGUMENT, '"' + path + '" has no choice of that number');
            v.value.valueIndex = Math.floor(x);
        } else return fail(WRONG_TYPE, '"' + path + '" is not a number');
        p.changed = true;
        return OK;
    };
    api.__rive_player_data_set_text = function (id, path, x) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        var v = value(p, path);
        if (!v) return p.data ? NOT_FOUND : NOT_READY;
        if (v.kind === 6) { if (v.value.values.indexOf(x) < 0) return fail(INVALID_ARGUMENT, '"' + path + '" has no choice "' + x + '"'); }
        else if (v.kind !== 1) return fail(WRONG_TYPE, '"' + path + '" is not a text');
        v.value.value = x;
        p.changed = true;
        return OK;
    };
    api.__rive_player_data_get_number = function (id, path) {
        var p = player(id), v = p ? value(p, path) : null;
        if (!v) return 0;
        switch (v.kind) {
            case 2: return v.value.value;
            case 3: return v.value.value ? 1 : 0;
            case 4: return v.value.value >>> 0;
            case 6: return v.value.valueIndex;
        }
        fail(WRONG_TYPE, '"' + path + '" is not a number');
        return 0;
    };
    api.__rive_player_data_get_text = function (id, path) {
        var p = player(id), v = p ? value(p, path) : null;
        if (!v) return '';
        if (v.kind === 1 || v.kind === 6) return v.value.value;
        fail(WRONG_TYPE, '"' + path + '" is not a text');
        return '';
    };
    api.__rive_player_data_set_image = function (ab) {
        var h = head(ab);
        if (!h.bytes) return INVALID_ARGUMENT;
        var p = player(h.id);
        if (!p) return INVALID_HANDLE;
        var v = value(p, h.name);
        if (!v) return p.data ? NOT_FOUND : NOT_READY;
        if (v.kind !== 11) return fail(WRONG_TYPE, '"' + h.name + '" is not a picture');
        if (!is_picture(h.bytes)) return fail(INVALID_DATA, 'not a picture that Rive can read (PNG, JPEG, WebP)');
        rive.decodeImage(h.bytes, function (image) {
            if (players[h.id] === p && image) { v.value.value(image.nativeImage || image); p.changed = true; }
            if (image) image.unref();
        });
        p.changed = true;
        return OK;
    };
    api.__rive_player_data_watch = function (id, path) {
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        var v = value(p, path);
        if (!v) return p.data ? NOT_FOUND : NOT_READY;
        if (!v.value) return fail(WRONG_TYPE, '"' + path + '" can\'t be watched');
        for (var i = 0; i < p.watched.length; i++) if (p.watched[i].path === path) return OK;
        v.value.clearChanges();
        p.watched.push({ path: path, value: v.value });
        return OK;
    };

    // --------------------------------------------------------------------------------------------------------- drawing
    api.__rive_draw_begin = function (w, h) {   // the colour is always see-through black here: GMRive_Tools asks for nothing else
        if (state !== 2) return fail(NOT_READY, 'rive_init was not called, is not finished or failed');
        if (frame) return fail(INVALID_ARGUMENT, 'the last drawing was not ended');
        w = Math.round(w);
        h = Math.round(h);
        if (!gl) {
            var c = document.getElementById('canvas') || document.querySelector('canvas');
            gl = c && (c.getContext('webgl2') || c.getContext('webgl'));
            if (!gl) return fail(GRAPHICS, 'the game does not draw with WebGL');
        }
        if (w === 0 && h === 0) {   // see __rive_target in GMRive_Tools
            gl.readPixels = function () {};
            return OK;
        }
        delete gl.readPixels;
        if (!(w >= 1 && h >= 1 && w <= 16384 && h <= 16384)) return fail(INVALID_ARGUMENT, 'a picture of ' + w + ' x ' + h + ' can\'t be drawn');
        if (!gl.getParameter(gl.FRAMEBUFFER_BINDING) || gl.getFramebufferAttachmentParameter(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE) !== gl.TEXTURE)
            return fail(GRAPHICS, 'no surface is the target');
        // it only grows: a new size for every picture would be slow
        if (canvas.width < w) canvas.width = w;
        if (canvas.height < h) canvas.height = h;
        renderer.clear();
        frame = { w: w, h: h, texture: gl.getFramebufferAttachmentParameter(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.FRAMEBUFFER_ATTACHMENT_OBJECT_NAME) };
        return OK;
    };
    api.__rive_draw_player = function (id, xx, xy, yx, yy, tx, ty, cx, cy, cw, ch) {
        if (!frame) return fail(INVALID_ARGUMENT, 'drawing was not begun');
        var p = player(id);
        if (!p) return INVALID_HANDLE;
        if (!finite(xx + xy + yx + yy + tx + ty)) return fail(INVALID_ARGUMENT, 'the place of the player is not a number');
        var clip = cx > 0 || cy > 0 || cx + cw < frame.w || cy + ch < frame.h;
        if (clip) renderer.saveClipRect(cx, cy, cx + cw, cy + ch);
        renderer.save();
        matrix.xx = xx; matrix.xy = xy; matrix.yx = yx; matrix.yy = yy; matrix.tx = tx; matrix.ty = ty;
        renderer.transform(matrix);
        p.artboard.draw(renderer);
        renderer.restore();
        if (clip) renderer.restoreClipRect();
        return OK;
    };
    api.__rive_draw_end = function () {
        if (!frame) return fail(INVALID_ARGUMENT, 'drawing was not begun');
        var f = frame, from = canvas, bad = 0;
        frame = null;
        renderer.flush();
        var two = typeof WebGL2RenderingContext !== 'undefined' && gl instanceof WebGL2RenderingContext, part = canvas.width !== f.w || canvas.height !== f.h;
        if (part && !two) {   // WebGL 1 can't take a part of a canvas
            if (!flat) flat = document.createElement('canvas');
            flat.width = f.w;
            flat.height = f.h;
            flat.getContext('2d').drawImage(canvas, 0, 0, f.w, f.h, 0, 0, f.w, f.h);
            from = flat;
        }
        var bound = gl.getParameter(gl.TEXTURE_BINDING_2D), flip = gl.getParameter(gl.UNPACK_FLIP_Y_WEBGL), pre = gl.getParameter(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL);
        if (!checked) while (gl.getError()) { /* an older error is not ours */ }
        gl.bindTexture(gl.TEXTURE_2D, f.texture);
        gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
        gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
        try {
            if (part && two) gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, f.w, f.h, gl.RGBA, gl.UNSIGNED_BYTE, from);
            else gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, gl.RGBA, gl.UNSIGNED_BYTE, from);
            if (!checked) bad = gl.getError();   // slow, so only once
        } catch (e) { bad = String(e && e.message || e); }
        gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, flip);
        gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, pre);
        gl.bindTexture(gl.TEXTURE_2D, bound);
        if (bad) return fail(GRAPHICS, 'WebGL: ' + bad);
        checked = true;
        return OK;
    };

    // ------------------------------------------------------------------------------------------------ extgen's plumbing
    api.GMRive_queue_buffer = function (ab, size) { queued.push({ ab: ab, size: size }); return 1; };
    api.GMRive_invocation_handler = function (ab, size) {
        if (!told.length) return 0;
        var n = Math.min(told.length, 65535), total = 3, i;
        for (i = 0; i < n; i++) total += told[i].length;
        if (total > size) return -total;   // a larger buffer, please
        var u = new Uint8Array(ab), at = 3;
        u[0] = TAG_ARRAY;
        u[1] = n & 255;
        u[2] = n >> 8;
        for (i = 0; i < n; i++) { u.set(told[i], at); at += told[i].length; }
        told.splice(0, n);
        return total;
    };

    // Calls api[name]. No JavaScript error may stop the game
    return function (name, args) {
        var a = Array.prototype.slice.call(args);
        for (var i = 0; i < a.length; i++) if (typeof a[i] !== 'number' && typeof a[i] !== 'string' && !(a[i] instanceof ArrayBuffer)) a[i] = a[i] === undefined || a[i] === null ? '' : num(a[i]);
        try { return api[name].apply(api, a); } catch (e) {
            error = 'Rive\'s web runtime: ' + (e && e.message || e);
            console.error('GMRive: ' + name + ': ' + error);
            return /version|renderer|last_error|describe|get_text|text_get/.test(name) ? '' : /create|open|exists|advance|_get|hit_test|type/.test(name) ? 0 : GRAPHICS;
        }
    };
})();

// One function for each export of the C++ (made by tools/web/make_exports.py)
function __EXT_NATIVE__GMRive_invocation_handler() { return GMRive_web('GMRive_invocation_handler', arguments); }
function __EXT_NATIVE__GMRive_queue_buffer() { return GMRive_web('GMRive_queue_buffer', arguments); }
function __EXT_NATIVE____rive_set_listener() { return GMRive_web('__rive_set_listener', arguments); }
function __EXT_NATIVE____rive_set_graphics() { return GMRive_web('__rive_set_graphics', arguments); }
function __EXT_NATIVE____rive_init() { return GMRive_web('__rive_init', arguments); }
function __EXT_NATIVE__rive_shutdown() { return GMRive_web('rive_shutdown', arguments); }
function __EXT_NATIVE__rive_is_ready() { return GMRive_web('rive_is_ready', arguments); }
function __EXT_NATIVE__rive_get_version() { return GMRive_web('rive_get_version', arguments); }
function __EXT_NATIVE__rive_get_runtime_version() { return GMRive_web('rive_get_runtime_version', arguments); }
function __EXT_NATIVE__rive_get_renderer() { return GMRive_web('rive_get_renderer', arguments); }
function __EXT_NATIVE__rive_last_error() { return GMRive_web('rive_last_error', arguments); }
function __EXT_NATIVE____rive_file_open() { return GMRive_web('__rive_file_open', arguments); }
function __EXT_NATIVE__rive_file_destroy() { return GMRive_web('rive_file_destroy', arguments); }
function __EXT_NATIVE__rive_file_get_state() { return GMRive_web('rive_file_get_state', arguments); }
function __EXT_NATIVE____rive_file_describe() { return GMRive_web('__rive_file_describe', arguments); }
function __EXT_NATIVE____rive_file_set_asset() { return GMRive_web('__rive_file_set_asset', arguments); }
function __EXT_NATIVE__rive_player_create() { return GMRive_web('rive_player_create', arguments); }
function __EXT_NATIVE__rive_player_create_animation() { return GMRive_web('rive_player_create_animation', arguments); }
function __EXT_NATIVE__rive_player_destroy() { return GMRive_web('rive_player_destroy', arguments); }
function __EXT_NATIVE__rive_player_exists() { return GMRive_web('rive_player_exists', arguments); }
function __EXT_NATIVE__rive_player_advance() { return GMRive_web('rive_player_advance', arguments); }
function __EXT_NATIVE____rive_player_picture() { return GMRive_web('__rive_player_picture', arguments); }
function __EXT_NATIVE__rive_player_get_width() { return GMRive_web('rive_player_get_width', arguments); }
function __EXT_NATIVE__rive_player_get_height() { return GMRive_web('rive_player_get_height', arguments); }
function __EXT_NATIVE__rive_player_set_size() { return GMRive_web('rive_player_set_size', arguments); }
function __EXT_NATIVE__rive_player_reset_size() { return GMRive_web('rive_player_reset_size', arguments); }
function __EXT_NATIVE____rive_player_input_set() { return GMRive_web('__rive_player_input_set', arguments); }
function __EXT_NATIVE____rive_player_input_get() { return GMRive_web('__rive_player_input_get', arguments); }
function __EXT_NATIVE____rive_player_input_type() { return GMRive_web('__rive_player_input_type', arguments); }
function __EXT_NATIVE__rive_player_pointer() { return GMRive_web('rive_player_pointer', arguments); }
function __EXT_NATIVE__rive_player_hit_test() { return GMRive_web('rive_player_hit_test', arguments); }
function __EXT_NATIVE____rive_player_text_set() { return GMRive_web('__rive_player_text_set', arguments); }
function __EXT_NATIVE____rive_player_text_get() { return GMRive_web('__rive_player_text_get', arguments); }
function __EXT_NATIVE__rive_player_node_set() { return GMRive_web('rive_player_node_set', arguments); }
function __EXT_NATIVE__rive_player_node_get() { return GMRive_web('rive_player_node_get', arguments); }
function __EXT_NATIVE__rive_player_apply_animation() { return GMRive_web('rive_player_apply_animation', arguments); }
function __EXT_NATIVE__rive_player_get_time() { return GMRive_web('rive_player_get_time', arguments); }
function __EXT_NATIVE__rive_player_set_time() { return GMRive_web('rive_player_set_time', arguments); }
function __EXT_NATIVE__rive_player_bind() { return GMRive_web('rive_player_bind', arguments); }
function __EXT_NATIVE__rive_player_data_type() { return GMRive_web('rive_player_data_type', arguments); }
function __EXT_NATIVE____rive_player_data_set_number() { return GMRive_web('__rive_player_data_set_number', arguments); }
function __EXT_NATIVE____rive_player_data_set_text() { return GMRive_web('__rive_player_data_set_text', arguments); }
function __EXT_NATIVE____rive_player_data_get_number() { return GMRive_web('__rive_player_data_get_number', arguments); }
function __EXT_NATIVE____rive_player_data_get_text() { return GMRive_web('__rive_player_data_get_text', arguments); }
function __EXT_NATIVE____rive_player_data_set_image() { return GMRive_web('__rive_player_data_set_image', arguments); }
function __EXT_NATIVE____rive_player_data_watch() { return GMRive_web('__rive_player_data_watch', arguments); }
function __EXT_NATIVE____rive_draw_begin() { return GMRive_web('__rive_draw_begin', arguments); }
function __EXT_NATIVE____rive_draw_player() { return GMRive_web('__rive_draw_player', arguments); }
function __EXT_NATIVE____rive_draw_end() { return GMRive_web('__rive_draw_end', arguments); }
