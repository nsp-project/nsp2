// -*- Mode: nsp -*-

// convhull
//----------

if %f then 
  x = -3:0.05:3;
  y = abs (sin (x));
  k = convhull (x, y);
  rect= [-3.05, 3.05, -0.05, 1.05];
  if %f then 
    plot (x(k),y(k),"r-", x,y,"b+");
    axis(rect);
  end
end

x = -3:0.5:3;
y = abs (sin (x));
if ~convhull(x, y).equal[[1;7;13;12;11;10;4;3;2;1]] then pause;end

// delaunay 
//----------

if %f then 
  x = rand (1,10);
  y = rand (1,10);
  tri = delaunay (x,y);
  clf();
  triplot (tri, x, y);
  hold('on');
  plot (x, y, "r5*");
  axis ([0,1,0,1]);
end 

x = [-1, 0, 1, 0];
y = [0, 1, 0, -1];
h=delaunay(x,y);
h = sort(sort(h, type='c', dir='i'), type='lr', dir='i');
if ~h.equal[[1,2,4;2,3,4]] then pause;end 

x = [-1, 0, 1, 0];
y = [0, 1, 0, -1];
h=delaunay([x(:),y(:)]);
h = sort(sort(h, type='c', dir='i'), type='lr', dir='i');
if ~h.equal[[1,2,4;2,3,4]] then pause;end 

x = [1 5 2; 5 6 7];
y = [5 7 8; 1 2 3];
h=delaunay(x,y);
h = sort(sort(h, type='c', dir='i'), type='lr', dir='i');
if ~h.equal[[1,2,4;1,3,4;1,3,5;3,4,6]] then pause;end 

x = [-1, -1, 1, 0, -1]; y = [-1, 1, 1, 0, -1]; z = [0, 0, 0, 1, 1];
h=delaunay(x,y,z);
h = sort(sort(h, type='c', dir='i'), type='lr', dir='i');
if ~h.equal[[1,2,3,4;1,2,4,5]] then pause;end

// convhulln 
//----------

// square with its center: the facets are the four edges
pts = [0,0; 1,0; 1,1; 0,1; 0.5,0.5];
[H,v] = convhulln(pts);
H = sort(sort(H, type='c', dir='i'), type='lr', dir='i');
if ~H.equal[[1,2;1,4;2,3;3,4]] then pause;end 
if abs(v-1) > 100*%eps then pause;end 
H = convhulln(pts, use_2d=%t);
if size(H,'*') <> 5 || H(1) <> H($) then pause;end 

// the unit cube
cube = [0,0,0; 1,0,0; 0,1,0; 0,0,1; 1,1,0; 1,0,1; 0,1,1; 1,1,1];
[H,v] = convhulln(cube);
if ~size(H).equal[[12,3]] then pause;end 
if abs(v-1) > 100*%eps then pause;end 

// delaunayn: the simplexes cover the cube
//----------

T = delaunayn(cube);
vol = 0;
for i=1:size(T,1)
  P = cube(T(i,:),:);
  vol = vol + abs(det(P(2:4,:) - [1;1;1]*P(1,:)))/6;
end
if abs(vol-1) > 1000*%eps then pause;end 

// voronoi: the middle of each edge is at the same distance
// of its two nearest points 
//----------

x = [0,1,0,1,0.5];
y = [0,0,1,1,0.5];
[vx,vy] = voronoi(x,y);
if size(vx,1) <> 2 || ~size(vx).equal[size(vy)] then pause;end 
for i=1:size(vx,2)
  d = sort(sqrt((x - sum(vx(:,i))/2).^2 + (y - sum(vy(:,i))/2).^2), dir='i');
  if abs(d(1)-d(2)) > 1.e-10 then pause;end 
end

// voronoin
//----------

[C,F] = voronoin(pts);
if ~and(isinf(C(1,:))) then pause;end 
V = sort(C(2:$,:), type='ldr', dir='i');
if norm(V - [0,0.5; 0.5,0; 0.5,1; 1,0.5]) > 1.e-10 then pause;end 
if size(F,'*') <> 5 then pause;end 
// the region of the center is bounded
if size(F{5},'*') <> 4 || or(F{5} == 1) then pause;end 

// inpolygon: a non convex polygon
//----------

xv = [0,2,2,1,0];
yv = [0,0,2,1,2];
[in,on] = inpolygon([0.5,1,3,2,0], [0.5,1.5,1,1,0], xv, yv);
if ~(in & ~on).equal[[%t,%f,%f,%f,%f]] then pause;end 
if ~on.equal[[%f,%f,%f,%t,%t]] then pause;end 

// polyarea 
//----------

if abs(polyarea([0,1,1,0],[0,0,1,1]) - 1) > 100*%eps then pause;end 
if abs(polyarea([0;1;1;0],[0;0;1;1]) - 1) > 100*%eps then pause;end 
x = [0,0; 1,2; 1,2; 0,0];
y = [0,0; 0,0; 1,3; 1,3];
if ~polyarea(x,y).equal[[1,6]] then pause;end 
if ~polyarea(x',y',2).equal[[1;6]] then pause;end 

// shift 
//----------

if ~shift([1,2,3,4,5],2).equal[[4,5,1,2,3]] then pause;end 
if ~shift([1;2;3],-1).equal[[2;3;1]] then pause;end 
if ~shift([1,2,3],3).equal[[1,2,3]] then pause;end 
m = [1,2,3; 4,5,6; 7,8,9];
if ~shift(m,1).equal[[7,8,9; 1,2,3; 4,5,6]] then pause;end 
if ~shift(m,1,2).equal[[3,1,2; 6,4,5; 9,7,8]] then pause;end

// SquareBV: areas of the Voronoi cells inside a square
//----------

A = SquareBV([0.2,0.8,0.8,0.2,0.5],[0.2,0.2,0.8,0.8,0.5]);
if norm(A - [0.205;0.205;0.205;0.205;0.18]) > 1.e-10 then pause;end 
