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
// matlab-like meshgrid using B. Pincon ndgrid function
// Copyright (C) 2016-2022 - Jean-Philippe Chancelier

function [xx,yy,zz]=meshgrid(x,y,z)
  // Matlab convention: xx and yy are length(y) x length(x), 
  // xx(i,j)=x(j) and yy(i,j)=y(i). Use ndgrid for the transposed layout.
  // With three outputs the matrices are length(y) x (length(x)*length(z))
  // since ndgrid gives no true 3d matrices.
  if (nargin==0 || nargin > 3) then
    error("Error: [xx, yy, zz] = meshgrid (x, y, z)\n");
    return
  end

  if (nargin < 2) then y=x;end

  if (nargout < 3) then
    [yy,xx]=ndgrid(y(:),x(:));
  else
    if (nargin < 3) then z=y;end
    [yy,xx,zz]=ndgrid(y(:),x(:),z(:));
  end
endfunction
