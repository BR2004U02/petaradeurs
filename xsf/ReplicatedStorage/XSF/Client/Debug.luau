-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="903d437189e9"
local _xb84f48d60fc8p={"\234\221\200\212\209\219\217\204\221\220\235\204\215\202\217\223\221","\150","\249\204\204\217\219\208\213\221\214\204","\245\205\194\194\212\221","\234\205\214\235\221\202\206\209\219\221","\241\214\200\205\204\251\215\214\204\221\192\204\203","\235\204\217\202\204\221\202\232\212\217\193\221\202","\251\208\217\202\217\219\204\221\202\251\215\214\204\221\192\204","\245\215\206\221\249\219\204\209\215\214","\250\209\214\220\217\218\212\221\254\205\214\219\204\209\215\214","\224\235\254\231\252\221\218\205\223","\203\204\217\204\221","\208\209\200","\204\205\214\221","\221\201\205\209\200","\222\209\202\221","\217\209\213","\202\221\212\215\217\220","\212\215\215\211","\203\221\204\204\209\214\223","\213\215\220\221","\219\217\213","\204\200","\200\202\221\203\203","\202\221\212\221\217\203\221","\213\215\206\221","\214\200\219\203\208\215\204","\203\208\215\207\203\221\212\222","\219\217\202\202\193","\223\217\213\221\219\215\214\222\209\223","\219\217\212\212","\224\235\254"};for i,s in ipairs(_xb84f48d60fc8p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),184))end;_xb84f48d60fc8p[i]=table.concat(t)end;local a=game:GetService((_xb84f48d60fc8p[1]));local b=require(script.Parent.
WeaponController);local c=require(script.Parent.CameraController);local d=require(
script.Parent.Settings);local e=require(script.Parent.Input);local f=require(
script.Parent.Effects);local g=require(script.Parent.Audio);local h=require(script
.Parent.Parent.Shared.Config);local i=require(script.Parent.Parent.Shared.
Ballistics);local j={};local function k(l,m,n)local o=string.split(m,(_xb84f48d60fc8p[2]));for p=1,#
o-1 do l=l[o[p] ];end l[o[#o] ]=n; end local l={};local m=RaycastParams.new();m.
FilterType=Enum.RaycastFilterType.Exclude; local function n(o)for p,q in ipairs(o
:GetDescendants())do if q:IsA((_xb84f48d60fc8p[3]))and q.Name==(_xb84f48d60fc8p[4])then return q; end
end return nil; end local o=require(script.Parent.ThirdPerson);local function p(q,
r,s)local t=h.weapon(r);local u=o.muzzle(q)or n(q);local v=if u then u.
WorldPosition else(q:GetPivot().Position+Vector3.new(0,1.5,0));f.muzzle(u,false);g
.gunshot(t,v,false,false);local w=i.new(t,v,(s-v).Unit);w.tracer=f.tracer();w.from=
q; table.insert(l,w);end function j.start(q)if not game:GetService((_xb84f48d60fc8p[5])):
IsStudio()then return; end local r=nil; local function s()local t=game.Players.
LocalPlayer:FindFirstChild((_xb84f48d60fc8p[6]))or game:GetService((_xb84f48d60fc8p[7])):
FindFirstChild((_xb84f48d60fc8p[6]),true);local u=t and t:FindFirstChild(
(_xb84f48d60fc8p[8]));return u and u:FindFirstChild((_xb84f48d60fc8p[9]));end game:
GetService((_xb84f48d60fc8p[5])).RenderStepped:Connect(function()if r then local t=s();if
t then t:Fire(r);end end end);game:GetService((_xb84f48d60fc8p[5])).Heartbeat:Connect(
function(t)for u=#l,1,-1 do local v=l[u];m.FilterDescendantsInstances={v.from,
workspace.CurrentCamera};local w,x=i.step(v,t,m,function(w)f.impact(w.Position,w.
Normal,w.Instance,w.Material,false);return f.isBody(w.Instance);end);if v.tracer
then if v.alive then f.moveTracer(v.tracer,w,x,14);else f.hideTracer(v.tracer);end
end if not v.alive then table.remove(l,u);end end end);local t=Instance.new(
(_xb84f48d60fc8p[10]));t.Name=(_xb84f48d60fc8p[11]);t.OnInvoke=function(u,v,w,x,y)local z=b.
current; if u==(_xb84f48d60fc8p[12])then return{weapon=z and z.name,mag=z and z.mag,reserve=z
and z.reserve,busy=z and z.busy,aim=b.aim,sprint=b.sprint,yaw=c.yaw,pitch=c.
pitch,fov=c.fov,stance=q.modules.Stance and q.modules.Stance.state,lean=q.
modules.Stance and q.modules.Stance.lean,inventory=b.inventory,alive=q.alive,log
=q.log,modules=(function()local A={};for B in pairs(q.modules)do table.insert(A,B
);end return A; end)()};elseif u==(_xb84f48d60fc8p[13])and z then z.cfg.Handling.HipOffset=CFrame.
new(v,w,x);z.vm:setHip(z.cfg.Handling.HipOffset);elseif u==(_xb84f48d60fc8p[14])and z then k(z.
cfg,v,w);z.recoil=require(script.Parent.Recoil).new(z.cfg);z.motion=require(script
.Parent.Motion).new(z.cfg);z.vm:setHip(z.cfg.Handling.HipOffset);elseif u==(_xb84f48d60fc8p[15])
then b.equip(v);elseif u==(_xb84f48d60fc8p[16])then b.triggerDown();task.delay(w or 0.05,b.
triggerUp);elseif u==(_xb84f48d60fc8p[17])then b.setAimHeld(v==true);elseif u==(_xb84f48d60fc8p[18])then b.
reload();elseif u==(_xb84f48d60fc8p[19])then c.yaw+=math.rad(v or 0);c.pitch+=math.rad(w or 0);
elseif u==(_xb84f48d60fc8p[20])then d.set(v,w);elseif u==(_xb84f48d60fc8p[21])then local A=require(script.
Parent.Input);A.Mode=v; A.ModeChanged:Fire(v);elseif u==(_xb84f48d60fc8p[22])then return{eye=
tostring(c.eye),enabled=c.enabled,height=c.heightOffset,fwd=c.eyeForward,view=
tostring(c.viewCF.Position)};elseif u==(_xb84f48d60fc8p[23])then local A=q.modules.ThirdPerson;
local B={errors=A.errors,rigs={}};for C,D in pairs(A.rigs)do local E={};for F in
pairs(D.joints)do table.insert(E,F);end table.insert(B.rigs,{name=C.Name,gun=D.
gun and D.gun.Name,joint=D.gunJoint~=nil,ik=#D.ik,joints=E});end return B; elseif
u==(_xb84f48d60fc8p[24])then e.press(v);elseif u==(_xb84f48d60fc8p[25])then e.release(v);elseif u==(_xb84f48d60fc8p[26])
then r=if v then Vector2.new(v,w or 0)else nil; if not v then local A=s();if A
then A:Fire(Vector2.zero);end end elseif u==(_xb84f48d60fc8p[27])then p(v,w,x);elseif u==
(_xb84f48d60fc8p[28])then q.showSelf=v==true; elseif u==(_xb84f48d60fc8p[29])then b.carryPreview=v; elseif
u==(_xb84f48d60fc8p[30])then k(h.Game,v,w);elseif u==(_xb84f48d60fc8p[31])then local A=q.modules[v];if A
and A[w]then return A[w](x,y);end end return true; end; t.Parent=a:WaitForChild(
(_xb84f48d60fc8p[32]));end return j;