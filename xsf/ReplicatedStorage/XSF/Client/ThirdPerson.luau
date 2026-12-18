-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="fdd62e07d29f"
local _x37707852b2cfp={"\103\091\086\078\082\069\068","\101\066\089\100\082\069\065\094\084\082","\123\088\064\082\069\099\088\069\068\088","\098\071\071\082\069\099\088\069\068\088","\127\082\086\083","\101\094\080\095\067\098\071\071\082\069\118\069\090","\123\082\081\067\098\071\071\082\069\118\069\090","\101\094\080\095\067\098\071\071\082\069\123\082\080","\123\082\081\067\098\071\071\082\069\123\082\080","\101\094\080\095\067\123\088\064\082\069\123\082\080","\123\082\081\067\123\088\064\082\069\123\082\080","\101\094\080\095\067\113\088\088\067","\123\082\081\067\113\088\088\067","\127\066\090\086\089\088\094\083\101\088\088\067\103\086\069\067","\099\088\069\068\088","\101\094\080\095\067\023\100\095\088\066\091\083\082\069","\123\082\081\067\023\100\095\088\066\091\083\082\069","\101\094\080\095\067\023\127\094\071","\123\082\081\067\023\127\094\071","\122\088\067\088\069\001\115","\118\089\094\090\086\067\094\088\089\116\088\089\068\067\069\086\094\089\067","\111\100\113\104\099\095\094\069\083\103\082\069\068\088\089","\113\088\091\083\082\069","\112\066\089","\127\086\089\083\091\082","\117\086\068\082\103\086\069\067","\122\086\080","\122\086\080\103\086\069\067","\100\088\066\089\083","\100\084\069\094\071\067","\123\088\084\086\091\100\084\069\094\071\067","\100\066\069\081\086\084\082\112\066\094","\115\082\084\086\091","\117\088\091\067","\100\091\094\083\082","\122\066\077\077\091\082","\111\100\113\104\112\066\089","\111\100\113\104\096\082\086\071\088\089","\118\094\090\103\086\069\067","\111\100\113\104\112\066\089\125\088\094\089\067","\123\094\080\095\067","\117\082\086\090","\111\100\113\104\118\067\067\086\084\095\090\082\089\067\068","\118\067\067\086\084\095\090\082\089\067","\099\069\094\080\080\082\069","\111\100\113\104\099\069\094\080\080\082\069\103\088\094\089\067","\097\082\084\067\088\069\004","\111\100\113\104\112\069\094\071\123\094\081\067","\103\094\068\067\088\091","\111\100\113\104\101\112\069\094\071","\098\071\071\082\069\118\069\090","\123\088\064\082\069\118\069\090","\100\095\088\066\091\083\082\069\101\094\080\118\067\067\086\084\095\090\082\089\067","\114\091\085\088\064\101\094\080\118\067\067\086\084\095\090\082\089\067","\096\069\094\068\067\101\094\080\118\067\067\086\084\095\090\082\089\067","\123\082\081\067","\112\069\094\071","\111\100\113\104\123\112\069\094\071","\122\082\091\082\082","\112\069\082\089\086\083\082","\100\095\082\091\091","\068\067\069\094\089\080","\117\082\091\067","\101\094\080\095\067","\127\086\089\083","\100\095\088\066\091\083\082\069","\114\091\085\088\064","\096\069\094\068\067","\127\066\090\086\089\088\094\083","\111\100\113\104","\103\088\091\082","\126\124\116\088\089\067\069\088\091","\126\124","\101\094\080\095\067\100\095\088\066\091\083\082\069\101\094\080\118\067\067\086\084\095\090\082\089\067","\123\082\081\067\100\095\088\066\091\083\082\069\101\094\080\118\067\067\086\084\095\090\082\089\067","\111\100\113\104\101\082\091\088\086\083\118\067","\111\100\113\104\101\082\091\088\086\083\115\066\069","\089\066\090\085\082\069","\117\069\082\082\084\095","\101\082\065\088\091\065\082\069","\100\067\069\094\071\071\082\069","\113\088\088\067","\081\088","\103\069\088\089\082","\116\069\088\066\084\095","\097\086\066\091\067","\023\100\095\088\066\091\083\082\069","\116\095\086\069\118\089\094\090\068\013\023","\100\067\086\089\083","\126\089\068\067\086\089\084\082","\111\100\113\104\103\094\067\084\095","\111\100\113\104\118\094\090","\111\100\113\104\100\067\086\089\084\082","\111\100\113\104\123\082\086\089","\111\100\113\104\100\071\069\094\089\067","\111\100\113\104\100\091\094\083\094\089\080","\067\086\085\091\082","\122\088\083\082\091"};for i,s in ipairs(_x37707852b2cfp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),55))end;_x37707852b2cfp[i]=table.concat(t)end;local a=game:GetService((_x37707852b2cfp[1]));local b=game:GetService((_x37707852b2cfp[2]));local c=
script.Parent.Parent; local d=require(c.Shared.Config);local e=require(c.Shared.
Util);local f=require(c.Shared.Attachments);local g=require(script.Parent.
CharAnims);local h=a.LocalPlayer; local i={};local j={};i.poses=j; a.PlayerRemoving:
Connect(function(k)j[k]=nil; end);i.localPose=nil; local k={};i.rigs=k; i.errors={};
local l={Root=(_x37707852b2cfp[3]),Waist=(_x37707852b2cfp[4]),Neck=(_x37707852b2cfp[5]),RightShoulder=
(_x37707852b2cfp[6]),LeftShoulder=(_x37707852b2cfp[7]),RightHip=(_x37707852b2cfp[8]),LeftHip=
(_x37707852b2cfp[9]),RightKnee=(_x37707852b2cfp[10]),LeftKnee=(_x37707852b2cfp[11]),RightAnkle=
(_x37707852b2cfp[12]),LeftAnkle=(_x37707852b2cfp[13])};local m={RootJoint=(_x37707852b2cfp[14]),Neck=
(_x37707852b2cfp[15]),[(_x37707852b2cfp[16])]=(_x37707852b2cfp[15]),[(_x37707852b2cfp[17])]=(_x37707852b2cfp[15]),[(_x37707852b2cfp[18])]=
(_x37707852b2cfp[15]),[(_x37707852b2cfp[19])]=(_x37707852b2cfp[15])};local function n(o,p)local q={};for r,s in pairs(if
p then l else m)do local t=o:FindFirstChild(s);local u=t and t:FindFirstChild(r);
if u and(u:IsA((_x37707852b2cfp[20]))or u:IsA((_x37707852b2cfp[21])))then q[r]=u; end end
return q; end local o=workspace:FindFirstChild((_x37707852b2cfp[22]))or Instance.new(
(_x37707852b2cfp[23]));o.Name=(_x37707852b2cfp[22]);o.Parent=workspace; local function p(q)for r,s
in ipairs(q.ik)do s:Destroy();end table.clear(q.ik);local r=(q).visual; if r then r
.model:Destroy();(q).visual=nil; end end local function q(r,s,t)local u=c.Assets.
GunModels:FindFirstChild(s);if not u then return nil; end local v=u:Clone();v.Name=
(_x37707852b2cfp[24]);f.mount(v,f.decode(t));local w=(v:FindFirstChild((_x37707852b2cfp[25])));local x,y,z={},{}
,{};local A={};for B,C in ipairs(v:GetDescendants())do if C:IsA((_x37707852b2cfp[26]))then C.
Anchored=true; C.CanCollide=false; C.CanQuery=false; C.CanTouch=false; C.CastShadow=
C.Transparency<0.5; C.LocalTransparencyModifier=1; table.insert(x,C);table.insert(y
,w.CFrame:ToObjectSpace(C.CFrame));if(C.Name==(_x37707852b2cfp[27])or C.Name==(_x37707852b2cfp[28]))and C.
Parent==v then A[#x]=true; end elseif C:IsA((_x37707852b2cfp[29]))or C:IsA((_x37707852b2cfp[30]))or C:IsA(
(_x37707852b2cfp[31]))then C:Destroy();elseif C:IsA((_x37707852b2cfp[32]))then C.Enabled=false;
elseif C:IsA((_x37707852b2cfp[33]))then C.LocalTransparencyModifier=1; table.insert(z,C);end end
v.Parent=o; local B=(v:FindFirstChild((_x37707852b2cfp[27])));local C=(v:FindFirstChild((_x37707852b2cfp[34]))or
v:FindFirstChild((_x37707852b2cfp[35])));local D=(w:FindFirstChild((_x37707852b2cfp[36])));return{model=v,
handle=w,parts=x,decals=z,offsets=y,cframes=table.create(#x,CFrame.identity),
hidden=1,isMag=A,magHome=B and w.CFrame:PointToObjectSpace(B.Position),portAt=C
and w.CFrame:PointToObjectSpace(C.Position),muzzleAt=D and D.Position};end local
r={M249=true,M60=true,MG42=true,PKM=true,NEGEV=true};local function s(t)p(t);g.
reset(t);local u=(t.model:FindFirstChild((_x37707852b2cfp[37])));t.gun=u; t.gunJoint=nil; if not
u then return; end local v=u:GetAttribute((_x37707852b2cfp[38]));local w,x=pcall(d.weapon,v
);if not w then return; end t.gunName=v; t.anims=x.Anims; t.class=x.Class; local y=(u
:FindFirstChild((_x37707852b2cfp[25])));if not y then return; end local z=(u:FindFirstChild(
(_x37707852b2cfp[39])));t.aimOff=if z then y.CFrame:ToObjectSpace(z.CFrame)else CFrame.new(0,
0.3,0);local A=t.model:FindFirstChild(if t.r15 then(_x37707852b2cfp[4])else(_x37707852b2cfp[15]));t.
gunJoint=A and(A:FindFirstChild((_x37707852b2cfp[40])));t.torso=A; local B=(t.model:
FindFirstChild((_x37707852b2cfp[5])));if B and A then local C=(A).CFrame:PointToObjectSpace(B.
Position);(t).headY=math.clamp(C.Y,0.9,2.4);(t).width=math.clamp((A).Size.X/2,
0.5,1.6);end for C,D in ipairs(u:GetDescendants())do if D:IsA((_x37707852b2cfp[26]))or D:
IsA((_x37707852b2cfp[33]))then D.LocalTransparencyModifier=1; elseif D:IsA((_x37707852b2cfp[32]))or D:
IsA((_x37707852b2cfp[41]))or D:IsA((_x37707852b2cfp[42]))then(D).Enabled=false; end end local C=q(v,x.Model,u:
GetAttribute((_x37707852b2cfp[43])));(t).visual=C; if C then y=C.handle; end local D=x
.Anims; local function E(F,G)local H=(y:FindFirstChild(F))or Instance.new(
(_x37707852b2cfp[44]));H.Name=F; H.CFrame=G; H.Parent=y; return H; end local F=CFrame.
fromMatrix(Vector3.zero,Vector3.xAxis,Vector3.zAxis,-Vector3.yAxis);local G=
CFrame.fromMatrix(Vector3.zero,Vector3.yAxis,-Vector3.xAxis,Vector3.zAxis)*
CFrame.Angles(0,0,math.rad(-20));local H=(D.Gun*CFrame.new(0,-0.72,0)).Position;
if C then local I=C.model:FindFirstChild((_x37707852b2cfp[45]));local J=C.model:GetAttribute(
(_x37707852b2cfp[46]));local K=if I and I:IsA((_x37707852b2cfp[26]))and I.Transparency<1 then y
.CFrame:PointToObjectSpace(I.Position)elseif typeof(J)==(_x37707852b2cfp[47])then J else nil;
if K then local L=C.model:GetAttribute((_x37707852b2cfp[48]));H=K+(if x.Class==(_x37707852b2cfp[49])
then Vector3.new(0.12,-0.2,0.33)else Vector3.new(0.12,-0.2,0.24));if typeof(L)==
(_x37707852b2cfp[47])then H+=L; end end end local I=E((_x37707852b2cfp[50]),CFrame.new(H)*F*CFrame.
Angles(math.rad(-14),0,0));local function J(K)local L=t.model:FindFirstChild(K..
(_x37707852b2cfp[51]));local M=t.model:FindFirstChild(K..(_x37707852b2cfp[52]));if not(L and M)then
return 2; end local N=(L:FindFirstChild(K..(_x37707852b2cfp[53])));local O=(L:
FindFirstChild(K..(_x37707852b2cfp[54])));local P=(M:FindFirstChild(K..
(_x37707852b2cfp[54])));local Q=(M:FindFirstChild(K..(_x37707852b2cfp[55])));if not(
N and O and P and Q)then return 2; end return(N.Position-O.Position).Magnitude+(P
.Position-Q.Position).Magnitude; end local K=J((_x37707852b2cfp[56]));if C then local L=C.model:
GetExtentsSize();(t).gunLen=math.max(L.X,L.Y,L.Z);end local L,M,N=nil,nil,nil; if
C then L,M,N=f.support(C.model,y);end local O; if x.Class==(_x37707852b2cfp[49])or not L or not
M then O=CFrame.new(H+Vector3.new(-0.2,-0.08,0.02))*F; elseif L==(_x37707852b2cfp[57])and N then
O=CFrame.new(M+Vector3.new(-N.X-0.08,N.Y*0.25,0.04))*F; else O=CFrame.new(M+
Vector3.new(-0.04,-0.17,0))*G; end local P=H.Z-O.Position.Z; local Q=K*(if t.model
==h.Character then 0.3 else 0.62);if P>Q then O=CFrame.new(0,0,P-Q)*O; end local R
=E((_x37707852b2cfp[58]),O);(t).rGripCF=I.CFrame;(t).lGripCF=R.CFrame;(t).rlKind=if x.
Class==(_x37707852b2cfp[59])or x.Class==(_x37707852b2cfp[60])or x.Kind==(_x37707852b2cfp[60])or x.Melee then nil
elseif x.ShellInsert then(_x37707852b2cfp[61])elseif type(x.Feed)==(_x37707852b2cfp[62])then x.Feed elseif
r[v]then(_x37707852b2cfp[63])else(_x37707852b2cfp[27]);(t).magDelta=nil; if t.r15 then local S={};for T,U in
ipairs({(_x37707852b2cfp[64]),(_x37707852b2cfp[56])})do local V=t.model:FindFirstChild(U..(_x37707852b2cfp[51]));local W=
t.model:FindFirstChild(U..(_x37707852b2cfp[52]));local X=t.model:FindFirstChild(U..(_x37707852b2cfp[65]));
local Y=V and V:FindFirstChild(U..(_x37707852b2cfp[66]));local Z=W and W:FindFirstChild(U..
(_x37707852b2cfp[67]));local _=X and X:FindFirstChild(U..(_x37707852b2cfp[68]));local function aa(ab)if ab and
ab:IsA((_x37707852b2cfp[20]))then return ab.C0,ab.C1; end if ab and ab:IsA(
(_x37707852b2cfp[21]))and ab.Attachment0 and ab.Attachment1 then return ab.
Attachment0.CFrame,ab.Attachment1.CFrame; end return nil,nil; end local ab,ac=aa(Y
);local ad,ae=aa(Z);local af,ag=aa(_);if ab and ac and ad and ae and af and ag then
S[U]={sh=Y,el=Z,wr=_,sC0=ab,sC1=ac,eC0=ad,eC1=ae,wC0=af,wC1=ag,a=(ad.Position-ac
.Position).Magnitude,b=(af.Position-ae.Position).Magnitude};end end(t).arms=S;
local aa,ab=S.Right,S.Left; if aa then(t).reachROverride=aa.a+aa.b; end if ab then
K=ab.a+ab.b; end end(t).rGripPos=I.Position;(t).lGripPos=R.Position;(t).reachL=K;
(t).reachR=(t).reachROverride or J((_x37707852b2cfp[64]));if t.r15 then local aa=t.model:
FindFirstChildOfClass((_x37707852b2cfp[69]));local ab=(t.model:FindFirstChild((_x37707852b2cfp[4])));
if aa and ab then for ac,ad in ipairs({(_x37707852b2cfp[64]),(_x37707852b2cfp[56])})do local ae=(ab:
FindFirstChild((_x37707852b2cfp[70])..ad..(_x37707852b2cfp[71])))or Instance.new((_x37707852b2cfp[44]));ae.Name=(_x37707852b2cfp[70])..
ad..(_x37707852b2cfp[71]);ae.Position=Vector3.new(if ad==(_x37707852b2cfp[64])then 1.6 else-1.4,-1.6,0.6);ae.
Parent=ab;(t).poles=(t).poles or{};(t).poles[ad]=ae; local af=Instance.new(
(_x37707852b2cfp[72]));af.Name=(_x37707852b2cfp[70])..ad..(_x37707852b2cfp[73]);af.Type=Enum.IKControlType.Transform; af.
ChainRoot=(t.model:FindFirstChild(ad..(_x37707852b2cfp[51])));af.EndEffector=(t.model:
FindFirstChild(ad..(_x37707852b2cfp[65])));af.Target=if ad==(_x37707852b2cfp[64])then I else R; af.Pole=ae; af.
SmoothTime=0.04; af.Weight=1; af.Enabled=not(t).arms or(t).arms[ad]==nil; af.Parent
=aa; table.insert(t.ik,af);end end end g.equip(t);end local function aa(ab)local ac
=k[ab];if ac then return ac; end local ad=ab:FindFirstChildOfClass((_x37707852b2cfp[69]));if
not ad then return nil; end local ae=ad.RigType==Enum.HumanoidRigType.R15; ac={
model=ab,r15=ae,joints=n(ab,ae),last={},base={},gun=nil,gunName=nil,gunJoint=nil
,aimOff=CFrame.identity,anims=nil,ik={},pitch=0,aim=0,lean=0,crouch=0,sprint=0,
prone=0,slide=0,crawl=0};k[ab]=ac;(ac).flinch,(ac).flinchV=Vector3.zero,Vector3.
zero; local af=ad.Health; ad.HealthChanged:Connect(function(ag)local t=af-ag; af=ag;
if t<1 or ag<=0 then return; end local u=math.clamp(t/30,0.25,1.6);local v=if math
.random()<0.5 then-1 else 1;(ac).flinchV+=Vector3.new(-(3.5+math.random()*2),v*(2
+math.random()*3),v*(1.5+math.random()*2))*u; if t>=35 then(ac).stagger=0.55; end
end);ab.ChildAdded:Connect(function(ag)if ag.Name==(_x37707852b2cfp[37])then task.defer(s,ac);
end end);ab.ChildRemoved:Connect(function(ag)if ag.Name==(_x37707852b2cfp[37])then s(ac);end
end);ab.AncestryChanged:Connect(function()if not ab:IsDescendantOf(workspace)then
p(ac);k[ab]=nil; end end);s(ac);return ac; end local function ab(ac,ad,ae)if not ac
then return; end local af=ac.Transform; local ag=ad.last[ac];local t=if ag and af:
FuzzyEq(ag,1e-3)then(ad.base[ac]or af)else af; ad.base[ac]=t; local u=t*ae; ad.last
[ac]=u; ac.Transform=u; local v=(ad).wrote; if v then v[ac]=true; end end local 
function ac(ad,ae,af)if not ad then return; end local ag=(ae).wrote; if ag and ag[
ad]then ad.Transform=ad.Transform*af; ae.last[ad]=ad.Transform; else ab(ad,ae,af);
end end local ad=math.rad; local function ae(af,ag)local t=af; local u=t.torso; if
not(t.rGripPos and u)then return ag; end local v=(u:FindFirstChild(
(_x37707852b2cfp[74])));local w=(u:FindFirstChild(
(_x37707852b2cfp[75])));if not(v and w)then return ag; end local x,y=ag*t.
rGripPos,ag*t.lGripPos; local z=Vector3.zero; for A=1,4 do local B=y+z-w.Position;
local C=B.Magnitude; local D=t.reachL*0.97; if C>D then z-=B.Unit*(C-D);end local E
=x+z-v.Position; local F=E.Magnitude; local G,H=t.reachR*0.95,t.reachR*0.8; if F>G
then z-=E.Unit*(F-G);elseif F<H and F>0.01 then z+=E.Unit*(H-F);end end return
CFrame.new(z)*ag; end local function af(ag,t,u,v)local w=(t).arms and(t).arms[ag];
if not w then return; end local x,y,z=w.sh,w.el,w.wr; local A=(t).poles; local B=A
and A[ag];local C=u*v*w.wC1; local D,E=(w.sC0).Position,C.Position; local F,G=w.a,w
.b; local H=E-D; local I=H.Magnitude; if I<0.001 then return; end local J=H/I; local
K=math.clamp(I,math.abs(F-G)+0.01,F+G-0.002);local L=math.clamp((F*F+K*K-G*G)/(2*
F*K),-1,1);local M=(if B then B.Position else D+Vector3.new(0,-2,0.5))-D; local N=
M-J*M:Dot(J);if N.Magnitude<0.01 then N=Vector3.new(0,-1,0)-J*(-J.Y);end local O=D
+J*(F*L)+N.Unit*(F*math.sqrt(1-L*L));local P=D+J*K; local Q=(D-O).Unit; local R=P-O;
local S=R-Q*R:Dot(Q);S=if S.Magnitude>0.001 then-S.Unit else N.Unit; local T=Q:
Cross(S);local U=CFrame.fromMatrix(D,T,Q,S);local V=(O-P).Unit; local W=T:Cross(V);
local X=CFrame.fromMatrix(O,T,V,W);local Y=U*(w.sC1):Inverse();local Z=X*(w.eC1):
Inverse();x.Transform=(w.sC0):Inverse()*U; y.Transform=(Y*w.eC0):Inverse()*X; z.
Transform=(Z*w.wC0):Inverse()*CFrame.new(P)*C.Rotation; end local function ag(t)
return t.model==h.Character and i.client~=nil and i.client.thirdPerson==true; end
local function t(u)local v=(u).headY or(if u.r15 then 1.5 else 1.5);local w=(u).
width or 1; local x=CFrame.new(0.16*w,v-0.1,-0.55);local y=CFrame.new(0.36*w,v-
0.62,-0.8)*CFrame.Angles(ad(-16),ad(6),0);local z=CFrame.new(0.2*w,v-1.05,-0.95)*
CFrame.Angles(ad(-24),ad(32),ad(12));local A=u.class==(_x37707852b2cfp[49]);if A then x=CFrame.
new(0.05,v-0.15,-1.4);y=CFrame.new(0.2*w,v-0.85,-1.15)*CFrame.Angles(ad(-25),0,0);
z=CFrame.new(0.3*w,v-1.2,-0.9)*CFrame.Angles(ad(-70),0,0);end if ag(u)then if not
A then x=CFrame.new(0.5*w,v-0.5,-0.9)*CFrame.Angles(0,ad(-3),0);end y=if A then
CFrame.new(0.75*w,v-0.3,-1.25)*CFrame.Angles(ad(-3),ad(-6),0)else CFrame.new(
1.25*w,v-0.15,-1-math.clamp((2.8-((u).gunLen or 3))*0.3,0,0.4))*CFrame.Angles(
ad(6),ad(-14),0);end if u.class==(_x37707852b2cfp[59])or u.class==(_x37707852b2cfp[60])then x=CFrame.new(
1.05*w,v-0.4,-1.3)*CFrame.Angles(ad(-8),ad(-6),0);y=CFrame.new(1.1*w,v-0.5,-1.25)
*CFrame.Angles(ad(-14),ad(-8),0);z=CFrame.new(0.8*w,v-1.1,-0.8)*CFrame.Angles(ad(
-55),0,0);end local B=y:Lerp(x,u.aim):Lerp(z,math.max(u.sprint,(u).vault or 0));if
u.prone>0.001 then local C=CFrame.new(0.12*w,v+(if A then 1.1 else 0.55),0.6)*
CFrame.Angles(ad(90),0,0);local D=CFrame.new(0.3*w,v+0.35,0.3)*CFrame.Angles(ad(
84),0,ad(-10));B=B:Lerp(D:Lerp(C,u.aim),u.prone);end return B; end local function u
(v)v=math.clamp(v,0,1);return v*v*(3-2*v);end local function v(w,x)for y=1,#w-1 do
local z,A=w[y],w[y+1];if x<=A[1]then return(z[2]):Lerp(A[2],u((x-z[1])/math.max(A
[1]-z[1],1e-3))),z[3]==true; end end local y=w[#w];return y[2],y[3]==true; end
local w={Mag={12,26},Shell={14,34},Breech={-38,12},Revolver={42,14},Stripper={10
,24},Belt={8,16},Muzzle={34,6}};local function x(y)local z=y; if not z.rlKind or
not y.gun then return nil; end local A=y.model:FindFirstChild((_x37707852b2cfp[37]))or y.gun;
local B=A:GetAttribute((_x37707852b2cfp[76]));local C=A:GetAttribute((_x37707852b2cfp[77]));if
type(B)~=(_x37707852b2cfp[78])or type(C)~=(_x37707852b2cfp[78])or C<=0 then return nil; end local D=(
workspace:GetServerTimeNow()-B)/C; if D<0 or D>=1 then return nil; end return D;
end local function y(z,A)local B=w[(z).rlKind]or w.Mag; local C=u(A/0.16)*u((1-A)
/0.16);return CFrame.Angles(ad(B[1])*C,0,ad(-B[2])*C);end local function z(A,B,C)
local D=A; local E=D.visual; local F=(D.lGripCF).Position; local G=(E and E.magHome
)or(F+Vector3.new(0,-0.3,0.4));local H=(E and E.portAt)or(G+Vector3.new(0,0.45,0)
);local I=(E and E.muzzleAt)or(F+Vector3.new(0,0.1,-1));local J=D.width or 1; local
K=C:Inverse()*Vector3.new(-0.8*J,-0.95,-0.3);local L=G+Vector3.new(0,-0.55,0);
local M=D.rlKind; local N; if M==(_x37707852b2cfp[61])then local O=Vector3.new(F.X,H.Y-0.3,(H.Z+
F.Z)*0.5);N={{0,F},{0.3,K},{0.45,K},{0.72,O+Vector3.new(0,-0.15,0)},{0.82,O},{1,F
}};elseif M==(_x37707852b2cfp[79])then N={{0,F},{0.16,H},{0.34,K},{0.5,K},{0.7,H},{0.82,H+
Vector3.new(0,0,0.1)},{1,F}};elseif M==(_x37707852b2cfp[80])then N={{0,F},{0.14,G},{0.26,G+
Vector3.new(-0.25,0,0)},{0.44,K},{0.56,K},{0.76,G+Vector3.new(-0.2,0.05,0)},{
0.86,G},{1,F}};elseif M==(_x37707852b2cfp[81])then local O=H+Vector3.new(0,0.3,0);N={{0,F},{
0.14,H},{0.24,H+Vector3.new(0,0,0.2)},{0.42,K},{0.54,K},{0.7,O},{0.8,H},{0.9,H+
Vector3.new(0,0,0.2)},{1,F}};elseif M==(_x37707852b2cfp[36])then local O=I+Vector3.new(0,0,-
0.5);N={{0,F},{0.22,K},{0.32,K,true},{0.58,O,true},{0.76,I,true},{1,F}};elseif M==
(_x37707852b2cfp[63])then local O=H+Vector3.new(0,0.28,0);N={{0,F},{0.1,O},{0.2,O},{0.3,G},{0.36
,G,true},{0.5,K,true},{0.6,K,true},{0.74,L,true},{0.8,G},{0.88,O},{1,F}};else N={
{0,F},{0.15,G},{0.2,G,true},{0.3,L,true},{0.46,K,true},{0.6,K,true},{0.76,L,true
},{0.84,G,true},{0.88,G},{1,F}};end return v(N,B);end local A=RaycastParams.new();A
.FilterType=Enum.RaycastFilterType.Exclude; A.IgnoreWater=true; local function B(C
,D,E)if E<=0.001 or C<=0 or D<=0 then return 0,0; end local F=math.clamp(C+D-E,
math.abs(C-D)+0.05,C+D);local G=math.acos(math.clamp((C*C+F*F-D*D)/(2*C*F),-1,1));
local H=math.pi-math.acos(math.clamp((C*C+D*D-F*F)/(2*C*D),-1,1));return G,H; end
local function C(D,E,F,G,H)local I=D; local J=d.Game.Body or{};local K=D.joints;
local L,M,N=K.RightHip,K.RightKnee,K.RightAnkle; local O,P,Q=K.LeftHip,K.LeftKnee
,K.LeftAnkle; if not(L and M and N and O and P and Q)then return; end if not I.
legA then I.legA=(M.C0.Position-L.C1.Position).Magnitude; I.legB=(N.C0.Position-M
.C1.Position).Magnitude; end local R=G.FloorMaterial~=Enum.Material.Air; local S=D
.prone>0.05 or D.slide>0.05 or(I.vault or 0)>0.02; local T=(I.camDist or 0)<60;
local U=F.AssemblyLinearVelocity.Y; if not R then I.fallV=math.min(I.fallV or 0,U
);else if(I.fallV or 0)<-22 and J.LandingWeight~=false then I.landV=(I.landV or 0
)+math.clamp(-I.fallV/70,0.2,1)*10; end I.fallV=0; end I.land,I.landV=I.land or 0,
I.landV or 0; if I.landV~=0 or I.land~=0 then I.landV+=(-I.land*150-I.landV*15)*E;
I.land+=I.landV*E; if math.abs(I.land)<1e-3 and math.abs(I.landV)<1e-2 then I.
land,I.landV=0,0; end end local V=math.clamp(I.land,0,0.7);local W,X=F.CFrame:
ToOrientation();local Y=if I.lastYaw then(X-I.lastYaw+math.pi)%(2*math.pi)-math.
pi else 0; I.lastYaw=X; local Z=if E>0 then Y/E else 0; I.yawRate=(I.yawRate or 0)+
(Z-(I.yawRate or 0))*(1-math.exp(-E*10));local _=if J.FootPlacement~=false and R
and not S and T then 1-math.clamp((H-1.5)/3,0,1)else 0; I.footW=(I.footW or 0)+(_
-(I.footW or 0))*(1-math.exp(-E*10));local ah=1-math.exp(-E*14);if I.footW>0.01
then I.footT=(I.footT or 1)+E; if I.footT>0.05 then I.footT=0; A.
FilterDescendantsInstances={D.model,o};local ai=F.Position.Y-G.HipHeight-F.Size.Y
/2; for aj,ak in ipairs({(_x37707852b2cfp[56]),(_x37707852b2cfp[64])})do local al=(D.model:FindFirstChild(ak..
(_x37707852b2cfp[82])));local am=0; if al then local an=workspace:Raycast(al.Position+Vector3.
new(0,1.6,0),Vector3.new(0,-3.6,0),A);if an then am=math.clamp(an.Position.Y-ai,-
1.2,1.2);end end I[(_x37707852b2cfp[83])..ak]=am; end end end I.fL=(I.fL or 0)+((I.foLeft or 0)*I.
footW-(I.fL or 0))*ah; I.fR=(I.fR or 0)+((I.foRight or 0)*I.footW-(I.fR or 0))*ah;
local ai=math.max(0,-math.min(I.fL,I.fR));local aj=if J.TurnSteps~=false and R
and not S and T and H<1 and math.abs(I.yawRate)>math.rad(35)then 1 else 0; I.
turnW=(I.turnW or 0)+(aj-(I.turnW or 0))*(1-math.exp(-E*8));local ak,al=0,0; if I.
turnW>0.01 then I.turnPh=(I.turnPh or 0)+E*math.clamp(math.abs(I.yawRate)*2.2,6,
14);local am=math.sin(I.turnPh);ak,al=math.max(am,0)*0.32*I.turnW,math.max(-am,0)*
0.32*I.turnW; end local am=0; if J.SprintLean~=false then local an=math.clamp(-I.
yawRate*0.09,-0.3,0.3)*D.sprint*math.clamp(H/16,0,1);I.sLean=(I.sLean or 0)+(an-(
I.sLean or 0))*(1-math.exp(-E*6));am=I.sLean; end if J.StopStumble~=false then if(
I.wasSprint or 0)>0.6 and D.sprint<0.45 and(I.lastSpeed or 0)>14 and H<(I.
lastSpeed or 0)-3 and R then I.stumV=(I.stumV or 0)+5.5; end I.wasSprint=D.sprint;
end I.lastSpeed=H; I.stum,I.stumV=I.stum or 0,I.stumV or 0; if I.stumV~=0 or I.
stum~=0 then I.stumV+=(-I.stum*90-I.stumV*11)*E; I.stum+=I.stumV*E; if math.abs(I.
stum)<1e-3 and math.abs(I.stumV)<1e-2 then I.stum,I.stumV=0,0; end end if ai+V+I.
fL+I.fR+ak+al+math.abs(am)+math.abs(I.stum)<0.002 then return; end ac(K.Root,D,
CFrame.new(0,-(ai+V),0)*CFrame.Angles(-I.stum*0.5,0,am));if math.abs(I.stum)>
0.002 then ac(K.Waist,D,CFrame.Angles(-I.stum*0.4,0,0));end for an,ao in ipairs({
{O,P,Q,I.fL+ai+V+ak},{L,M,N,I.fR+ai+V+al}})do local ap,aq=B(I.legA,I.legB,ao[4]);
if ap>0 then ac(ao[1],D,CFrame.Angles(ap,0,0));ac(ao[2],D,CFrame.Angles(-aq,0,0));
ac(ao[3],D,CFrame.Angles(aq-ap,0,0));end end end local function ah(ai,aj,ak)if(ai
).wrote then table.clear((ai).wrote);else(ai).wrote={};end local al=1-math.exp(-aj
*12);ai.pitch+=(ak.pitch-ai.pitch)*al; ai.aim+=(ak.aim-ai.aim)*al; ai.lean+=(ak.
lean-ai.lean)*al; ai.sprint+=((if ak.sprint then 1 else 0)-ai.sprint)*al; local am
=ak.stance==(_x37707852b2cfp[84]);local an=ak.stance==(_x37707852b2cfp[85])or(am and ai.prone<0.8)or(not am
and ai.prone>0.25);ai.crouch+=((if an then 1 else 0)-ai.crouch)*al; ai.prone+=((if
am and(ai.crouch>0.55 or ai.prone>0.05)then 1 else 0)-ai.prone)*al*0.75; local ao
=ak.stance==(_x37707852b2cfp[86]);local ap=1-math.exp(-aj*18);(ai).vault=((ai).vault or 0)+((if
ao then 1 else 0)-((ai).vault or 0))*ap;(ai).vaultT=if ao then((ai).vaultT or 0)
+aj else 0; ai.slide+=((if ak.sliding then 1 else 0)-ai.slide)*(1-math.exp(-aj*16
));local aq,D=(ai).flinch,(ai).flinchV; if aq and(D.Magnitude>1e-3 or aq.Magnitude
>1e-3)then D+=(-aq*220-D*16)*aj; aq+=D*aj;(ai).flinch,(ai).flinchV=aq,D; end aq=aq
or Vector3.zero; local E=(ai).stagger; if E and E>0 then E-=aj;(ai).stagger=E; ai.
aim*=1-math.min(aj*8,1);end local F=ai.joints; local G=ad((d.Game.Stances.
LeanAngle or 22));local H,I=ai.prone,ai.slide; local J=1-H; local K=ai.crouch*(1-I);
local L=ai.pitch*(1-ai.sprint*0.7)*(1-H*0.5);local M=(ai.model:FindFirstChild(
(_x37707852b2cfp[14])));local N=if M then M.AssemblyLinearVelocity else Vector3.zero;
local O=Vector2.new(N.X,N.Z).Magnitude; ai.crawl+=aj*math.min(O,6)*2.4; local P=
math.sin(ai.crawl)*H*math.clamp(O/2,0,1);local Q,R=math.max(P,0),math.max(-P,0);
local S=if ai.class==(_x37707852b2cfp[49])then-10 elseif ag(ai)then-24 else-30; local T=if ai.
r15 and ai.gun then ad(S)*(1-ai.sprint)*J else 0;(ai).blade=T; local U=L*0.45*J+
ad(18)*I+ad(12)*H; if ai.r15 then local V=CFrame.Angles(U+aq.X,T+aq.Y,-ai.lean*G*
J+P*ad(6)+aq.Z);ab(F.Waist,ai,V);local W=ai.aim*J*(1-ai.sprint)*(if ai.class==
(_x37707852b2cfp[49])then 0.4 else 1)*(if ag(ai)then 0.2 else 1);local X=CFrame.Angles(L*0.5*J
-ad(18)*I+(ad(62)+L*0.5)*H+aq.X*0.6-ad(9)*W,-T-aq.Y*0.4+ad(6)*W,ai.lean*G*0.4*J-
ad(14)*W);ab(F.Neck,ai,X);if K+I+H>0.01 then local function Y(Z,_)ab(Z,ai,_);if Z
and I>0.02 then Z.Transform=Z.Transform:Lerp(_,math.clamp(I*1.25,0,1));ai.last[Z]
=Z.Transform; end end if I>0.02 then Y(F.Root,CFrame.identity);Y(F.Waist,V);Y(F.
Neck,X);end Y(F.RightHip,CFrame.Angles(ad(72)*K+ad(55)*I,0,ad(8)*H+Q*ad(35)));Y(F.
LeftHip,CFrame.Angles(ad(38)*K+ad(5)*I,0,ad(-8)*H-R*ad(35)));Y(F.RightKnee,CFrame
.Angles(ad(-118)*K-ad(6)*I-Q*ad(22),0,0));Y(F.LeftKnee,CFrame.Angles(ad(-80)*K-
ad(115)*I-R*ad(22),0,0));Y(F.RightAnkle,CFrame.Angles(ad(46)*K-ad(20)*I-ad(55)*H,
0,0));Y(F.LeftAnkle,CFrame.Angles(ad(42)*K+ad(40)*I-ad(55)*H,0,0));end local Y=(ai
).vault or 0; if Y>0.01 then local Z=math.clamp(((ai).vaultT or 0)/0.55,0,1);local
_=math.sin(Z*math.pi)*Y; local ar=math.clamp((Z-0.6)/0.4,0,1)*Y; for as,at in
ipairs({{F.RightHip,CFrame.Angles(ad(95)*_+ad(10)*ar,0,0)},{F.LeftHip,CFrame.
Angles(ad(70)*_-ad(15)*ar,0,0)},{F.RightKnee,CFrame.Angles(ad(-120)*_,0,0)},{F.
LeftKnee,CFrame.Angles(ad(-95)*_-ad(10)*ar,0,0)},{F.RightAnkle,CFrame.Angles(ad(
30)*_,0,0)},{F.LeftAnkle,CFrame.Angles(ad(25)*_,0,0)}})do local au=at[1];if au
then ab(au,ai,at[2]);au.Transform=au.Transform:Lerp(at[2],math.clamp(Y*1.2,0,1));
ai.last[au]=au.Transform; end end ab(F.Waist,ai,CFrame.Angles(-ad(22)*_,ad(10)*_,
ad(8)*_));end local ar=ai.model:FindFirstChildOfClass((_x37707852b2cfp[69]));if M and ar then
C(ai,aj,M,ar,O);end local as=(ai).poles; if as and as.Right and as.Left then local
at=if ag(ai)then Vector3.new(1,-2.6,0.3)else Vector3.new(1.6,-1.6,0.6);as.Right.
Position=at:Lerp(Vector3.new(1.8,0.2,-1.6),H);as.Left.Position=(if ag(ai)then
Vector3.new(-0.8,-2.6,-0.3)else Vector3.new(-1.4,-1.6,0.6)):Lerp(Vector3.new(-
1.8,0.4,-1.6),H);end else local ar=1*K+1.3*I; local as=ad(10)*K-ad(25)*I; ab(F.
RootJoint,ai,CFrame.new(0,0,-ar)*CFrame.Angles(as-aq.X,-ai.lean*G*J+aq.Z,aq.Y));
if K+I>0.01 then for at,au in ipairs({{F[(_x37707852b2cfp[18])],CFrame.Angles(0,0,ad(60)*K
+ad(75)*I)},{F[(_x37707852b2cfp[19])],CFrame.Angles(0,0,ad(60)*K-ad(55)*I)}})do local V=au[
1];ab(V,ai,au[2]);if V and I>0.02 then V.Transform=V.Transform:Lerp(au[2],math.
clamp(I*1.25,0,1));ai.last[V]=V.Transform; end end end ab(F.Neck,ai,CFrame.Angles(
-L*0.6*J-ad(62)*H,0,0));end local ar=(ai).visual; local as=(ai).torso; if ar and as
and ai.gun then local at=L-(if ai.r15 then U else 0)-aq.X*0.5; local au=CFrame.
new(if ai.r15 then 0.6 else 0.9,if ai.r15 then 0.55 else 0.8,0);local V=au*CFrame
.Angles(0,-T,0)*CFrame.Angles(at,0,0)*au:Inverse()*t(ai)*ai.aimOff:Inverse();
local W=x(ai);local X=W~=nil and g.ownsReload(ai);if W and not X then V*=y(ai,W);
end if ai.r15 then V=ae(ai,V);end local Y=ai; if(Y.rcV or 0)~=0 or(Y.rc or 0)~=0
then Y.rcV=(Y.rcV or 0)+(-(Y.rc or 0)*700-Y.rcV*34)*aj; Y.rc=(Y.rc or 0)+Y.rcV*aj;
Y.rbV=(Y.rbV or 0)+(-(Y.rb or 0)*900-Y.rbV*40)*aj; Y.rb=(Y.rb or 0)+Y.rbV*aj; if
math.abs(Y.rc)<1e-4 and math.abs(Y.rcV)<1e-3 and math.abs(Y.rb)<1e-4 and math.
abs(Y.rbV)<1e-3 then Y.rc,Y.rcV,Y.rb,Y.rbV=0,0,0,0; end V*=CFrame.new(0,0,math.
clamp(Y.rb,-0.1,0.4))*CFrame.Angles(math.clamp(Y.rc,-0.1,0.35),0,0);end local Z=(
ai).lGripCF; local _=nil;(ai).magDelta=nil; if W and not X then local av,aw=z(ai,W,
V);_=av; Z=CFrame.new(av)*Z.Rotation; if aw and ar.magHome then(ai).magDelta=CFrame
.new(av-ar.magHome);end end if ai.r15 then af((_x37707852b2cfp[64]),ai,V,(ai).rGripCF);if ai.
class~=(_x37707852b2cfp[59])and ai.class~=(_x37707852b2cfp[60])then af((_x37707852b2cfp[56]),ai,V,Z);end end(ai).c0=V; if
not ai.r15 and ai.anims then local av=as.CFrame*V; local aw=ai.anims; for ax,ay in
ipairs({{F[(_x37707852b2cfp[16])],av*aw.Gun},{F[(_x37707852b2cfp[17])],av*aw.Gun*aw.RArm:
Inverse()*aw.LArm}})do local az=ay[1];if az then local aA=ay[2]*CFrame.new(0,0.35
,0);az.Transform=(az).C0:Inverse()*as.CFrame:Inverse()*aA*(az).C1; ai.last[az]=az.
Transform; end end local ax=F[(_x37707852b2cfp[17])];if _ and ax then local ay=as.CFrame
*(ax.C0*CFrame.new(0,0.5,0)).Position; local az=av*_; if(az-ay).Magnitude>0.05
then local aA=CFrame.lookAt(ay,az)*CFrame.Angles(ad(90),0,0)*CFrame.new(0,-1,0);
ax.Transform=ax.C0:Inverse()*as.CFrame:Inverse()*aA*ax.C1; ai.last[ax]=ax.
Transform; end end end local av,aw=pcall(g.apply,ai,aj,V,at,T,W,function(av,aw,ax
)if ai.r15 then af(av,ai,aw,ax or(if av==(_x37707852b2cfp[64])then(ai).rGripCF else(ai).
lGripCF));elseif ai.anims then local ay=F[av..(_x37707852b2cfp[87])];if ay then local az=ai.
anims; local aA=if av==(_x37707852b2cfp[64])then aw*az.Gun*CFrame.new(0,0.35,0)else aw*az.Gun*
az.RArm:Inverse()*az.LArm*CFrame.new(0,0.35,0);ay.Transform=ay.C0:Inverse()*aA*ay
.C1; ai.last[ay]=ay.Transform; end end end);if av and aw then(ai).c0=aw;(ai).
magDelta=nil; elseif not av and#i.errors<20 then table.insert(i.errors,
(_x37707852b2cfp[88])..tostring(aw));end end end local ai={[0]=(_x37707852b2cfp[89]),[1]=(_x37707852b2cfp[85]),[2]=
(_x37707852b2cfp[84]),[3]=(_x37707852b2cfp[86])};function i.setPoses(aj)for ak=1,#aj-1,2 do local al,am=aj[ak
],aj[ak+1];if typeof(al)==(_x37707852b2cfp[90])and al~=h and type(am)==(_x37707852b2cfp[78])then local an
=am%8; am=am//8; local ao=am%2==1; am=am//2; local ap=ai[am%4]or(_x37707852b2cfp[89]);am=am//4;
local aq=(am%128)/63-1; am=am//128; local ar=(am%128)/127; am=am//128; local as=am/
1023*2.9-1.45; local at=j[al];if not at then at={};j[al]=at; end at.pitch,at.aim,at.
stance,at.lean,at.sprint=as,ar,ap,aq,ao; at.flags=bit32.band(an,3);at.sliding=
bit32.band(an,4)~=0; end end end local aj={pitch=0,aim=0,stance=(_x37707852b2cfp[89]),lean=0,
sprint=false};local function ak(al)local am=a:GetPlayerFromCharacter(al);if am==h
then return i.localPose or aj; end if am then return j[am]or aj; end return{pitch=
al:GetAttribute((_x37707852b2cfp[91]))or 0,aim=al:GetAttribute((_x37707852b2cfp[92]))or 0,stance=al:
GetAttribute((_x37707852b2cfp[93]))or(_x37707852b2cfp[89]),lean=al:GetAttribute((_x37707852b2cfp[94]))or 0,sprint=
al:GetAttribute((_x37707852b2cfp[95]))==true,sliding=al:GetAttribute((_x37707852b2cfp[96]))==true
};end local function al()for am,an in pairs(k)do if not am:IsDescendantOf(
workspace)then p(an);k[am]=nil; continue; end local ao=(an).visual; local ap=(an).
torso; local aq=(an).c0; if ao and ap and aq and am:IsDescendantOf(workspace)then
local ar=am==h.Character and not(i.client and(i.client.showSelf or i.client.
thirdPerson));local as=ap.CFrame*aq; local at=(an).magDelta; if at then for au,av
in ipairs(ao.offsets)do ao.cframes[au]=if ao.isMag[au]then as*at*av else as*av;
end else for au,av in ipairs(ao.offsets)do ao.cframes[au]=as*av; end end
workspace:BulkMoveTo(ao.parts,ao.cframes,Enum.BulkMoveMode.FireCFrameChanged);
local au=if ar then 1 else 0; if ao.hidden~=au then ao.hidden=au; for av,aw in
ipairs(ao.parts)do aw.LocalTransparencyModifier=au; end for av,aw in ipairs(ao.
decals or{})do aw.LocalTransparencyModifier=au; end for av,aw in ipairs(ao.model:
GetDescendants())do if aw:IsA((_x37707852b2cfp[32]))then aw.Enabled=au==0; end end end end
end end function i.kick(am,an)local ao=am and k[am];if not ao then return; end g.
fire(ao);local ap=(d.Game.Body or{}).ThirdPersonRecoil; if ap==false then return;
end ap=if type(ap)==(_x37707852b2cfp[78])then ap else 1; local aq=type(an)==(_x37707852b2cfp[97])and an.
Recoil or{};local ar=ao; ar.rcV=(ar.rcV or 0)+(tonumber(aq.Kick)or 1)*4.5*ap; ar.
rbV=(ar.rbV or 0)+(tonumber(aq.Back)or 0.12)*22*ap; end function i.muzzle(am)
local an=k[am];local ao=an and(an).visual; return ao and(ao.handle:FindFirstChild(
(_x37707852b2cfp[36])));end local am=1; local an={};local function ao(ap)if ap.Name==(_x37707852b2cfp[37])
and ap:IsA((_x37707852b2cfp[98]))then local aq=ap.Parent; if aq and aq:IsA((_x37707852b2cfp[98]))then an[aq]=
true; end end end function i.start(ap)i.client=ap; b:BindToRenderStep(
(_x37707852b2cfp[22]),Enum.RenderPriority.Camera.Value+2,al);for aq,ar in ipairs(
workspace:GetDescendants())do ao(ar);end workspace.DescendantAdded:Connect(ao);b.
PreSimulation:Connect(function(aq)am+=aq; if am>1 then am=0; for ar,as in ipairs(a
:GetPlayers())do if as.Character then aa(as.Character);end end for ar in pairs(an
)do if ar.Parent and ar:FindFirstChild((_x37707852b2cfp[37]))then aa(ar);else an[ar]=nil; end
end for ar,as in pairs(k)do if next(as.joints)==nil then as.joints=n(as.model,as
.r15);end local at=as.model:FindFirstChild((_x37707852b2cfp[37]));if at and(as.gun~=at or not
as.gunJoint or(as.r15 and#as.ik==0))then s(as);end end end local ar=workspace.
CurrentCamera.CFrame; local as,at=ar.Position,ar.LookVector; local au=a.
LocalPlayer.Character; for av,aw in pairs(k)do if av.Parent then local ax=(av:
FindFirstChild((_x37707852b2cfp[14])));local ay=if ax then ax.Position-as else nil;
local az=if ay then ay.Magnitude else 0; local aA=av==au or az<15 or(ay):Dot(at)>
az*0.25;(aw).camDist=if av==au then 0 else az; if ax and az<600 and aA then local
D,E=pcall(ah,aw,aq,ak(av));if not D and#i.errors<20 then table.insert(i.errors,
tostring(E));end end end end end);end return i;