/// @desc pictures of the autotest
if (shot != "")
{
    show_debug_message("RV: shot " + shot);
    if (os_browser == browser_not_a_browser && os_type != os_android) screen_save($"gmrive_autotest_{shot}.png");
    shot = "";
}
if (film != "" && page != undefined && instanceof(page) == "RvDragon" && page.film_time >= 0)
{
    if (film == "1" || film_frame mod 60 == 45 || (film_frame > 440 && film_frame < 500 && film_frame mod 15 == 0)) screen_save($"show/{string_replace_all(string_format(film_frame, 4, 0), " ", "0")}.png");
    if (++film_frame >= 900) game_end();
}
