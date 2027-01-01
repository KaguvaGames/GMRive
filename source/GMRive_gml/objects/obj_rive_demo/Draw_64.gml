/// @desc
if (page != undefined && show != "") show_save();
else if (page != undefined) page.draw();
else if (run != undefined) run.draw();
else rv_text(RV_W / 2, RV_H / 2, message, c_white, 2, fa_center);
