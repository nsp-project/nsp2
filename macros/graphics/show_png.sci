function window=show_png(filename)
  // shows the image of a png file in a new window
  // (in the jupyter kernel, show_png is redefined to show it in the cell)
  path=absolute_file_name(filename);
  if ~file('exists',path) then
    error(sprintf('show_png: file %s does not exist',filename));
  end
  window=gtkwindow_new();
  window.set_title[file('tail',path)];
  if gtk_get_major_version() >= 4 then
    // the picture is scaled down when the window is made smaller
    window.set_child[gtk_picture_new_for_filename(path)];
    window.present[];
  else
    scrolled=gtkscrolledwindow_new();
    scrolled.set_propagate_natural_width[%t];
    scrolled.set_propagate_natural_height[%t];
    scrolled.add[gtk_image_new_from_file(path)];
    window.add[scrolled];
    window.show_all[];
  end
endfunction
