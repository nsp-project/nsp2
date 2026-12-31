// -*- Mode: nsp -*-
// test for link and call

[libn,ok]=ilib_for_link(['call_fstr','call_fadd'],'call.o',[],'c',libname='call',...
			makename='Makecall',loadername='loader_call.sce',verbose=%f);
assert(ok);
ilib=link('./libcall'+%shext,['call_fstr','call_fadd'],'c');

// numeric output
c=call('call_fadd',2,1,'d',3,2,'d','out',[1,1],3,'d');
assert(c==5);

// output given by the position of an input
[a,b]=call('call_fadd',2,1,'d',3,2,'d',0,3,'d','out',1,2);
assert(a==2 && b==3);

// string output
s=call('call_fstr','out',[2,3],1,'c');
assert(s=='abcdef');

// position 31 is out of range
ok=execstr('call(''call_fadd'',2,31,''d'')',errcatch=%t);
msg=catenate(lasterror());
assert(~ok && ~isempty(strindex(msg,'out of range')));

// positions 1 and 3 without 2
ok=execstr('call(''call_fadd'',2,1,''d'',3,3,''d'')',errcatch=%t);
msg=catenate(lasterror());
assert(~ok && ~isempty(strindex(msg,'no variable given for argument 2')));

// more than 31 arguments on the stack
args=list();
for i=1:11 do args.add_last[1]; args.add_last[i]; args.add_last['d']; end
ok=execstr('call(''call_fadd'',args(:))',errcatch=%t);
msg=catenate(lasterror());
assert(~ok && ~isempty(strindex(msg,'no more that 5')));

ulink(ilib)

// clean files (.libs first: it can contain a link to libcall.la)
files=['.libs/call.o','.libs/libcall'+[%shext,'.a','.la','.lai'],..
       'call.o','call.lo','call.obj',..
       'libcall'+[%shext,'.a','.la','.lib','.exp','.def'],..
       'Makecall','Makecall.mak','loader_call.sce'];
for f=files do
  if file('exists',f) then file('delete',f);end
end
