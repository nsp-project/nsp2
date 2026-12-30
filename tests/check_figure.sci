// check_figure(name,draw): the function draw() is run in a figure exported 
// without any window in figures/name.new.tikz, which is compared to the 
// reference figures/name.tikz. Comment lines are ignored. 
// To accept a new drawing, look at it and rename name.new.tikz to name.tikz.

function L=figure_lines(fname)
  f=fopen(fname,mode='r');
  S=f.get_smatrix[];
  f.close[];
  L=S(part(S,1) <> '%');
endfunction

function ok=check_figure(name,draw)
  ref='figures/'+name+'.tikz';
  new='figures/'+name+'.new.tikz';
  xinit(file=new);
  draw();
  xend();
  ok=%f;
  if ~file('exists',ref) then 
    printf('check_figure: no reference %s, see %s\n',ref,new);
    return;
  end
  a=figure_lines(ref);
  b=figure_lines(new);
  n=min(size(a,'*'),size(b,'*'));
  k=find(a(1:n) <> b(1:n));
  if isempty(k) && size(a,'*') == size(b,'*') then 
    ok=%t;
    file('delete',new);
    return;
  end
  if isempty(k) then k=n+1;end
  printf('check_figure: %s differs from %s, first at line %d\n',new,ref,k(1));
endfunction
