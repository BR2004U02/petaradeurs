-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="df5cec2c9749"
local _x50c25152405cp={"\000\060\049\041\053\034\035","\008\003\022\015\023\037\062","\024\049\062\052\060\053","\029\037\042\042\060\053","\025\062\035\036\049\062\051\053","\000\060\049\041\053\034","\006\053\051\036\063\034\099","\062\037\061\050\053\034","\008\003\022\015\028\063\051\049\060","\008\003\022\015\017\037\052\057\063","\008\003\022\015\004\056\034\063\039\062","\008\003\022\015\004\056\057\034\052\000\053\034\035\063\062","\036\049\050\060\053","\011\008\003\022\013\112\035\056\063\036\112\053\054\054\053\051\036\106\112"};for i,s in ipairs(_x50c25152405cp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),80))end;_x50c25152405cp[i]=table.concat(t)end;local a=game:GetService((_x50c25152405cp[1]));local b=script.Parent.Parent; local c=require(b
.Shared.Config);local d=require(b.Shared.Ballistics);local e=require(b.Shared.
Signal);local f=require(b.Shared.Net);local g=require(script.Parent.Effects);local
h=require(script.Parent.Audio);local i=require(script.Parent.ThirdPerson);local j=
a.LocalPlayer; local k={};k.Suppressed=e.new();k.Hurt=e.new();k.HitConfirm=e.new();k.
OtherFired=e.new();local l={};local m={};local n=RaycastParams.new();n.FilterType=
Enum.RaycastFilterType.Exclude; local function o(p)local q=p.Character; local r=q
and i.muzzle(q);if r then return r; end local s=q and q:FindFirstChild((_x50c25152405cp[2]));
local t=s and s:FindFirstChild((_x50c25152405cp[3]));return t and(t:FindFirstChild((_x50c25152405cp[4])));
end local function p(q,r,s,t,u,v,w)if typeof(q)~=(_x50c25152405cp[5])or not q:IsA((_x50c25152405cp[6])
)then return; end if typeof(s)~=(_x50c25152405cp[7])or typeof(t)~=(_x50c25152405cp[7])or type(u)~=
(_x50c25152405cp[8])then return; end local x,y=pcall(c.weapon,r);if not x then return; end
local z=workspace.CurrentCamera.CFrame.Position; local A=o(q);local B=if A then A.
WorldPosition else s; if(B-s).Magnitude>6 then B=s; end g.muzzle(A,v);i.kick(q.
Character,y);h.gunshot(y,s,false,v,w,r);if y.Projectile then require(script.Parent
.Explosions).launch(y,B,t,q);k.OtherFired:Fire(q,r,s,t);return; end m[q]=(m[q]or 0)
+1; local C=y.Fire.TracerEvery; local D=j.Character; for E,F in ipairs(d.
directions(y,t,u))do local G=d.new(y,s,F);G.shooter=q; if E==1 then G.tracer=g.
tracer(not(C>0 and m[q]%C==0));G.fxOff=B-s; G.fxT=0; end table.insert(l,G);local H=z
-s; local I=H:Dot(F);if I>3 then local J=s+F*I; local K=(z-J).Magnitude; if K<8 then
n.FilterDescendantsInstances={q.Character,D,workspace.CurrentCamera};if not
workspace:Raycast(s,J-s,n)then local L=y.Fire.MuzzleVelocity*c.Game.Ballistics.
StudsPerMeter; local M=math.clamp(1-K/8,0,1);task.delay(I/L,function()h.whiz(J,M);k
.Suppressed:Fire(M,J);end);end end end end k.OtherFired:Fire(q,r,s,t);end local q={
};local r={(_x50c25152405cp[9]),(_x50c25152405cp[10]),(_x50c25152405cp[11]),(_x50c25152405cp[12])};function k.
update(s)if#l==0 then return; end table.clear(q);q[1]=workspace.CurrentCamera; for
t,u in ipairs(r)do local v=workspace:FindFirstChild(u);if v then table.insert(q,v
);end end local t=#q; for u=#l,1,-1 do local v=l[u];q[t+1]=nil; local w=v.shooter
and v.shooter.Parent and v.shooter.Character; if w then q[t+1]=w; end n.
FilterDescendantsInstances=q; local x,y=d.step(v,s,n,function(x)g.impact(x.
Position,x.Normal,x.Instance,x.Material,false);return g.isBody(x.Instance);end,
function(x,y)g.exit(x.Position,x.Normal,x.Instance,x.Material,y);end);if v.
ricochet then local z=v.ricochet; v.ricochet=nil; if(workspace.CurrentCamera.
CFrame.Position-z).Magnitude<120 and math.random()<0.6 then h.play({Id=
9118168612,Volume=0.45,Cut=0.9},z,{rolloff=160});end end if v.tracer then if v.
alive then local z=v.fxOff; if z then local A=math.max(1-v.fxT/0.12,0);v.fxT+=s;
local B=math.max(1-v.fxT/0.12,0);g.moveTracer(v.tracer,x+z*A,y+z*B,14);if B<=0
then v.fxOff=nil; end else g.moveTracer(v.tracer,x,y,14);end else g.hideTracer(v.
tracer);end end if not v.alive then table.remove(l,u);end end end function k.start
(s)f.Shot.OnClientEvent:Connect(function(t)if type(t)~=(_x50c25152405cp[13])then return; end
for u=1,#t-5,6 do local v=t[u];if v~=j then local w=if type(t[u+5])==(_x50c25152405cp[8])then
t[u+5]else 0; local x,y=pcall(p,v,t[u+1],t[u+2],t[u+3],t[u+4],w%2==1,w>=2);if not
x then warn((_x50c25152405cp[14])..tostring(y));end end end end);f.Poses.
OnClientEvent:Connect(function(t)if type(t)==(_x50c25152405cp[13])then i.setPoses(t);end end);f.
Hit.OnClientEvent:Connect(function(t,u,v)k.HitConfirm:Fire(t,u,v);end);f.Hurt.
OnClientEvent:Connect(function(t,u,v)k.Hurt:Fire(t,u,v);end);s.addHook(function(t)
k.update(t);end,true);a.PlayerRemoving:Connect(function(t)m[t]=nil; end);end return
k;