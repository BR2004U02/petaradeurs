-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="caf3405ad872"
local _xcd525f9309aep={"\153\186\168\168\163\158\168\191\187\164\174\168","\159\227\157\162\190\168","\129\227\157\162\190\168","\138\227\157\162\190\168","\163\184\160\175\168\191","\185\186\168\168\163","\227",""};for i,s in ipairs(_xcd525f9309aep)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),205))end;_xcd525f9309aep[i]=table.concat(t)end;local a=game:GetService((_xcd525f9309aep[1]));local b={};b.__index=b; function b.new(c,d,
e)local f=setmetatable({},b);f.anims=c; f.resolve=d; f.onEvent=e; f.channels={};f.
clip=nil; f.clipName=nil; f.time=0; f.cursor=1; f.speed=1; f.onFinish=nil; f.now=0; f:
setChannel((_xcd525f9309aep[2]),c.RArm);f:setChannel((_xcd525f9309aep[3]),c.LArm);f:setChannel((_xcd525f9309aep[4]),c.
Gun:Inverse());return f; end function b:setChannel(c,d)self.channels[c]={value=d,
from=d,to=d,t0=0,dur=0,style=Enum.EasingStyle.Linear,dir=Enum.EasingDirection.
Out,active=false};end function b:get(c)local d=self.channels[c];return d and d.
value; end function b:has(c)return self.anims.Clips[c]~=nil; end function b:play(c
,d,e)local f=self.anims.Clips[c];if not f then if e then task.defer(e);end return
false; end self.clip=f; self.clipName=c; self.time=0; self.cursor=1; self.speed=d or
1; self.onFinish=e; return true; end function b:stop()self.clip=nil; self.clipName=
nil; self.onFinish=nil; end function b:playing()return self.clipName; end local 
function c(d,e,f)if typeof(d)==(_xcd525f9309aep[5])then return d+(e-d)*f; end return d:Lerp(e
,f);end function b:_fire(d)if d.k==(_xcd525f9309aep[6])then local e=d.p..(_xcd525f9309aep[7])..(d.prop or(_xcd525f9309aep[8]));
local f=self.channels[e];if not f then local g=self.resolve(d.p);if not g then
return; end local h,i=pcall(function()return(g)[d.prop];end);if not h then return;
end self:setChannel(e,i);f=self.channels[e];f.inst=g; f.prop=d.prop; end f.from=f.
value; f.to=d.v; f.t0=self.now; f.dur=math.max(d.d/self.speed,1e-3);f.style=d.s; f.
dir=d.dir; f.active=true; else self.onEvent(d);end end function b:update(d)self.now
+=d; local e=self.clip; if e then self.time+=d*self.speed; local f=e.events; while
self.cursor<=#f and f[self.cursor].t<=self.time do self:_fire(f[self.cursor]);
self.cursor+=1; end if self.cursor>#f and self.time>=e.length then local g=self.
onFinish; self.clip=nil; self.clipName=nil; self.onFinish=nil; if g then task.defer(
g);end end end local f=self.now; for g,h in pairs(self.channels)do if h.active
then local i=(f-h.t0)/h.dur; if i>=1 then i=1; h.active=false; end if i>0 then h.
value=c(h.from,h.to,a:GetValue(i,h.style,h.dir));end if h.inst then(h.inst)[h.
prop]=h.value; end end end end return b;