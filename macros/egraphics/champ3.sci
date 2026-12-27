function champ3(x,y,z,sx,sy,sz)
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
  
  //argument parsing
  x=matrix(x,1,-1); y=matrix(y,1,-1); z=matrix(z,1,-1); 
  nx=length(x); ny=length(y); nz=length(z); 
  
  // sx,sy,sz: one value for each point of the grid, x varying first
  n=nx*ny*nz;
  if size(sx,'*')<>n || size(sy,'*')<>n || size(sz,'*')<>n then 
    printf("sx, sy and sz should have %d elements\n",n);
    return
  end
  sx=matrix(sx,n,1); sy=matrix(sy,n,1); sz=matrix(sz,n,1);

  //scale factors
  ds=mean([x(2:$)-x(1:$-1), y(2:$)-y(1:$-1), z(2:$)-z(1:$-1)])
  su=sx.^2+sy.^2+sz.^2;
  sf=ds/max(su(:));
  q=su(:)>0
  clear su;

  //generate the arrows
  zp=   z   .*.ones(size(y)).*.ones(size(x))
  yp=ones(size(z)).*.  y    .*.ones(size(x))
  xp=ones(size(z)) .*. ones(size(y)) .*. x

  xp=xp(q); yp=yp(q); zp=zp(q)
  
  xp1=xp+sf*sx(q)'; yp1=yp+sf*sy(q)'; zp1=zp+sf*sz(q)'; 
  clear q
  
  [xx,yy,zz]=spaghetti([xp;xp1],[yp;yp1],[zp;zp1],ds/15)
  clear xp xp1 yp yp1 zp zp1
  shadesurf2(xx,yy,zz,m=1,back_color=-2)
endfunction
