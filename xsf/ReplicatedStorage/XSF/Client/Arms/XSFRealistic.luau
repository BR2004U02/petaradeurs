-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="9a0d5060b483"
local _x04d809035f36p={"\077\106\096\097\124","\073\109\096\096\104\097","\086\109\106\099","\084\109\106\111\125","\080\108\113\105\102","\070\107\106\097","\073\097\119\108\084\101\118\112","\076\101\106\096","\066\107\118\097\069\118\105","\077\106\096\097\124\053","\084\109\106\111\125\053","\081\116\116\097\118\069\118\105","\053","\054","\055","\083\107\118\104\096\073\107\096\097\104","\092\087\066\091\067\118\109\116\087\107\104\114\097","\074\107\096\097\119","\070\101\119\097\084\101\118\112","\076\101\106\096\104\097","\069\109\105\084\101\118\112","\084\101\118\112","\069\119\119\097\112\087\097\118\114\109\103\097","\071\107\104\107\118\055","\084\104\101\125\097\118\119","\087\108\109\118\112","\069\103\103\097\119\119\107\118\125","\070\107\096\125\071\107\104\107\118\119","\086\109\099\108\112\081\116\116\097\118\069\118\105","\086\109\099\108\112\036\069\118\105","\069\118\105\073\107\096\097\104","\092\087\066\069\118\105\086","\092\087\066\069\118\105\072","\073\107\096\097\104","\092\087\066\069\118\105\119","\087\111\109\106\069\116\116\097\101\118\101\106\103\097","\087\113\118\098\101\103\097\069\116\116\097\101\118\101\106\103\097","\086","\092\087\066\091\080\118\109\099\099\097\118\084\107\109\106\112","\120","\092\087\066\091\067\118\109\116\072\109\098\112","\092\087\066\091\067\118\109\116\086\097\101\103\108","\080\118\109\099\099\097\118","\082\097\103\112\107\118\055","\106\113\105\102\097\118","\092\087\066\091\067\118\109\116\083\118\101\116","\072"};for i,s in ipairs(_x04d809035f36p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),4))end;_x04d809035f36p[i]=table.concat(t)end;local a={};a.__index=a; local b={(_x04d809035f36p[1]),(_x04d809035f36p[2]),(_x04d809035f36p[3]),(_x04d809035f36p[4])};local c={(_x04d809035f36p[1]),
(_x04d809035f36p[2]),(_x04d809035f36p[3]),(_x04d809035f36p[4]),(_x04d809035f36p[5])};local d={Index=0.046,Middle=0.048,Ring=0.045,
Pinky=0.04,Thumb=0.05};local e={Index=0.078,Middle=0.081,Ring=0.077,Pinky=0.068,
Thumb=0.09};local f={Index={86,100,70},Middle={88,102,72},Ring={90,104,74},Pinky=
{92,106,76},Thumb={34,52,60}};local g={40,76,48};local h={Index={14,20,12},Middle=
{20,26,14},Ring={24,30,16},Pinky={28,34,18},Thumb={6,12,10}};local i=26; local j={
Index={58,72,40},Middle={62,76,44},Ring={66,78,46},Pinky={70,80,48},Thumb={26,34
,30}};local k={Index={38,70,44},Middle={72,92,60},Ring={76,94,62},Pinky={80,96,64
},Thumb={30,46,50,-80}};local l={};local function m(n,o,p)local q=o.Unit; local r=p
-q*p:Dot(q);if r.Magnitude<1e-5 then r=q:Cross(Vector3.zAxis);end return CFrame.
fromMatrix(n,r.Unit,q);end local n={R=CFrame.fromMatrix(Vector3.zero,Vector3.
xAxis,-Vector3.yAxis),L=CFrame.fromMatrix(Vector3.zero,-Vector3.xAxis,-Vector3.
yAxis)};local function o(p,q)local r={};local s=nil; for t,u in ipairs(p:
GetDescendants())do if u:IsA((_x04d809035f36p[6]))then r[u.Name]=u; elseif u:IsA((_x04d809035f36p[7]))and
not s then s=u; end end local function t(u)return r[u].WorldPosition; end local u=
(t((_x04d809035f36p[8]))-t((_x04d809035f36p[9]))).Unit; local v=(u:Cross(t((_x04d809035f36p[10]))-t((_x04d809035f36p[11])))*q).Unit;
local w={};w.UpperArm=m(t((_x04d809035f36p[12])),t((_x04d809035f36p[9]))-t((_x04d809035f36p[12])),v);w.ForeArm=m(t(
(_x04d809035f36p[9])),t((_x04d809035f36p[8]))-t((_x04d809035f36p[9])),v);w.Hand=m(t((_x04d809035f36p[8])),u,v);local x={};for y,z in
ipairs(c)do local A,B,C=t(z..(_x04d809035f36p[13])),t(z..(_x04d809035f36p[14])),t(z..(_x04d809035f36p[15]));local D=if z==(_x04d809035f36p[5])then v
else v; w[z..(_x04d809035f36p[13])]=m(A,B-A,D);w[z..(_x04d809035f36p[14])]=m(B,C-B,D);w[z..(_x04d809035f36p[15])]=m(C,C-B,D);x[z]={(B-A).
Magnitude,(C-B).Magnitude,e[z]};end local y,z={},{};for A,B in pairs(w)do y[A]=B:
Inverse()*r[A].WorldCFrame; end for A,B in ipairs(c)do z[B..(_x04d809035f36p[13])]=w.Hand:Inverse()
*w[B..(_x04d809035f36p[13])];z[B..(_x04d809035f36p[14])]=w[B..(_x04d809035f36p[13])]:Inverse()*w[B..(_x04d809035f36p[14])];z[B..(_x04d809035f36p[15])]=w[B..(_x04d809035f36p[14])]:Inverse()*w
[B..(_x04d809035f36p[15])];end return{bones=r,mesh=s,off=y,rel=z,len=x,sign=q};end local function p(
q,r,s,t,u)local v=q.rel; local w=r*v[s..(_x04d809035f36p[13])]*CFrame.Angles(0,u or 0,math.rad(t[1]
));local x=w*v[s..(_x04d809035f36p[14])]*CFrame.Angles(0,0,math.rad(t[2]));local y=x*v[s..(_x04d809035f36p[15])]*
CFrame.Angles(0,0,math.rad(t[3]));return w,x,y; end local q=true; local function r(
s,t,u,v,w)local x=Instance.new((_x04d809035f36p[16]));x.Name=(_x04d809035f36p[17]);local y=t:
Clone();local z={};local A=y:FindFirstChild((_x04d809035f36p[18]));for B,C in ipairs(y:
GetDescendants())do if C:IsA((_x04d809035f36p[19]))then local D=C.Transparency<0.99 and C.
Name~=(_x04d809035f36p[20])and C.Name~=(_x04d809035f36p[21])and not(A and C:IsDescendantOf(A));C.CanQuery=
D; C.Transparency=1; C.Anchored=true; if D then table.insert(z,C);end end end y.
Parent=x; local B=(y:FindFirstChild((_x04d809035f36p[20])));if B then u=B.CFrame*u; end local C=
Instance.new((_x04d809035f36p[22]));C.Shape=Enum.PartType.Cylinder; C.Anchored=true; C.CanQuery=
false; C.CanCollide=false; C.Transparency=1; C.Parent=x; x.Parent=workspace.
CurrentCamera; local D=OverlapParams.new();D.FilterType=Enum.RaycastFilterType.
Include; D.FilterDescendantsInstances=z; local function E(F,G,H,I)local J=G-F;
local K=J.Magnitude; if K<1e-4 then return false; end C.Size=Vector3.new(K,H*1.9,H
*1.9);C.CFrame=CFrame.lookAt((F+G)/2,G)*CFrame.Angles(0,math.rad(90),0);for L,M in
ipairs(x:GetPartsInPart(C,D))do if not I[M]then return true; end end return false;
end local F=80; local function G(H,I)local J,K,L=p(s,u,H,I,if H==(_x04d809035f36p[5])and v and
q then math.rad(F)else nil);local M=s.len[H];return{{J.Position,K.Position},{K.
Position,L.Position},{L.Position,L.Position+L.UpVector*M[3]}};end local H={};local
I=0; for J,K in ipairs(c)do local L=if K==(_x04d809035f36p[1])and v then g else f[K];local M=d[
K];local N={{},{},{}};for O,P in ipairs(G(K,{0,0,0}))do C.Size=Vector3.new((P[2]-P
[1]).Magnitude,M*1.9,M*1.9);C.CFrame=CFrame.lookAt((P[1]+P[2])/2,P[2])*CFrame.
Angles(0,math.rad(90),0);for Q,R in ipairs(x:GetPartsInPart(C,D))do N[O][R]=true;
end if next(N[O])then I+=1; end end local O={0,0,0};local P={false,false,false};
local Q=false; for R=1,i do local S=R/i; local T=table.clone(O);for U=1,3 do if not
P[U]then T[U]=L[U]*S*w; end end local U=G(K,T);local V=0; for W=1,3 do if E(U[W][1]
,U[W][2],M,N[W])then V=W; break; end end if V>0 then Q=true; for W=1,V do P[W]=true;
end if P[3]then break; end else O=T; end end if K==(_x04d809035f36p[5])and v and q then O[4]=F;
end H[K]={angles=O,contact=Q};end local J=(s.rel.Middle1).Position; local K=u*(J*
0.5);local L=-u.XVector; local function M(N,O)C.Shape=Enum.PartType.Ball; C.Size=
Vector3.one*O*2; C.CFrame=CFrame.new(N);local P=#x:GetPartsInPart(C,D)>0; C.Shape=
Enum.PartType.Cylinder; return P; end local N={touch=M(K+L*0.045,0.04),sunk=M(K,
0.028)};x:Destroy();return H,I,N; end local function s(t,u,v,w)local x=0; for y,z in
ipairs(b)do if not(v and z==(_x04d809035f36p[1]))then local A=t[z];local B=A.angles[1]+A.
angles[2]+A.angles[3];x+=(if A.contact then 100 else 0)-math.abs(B-170)*0.4; end
end if t.Thumb.contact then x+=40; end if w then if w.touch then x+=140; end if w.
sunk then x-=260; end end return x-u*(if v then 15 else 60);end local function t(u
,v,w,x,y,z,A,B)local C,D,E=nil,-math.huge,Vector3.zero; local F=math.floor(z/0.05
+0.5);for G=-F,F do for H,I in ipairs(if x then{-0.05,0,0.05}else{-0.05,0,0.05,
0.1,0.15})do local J=Vector3.new(I,0,G*0.05);local K,L,M=r(u,v,CFrame.new(J)*w,x,
y);local N=s(K,L,x,M);if A then local O=(CFrame.new(J)*w*u.rel.Index1).Position; N
-=math.max(0,(O-A).Magnitude-(B or 0.17))*2000; end if N>D then C,D,E=K,N,J; end
end end return C,E; end local function u(v,w,x)local y=v.len.Index; local z,A=nil,
math.huge; for B=0,70,7 do for C=0,100,10 do for D=0,60,10 do local E,F,G=p(v,w,
(_x04d809035f36p[1]),{B,C,D});local H=G.Position+G.UpVector*y[3]*0.55; local I=(H-x).Magnitude;
if I<A then z,A={B,C,D},I; end end end end return if A<0.12 then z else nil; end
local function v(w,x,y)local z=(x:FindFirstChild((_x04d809035f36p[20])));if not z then return
nil; end local A=w.len.Thumb; local B={};for C=50,125,15 do for D=0,30,10 do for F=
0,45,15 do for G=0,60,15 do local H={D,F,G};local I,J,K=p(w,y,(_x04d809035f36p[5]),H,math.rad(
C));local L=K.Position+K.UpVector*A[3];local M=math.abs(L.X)+math.abs(K.Position.X
)*0.6+math.max(0,L.Z-(I.Position.Z-0.15))*2+math.abs(L.Y-I.Position.Y)*0.5; if L.
X>0.02 then M+=1; end table.insert(B,{cost=M,a={D,F,G,C},c2=J,c3=K,tip=L});end end
end end table.sort(B,function(C,D)return C.cost<D.cost; end);local C=Instance.new(
(_x04d809035f36p[16]));C.Name=(_x04d809035f36p[17]);local D=x:Clone();local F={};local G=D:
FindFirstChild((_x04d809035f36p[18]));for H,I in ipairs(D:GetDescendants())do if I:IsA(
(_x04d809035f36p[19]))then local J=I.Transparency<0.99 and I.Name~=(_x04d809035f36p[20])and I.Name~=
(_x04d809035f36p[21])and not(G and I:IsDescendantOf(G));I.CanQuery=J; I.Transparency=1; I.
Anchored=true; if J then table.insert(F,I);end end end D.Parent=C; local H=((D:
FindFirstChild((_x04d809035f36p[20])))).CFrame; local I=Instance.new((_x04d809035f36p[22]));I.Shape=Enum.
PartType.Cylinder; I.Anchored=true; I.CanQuery=false; I.CanCollide=false; I.
Transparency=1; I.Parent=C; C.Parent=workspace.CurrentCamera; local J=OverlapParams
.new();J.FilterType=Enum.RaycastFilterType.Include; J.FilterDescendantsInstances=F;
local function K(L,M)local N=M-L; if N.Magnitude<1e-4 then return false; end I.
Size=Vector3.new(N.Magnitude,d.Thumb*1.9,d.Thumb*1.9);I.CFrame=H*(CFrame.lookAt((
L+M)/2,M)*CFrame.Angles(0,math.rad(90),0));return#C:GetPartsInPart(I,J)>0; end
local L=nil; for M,N in ipairs(B)do if M>160 then break; end if not K(N.c2.
Position,N.c3.Position)and not K(N.c3.Position,N.tip)then L=N; break; end end C:
Destroy();return(L or B[1]).a; end local w=Color3.fromRGB(108,118,98);local x={};
local function y(z)local A=x[z];if A~=nil then return A or nil; end x[z]=false;
local B,C=pcall(function()return game:GetService((_x04d809035f36p[23])):
CreateEditableImageAsync(Content.fromUri(z));end);if not B or not C then return
nil; end local D=C.Size; local F,G=math.floor(D.X*19/585),math.floor(D.Y*355/559);
local H,I=math.floor(D.X*256/585),math.floor(D.Y*128/559);local J,K=pcall(
function()return C:ReadPixelsBuffer(Vector2.new(F,G),Vector2.new(H,I));end);pcall(
function()C:Destroy();end);if not J then return nil; end local L,M,N,O=0,0,0,0; for
P=0,H*I-1,7 do local Q=P*4; if buffer.readu8(K,Q+3)>200 then L+=buffer.readu8(K,Q
);M+=buffer.readu8(K,Q+1);N+=buffer.readu8(K,Q+2);O+=1; end end if O<20 then return
nil; end local P=Color3.fromRGB(L/O,M/O,N/O);x[z]=P; return P; end local function z(
A)if typeof(A.SleeveColor)==(_x04d809035f36p[24])then return A.SleeveColor,false; end if A.
PlayerClothing==false then return w,false; end local B=game:GetService((_x04d809035f36p[25]))
.LocalPlayer.Character; if not B then return w,false; end local C=B:
FindFirstChildOfClass((_x04d809035f36p[26]));if C then local D=y(C.ShirtTemplate);return if D
then D else w,false; end for D,F in ipairs(B:GetChildren())do if F:IsA(
(_x04d809035f36p[27]))then local G=F.AccessoryType; if G==Enum.AccessoryType.Shirt or G==
Enum.AccessoryType.TShirt or G==Enum.AccessoryType.Sweater or G==Enum.
AccessoryType.Jacket or G==Enum.AccessoryType.DressSkirt then local H=F:
FindFirstChild((_x04d809035f36p[20]));local I=if H and H:IsA((_x04d809035f36p[19]))then H.Color else w;
return I:Lerp(Color3.new(0,0,0),0.22),false; end end end local D=B:
FindFirstChildOfClass((_x04d809035f36p[28]));local F=B:FindFirstChild((_x04d809035f36p[29]))or B
:FindFirstChild((_x04d809035f36p[30]));local G=(D and D.RightArmColor3)or(F and(F).Color);if
G then return G,true; end return w,false; end function a.new(A,B)B=B or{};local C=
script.Parent.Parent.Parent.Assets:FindFirstChild((_x04d809035f36p[31]));local D=C and C:
FindFirstChild((_x04d809035f36p[32]));local F=C and C:FindFirstChild((_x04d809035f36p[33]));if not(D and F
)then return require(script.Parent.XSFSimple).new(A,B);end local G=setmetatable({
},a);G.upper=B.UpperLength or 1.2; G.fore=B.ForeLength or 1.15; G.protract=B.
Protract or 0.9; G.wristOffset=B.WristOffset or CFrame.new(0,-0.5,0);G.palm={R=B.
PalmR or 0.17,L=B.PalmL or 0.05};G.shoulders={R=B.RightShoulder or Vector3.new(
0.78,-1.1,0.35),L=B.LeftShoulder or Vector3.new(-0.78,-1.1,0.35)};local H=
Instance.new((_x04d809035f36p[34]));H.Name=(_x04d809035f36p[35]);G.model=H; G.rigs={};G.parts={};for I,J in
pairs({R=D,L=F})do local K=J:Clone();K.Parent=H; local L,M=z(B);local N=M and C:
FindFirstChild((_x04d809035f36p[36]));for O,P in ipairs(K:GetDescendants())do if P:
IsA((_x04d809035f36p[37]))then if N then local Q=N:Clone();Q.Name=P.Name; Q.Parent=P
.Parent; P:Destroy();end end end for O,P in ipairs(K:GetDescendants())do if P:IsA(
(_x04d809035f36p[19]))then P.Color=L; P.Anchored=true; P.CanCollide=false; P.CanQuery=false; P.
CanTouch=false; P.CastShadow=false; table.insert(G.parts,P);end end G.rigs[I]=o(K,
if I==(_x04d809035f36p[38])then 1 else-1);G.rigs[I].root=K.PrimaryPart or G.rigs[I].mesh; end local
I=G.rigs.R.bones; if not B.UpperLength then G.upper=(I.ForeArm.WorldPosition-I.
UpperArm.WorldPosition).Magnitude; end if not B.ForeLength then G.fore=(I.Hand.
WorldPosition-I.ForeArm.WorldPosition).Magnitude; end G.curls={R=h,L=h};G.shift={R
=Vector3.zero,L=Vector3.zero};G.grip=nil; G.trigger=0; H.Parent=A; return G; end
function a:attachGun(A,B,C,D,F)C=C*CFrame.new(-self.palm.R,0,0);if D then D=D*
CFrame.new(self.palm.L,0,0);end local G=A:GetAttribute((_x04d809035f36p[39]));if G
then B..=(_x04d809035f36p[40])..tostring(G);end local H=A:GetAttribute((_x04d809035f36p[41]));if H then B
..=(_x04d809035f36p[40])..tostring(H);end local I=l[B];if not I then I={shift={}};local J; local K=A:
GetAttribute((_x04d809035f36p[42]));local L=(A:FindFirstChild((_x04d809035f36p[43])));local M=(A:
FindFirstChild((_x04d809035f36p[20])));local N=nil; if L and M and L:IsA((_x04d809035f36p[19]))and L.
Transparency<1 then local O=M.CFrame:PointToObjectSpace(L.Position);local P=L.
Size.Magnitude*0.25; N=O+Vector3.new(0,-P*0.4,-P*0.6);elseif typeof(A:
GetAttribute((_x04d809035f36p[39])))==(_x04d809035f36p[44])then N=A:GetAttribute(
(_x04d809035f36p[39]))+Vector3.new(0,-0.02,-0.02);end local O=Vector3.zero; local P=A
:GetAttribute((_x04d809035f36p[41]));local Q=N; if N and typeof(P)==(_x04d809035f36p[44])then Q=N+P;
end if Q then local R=C*n.R; local S=if F then Vector3.new(-0.19,0.15,0.09)else
Vector3.new(-0.14,0.07,0.06);local T=(R*self.rigs.R.rel.Index1).Position; local U=
Q-R:VectorToWorldSpace(S);if(U-T).Magnitude>0.06 then O=U-T; end end C=CFrame.new(
O)*C; local R=if type(K)==(_x04d809035f36p[45])then K elseif F then 0.1 else 0.4; if N then R=
math.min(R,if F then 0.2 else 0.1);end local S=if F then 0.25 else nil; q=D~=nil; I
.R,J=t(self.rigs.R,A,C*n.R,true,1,R,Q,S);local T=Vector3.zero; if N then local U=
u(self.rigs.R,CFrame.new(J)*C*n.R,N);if U then local V,W,X=p(self.rigs.R,CFrame.
new(J)*C*n.R,(_x04d809035f36p[1]),U);local Y=N-(X.Position+X.UpVector*self.rigs.R.len.Index[3]
*0.55);Y=Vector3.new(0,Y.Y,0);if Y.Magnitude>0.02 then T=if Y.Magnitude>0.09 then
Y.Unit*0.09 else Y; local Z=t(self.rigs.R,A,CFrame.new(J+T)*C*n.R,true,1,0,Q,S);if
Z then I.R=Z; end end end end I.shift.R=C:VectorToObjectSpace(J+O+T);for U,W in
ipairs({(_x04d809035f36p[2]),(_x04d809035f36p[3]),(_x04d809035f36p[4])})do local X=I.R[W];if X and X.angles[1]+X.angles[
2]+X.angles[3]<130 then I.R[W]={angles=k[W],contact=true};end end if A:
GetAttribute((_x04d809035f36p[46]))then local U={};for W,X in pairs(k)do U[W]={angles=X,
contact=true};end I.R=U; end if N then local U=u(self.rigs.R,CFrame.new(J+T)*C*n.R
,N);if U then I.R.Index={angles=U,contact=true};end end if D then local U=v(self.
rigs.R,A,CFrame.new(J+T)*C*n.R);if U then I.R.Thumb={angles=U,contact=true};end
local W; I.L,W=t(self.rigs.L,A,D*n.L,false,if F then 0.72 else 1,if F then 0.05
else 0.15);I.shift.L=D:VectorToObjectSpace(W);end l[B]=I; end self.grip=I; self.
pistol=F; self.gripHand={R=C,L=D};for J,K in ipairs({(_x04d809035f36p[38]),(_x04d809035f36p[47])})do local L=I[K];if L
then local M={};for N,O in pairs(L)do M[N]=O.angles; end self.curls[K]=M; self.
shift[K]=I.shift[K]or Vector3.zero; else self.curls[K]=h; end end end function a:
setTrigger(A)self.trigger=A; end function a:setVisible(A)local B=if A then 0 else
1; for C,D in ipairs(self.parts)do D.LocalTransparencyModifier=B; end end local 
function A(B,C,D,F)local G,H=B.upper,B.fore; local I=G+H-0.02; local J=D-C; local K
=J.Magnitude; if K>I then local L=math.min(K-I,B.protract);C+=J.Unit*L; J=D-C; K=J.
Magnitude; end local L=if K>1e-4 then J/K else Vector3.new(0,0,-1);K=math.clamp(K,
math.abs(G-H)+0.05,I);local M=(G*G-H*H+K*K)/(2*K);local N=math.sqrt(math.max(G*G-M
*M,0));local O=F-L*F:Dot(L);if O.Magnitude<1e-4 then O=Vector3.new(0,-1,0);end O=O.
Unit; return C,C+L*M+O*N,C+L*K; end local B={flex=70,ext=60,thumb=20,little=35};
local function C(D,F)local G=D:Cross(F);if G.Magnitude<1e-6 then return CFrame.
identity; end return CFrame.fromAxisAngle(G.Unit,math.atan2(G.Magnitude,D:Dot(F))
);end function a:_poleR(D,F,G)if not self.wristAware then return D; end local H=D.
Unit-G.YVector*1.5; local I=H:Dot(F);if I<0.1 then H+=F*(0.1-I);end return H; end
local function D(F,G,H,I,J)local K=J or 0; local L=F.Rotation:Inverse()*(H-G).
Unit; local M=math.deg(math.atan2(L.X,L.Y));local N=I*math.deg(math.asin(math.
clamp(L.Z,-1,1)));return math.max(0,M-B.flex+K,-B.ext+K-M,N-B.little+K,-B.thumb+K
-N);end local F={side=0.3,behind=0.15,above=0.25,steps=36};function a:_poleFollow(
G,H,I,J,K)if not self.elbowFollow then return H; end local L=if G==(_x04d809035f36p[47])then-1 else
1; local M=I.Position; local N=M-J; if N.Magnitude<1e-3 then return H; end local O=N
.Unit; local P=H-O*H:Dot(O);if P.Magnitude<1e-4 then return H; end P=P.Unit; local Q
=O:Cross(P);local R=K:PointToObjectSpace(J).Y; local function S(T)local U=P*math.
cos(T)+Q*math.sin(T);local W,X,Y=A(self,J,M,U);local Z=K:PointToObjectSpace(X);
local _=(if G==(_x04d809035f36p[38])then Z.X>=F.side else Z.X<=-F.side)and Z.Z<=F.behind and Z.Y<=
R+F.above; return D(I,X,Y,L,5),_; end local T=0; if S(0)>0 then local U,W=nil,math.
huge; local X,Y,Z=nil,math.huge,math.huge; for _=1,F.steps-1 do local aa=_*2*math.
pi/F.steps; if aa>math.pi then aa-=2*math.pi; end local ab,ac=S(aa);if ac then
local ad=math.abs(aa);if ab<=0 and ad<W then U,W=aa,ad; end if ab<Y-0.5 or(math.
abs(ab-Y)<=0.5 and ad<Z)then X,Y,Z=aa,ab,ad; end end end local aa=S(0);T=U or(if X
and Y<aa then X else 0);end self.followTh=self.followTh or{};local aa=self.
followTh[G]or T; local ab=math.clamp(self.dt or 1/60,0,0.1);local ac=(T-aa+math.pi
)%(2*math.pi)-math.pi; aa+=ac*math.min(1,ab*10);self.followTh[G]=aa; return P*math.
cos(aa)+Q*math.sin(aa);end local aa={Thumb=-0.1,Index=0,Middle=0.12,Ring=0.24,
Pinky=0.36};local function ab(ac,ad,G,H,I,J,K)local L,M=ac.bones,ac.off; local N=I
.XVector; local function O(P,Q)L[P].WorldCFrame=Q*M[P];end O((_x04d809035f36p[12]),m(ad,G-ad,
N));O((_x04d809035f36p[9]),m(G,H-G,N));local P=m(H,I.YVector,N);O((_x04d809035f36p[8]),P);for Q,R in ipairs(c
)do local S=J[R]or h[R];if R==(_x04d809035f36p[1])and K>0 then S={S[1]+4*K,S[2]+10*K,S[3]+6*K};
end local T,U,W=p(ac,P,R,S,S[4]and math.rad(S[4]));O(R..(_x04d809035f36p[13]),T);O(R..(_x04d809035f36p[14]),U);O(R..(_x04d809035f36p[15])
,W);end end function a:update(ac,ad,G,H,I,J)local K=I or Vector3.zero; local L=os.
clock();local M=math.clamp(L-(self.lastT or L),0,0.1);self.lastT=L; local N=ac:
PointToObjectSpace(ad.Position);self.restRoot=if self.restRoot then self.restRoot
:Lerp(N,1-math.exp(-1.2*M))else N; local O=(N-self.restRoot)*0.35; K+=Vector3.new(
math.clamp(O.X,-0.25,0.25),math.clamp(O.Y,-0.25,0.25),math.clamp(O.Z,-0.2,0.2));
local P=ac.UpVector:Lerp(ad.UpVector,0.45);local Q=-(if P.Magnitude>1e-3 then P.
Unit else ac.UpVector);local R=ac.RightVector:Lerp(ad.RightVector,0.45);R=if R.
Magnitude>1e-3 then R.Unit else ac.RightVector; local S=-ac.LookVector; local T=ad
*G*self.wristOffset; local U=ad*H*self.wristOffset; if J then U*=J; end T*=CFrame.
new(-self.palm.R,0,0);U*=CFrame.new(self.palm.L,0,0);T*=CFrame.new(self.shift.R);U
*=CFrame.new(self.shift.L);local W={R=T*n.R,L=U*n.L};local X=self.holdTarget or 0;
self.hold=(self.hold or 0)+(X-(self.hold or 0))*math.min(1,(self.dt or 1/60)*14);
local Y=self.freeTarget or 0; self.free=(self.free or 0)+(Y-(self.free or 0))*
math.min(1,(self.dt or 1/60)*10);local Z=if(self.regripUntil or 0)>L then(self.
regripTarget or 0)else 0; self.regrip=(self.regrip or 0)+(Z-(self.regrip or 0))*
math.min(1,M*11);local _=if self.pistol then{R=Q+R*0.35+S*0.1,L=Q-R*0.25+S*0.1}
else{R=Q+R*0.55+S*0.15,L=Q-R*0.7+S*0.15};for ae,af in ipairs({(_x04d809035f36p[38]),(_x04d809035f36p[47])})do local
ag=self.rigs[af];local ah=W[af];local ai=if af==(_x04d809035f36p[38])and self.poleR and self.
shoulderR then self.shoulderR else ac*(self.shoulders[af]+K);local aj=if af==(_x04d809035f36p[38])
then(self.poleR or self:_poleR(_.R,Q,ah))else _[af];if not(af==(_x04d809035f36p[38])and(self.poleR
or self.wristAware))then aj=self:_poleFollow(af,aj,ah,ai,ac);end if af==(_x04d809035f36p[38])then
self.poleR=nil; self.shoulderR=nil; end local ak,al,am=A(self,ai,ah.Position,aj);ag
.root.CFrame=CFrame.new(ak);local an=self.curls[af];if af==(_x04d809035f36p[47])and(self.hold>0.01
or self.free>0.01)then local ao={};for ap,aq in ipairs(c)do local ar=an[aq]or h[
aq];local as={};for at=1,3 do local au=ar[at]+(h[aq][at]-ar[at])*self.free; as[at]=
au+(j[aq][at]-au)*self.hold; end ao[aq]=as; end an=ao; elseif af==(_x04d809035f36p[38])and self.
regrip>0.01 then local ao={};for ap,aq in ipairs(c)do local ar=an[aq]or h[aq];
local as=aa[aq]or 0; local at=math.clamp((self.regrip-as)/(1-0.36),0,1)*(if aq==
(_x04d809035f36p[5])then 0.85 else 0.5);local au={};for av=1,3 do au[av]=ar[av]+(h[aq][av]-ar[
av])*at; end au[4]=ar[4];ao[aq]=au; end an=ao; end ab(ag,ak,al,am,ah,an,if af==(_x04d809035f36p[38])
then self.trigger else 0);end end function a:clampWrist(ac,ad,ae,af)local ag=af
or Vector3.zero; local ah=ac:PointToObjectSpace(ad.Position);local ai=(ah-(self.
restRoot or ah))*0.35; ag+=Vector3.new(math.clamp(ai.X,-0.25,0.25),math.clamp(ai.
Y,-0.25,0.25),math.clamp(ai.Z,-0.2,0.2));local aj=ac.UpVector:Lerp(ad.UpVector,
0.45);local ak=-(if aj.Magnitude>1e-3 then aj.Unit else ac.UpVector);local al=ac.
RightVector:Lerp(ad.RightVector,0.45);al=if al.Magnitude>1e-3 then al.Unit else
ac.RightVector; local am=-ac.LookVector; local an=if self.pistol then ak+al*0.35+
am*0.1 else ak+al*0.55+am*0.15; local ao=ac*(self.shoulders.R+ag);local ap=self.
wristOffset*CFrame.new(-self.palm.R,0,0)*CFrame.new(self.shift.R)*n.R; local aq=
ad*ae*ap; local ar=CFrame.identity; local as=self:_poleR(an,ak,aq);self.poleR=as;
self.shoulderR=ao; for at=1,3 do local au=aq*ar; local av,G,H=A(self,ao,au.
Position,as);local I=au.Rotation:Inverse()*(H-G).Unit; local J=math.deg(math.
atan2(I.X,I.Y));local K=math.deg(math.asin(math.clamp(I.Z,-1,1)));local L=math.
clamp(J,-B.ext,B.flex);local M=math.clamp(K,-B.thumb,B.little);if math.abs(L-J)<
0.5 and math.abs(M-K)<0.5 then break; end local N,O=math.rad(L),math.rad(M);local
P=Vector3.new(math.cos(O)*math.sin(N),math.cos(O)*math.cos(N),math.sin(O));ar=ar*
C(P,I);end return ae*ap*ar*ap:Inverse();end function a:supportWrist()local ac=self
.rigs.L and self.rigs.L.bones; if not ac or not ac.Hand or not ac.Middle1 then
return nil; end return ac.Hand.WorldPosition:Lerp(ac.Middle1.WorldPosition,0.65);
end function a:destroy()self.model:Destroy();end return a;