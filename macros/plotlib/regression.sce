// Non regression checks for plotlib.
// Run with: exec('NSP/macros/plotlib/regression.sce')
// Note: graphic windows are closed by this script.

function check(name,code)
  // code must run and set ok to %t
  xdel(winsid());
  ok=%f;
  res=execstr(code,errcatch=%t);
  if ~res then lasterror();end
  if res && ok then
    printf("ok      %s\n",name);
  else
    printf("FAILED  %s\n",name);
  end
endfunction

function check_error(name,code)
  // code must raise an error
  xdel(winsid());
  res=execstr(code,errcatch=%t);
  if res then
    printf("FAILED  %s\n",name);
  else
    lasterror();
    printf("ok      %s\n",name);
  end
endfunction

// pcolor(x,y,Z): Z is length(y) x length(x) as with meshgrid
check("pcolor non square Z","[X,Y]=meshgrid(1:4,1:3); pcolor(1:4,1:3,X+Y); ok=%t;");
check("pcolor old layout still accepted","pcolor(1:4,1:3,rand(4,3)); ok=%t;");
check("pcolor square Z follows meshgrid", ...
      "[X,Y]=meshgrid(1:3,1:3); pcolor(1:3,1:3,X); A=get_current_axes(); c=A.children(1); ok=and(c.x==[1,1,2,2]) && and(c.y==[1,2,2,1]);");

// surf with one or two arguments
check("surf(Z)","surf([1,2,3;4,5,6]); M=get_current_objs3d().children($).Mcoord; ok=max(M(:,1))==3 && max(M(:,2))==2 && max(M(:,3))==6;");
check("surfl(Z)","surfl([1,2,3;4,5,6]); ok=%t;");
check("mesh(Z)","mesh([1,2,3;4,5,6]); ok=%t;");
check("surf(Z,C)","surf([1,2,3;4,5,6],[0,0,0;1,1,1],colormap=jetcolormap(16)); S=get_current_objs3d().children($); ok=max(S.Mval)==16 && min(S.Mval)==0;");

// wrong arguments must give an error (not an endless loop)
check_error("plot(''r'')","plot(''r'');");
check_error("plot(x,%t)","plot(1:3,%t);");

check("plot ylabel","plot(1:3,1:3,xlabel=''XX'',ylabel=''YY''); A=get_current_axes(); ok=A.x==''XX'' && A.y==''YY'';");

check("hold before the first figure","hold(''on''); plot(1:3,1:3); plot(1:3,3:-1:1); A=get_current_axes(); ok=size(A.children,''*'')==2;");

// title= on 3d plots
check("surf title=","surf(1:3,1:2,[1,2,3;4,5,6],title=''TT''); ok=get_current_objs3d().title==''TT'';");
check("plot3 title=","plot3(1:3,1:3,1:3,title=''TT''); ok=get_current_objs3d().title==''TT'';");
check("fill3 title=","fill3([0;1;0],[0;0;1],[0;0;1],1,title=''TT''); ok=get_current_objs3d().title==''TT'';");
check("trisurf title=","trisurf([1,2,3],[0,1,0],[0,0,1],[0,1,2],title=''TT''); ok=get_current_objs3d().title==''TT'';");

// axis
check("axis(''equal'')","plot(1:3,1:3); axis(''equal''); ok=get_current_axes().iso;");
check("axis(''off'') and axis(''on'')","plot(1:3,1:3); axis(''off''); a=get_current_axes().axes; axis(''on''); ok=a==0 && get_current_axes().axes==1;");
check("axis(''off'') in 3d","surf(1:3,1:2,[1,2,3;4,5,6]); axis(''off''); ok=~get_current_objs3d().with_box;");
check("axis=''tight''","surf(1:3,1:2,[1,2,3;4,5,6],axis=''tight''); ok=%t;");
check("ticksx= gives a message","res=execstr(''plot(1:3,1:3,ticksx=1)'',errcatch=%t); ok=~res && ~isempty(strindex(catenate(lasterror()),''not supported''));");

// colors
check("tripcolor colormap=","tripcolor([1,2,3],[0,1,0],[0,0,1],[0,1,2],colormap=graycolormap(16)); ok=size(get_current_figure().gc.colormap,1)==16;");

function [x,y,z]=cylinder(u,v); x=cos(u); y=sin(u); z=v; endfunction
function c=height(u,v); c=v; endfunction
check("surf(u,v,f,c) colors", ...
      "surf(linspace(0,6,10),linspace(0,1,5),cylinder,height,colormap=jetcolormap(16)); S=get_current_objs3d().children($); ok=max(S.Mval)==16 && min(S.Mval)==0;");

// view
check("view(2)","surf(1:3,1:2,[1,2,3;4,5,6]); view(2); A=get_current_objs3d(); ok=A.theta==-90 && A.alpha==0;");
check("view(3)","surf(1:3,1:2,[1,2,3;4,5,6]); view(2); view(3); A=get_current_objs3d(); ok=A.theta==45 && A.alpha==35;");
check("view(az,el)","surf(1:3,1:2,[1,2,3;4,5,6]); view(30,40); A=get_current_objs3d(); ok=A.theta==-60 && A.alpha==50;");
check("view([az,el])","surf(1:3,1:2,[1,2,3;4,5,6]); view([60,20]); A=get_current_objs3d(); ok=A.theta==-30 && A.alpha==70;");
check("view([x,y,z])","surf(1:3,1:2,[1,2,3;4,5,6]); view([0,0,1]); ok=abs(get_current_objs3d().alpha)<1.e-8;");
check("view(2) on a 2d plot","plot(1:3,1:3); view(2); ok=type(get_current_axes(),''short'')==''axes'';");
check_error("view(30,40) on a 2d plot","plot(1:3,1:3); view(30,40);");

check("view(0,90) is view(2)","surf(1:3,1:2,[1,2,3;4,5,6]); view(0,90); A=get_current_objs3d(); ok=A.theta==-90 && A.alpha==0;");
check("view= option is view()","surf(1:3,1:2,[1,2,3;4,5,6],view=[30,40]); A=get_current_objs3d(); ok=A.theta==-60 && A.alpha==50;");
check("view=[x,y,z] from above","surf(1:3,1:2,[1,2,3;4,5,6],view=[0,0,1]); ok=abs(get_current_objs3d().alpha)<1.e-8;");
check("view=[x,y,z] is view([x,y,z])", ...
      "surf(1:3,1:2,[1,2,3;4,5,6],view=[1,1,1]); A=get_current_objs3d(); a=[A.theta,A.alpha]; view([1,1,1]); ok=norm(a-[A.theta,A.alpha])<1.e-8;");

// figure
check("figure()","a=figure(); b=figure(); ok=a==0 && b==1 && size(winsid(),''*'')==2;");
check("figure(n)","figure(3); plot(1:3,1:3); figure(5); figure(3); ok=xget(''window'')==3 && size(winsid(),''*'')==2;");
xdel(winsid());
