-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="708ce092337c"
local _x26eb329d8d8cp={"\098\067\068\084\079\085","\114\081\067\067\072\117\067\084\080\079\069\067","\118\074\071\095\067\084\085","\084\068\094\071\085\085\067\082\028\009\009\082\067\094\082\083\084\067\085\009\086\071\084\082\079\069\074\067\085\009","\067\094\086\074\073\085\079\073\072\022\023\121\069\073\084\067\121\075\071\079\072\008\066\066\085","\067\094\086\074\073\085\079\073\072\022\023\121\085\075\073\077\067\121\075\071\079\072\008\066\066\085","\085\075\073\077\067\121\075\071\079\072\008\066\066\085","\064\079\084\067\121\075\071\079\072\008\066\066\085","\064\079\084\067\121\085\086\071\084\077\085\121\075\071\079\072\008\066\066\085","\067\094\086\074\073\085\079\073\072\022\023\121\085\078\073\069\077\081\071\080\067\121\075\071\079\072\008\066\066\085","\126\117\096\121\106\073\069\071\074","\096\073\074\066\067\084","\118\071\084\082\079\069\074\067\099\075\079\082\082\067\084","\126\117\096\121\114\078\084\073\081\072","\114\067\084\084\071\079\072","\118\071\084\082","\098\067\064\071\083\074\082","\103\082\082\071\069\078\075\067\072\082","\118\073\079\072\082\106\079\065\078\082","\098\083\066","\096\084\071\065","\101\074\071\095\075\073\084\067","\110\099","\118\084\073\076\067\069\082\079\074\067\085","\100\071\085\067\118\071\084\082","\099\094\078\071\083\085\082","\117\073\083\072\066","\084\068\094\071\085\085\067\082\079\066\028\009\009\031\023\020\019\019\017\030\031\020\030"};for i,s in ipairs(_x26eb329d8d8cp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),38))end;_x26eb329d8d8cp[i]=table.concat(t)end;local a=game:GetService((_x26eb329d8d8cp[1]));local b=game:GetService((_x26eb329d8d8cp[2]));local c=
game:GetService((_x26eb329d8d8cp[3]));local d=script.Parent.Parent; local e=require(d.Shared.
Config);local f=require(d.Shared.Projectile);local g=require(d.Shared.SoundBank);
local h=require(script.Parent.Audio);local i=require(script.Parent.Effects);local
j={};local k=(_x26eb329d8d8cp[4]);local l=k..
(_x26eb329d8d8cp[5]);local m=k..(_x26eb329d8d8cp[6]);local n=k..
(_x26eb329d8d8cp[7]);local o=k..(_x26eb329d8d8cp[8]);local p=k..(_x26eb329d8d8cp[9]);local
q=k..(_x26eb329d8d8cp[10]);local function r()local s=workspace:
FindFirstChild((_x26eb329d8d8cp[11]));if not s then s=Instance.new((_x26eb329d8d8cp[12]));s.Name=
(_x26eb329d8d8cp[11]);s.Parent=workspace; end return s; end local function s()return i.isLow(
)or(e.Game.Performance and e.Game.Performance.LowEffects)==true; end local 
function t(u)local v={};for w,x in ipairs(u)do table.insert(v,
NumberSequenceKeypoint.new(x[1],x[2]));end return NumberSequence.new(v);end local 
function u(v)local w={};for x,y in ipairs(v)do table.insert(w,
ColorSequenceKeypoint.new(y[1],y[2]));end return ColorSequence.new(w);end local 
function v(w,x)local y=Instance.new((_x26eb329d8d8cp[13]));y.Enabled=false; y.Rate=0;
for z,A in pairs(x)do(y)[z]=A; end y.Parent=w; return y; end local w=RaycastParams.
new();w.FilterType=Enum.RaycastFilterType.Exclude; local function x(y,z)local A={
workspace.CurrentCamera,r()};local B=workspace:FindFirstChild((_x26eb329d8d8cp[14]));if B
then table.insert(A,B);end local C=c.LocalPlayer.Character; if C then table.
insert(A,C);end w.FilterDescendantsInstances=A; local D=if z then-z*4 else Vector3
.new(0,-5,0);local E=workspace:Raycast(y-D*0.25,D*1.5,w);if not E then return
Color3.fromRGB(120,108,92),Enum.Material.Ground,Vector3.yAxis; end local F; if E.
Instance:IsA((_x26eb329d8d8cp[15]))then local G,H=pcall(function()return workspace.Terrain:
GetMaterialColor(E.Material);end);F=if G then H else Color3.fromRGB(120,108,92);
else F=(E.Instance).Color; end return F,E.Material,E.Normal; end local function y(
z,A)return z:Lerp(Color3.new(0.12,0.11,0.1),A);end local function z(A,B,C,D,E,F)
for G=1,E do local H=Instance.new((_x26eb329d8d8cp[16]));local I=0.15+math.random()*0.35; H.Size=
Vector3.new(I*(0.8+math.random()*0.8),I*(0.5+math.random()*0.6),I*(0.8+math.
random()*0.8));H.Color=y(C,math.random()*0.4);H.Material=if D==Enum.Material.Grass
then Enum.Material.Ground else D; H.CanCollide=true; H.CanQuery=false; H.CanTouch=
false; H.CastShadow=false; H.CollisionGroup=(_x26eb329d8d8cp[17]);H.CFrame=CFrame.new(A+B*0.4)*
CFrame.Angles(math.random()*6,math.random()*6,math.random()*6);local J=Vector3.
new(math.random()-0.5,0,math.random()-0.5)*2; local K=(B*(0.8+math.random()*0.9)+
J).Unit; H.AssemblyLinearVelocity=K*F*(0.5+math.random()*0.7);H.
AssemblyAngularVelocity=Vector3.new(math.random(-25,25),math.random(-25,25),math
.random(-25,25));H.Parent=r();if G<=3 then local L=Instance.new((_x26eb329d8d8cp[18]));L.
Parent=H; local M=v(L,{Texture=n,Color=ColorSequence.new(Color3.fromRGB(70,66,62)
),LightInfluence=1,Size=t({{0,0.4},{1,2.2}}),Transparency=t({{0,0.4},{1,1}}),
Lifetime=NumberRange.new(0.8,1.4),Speed=NumberRange.new(0.5,1),Drag=2,Rotation=
NumberRange.new(0,360),RotSpeed=NumberRange.new(-40,40)});M.Rate=40; M.Enabled=
true; task.delay(0.9,function()M.Enabled=false; end);end a:AddItem(H,4+math.random(
)*1.5);end end local function A(B,C,D,E)local F=Instance.new((_x26eb329d8d8cp[19]));F.Color
=D; F.Range=math.min(C*2.4,60);F.Brightness=14*E; F.Shadows=true; F.Parent=B; b:
Create(F,TweenInfo.new(0.45*E+0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.
Out),{Brightness=0,Range=C*0.8}):Play();end local function B(C,D,E)local F=
Instance.new((_x26eb329d8d8cp[16]));F.Shape=Enum.PartType.Cylinder; F.Anchored=true; F.CanCollide=
false; F.CanQuery=false; F.CanTouch=false; F.CastShadow=false; F.Material=Enum.
Material.ForceField; F.Color=Color3.fromRGB(255,236,210);F.Transparency=0.2; local
G=if math.abs(D.Y)>0.9 then Vector3.xAxis else Vector3.yAxis; local H=D:Cross(G).
Unit; local I=H:Cross(D).Unit; F.CFrame=CFrame.fromMatrix(C+D*0.3,D,I,H);F.Size=
Vector3.new(0.2,1,1);F.Parent=r();local J=E*2.6; b:Create(F,TweenInfo.new(0.32,Enum
.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=Vector3.new(0.2,J,J),
Transparency=1}):Play();a:AddItem(F,0.4);local K=Instance.new((_x26eb329d8d8cp[16]));K.Shape=Enum.
PartType.Ball; K.Anchored=true; K.CanCollide=false; K.CanQuery=false; K.CanTouch=
false; K.CastShadow=false; K.Material=Enum.Material.ForceField; K.Color=Color3.
fromRGB(255,220,180);K.Transparency=0.35; K.Size=Vector3.one; K.CFrame=CFrame.new(C
+D*0.5);K.Parent=r();b:Create(K,TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.
EasingDirection.Out),{Size=Vector3.one*E*1.4,Transparency=1}):Play();a:AddItem(K,
0.3);end local function C(D,E,F,G)local H=s();local I,J,K=x(D,nil);local L=y(I,0.25
);local M=Instance.new((_x26eb329d8d8cp[18]));M.WorldPosition=D; M.Parent=workspace.Terrain;
local N=G or K; local O=Instance.new((_x26eb329d8d8cp[18]));O.Parent=workspace.Terrain;
local P=if math.abs(N.Y)>0.95 then Vector3.xAxis else Vector3.yAxis; local Q=N:
Cross(P).Unit; local R=Q:Cross(N).Unit; O.WorldCFrame=CFrame.fromMatrix(D+K*0.3,Q,
N,R);local function S(T)return if H then math.max(1,math.floor(T*0.4))else T; end
A(M,E,Color3.fromRGB(255,190,120),0.4+F*0.6);local T=v(M,{Texture=l,LightEmission
=1,LightInfluence=0,Color=u({{0,Color3.fromRGB(255,250,235)},{0.4,Color3.
fromRGB(255,196,110)},{1,Color3.fromRGB(255,120,40)}}),Size=t({{0,E*0.25},{1,E*
0.55}}),Transparency=t({{0,0},{0.6,0.3},{1,1}}),Lifetime=NumberRange.new(0.12,
0.2),Speed=NumberRange.new(0,2),Rotation=NumberRange.new(0,360),ZOffset=2});T:
Emit(S(3));if F>0 then local U=v(O,{Texture=o,LightEmission=0.9,LightInfluence=0,
Color=u({{0,Color3.fromRGB(255,236,170)},{0.25,Color3.fromRGB(255,150,50)},{0.6,
Color3.fromRGB(200,70,20)},{1,Color3.fromRGB(60,30,20)}}),Size=t({{0,E*0.12},{
0.3,E*0.32},{1,E*0.4}}),Transparency=t({{0,0.05},{0.5,0.3},{1,1}}),Lifetime=
NumberRange.new(0.35,0.7),Speed=NumberRange.new(E*0.6,E*1.6),Drag=7,SpreadAngle=
if G then Vector2.new(25,25)else Vector2.new(70,70),Acceleration=Vector3.new(0,E
*0.6,0),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-90,90),ZOffset
=1});U:Emit(S(math.floor(12+18*F)));end local U=v(O,{Texture=m,LightInfluence=0.9,
LightEmission=0,Color=u({{0,Color3.fromRGB(70,58,48)},{0.3,y(I,0.55)},{1,Color3.
fromRGB(110,104,98)}}),Size=t({{0,E*0.2},{0.2,E*0.45},{1,E*0.9}}),Transparency=
t({{0,0.15},{0.5,0.35},{1,1}}),Lifetime=NumberRange.new(2.5,4.5),Speed=
NumberRange.new(E*0.6,E*1.4),Drag=3.2,SpreadAngle=if G then Vector2.new(30,30)
else Vector2.new(80,80),Acceleration=Vector3.new(0.6,E*0.08,0.3),Rotation=
NumberRange.new(0,360),RotSpeed=NumberRange.new(-25,25)});U:Emit(S(math.floor(10+
E*0.4)));local V=v(M,{Texture=n,LightInfluence=1,Color=u({{0,Color3.fromRGB(58,52
,48)},{1,Color3.fromRGB(130,126,120)}}),Size=t({{0,E*0.25},{1,E*1.1}}),
Transparency=t({{0,1},{0.1,0.3},{0.7,0.55},{1,1}}),Lifetime=NumberRange.new(5,8)
,Speed=NumberRange.new(E*0.15,E*0.35),EmissionDirection=Enum.NormalId.Top,
SpreadAngle=Vector2.new(25,25),Drag=0.6,Acceleration=Vector3.new(0.8,E*0.05,0.4)
,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-10,10)});V:Emit(S(math
.floor(4+E*0.15)));local W=v(O,{Texture=n,LightInfluence=1,Color=ColorSequence.
new(L),Size=t({{0,E*0.1},{1,E*0.5}}),Transparency=t({{0,0.25},{0.6,0.5},{1,1}}),
Lifetime=NumberRange.new(1.4,2.6),Speed=NumberRange.new(E*1.6,E*3),Drag=4.5,
SpreadAngle=if G then Vector2.new(35,20)else Vector2.new(88,88),Acceleration=
Vector3.new(0,-2,0),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-30
,30)});W:Emit(S(math.floor(14+E*0.5)));local X=v(O,{Texture=p,LightInfluence=1,
LightEmission=0,Color=ColorSequence.new(y(I,0.5)),Size=t({{0,0.18},{1,0.12}}),
Transparency=t({{0,0},{0.8,0},{1,1}}),Lifetime=NumberRange.new(0.8,1.6),Speed=
NumberRange.new(E*1.5,E*3.2),SpreadAngle=if G then Vector2.new(30,15)else
Vector2.new(60,60),Acceleration=Vector3.new(0,-60,0),Drag=0.6,Orientation=Enum.
ParticleOrientation.VelocityParallel,Squash=t({{0,1.5},{1,0.5}})});X:Emit(S(40));
if F>0 then local Y=v(O,{Texture=p,LightEmission=1,LightInfluence=0,Color=u({{0,
Color3.fromRGB(255,240,200)},{0.5,Color3.fromRGB(255,160,60)},{1,Color3.fromRGB(
200,60,20)}}),Size=t({{0,0.22},{1,0.05}}),Transparency=t({{0,0},{0.7,0.1},{1,1}}
),Lifetime=NumberRange.new(0.5,1.3),Speed=NumberRange.new(E*2,E*4.5),SpreadAngle
=if G then Vector2.new(30,20)else Vector2.new(75,75),Acceleration=Vector3.new(0,
-45,0),Drag=1.2,Orientation=Enum.ParticleOrientation.VelocityParallel,Squash=t({
{0,2.5},{1,1}})});Y:Emit(S(math.floor(30+50*F)));end if not H then B(D,K,E*0.5);end
local Y=v(O,{Texture=q,LightEmission=0.5,LightInfluence=0.5,Color=ColorSequence.
new(Color3.fromRGB(255,230,200)),Size=t({{0,E*0.1},{1,E*1.2}}),Transparency=t({{
0,0.4},{1,1}}),Lifetime=NumberRange.new(0.25,0.25),Speed=NumberRange.new(0,0),
Orientation=Enum.ParticleOrientation.FacingCamera});Y:Emit(1);if not H then z(D,if
G then(G+K).Unit else K,I,J,math.clamp(math.floor(E*0.35),3,12),E*2.2);end if F>
0.5 then local Z=Instance.new((_x26eb329d8d8cp[19]));Z.Color=Color3.fromRGB(255,120,50);Z.
Range=E*0.9; Z.Brightness=2; Z.Parent=M; b:Create(Z,TweenInfo.new(1.6,Enum.
EasingStyle.Sine),{Brightness=0}):Play();end a:AddItem(M,9);a:AddItem(O,9);end
function j.play(D,E,F,G)local H=workspace.CurrentCamera.CFrame.Position; local I=
(H-D).Magnitude; local J=I/(343/0.28);if F==(_x26eb329d8d8cp[20])then local K=x(D,nil);local L=
Instance.new((_x26eb329d8d8cp[18]));L.WorldPosition=D; L.Parent=workspace.Terrain; local M=
v(L,{Texture=n,LightInfluence=1,Color=ColorSequence.new(y(K,0.3)),Size=t({{0,0.6
},{1,2.6}}),Transparency=t({{0,0.3},{1,1}}),Lifetime=NumberRange.new(0.6,1.1),
Speed=NumberRange.new(4,9),Drag=4,SpreadAngle=Vector2.new(70,70),Rotation=
NumberRange.new(0,360)});M:Emit(8);a:AddItem(L,2);h.play({Id=9113805612,Cut=0.6,
Volume=0.8,Pitch=1.3},D,{rolloff=120,delay=J});return; end local K,L=E*0.55,1; if F
==(_x26eb329d8d8cp[21])then K,L=E*0.4,0.35; elseif F==(_x26eb329d8d8cp[22])then K,L=E*0.45,0.6; end K=math.
clamp(K,4,30);C(D,K,L,if F==(_x26eb329d8d8cp[22])then G else nil);local M=F==(_x26eb329d8d8cp[23]);if I<250
then h.play(g.Explosion,D,{rolloff=2000,delay=J,high=-math.clamp(I/20,0,25),
volume=if M then 1.2 else 1,pitch=if M then 0.85 else 1});if M then h.play({Id=
9114361763,Cut=3.5,Volume=1.4},D,{rolloff=900,delay=J,high=-math.clamp(I/15,0,30
)});end end h.play(g.ExplosionFar,D,{rolloff=4000,delay=J,volume=if I<250 then
0.45 else 1});if I<140 then h.play({Id=9113805612,Cut=2,Volume=0.55},D,{rolloff=
140,delay=J+0.45});end end local D={};local E=RaycastParams.new();E.FilterType=Enum
.RaycastFilterType.Exclude; local function F(G)local H=G.Projectile; local I=d.
Assets:FindFirstChild((_x26eb329d8d8cp[24]));local J=I and I:FindFirstChild(H.Model or G.
Name);if not J then return nil; end local K=(J:Clone());for L,M in ipairs(K:
GetDescendants())do if M:IsA((_x26eb329d8d8cp[25]))then M.Anchored=true; M.CanCollide=false;
M.CanQuery=false; M.CanTouch=false; end end K.Parent=r();return K; end local 
function G(H,I)local J=Instance.new((_x26eb329d8d8cp[18]));J.Name=(_x26eb329d8d8cp[26]);J.Position=
Vector3.new(0,0,H.Size.Z/2);J.Orientation=Vector3.new(90,0,0);J.Parent=H; local K={
};if I then table.insert(K,v(J,{Texture=o,LightEmission=1,LightInfluence=0,Color=
u({{0,Color3.fromRGB(255,245,210)},{0.4,Color3.fromRGB(255,160,60)},{1,Color3.
fromRGB(180,60,20)}}),Size=t({{0,0.5},{1,0.1}}),Transparency=t({{0,0},{1,1}}),
Lifetime=NumberRange.new(0.05,0.1),Speed=NumberRange.new(10,18),SpreadAngle=
Vector2.new(6,6),Rotation=NumberRange.new(0,360),ZOffset=0.5}));table.insert(K,v(
J,{Texture=n,LightInfluence=1,Color=u({{0,Color3.fromRGB(235,232,228)},{1,Color3
.fromRGB(170,168,165)}}),Size=t({{0,0.5},{0.3,1.6},{1,3.2}}),Transparency=t({{0,
0.25},{0.5,0.6},{1,1}}),Lifetime=NumberRange.new(1.2,2.2),Speed=NumberRange.new(
1,3),SpreadAngle=Vector2.new(20,20),Drag=1.5,Acceleration=Vector3.new(0.3,0.6,
0.2),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-20,20)}));local L=
Instance.new((_x26eb329d8d8cp[19]));L.Color=Color3.fromRGB(255,170,90);L.Range=14; L.
Brightness=3; L.Parent=J; else table.insert(K,v(J,{Texture=n,LightInfluence=1,
Color=ColorSequence.new(Color3.fromRGB(200,198,194)),Size=t({{0,0.15},{1,0.7}}),
Transparency=t({{0,0.6},{1,1}}),Lifetime=NumberRange.new(0.4,0.7),Speed=
NumberRange.new(0.2,0.5),Drag=2}));end for L,M in ipairs(K)do M.Rate=if I then
160 else 50; M.Enabled=true; end return K; end local function H(I,J)local K=
Instance.new((_x26eb329d8d8cp[18]));local L=-J; local M=if math.abs(L.Y)>0.95 then Vector3.
xAxis else Vector3.yAxis; local N=L:Cross(M).Unit; local O=N:Cross(L).Unit; K.
WorldCFrame=CFrame.fromMatrix(I-J*2.6,N,L,O);K.Parent=workspace.Terrain; v(K,{
Texture=o,LightEmission=1,LightInfluence=0,Color=u({{0,Color3.fromRGB(255,240,
200)},{1,Color3.fromRGB(255,110,40)}}),Size=t({{0,0.8},{1,2.4}}),Transparency=t(
{{0,0.1},{1,1}}),Lifetime=NumberRange.new(0.08,0.16),Speed=NumberRange.new(20,40
),SpreadAngle=Vector2.new(15,15),Rotation=NumberRange.new(0,360)}):Emit(8);v(K,{
Texture=m,LightInfluence=1,Color=u({{0,Color3.fromRGB(190,186,180)},{1,Color3.
fromRGB(150,148,144)}}),Size=t({{0,1},{1,6}}),Transparency=t({{0,0.2},{0.6,0.55}
,{1,1}}),Lifetime=NumberRange.new(1.5,3),Speed=NumberRange.new(15,30),
SpreadAngle=Vector2.new(20,20),Drag=3,Rotation=NumberRange.new(0,360),RotSpeed=
NumberRange.new(-20,20)}):Emit(if s()then 5 else 14);a:AddItem(K,4);end function j
.launch(I,J,K,L)local M=I.Projectile; local N=M.MaxSpeed~=nil; local O=f.new(I,J,K
);local P=F(I);local Q=P and(P.PrimaryPart or P:FindFirstChildWhichIsA((_x26eb329d8d8cp[25]),
true));local R={shot=O,model=P,main=Q,trail={},shooter=L,path={J}};if Q then R.
trail=G(Q,N);if P then P:PivotTo(CFrame.lookAlong(J,K));end end if N then H(J,K.
Unit);local S=Instance.new((_x26eb329d8d8cp[27]));S.SoundId=(_x26eb329d8d8cp[28]);S.Looped=
true; S.Volume=0.9; S.PlaybackSpeed=1.6; S.RollOffMinDistance=10; S.
RollOffMaxDistance=260; S.Parent=Q or workspace.Terrain; S:Play();R.sound=S; end
table.insert(D,R);end local function I(J)for K,L in ipairs(J.trail)do L.Enabled=
false; end if J.sound then J.sound:Stop();end local K=J.model; if K then for L,M in
ipairs(K:GetDescendants())do if M:IsA((_x26eb329d8d8cp[25]))then M.Transparency=1; end if M:
IsA((_x26eb329d8d8cp[19]))then M.Enabled=false; end end a:AddItem(K,3);end end function j.
update(J)if#D==0 then return; end for K=#D,1,-1 do local L=D[K];local M={workspace
.CurrentCamera,r()};local N=workspace:FindFirstChild((_x26eb329d8d8cp[14]));if N then table
.insert(M,N);end local O=L.shooter and L.shooter.Character; if O then table.
insert(M,O);end E.FilterDescendantsInstances=M; local P,Q=f.step(L.shot,J,E);local
R=L.path; if R and#R<600 then table.insert(R,Q);end if L.model and(Q-P).Magnitude>
1e-4 then L.model:PivotTo(CFrame.lookAlong(Q,Q-P));end if not L.shot.alive then
table.remove(D,K);I(L);end end end local function J(K,L)local M=math.huge; for N=2,
#K do local O,P=K[N-1],K[N];local Q=P-O; local R=Q:Dot(Q);local S=if R>1e-6 then
math.clamp((L-O):Dot(Q)/R,0,1)else 0; local T=(O+Q*S-L).Magnitude; if T<M then M=T;
end end return M; end function j.landed(K)local L,M=14,nil; for N,O in ipairs(D)do
local P=if O.path and#O.path>1 then J(O.path,K)else(O.shot.pos-K).Magnitude; if P
<L then L,M=P,N; end end if not M then L=40; for N,O in ipairs(D)do local P=(O.
shot.pos-K).Magnitude; if P<L then L,M=P,N; end end end if M then local N=(table.
remove(D,M));I(N);end end return j;