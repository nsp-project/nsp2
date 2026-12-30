// drawings are compared to reference TikZ files, see check_figure.sci 
exec('check_figure.sci');

function fig_plot2d()
  x=linspace(0,2*%pi,30)';
  plot2d(x,[sin(x),cos(x)],style=[1,5],leg='sin@cos');
  xtitle('plot2d','x','y');
endfunction

function fig_histplot()
  x=sin((1:100)*%pi/17);
  histplot(10,x);
endfunction

function fig_contour()
  x=linspace(-1,1,15);
  z=(x.^2)'*ones(1,15) + ones(15,1)*(x.^2);
  contour2d(x,x,z,5);
endfunction

function fig_plot3d()
  x=linspace(-%pi,%pi,12);
  plot3d1(x,x,sin(x)'*cos(x));
endfunction

function fig_graph()
  G=graph_create([0,2,0,1;1,0,3,0;0,0,1,1;0,0,0,0]);
  xsetech(frect=[0,0,100,100],fixed=%t,iso=%t,axesflag=2,clip=%f);
  F=get_current_figure();
  A=F.children(1);
  A.children($+1)=G;
endfunction

names=['plot2d','histplot','contour','plot3d','graph'];
draws=list(fig_plot2d,fig_histplot,fig_contour,fig_plot3d,fig_graph);
failed=m2s([]);
for k=1:size(names,'*') do 
  if ~check_figure(names(k),draws(k)) then failed($+1)=names(k);end
end
if ~isempty(failed) then error('wrong figures: '+catenate(failed,sep=' '));end
