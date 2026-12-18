-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="b1ed4a759592"
local _x9a7911869f31p={"\233\238\232\243\244\253","\216\245\246\238","\200\255\236\245\246\236\255\232","\215\251\253","\201\238\232\243\234\234\255\232","\215\239\224\224\246\255","\216\232\255\255\249\242","\214\243\254","\214\243\254\210\243\244\253\255","\200\243\252\246\255","\201\215\221","\202\243\233\238\245\246","\201\244\243\234\255\232","\214\215\221","\217\242\251\232\253\255","\201\246\243\254\255","\210\251\244\254\246\255","\216\251\233\255\202\251\232\238","\238\251\248\246\255","\204\255\249\238\245\232\169","\238\237\255\255\244","\202\245\233\255","\249\251\246\246","\205\180\210\251\244\254\246\255\180","\202\246\251\227","\180","\205\180","\217\170","\252\226","\244\239\247\248\255\232","\200","\221","\216\245\246\238\213\234\255\244","\233\242\255\246\246","\216\245\246\238\217\246\245\233\255","\214","\215\251\253\213\239\238","\249\246\245\244\255","\205\180\215\251\253","\233\255\238","\206\232\251\244\233\234\251\232\255\244\249\227","\215\251\253\211\244","\201\246\243\254\255\200\255\246\255\251\233\255","\201\246\243\254\255\202\239\246\246","\217\246\243\234\211\244","\217\227\246\243\244\254\255\232","\217\227\246\243\244\254\255\232\213\239\238","\223\240\255\249\238","\255\240\255\249\238","\217\227\246\243\244\254\255\232\211\244","\249\251\232\232\227","\233\255\251\238","\217\220\232\251\247\255","\214\243\254\210\243\244\253\255\180\214\243\254","\217\246\243\249\241","\242\251\244\254\233","\194\201\220\197\217\227\246\243\244\254\255\232","\201\219\219","\217\245\236\255\232","\249\245\236\255\232","\219\200","\232\243\254\255","\202\239\247\234","\200\251\249\241","\219\209","\201\238\232\243\234","\193\194\201\220\199\186\243\244\233\234\255\249\238\186\252\245\232\186","\160\186"};for i,s in ipairs(_x9a7911869f31p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),154))end;_x9a7911869f31p[i]=table.concat(t)end;local a=require(script.Parent.Parent.Shared.Attachments);local b={};local c=math.
rad; local d,e,f,g=Enum.EasingStyle.Sine,Enum.EasingStyle.Quad,Enum.EasingStyle.
Back,Enum.EasingStyle.Quart; local h,i,j=Enum.EasingDirection.Out,Enum.
EasingDirection.InOut,Enum.EasingDirection.In; local k={Default={at=Vector3.new(-
0.14,0.27,0.02),pull=Vector3.new(0,0,0.05),slap=true},MP5={at=Vector3.new(-0.17,
0.34,-0.6),pull=Vector3.new(0,0,0.24)},HK33={at=Vector3.new(-0.17,0.34,-0.64),
pull=Vector3.new(0,0,0.24)},AK47={at=Vector3.new(0.12,0.45,0.15),pull=Vector3.
new(0,0,0.3)},Vector={at=Vector3.new(-0.2,0.7,-0.44),pull=Vector3.new(0,0,0.22)}
,Pistol={at=Vector3.new(0.02,0.4,0.22),pull=Vector3.new(0,0,0.16)},M4A1={at=
Vector3.new(-0.14,0.27,0.02),pull=Vector3.new(0,0,0.05),slap=true},HK416={at=
Vector3.new(-0.14,0.27,0.02),pull=Vector3.new(0,0,0.05),slap=true}};local 
function l(m)local n=m.Feed; return if type(n)==(_x9a7911869f31p[1])then n else nil; end local 
function m(n)local o=n.Fire and n.Fire.Modes; return o~=nil and o[1]==(_x9a7911869f31p[2]);end
function b.supports(n,o)if n.ShellInsert or n.Melee then return false; end local
p=l(n);if p==(_x9a7911869f31p[3])then return o:FindFirstChild((_x9a7911869f31p[4]))~=nil; end if p==
(_x9a7911869f31p[5])then return o:FindFirstChild((_x9a7911869f31p[2]))~=nil; end if p==(_x9a7911869f31p[6])then
return o:FindFirstChild((_x9a7911869f31p[4]))~=nil; end if p==(_x9a7911869f31p[7])then return o:
FindFirstChild((_x9a7911869f31p[4]))~=nil and o:FindFirstChild((_x9a7911869f31p[8]))~=nil and o:
FindFirstChild((_x9a7911869f31p[9]))~=nil; end local q=n.Class; if q~=(_x9a7911869f31p[10])and q~=(_x9a7911869f31p[11])and
q~=(_x9a7911869f31p[12])and q~=(_x9a7911869f31p[13])and q~=(_x9a7911869f31p[14])then return false; end return o:
FindFirstChild((_x9a7911869f31p[4]))~=nil; end function b.build(n,o,p,q,r,s)local t=n.Class==
(_x9a7911869f31p[12]);local u=l(n);local v=n.Handling or{};local w,x=o.RArm,o.LArm; local y=(o.
Gun):Inverse();local z=y; local A=x.Rotation; local B=n.SlideTravel or CFrame.new(0
,0,-0.4);local C=not t and r:FindFirstChild((_x9a7911869f31p[15]))~=nil; local D=if t then
(_x9a7911869f31p[16])elseif r:FindFirstChild((_x9a7911869f31p[2]))then(_x9a7911869f31p[2])elseif C then(_x9a7911869f31p[15])else(_x9a7911869f31p[16]);
local E=(r:FindFirstChild((_x9a7911869f31p[17])));local function F(G,H)local I=(H*q*CFrame.
new(0,-0.19,0)).Position; return CFrame.new(G-I)*H; end local function G(H)local I
=r:FindFirstChild(H);if E and I and I:IsA((_x9a7911869f31p[18]))then local J,K=a.bounds(E,I);
return J,K; end return nil,nil; end local H=E and((E):FindFirstChild((_x9a7911869f31p[6])));
local I=not t and H~=nil and p.Position.Y>H.Position.Y+0.02; local J=if I then
CFrame.new(0.04,-0.06,-0.04)*w*CFrame.Angles(c(4),c(-8),c(20))elseif t then
CFrame.new(-0.1,0.12,0.12)*w*CFrame.Angles(c(16),c(-4),c(-26))else CFrame.new(-
0.06,0.07,0.06)*w*CFrame.Angles(c(7),c(-8),c(-24));local function K(L)return(L*z*
p).Position; end local function L(M,N)return(M*z*CFrame.new(N)).Position; end
local M=K(J);local N=(J*z).Rotation; local O; local P=v.Charge; if type(P)==(_x9a7911869f31p[19])
and typeof(P.At)==(_x9a7911869f31p[20])then O={at=L(J,P.At)-M,pull=N*(if typeof(P.Pull)==
(_x9a7911869f31p[20])then P.Pull else Vector3.new(0,0,0.2)),slap=P.Slap==true};elseif k[
tostring(n.Model)]or k[tostring(n.Name)]then O=k[tostring(n.Model)]or k[
tostring(n.Name)];elseif t then O=k.Pistol; else local Q,R=G(if C then(_x9a7911869f31p[15])else
(_x9a7911869f31p[2]));if Q and R and(C or math.max(R.X,R.Y,R.Z)<0.2)then local S=if Q.X>0.04
then 1 elseif Q.X<-0.04 then-1 else 0; local T=Q+Vector3.new(S*(R.X*0.8+0.02),if
S==0 then R.Y+0.04 else 0.01,0.02);local U=math.clamp(math.abs(B.Position.Z),0.12
,0.3);O={at=L(J,T)-M,pull=N*Vector3.new(0,0,U),side=S};else O=k.Default; end end
local Q=if I then-1 else 1; local R=if I then CFrame.Angles(0,0,math.pi)else
CFrame.identity; local S=Vector3.new(-0.02,Q*(if t then-0.2 else-0.13),0.02);local
T=F(M+S,A*R*CFrame.Angles(c(-12),0,c(8)));local U=F(M+S+(if I then Vector3.new(-
0.32,0.08,0.02)else Vector3.new(-0.06,-0.42,0.1)),A*R*CFrame.Angles(c(-20),c(10)
,c(18)));local V=CFrame.new(-0.3,-1.15,0.65)*x*CFrame.Angles(c(38),c(-10),c(-24));
local W=F(M+S+(if I then Vector3.new(-0.26,0.07,0.02)else Vector3.new(-0.02,-
0.34,0.06)),A*R*CFrame.Angles(c(-18),0,c(12)));local X=F(M+S+Vector3.new(0,Q*0.03
,0),A*R*CFrame.Angles(c(-10),0,c(6)));local Y=if typeof(v.ChargeHand)==(_x9a7911869f31p[20])
then v.ChargeHand elseif O.side==1 then Vector3.new(10,-20,-95)elseif O.side==-1
then Vector3.new(0,0,0)elseif O.side==0 then Vector3.new(0,-90,0)else Vector3.
new(12,-10,-30);local Z=F(M+O.at,A*CFrame.Angles(c(Y.X),c(Y.Y),c(Y.Z)));local _=
CFrame.new(O.pull)*Z; local function aa(ab,ac,ad,ae,af,ag,ah)table.insert(ab,{t=
ac,k=(_x9a7911869f31p[21]),p=ad,prop=(_x9a7911869f31p[22]),v=ae,d=af,s=ag or d,dir=ah or i});end local 
function ab(ac,ad,ae)table.insert(ac,{t=ad,k=(_x9a7911869f31p[23]),p=(_x9a7911869f31p[24])..ae,m=(_x9a7911869f31p[25])});
end local function ac(ad,ae,af,ag,ah,ai,aj)local ak=if string.find(af,(_x9a7911869f31p[26]),1,true
)then(_x9a7911869f31p[27])..af else(_x9a7911869f31p[24])..af; table.insert(ad,{t=ae,k=(_x9a7911869f31p[21]),p=ak,prop=(_x9a7911869f31p[28])
,v=ag,d=ah,s=ai or e,dir=aj or h});end local function ad(ae,af,ag,ah)ac(ae,af,D,
if ag then B:Inverse()else CFrame.identity,ah,if ag then e else g,h);if C and D~=
(_x9a7911869f31p[15])then ac(ae,af,(_x9a7911869f31p[15]),if ag then(n.ChargeTravel or B):Inverse()else
CFrame.identity,ah,if ag then e else g,h);end end local function ae(af,ag,ah,ai)
table.insert(af,{t=ag,k=(_x9a7911869f31p[29]),m=ah,n=ai});end local function af(ag)table.sort(ag,
function(ah,ai)return ah.t<ai.t; end);return ag; end local ag=m(n)and E~=nil and r:
FindFirstChild((_x9a7911869f31p[2]))~=nil; local ah,ai,aj,ak=Vector3.zero,0,0,0; local al=w*y;
local am=w.Rotation; local an=Vector3.zero; if ag then local ao=if type(v.Bolt)==
(_x9a7911869f31p[19])then v.Bolt else{};local ap,aq=G((_x9a7911869f31p[2]));local ar=((E):FindFirstChild(
(_x9a7911869f31p[6])));ah=if typeof(ao.Knob)==(_x9a7911869f31p[20])then ao.Knob else(ap)+Vector3.new((aq)
.X,0,0);ai=if type(ao.Axis)==(_x9a7911869f31p[30])then ao.Axis elseif ar then ar.Position.Y
else(ap).Y; aj=c(if type(ao.Lift)==(_x9a7911869f31p[30])then ao.Lift else 70);ak=if type(ao.
Travel)==(_x9a7911869f31p[30])then ao.Travel else math.clamp(math.abs(B.Position.Z),0.2,0.35);
al=CFrame.new(-0.03,0.04,0.06)*w*y*CFrame.Angles(c(4),c(-3),c(10));local as=if
typeof(ao.Hand)==(_x9a7911869f31p[20])then ao.Hand else Vector3.new(0,80,0);am=w.Rotation*
CFrame.Angles(c(as.X),c(as.Y),c(as.Z));an=if typeof(ao.Palm)==(_x9a7911869f31p[20])then ao.
Palm else Vector3.new(0.06,-0.02,0.04);end local function ao(ap)return CFrame.
new(0,ai,0)*CFrame.Angles(0,0,ap)*CFrame.new(0,-ai,0);end local function ap(aq)
local ar=(al*aq*CFrame.new(ah)).Position+(al.Rotation*an);local as=F(ar,am);return
as,as:Inverse()*al; end local function aq(ar,as,at,au,av,aw,ax)aa(ar,as,(_x9a7911869f31p[31]),at,av
,aw,ax);aa(ar,as,(_x9a7911869f31p[32]),au,av,aw,ax);end local function ar(as,at,au)local av=ao(aj);
local aw=CFrame.new(0,0,ak)*av; local ax,ay=ap(CFrame.identity);aq(as,at,ax,ay,
0.17,d,h);at+=0.18; local az,aA=ap(av);ac(as,at,(_x9a7911869f31p[2]),av,0.08,e,h);aq(as,at,az,aA,
0.08,e,h);ab(as,at,(_x9a7911869f31p[33]));at+=0.09; local aB,aC=ap(aw);ac(as,at,(_x9a7911869f31p[2]),aw,0.11,
e,h);aq(as,at,aB,aC,0.11,e,h);if au then ae(as,at+0.07,(_x9a7911869f31p[34]));end return at+0.12;
end local function as(at,au)local av=ao(aj);local aw,ax=ap(av);ac(at,au,(_x9a7911869f31p[2]),av,
0.1,g,h);aq(at,au,aw,ax,0.1,g,h);ab(at,au+0.05,(_x9a7911869f31p[35]));au+=0.11; local ay,az=
ap(CFrame.identity);ac(at,au,(_x9a7911869f31p[2]),CFrame.identity,0.07,e,j);aq(at,au,ay,az,0.07,
e,j);au+=0.1; aq(at,au,w,y,0.22,d,i);return au+0.24; end local at={};local function 
au(av)local aw={};aa(aw,0,(_x9a7911869f31p[31]),J,0.3);aa(aw,0.04,(_x9a7911869f31p[36]),T,0.3,d,h);aa(aw,0.4,(_x9a7911869f31p[36]),U,0.22
,e,h);ab(aw,0.42,(_x9a7911869f31p[37]));local ax=0.64; if av then table.insert(aw,{t=ax,k=
(_x9a7911869f31p[38]),p=(_x9a7911869f31p[39])});table.insert(aw,{t=ax,k=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),prop=(_x9a7911869f31p[41]),v
=1});else table.insert(aw,{t=ax+0.34,k=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),prop=(_x9a7911869f31p[41]),v=1});
end aa(aw,ax,(_x9a7911869f31p[36]),V,if av then 0.34 else 0.38,d,i);ax+=if av then 0.5 else 0.6; aa(
aw,ax,(_x9a7911869f31p[36]),W,0.36,d,h);ax+=0.4; aa(aw,ax,(_x9a7911869f31p[36]),X,0.12,e,j);ab(aw,ax+0.1,(_x9a7911869f31p[42]));table.
insert(aw,{t=ax+0.1,k=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),prop=(_x9a7911869f31p[41]),v=0});aa(aw,ax+0.1,(_x9a7911869f31p[31]),
CFrame.new(0,0.025,0)*J,0.06,e,h);aa(aw,ax+0.17,(_x9a7911869f31p[31]),J,0.1);ax+=0.3; if av and ag
then aa(aw,ax,(_x9a7911869f31p[36]),x,0.3,d,i);aa(aw,ax,(_x9a7911869f31p[31]),w,0.26,d,i);ax=as(aw,ar(aw,ax+0.24,false
)+0.02);return{length=ax,events=af(aw)};elseif av then aa(aw,ax,(_x9a7911869f31p[36]),Z,0.2,d,h);ax+=
0.22; if O.slap then aa(aw,ax,(_x9a7911869f31p[36]),CFrame.new(0,-0.05,0)*Z,0.05,e,j);ad(aw,ax+0.04,
false,0.05);ab(aw,ax+0.04,(_x9a7911869f31p[43]));ax+=0.12; else aa(aw,ax,(_x9a7911869f31p[36]),_,0.12,e,h);
ad(aw,ax,true,0.1);ab(aw,ax+0.02,(_x9a7911869f31p[44]));ad(aw,ax+0.16,false,0.05);ab(aw,ax+
0.17,(_x9a7911869f31p[43]));aa(aw,ax+0.14,(_x9a7911869f31p[36]),CFrame.new(0,0,0.06)*_,0.06,e,h);ax+=0.26;
end end aa(aw,ax,(_x9a7911869f31p[31]),w,0.3,d,i);aa(aw,ax+0.03,(_x9a7911869f31p[36]),x,0.3,d,i);return{length=ax+0.34
,events=af(aw)};end local function av()local aw={};local ax=ar(aw,0,false);local ay
=G((_x9a7911869f31p[4]));local az=if ay then ay.Z else ah.Z-0.1; local aA=Vector3.new(0,ai+0.07,
az);local function aB(aC,aD)return F((al*CFrame.new(aA+Vector3.new(0.03,aC,0.02))
).Position,aD);end local aC=A*CFrame.Angles(c(-70),c(10),c(35));aa(aw,0.26,(_x9a7911869f31p[36]),V,
0.34,d,i);aa(aw,0.72,(_x9a7911869f31p[36]),aB(0.3,aC),0.3,d,h);aa(aw,1.04,(_x9a7911869f31p[36]),aB(0.13,aC),0.09,e,j);
ab(aw,1.12,(_x9a7911869f31p[45]));aa(aw,1.2,(_x9a7911869f31p[36]),aB(0.03,aC*CFrame.Angles(c(-12),0,0)),0.2,e,i);
aa(aw,1.42,(_x9a7911869f31p[36]),aB(0.09,aC),0.09,e,h);aa(aw,1.52,(_x9a7911869f31p[36]),aB(-0.01,aC*CFrame.Angles(c(-
16),0,0)),0.2,e,i);ab(aw,1.62,(_x9a7911869f31p[42]));aa(aw,1.76,(_x9a7911869f31p[36]),aB(0.14,aC*CFrame.Angles(0,
c(25),c(-20)))*CFrame.new(-0.12,0,0),0.12,e,h);aa(aw,1.92,(_x9a7911869f31p[36]),x,0.32,d,i);ax=as(aw
,1.95);return{length=ax,events=af(aw),noMag=true};end local function aw()local ax=
{};local ay,az=G((_x9a7911869f31p[4]));local aA=ay or Vector3.zero; local aB=if az then az.X else
0.1; local aC=if type(v.Cylinder)==(_x9a7911869f31p[19])then v.Cylinder else{};local aD=if
typeof(aC.Pivot)==(_x9a7911869f31p[20])then aC.Pivot else Vector3.new(aA.X-aB*0.9,aA.Y-aB*
1.2,0);local aE=c(if type(aC.Swing)==(_x9a7911869f31p[30])then aC.Swing else 85);local aF=
CFrame.new(aD)*CFrame.Angles(0,0,aE)*CFrame.new(-aD);local function aG(aH,aI)
return(aH*z*aI*CFrame.new(aA)).Position; end local aH=CFrame.new(-0.16,0.26,0.24)
*w*CFrame.Angles(c(18),c(-6),c(-42));local aI=CFrame.new(-0.1,0.34,0.3)*w*CFrame.
Angles(c(62),c(-8),c(-34));local aJ=CFrame.new(-0.14,0.32,0.34)*w*CFrame.Angles(
c(-22),c(-6),c(-38));local aK=A*CFrame.Angles(c(-10),c(-15),c(-25));local aL=A*
CFrame.Angles(c(40),c(-10),c(10));aa(ax,0,(_x9a7911869f31p[31]),aH,0.28);aa(ax,0.05,(_x9a7911869f31p[36]),F(aG(aH,
CFrame.identity)+Vector3.new(0.07,-0.03,0.02),aK),0.26,d,h);ac(ax,0.34,(_x9a7911869f31p[46])
,aF,0.14,f,h);ab(ax,0.34,(_x9a7911869f31p[47]));aa(ax,0.34,(_x9a7911869f31p[36]),F(aG(aH,aF)+Vector3.new(
0.05,-0.04,0.02),aK),0.14,e,h);aa(ax,0.52,(_x9a7911869f31p[31]),aI,0.24,d,i);aa(ax,0.52,(_x9a7911869f31p[36]),F(aG(aI,
aF)+Vector3.new(0,0.2,-0.08),aL),0.24,d,i);aa(ax,0.8,(_x9a7911869f31p[36]),F(aG(aI,aF)+Vector3.new(
0,0.08,-0.03),aL),0.07,e,j);ab(ax,0.84,(_x9a7911869f31p[48]));ae(ax,0.84,(_x9a7911869f31p[49]),6);aa(ax,0.98,
(_x9a7911869f31p[31]),aJ,0.26,d,i);aa(ax,0.98,(_x9a7911869f31p[36]),V,0.32,d,i);aa(ax,1.36,(_x9a7911869f31p[36]),F(aG(aJ,aF)+Vector3.
new(0,-0.08,0.2),aK),0.3,d,h);aa(ax,1.68,(_x9a7911869f31p[36]),F(aG(aJ,aF)+Vector3.new(0,-0.02,0.08
),aK),0.08,e,j);ab(ax,1.74,(_x9a7911869f31p[42]));aa(ax,1.84,(_x9a7911869f31p[36]),F(aG(aJ,aF)+Vector3.new(0,-0.03
,0.12),aK*CFrame.Angles(0,0,c(35))),0.12,e,h);aa(ax,2.02,(_x9a7911869f31p[31]),aH,0.22,d,i);aa(ax,
2.02,(_x9a7911869f31p[36]),F(aG(aH,aF)+Vector3.new(-0.06,0,0.02),aK),0.18,d,h);ac(ax,2.22,
(_x9a7911869f31p[46]),CFrame.identity,0.08,e,j);aa(ax,2.22,(_x9a7911869f31p[36]),F(aG(aH,CFrame.identity)+
Vector3.new(0.02,-0.03,0.02),aK),0.08,e,j);ab(ax,2.27,(_x9a7911869f31p[50]));aa(ax,2.42,(_x9a7911869f31p[31])
,w,0.3,d,i);aa(ax,2.45,(_x9a7911869f31p[36]),x,0.3,d,i);return{length=2.8,events=af(ax),noMag=true};
end local function ax(ay,az,aA)table.insert(ay,{t=az,k=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),prop=
(_x9a7911869f31p[41]),v=0});table.insert(ay,{t=az,k=(_x9a7911869f31p[29]),m=(_x9a7911869f31p[51]),v=aA});end local 
function ay(az,aA)table.insert(az,{t=aA,k=(_x9a7911869f31p[29]),m=(_x9a7911869f31p[52])});end local az=0.4; do
local aA,aB=G((_x9a7911869f31p[4]));if aA and aB then az=aB.Z*2; end end local function aA()local
aB={};local aC=if type(v.Load)==(_x9a7911869f31p[19])then v.Load else{};local aD; if typeof(aC.
Pose)==(_x9a7911869f31p[53])then aD=aC.Pose; else local aE=E and((E):FindFirstChild((_x9a7911869f31p[6])));
local aF=if aE then aE.Position else Vector3.new(0,0,-1.4);local aG=(if typeof(aC
.Dir)==(_x9a7911869f31p[20])then aC.Dir else Vector3.new(-0.45,0.5,-0.74)).Unit; local aH=if
typeof(aC.At)==(_x9a7911869f31p[20])then aC.At else Vector3.new(-0.5,0.6,-0.7);local aI=
CFrame.lookAlong(Vector3.zero,aG,Vector3.new(0.35,1,0)).Rotation; local aJ=CFrame
.new(aH-aI*aF)*aI; aD=aJ*z:Inverse();end local aE=aD*z*p; local aF=aD*z*CFrame.new(
0,0,-az*0.85)*p; local aG=if typeof(aC.Hand)==(_x9a7911869f31p[20])then A*CFrame.Angles(c(aC.
Hand.X),c(aC.Hand.Y),c(aC.Hand.Z))else(aD*z).Rotation*(w*z).Rotation:Inverse()*A;
local aH=(aE*CFrame.new(0,-0.14,-az*0.08)).Position; local aI=F(aH,aG);local aJ=aI
:Inverse()*aE; local aK=CFrame.new(aF.Position-aE.Position)*aI; aa(aB,0,(_x9a7911869f31p[31]),aD,0.5
,d,i);aa(aB,0.05,(_x9a7911869f31p[36]),V,0.42,d,i);ax(aB,0.55,aJ);aa(aB,0.58,(_x9a7911869f31p[36]),CFrame.new(0.05,-
0.45,0.35)*aK,0.34,d,h);aa(aB,0.94,(_x9a7911869f31p[36]),aK,0.24,d,i);aa(aB,1.2,(_x9a7911869f31p[36]),CFrame.new(0,0,0
)*aI,0.32,e,i);ab(aB,1.44,(_x9a7911869f31p[42]));aa(aB,1.46,(_x9a7911869f31p[31]),CFrame.new(0,0,0.03)*aD,0.06,e,h
);aa(aB,1.53,(_x9a7911869f31p[31]),aD,0.1);ay(aB,1.53);aa(aB,1.56,(_x9a7911869f31p[36]),CFrame.new(-0.06,-0.12,0.1)*aI,
0.14,e,h);aa(aB,1.7,(_x9a7911869f31p[31]),w,0.5,d,i);aa(aB,1.74,(_x9a7911869f31p[36]),x,0.46,d,i);return{length=2.3,
events=af(aB),noMag=true};end local function aB()local aC={};local aD=(r:
FindFirstChild((_x9a7911869f31p[9])));local aE=(r:FindFirstChild((_x9a7911869f31p[8])));local aF=if type(v.
Load)==(_x9a7911869f31p[19])then v.Load else{};local aG=(E).CFrame:ToObjectSpace(aD.CFrame);
local aH=aD.CFrame:ToObjectSpace(aE.CFrame);local aI=c(if type(aF.Swing)==
(_x9a7911869f31p[30])then aF.Swing else 42);local aJ=CFrame.Angles(0,-aI,0);local aK=aG*aJ*aG:
Inverse();local aL=if typeof(aF.Pose)==(_x9a7911869f31p[53])then aF.Pose elseif typeof(aF.Move
)==(_x9a7911869f31p[20])and typeof(aF.Rot)==(_x9a7911869f31p[20])then CFrame.new(aF.Move)*w*CFrame.
Angles(c(aF.Rot.X),c(aF.Rot.Y),c(aF.Rot.Z))else CFrame.new(-0.08,0.16,0.22)*w*
CFrame.Angles(c(12),c(-14),c(-34));local aM=aL*z*p; local aN=aL*z*aK*p; local aO=aL
*z*aK*CFrame.new(0,0,az*1.1)*p; local aP=if typeof(aF.Hand)==(_x9a7911869f31p[20])then A*
CFrame.Angles(c(aF.Hand.X),c(aF.Hand.Y),c(aF.Hand.Z))else(aL*z*aK).Rotation*(w*z
).Rotation:Inverse()*A; local aQ=F((aN*CFrame.new(0,0,az*0.45)).Position,aP);local
aR=aQ:Inverse()*aN; local aS=CFrame.new(aO.Position-aN.Position)*aQ; local aT=
CFrame.new(aM.Position-aN.Position)*aQ; local aU=A*CFrame.Angles(c(-10),c(-15),c(
-25));local aV=F((aL*z*aG*CFrame.new(0.02,-0.02,0.05)).Position,aU);aa(aC,0,(_x9a7911869f31p[31]),aL
,0.3);aa(aC,0.04,(_x9a7911869f31p[36]),aV,0.28,d,h);ac(aC,0.36,(_x9a7911869f31p[54]),aJ*aH,0.16,f,h);ab(aC,
0.36,(_x9a7911869f31p[47]));aa(aC,0.36,(_x9a7911869f31p[36]),CFrame.new(-0.1,-0.02,0.05)*aV,0.16,e,h);table.
insert(aC,{t=0.5,k=(_x9a7911869f31p[38]),p=(_x9a7911869f31p[39])});table.insert(aC,{t=0.5,k=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),
prop=(_x9a7911869f31p[41]),v=1});aa(aC,0.56,(_x9a7911869f31p[36]),V,0.36,d,i);ax(aC,0.94,aR);aa(aC,0.96,(_x9a7911869f31p[36]),
CFrame.new(0,-0.35,0.25)*aS,0.3,d,h);aa(aC,1.28,(_x9a7911869f31p[36]),aS,0.2,d,i);aa(aC,1.5,(_x9a7911869f31p[36]),aQ,
0.18,e,i);ab(aC,1.64,(_x9a7911869f31p[42]));ac(aC,1.8,(_x9a7911869f31p[54]),aH,0.14,e,j);aa(aC,1.8,(_x9a7911869f31p[36]),
aT,0.14,e,j);ab(aC,1.93,(_x9a7911869f31p[50]));ay(aC,1.95);aa(aC,1.95,(_x9a7911869f31p[31]),CFrame.new(0,-0.02
,0)*aL,0.05,e,h);aa(aC,2,(_x9a7911869f31p[31]),w,0.36,d,i);aa(aC,2,(_x9a7911869f31p[36]),x,0.4,d,i);return{length=2.5,
events=af(aC),noMag=true};end if s then elseif u==(_x9a7911869f31p[5])and ag then at.
ReloadAnim=av();at.TacticalReloadAnim=at.ReloadAnim; elseif u==(_x9a7911869f31p[6])then at.
ReloadAnim=aA();at.TacticalReloadAnim=at.ReloadAnim; elseif u==(_x9a7911869f31p[7])then at.
ReloadAnim=aB();at.TacticalReloadAnim=at.ReloadAnim; elseif u==(_x9a7911869f31p[3])then at.
ReloadAnim=aw();at.TacticalReloadAnim=at.ReloadAnim; else at.ReloadAnim=au(true);at
.TacticalReloadAnim=au(false);end if s then elseif ag and v.BoltCycle~=false then
local aC={};local aD=ar(aC,0,true);aD=as(aC,aD+0.03);at.PumpAnim={length=aD,events=
af(aC),ownsAction=true};end if s and not n.ShellInsert then elseif ag then local
aC={};local aD=ar(aC,0,true);aD=as(aC,aD+0.12);at.JammedAnim={length=aD,events=af(
aC)};elseif u==(_x9a7911869f31p[3])then local aC={};local aD=CFrame.new(-0.04,0.05,0.04)*w*
CFrame.Angles(c(8),c(-4),c(-20));aa(aC,0,(_x9a7911869f31p[31]),aD,0.2);local aE=G((_x9a7911869f31p[4]));local aF=F(
L(aD,(aE or Vector3.zero))+Vector3.new(0.06,-0.02,0.02),A*CFrame.Angles(c(-10),
c(-15),c(-25)));aa(aC,0.05,(_x9a7911869f31p[36]),aF,0.2,d,h);aa(aC,0.3,(_x9a7911869f31p[36]),CFrame.new(0,0.05,0)*aF,
0.12,e,i);ab(aC,0.34,(_x9a7911869f31p[55]));aa(aC,0.5,(_x9a7911869f31p[31]),w,0.24);aa(aC,0.52,(_x9a7911869f31p[36]),x,0.24);at.
JammedAnim={length=0.8,events=af(aC)};else local aC={};local aD=CFrame.new(-0.05,
0.05,0.05)*w*CFrame.Angles(c(5),c(-6),c(-38));local aE=F(K(aD)+O.at+Vector3.new(0
,0.05,0),A*CFrame.Angles(c(12),c(-10),c(-30)));if n.ShellInsert and r:
FindFirstChild((_x9a7911869f31p[2]))then local aF,aG=G((_x9a7911869f31p[2]));aD=CFrame.new(0.06,-0.06,-0.12)*
w*CFrame.Angles(c(8),c(16),c(-16));local aH=(aF)+Vector3.new((aG).X+0.03,0,(aG).Z
*0.3);aE=F(L(aD,aH),A*CFrame.Angles(c(10),c(-20),c(-95)));end aa(aC,0,(_x9a7911869f31p[31]),aD,0.24);
aa(aC,0.06,(_x9a7911869f31p[36]),aE,0.24,d,h);aa(aC,0.34,(_x9a7911869f31p[36]),CFrame.new(O.pull+Vector3.new(0,0,0.12
))*aE,0.12,e,h);ad(aC,0.34,true,0.1);ab(aC,0.36,(_x9a7911869f31p[44]));ae(aC,0.4,(_x9a7911869f31p[34]));ad(
aC,0.52,false,0.05);ab(aC,0.53,(_x9a7911869f31p[43]));aa(aC,0.5,(_x9a7911869f31p[36]),CFrame.new(0,-0.1,0.2
)*aE,0.1,e,h);aa(aC,0.66,(_x9a7911869f31p[31]),w,0.28);aa(aC,0.7,(_x9a7911869f31p[36]),x,0.28);at.JammedAnim={length=1,
events=af(aC)};end if not s then local aC={};local aD=CFrame.new(0.25,-0.95,0.45)*
w*CFrame.Angles(c(-38),c(18),c(26));local aE=CFrame.new(-0.2,-1,0.5)*x*CFrame.
Angles(c(30),0,c(-20));aa(aC,0,(_x9a7911869f31p[31]),aD,0.001);aa(aC,0,(_x9a7911869f31p[36]),aE,0.001);aa(aC,0.03,(_x9a7911869f31p[31]),w
,0.42,f,h);aa(aC,0.16,(_x9a7911869f31p[36]),x,0.36,g,h);at.EquipAnim={length=0.54,events=af(aC)};end
local function aC()local aD={};local aE={};local aF=1; local aG=v.Inspect; if type(
aG)==(_x9a7911869f31p[19])and type(aG[2])==(_x9a7911869f31p[19])and typeof(aG[2].Rot)==(_x9a7911869f31p[20])then aF=math
.clamp(math.abs(aG[2].Rot.Y)/(if t then 62 else 50),0.6,1.4);end local aH=0; local 
function aI(aJ,aK,aL)local aM=aH; local aN=aL(aM);if aN<=0 then return; end table.
insert(aE,{Rot=aJ*aF,Pos=aK,Hold=aN});aH+=aN; end local function aJ(aK)return
function(aL)return aK; end; end local function aK(aL,aM)table.insert(aD,{t=aL,k=
(_x9a7911869f31p[29]),m=(_x9a7911869f31p[56]),v=aM});end local function aL(aM)aa(aD,aM,(_x9a7911869f31p[31]),w,0.32,d,i);aa(aD,aM,
(_x9a7911869f31p[36]),x,0.32,d,i);aK(aM+0.3,false);end local function aM(aN,aO,aP)local aQ=if aO>0
then e else g; local function aR(aS)return CFrame.identity:Lerp(aS:Inverse(),aO);
end ac(aD,aN,D,aR(B),aP,aQ,h);if t and D~=(_x9a7911869f31p[2])and r:FindFirstChild((_x9a7911869f31p[2]))then
ac(aD,aN,(_x9a7911869f31p[2]),aR(B),aP,aQ,h);end if C and D~=(_x9a7911869f31p[15])then ac(aD,aN,(_x9a7911869f31p[15]),aR(
n.ChargeTravel or B),aP,aQ,h);end end local aN,aO=G((_x9a7911869f31p[4]));local aP=E and((E):
FindFirstChild((_x9a7911869f31p[6])));local aQ=if aP then aP.Position.Y else 0; local aR=r:
GetAttribute((_x9a7911869f31p[57]))==true; local aS=u==nil and aN~=nil and aO~=nil and
not aR and not n.ShellInsert and(aN).Y<aQ-0.02; local function aT(aU)local aV=J;
local aW=(aV*z).Rotation; local aX=(aO).Y*2+0.06; local aY=aW*Vector3.new(0,-aX,0);
local aZ=F(K(aV)+S,A*CFrame.Angles(c(-12),0,c(8)));local a_=aZ:Inverse()*(aV*z*p);
local a0=CFrame.new(aY)*aZ; local a1=if typeof(v.MagLook)==(_x9a7911869f31p[20])then v.
MagLook elseif t then Vector3.new(-0.2,0.5,0)else Vector3.new(-0.3,0.82,-0.06);
local a2=CFrame.new(aY+a1)*aZ*CFrame.Angles(c(-38),c(18),c(-10));aa(aD,aU,(_x9a7911869f31p[31]),aV,
0.3);aK(aU,true);aa(aD,aU+0.04,(_x9a7911869f31p[36]),aZ,0.32,d,h);ax(aD,aU+0.4,a_);ab(aD,aU+0.4,
(_x9a7911869f31p[37]));aa(aD,aU+0.4,(_x9a7911869f31p[36]),a0,0.18,e,h);aa(aD,aU+0.6,(_x9a7911869f31p[36]),a2,0.3,d,i);aa(aD,aU+0.95,
(_x9a7911869f31p[36]),a2*CFrame.Angles(0,c(-14),0),0.4,d,i);aa(aD,aU+1.4,(_x9a7911869f31p[36]),a0,0.28,d,i);aa(aD,aU+
1.7,(_x9a7911869f31p[36]),aZ,0.1,e,j);ab(aD,aU+1.78,(_x9a7911869f31p[42]));ay(aD,aU+1.8);aa(aD,aU+1.8,(_x9a7911869f31p[31]),CFrame.
new(0,0.02,0)*aV,0.05,e,h);aa(aD,aU+1.86,(_x9a7911869f31p[31]),aV,0.1);aa(aD,aU+1.84,(_x9a7911869f31p[36]),CFrame.new(
aW*Vector3.new(0,-0.05,0))*aZ,0.07,e,h);aa(aD,aU+1.92,(_x9a7911869f31p[36]),aZ,0.06,e,j);aL(aU+2.06);
return 2.44; end local function aU(aV)local aW,aX=G(aV);if not(aW and aX)then
return nil; end if aV~=(_x9a7911869f31p[15])and math.max(aX.X,aX.Y,aX.Z)>=0.2 then local aY=if
aW.X<-0.04 then-1 else 1; local aZ=Vector3.new(aW.X+aY*(aX.X+0.03),aW.Y,aW.Z+aX.Z
*0.3);return{at=L(J,aZ)-M,pull=N*Vector3.new(0,0,1),side=aY};end local aY=if aW.X>
0.04 then 1 elseif aW.X<-0.04 then-1 else 0; local aZ=aW+Vector3.new(aY*(aX.X*0.8
+0.02),if aY==0 then aX.Y+0.04 else 0.01,0.02);return{at=L(J,aZ)-M,pull=N*Vector3
.new(0,0,1),side=aY};end local aV=nil; if not t then aV=if not O.slap then O
elseif C then aU((_x9a7911869f31p[15]))else aU((_x9a7911869f31p[2]));end local aW=math.abs((if C then(n.
ChargeTravel or B)else B).Position.Z);local function aX(aY)local aZ=if typeof(v.
ChargeHand)==(_x9a7911869f31p[20])then v.ChargeHand elseif aV.side==1 then Vector3.new(10,-
20,-95)elseif aV.side==-1 then Vector3.new(0,0,0)elseif aV.side==0 then Vector3.
new(0,-90,0)else Vector3.new(12,-10,-30);local a_=F(M+aV.at,A*CFrame.Angles(c(aZ.
X),c(aZ.Y),c(aZ.Z)));local a0=0.45; local a1=if aV.pull.Magnitude>1e-3 then aV.
pull.Unit else N*Vector3.zAxis; aa(aD,aY,(_x9a7911869f31p[31]),J,0.3);aK(aY,true);aa(aD,aY+0.04,(_x9a7911869f31p[36]),
a_,0.3,d,h);aa(aD,aY+0.4,(_x9a7911869f31p[36]),CFrame.new(a1*aW*a0)*a_,0.16,e,h);aM(aY+0.4,a0,0.16);
ab(aD,aY+0.42,(_x9a7911869f31p[44]));aa(aD,aY+0.98,(_x9a7911869f31p[36]),a_,0.1,e,j);aM(aY+0.98,0,0.08);ab(aD,
aY+1.04,(_x9a7911869f31p[43]));aL(aY+1.16);return 1.52; end local function aY(aZ)local a_,
a0=G((_x9a7911869f31p[16]));if not(a_ and a0)then return 0; end local a1=CFrame.new(-0.08,0.1,
0.08)*w*CFrame.Angles(c(10),c(-6),c(-32));local a2=(a1*z).Rotation; local a3=
Vector3.new(a_.X,a_.Y+a0.Y+0.03,a_.Z-a0.Z*0.6);local a4=if typeof(v.PressHand)==
(_x9a7911869f31p[20])then v.PressHand else Vector3.new(0,-90,0);local a5=F(L(a1,a3),A*CFrame.
Angles(c(a4.X),c(a4.Y),c(a4.Z)));local a6=0.32; local a7=math.abs(B.Position.Z);aa(
aD,aZ,(_x9a7911869f31p[31]),a1,0.3);aK(aZ,true);aa(aD,aZ+0.04,(_x9a7911869f31p[36]),a5,0.3,d,h);aa(aD,aZ+0.4,(_x9a7911869f31p[36]),CFrame
.new(a2*Vector3.new(0,0,a7*a6))*a5,0.14,e,h);aM(aZ+0.4,a6,0.14);ab(aD,aZ+0.42,
(_x9a7911869f31p[44]));aa(aD,aZ+0.9,(_x9a7911869f31p[36]),a5,0.08,e,j);aM(aZ+0.9,0,0.07);ab(aD,aZ+0.95,
(_x9a7911869f31p[43]));aL(aZ+1.06);return 1.42; end local function aZ(a_)local a0=ao(aj);
local a1=CFrame.new(0,0,ak*0.45)*a0; local a2,a3=ap(CFrame.identity);local a4,a5=
ap(a0);local a6,a7=ap(a1);aq(aD,a_,a2,a3,0.22,d,h);ac(aD,a_+0.24,(_x9a7911869f31p[2]),a0,0.1,e,h);
aq(aD,a_+0.24,a4,a5,0.1,e,h);ab(aD,a_+0.24,(_x9a7911869f31p[33]));ac(aD,a_+0.36,(_x9a7911869f31p[2]),a1,
0.16,e,h);aq(aD,a_+0.36,a6,a7,0.16,e,h);ac(aD,a_+1,(_x9a7911869f31p[2]),a0,0.12,g,h);aq(aD,a_+1,
a4,a5,0.12,g,h);ab(aD,a_+1.06,(_x9a7911869f31p[35]));ac(aD,a_+1.14,(_x9a7911869f31p[2]),CFrame.identity,
0.08,e,j);aq(aD,a_+1.14,a2,a3,0.08,e,j);aq(aD,a_+1.28,w,y,0.26,d,i);return 1.6; end
local function a_(a0)local a1=math.min(math.abs(B.Position.Z)*0.4,0.14);local a2=
(w*z).Rotation*Vector3.new(0,0,a1);local a3=r:FindFirstChild((_x9a7911869f31p[2]))~=nil; ac(aD,
a0+0.12,(_x9a7911869f31p[16]),CFrame.new(0,0,a1),0.18,e,h);if a3 then ac(aD,a0+0.12,(_x9a7911869f31p[2]),
CFrame.new(0,0,a1),0.18,e,h);end aa(aD,a0+0.12,(_x9a7911869f31p[36]),CFrame.new(a2)*x,0.18,e,h);ab(
aD,a0+0.14,(_x9a7911869f31p[44]));ac(aD,a0+0.8,(_x9a7911869f31p[16]),CFrame.identity,0.1,g,h);if a3 then
ac(aD,a0+0.8,(_x9a7911869f31p[2]),CFrame.identity,0.1,g,h);end aa(aD,a0+0.8,(_x9a7911869f31p[36]),x,0.1,g,h);ab(aD
,a0+0.84,(_x9a7911869f31p[43]));return 1.2; end local function a0(a1)local a2,a3=G((_x9a7911869f31p[4]));
local a4=a2 or Vector3.zero; local a5=if a3 then a3.X else 0.1; local a6=if type(v
.Cylinder)==(_x9a7911869f31p[19])then v.Cylinder else{};local a7=if typeof(a6.Pivot)==(_x9a7911869f31p[20])
then a6.Pivot else Vector3.new(a4.X-a5*0.9,a4.Y-a5*1.2,0);local a8=a6.Swing==0 or
tostring(n.Model)==(_x9a7911869f31p[58]);local a9=if a8 then CFrame.identity else CFrame.new(a7)*
CFrame.Angles(0,0,c(if type(a6.Swing)==(_x9a7911869f31p[30])then a6.Swing else 85))*CFrame.
new(-a7);local function ba(bb)return a9*CFrame.new(a4)*CFrame.Angles(0,0,bb)*
CFrame.new(-a4);end local bb=CFrame.new(-0.16,0.26,0.24)*w*CFrame.Angles(c(18),c(
-6),c(-42));local function bc(bd)return(bb*z*bd*CFrame.new(a4)).Position; end
local bd=A*CFrame.Angles(c(-10),c(-15),c(-25));local be=F(bc(CFrame.identity)+
Vector3.new(0.07,-0.03,0.02),bd);local bf=F(bc(a9)+Vector3.new(0.06,-0.05,0.02),
bd);aa(aD,a1,(_x9a7911869f31p[31]),bb,0.28);aK(a1,true);aa(aD,a1+0.05,(_x9a7911869f31p[36]),be,0.26,d,h);local bg=a1+
0.34; if not a8 then ac(aD,bg,(_x9a7911869f31p[46]),a9,0.14,f,h);ab(aD,bg,(_x9a7911869f31p[47]));aa(aD
,bg,(_x9a7911869f31p[36]),bf,0.14,e,h);bg+=0.22; end local bh=if a8 then be else bf; for bi=1,3 do
local bj=bg+(bi-1)*0.15; ac(aD,bj,(_x9a7911869f31p[46]),ba(c(120*bi)),0.15,Enum.EasingStyle.
Linear,h);aa(aD,bj,(_x9a7911869f31p[36]),CFrame.new(0,0.05,0)*bh,0.07,e,h);aa(aD,bj+0.07,(_x9a7911869f31p[36]),bh,0.08
,e,j);end ab(aD,bg+0.46,(_x9a7911869f31p[55]));local bi=bg+0.85; if not a8 then ac(aD,bi,
(_x9a7911869f31p[46]),CFrame.identity,0.09,e,j);aa(aD,bi,(_x9a7911869f31p[31]),CFrame.new(0.04,0,0)*bb*CFrame.
Angles(0,0,c(18)),0.09,e,h);aa(aD,bi,(_x9a7911869f31p[36]),CFrame.new(-0.12,-0.04,0.06)*be,0.12,e,h
);ab(aD,bi+0.08,(_x9a7911869f31p[50]));aa(aD,bi+0.1,(_x9a7911869f31p[31]),bb,0.12);else ac(aD,bi,(_x9a7911869f31p[46]),
CFrame.identity,0.001,e,h);end aL(bi+0.26);return bi+0.62-a1; end local a1=(r:
FindFirstChild((_x9a7911869f31p[9])));local a2=(r:FindFirstChild((_x9a7911869f31p[8])));local function a3(
a4)if not(a1 and a2 and E)then return 0; end local a5=if type(v.Load)==(_x9a7911869f31p[19])
then v.Load else{};local a6=(E).CFrame:ToObjectSpace(a1.CFrame);local a7=a1.CFrame
:ToObjectSpace(a2.CFrame);local a8=c((if type(a5.Swing)==(_x9a7911869f31p[30])then a5.Swing
else 42)*0.7);local a9=if typeof(a5.Pose)==(_x9a7911869f31p[53])then a5.Pose elseif typeof(a5.
Move)==(_x9a7911869f31p[20])and typeof(a5.Rot)==(_x9a7911869f31p[20])then CFrame.new(a5.Move)*w*CFrame.
Angles(c(a5.Rot.X),c(a5.Rot.Y),c(a5.Rot.Z))else CFrame.new(-0.08,0.16,0.22)*w*
CFrame.Angles(c(12),c(-14),c(-34));local ba=A*CFrame.Angles(c(-10),c(-15),c(-25));
local bb=F((a9*z*a6*CFrame.new(0.02,-0.02,0.05)).Position,ba);aa(aD,a4,(_x9a7911869f31p[31]),a9,0.3
);aK(a4,true);aa(aD,a4+0.04,(_x9a7911869f31p[36]),bb,0.28,d,h);ac(aD,a4+0.36,(_x9a7911869f31p[54]),CFrame.
Angles(0,-a8,0)*a7,0.16,f,h);ab(aD,a4+0.36,(_x9a7911869f31p[47]));aa(aD,a4+0.36,(_x9a7911869f31p[36]),CFrame
.new(-0.08,-0.02,0.04)*bb,0.16,e,h);ac(aD,a4+1.1,(_x9a7911869f31p[54]),a7,0.12,e,j);aa(aD
,a4+1.1,(_x9a7911869f31p[36]),bb,0.12,e,j);ab(aD,a4+1.2,(_x9a7911869f31p[50]));aL(a4+1.3);return 1.66; end
local function a4(a5,a6,a7)table.insert(aD,{t=a5,k=(_x9a7911869f31p[29]),m=a6,v=a7});end local 
function a5(a6)if not aV then return 0; end local a7=if typeof(v.ChargeHand)==
(_x9a7911869f31p[20])then v.ChargeHand elseif aV.side==1 then Vector3.new(10,-20,-95)elseif
aV.side==-1 then Vector3.new(0,0,0)elseif aV.side==0 then Vector3.new(0,-90,0)
else Vector3.new(12,-10,-30);local a8=F(M+aV.at,A*CFrame.Angles(c(a7.X),c(a7.Y),
c(a7.Z)));local a9=if aV.pull.Magnitude>1e-3 then aV.pull.Unit else N*Vector3.
zAxis; local ba=CFrame.new(a9*aW)*a8; local bb=r:FindFirstChild((_x9a7911869f31p[59]))~=nil; aa(
aD,a6,(_x9a7911869f31p[31]),J,0.3);aK(a6,true);aa(aD,a6+0.04,(_x9a7911869f31p[36]),a8,0.3,d,h);aa(aD,a6+0.42,(_x9a7911869f31p[36]),ba,
0.22,e,h);aM(a6+0.42,1,0.22);ab(aD,a6+0.44,(_x9a7911869f31p[44]));if bb then a4(a6+0.46,
(_x9a7911869f31p[60]),true);end local bc=a6+1.26; aa(aD,bc,(_x9a7911869f31p[36]),CFrame.new(0.05,0.1,0.03)*ba,0.08
,e,h);aM(bc,0,0.06);ab(aD,bc+0.03,(_x9a7911869f31p[43]));aa(aD,bc+0.04,(_x9a7911869f31p[31]),CFrame.new(0,0,
-0.03)*J,0.05,e,h);aa(aD,bc+0.1,(_x9a7911869f31p[31]),J,0.14);local bd=bc+0.24; if v.InspectStyle==
(_x9a7911869f31p[61])then local be,bf=G((_x9a7911869f31p[2]));local bg=if typeof(v.ForwardAssist)==(_x9a7911869f31p[20])then
v.ForwardAssist elseif be and bf then Vector3.new(be.X+0.1,be.Y-0.02,be.Z+bf.Z+
0.06)else Vector3.new(0.1,0.18,0.05);local bh=A*CFrame.Angles(c(10),c(-20),c(-95)
);local bi=F(L(J,bg)+N*Vector3.new(0.06,0.02,0.16),bh);local bj=CFrame.new(N*
Vector3.new(-0.05,0,0))*bi; aa(aD,bd,(_x9a7911869f31p[36]),bi,0.2,d,i);for bk=0,1 do local bl=bd+
0.22+bk*0.2; aa(aD,bl,(_x9a7911869f31p[36]),bj,0.06,e,j);ab(aD,bl+0.05,(_x9a7911869f31p[55]));aa(aD,bl+0.07,(_x9a7911869f31p[36]),bi,
0.11,e,h);end bd+=0.64; if bb then local bk=G((_x9a7911869f31p[59]));local bl=F(L(J,(bk or bg))+N
*Vector3.new(0.09,-0.08,0.2),bh);aa(aD,bd,(_x9a7911869f31p[36]),bl,0.18,d,i);aa(aD,bd+0.2,(_x9a7911869f31p[36]),CFrame
.new(N*Vector3.new(-0.04,0.09,0))*bl,0.1,e,h);a4(bd+0.2,(_x9a7911869f31p[60]),false);ab(aD,bd+
0.28,(_x9a7911869f31p[55]));bd+=0.34; end end aL(bd);return bd+0.36-a6; end local function a6(a7)
if not(aN and aO)then return 0; end local a8=J; local a9=(a8*z).Rotation; local ba=
a8*z*p; local bb=F(ba.Position+S,A*CFrame.Angles(c(-12),0,c(8)));local bc=bb:
Inverse()*ba; local bd=(aN)+Vector3.new(0,(aO).Y*0.85,-(aO).Z*0.9);local function 
be(bf)return a8*z*CFrame.new(bd)*CFrame.Angles(c(bf),0,0)*CFrame.new(-bd)*p*bc:
Inverse();end local bf=be(30);local bg=CFrame.new(a9*Vector3.new(0,-0.2,-0.1))*bf;
local bh=if typeof(v.MagLook)==(_x9a7911869f31p[20])then v.MagLook else Vector3.new(-0.3,
0.82,-0.06);local bi=CFrame.new(a9*Vector3.new(0,-0.2,-0.1)+bh)*bb*CFrame.Angles(
c(-38),c(18),c(-10));aa(aD,a7,(_x9a7911869f31p[31]),a8,0.3);aK(a7,true);aa(aD,a7+0.04,(_x9a7911869f31p[36]),bb,0.32,d,h
);ax(aD,a7+0.4,bc);ab(aD,a7+0.4,(_x9a7911869f31p[37]));aa(aD,a7+0.4,(_x9a7911869f31p[36]),bf,0.2,e,h);aa(aD,a7+0.62
,(_x9a7911869f31p[36]),bg,0.14,d,i);aa(aD,a7+0.78,(_x9a7911869f31p[36]),bi,0.3,d,i);aa(aD,a7+1.12,(_x9a7911869f31p[36]),bi*CFrame.
Angles(0,c(-14),0),0.4,d,i);aa(aD,a7+1.56,(_x9a7911869f31p[36]),bg,0.28,d,i);aa(aD,a7+1.86,(_x9a7911869f31p[36]),bf,
0.12,d,i);aa(aD,a7+2,(_x9a7911869f31p[36]),bb,0.14,e,j);ab(aD,a7+2.12,(_x9a7911869f31p[42]));ay(aD,a7+2.14);aa(aD,a7
+2.14,(_x9a7911869f31p[31]),CFrame.new(0,0.02,0)*a8,0.05,e,h);aa(aD,a7+2.2,(_x9a7911869f31p[31]),a8,0.1);aL(a7+2.32);
return 2.7; end local function a7(a8)local a9,ba=G((_x9a7911869f31p[16]));if not(a9 and ba and
aN and aO)then return 0; end local bb=CFrame.new(0.22,-0.1,0.06)*w*CFrame.Angles(
c(8),c(-22),c(-14));local bc=(bb*z).Rotation; local bd=bb*z*p; local be=F(bd.
Position+S,A*CFrame.Angles(c(-12),0,c(8)));local bf=be:Inverse()*bd; local bg=
CFrame.new(bc*Vector3.new(0,-((aO).Y*2+0.06),0))*be; aa(aD,a8,(_x9a7911869f31p[31]),bb,0.3);aK(a8,
true);aa(aD,a8+0.04,(_x9a7911869f31p[36]),be,0.3,d,h);ax(aD,a8+0.36,bf);ab(aD,a8+0.36,(_x9a7911869f31p[37]));aa(aD,
a8+0.36,(_x9a7911869f31p[36]),bg,0.18,e,h);aa(aD,a8+0.56,(_x9a7911869f31p[36]),V,0.34,d,i);table.insert(aD,{t=a8+0.9,k
=(_x9a7911869f31p[40]),p=(_x9a7911869f31p[39]),prop=(_x9a7911869f31p[41]),v=1});ay(aD,a8+0.9);local bh=if typeof(v.
PressHand)==(_x9a7911869f31p[20])then v.PressHand else Vector3.new(0,-90,0);local bi=Vector3.
new((a9).X,(a9).Y+(ba).Y+0.03,(a9).Z+(ba).Z*0.8);local bj=F(L(bb,bi),A*CFrame.
Angles(c(bh.X),c(bh.Y),c(bh.Z)));local bk=bj:Inverse()*(bb*z);local bl=(ba).Z*2+
0.14; local function bm(bn,bo,bp)return CFrame.new(0,bo,bn)*CFrame.new(a9)*CFrame
.Angles(0,0,c(bp))*CFrame.new(-(a9));end local function bn(bo)return bb*z*bo*bk:
Inverse();end local function bo(bp,bq,br,bs,bt)ac(aD,bp,(_x9a7911869f31p[16]),bq,br,bs or d,bt
or i);aa(aD,bp,(_x9a7911869f31p[36]),bn(bq),br,bs or d,bt or i);end local bp=a8+0.92; aa(aD,bp,(_x9a7911869f31p[36]),bj
,0.3,d,i);a4(bp+0.3,(_x9a7911869f31p[62]),true);bo(bp+0.32,bm(0.1,0,0),0.14,e,h);ab(aD,bp+0.36,
(_x9a7911869f31p[44]));ab(aD,bp+0.46,(_x9a7911869f31p[55]));bo(bp+0.5,bm(-bl,0,0),0.34,d,i);ab(aD,bp+0.76,
(_x9a7911869f31p[43]));local bq=if typeof(v.StripShow)==(_x9a7911869f31p[20])then v.StripShow else
Vector3.new(-0.74,-0.08,0.38);local br=bb*z; local function bs(bt)local bu=br*bm(-
bl,0,0);local bv=(bu*CFrame.new(a9)).Position; local bw=c(if type(v.StripYaw)==
(_x9a7911869f31p[30])then v.StripYaw else 62);local bx=br:Inverse()*CFrame.new(bq)*CFrame.new(
bv)*CFrame.Angles(0,bw,0)*CFrame.new(-bv)*bu; return bx*CFrame.new(a9)*CFrame.
Angles(0,0,c(bt))*CFrame.new(-(a9));end bo(bp+0.86,bs(0),0.3,d,i);bo(bp+1.18,bs(-
110),0.36,d,i);bo(bp+1.6,bs(-80),0.34,d,i);bo(bp+2,bs(0),0.3,d,i);bo(bp+2.32,bm(-bl
,0,0),0.24,d,i);bo(bp+2.58,bm(0.1,0,0),0.3,d,i);ab(aD,bp+2.82,(_x9a7911869f31p[44]));bo(bp+
2.9,bm(0,0,0),0.05,g,h);ab(aD,bp+2.92,(_x9a7911869f31p[43]));a4(bp+2.96,(_x9a7911869f31p[62]),false);
local bt=bp+3; aa(aD,bt,(_x9a7911869f31p[36]),V,0.32,d,i);ax(aD,bt+0.32,bf);aa(aD,bt+0.34,(_x9a7911869f31p[36]),bg,0.32
,d,i);aa(aD,bt+0.68,(_x9a7911869f31p[36]),be,0.12,e,j);ab(aD,bt+0.78,(_x9a7911869f31p[42]));ay(aD,bt+0.8);aa(aD,bt+
0.8,(_x9a7911869f31p[31]),CFrame.new(0,0.02,0)*bb,0.05,e,h);aa(aD,bt+0.86,(_x9a7911869f31p[31]),bb,0.1);aL(bt+0.96);
return bt+1.32-a8; end local a8=Vector3.new; local a9=n.Fire and n.Fire.Modes and
n.Fire.Modes[1];local ba=v.InspectStyle or(if aV and not u and not ag and a9~=
(_x9a7911869f31p[63])and a9~=(_x9a7911869f31p[2])and not n.ShellInsert then(_x9a7911869f31p[64])else nil);if u~=(_x9a7911869f31p[6])then
aI(a8(-4,16,6),a8(-0.06,0.05,-0.08),aJ(0.4));end if(ba==(_x9a7911869f31p[61])or ba==(_x9a7911869f31p[65])or ba==
(_x9a7911869f31p[64]))and aV then aI(a8(-7,48,10),a8(-0.28,0.16,-0.42),aJ(0.85));if ba==(_x9a7911869f31p[65])and
aS then aI(a8(-2,38,-6),a8(-0.1,0.2,-0.6),a6);end aI(a8(-6,42,4),a8(-0.1,0.02,-
0.65),a5);if ba~=(_x9a7911869f31p[65])and aS then aI(a8(-2,38,-6),a8(-0.1,0.2,-0.6),aT);end aI(a8(
10,-24,-36),a8(-0.14,0.22,-0.4),aJ(0.9));aI(a8(-16,-10,-16),a8(-0.1,0.1,-0.32),
aJ(0.6));elseif ba==(_x9a7911869f31p[66])and t and r:FindFirstChild((_x9a7911869f31p[16]))then aI(a8(-10,62,
12),a8(-0.18,0.14,-0.22),aJ(0.8));aI(a8(-6,26,6),a8(-0.1,0.1,-0.16),aY);aI(a8(-2,6
,2),a8(0,0.08,-0.1),a7);aI(a8(12,-36,-58),a8(-0.08,0.2,-0.24),aJ(0.8));elseif u==
(_x9a7911869f31p[3])and aR and aN then aI(a8(-4,20,8),a8(-0.06,0.08,-0.12),a0);aI(a8(-10,62
,12),a8(-0.18,0.14,-0.22),aJ(0.9));aI(a8(12,-36,-58),a8(-0.08,0.2,-0.24),aJ(0.8));
elseif u==(_x9a7911869f31p[6])then aI(a8(-6,-4,-12),a8(0.02,0.04,-0.1),aJ(1));aI(a8(4,2,16),
a8(-0.04,0.06,-0.12),aJ(1));aI(a8(-10,-2,-4),a8(0,0.08,-0.06),aJ(0.8));elseif t
then aI(a8(-10,62,12),a8(-0.18,0.14,-0.22),aJ(0.8));if r:FindFirstChild((_x9a7911869f31p[16]))
then aI(a8(-6,26,6),a8(-0.1,0.1,-0.16),aY);end if aS then aI(a8(6,-10,-8),a8(-
0.06,0.1,-0.16),aT);end aI(a8(12,-36,-58),a8(-0.08,0.2,-0.24),aJ(0.8));else aI(a8(
-7,48,10),a8(-0.28,0.16,-0.42),aJ(0.85));local bb=n.Fire and n.Fire.Modes and n.
Fire.Modes[1]==(_x9a7911869f31p[63])and r:FindFirstChild((_x9a7911869f31p[16]))~=nil; if ag then aI(a8(-6,42,4
),a8(-0.1,0.02,-0.65),aZ);elseif bb then aI(a8(-6,42,4),a8(-0.1,0.02,-0.65),a_);
elseif aV then aI(a8(-4,8,2),a8(-0.04,0.04,-0.2),aX);elseif u==(_x9a7911869f31p[7])then aI(
a8(-4,8,2),a8(-0.02,-0.02,-0.5),a3);end if aS then aI(a8(2,-4,-2),a8(-0.04,0.06,-
0.24),aT);end aI(a8(10,-24,-36),a8(-0.14,0.22,-0.4),aJ(0.9));aI(a8(-16,-10,-16),
a8(-0.1,0.1,-0.32),aJ(0.6));end aI(Vector3.zero,Vector3.zero,aJ(0.45));return{
length=aH,events=af(aD),keys=aE,noMag=true};end if v.InspectClip~=false then
local aD,aE=pcall(aC);if aD then at.InspectAnim=aE; else warn((_x9a7911869f31p[67])
..tostring(n.Name)..(_x9a7911869f31p[68])..tostring(aE));end end return at; end return b;