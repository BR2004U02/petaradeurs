-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="cab3a8b63692"
local _x5658a284ea39p={"\006\058\055\047\051\036\037","\004\035\056\005\051\036\032\063\053\051","\003\037\051\036\031\056\038\035\034\005\051\036\032\063\053\051","\014\005\016\009\026\057\053\055\058","\014\005\016\009\023\035\050\063\057","\014\005\016\009\002\062\036\057\033\056","\014\005\016\009\006\063\053\061\035\038\037","\014\005\016\009\002\062\063\036\050\006\051\036\037\057\056","\020\055\037\051\006\055\036\034","\027\057\050\051\058","\030\035\059\055\056\057\063\050","\030\035\059\055\056\057\063\050\004\057\057\034\006\055\036\034","\014\005\016\009\018\057\033\056\051\050","\027\055\056\034\058\051","\000\055\035\058\034","\014\005\016\009\000\055\035\058\034\005\058\057\033\027\057","\056\035\059\052\051\036"};for i,s in ipairs(_x5658a284ea39p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),86))end;_x5658a284ea39p[i]=table.concat(t)end;local a=game:GetService((_x5658a284ea39p[1]));local b=game:GetService((_x5658a284ea39p[2]));local c=
game:GetService((_x5658a284ea39p[3]));local d=script.Parent.Parent; local e=require(
d.Shared.Config);local f=require(script.Parent.WeaponController);local g=require(
script.Parent.CameraController);local h=require(script.Parent.Audio);local i=
require(d.Shared.SoundBank);local j={};j.busy=false; local k=a.LocalPlayer; local l=
nil; local m=RaycastParams.new();m.FilterType=Enum.RaycastFilterType.Exclude; local
n=OverlapParams.new();n.FilterType=Enum.RaycastFilterType.Exclude; local function 
o()local p=e.Game.Vault or{};return{Enabled=p.Enabled~=false,MaxHeight=p.
MaxHeight or 7,VaultHeight=p.VaultHeight or 3.6,Reach=p.Reach or 3.2};end local 
function p(q)local r={q,workspace.CurrentCamera};for s,t in ipairs({(_x5658a284ea39p[4]),
(_x5658a284ea39p[5]),(_x5658a284ea39p[6]),(_x5658a284ea39p[7]),(_x5658a284ea39p[8])})do local u=workspace:
FindFirstChild(t);if u then table.insert(r,u);end end m.FilterDescendantsInstances
=r; n.FilterDescendantsInstances=r; end local function q(r)if not r then return
false; end local s=r.Instance; if s:IsA((_x5658a284ea39p[9]))and(not s.CanCollide or s.
Transparency>=1)then return false; end local t=s:FindFirstAncestorOfClass((_x5658a284ea39p[10])
);if t and t:FindFirstChildOfClass((_x5658a284ea39p[11]))then return false; end return true;
end function j.find()local r=o();local s=k.Character; local t=s and s:
FindFirstChildOfClass((_x5658a284ea39p[11]));local u=s and(s:FindFirstChild(
(_x5658a284ea39p[12])));if not s or not t or not u or t.Health<=0 then return nil;
end if t:GetAttribute((_x5658a284ea39p[13]))or t.Sit then return nil; end p(s);local v=(if
t.RigType==Enum.HumanoidRigType.R6 then math.max(t.HipHeight,2)else t.HipHeight)
+u.Size.Y/2; if t.RigType==Enum.HumanoidRigType.R6 then v=3; end local w=u.
Position-Vector3.new(0,v,0);local x=Vector3.new(-math.sin(g.yaw),0,-math.cos(g.
yaw));local y=x:Cross(Vector3.yAxis).Unit; local z=nil; for A,B in ipairs({0.7,1.4,
2.2,3,3.8})do local C=workspace:Raycast(w+Vector3.new(0,B,0),x*r.Reach,m);if q(C)
and math.abs((C).Normal.Y)<0.5 and(not z or(C).Distance<z.Distance)then z=C; end
end if not z then return nil; end local A=z.Distance; local B=w+x*(A+0.45)+Vector3
.new(0,r.MaxHeight+0.6,0);local C=workspace:Raycast(B,Vector3.new(0,-(r.MaxHeight
+0.6-0.5),0),m);if not q(C)or(C).Normal.Y<0.7 then return nil; end local D=C; local
E=D.Position.Y-w.Y; if E<1.1 or E>r.MaxHeight then return nil; end local F=v*2+0.5;
local G=workspace:Raycast(D.Position+Vector3.new(0,0.1,0),Vector3.new(0,F,0),m);
local H=if G then G.Distance else F; local I=Vector3.new(w.X,D.Position.Y,w.Z)+x*
(A+0.02);if workspace:Raycast(w+Vector3.new(0,E+0.4,0),x*(A+0.6),m)then return
nil; end local J=(_x5658a284ea39p[14]);local K=I+x*1.1+Vector3.new(0,v,0);local L=workspace:
Raycast(I+x*1.1+Vector3.new(0,0.5,0),Vector3.new(0,-1,0),m);if not q(L)then for M
,N in ipairs({0.8,0.5,0.3})do local O=workspace:Raycast(I+x*N+Vector3.new(0,0.5,
0),Vector3.new(0,-1,0),m);if q(O)then K=I+x*(N*0.6)+Vector3.new(0,v,0);break; end
end end if E<=r.VaultHeight then for M,N in ipairs({1.2,1.8,2.4})do local O=I+x*
N+Vector3.new(0,0.4,0);local P=workspace:Raycast(O,Vector3.new(0,-(E+3),0),m);if P
and P.Position.Y<D.Position.Y-0.9 then local Q=Vector3.new(O.X,P.Position.Y,O.Z)
+x*0.9; local R=workspace:GetPartBoundsInBox(CFrame.new(Q+Vector3.new(0,v+0.2,0))
,Vector3.new(1.6,v*2-0.6,1.6),n);if#R==0 then J=(_x5658a284ea39p[15]);K=Q+Vector3.new(0,v,0);end
break; end end end if J==(_x5658a284ea39p[14])and H<v*2-0.3 then return nil; end if J==(_x5658a284ea39p[15])
and H<2.2 then return nil; end return{kind=J,start=u.Position,edge=I,top=D.
Position.Y,land=K,dir=x,right=y,height=E,rootOff=v};end local function r(s,t,u,v,
w)local x=1-w; return s*(x*x*x)+t*(3*x*x*w)+u*(3*x*w*w)+v*(w*w*w);end local 
function s(t)return t*t*(3-2*t);end local function t(u,v,w,x,y)if u<=v or u>=y
then return 0; end if u<w then return s((u-v)/(w-v));end if u<=x then return 1; end
return 1-s((u-x)/(y-x));end local function u(v)local w=workspace:Raycast(v+
Vector3.new(0,0.3,0),Vector3.new(0,-1,0),m);return if w then w.Material else Enum
.Material.Concrete; end function j.run(v)local w=k.Character; local x=(w:
FindFirstChildOfClass((_x5658a284ea39p[11])));local y=(w:FindFirstChild((_x5658a284ea39p[12])));
j.busy=true; f.noFire=true; local z=f.current; local A=v.kind==(_x5658a284ea39p[15]);local B=v.
height; local C=if A then 0.42+B*0.05 else 0.62+B*0.085; local D=v.top; local E=v.
start; local F,G=v.dir,v.right; local H=v.rootOff; local I=E; local J,K,L; if A then
local M=v.edge+F*0.55+Vector3.new(0,H*0.42+0.1,0);J=E:Lerp(M,0.55)+Vector3.new(0,
B*0.18,0);K=M+F*0.45; L=v.land; else J=Vector3.new(E.X,D-H*0.35,E.Z)+F*0.15; K=v.
edge+F*0.25+Vector3.new(0,H*0.55,0);L=v.land; end local M=CFrame.
fromEulerAnglesYXZ(0,g.yaw,0);local N=x:GetState();x:ChangeState(Enum.
HumanoidStateType.Physics);x.AutoRotate=false; local O=v.edge-F*0.08+Vector3.new(0
,0.04,0);local P=O-G*0.42; local Q=O+G*0.3; h.play2D({Id=i.Gear,Volume=0.45,Pitch=
1.05},{group=h.groups.Own});local R=u(O);local S,T=false,false; local U=z and z.vm;
if U then U.handsBusy=true; end local V=os.clock();local W=I; local X; local Y=false;
local function Z()if Y then return; end Y=true; X:Disconnect();j.busy=false; f.
noFire=false; f.vaultRot,f.vaultPos=nil,nil; if U then U.handOverride=nil; U.
handsBusy=false; end j.plant=nil; g.heightOffset=0; g.eyeForward=0; g.extraRot=
Vector3.zero; if x.Parent then x:ChangeState(Enum.HumanoidStateType.Running);y.
AssemblyLinearVelocity=F*(if A then 14 else 6);end end X=b.Heartbeat:Connect(
function()if not y.Parent or x.Health<=0 then Z();return; end local _=workspace:
GetAttribute((_x5658a284ea39p[16]));local aa=math.clamp((os.clock()-V)/C*(if type(_)
==(_x5658a284ea39p[17])and _>0 then _ else 1),0,1);local ab=if A then s(aa)else aa*aa*(3-2*aa)
*0.85+aa*0.15; local ac=r(I,J,K,L,ab);y.CFrame=CFrame.new(ac)*M; y.
AssemblyLinearVelocity=(ac-W)*60; W=ac; local ad=if A then t(aa,0,0.2,0.42,0.6)
else t(aa,0,0.2,0.72,0.92);local ae=if A then t(aa,0,0.2,0.62,0.95)else t(aa,0,
0.18,0.78,1);if U then U.handOverride=if ad>0.001 then{at=P,weight=ad,dir=F}else
nil; end j.plant=if ad>0.001 then{left=P,right=Q,weight=ad,both=not A}else nil; f.
vaultRot=Vector3.new(-18,16,28)*ae; f.vaultPos=Vector3.new(0.22,-0.16,0.16)*ae;
local af=if A then t(aa,0,0.24,0.42,0.78)else t(aa,0,0.22,0.6,0.95);local ag=if A
then t(aa,0.2,0.45,0.6,0.95)else t(aa,0.5,0.7,0.8,1);g.extraRot=Vector3.new(-(if
A then 16 else 12)*af,0,(if A then 7 else 3)*ag);g.eyeForward=(if A then 0.35
else 0.25)*t(aa,0.05,0.4,0.55,0.9);g.heightOffset=-(if A then 0.35 else 0.2)*ag;
if not S and aa>(if A then 0.22 else 0.2)then S=true; h.play2D({Id=i.Steps[1],
Volume=0.55,Pitch=0.75},{group=h.groups.Own,low=3});h.play2D({Id=i.Steps[2],
Volume=0.35,Pitch=0.85},{group=h.groups.Own});g.kick(Vector3.new(if A then-2.2
else-3.2,0,if A then 4.5 else 1.8));end if not A and aa>0.62 and not T then T=
true; h.play2D({Id=i.Steps[3],Volume=0.45,Pitch=0.9},{group=h.groups.Own});g.kick(
Vector3.new(1.6,0,-1.5));end if aa>=1 then if A then h.play2D({Id=i.Steps[math.
random(1,#i.Steps)],Volume=0.7,Pitch=0.95},{group=h.groups.Own,low=4});g.landed(
26);if z and z.motion and z.motion.landed then pcall(function()z.motion:landed(26
);end);end end Z();end end);local aa=workspace:GetAttribute((_x5658a284ea39p[16]));task.
delay((C+0.6)/(if type(aa)==(_x5658a284ea39p[17])and aa>0 then aa else 1),Z);return true; end
function j.try()if j.busy then return true; end local aa=o();if not aa.Enabled
then return false; end local ab=k.Character; local ac=ab and ab:
FindFirstChildOfClass((_x5658a284ea39p[11]));if not ac then return false; end local ad=ac:
GetState();if ad~=Enum.HumanoidStateType.Running and ad~=Enum.HumanoidStateType.
RunningNoPhysics and ad~=Enum.HumanoidStateType.Jumping and ad~=Enum.
HumanoidStateType.Freefall and ad~=Enum.HumanoidStateType.Landed then return
false; end local ae=j.find();if not ae then return false; end return j.run(ae);end
function j.start(aa)l=aa; c.JumpRequest:Connect(function()if j.busy then return;
end j.try();end);end return j;