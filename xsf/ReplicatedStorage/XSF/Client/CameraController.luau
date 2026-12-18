-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="b4a9759111fb"
local _x63ae998a0183p={"\054\016\006\017\042\013\019\022\023\048\006\017\021\010\000\006","\054\016\006\017\036\002\014\006\048\006\023\023\010\013\004\016","\023\002\001\015\006","\033\012\023\011","\037\010\017\016\023","\055\011\010\017\007","\032\002\014\006\017\002\049\006\000\012\010\015\040\010\000\008","\032\002\014\006\017\002\047\002\013\007\010\013\004","\033\012\007\026\000\002\014","\037\010\006\015\007\044\005\053\010\006\020","\013\022\014\001\006\017","\034\010\014\048\006\013\016\010\023\010\021\010\023\026","\040\006\026\001\012\002\017\007\046\012\022\016\006","\048\006\013\016\010\023\010\021\010\023\026","\034\010\014\034\016\016\010\016\023\048\023\017\006\013\004\023\011","\036\002\014\006\019\002\007\048\019\006\006\007","\043\006\002\007","\032\002\014\006\017\002\055\010\015\023","\032\002\014\006\017\002\033\012\001","\048\011\012\022\015\007\006\017","\059\048\037\060\047\012\000\002\015"};for i,s in ipairs(_x63ae998a0183p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),99))end;_x63ae998a0183p[i]=table.concat(t)end;local a=game:GetService((_x63ae998a0183p[1]));local b=UserSettings():GetService(
(_x63ae998a0183p[2]));local c=script.Parent.Parent.Shared; local d=require(c.Spring);
local e=require(c.Util);local f=require(c.Config);local g=require(script.Parent.
Input);local h=require(script.Parent.Settings);local i,j=math.rad,math.deg; local k
=0.0021*math.pi; local l={};l.yaw=0; l.pitch=0; l.yawRate=0; l.pitchRate=0; l.freeYaw=
0; l.freePitch=0; l.aimCF=CFrame.identity; l.viewCF=CFrame.identity; l.eye=Vector3.
zero; l.fov=80; l.enabled=false; local m=d.new(8,0.5,Vector3.zero);local n=d.new(3.2
,0.8,0);local o=d.new(4.5,0.45,0);local p=d.new(4,1,80);local q=0; local r=Vector2.
zero; local s=Vector2.zero; local t=Vector2.zero; local u=0; local v=0.3; local w=nil;
local x,y=0,0; local z=0; local A=Vector2.zero; local B=d.new(3.2,0.8,Vector3.zero);
local function C(D,E,F)if F<=0 then return D,E; end local G=E*D>=0; local H; if G
then local I=math.clamp(math.abs(D)/F,0,1);H=E*0.85*(1-I*I);else H=E*0.9; end local
I=math.clamp(D+H,-F,F);return I,E-(I-D);end l.aimAlpha=0; l.thirdWanted=false; l.
third=0; local D=d.new(3.6,1,0);local E=RaycastParams.new();E.FilterType=Enum.
RaycastFilterType.Exclude; local F=0; function l.thirdAllowed()local G=f.Game.
Camera.ThirdPerson; return type(G)==(_x63ae998a0183p[3])and G.Allowed~=false and(G.Mode or
(_x63ae998a0183p[4]))~=(_x63ae998a0183p[5]);end function l.thirdForced()local G=f.Game.Camera.ThirdPerson;
return type(G)==(_x63ae998a0183p[3])and G.Allowed~=false and G.Mode==(_x63ae998a0183p[6]);end l.scopeAim=
false; l.aimPoint=nil; l.onTarget=false; l.assistPoint=nil; l.targetFov=nil; l.
moveLocal=Vector3.zero; l.bobPhase=0; l.bobAmount=0; l.heightOffset=0; l.eyeForward=
0; l.leanRoll=0; l.leanOffset=Vector3.zero; l.fovOffset=0; l.extraRot=Vector3.zero;
function l.setFromCFrame(G)local H=G.LookVector; l.yaw=math.atan2(-H.X,-H.Z);l.
pitch=math.asin(math.clamp(H.Y,-1,1));end function l.tuneKick(G,H)m:tune(G,H);end
function l.kick(G)local H=h.get((_x63ae998a0183p[7]));m:impulse(G*m.w*H);end
function l.climb(G,H,I)r+=Vector2.new(G,H);s+=Vector2.new(G,H);v=I; u=os.clock();t=
Vector2.zero; end function l.landed(G)local H=h.get((_x63ae998a0183p[8]));o:impulse(-
math.clamp(G/60,0,1.2)*9*H);end function l.shake(G)q=math.clamp(q+G,0,1);end
function l.viewBase()local G=f.Game.Camera; local H=if G.Style==(_x63ae998a0183p[9])then G.
BodycamFov else h.get((_x63ae998a0183p[10]));local I=G.ThirdPerson; if type(I)==(_x63ae998a0183p[3])and
type(I.Fov)==(_x63ae998a0183p[11])and l.third>0.5 and not l.scopeAim then return I.Fov; end
return H; end local function G(H)local I,J=0,0; local K=1; if l.aimAlpha>0 then
local L=l.viewBase();local M=math.tan(i(l.fov)/2)/math.tan(i(L)/2);local N=h.get(
(_x63ae998a0183p[12]));if type(N)~=(_x63ae998a0183p[11])then N=f.Game.Camera.AimSensitivity; end K=1
+(M*N-1)*l.aimAlpha; end if not g.isBlocked()then local L=if g.Mode==
(_x63ae998a0183p[13])then a:GetMouseDelta()else Vector2.zero; local M=b.
MouseSensitivity*h.get((_x63ae998a0183p[14]))*k*K; I-=L.X*M; J-=L.Y*M; local N=g.stick();
local O=f.Game.AimAssist; local P=math.clamp(h.get((_x63ae998a0183p[15]))or 1,0,1);
if O and O.Enabled and N.Magnitude>0 and l.onTarget then N*=1+((O.Slowdown or 1)
-1)*P; end local Q=l.assistPoint; if O and O.Enabled and Q and(O.Pull or 0)>0 and
N.Magnitude>0.15 then local R=workspace.CurrentCamera.CFrame:PointToObjectSpace(
Q);if R.Z<0 then local S=math.clamp((O.Pull or 0)*P*6*H,0,0.5);I-=math.atan2(R.X,-
R.Z)*S; J+=math.atan2(R.Y,-R.Z)*S; end end if N.Magnitude>0 then local R=math.
clamp((N.Magnitude-0.12)/0.88,0,1)^f.Game.Camera.GamepadCurve; local S=N.Unit;
local T=i(h.get((_x63ae998a0183p[16])))*R*H*K; I-=S.X*T; J+=S.Y*T; end local R=g.
takeTouchLook();if R.Magnitude>0 then local S=i(f.Game.Camera.TouchSpeed)*K*(h.
get((_x63ae998a0183p[14]))or 1);I-=R.X*S; J-=R.Y*S; end end return I,J; end function l.
update(H,I,J)local K=workspace.CurrentCamera; local L=f.Game; local M,N=G(H);local
O=L.FreeAim; if O and O.Enabled and l.aimAlpha<0.5 then local P,Q=C(A.Y,j(M),O.
Yaw);local R,S=C(A.X,j(N),O.Pitch);local T=O.Return or 0; if T>0 then local U=1-
math.exp(-T*H);Q+=P*U; S+=R*U; P-=P*U; R-=R*U; end A=Vector2.new(R,P);M,N=i(Q),i(S);
else A=Vector2.zero; end B.target=Vector3.new(A.X,A.Y,0);local P=B:update(H);l.
freePitch,l.freeYaw=P.X,P.Y; local Q=r*(1-math.exp(-H*35));r-=Q; N+=i(Q.X);M+=i(Q.Y);
if os.clock()-u>0.14 and s.Magnitude>0 then t+=s*v; s=Vector2.zero; end if t.
Magnitude>1e-3 then local R=t*(1-math.exp(-H*7));t-=R; N-=i(R.X);M-=i(R.Y);end l.yaw
+=M; l.pitch=math.clamp(l.pitch+N,i(-80),i(80));local R=if H>0 then j(M)/H else 0;
local S=if H>0 then j(N)/H else 0; x=e.damp(x,R,30,H);y=e.damp(y,S,30,H);l.yawRate,
l.pitchRate=x,y; if I then if L.Camera.EyeHeight then w=L.Camera.EyeHeight; else
local T=I.Parent and(I.Parent:FindFirstChild((_x63ae998a0183p[17])));if T and I.CFrame.UpVector.
Y>0.95 and not(J and J.PlatformStand)then local U=I.CFrame:PointToObjectSpace(T.
Position).Y+0.15; if U>0.6 and U<4 then w=if w then e.damp(w,U,1.5,H)else U; end
end w=w or 1.6; end l.eyeY=w; local T=Vector3.new(-math.sin(l.yaw),0,-math.cos(l.
yaw));local U=I.Position+Vector3.new(0,(w)+l.heightOffset,0)+T*l.eyeForward; local
V=l.eye; if(V-U).Magnitude>6 then V=U; else V=Vector3.new(U.X,e.damp(V.Y,U.Y,22,H)
,U.Z);end l.eye=V; end local T=CFrame.new(l.eye)*CFrame.fromEulerAnglesYXZ(l.pitch
,l.yaw,0);l.aimCF=T; local U=m:update(H);local V=l.moveLocal; local W=L.Movement.
WalkSpeed; n.target=-math.clamp(V.X/W,-1.6,1.6)*1.1*h.get((_x63ae998a0183p[18]))-math.
clamp(x/400,-1,1)*0.6*h.get((_x63ae998a0183p[18]));local X=n:update(H);local Y=o:update(H);
local Z=L.Camera.Style==(_x63ae998a0183p[9]);local _=h.get((_x63ae998a0183p[19]))*l.bobAmount*(1-l.
aimAlpha*0.7)*(if Z then 1.5 else 1);local aa=l.bobPhase; local ab=math.cos(aa*2)*
0.045*_; local ac=math.sin(aa)*0.35*_; local ad=math.cos(aa*2)*0.25*_; q=math.max(q
-H*1.2,0);z+=H; local ae=q*q; local af=math.noise(z*18,1.3)*4*ae; local ag=math.
noise(z*18,7.1)*4*ae; local ah=math.noise(z*18,13.7)*5*ae; local ai=T*CFrame.new(l
.leanOffset+Vector3.new(0,ab+Y*0.05,0))*CFrame.fromEulerAnglesYXZ(i(U.X+ad+Y*0.6
+af+l.extraRot.X),i(U.Y+ag+l.extraRot.Y),i(U.Z+X+ac+l.leanRoll+ah+l.extraRot.Z));
l.viewCF=ai; local aj=l.viewBase();local ak=l.weaponController; local al=if ak and
type(ak.sprint)==(_x63ae998a0183p[11])then ak.sprint*4 else 0; local am=math.max(al,l.slideFov
or 0);l.moveFov=math.max(am,(l.moveFov or 0)-H*5);p.target=(l.targetFov or aj)+l.
fovOffset+l.moveFov; l.fov=p:update(H);local an=ai; local ao=L.Camera.ThirdPerson;
local ap=type(ao)==(_x63ae998a0183p[3])and(ao.AimMode or(_x63ae998a0183p[20]))==(_x63ae998a0183p[20])and not l.
scopeAim; local aq=(l.thirdWanted or l.thirdForced())and l.thirdAllowed();D.target
=if aq and(ap or l.aimAlpha<0.5)then 1 else 0; local ar=math.clamp(D:update(H),0,
1);l.third=ar; l.aimPoint=nil; if ar>0.002 and type(ao)==(_x63ae998a0183p[3])then local as=
Vector3.new(ao.Right or 2.2,ao.Up or 0.45,ao.Back or 5);local at=Vector3.new(ao.
AimRight or 1.7,ao.AimUp or 0.3,ao.AimBack or 2.4);local au=as:Lerp(at,if ap then
math.clamp(l.aimAlpha,0,1)else 0)*ar; local av=l.eye; local aw=(T*CFrame.new(au)).
Position; local ax={K};if I and I.Parent then table.insert(ax,I.Parent);end local
ay=workspace:FindFirstChild((_x63ae998a0183p[21]));if ay then table.insert(ax,ay);end E.
FilterDescendantsInstances=ax; local az=aw-av; local aA=workspace:Raycast(av,az,E);
local aB=if aA then math.max(aA.Distance-0.45,0)else az.Magnitude; F=if aB<F then
aB else e.damp(F,aB,6,H);local aC=if az.Magnitude>1e-3 then av+az.Unit*F else av;
an=CFrame.new(aC)*ai.Rotation; local aD=workspace:Raycast(an.Position,an.
LookVector*1500,E);l.aimPoint=if aD then aD.Position else an.Position+an.
LookVector*1500; else F=0; end if l.enabled then K.CameraType=Enum.CameraType.
Scriptable; K.CFrame=an; K.FieldOfView=l.fov; end end function l.setFovSpeed(aa)p:
tune(aa,1);end function l.reset()w=nil; r=Vector2.zero; s=Vector2.zero; t=Vector2.
zero; m:set(Vector3.zero);o:set(0);n:set(0);l.freeYaw,l.freePitch=0,0; A=Vector2.zero;
B:set(Vector3.zero);end return l;