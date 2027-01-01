/// @desc pictures of the autotest
if (shot != "")
{
    show_debug_message("RV: shot " + shot);
    if (os_browser == browser_not_a_browser && os_type != os_android) screen_save($"gmrive_autotest_{shot}.png");
    shot = "";
}
if (film != "" && show == "" && page != undefined && variable_struct_exists(page, "film_time") && page.film_time >= 0)
{
    if (string_pos("quick", film) == 0 || film_frame mod 40 == 25) screen_save($"show/{string_replace_all(string_format(film_frame, 4, 0), " ", "0")}.png");
    if (++film_frame >= film_last) game_end();
}
