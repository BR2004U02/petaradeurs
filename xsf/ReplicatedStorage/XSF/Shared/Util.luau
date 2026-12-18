-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="3a3ef00a0ef1"
local _x95764e1d579ap={"\225\244\247\249\240"};for i,s in ipairs(_x95764e1d579ap)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),149))end;_x95764e1d579ap[i]=table.concat(t)end;local a={};local b=math.rad; function a.damp(c,d,e,f)return c+(d-c)*(1-math.exp(-e
*f));end function a.soft(c,d)if d<=0 then return 0; end return d*math.tanh(c/d);end
function a.rand(c,d,e)local f=e or Random.new();return c+(d-c)*f:NextNumber();end
function a.range(c,d)if type(c)==(_x95764e1d579ap[1])then return c[1]+(c[2]-c[1])*d:
NextNumber();end return c; end function a.anglesDeg(c,d,e)return CFrame.
fromEulerAnglesYXZ(b(c),b(d),b(e));end function a.merge(c,d)local e=table.clone(c
);if d==nil then return e; end for f,g in pairs(d)do local h=c[f];if type(g)==
(_x95764e1d579ap[1])and type(h)==(_x95764e1d579ap[1])and#g==0 and next(g)~=nil then e[f]=a.merge(h,g);else
e[f]=g; end end return e; end return a;