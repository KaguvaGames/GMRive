/// @desc pictures of the autotest
if (shot != "")
{
    show_debug_message("RV: shot " + shot);
    if (os_browser == browser_not_a_browser && os_type != os_android) screen_save($"gmrive_autotest_{shot}.png");
    shot = "";
}
