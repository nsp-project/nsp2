// graph_create(A): graph given by its adjacency matrix 

// the arcs of G must be the non null elements of A, in the order of find(A)
function check_graph(G,A)
  [n,tail,head]=G.get_graph[];
  [i,j]=find(A);
  if n <> size(A,1) then pause,end
  if size(tail,'*') <> size(i,'*') then pause,end
  if or(tail(:) <> i(:)) then pause,end
  if or(head(:) <> j(:)) then pause,end
endfunction

// no argument and empty matrices 
[n,tail]=graph_create().get_graph[];
if n <> 0 || ~isempty(tail) then pause,end
[n,tail]=graph_create([]).get_graph[];
if n <> 0 || ~isempty(tail) then pause,end
[n,tail]=graph_create(sparse([])).get_graph[];
if n <> 0 || ~isempty(tail) then pause,end

// full matrix with zeros and ones: a loop and two opposite arcs, no values 
A=[0,1,0;1,0,1;0,0,1];
G=graph_create(A);
check_graph(G,A);
[vn,va]=G.get_values[];
if ~isempty(va) then pause,end

// weighted full and sparse matrices 
L=list([0,2.5;-1,0],sparse([0,3,0;0,0,4;5,0,0]));
for k=1:length(L) do
  A=L(k);
  G=graph_create(A);
  check_graph(G,A);
  [vn,va]=G.get_values[];
  [i,j,v]=find(A);
  if or(va(:) <> v(:)) then pause,end
end

// random, sparse and boolean matrices 
B=rand(30,30) > 0.9;
check_graph(graph_create(B),B);
S=sparse(b2m(B));
check_graph(graph_create(S),S);

// attributes can be given with A 
G=graph_create(eye(2,2),show=%f);
if G.show then pause,end

// full copy of a graph built from a matrix 
A=1-eye(3,3);
G=graph_create(A);
G1=G.full_copy[];
check_graph(G1,A);

// errors 
if execstr('graph_create([1,2])',errcatch=%t) then pause,end
if execstr('graph_create(%i*eye(2,2))',errcatch=%t) then pause,end
if execstr('graph_create(sparse(%i*eye(2,2)))',errcatch=%t) then pause,end
if execstr('graph_create(m2i([0,1;0,0]))',errcatch=%t) then pause,end
if execstr('graph_create(''a'')',errcatch=%t) then pause,end
if execstr('graph_create(1,2)',errcatch=%t) then pause,end
lasterror();
