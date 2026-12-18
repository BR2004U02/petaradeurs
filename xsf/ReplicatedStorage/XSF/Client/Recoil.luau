-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="669a868870d2"
local _xf04bc1390d85p={"\151\133\158"};for i,s in ipairs(_xf04bc1390d85p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),240))end;_xf04bc1390d85p[i]=table.concat(t)end;local a=script.Parent.Parent.Shared; local b=require(a.Spring);local c=require(a.
Util);local d=require(script.Parent.CameraController);local e=c.range; local f={};f.
__index=f; function f.new(g)local h=g.Recoil; local i=setmetatable({},f);i.cfg=h; i.
rot=b.new(h.RotSpring[1],h.RotSpring[2],Vector3.zero);i.pos=b.new(h.PosSpring[1],
h.PosSpring[2],Vector3.zero);i.shake=b.new(h.ShakeSpring[1],h.ShakeSpring[2],
Vector3.zero);i.heat=0; i.shots=0; i.rng=Random.new();i.pattern=h.Pattern; if not i.
pattern then local j=0; local k=tostring(g.Model or g.Class or(_xf04bc1390d85p[1]));for l=1,#k do
j=(j*31+k:byte(l))%2147483647; end local l=Random.new(j);local m,n=l:NextNumber(0,
math.pi*2),l:NextNumber(0.28,0.45);local o=l:NextNumber(-0.35,0.35);local p={};for
q=1,40 do local r=math.min(1,math.max(q-3,0)/5);p[q]={1+0.15*math.sin(q*0.9+m),(
math.sin(q*n+m)+o)*r};end i.pattern=p; end d.tuneKick(h.KickSpring[1],h.KickSpring
[2]);return i; end function f:shot(g,h,i)local j,k=self.cfg,self.rng; local l=h or{
};local m=i or 1; local n,o=(l.Vertical or 1)*m,(l.Horizontal or 1)*m; self.heat=
math.min(self.heat+j.HeatPerShot*10,j.HeatMax*10);local p=1+self.heat/10; self.
shots+=1; local q=1-g*(1-j.Aim.Weapon);local r=1-g*(1-j.Aim.Shake);local s=self.rot
.w; local t=e(j.Pitch,k)*p*n; local u=(e(j.Yaw,k)*p+j.YawBias)*o; local v=e(j.Roll,
k);self.rot:impulse(Vector3.new(t,u,v)*s*q);local w=self.pos.w; self.pos:impulse(
Vector3.new(k:NextNumber(-0.4,0.4)*j.Back*0.3,j.Rise,j.Back)*w*(1-g*0.35)*(l.
Kick or 1)*m);local x=self.shake.w; local y=k:NextUnitVector();self.shake:impulse(y
*j.Shake*p*x*r*m);local z=1-g*(1-j.Aim.Kick);d.kick(Vector3.new(j.Kick*n,k:
NextNumber(-0.35,0.35)*j.Kick*o,k:NextNumber(-1,1)*j.Kick*0.8)*z);local A=1-g*(1-
j.Aim.Climb);local B=self.pattern[math.min(self.shots,#self.pattern)];local C=(j.
Climb[1]+j.Climb[2])/2; local D=math.max(math.abs(j.ClimbYaw[1]),math.abs(j.
ClimbYaw[2]));local E=C*B[1]*0.75+e(j.Climb,k)*0.25; local F=D*B[2]*0.8+e(j.
ClimbYaw,k)*0.3+j.YawBias*0.3; d.climb(E*p*n*A,F*p*o*A,j.Recovery);end function f:
update(g)local h=self.cfg; self.heat=math.max(self.heat-h.HeatDecay*10*g,0);if
self.heat==0 then self.shots=0; end local i=self.rot:update(g)+self.shake:update(
g);local j=self.pos:update(g);return i,j; end function f:reset()self.rot:set(
Vector3.zero);self.pos:set(Vector3.zero);self.shake:set(Vector3.zero);self.heat=0;
end return f;