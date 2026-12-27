function es_demos()
  //
  // This program is free software; you can redistribute it and/or modify
  // it under the terms of the GNU General Public License as published by
  // the Free Software Foundation; either version 2 of the License, or
  // (at your option) any later version.
  //
  // This program is distributed in the hope that it will be useful,
  // but WITHOUT ANY WARRANTY; without even the implied warranty of
  // MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  // GNU General Public License for more details.
  //
  // You should have received a copy of the GNU General Public License
  // along with this program; if not, write to the Free Software
  // Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
  //
  // Adapted from Enrico Segre scicoslab toolbox.
  // Copyright (C) 1998-2017 - Enrico Segre

  // opens a gtk widget to browse and run the demos (same as plotlib/all-test.sce)
  exec('NSP/demos3/graphics/main_graphic.sci');

  demos=["Colormaps", "es_demo_setcmap";
    "Surface plot with lighting", "es_demo_shadesurf";
    "Much nicer surface plot with lighting", "es_demo_shadesurf2";
    "Colored curve plot", "es_demo_cplot";
    "Colored dots plot", "es_demo_cpoints";
    "Histogram of a vector", "es_demo_histogram";
    "Joint histogram in a bivariate space", "es_demo_histogram2";
    "Color plot of a matrix and x - y profiles", "es_demo_xprofile";
    "Rose-of-winds plot of a polar function", "es_demo_Mpolarplot";
    "Color plot of a matrix in polar form", "es_demo_polarmap";
    "Rebins a matrix on a new grid", "es_demo_rebin";
    "Streamlines in 3d space as ribbons", "es_demo_ribbon";
    "Streamlines in 3d space as tubuli", "es_demo_spaghetti";
    "Plane cuts of a 3d array in 3d space", "es_demo_slice3d";
    "3D isosurface of constant value", "es_demo_isosurf3d";
    "Shaded 3d objects of different colors - 1", "es_demo_shaded1";
    "Shaded 3d objects of different colors - 2", "es_demo_shaded2";
    "Shaded 3d objects of different colors - 3", "es_demo_shaded3";
    "3D vector field", "es_demo_champ3"];

  L=list();
  for i=1:size(demos,1)
    L(i)=list(demos(i,1),"not-used",demos(i,2));
  end
  graphics_demo_in_gtk(list(list("egraphics","","",L)),%f);
endfunction

function es_demo_setcmap()
  // the predefined colormaps of setcmap, one per column
  n=19; nc=32;
  setcmap(1:n,nc);
  z=[(nc:-1:1)',(nc:-1:1)'];
  for i=1:n
    subplot(2,10,i);
    Matplot(z+(i-1)*nc,strf='011',rect=[1,1,2,nc]);
    xtitle(string(i));
  end
endfunction

function es_demo_shadesurf()
  x=linspace(-2.5,2.5,50);
  z=exp(-(x'*x).^2);
  shadesurf(x,x,z,a=-1,b=1,theta=65,alpha=60,colormap=hotcolormap(128));
endfunction

function es_demo_shadesurf2()
  x=linspace(-2.5,2.5,50);
  z=exp(-(x'*x).^2);
  shadesurf2(x,x,z,colormap=hotcolormap(128));
endfunction

function es_demo_cplot()
  xset('colormap',jetcolormap(64));
  x=(0:0.1:2*%pi)';
  y=sin(x);
  cplot(x,y,c=y);
endfunction

function es_demo_cpoints()
  xset('colormap',jetcolormap(64));
  x=(0:0.1:2*%pi)';
  y=sin(x);
  cpoints(x,y,y,d=4);
  y=sin(x+.2);
  cpoints(x,y,-y,d=-3);
endfunction

function es_demo_histogram()
  [x,h]=histogram(rand(1,10000));
  plot(x,h);
endfunction

function es_demo_histogram2()
  xset('colormap',jetcolormap(64));
  [x,y,h]=histogram2(rand(1,1000).^2,rand(1,1000).^3,20,20);
  plot3d1(x,y,h);
endfunction

function es_demo_xprofile()
  x_message(["Move the mouse over the top left plot to see the profiles.";
	     "Click on the graphic to end the demo."]);
  x=linspace(-2,2,50);
  y=linspace(-2,2,50);
  xprofile(x,y,sin(x)'*cos(y));
endfunction

function es_demo_Mpolarplot()
  xset('colormap',jetcolormap(10));
  a=ones(8,1)*sin((0:63)*6*%pi/64+%pi/2)+0.3*(8:-1:1)'*ones(1,64);
  Mpolarplot(a,2:9);
endfunction

function es_demo_polarmap()
  xset('colormap',jetcolormap(64));
  a=rebin(linspace(0,5,100),linspace(0,5,60),1:20,1:20,rand(20,20));
  polarmap(a,2);
endfunction

function es_demo_rebin()
  // bilinear interpolation
  xset('colormap',jetcolormap(64));
  x=linspace(-%pi,%pi,5); y=x;
  z=x'*y;
  xn=linspace(-%pi,%pi,20); yn=xn;
  an=rebin(xn,yn,x,y,z);
  plot3d1(xn,yn,an);
endfunction

function es_demo_ribbon()
  h=(-25:25)'/20; s=(tanh(h.^2/2)+1)/2; alpha=(-%pi:0.8:%pi);
  nl=length(s); na=length(alpha);
  x=zeros(nl,na); y=x; z=x; w=zeros(nl,3*na);
  for i=1:na
    phi=alpha(i);
    x(:,i)=s*cos(phi); y(:,i)=h; z(:,i)=s*sin(phi);
    w(:,3*(i-1)+(1:3))=[-ones(nl,1)*sin(phi),zeros(nl,1),ones(nl,1)*cos(phi)];
  end
  [xx,yy,zz]=ribbon(x,y,z,w*0.08);
  plot3d(xx,yy,zz,back_color=-2);
endfunction

function es_demo_spaghetti()
  xset('colormap',jetcolormap(64));
  h=(-25:25)'/20; s=(tanh(h.^2/2)+1)/2; alpha=(-%pi:0.8:%pi);
  nl=length(s); na=length(alpha);
  x=zeros(nl,na); y=x; z=x;
  for i=1:na
    phi=alpha(i);
    x(:,i)=s*cos(phi); y(:,i)=h; z(:,i)=s*sin(phi);
  end
  [xx,yy,zz]=spaghetti(x,y,z,0.08);
  plot3d1(xx,yy,zz,back_color=-2);
endfunction

function es_demo_slice3d()
  n=30; x=linspace(-4.5,4.5,n); y=x; z=x;
  s=cell(1,n); [X,Y]=ndgrid(x,y);
  for i=1:n
    s{i}=-log(1 ./((X-2).^2+Y.^2+(z(i)-2)^2));
  end
  [xx,yy,zz,c]=slice3d(x,y,z,s,22,15,22);
  plot3d(xx,yy,zz,ebox=[min(x),max(x),min(y),max(y),min(z),max(z)],...
	 colors=c*(64-1)+1,back_color=-2,colormap=hotcolormap(64));
endfunction

function es_demo_isosurf3d()
  n=20; s=cell(1,n);
  x=linspace(-4.5,4.5,n); xq=x'*ones(1,n);
  y=linspace(-4.5,4.5,n); yq=ones(n,1)*y;
  z=linspace(-4.5,4.5,n);
  for i=1:n
    s{i}=-(1 ./((xq-2).^2+yq.^2+(z(i)-2)^2)+1 ./((xq+2).^2+yq.^2+(z(i)+2)^2));
  end
  [xx,yy,zz]=isosurf3d(x,y,z,s,-.18);
  plot3d1(xx,yy,zz,colormap=jetcolormap(64));
endfunction

function es_demo_shaded1()
  // one colormap segment of nc colors for each family of objects
  nc=40; setcmap([2 6 15],nc);
  [xx1,yy1,zz1]=sphere(rand(10,3),0.06);
  [xx2,yy2,zz2]=sphere(rand(10,3),0.04);
  t=(0:0.01:1)';
  [xx3,yy3,zz3]=spaghetti(cos(4*%pi*t)/4+t,-sin(4*%pi*t)/4,t);
  l=[2 0 3];
  c1=shadecomp(xx1,yy1,zz1,l,3)*(nc-1)+1;
  c2=shadecomp(xx2,yy2,zz2,l,3)*(nc-1)+1+nc;
  c3=shadecomp(xx3,yy3,zz3,l,3)*(nc-1)+1+2*nc;
  plot3d([xx1,xx2,xx3],[yy1,yy2,yy3],[zz1,zz2,zz3],colors=[c1,c2,c3],...
	 theta=45,alpha=80,back_color=-2);
endfunction

function es_demo_shaded2()
  // an isosurface and three plane cuts, with two colormaps
  nc=40; setcmap([2 15],nc);
  n=20; s=cell(1,n); ms=cell(1,n);
  x=linspace(-4.5,4.5,n); xq=x'*ones(1,n);
  y=linspace(-4.5,4.5,n); yq=ones(n,1)*y;
  z=linspace(-4.5,4.5,n);
  for i=1:n
    s{i}=1 ./((xq-2).^2+yq.^2+(z(i)-2)^2)+1 ./((xq+2).^2+yq.^2+(z(i)+2)^2);
    ms{i}=-s{i};
  end
  [xx,yy,zz]=isosurf3d(x,y,z,ms,-.18);
  c=shadecomp(xx,yy,zz,[2 0 3],2)*(nc-1)+1;
  [xx2,yy2,zz2,c2]=slice3d(x,y,z,s,1,1,1);
  c2=c2/max(c2)*(nc-1)+1+nc;
  // the triangles are turned into degenerate quadrangles
  i=[1,2,3,3];
  plot3d([xx(i,:),xx2],[yy(i,:),yy2],[zz(i,:),zz2],colors=[ones(4,1)*c,c2],...
	 theta=45,alpha=80,back_color=-2);
endfunction

function es_demo_shaded3()
  // ns spheres, each one shaded in its own color
  ns=11; nc=23;
  setcmap(16,ns); colors=xget('colormap');
  xx=[]; yy=[]; zz=[]; cc=[]; cmap=[];
  for i=1:ns
    a=i*2*%pi/ns;
    [x,y,z]=sphere([cos(a),sin(a),-sin(a)],0.2);
    c=shadecomp(x,y,z,[1,0,2],3,2)*(nc-1)+1+(i-1)*nc;
    xx=[xx,x]; yy=[yy,y]; zz=[zz,z]; cc=[cc,c];
    cmap=[cmap; linspace(0.3,1,nc)'*colors(i,:)];
  end
  xset('colormap',cmap);
  plot3d(xx,yy,zz,colors=cc,theta=70,alpha=45,back_color=-2);
endfunction

function es_demo_champ3()
  xset('colormap',jetcolormap(64));
  x=1:4; y=1:3; z=[0 .5 1 2];
  // one value for each point of the x,y,z grid (x varies first)
  n=length(x)*length(y)*length(z);
  champ3(x,y,z,rand(n,1),rand(n,1),rand(n,1));
endfunction


es_demos()
