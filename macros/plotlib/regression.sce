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
xdel(winsid());
