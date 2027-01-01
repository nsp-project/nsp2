// A small metanet-like graph editor using the Graph, Node and Arc objects.
//
// G=graph_create(); G.add_node[[15,50]]; ... 
// G=graph_editor(G)  edit G, returns when the window is closed
//                    (see graph_demo.sce)
// graph_editor(G,edit=%f)  only show G, returns immediately
//
// buttons Save, Load, Import DOT, Export, Layout, +, -, Center: above the
// drawing
// left button : select and move a node, an arc or an arc control point
// right button: menu
// new arc     : click the tail node, then left clicks for the intermediate
//               points, and right click on the head node
// Delete key  : delete the selected node (with its arcs) or arc
// n key       : new node at the pointer position
// a key       : new arc, its tail is the node under the pointer if any
//
// G being a graph:
//   graph_layout(G,engine)  automatic placement with graphviz
//   graph_export_dot(G,fname), G=graph_import_dot(fname)
//   graph_export_tikz(G,'file.tex')  tikzpicture for LaTeX
//   graph_render(G,'file.pdf')  drawing made by graphviz
//   G.set_positions[x,y]
//   G.set_bends[k,x,y], [x,y]=G.get_bends[k]  intermediate points of arc k
//   G.set_node[i,value=[...],color=c,size=s]  (s: factor of the default size)
//   G.set_arc[k,value=[...],color=c,thickness=t]
//   [node_values,arc_values] = G.get_values[]  (one column per node or arc)
//   [node_colors,arc_colors,arc_thickness,node_sizes] = G.get_style[]

// simple placements which do not need graphviz. 'circle': the nodes are
// put on a circle in the order of their numbers. 'spring': the nodes repel
// each other and the arcs attract their ends (Fruchterman and Reingold).
function [x,y]=graph_simple_layout(n,tail,head,engine)
  // the first node at the top, then clockwise
  t=%pi/2 - 2*%pi*(0:n-1)/n;
  x=cos(t);y=sin(t);
  if engine == 'circle' then return;end
  // the radius is not constant to break the symmetry of the starting points
  r=1+0.1*sin(1:n);
  x=r.*x;y=r.*y;
  k=2/sqrt(n); // wanted length of an arc
  niter=200;
  for iter=1:niter
    // repulsion between all the nodes: k^2/d
    dx=x'*ones(1,n)-ones(n,1)*x;
    dy=y'*ones(1,n)-ones(n,1)*y;
    q=k^2 ./ max(dx.*dx+dy.*dy,1.e-4);
    // gravity keeps the unconnected parts together
    fx=sum(dx.*q,'c')' - 0.5*k*x;
    fy=sum(dy.*q,'c')' - 0.5*k*y;
    // attraction along the arcs: d^2/k
    for a=1:size(tail,'*')
      i=tail(a);j=head(a);
      u=x(i)-x(j);v=y(i)-y(j);
      d=sqrt(u^2+v^2)/k;
      fx(i)=fx(i)-u*d;fy(i)=fy(i)-v*d;
      fx(j)=fx(j)+u*d;fy(j)=fy(j)+v*d;
    end
    // the moves are limited by a decreasing temperature
    temp=0.2*(1-(iter-1)/niter);
    f=max(sqrt(fx.*fx+fy.*fy),1.e-10);
    s=min(f,temp) ./ f;
    x=x+s.*fx;y=y+s.*fy;
  end
endfunction

// automatic placement of the nodes of G in the rectangle rect
// [xmin,ymin,xmax,ymax]. engine is 'circle' or 'spring' (see above), or a
// graphviz engine: 'dot', 'neato', 'fdp', 'circo', 'twopi' (all but dot
// need the graphviz neato_layout plugin, package
// libgvplugin-neato-layout8 on Ubuntu).
function graph_layout(G,engine,rect=[0,0,100,100])
  if nargin < 2 then engine='dot';end
  [n,tail,head]=G.get_graph[];
  if n < 2 then return;end
  m=size(tail,'*');
  bx=list();by=list();
  for k=1:m do bx(k)=[];by(k)=[];end
  if or(engine == ['circle','spring']) then
    [xn,yn]=graph_simple_layout(n,tail,head,engine);
  else
    A=agraph_create(type='digraph');
    // sprintf: string() would pad the numbers with blanks
    A.add_nodes[sprintf('%d',(1:n)')];
    if size(tail,'*') > 0 then A.add_edges[[sprintf('%d',tail'),sprintf('%d',head')]];end
    // the arcs are polylines which avoid the nodes
    A.graphattr[splines='polyline'];
    A.nodeattr[shape='circle'];
    fname=getenv('NSP_TMPDIR')+'/graph_layout.plain';
    if file('exists',fname) then file('delete',fname);end
    A.layout[engine];
    ok=execstr('A.render[''plain'',fname]',errcatch=%t);
    if ~ok then lasterror();end
    if ~file('exists',fname) then
      x_message('Graphviz failed with engine '+engine);
      return;
    end
    f=fopen(fname,mode='r');S=f.get_smatrix[];f.close[];
    // lines: node name x y ...
    //        edge tail head n x1 y1 ... xn yn ...
    // (xi,yi): control points of cubic Bezier curves. For a polyline, one
    // point out of three is a vertex.
    xn=zeros(1,n);yn=zeros(1,n);count=0;
    done=zeros(1,m);
    for i=1:size(S,'*')
      if length(S(i)) <= 5 then continue;end
      select part(S(i),1:5)
       case 'node ' then
        [name,u,v]=sscanf(S(i),'node %s %f %f');
        k=evstr(name);xn(k)=u;yn(k)=v;count=count+1;
       case 'edge ' then
        [t,h,np]=sscanf(S(i),'edge %s %s %d');
        j=find(tail == evstr(t) & head == evstr(h) & done == 0);
        if isempty(j) then continue;end
        k=j(1);done(k)=1;
        // skip the four first words
        str=S(i);
        for l=1:4 do p=strindex(str,' ');str=part(str,p(1)+1:length(str));end
        u=[];v=[];
        for l=1:np
          [a,b]=sscanf(str,'%f %f');u($+1)=a;v($+1)=b;
          for q=1:2 do p=strindex(str,' ');str=part(str,p(1)+1:length(str));end
        end
        if np > 4 && tail(k) <> head(k) then bx(k)=matrix(u(4:3:np-3),1,-1);by(k)=matrix(v(4:3:np-3),1,-1);end
      end
    end
    if count <> n then x_message('Graphviz failed with engine '+engine);return;end
  end
  // fit nodes and bends in the drawing frame, keeping the aspect ratio
  r=rect;
  w=[r(3)-r(1),r(4)-r(2)];
  xa=xn;ya=yn;
  for k=1:m do xa=[xa,bx(k)];ya=[ya,by(k)];end
  dx=max(xa)-min(xa);dy=max(ya)-min(ya);
  sc=1.e10;
  if dx > 0 then sc=min(sc,0.84*w(1)/dx);end
  if dy > 0 then sc=min(sc,0.84*w(2)/dy);end
  if sc == 1.e10 then sc=1;end
  cx=(r(1)+r(3))/2;cy=(r(2)+r(4))/2;
  mx=(max(xa)+min(xa))/2;my=(max(ya)+min(ya))/2;
  G.set_positions[cx + sc*(xn-mx), cy + sc*(yn-my)];
  for k=1:m
    if ~isempty(bx(k)) then G.set_bends[k,cx + sc*(bx(k)-mx), cy + sc*(by(k)-my)];end
  end
endfunction

// names of the graph colors 1,2,... in DOT files
function names=graph_color_names()
  names=['black','blue','green','cyan','red','magenta','yellow','white'];
endfunction

function name=graph_color_name(c)
  names=graph_color_names();
  if c >= 1 && c <= size(names,'*') then name=names(c);else name='black';end
endfunction

// words of str separated by sep
function words=graph_words(str,sep)
  words=m2s([]);
  while length(str) > 0 do
    p=strindex(str,sep);
    if isempty(p) then words($+1,1)=str;return;end
    if p(1) > 1 then words($+1,1)=part(str,1:p(1)-1);end
    str=part(str,p(1)+1:length(str));
  end
endfunction

// values "v1,v2,..." of a label, [] if they are not numbers
function v=graph_dot_values(str)
  v=[];
  words=graph_words(str,',');
  for i=1:size(words,'*')
    ok=execstr('[u]=sscanf(words(i),''%f'')',errcatch=%t);
    if ~ok then lasterror();v=[];return;end
    v(1,i)=u;
  end
endfunction

// writes G in the DOT file fname, keeping positions, sizes, colors,
// thickness and values. The unit of G is 7.5 points.
function graph_export_dot(G,fname)
  u=7.5;
  [n,tail,head,x,y]=G.get_graph[];
  [nv,av]=G.get_values[];
  [nc,ac,at,ns]=G.get_style[];
  S=['digraph G {';
     '  pad=0.2;';
     '  node [shape=circle, fixedsize=true, style=filled, fontsize=10];';
     '  edge [fontsize=10];'];
  for i=1:n
    str=sprintf('  %d [pos=""%.10g,%.10g!"", width=%.10g, color=%s, fillcolor=%s',...
                i,u*x(i),u*y(i),5*ns(i)*u/72,graph_color_name(nc(i)),graph_color_name(nc(i)));
    // white numbers on dark colors, as in the editor. fontcolor can not be
    // used: it would also apply to the values written outside the node
    if or(nc(i) == [1,2,5,6]) then
      str=str+sprintf(', label=<<font color=""white"">%d</font>>',i);
    else
      str=str+sprintf(', label=""%d""',i);
    end
    if size(nv,1) > 0 then
      v=nv(:,i);v=v(~isnan(v));
      if ~isempty(v) then // the values are written above the node, as in the editor
        str=str+sprintf(', xlabel=""%s"", xlp=""%.10g,%.10g""',catenate(sprintf('%.10g',v),sep=','),...
                        u*x(i),u*(y(i)+2.5*ns(i))+9);
      end
    end
    S($+1,1)=str+'];';
  end
  for k=1:size(tail,'*')
    t=tail(k);h=head(k);
    [bx,by]=G.get_bends[k];
    px=u*[x(t),bx,x(h)];py=u*[y(t),by,y(h)];
    m=size(px,'*');
    // the line starts on the border of the tail node and stops before
    // the arrow, which touches the head node
    d=[px(2)-px(1),py(2)-py(1)];
    if norm(d) > 0 then d=d/norm(d);px(1)=px(1)+2.5*ns(t)*u*d(1);py(1)=py(1)+2.5*ns(t)*u*d(2);end
    d=[px(m)-px(m-1),py(m)-py(m-1)];
    if norm(d) > 0 then d=d/norm(d);else d=[1,0];end
    ex=px(m)-2.5*ns(h)*u*d(1);ey=py(m)-2.5*ns(h)*u*d(2);
    px(m)=ex-10*d(1);py(m)=ey-10*d(2);
    // a polyline written as cubic Bezier curves
    pos=sprintf('e,%.10g,%.10g %.10g,%.10g',ex,ey,px(1),py(1));
    for i=2:m
      pos=pos+sprintf(' %.10g,%.10g %.10g,%.10g %.10g,%.10g',px(i-1),py(i-1),px(i),py(i),px(i),py(i));
    end
    str=sprintf('  %d -> %d [pos=""%s"", color=%s, penwidth=%d',t,h,pos,graph_color_name(ac(k)),at(k));
    if size(av,1) > 0 then
      v=av(:,k);v=v(~isnan(v));
      if ~isempty(v) then
        // label position: beside the middle of the middle segment
        j=max(1,floor(m/2));
        d=[px(j+1)-px(j),py(j+1)-py(j)];
        if norm(d) > 0 then d=d/norm(d);end
        str=str+sprintf(', label=""%s"", lp=""%.10g,%.10g""',catenate(sprintf('%.10g',v),sep=','),...
                        (px(j)+px(j+1))/2-14*d(2),(py(j)+py(j+1))/2+14*d(1));
      end
    end
    S($+1,1)=str+'];';
  end
  S($+1,1)='}';
  f=fopen(fname,mode='w');f.put_smatrix[S];f.close[];
endfunction

// writes G in fname as a tikzpicture, to be included with \input in a
// LaTeX document which uses the package tikz. unit: size in cm of a unit
// of G. Graphviz is not needed.
function graph_export_tikz(G,fname,unit=0.1)
  // \\ is a backslash; strings which contain one are not given in a
  // sprintf format
  [n,tail,head,x,y]=G.get_graph[];
  [nv,av]=G.get_values[];
  [nc,ac,at,ns]=G.get_style[];
  S=['% written by nsp graph_export_tikz';
     '\\begin{tikzpicture}[>=latex,';
     '  graph node/.style={circle,inner sep=0pt,font=\\footnotesize},';
     '  graph label/.style={font=\\scriptsize}]'];
  for i=1:n
    color=graph_color_name(nc(i));
    // white numbers on dark colors, as in the editor
    if or(nc(i) == [1,2,5,6]) then text='white';else text='black';end
    str='  \\node[graph node,draw='+color+',fill='+color+',text='+text;
    str=str+sprintf(',minimum size=%.3fcm',5*ns(i)*unit);
    if size(nv,1) > 0 then
      v=nv(:,i);v=v(~isnan(v));
      if ~isempty(v) then // the values are written above the node
        str=str+',label={[graph label]above:{'+catenate(sprintf('%.10g',v),sep=',')+'}}';
      end
    end
    S($+1,1)=str+sprintf('] (n%d) at (%.3f,%.3f) {%d};',i,unit*x(i),unit*y(i),i);
  end
  for k=1:size(tail,'*')
    [bx,by]=G.get_bends[k];
    px=unit*bx;py=unit*by;
    // the path: tail node, intermediate points, head node
    points=sprintf('(n%d)',tail(k));
    for i=1:size(px,'*') do points($+1,1)=sprintf('(%.3f,%.3f)',px(i),py(i));end
    points($+1,1)=sprintf('(n%d)',head(k));
    label='';
    if size(av,1) > 0 then
      v=av(:,k);v=v(~isnan(v));
      if ~isempty(v) then
        label='node[auto,graph label] {'+catenate(sprintf('%.10g',v),sep=',')+'} ';
      end
    end
    m=size(points,'*');
    // the values are written beside the middle segment
    j=max(1,floor(m/2));
    str='  \\draw[->,draw='+graph_color_name(ac(k))+sprintf(',line width=%.1fpt] ',0.4*at(k))+points(1);
    for i=2:m
      str=str+' -- ';
      if i == j+1 then str=str+label;end
      str=str+points(i);
    end
    S($+1,1)=str+';';
  end
  S($+1,1)='\\end{tikzpicture}';
  f=fopen(fname,mode='w');f.put_smatrix[S];f.close[];
endfunction

// reads a graph from the DOT file fname. Arcs are directed, the names of
// the nodes are lost and so are the labels which are not numbers. A
// layout is computed when the file does not give the node positions.
function G=graph_import_dot(fname)
  u=7.5;
  A=agread(fname);
  G=graph_create();
  names=m2s([]);nodes=list();
  ok=execstr('N=A.fstnode[]',errcatch=%t);
  while ok do
    names($+1,1)=N.nameof[];nodes($+1)=N;
    ok=execstr('N=A.nxtnode[N]',errcatch=%t);
  end
  lasterror();
  colors=graph_color_names();
  positioned=%t;
  for i=1:size(names,'*')
    N=nodes(i);
    pos=N.agget['pos'];
    if pos == '' then
      positioned=%f;
      G.add_node[[0,0]];
    else
      [a,b]=sscanf(pos,'%f,%f');
      G.add_node[[a,b]/u];
    end
    c=N.agget['fillcolor'];
    if c == '' then c=N.agget['color'];end
    j=find(colors == c);
    if ~isempty(j) then G.set_node[i,color=j(1)];end
    if N.agget['fixedsize'] == 'true' && N.agget['width'] <> '' then
      [w]=sscanf(N.agget['width'],'%f');
      if w > 0 then G.set_node[i,size=w*72/(5*u)];end
    end
    v=graph_dot_values(N.agget['xlabel']);
    if ~isempty(v) then G.set_node[i,value=v];end
  end
  k=0;bends=list();
  for i=1:size(names,'*')
    ok=execstr('E=A.fstout[nodes(i)]',errcatch=%t);
    while ok do
      H=E.head[];
      j=find(names == H.nameof[]);
      G.add_arc[i,j(1)];k=k+1;
      c=find(colors == E.agget['color']);
      if ~isempty(c) then G.set_arc[k,color=c(1)];end
      if E.agget['penwidth'] <> '' then
        [w]=sscanf(E.agget['penwidth'],'%f');
        G.set_arc[k,thickness=max(1,round(w))];
      end
      v=graph_dot_values(E.agget['label']);
      if ~isempty(v) then G.set_arc[k,value=v];end
      // pos: "e,x,y x1,y1 x2,y2 ..." (cubic Bezier curves)
      pos=E.agget['pos'];
      px=[];py=[];
      if pos <> '' then
        words=graph_words(graph_words(pos,';')(1),' ');
        for l=1:size(words,'*')
          if or(part(words(l),1) == ['e','s']) then continue;end
          [a,b]=sscanf(words(l),'%f,%f');
          px($+1)=a;py($+1)=b;
        end
      end
      np=size(px,'*');
      if np > 4 then
        bends($+1)=list(k,matrix(px(4:3:np-3),1,-1)/u,matrix(py(4:3:np-3),1,-1)/u);
      end
      ok=execstr('E=A.nxtout[E]',errcatch=%t);
    end
    lasterror();
  end
  if positioned then
    for i=1:length(bends)
      G.set_bends[bends(i)(1),bends(i)(2),bends(i)(3)];
    end
  else
    graph_layout(G,'dot');
  end
endfunction

// draws G with graphviz in the file fname, whose suffix gives the format
// (pdf, svg, png, ...). With the engine nop2 the positions are kept (it
// needs the graphviz neato_layout plugin), 'dot', 'neato', ... compute
// new ones.
function graph_render(G,fname,engine='nop2')
  words=graph_words(fname,'.');
  if size(words,'*') < 2 then error('graph_render: the file name needs a suffix');end
  tmp=getenv('NSP_TMPDIR')+'/graph_render.dot';
  graph_export_dot(G,tmp);
  A=agread(tmp);
  A.layout[engine];
  A.render[words($),fname];
endfunction

function G=graph_editor(G,edit=%t,dim=[1000,1000],popup_dim=[600,400])
  // dim: size in pixels of the drawing, popup_dim: initial size of its visible
  // part, the rest is reached with the scrollbars.
  // the functions of the editor are local to avoid name clashes. The
  // event handler is found by its name because graph_editor is waiting.

  function w=find_drawing(widget)
  // the drawing widget (GtkDrawingArea or GtkGLArea) of a graphic window
    w=[];
    if is(widget,%types.GtkDrawingArea) || is(widget,%types.GtkGLArea) then
      w=widget;return;
    end
    L=widget.get_children[];
    for i=1:length(L)
      w=find_drawing(L(i));
      if type(w,'short')<>'m' then return;end
    end
  endfunction

  function popup_menu(items,win,xc,yc)
  // (xc,yc): pixel position of the pointer in the drawing area, as given
  // to the event handler.
  // gtk4: GtkMenu does not exist anymore, the popup menu is a
  // GtkPopoverMenu built from a GMenu. items is a list of
  // list(label,sensitive,fargs), an empty label gives a separator
  // (a new section).
    global('popup_current');
    F=get_figure(win);
    drawing=find_drawing(nsp_graphic_widget(win));
    if type(drawing,'short')=='m' then return;end
    // remove the previous popup if any
    if exists('popup_current','global') && ~isempty(popup_current) then
      popup_current.unparent[];
      popup_current=[];
    end
    menu = g_menu_new();
    section = g_menu_new();
    group = g_simple_action_group_new();
    for i=1:length(items)
      it=items(i);
      if it(1)=='' then
        menu.append_section["",section];
        section = g_menu_new();
        continue;
      end
      name='a'+string(i);
      group.add_action_entries[[name,"",""]];
      action = group.lookup_action[name];
      action.set_enabled[it(2)];
      action.connect["activate",menu_action,it(3)];
      section.append_item[g_menu_item_new(it(1),'dm.'+name)];
    end
    menu.append_section["",section];
    popover = gtk_popover_menu_new_from_model(menu);
    popover.set_parent[drawing];
    popover.set_has_arrow[%f];
    popover.set_pointing_to[gdk_rectangle_new(xc,yc,1,1)];
    popover.insert_action_group["dm",group];
    popup_current=popover;
    popover.popup[];
  endfunction

  // a button of the toolbar is clicked: args=list(kind,win)
  function graph_button(button,args)
    graph_run(graph_menu_process,list(list(args(1),0,0,args(2))));
  endfunction

  // the buttons show an icon of the gtk theme and a tooltip
  function graph_set_icon(button,icon,tip)
    if gtk_get_major_version() >= 4 then
      button.set_icon_name[icon];
    else
      button.set_image[gtk_image_new_from_icon_name(icon,GTK.ICON_SIZE_BUTTON)];
    end
    button.set_tooltip_text[tip];
  endfunction

  function button=graph_menu_button(win,icon,tip,labels,kind,values)
    // a button with a menu, its entry i calls graph_menu_process with
    // list(kind,0,0,win,values(i))
    menu=g_menu_new();
    group=g_simple_action_group_new();
    for i=1:size(labels,'*')
      name=values(i);
      group.add_action_entries[[name,"",""]];
      action=group.lookup_action[name];
      // DOT and TikZ files and the simple layouts are made by nsp, all the
      // rest needs graphviz
      builtin=or(name == ['circle','spring']) || or(name == ['dot','tex']) && kind == 19;
      action.set_enabled[builtin || exists('agread','function')];
      action.connect["activate",menu_action,list(kind,0,0,win,name)];
      menu.append_item[g_menu_item_new(labels(i),'bm.'+name)];
    end
    button=gtk_menu_button_new();
    graph_set_icon(button,icon,tip);
    // the arrow shows that there is a menu
    if gtk_get_major_version() >= 4 then button.set_always_show_arrow[%t];end
    button.set_menu_model[menu];
    button.insert_action_group["bm",group];
  endfunction

  function graph_toolbar(win)
    // the window contains a vertical box whose first child is the box of
    // the menubar: the buttons are added below the menubar
    menubox=nsp_graphic_widget(win).get_child[].get_children[](1);
    bar=gtk_box_new(GTK.ORIENTATION_HORIZONTAL,spacing=4);
    tips=['Save','Load','Import DOT'];
    icons=['document-save','document-open','insert-object']+'-symbolic';
    kinds=[8,9,16];
    for i=1:size(tips,'*')
      button=gtk_button_new();
      graph_set_icon(button,icons(i),tips(i));
      button.set_focus_on_click[%f];
      // reading a DOT file needs graphviz
      if kinds(i) == 16 then button.set_sensitive[exists('agread','function')];end
      button.connect["clicked",graph_button,list(kinds(i),win)];
      if gtk_get_major_version() >= 4 then
        bar.append[button];
      else
        bar.pack_start[button,expand=%f,fill=%f,padding=0];
      end
    end
    engines=['circle','spring','dot','neato','fdp','circo','twopi'];
    layout=graph_menu_button(win,'view-grid-symbolic','Layout',
                             engines,14,engines);
    buttons=list(graph_menu_button(win,'document-send-symbolic','Export',
                                   ['PDF','SVG','PNG','EPS','TikZ','DOT'],19,
                                   ['pdf','svg','png','eps','tex','dot']),
                 layout);
    for i=1:length(buttons)
      if gtk_get_major_version() >= 4 then
        bar.append[buttons(i)];
      else
        bar.pack_start[buttons(i),expand=%f,fill=%f,padding=0];
      end
    end
    // + and -: size of the drawing, Center
    tips=['Zoom in','Zoom out','Center'];
    icons=['zoom-in','zoom-out','zoom-fit-best']+'-symbolic';
    kinds=[20,21,22];
    for i=1:size(tips,'*')
      button=gtk_button_new();
      graph_set_icon(button,icons(i),tips(i));
      button.set_focus_on_click[%f];
      button.connect["clicked",graph_button,list(kinds(i),win)];
      if gtk_get_major_version() >= 4 then
        bar.append[button];
      else
        bar.pack_start[button,expand=%f,fill=%f,padding=0];
      end
    end
    if gtk_get_major_version() >= 4 then
      menubox.append[bar];
    else
      menubox.pack_start[bar,expand=%f,fill=%t,padding=0];
      bar.show_all[];
    end
  endfunction

  function S=graph_scrolled(win)
    // the scrolled window which contains the drawing
    S=[];
    L=nsp_graphic_widget(win).get_child[].get_children[];
    for i=1:length(L)
      if is(L(i),%types.GtkScrolledWindow) then S=L(i);return;end
    end
  endfunction

  function graph_zoom(win,f,pos)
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
    S=graph_scrolled(win);
    if type(S,'short')=='m' then return;end
    adjs=list(S.get_hadjustment[],S.get_vadjustment[]);
    for i=1:2
      v=adjs(i).get_value[]+pos(i)*(d(i)/d0(i)-1);
      // the new size is only known by gtk after the next layout
      adjs(i).set_upper[d(i)];
      adjs(i).set_value[v];
    end
    // the same pixel of the graph is now elsewhere in the drawing
    w=nsp_graphic_widget(win);
    w.set_data[mouse=pos.*d./d0];
  endfunction

  // Control + mouse wheel: zoom around the pointer. dy<0 when the wheel is
  // turned away from the user
  function graph_wheel(win,dy)
    if dy == 0 then return;end
    w=nsp_graphic_widget(win);
    graph_run(graph_zoom,list(win,1.1^(-dy),w.get_data['mouse']));
  endfunction

  function y=graph_scroll_gtk4(controller,dx,dy,args)
    // without Control the wheel moves the scrollbars
    y=iand(controller.get_current_event_state[],4) <> 0;
    if y then graph_wheel(args(1),dy);end
  endfunction

  function y=graph_scroll_gtk3(widget,event,args)
    y=iand(event.state,4) <> 0;
    if ~y then return;end
    select event.direction
     case GDK.SCROLL_UP then graph_wheel(args(1),-1);
     case GDK.SCROLL_DOWN then graph_wheel(args(1),1);
    end
  endfunction

  function graph_menu(win,x,y)
    G=graph_of(win);
    G.hilite_near_pt[[x,y]];
    kind=G.check_pointer[[x,y]];
    items=list();
    select kind
     case 'node' then
      items($+1)=list('New arc from node  (a)',%t,list(2,x,y,win));
      items($+1)=list('Values...',%t,list(10,x,y,win));
      items($+1)=list('Color...',%t,list(11,x,y,win));
      items($+1)=list('Size...',%t,list(13,x,y,win));
      items($+1)=list('Delete node  (Del)',%t,list(3,x,y,win));
     case 'arc' then
      items($+1)=list('Add control point',%t,list(4,x,y,win));
      items($+1)=list('Remove control point',%t,list(5,x,y,win));
      items($+1)=list('Values...',%t,list(10,x,y,win));
      items($+1)=list('Color...',%t,list(11,x,y,win));
      items($+1)=list('Thickness...',%t,list(12,x,y,win));
      items($+1)=list('Delete arc  (Del)',%t,list(3,x,y,win));
     else
      items($+1)=list('New node  (n)',%t,list(1,x,y,win));
      items($+1)=list('New arc  (a)',%t,list(6,x,y,win));
      items($+1)=list('',%t,list());
      items($+1)=list('Quit',%t,list(15,x,y,win));
    end
    popup_menu(items,win,x,y);
  endfunction

  // the mouse events, the menu and the keys all go through graph_run: they
  // are ignored while one of them is processed. In particular the keys must
  // not modify the graph during the interactive construction of an arc.
  function graph_run(fn,args)
    persistent(busy=%f);
    if busy then return;end
    busy=%t;
    // busy must be reset even if an error occurs
    ok=execstr('fn(args(:))',errcatch=%t);
    busy=%f;
    if ~ok then printf('%s\n',catenate(lasterror(),sep='\n'));end
  endfunction

  // an entry of the popup menu is activated: args=list(kind,x,y,win)
  function menu_action(action,parameter,args)
    graph_run(graph_menu_process,list(args));
  endfunction

  function graph_menu_process(args)
    x=args(2);y=args(3);win=args(4);
    G=graph_of(win);
    xset('window',win);
    select args(1)
     case 1 then G.new_node[[x,y]];
     case 2 then G.new_arc[[x,y]];
     case 3 then G.delete_hilited[];
     case 4 then G.add_control[[x,y]];
     case 5 then G.remove_control[[x,y]];
     case 6 then G.new_arc[];
     case 8 then
      fname=xgetfile(save=%t,masks=['nsp graph files';'*.ngraph']);
      if fname <> "" then
        words=graph_words(fname,'.');
        if words($) <> 'ngraph' then fname=fname+'.ngraph';end
        ok=execstr('save(fname,graph=G)',errcatch=%t);
        if ~ok then x_message(['Cannot write '+fname;lasterror()]);end
      end
     case 9 then
      fname=xgetfile(open=%t,masks=['nsp graph files';'*.ngraph']);
      if fname <> "" then
        ok=execstr('load(fname)',errcatch=%t);
        if ~ok then lasterror();end
        if ok && exists('graph','local') then
          graph_attach(win,graph);
          graph_fit(win,graph);
        else x_message('No graph in '+fname);end
      end
     case 10 then
      str=x_dialog('Values (empty to remove)','');
      // cancel gives an empty matrix
      if type(str,'short')=='s' then
        str=catenate(str,sep=' ');
        ok=execstr('v=['+str+']',errcatch=%t);
        if ok then G.set_selected[value=v];
        else lasterror(); x_message('Invalid values');end
      end
     case 11 then
      colors=['black';'blue';'green';'cyan';'red';'magenta';'yellow'];
      c=x_choose(colors,'Color');
      if c>0 then G.set_selected[color=c];end
     case 12 then
      c=x_choose(string((1:8)'),'Thickness');
      if c>0 then G.set_selected[thickness=c];end
     case 13 then
      sizes=['0.5';'0.75';'1';'1.5';'2';'3'];
      c=x_choose(sizes,'Size (factor of the default size)');
      if c>0 then G.set_selected[size=evstr(sizes(c))];end
     case 14 then
      // Layout button, args(5) is the engine
      A=get_figure(win).children(1);
      graph_layout(G,args(5),rect=A.frect);
      get_figure(win).invalidate[];
     case 20 then graph_zoom(win,1.25,[]);
     case 21 then graph_zoom(win,1/1.25,[]);
     case 22 then graph_center(win,G);
     case 15 then xdel(win);
     case 16 then
      fname=xgetfile(open=%t,masks=['DOT files';'*.dot']);
      if fname <> "" then
        ok=execstr('H=graph_import_dot(fname)',errcatch=%t);
        if ok then
          graph_attach(win,H);
          graph_fit(win,H);
        else lasterror(); x_message('Cannot read '+fname);end
      end
     case 19 then
      // Export button, args(5) is the format
      fname=xgetfile(save=%t);
      if fname <> "" then
        words=graph_words(fname,'.');
        if words($) <> args(5) then fname=fname+'.'+args(5);end
        if args(5) == 'dot' then
          ok=execstr('graph_export_dot(G,fname)',errcatch=%t);
        elseif args(5) == 'tex' then
          ok=execstr('graph_export_tikz(G,fname)',errcatch=%t);
        else
          ok=execstr('graph_render(G,fname)',errcatch=%t);
        end
        if ~ok then x_message(['Cannot write '+fname;lasterror()]);end
      end
    end
  endfunction

  // the graph displayed in window win
  function G=graph_of(win)
    if nargin < 1 then win=xget('window');end
    F=get_figure(win);
    A=F.children(1);
    G=A.children(1);
  endfunction

  function graph_attach(win,G)
    F=get_figure(win);
    A=F.children(1);
    A.children(1)=G;
    // kept with the window: graph_editor returns it when the window is closed
    w=nsp_graphic_widget(win);
    w.set_data[graph=G];
    F.invalidate[];
  endfunction

  // the drawing frame of the window is changed to contain the nodes of G
  function graph_fit(win,G)
    [n,tail,head,x,y]=G.get_graph[];
    if n == 0 then return;end
    xset('window',win);
    xsetech(frect=[min(0,min(x)-5),min(0,min(y)-5),max(100,max(x)+5),max(100,max(y)+5)],...
            fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
    get_figure(win).invalidate[];
  endfunction

  // the graph is shown in the middle of the visible part. The nodes are not
  // moved and the scale is kept, unless the graph does not fit in the drawing
  function graph_center(win,G)
    [n,tail,head,x,y]=G.get_graph[];
    if n == 0 then return;end
    for k=1:size(tail,'*')
      [bx,by]=G.get_bends[k];
      x=[x,bx];y=[y,by];
    end
    xset('window',win);
    r=get_figure(win).children(1).frect;
    cx=(min(x)+max(x))/2;cy=(min(y)+max(y))/2;
    w=max(r(3)-r(1),max(x)-min(x)+10);
    h=max(r(4)-r(2),max(y)-min(y)+10);
    xsetech(frect=[cx-w/2,cy-h/2,cx+w/2,cy+h/2],fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
    // scrollbars in the middle of the drawing
    S=graph_scrolled(win);
    if type(S,'short')<>'m' then
      for adj=list(S.get_hadjustment[],S.get_vadjustment[])
        adj.set_value[(adj.get_upper[]-adj.get_page_size[])/2];
      end
    end
    get_figure(win).invalidate[];
  endfunction

  function graph_eventhandler(win,x,y,ibut,imask)
    // the close event is received when the window does not exist anymore
    if ibut == -1000 then return;end
    graph_run(graph_process_event,list(win,x,y,ibut,imask));
  endfunction

  function graph_process_event(win,x,y,ibut,imask)
    G=graph_of(win);
    if ibut==-1 then
      // used by the keys, which are given without the pointer position
      w=nsp_graphic_widget(win);
      w.set_data[mouse=[x,y]];
      xinfo('n: node   a: arc   Del: delete      ('+string(x)+', '+string(y)+')');
    elseif ibut==0 then
      G.select_and_move[[x,y]];
    elseif ibut==2 then
      graph_menu(win,x,y);
    end
  endfunction

  // the event handler does not receive the keys: they are obtained from the
  // gtk window
  function graph_key(win,keyval,state)
    // keys used with Control (4) or Alt (8) are not for the editor
    if iand(state,12) <> 0 then return;end
    // Delete, BackSpace, n and a
    if or(keyval == [65535,65288,110,97]) then
      graph_run(graph_key_process,list(win,keyval));
    end
  endfunction

  function graph_key_process(win,keyval)
    G=graph_of(win);
    xset('window',win);
    if keyval == 65535 || keyval == 65288 then
      G.delete_hilited[];
      return;
    end
    // position of the pointer, empty if the mouse did not move yet
    w=nsp_graphic_widget(win);
    pos=w.get_data['mouse'];
    if isempty(pos) then return;end
    if keyval == 110 then
      G.new_node[pos];
    else
      G.new_arc[pos];
    end
  endfunction

  function y=graph_key_gtk4(controller,keyval,keycode,state,args)
    graph_key(args(1),keyval,state);
    y=%f;
  endfunction

  function y=graph_key_gtk3(w,event,args)
    graph_key(args(1),event.keyval,event.state);
    y=%f;
  endfunction

  function graph_quit(w,args)
  // the editor window is closed. "destroy" can not be used: with gtk4 it is
  // only emitted when nsp releases its reference on the window.
    gtk_main_quit();
  endfunction

  if nargin < 1 then G=graph_create();end
  if edit then title='Graph editor'; else title='Graph viewer';end
  xinit(name=title,cairo=%t,opengl=%f,dim=dim,popup_dim=popup_dim);
  // the drawing frame contains [0,100]x[0,100] and all the nodes
  frect=[0,0,100,100];
  [n,tail,head,x,y]=G.get_graph[];
  if n > 0 then
    frect=[min(0,min(x)-5),min(0,min(y)-5),max(100,max(x)+5),max(100,max(y)+5)];
  end
  // iso: the nodes remain round when the window is not square
  xsetech(frect=frect,fixed=%t,iso=%t,axesflag=0,arect=[0,0,0,0],clip=%f);
  F=get_current_figure();
  A=F.children(1);
  A.clip=%t;
  win=F.id;
  // the menus of the graphic window are removed: zoom and 3d rotation are
  // of no use for a graph, and File acts on the drawing, not on the graph
  for name=['File','Zoom','UnZoom','3D Rot.'] do delmenu(win,name);end
  graph_attach(win,G);
  // without an event handler the graph can not be modified with the mouse
  if ~edit then return;end
  graph_toolbar(win);
  seteventhandler('graph_eventhandler');
  // wait until the window is closed
  w=nsp_graphic_widget(win);
  w.set_data[mouse=[]];
  w.connect["unrealize",graph_quit];
  if gtk_get_major_version() >= 4 then
    key=gtk_event_controller_key_new();
    key.connect["key-pressed",graph_key_gtk4,list(win)];
    w.add_controller[key];
    wheel=gtk_event_controller_scroll_new(GTK.EVENT_CONTROLLER_SCROLL_VERTICAL);
    wheel.connect["scroll",graph_scroll_gtk4,list(win)];
    find_drawing(w).add_controller[wheel];
  else
    drawing=find_drawing(w);
    drawing.add_events[GDK.SCROLL_MASK];
    drawing.connect["scroll_event",graph_scroll_gtk3,list(win)];
    w.connect["key_press_event",graph_key_gtk3,list(win)];
  end
  gtk_main();
  // the edited graph, it can differ from the initial one (Load)
  G=w.get_data['graph'];
endfunction
