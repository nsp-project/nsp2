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

function num=figure(num)
  // emulates the Matlab figure function 
  //   figure()  : opens a new graphic window 
  //   figure(n) : selects window n, creating it if needed 
  // the window number is returned (nsp numbering starts at 0)
  if nargin==0 then
    ids=winsid();
    if isempty(ids) then num=0; else num=max(ids)+1; end
  end
  fig(num);
  xselect();
endfunction
