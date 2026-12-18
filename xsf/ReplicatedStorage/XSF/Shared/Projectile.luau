-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="7f187e23cf57"
local a=require(script.Parent.Config);local b={};function b.new(c,d,e)local f=c.
Projectile; local g=a.Game.Ballistics.StudsPerMeter; local h=e.Unit; local i=(f.
Speed or 60)*g; return{cfg=c,pos=d,vel=h*i,dir=h,t=0,dist=0,alive=true,speed=i,
origin=d};end function b.step(c,d,e)local f=c.cfg.Projectile; local g=a.Game.
Ballistics.StudsPerMeter; local h=a.Game.Ballistics.Gravity*g*(f.Drop or 1);local
i=c.pos; local j=c.vel; local k=f.MaxSpeed and f.MaxSpeed*g; local l=f.Ignite or 0;
if k and c.t>=l and c.t<l+(f.Burn or 1)then local m=j.Unit; local n=j.Magnitude;
local o=(k-(f.Speed or 60)*g)/math.max(f.Burn or 1,0.05);if n<k then j=m*math.
min(n+o*d,k);end end j-=Vector3.new(0,h*d,0);local m=i+j*d; c.t+=d; local n=
workspace:Raycast(i,m-i,e);if n then m=n.Position; c.alive=false; end c.dist+=(m-i)
.Magnitude; c.pos=m; c.vel=j; if c.t>=(f.Life or 6)then c.alive=false; end return i,
m,n; end function b.armed(c)return c.dist>=(c.cfg.Projectile.Arm or 0);end return
b;