-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="336d0b86d737"
local a={};a.__index=a; local b=1/300; local c=math.pi*2; function a.new(d,e,f)local
g=f or 0; return setmetatable({x=g,v=g*0,target=g,w=d*c,z=e},a);end function a:
tune(d,e)self.w=d*c; self.z=e; end function a:impulse(d)self.v+=d; end function a:
set(d)self.x=d; self.v=d*0; self.target=d; end function a:update(d)if d>0.1 then d=
0.1; end local e,f=self.w,self.z; local g,h,i=self.x,self.v,self.target; local j,k=
e*e,2*f*e; while d>0 do local l=if d>b then b else d; h+=(j*(i-g)-k*h)*l; g+=h*l; d
-=l; end self.x,self.v=g,h; return g; end return a;