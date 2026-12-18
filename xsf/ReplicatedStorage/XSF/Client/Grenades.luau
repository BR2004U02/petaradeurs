-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="1179521d182f"
local _x8d0052bdd99ap={"\221\225\236\244\232\255\254","\224\232\225\232\232","\224\232\225\232\232\204\249\249\236\238\230","\207\236\254\232\221\236\255\249","\206\229\236\255\234\232","\213\222\203\210\206\229\236\255\234\232","\206\225\236\238\230\232\255","\213\222\203\210\206\225\236\238\230\232\255","\204\228\224","\206\185","\249\229\255\226\250","\202\255\232\227\236\233\232\217\229\255\226\250","\193\226\239\204\255\238","\204\255\238","\206\225\236\244\224\226\255\232","\236\224\224\226","\200\252\248\228\253\204\227\228\224","\192\232\225\232\232","\202\255\232\227\236\233\232","\238\226\226\230","\202\255\232\227\236\233\232\223\232\236\233\244","\255\239\245\236\254\254\232\249\183\162\162\249\232\245\249\248\255\232\254\162\253\236\255\249\228\238\225\232\254\162\254\224\226\230\232\210\224\236\228\227\163\233\233\254","\221\236\255\249\228\238\225\232\200\224\228\249\249\232\255","\204\249\249\236\238\229\224\232\227\249","\203\255\236\234","\197\200","\201\248\233","\203\225\236\254\229","\213\222\203\210\217\229\255\226\250\227","\222\224\226\230\232","\227\248\224\239\232\255","\219\232\238\249\226\255\190","\232\252\248\228\253"};for i,s in ipairs(_x8d0052bdd99ap)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),141))end;_x8d0052bdd99ap[i]=table.concat(t)end;local a=game:GetService((_x8d0052bdd99ap[1]));local b=script.Parent.Parent; local c=require(b
.Shared.SoundBank);local d=require(b.Shared.Net);local e=require(b.Shared.Config);
local f=require(script.Parent.WeaponController);local g=require(script.Parent.
CameraController);local h=require(script.Parent.Audio);local i=require(script.
Parent.Input);local j=require(script.Parent.Explosions);local k={};local l=a.
LocalPlayer; local m=nil; local n=0; local o=0; local p=RaycastParams.new();p.
FilterType=Enum.RaycastFilterType.Exclude; local function q(r)local s=r and r.cfg
.Grenade; return s and s.Type; end local function r(s)local t=s.cfg; local u=os.
clock();if s.busy or u-n<t.Melee.Cooldown then return; end n=u; s.busy=(_x8d0052bdd99ap[2]);s.
basePose=nil; local v={(_x8d0052bdd99ap[3])};for w=2,4 do if s.vm.pose:has((_x8d0052bdd99ap[3])
..w)then table.insert(v,(_x8d0052bdd99ap[3])..w);end end local w=v[1];if#v>1 then repeat
w=v[math.random(#v)];until w~=s.lastStab end s.lastStab=w; s.vm.pose:play(w,1,
function()if f.current==s then s.busy=nil; end end);g.kick(Vector3.new(-1.5,2.5,-4
));task.delay(t.Melee.HitDelay,function()if f.current~=s then return; end local x=
g.viewCF; pcall(function()d.Melee:FireServer(s.slot,x.Position,x.LookVector,
workspace:GetServerTimeNow());end);end);task.delay(t.Melee.Cooldown,function()if f.
current==s and s.busy==(_x8d0052bdd99ap[2])then s.busy=nil; end end);end local function s(t,u)t
.detonator=u; for v,w in ipairs(t.vm.model:GetDescendants())do if w:IsA(
(_x8d0052bdd99ap[4]))then if w.Name==(_x8d0052bdd99ap[5])or w:GetAttribute((_x8d0052bdd99ap[6]))then w.
Transparency=if u then 1 else 0; elseif w.Name==(_x8d0052bdd99ap[7])or w:GetAttribute(
(_x8d0052bdd99ap[8]))then w.Transparency=if u then 0 else 1; end end end end local 
function t(u)local v=os.clock();if v-o<0.4 then return; end o=v; h.play2D({Id=
9120093264,Volume=0.6,Pitch=0.85},{group=h.groups.Own});h.play2D({Id=9120093264,
Volume=0.45,Pitch=1.15},{group=h.groups.Own});g.kick(Vector3.new(-0.4,0,-1));
pcall(function()d.Detonate:FireServer();end);end local function u(v)if not m then
return; end local w=os.clock()-m; m=nil; local x=q(v);local y=i.isDown((_x8d0052bdd99ap[9]))and x~=
(_x8d0052bdd99ap[10]);v.busy=(_x8d0052bdd99ap[11]);v.basePose=nil; v.vm.pose:play((_x8d0052bdd99ap[12]),1);local z=g.
viewCF; local A=if y then(_x8d0052bdd99ap[13])else(_x8d0052bdd99ap[14]);local B=tonumber(v.cfg.Grenade[A])or
tonumber((e.Game.Throwables or{})[A])or(if y then 0.25 else 0.12);local C=(z.
LookVector+z.UpVector*B).Unit; if x==(_x8d0052bdd99ap[15])then C=z.LookVector; end pcall(
function()d.Throw:FireServer(v.slot,z.Position+z.LookVector*1.2,C,y,w);end);v.mag=
math.max(v.mag-1,0);task.delay(0.45,function()if f.current~=v then return; end v.
vm:setVisible(false);task.delay(0.35,function()if f.current~=v then return; end
local D=f.ammo[v.slot];if D and(D.mag+D.reserve)>0 then v.mag,v.reserve=D.mag,D.
reserve; f.Changed:Fire((_x8d0052bdd99ap[16]));v.vm:setVisible(true);v.vm.pose:play((_x8d0052bdd99ap[17]),1,
function()if f.current==v then v.busy=nil; end end);elseif x==(_x8d0052bdd99ap[10])then v.vm:
setVisible(true);s(v,true);v.vm.pose:play((_x8d0052bdd99ap[17]),1,function()if f.current==v
then v.busy=nil; end end);else v.busy=nil; local E=f.inventory[1];if E and E~=v.name
then f.equip(1);end end end);end);end local function v(w,x)if f.blocked then return;
end if w.kind==(_x8d0052bdd99ap[18])then if x then r(w);end elseif w.kind==(_x8d0052bdd99ap[19])then if x
then if w.busy then return; end local y=f.ammo[w.slot];if not y or(y.mag+y.reserve
)<=0 then if q(w)==(_x8d0052bdd99ap[10])then t(w);end return; end m=os.clock();w.busy=(_x8d0052bdd99ap[20]);w.
basePose=nil; w.vm.pose:play((_x8d0052bdd99ap[21]),1);elseif w.busy==(_x8d0052bdd99ap[20])then u(w);end
end end local w=(_x8d0052bdd99ap[22]);local function x(y
,z,A,B,C,D)local E=Instance.new((_x8d0052bdd99ap[23]));E.Texture=w; E.Color=
ColorSequence.new(D);E.LightInfluence=0.85; E.LightEmission=0; E.Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,z[1]),NumberSequenceKeypoint.
new(0.25,z[2]*0.75),NumberSequenceKeypoint.new(1,z[2])});E.Transparency=
NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(
0.08,0.18),NumberSequenceKeypoint.new(0.7,0.35),NumberSequenceKeypoint.new(1,1)}
);E.Lifetime=NumberRange.new(A[1],A[2]);E.Rate=B; E.Speed=NumberRange.new(C[1],C[2]
);E.SpreadAngle=Vector2.new(180,180);E.Drag=0.9; E.Acceleration=Vector3.new(0.35,
0.22,0.15);E.Rotation=NumberRange.new(0,360);E.RotSpeed=NumberRange.new(-12,12);E.
Shape=Enum.ParticleEmitterShape.Sphere; E.ShapeStyle=Enum.
ParticleEmitterShapeStyle.Volume; E.ZOffset=0; E.Parent=y; return E; end local 
function y(z,A,B)local C=workspace.Terrain; local D=Instance.new((_x8d0052bdd99ap[24]));D.
WorldPosition=z+Vector3.new(0,1.2,0);D.Parent=C; local E=Instance.new((_x8d0052bdd99ap[24])
);E.WorldPosition=z+Vector3.new(0,4.5,0);E.Parent=C; local F=Color3.fromRGB(206,206
,202);local G=x(D,{3,13},{9,14},7,{2,7},F);local H=x(E,{5,16},{11,16},5,{1,5},
Color3.fromRGB(196,196,192));local I=x(D,{0.8,4},{1.2,2.2},26,{7,12},Color3.
fromRGB(226,226,222));I.SpreadAngle=Vector2.new(25,25);I.EmissionDirection=Enum.
NormalId.Top; G:Emit(14);task.delay(0.6,function()H:Emit(10);end);local J=A/22; G.
Size=NumberSequence.new({NumberSequenceKeypoint.new(0,3),NumberSequenceKeypoint.
new(0.25,10*J),NumberSequenceKeypoint.new(1,13*J)});task.delay(math.min(3,B),
function()I.Enabled=false; end);task.delay(B,function()G.Enabled=false; H.Enabled=
false; end);task.delay(B+18,function()D:Destroy();E:Destroy();end);end local function 
z(A,B,C,D,E)local F=workspace.CurrentCamera.CFrame.Position; local G=(F-A).
Magnitude; local H=G/(343/0.28);local I=k.client and k.client.modules.StressFX; if
C==(_x8d0052bdd99ap[25])or C==(_x8d0052bdd99ap[26])or C==(_x8d0052bdd99ap[15])or C==(_x8d0052bdd99ap[27])then j.landed(A);j.play(A,B,C,E);if
I and C~=(_x8d0052bdd99ap[27])then I.blast(A,B*(if C==(_x8d0052bdd99ap[26])then 2.6 else 2.2));end elseif C==
(_x8d0052bdd99ap[28])then h.play(c.Explosion,A,{rolloff=1200,delay=H,pitch=1.6,volume=0.8});
local J=B*1.6; if G<J and I then p.FilterDescendantsInstances={l.Character,
workspace.CurrentCamera,(workspace:FindFirstChild((_x8d0052bdd99ap[29])))};local K=
workspace:Raycast(A,F-A,p)~=nil; local L=(1-G/J)^0.7*(if K then 0.45 else 1);local
M=0; local N=nil; if not K and G<B then local O=workspace.CurrentCamera; local P=O.
CFrame.LookVector:Dot((A-F).Unit);M=math.clamp((1-G/B)*(0.3+0.7*math.max(P,0))*
1.4,0,1);local Q,R=O:WorldToViewportPoint(A);if R then N=Vector2.new(Q.X/O.
ViewportSize.X,Q.Y/O.ViewportSize.Y);end end I.flashbang(M,math.clamp(L,0,1),N);
end elseif C==(_x8d0052bdd99ap[30])then h.play({Id=9116495722,Cut=2.6,Volume=1},A,{rolloff=150
});y(A,B,if type(D)==(_x8d0052bdd99ap[31])then math.clamp(D,1,120)else 35);end end function k.
start(A)k.client=A; f.onAltFire=v; d.Blast.OnClientEvent:Connect(function(B,C,D,E,
F)if typeof(B)==(_x8d0052bdd99ap[32])and type(C)==(_x8d0052bdd99ap[31])then z(B,C,D,E,if typeof(F)==
(_x8d0052bdd99ap[32])then F else nil);end end);i.Began:Connect(function(B)if B~=(_x8d0052bdd99ap[9])or f.
blocked then return; end local C=f.current; if C and q(C)==(_x8d0052bdd99ap[10])and C.busy~=(_x8d0052bdd99ap[20])
then t(C);end end);f.Changed:Connect(function(B)if B~=(_x8d0052bdd99ap[33])then return; end local
C=f.current; if C and q(C)==(_x8d0052bdd99ap[10])then local D=f.ammo[C.slot];s(C,not D or(D.mag+D.
reserve)<=0);end end);A.addHook(function(B)j.update(B);end,true);l.CharacterAdded:
Connect(function()m=nil; local B=f.current; if B and(B.busy==(_x8d0052bdd99ap[20])or B.busy==
(_x8d0052bdd99ap[11]))then B.busy=nil; B.basePose=nil; B.vm:setVisible(true);B.vm.pose:play(
(_x8d0052bdd99ap[17]),1);end end);end return k;