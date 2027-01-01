/// The demo's controller: a menu, one page at a time, and the autotest
display_set_gui_size(RV_W, RV_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(RV_W, RV_H);
surface_resize(application_surface, RV_W, RV_H);

page = undefined;
want = "";          // the page to open next
message = "Loading...";
file_button = 0; file_cockpit = 0; file_dragon = 0; file_hero = 0; file_health = 0; file_loading = 0; file_monsters = 0;
waiting = 0;

start = function()
{
    if (rive_init() != RiveError.Ok) { message = rive_last_error(); return; }
    var _done = function(_file, _ok) { waiting--; if (!_ok) message = rive_last_error(); else if (waiting == 0) want = film == "" ? "cockpit" : film_page; };
    waiting = 7;
    file_button = rive_file_load("gmrive_button.riv", _done);
    file_cockpit = rive_file_load("gmrive_cockpit.riv", _done);
    file_dragon = rive_file_load("gmrive_dragon.riv", _done);
    file_hero = rive_file_load("gmrive_hero.riv", _done);
    file_health = rive_file_load("gmrive_health.riv", _done);
    file_loading = rive_file_load("gmrive_loading.riv", _done);
    file_monsters = rive_file_load("gmrive_monsters.riv", _done);
};
open = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "menu": page = new RvMenu(); break;
        case "cockpit": page = new RvCockpit(); break;
        case "dragon": page = new RvDragon(); break;
        case "hero": page = new RvHero(); break;
        case "health": page = new RvHealth(); break;
        case "loading": page = new RvLoading(); break;
        case "crowd": page = new RvCrowd(); break;
        case "monster": page = new RvMonster(); break;
        case "party": page = new RvParty(); break;
        case "cards": page = new RvCards(); break;
    }
};

// Unattended run: GMRIVE_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser
var _auto = RV_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMRIVE_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) _auto = true;
run = undefined;
// The films: GMRIVE_FILM=1 (cockpit) or dragon; quick or dragonquick for a few pictures
film = !_auto && os_browser == browser_not_a_browser ? environment_get_variable("GMRIVE_FILM") : "";
film_frame = 0;
film_page = string_pos("dragon", film) == 1 ? "dragon" : "cockpit";
film_last = film_page == "dragon" ? 900 : 720;
film_step = 1 / 30;
// The clips: GMRIVE_SHOW=<page>:<from>:<to>, in seconds, and :<number of its first picture>, so that several games can share the work. 60 pictures a second, 1920 x 1080 made from 3840 x 2160, in gmrive_show/. GMRIVE_QUICK=<n>: only each n-th picture, smaller
show = !_auto && os_browser == browser_not_a_browser ? environment_get_variable("GMRIVE_SHOW") : "";
show_from = 0; show_to = 10; show_each = 1; show_first = 0; show_small = -1;
if (show != "")
{
    var _part = string_split(show, ":"), _each = environment_get_variable("GMRIVE_QUICK");
    film = "show"; film_page = _part[0]; film_step = 1 / 60; show_from = real(_part[1]); show_to = real(_part[2]);
    if (array_length(_part) > 3) show_first = real(_part[3]);
    if (_each != "") show_each = real(_each);
    surface_resize(application_surface, 3840, 2160);
    rive_set_pixel_ratio(3);
    exception_unhandled_handler(function(_e) { show_debug_message("ERROR " + _e.longMessage); return 1; });
}
// Draw: the page on an application surface with four dots for each dot of the clip. Draw GUI: that one made smaller, in a file
show_page = function() { if (variable_struct_exists(page, "detail")) page.detail = 3; page.draw(); };
show_save = function()
{
    var _n = round(show_from * 60), _f = film_frame - 1, _w = show_each == 1 ? 1920 : 960;
    if (_f >= _n && (_f - _n) mod show_each == 0)
    {
        if (!surface_exists(show_small)) show_small = surface_create(_w, _w * 9 / 16);
        surface_set_target(show_small);
        gpu_push_state(); gpu_set_tex_filter(true); gpu_set_blendenable(false);
        draw_surface_stretched(application_surface, 0, 0, _w, _w * 9 / 16);
        gpu_pop_state();
        surface_reset_target();
        surface_save(show_small, $"gmrive_show/{string_replace_all(string_format(show_first + (_f - _n) div show_each, 4, 0), " ", "0")}.png");
    }
    if (_f >= round(show_to * 60) - 1) game_end();
};
shot = "";
if (_auto)
{
    run = new RvAutotest();
    exception_unhandled_handler(function(_e)
    {
        show_debug_message($"RV: exception {_e.message} {_e.longMessage} {_e.stacktrace}");
        if (variable_global_exists("rv_run")) global.rv_run.write($"{_e.message}\nRESULT=FAIL\n");
        return 1;
    });
}
else start();
