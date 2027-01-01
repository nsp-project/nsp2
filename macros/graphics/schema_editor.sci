// A small scicos-like block diagram editor using the Diagram, Block, Link,
// Connector and GridBlock objects (see also src/types-test/diagram.sce).
//
// D=schema_editor()    edit a new diagram, returns when the window is closed
// D=schema_editor(D)   edit the diagram D
// schema_editor(D,edit=%f)  only show D, returns immediately
//
// buttons Save, Load, Export, +, -, Center: above the drawing
// left button  : select and move (Shift: move all the selected objects,
//                Control: toggle the selection)
// right button : menu
// new link     : left clicks for the points (a click on a port connects the
//                link), right click to stop
// double click : open a super block
// Delete key   : delete the selected objects
// n key        : new block at the pointer position
// l key        : new link

// The next three functions draw the icons of the blocks, they are called
// by name when a block is drawn: draw_tumbi, draw_gmatrix and draw_vanne.

function im=draw_tumbi()
  im=grimage_create(x=0,y=0,w=10,h=10,fname=getenv('NSP')+'/config/tumbi.svg');
endfunction

function C=draw_gmatrix()
  // the icon is drawn in a temporary window, kept in a compound
  win=xget('window');
  tmp=max([winsid(),29])+1;
  xset('window',tmp);
  xrect(0,0,10,10);
  F=get_current_figure();
  F.draw_latter[];
  F.start_compound[];
  Matplot1(rand(40,40)*30,[0,0,10,10]);
  C=F.end_compound[];
  xset('window',win);
  C=C.full_copy[];
  C.unlink[];
  xdel(tmp);
endfunction

function C=draw_vanne()
  win=xget('window');
  tmp=max([winsid(),29])+1;
  xset('window',tmp);
  xrect(0,0,10,10);
  F=get_current_figure();
  F.draw_latter[];
  F.start_compound[];
  xfpolys([5,5,5;10,7,0;10,3,0],[2,2,2;4,7,0;0,7,4],[15,15,15]);
  xfarcs([3;10;4;6;0;180*64],15);
  xarcs([3;10;4;6;0;180*64],1);
  xset('font',2,6);
  xstringb(0,0,'String',10,10);
  C=F.end_compound[];
  xset('window',win);
  C=C.full_copy[];
  C.unlink[];
  xdel(tmp);
endfunction

function D=schema_editor(D,edit=%t,dim=[1000,1000],popup_dim=[600,400])
  // dim: size in pixels of the drawing, popup_dim: initial size of its visible
  // part, the rest is reached with the scrollbars.
  // The functions of the editor are local to avoid name clashes. The event
  // handler is found by its name because schema_editor is waiting.

  function w=schema_find_drawing(widget)
    // the drawing widget of a graphic window
    w=[];
    if is(widget,%types.GtkDrawingArea) || is(widget,%types.GtkGLArea) then
      w=widget;return;
    end
    L=widget.get_children[];
    for i=1:length(L)
      w=schema_find_drawing(L(i));
      if type(w,'short')<>'m' then return;end
    end
  endfunction

  function schema_popup(items,win,xc,yc)
    // items: list of list(label,sensitive,args), an empty label gives a
    // separator. (xc,yc): pixel position of the pointer
    global('schema_popover');
    drawing=schema_find_drawing(nsp_graphic_widget(win));
    if type(drawing,'short')=='m' then return;end
    if gtk_get_major_version() >= 4 then
      if exists('schema_popover','global') && ~isempty(schema_popover) then
        schema_popover.unparent[];
        schema_popover=[];
      end
    end
    menu=g_menu_new();
    section=g_menu_new();
    group=g_simple_action_group_new();
    for i=1:length(items)
      it=items(i);
      if it(1)=='' then
        menu.append_section["",section];
        section=g_menu_new();
        continue;
      end
      name='a'+string(i);
      group.add_action_entries[[name,"",""]];
      action=group.lookup_action[name];
      action.set_enabled[it(2)];
      action.connect["activate",schema_menu_action,it(3)];
      section.append_item[g_menu_item_new(it(1),'dm.'+name)];
    end
    menu.append_section["",section];
    popover=gtk_popover_menu_new_from_model(menu);
    popover.set_parent[drawing];
    popover.set_has_arrow[%f];
    popover.set_pointing_to[gdk_rectangle_new(xc,yc,1,1)];
    popover.insert_action_group["dm",group];
    schema_popover=popover;
    popover.popup[];
  endfunction

  // an entry of a popup menu is activated: args=list(kind,x,y,win)
  function schema_menu_action(action,parameter,args)
    schema_run(schema_menu_process,list(args));
  endfunction

  // a button of the toolbar is clicked: args=list(kind,win)
  function schema_button(button,args)
    schema_run(schema_menu_process,list(list(args(1),0,0,args(2))));
  endfunction

  // mouse events, menus, buttons and keys all go through schema_run: they are
  // ignored while one of them is processed (interactive construction of a
  // link for example)
  function schema_run(fn,args)
    persistent(busy=%f);
    if busy then return;end
    busy=%t;
    // busy must be reset even if an error occurs
    ok=execstr('fn(args(:))',errcatch=%t);
    busy=%f;
    if ~ok then printf('%s\n',catenate(lasterror(),sep='\n'));end
  endfunction

  // the diagram displayed in window win
  function D=schema_of(win)
    A=get_figure(win).children(1);
    D=A.children(1);
  endfunction

  function schema_attach(win,D)
    F=get_figure(win);
    A=F.children(1);
    A.children(1)=D;
    // kept with the window: schema_editor returns it when it is closed
    w=nsp_graphic_widget(win);
    w.set_data[diagram=D];
    F.invalidate[];
  endfunction

  // bounding box [xmin,ymin,xmax,ymax] of the objects of D, [] if empty
  function r=schema_bounds(D)
    r=[];
    L=D.children;
    for i=1:length(L)
      b=L(i).get_bounds[];
      if isempty(r) then
        r=b;
      else
        r=[min(r(1),b(1)),min(r(2),b(2)),max(r(3),b(3)),max(r(4),b(4))];
      end
    end
  endfunction

  function frect=schema_frect(D)
    // the drawing frame contains [0,100]x[0,100] and all the objects
    frect=[0,0,100,100];
    r=schema_bounds(D);
    if ~isempty(r) then
      frect=[min(0,r(1)-5),min(0,r(2)-5),max(100,r(3)+5),max(100,r(4)+5)];
    end
  endfunction

  function schema_fit(win,D)
    xset('window',win);
    xsetech(frect=schema_frect(D),fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
    get_figure(win).invalidate[];
  endfunction

  // the diagram is shown in the middle of the visible part. The scale is
  // kept, unless the diagram does not fit in the drawing
  function schema_center(win,D)
    r=schema_bounds(D);
    if isempty(r) then return;end
    xset('window',win);
    fr=get_figure(win).children(1).frect;
    cx=(r(1)+r(3))/2;cy=(r(2)+r(4))/2;
    w=max(fr(3)-fr(1),r(3)-r(1)+10);
    h=max(fr(4)-fr(2),r(4)-r(2)+10);
    xsetech(frect=[cx-w/2,cy-h/2,cx+w/2,cy+h/2],fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
    // scrollbars in the middle of the drawing
    S=schema_scrolled(win);
    if type(S,'short')<>'m' then
      for adj=list(S.get_hadjustment[],S.get_vadjustment[])
        adj.set_value[(adj.get_upper[]-adj.get_page_size[])/2];
      end
    end
    get_figure(win).invalidate[];
  endfunction

  // the buttons show an icon of the gtk theme and a tooltip
  function schema_set_icon(button,icon,tip)
    if gtk_get_major_version() >= 4 then
      button.set_icon_name[icon];
    else
      button.set_image[gtk_image_new_from_icon_name(icon,GTK.ICON_SIZE_BUTTON)];
    end
    button.set_tooltip_text[tip];
  endfunction

  function schema_bar_add(bar,child)
    if gtk_get_major_version() >= 4 then
      bar.append[child];
    else
      bar.pack_start[child,expand=%f,fill=%f,padding=0];
    end
  endfunction

  function schema_toolbar(win)
    // the buttons are added below the menubar
    menubox=nsp_graphic_widget(win).get_child[].get_children[](1);
    bar=gtk_box_new(GTK.ORIENTATION_HORIZONTAL,spacing=4);
    tips=['Save','Load','Zoom in','Zoom out','Center'];
    icons=['document-save','document-open','zoom-in','zoom-out',...
           'zoom-fit-best']+'-symbolic';
    kinds=[20,21,22,23,24];
    for i=1:size(tips,'*')
      button=gtk_button_new();
      schema_set_icon(button,icons(i),tips(i));
      button.set_focus_on_click[%f];
      button.connect["clicked",schema_button,list(kinds(i),win)];
      schema_bar_add(bar,button);
    end
    // Export: a button with a menu
    menu=g_menu_new();
    group=g_simple_action_group_new();
    for name=['pdf','svg','png','eps']
      group.add_action_entries[[name,"",""]];
      action=group.lookup_action[name];
      action.connect["activate",schema_menu_action,list(25,0,0,win,name)];
      menu.append_item[g_menu_item_new(name,'bm.'+name)];
    end
    button=gtk_menu_button_new();
    schema_set_icon(button,'document-send-symbolic','Export');
    if gtk_get_major_version() >= 4 then button.set_always_show_arrow[%t];end
    button.set_menu_model[menu];
    button.insert_action_group["bm",group];
    schema_bar_add(bar,button);
    if gtk_get_major_version() >= 4 then
      menubox.append[bar];
    else
      menubox.pack_start[bar,expand=%f,fill=%t,padding=0];
      bar.show_all[];
    end
  endfunction

  // right button menu
  function S=schema_scrolled(win)
    // the scrolled window which contains the drawing
    S=[];
    L=nsp_graphic_widget(win).get_child[].get_children[];
    for i=1:length(L)
      if is(L(i),%types.GtkScrolledWindow) then S=L(i);return;end
    end
  endfunction

  function schema_zoom(win,f,pos)
    // the drawing is enlarged or shrunk, the visible part does not change.
    // pos: pixel of the drawing which stays under the pointer
    xset('window',win);
    d0=xget('wdim');
    d=round(f*d0);
    p=xget('wpdim');
    // a drawing smaller than the visible part would deform the window
    if d(1) < p(1) || d(2) < p(2) || max(d) > 8000 then return;end
    xset('wdim',d(1),d(2));
    if isempty(pos) then return;end
    S=schema_scrolled(win);
    if type(S,'short')=='m' then return;end
    adjs=list(S.get_hadjustment[],S.get_vadjustment[]);
    for i=1:2
      v=adjs(i).get_value[]+pos(i)*(d(i)/d0(i)-1);
      // the new size is only known by gtk after the next layout
      adjs(i).set_upper[d(i)];
      adjs(i).set_value[v];
    end
    // the same point of the diagram is now elsewhere in the drawing
    w=nsp_graphic_widget(win);
    w.set_data[mouse=pos.*d./d0];
  endfunction

  // Control + mouse wheel: zoom around the pointer. dy<0 when the wheel is
  // turned away from the user
  function schema_wheel(win,dy)
    if dy == 0 then return;end
    w=nsp_graphic_widget(win);
    schema_run(schema_zoom,list(win,1.1^(-dy),w.get_data['mouse']));
  endfunction

  function y=schema_scroll_gtk4(controller,dx,dy,args)
    // without Control the wheel moves the scrollbars
    y=iand(controller.get_current_event_state[],4) <> 0;
    if y then schema_wheel(args(1),dy);end
  endfunction

  function y=schema_scroll_gtk3(widget,event,args)
    y=iand(event.state,4) <> 0;
    if ~y then return;end
    select event.direction
     case GDK.SCROLL_UP then schema_wheel(args(1),-1);
     case GDK.SCROLL_DOWN then schema_wheel(args(1),1);
    end
  endfunction

  function schema_menu(win,x,y)
    D=schema_of(win);
    [over,hilited]=D.check_pointer[[x,y]];
    if over && ~hilited then D.select_and_hilite[[x,y]];end
    [sel,obj]=D.get_selection[];
    clip=schema_has_clipboard();
    items=list();
    if over then
      name=type(obj,'string');
      items($+1)=list('Delete  (Del)',%t,list(1,x,y,win));
      items($+1)=list('Copy',%t,list(2,x,y,win));
      if name == 'Link' then
        items($+1)=list('Add control point',%t,list(4,x,y,win));
        items($+1)=list('Remove control point',%t,list(5,x,y,win));
      end
      if name == 'GridBlock' then
        items($+1)=list('Open super block',%t,list(6,x,y,win));
      end
    else
      items($+1)=list('New link  (l)',%t,list(7,x,y,win));
      items($+1)=list('New block  (n)',%t,list(8,x,y,win));
      items($+1)=list('New block (tumbi)',%t,list(9,x,y,win));
      items($+1)=list('New block (matrix)',%t,list(10,x,y,win));
      items($+1)=list('New block (vanne)',%t,list(11,x,y,win));
      items($+1)=list('New block (color)',%t,list(12,x,y,win));
      items($+1)=list('New connector',%t,list(13,x,y,win));
      items($+1)=list('New super block',%t,list(14,x,y,win));
      items($+1)=list('Selection to super block',sel,list(15,x,y,win));
      items($+1)=list('',%t,list());
      items($+1)=list('Copy',sel,list(2,x,y,win));
      items($+1)=list('Paste',clip,list(3,x,y,win));
      items($+1)=list('',%t,list());
      items($+1)=list('Close',%t,list(16,x,y,win));
    end
    schema_popup(items,win,x,y);
  endfunction

  function ok=schema_has_clipboard()
    global('schema_clipboard');
    ok=exists('schema_clipboard','global') && ~isempty(schema_clipboard);
  endfunction

  // opens the selected super block of window win in a new window
  function schema_open_super(win)
    D=schema_of(win);
    [sel,obj]=D.get_selection[];
    if ~sel || type(obj,'string') <> 'GridBlock' then return;end
    sub=obj.edit[];
    newwin=schema_new_window('Super block',sub,dim,popup_dim);
    w=nsp_graphic_widget(newwin);
    // closed with the main window
    w.set_data[schema_root=nsp_graphic_widget(win).get_data['schema_root']];
    schema_events(newwin);
  endfunction

  function schema_menu_process(args)
    global('schema_clipboard');
    kind=args(1);x=args(2);y=args(3);win=args(4);
    D=schema_of(win);
    xset('window',win);
    select kind
     case 1 then D.delete_hilited[];
     case 2 then
      L=D.get_selection_as_diagram[];
      if L.get_nobjs[] <> 0 then schema_clipboard=list(L);end
     case 3 then
      D.insert_diagram[schema_clipboard(1),[x,y]];
     case 4 then
      D.hilite_near_pt[[x,y]];
      D.select_link_and_add_control[[x,y]];
     case 5 then
      D.hilite_near_pt[[x,y]];
      D.select_link_and_remove_control[[x,y]];
     case 6 then schema_open_super(win);
     case 7 then D.new_link[];
     case {8,9,10,11,12} then
      // drawing modes of the blocks: string, tumbi, matrix, vanne, color
      modes=[3,0,1,2,4];
      D.new_block[[x,y],modes(kind-7)];
     case 13 then D.new_connector[];
     case 14 then D.new_gridblock[];
     case 15 then D.new_gridblock_from_selection[];
     case 16 then xdel(win);
     case 20 then
      fname=xgetfile(save=%t,masks=['nsp diagram files';'*.ndiag']);
      if fname <> "" then
        if isempty(strindex(fname,'.ndiag')) then fname=fname+'.ndiag';end
        ok=execstr('save(fname,diagram=D)',errcatch=%t);
        if ~ok then x_message(['Cannot write '+fname;lasterror()]);end
      end
     case 21 then
      fname=xgetfile(open=%t,masks=['nsp diagram files';'*.ndiag']);
      if fname <> "" then
        ok=execstr('load(fname)',errcatch=%t);
        if ~ok then lasterror();end
        if ok && exists('diagram','local') then
          schema_attach(win,diagram);
          schema_fit(win,diagram);
        else x_message('No diagram in '+fname);end
      end
     case 22 then schema_zoom(win,1.25,[]);
     case 23 then schema_zoom(win,1/1.25,[]);
     case 24 then schema_center(win,D);
     case 25 then
      // Export button, args(5) is the format
      fname=xgetfile(save=%t);
      if fname <> "" then
        suffix='.'+args(5);
        if isempty(strindex(fname,suffix)) then fname=fname+suffix;end
        ok=execstr('xexport(win,fname)',errcatch=%t);
        if ~ok then x_message(['Cannot write '+fname;lasterror()]);end
      end
    end
  endfunction

  function schema_eventhandler(win,x,y,ibut,imask)
    // the close event is received when the window does not exist anymore
    if ibut == -1000 || ibut == -100 then return;end
    schema_run(schema_process_event,list(win,x,y,ibut,imask));
  endfunction

  function schema_process_event(win,x,y,ibut,imask)
    D=schema_of(win);
    xset('window',win);
    if ibut == -1 then
      // used by the keys, which are given without the pointer position
      w=nsp_graphic_widget(win);
      w.set_data[mouse=[x,y]];
      xinfo('n: block   l: link   Del: delete');
    elseif ibut == 0 then
      if iand(imask,GDK.SHIFT_MASK) <> 0 then
        D.select_and_move_list[[x,y]];
      elseif iand(imask,GDK.CONTROL_MASK) <> 0 then
        D.select_and_toggle_hilite[[x,y]];
      else
        D.select_and_move[[x,y]];
      end
    elseif ibut == 2 then
      schema_menu(win,x,y);
    elseif ibut == 3 then
      // double click with the left button
      D.hilite_near_pt[[x,y]];
      schema_open_super(win);
    end
  endfunction

  // the keys are obtained from the gtk window
  function schema_key(win,keyval,state)
    // keys used with Control (4) or Alt (8) are not for the editor
    if iand(state,12) <> 0 then return;end
    // Delete, BackSpace, n and l
    if or(keyval == [65535,65288,110,108]) then
      schema_run(schema_key_process,list(win,keyval));
    end
  endfunction

  function schema_key_process(win,keyval)
    D=schema_of(win);
    xset('window',win);
    if keyval == 65535 || keyval == 65288 then
      D.delete_hilited[];
    elseif keyval == 108 then
      D.new_link[];
    else
      // position of the pointer, empty if the mouse did not move yet
      w=nsp_graphic_widget(win);
      pos=w.get_data['mouse'];
      if ~isempty(pos) then D.new_block[pos,3];end
    end
  endfunction

  function y=schema_key_gtk4(controller,keyval,keycode,state,args)
    schema_key(args(1),keyval,state);
    y=%f;
  endfunction

  function y=schema_key_gtk3(w,event,args)
    schema_key(args(1),event.keyval,event.state);
    y=%f;
  endfunction

  function schema_quit(w,args)
    gtk_main_quit();
  endfunction

  // a new graphic window which displays D
  function win=schema_new_window(title,D,dim,popup_dim)
    xinit(name=title,cairo=%t,opengl=%f,dim=dim,popup_dim=popup_dim);
    xsetech(frect=schema_frect(D),fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
    F=get_current_figure();
    A=F.children(1);
    A.clip=%t;
    win=F.id;
    // the menus of the graphic window are of no use for a diagram
    for name=['File','Zoom','UnZoom','3D Rot.'] do delmenu(win,name);end
    schema_attach(win,D);
  endfunction

  function schema_events(win)
    seteventhandler('schema_eventhandler');
    w=nsp_graphic_widget(win);
    w.set_data[mouse=[]];
    if gtk_get_major_version() >= 4 then
      key=gtk_event_controller_key_new();
      key.connect["key-pressed",schema_key_gtk4,list(win)];
      w.add_controller[key];
      wheel=gtk_event_controller_scroll_new(GTK.EVENT_CONTROLLER_SCROLL_VERTICAL);
      wheel.connect["scroll",schema_scroll_gtk4,list(win)];
      schema_find_drawing(w).add_controller[wheel];
    else
      drawing=schema_find_drawing(w);
      drawing.add_events[GDK.SCROLL_MASK];
      drawing.connect["scroll_event",schema_scroll_gtk3,list(win)];
      w.connect["key_press_event",schema_key_gtk3,list(win)];
    end
  endfunction

  if nargin < 1 then D=diagram_create();end
  if edit then title='Diagram editor'; else title='Diagram viewer';end
  win=schema_new_window(title,D,dim,popup_dim);
  // without an event handler the diagram can not be modified with the mouse
  if ~edit then return;end
  schema_toolbar(win);
  schema_events(win);
  // wait until the window is closed
  w=nsp_graphic_widget(win);
  w.set_data[schema_root=win];
  w.connect["unrealize",schema_quit];
  gtk_main();
  // close the windows of the super blocks
  for k=winsid()
    if k == win then continue;end
    root=nsp_graphic_widget(k).get_data['schema_root'];
    if ~isempty(root) && root == win then xdel(k);end
  end
  // the edited diagram, it can differ from the initial one (Load)
  D=w.get_data['diagram'];
endfunction
