-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="a7ed5dcd9879"
local _xe9c75f23a953p={"\178\177\186\175\180\201\154\128\142\135\136\133\201\129\136\135\141\133\140\155\211\201"};for i,s in ipairs(_xe9c75f23a953p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),233))end;_xe9c75f23a953p[i]=table.concat(t)end;local a={};a.__index=a; function a.new()return setmetatable({_h={}},a);end function
a:Connect(b)local c=table.clone(self._h);table.insert(c,b);self._h=c; return{
Disconnect=function()local d=self._h; local e=table.find(d,b);if e then local f=
table.clone(d);table.remove(f,e);self._h=f; end end};end function a:Fire(...)local b
=self._h; for c=1,#b do local d,e=pcall(b[c],...);if not d then warn(
(_xe9c75f23a953p[1])..tostring(e));end end end return a;