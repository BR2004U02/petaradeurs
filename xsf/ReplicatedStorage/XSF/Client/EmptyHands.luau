-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="74b8db46b0e4"
local _x24e7c08749a4p={"\109\074\087\080\069\074\071\065","\124\119\098\123\108\069\074\064\087","\098\075\072\064\065\086","\127\124\119\098\121\004\065\073\084\080\093\004\076\069\074\064\087\030\004","\118","\104","\124\119\098\123\096\075\083\074\065\064","\116\086\075\074\065","\076\069\074\064\087\030\004"};for i,s in ipairs(_x24e7c08749a4p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),36))end;_x24e7c08749a4p[i]=table.concat(t)end;local a=script.Parent.Parent; local b=require(a.Shared.Config);local c=require(
script.Parent.WeaponController);local d=require(script.Parent.CameraController);
local e={};local f=nil; local g=nil; local h=false; local i=0; local j=0; local k=0;
local l=0; local m=0; local n=Vector2.zero; local o=nil; local p,q=Vector3.new(1,-
2.4,-1),Vector3.new(-1,-2.4,-1);local function r()local s=b.Game.Providers.Arms;
if typeof(s)==(_x24e7c08749a4p[1])then return require(s);end local t=script.Parent.Arms:
FindFirstChild(s)or script.Parent.Arms.XSFRealistic; return require(t);end local 
function s()local t=b.Game.Holster; return not(t and t.Hands==false);end local 
function t()local u=workspace.CurrentCamera; local v=u:FindFirstChild((_x24e7c08749a4p[2])
)or Instance.new((_x24e7c08749a4p[3]));v.Name=(_x24e7c08749a4p[2]);v.Parent=u; v:ClearAllChildren();local
w,x=pcall(function()return r().new(v,b.Game.Arms);end);if w then g=x; if x and x.
model then c.ArmsBuilt:Fire(x.model,nil);end else warn((_x24e7c08749a4p[4])..
tostring(x));end end local u={Index={34,44,26},Middle={40,50,30},Ring={44,54,32},
Pinky={48,58,34},Thumb={18,26,22}};local v={Index={14,20,12},Middle={20,26,14},
Ring={24,30,16},Pinky={28,34,18},Thumb={6,12,10}};local function w(x)local y={};
for z,A in pairs(v)do local B=u[z];y[z]={A[1]+(B[1]-A[1])*x,A[2]+(B[2]-A[2])*x,A[
3]+(B[3]-A[3])*x};end return y; end local function x(y,z,A,B)local C=g and g.upper
~=nil; local D=if C then Vector3.new(0.78*z,-1.1,0.35)else y+Vector3.new(0.25*z,-
1.5,1.1);if not C then B=0; end local E=D-y; E=if E.Magnitude>1e-3 then E.Unit else
Vector3.yAxis; local F=Vector3.yAxis:Cross(E);F=if F.Magnitude>1e-3 then F.Unit
else Vector3.xAxis; local G=F:Cross(E);local H=CFrame.fromMatrix(y,F,E,G)*CFrame.
Angles(0,A*z,0)*CFrame.Angles(B or 0,0,0);local I=(g and g.wristOffset)or CFrame.
new(0,-0.5,0);return H*(I):Inverse();end local y={};local z=0; local function A(B,C,
D)if y[B]then return; end local E=g and g.rigs and g.rigs[if B>0 then(_x24e7c08749a4p[5])else(_x24e7c08749a4p[6])];
local F=E and E.bones; if not(F and F.Hand and F.Middle1 and F.Index1 and F.
Pinky1)then return; end local G=(F.Middle1.WorldPosition-F.Hand.WorldPosition).
Unit; local H=(F.Index1.WorldPosition-F.Pinky1.WorldPosition).Unit; local I=if B>0
then H:Cross(G)else G:Cross(H);if I.Magnitude<0.1 then return; end local J=(D*C).
Rotation; local K=J:VectorToObjectSpace(G).Unit; local L=J:VectorToObjectSpace(I.
Unit);L=(L-K*L:Dot(K)).Unit; y[B]=CFrame.fromMatrix(Vector3.zero,K,L,K:Cross(L));
end local function B(C,D,E,F)local G=C:PointToObjectSpace(D);if G.Magnitude>1e-3
then local H=G.Unit; local I=math.rad(30);if math.asin(math.clamp(-H.Y,-1,1))>I or
H.Z>-0.2 then local J=Vector3.new(if E>0 then math.max(H.X,0)+0.42 else math.
min(H.X,0)-0.42,0,-1).Unit; H=J*math.cos(I)-Vector3.yAxis*math.sin(I);end G=H*math
.min(G.Magnitude*0.9,1.55);end local H=Vector3.new(0.78*E,-1.1,0.35);local I=G-H; I
=if I.Magnitude>1e-3 then I.Unit else-Vector3.zAxis; local J=-C:
VectorToObjectSpace(Vector3.yAxis);local K=I-J*I:Dot(J);K=if K.Magnitude>1e-3 then
K.Unit else-Vector3.zAxis; K=(K+J*0.25).Unit; local L=y[E];if not L then return
CFrame.new(G)*F.Rotation; end local M=(J-K*J:Dot(K)).Unit; local N=CFrame.
fromMatrix(Vector3.zero,K,M,K:Cross(M))*L:Inverse();local O=(g and g.wristOffset)
or CFrame.new(0,-0.5,0);local P=(N*O*CFrame.new(0,-0.19,0)).Position; return
CFrame.new(G-P)*N; end local function C(D)if D==h then return; end h=D; if D then
if not g or not g.model or not g.model.Parent then t();end i=0; o=nil; end if g
then g:setVisible(D);end end local function D(E,F)local G=f.humanoid; local H=f.
modules.Stance; local I=s()and f.alive and c.current==nil and d.enabled and not c
.blocked and not(f.showSelf or f.thirdPerson)and G~=nil and G:GetAttribute(
(_x24e7c08749a4p[7]))~=true and not(H and H.state==(_x24e7c08749a4p[8]));C(I==true);if not h or not g
then return; end local J=F.view; local K=1-math.exp(-E*10);i+=(1-i)*(1-math.exp(-E*
9));local L=Vector2.new(F.vel.X,F.vel.Z).Magnitude; local M=b.Game.Movement.
WalkSpeed; m+=(math.clamp(L/M,0,1.3)*(if F.grounded then 1 else 0.3)-m)*K; j+=((if
c.sprint>0.5 and F.grounded then 1 else 0)-j)*(1-math.exp(-E*7));k+=((if F.
grounded then 0 else 1)-k)*K; l+=((if H and H.sliding then 1 else 0)-l)*(1-math.
exp(-E*12));local N=J.LookVector; if o and E>0 then local O=J:VectorToObjectSpace(
o);local P=Vector2.new(math.clamp(O.X*6,-0.25,0.25),math.clamp(-O.Y*6,-0.2,0.2));n
+=(P-n)*(1-math.exp(-E*8));end o=N; local O=d.bobPhase; local P=math.sin(O);local Q=
os.clock();local R=math.sin(Q*1.7)*0.018*(1-m*0.6);local S=0.22*m*(1-j);local 
function T(U,V)local W=(V+1)/2; W=W*W*(3-2*W);local X=Vector3.new(1*U,-2.3,-0.5);
local Y=Vector3.new(1.05*U,-1.45,-1.5);local Z=Vector3.new(0.92*U,-0.82,-1.3);
return X*(1-W)^2+Y*2*(1-W)*W+Z*W*W; end local function U(V,W)local X=Vector3.new(
1*V,-1.28+R,-1.2);X+=Vector3.new(0,math.abs(W)*0.05*m,-W*S);X=X:Lerp(T(V,W),j);X+=
Vector3.new(0.05*V,0.18,-0.1)*k; X+=Vector3.new(0.1*V,0.3,-0.35)*l; X+=Vector3.
new(n.X,n.Y,0);X+=Vector3.new(0,-1.1*(1-i),0.2*(1-i));return X; end p+=(U(1,P)-p)*(
1-math.exp(-E*18));q+=(U(-1,-P)-q)*(1-math.exp(-E*18));if g.curls then local V=w(j
);g.curls={R=V,L=V};end local V=math.rad(20+30*j);g.dt=E; local W=math.rad(-35+5*j);
local X,Y=x(p,1,V,W),x(q,-1,V,W);local Z=f.modules.Vault; local _=Z and Z.plant; if
not _ then z=0; end if _ and _.weight>0 then local aa=math.clamp(_.weight*1.3,0,1
);local ab=_.weight<z-1e-3; z=math.max(z,_.weight);local function ac(ad,ae,af)local
ag=B(J,ae,af,ad);if ab then return CFrame.new(0,-1.7*(1-aa),0.35*(1-aa))*ag; end
return ad:Lerp(ag,aa);end Y=ac(Y,_.left,-1);if _.both then X=ac(X,_.right,1);end if
ab then i=math.min(i,aa);end if g.curls then local ad=w(0);for ae,af in pairs(ad)
do af[1],af[2],af[3]=af[1]*(1-aa)+4*aa,af[2]*(1-aa)+6*aa,af[3]*(1-aa)+4*aa; end g
.curls={R=if _.both then ad else g.curls.R,L=ad};end end g:update(J,J,X,Y);if _
then A(-1,Y,J);A(1,X,J);end end function e.start(aa)f=aa; aa.addHook(function(ab,ac
)local ad,ae=pcall(D,ab,ac);if not ad and#aa.log<60 then table.insert(aa.log,
(_x24e7c08749a4p[9])..tostring(ae));end end,false);aa.addHook(function()if not f.alive and h
then C(false);end end,true);end return e;