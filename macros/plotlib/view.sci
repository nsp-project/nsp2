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
// Copyright (C) 2026 Jean-Philippe Chancelier

function view(az,el)
  // emulates the Matlab view function for 3d plots 
  //   view(2) : view from above, x to the right and y upwards
  //   view(3) : default 3d view 
  //   view(az,el), view([az,el]) : matlab azimuth and elevation in degrees 
  //   view([x,y,z]) : direction of the camera 
  // the view= option of the plotlib 3d functions follows the same rules 
  A=get_current_axes_or_objs3d(create = %f);
  threed=type(A,'short')=='objs3d';
  if nargin==1 && size(az,'*')==1 && az==2 then
    // a 2d plot is already seen from above
    if threed then A.theta=-90;A.alpha=0;A.invalidate[];end
    return;
  end
  if ~threed then error("view: the current plot is not a 3d plot");return;end
  if nargin==1 && size(az,'*')==1 && az==3 then
    theta=45;alpha=35;
  elseif nargin==2 && size(az,'*')==1 && size(el,'*')==1 then
    theta=az-90;alpha=90-el;
  elseif nargin==1 && size(az,'*')==2 then
    theta=az(1)-90;alpha=90-az(2);
  elseif nargin==1 && size(az,'*')==3 then
    theta=atan(az(2),az(1))*180/%pi;
    alpha=acos(az(3)/norm(az(:)))*180/%pi;
  else
    error("view: expecting view(2), view(3), view(az,el), view([az,el]) or view([x,y,z])");
    return;
  end
  A.theta=theta;A.alpha=alpha;
  A.invalidate[];
endfunction
