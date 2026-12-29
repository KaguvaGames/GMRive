/// The demo's controller: a menu, one page at a time, and the autotest
display_set_gui_size(RV_W, RV_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(RV_W, RV_H);
surface_resize(application_surface, RV_W, RV_H);

page = undefined;
want = "";          // the page to open next
message = "Loading...";
file_button = 0; file_cockpit = 0; file_dragon = 0; file_hero = 0; file_health = 0; file_loading = 0;
waiting = 0;

start = function()
{
    if (rive_init() != RiveError.Ok) { message = rive_last_error(); return; }
    var _done = function(_file, _ok) { waiting--; if (!_ok) message = rive_last_error(); else if (waiting == 0) want = film == "" ? "cockpit" : film_page; };
    waiting = 6;
    file_button = rive_file_load("gmrive_button.riv", _done);
    file_cockpit = rive_file_load("gmrive_cockpit.riv", _done);
    file_dragon = rive_file_load("gmrive_dragon.riv", _done);
    file_hero = rive_file_load("gmrive_hero.riv", _done);
    file_health = rive_file_load("gmrive_health.riv", _done);
    file_loading = rive_file_load("gmrive_loading.riv", _done);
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
