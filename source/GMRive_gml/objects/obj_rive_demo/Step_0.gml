/// @desc
if (want != "") { var _w = want; want = ""; open(_w); }
if (page != undefined)
{
    if (film != "" && instanceof(page) == "RvDragon")
    {
        page.film(film_frame / 30);
        exit;
    }
    page.step(min(delta_time / 1000000, 0.1));
    if (run == undefined && keyboard_check_pressed(vk_escape)) want = "menu";
}
