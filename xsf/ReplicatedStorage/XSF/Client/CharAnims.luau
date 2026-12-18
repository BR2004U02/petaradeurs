-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="9e3e28ce184b"
local _x22d73d08ad4bp={"\099\076\075\079\067\086\075\077\076\097\078\075\082\114\080\077\084\075\070\071\080","\118\085\071\071\076\113\071\080\084\075\065\071","\112\087\076\113\071\080\084\075\065\071","\106\077\078\070","\099\075\079","\113\082\080\075\076\086","\103\083\087\075\082","\100\075\080\071","\112\071\078\077\067\070","\112\071\078\077\067\070\103\079\082\086\091","\112\075\069\074\086\119\082\082\071\080\099\080\079","\112\075\069\074\086\110\077\085\071\080\099\080\079","\112\075\069\074\086\106\067\076\070","\110\071\068\086\119\082\082\071\080\099\080\079","\110\071\068\086\110\077\085\071\080\099\080\079","\110\071\068\086\106\067\076\070","\112\075\069\074\086\113\074\077\087\078\070\071\080","\112\075\069\074\086\103\078\064\077\085","\112\075\069\074\086\117\080\075\081\086","\110\071\068\086\113\074\077\087\078\070\071\080","\110\071\068\086\103\078\064\077\085","\110\071\068\086\117\080\075\081\086","\112\075\069\074\086\002\099\080\079","\110\071\068\086\002\099\080\079","\112\075\069\074\086\002\113\074\077\087\078\070\071\080","\110\071\068\086\002\113\074\077\087\078\070\071\080","\121\122\113\100\127\002\097\074\067\080\067\065\086\071\080\099\076\075\079\081\024\002","\097\077\076\081\086\067\076\086","\109\087\086","\107\076\109\087\086","\097\087\064\075\065\116\016","\114\077\081\071","\100\078\077\067\086\097\087\080\084\071","\100\077\078\070\071\080","\114\077\081\075\086\075\077\076","\112\077\086\067\086\075\077\076","\116\071\065\086\077\080\017\097\087\080\084\071","\103\087\078\071\080\112\077\086\067\086\075\077\076\097\087\080\084\071","\105\071\091\068\080\067\079\071\113\071\083\087\071\076\065\071","\097\087\080\084\071\099\076\075\079\067\086\075\077\076","\097\100\080\067\079\071","\086\067\064\078\071","\080\064\090\067\081\081\071\086\075\070\024\013\013","\067\076\075\079\067\086\075\077\076\002","\002\065\077\087\078\070\002\076\077\086\002\064\071\002\078\077\067\070\071\070\002\010\075\086\002\074\067\081\002\086\077\002\064\071\002\091\077\087\080\081\002\077\080\002\112\077\064\078\077\090\005\081\011\014\002\087\081\075\076\069\002\122\113\100\005\081\002\077\085\076\002\067\076\075\079\067\086\075\077\076","\024\002","","\099\076\075\079\067\086\075\077\076","\002\075\081\002\076\077\086\002\067\002\105\071\091\068\080\067\079\071\113\071\083\087\071\076\065\071\014\002\097\087\080\084\071\099\076\075\079\067\086\075\077\076\002\077\080\002\099\076\075\079\067\086\075\077\076","\097\074\067\080\067\065\086\071\080\099\076\075\079\081","\094","\107\076\081\086\067\076\065\071","\097\074\067\080\067\065\086\071\080\099\076\075\079\081\002\081\078\077\086\002","\002\068\077\080\002","\002\075\081\002\076\077\086\002\067\076\002\067\076\075\079\067\086\075\077\076\002\075\070\024\002","\111\077\086\077\080\020\102","\099\076\075\079\067\086\075\077\076\097\077\076\081\086\080\067\075\076\086","\118\077\080\081\077","\076\087\079\064\071\080","\122\113\100\125\101\087\076","\122\113\100\125\112\071\078\077\067\070\103\079\082\086\091","\122\113\100\125\112\071\078\077\067\070\102\087\080","\119\082\082\071\080\099\080\079","\110\077\085\071\080\099\080\079","\106\067\076\070","\002\099\080\079","\111\071\078\071\071","\101\080\071\076\067\070\071","\112\075\069\074\086","\110\071\068\086"};for i,s in ipairs(_x22d73d08ad4bp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),34))end;_x22d73d08ad4bp[i]=table.concat(t)end;local a=game:GetService((_x22d73d08ad4bp[1]));local b=game:GetService(
(_x22d73d08ad4bp[2]));local c=game:GetService((_x22d73d08ad4bp[3]));local d=script.Parent.Parent;
local e=require(d.Shared.Config);local f=require(d.Shared.AnimPacks);local g={};g.
errors={};local h={(_x22d73d08ad4bp[4]),(_x22d73d08ad4bp[5]),(_x22d73d08ad4bp[6])};local i={(_x22d73d08ad4bp[7]),(_x22d73d08ad4bp[8]),(_x22d73d08ad4bp[9]),
(_x22d73d08ad4bp[10])};local j={Hold=true,Aim=true,Sprint=true,Fire=true};local k={
(_x22d73d08ad4bp[11]),(_x22d73d08ad4bp[12]),(_x22d73d08ad4bp[13]),(_x22d73d08ad4bp[14]),(_x22d73d08ad4bp[15]),
(_x22d73d08ad4bp[16])};local l={RightUpperArm=(_x22d73d08ad4bp[17]),RightLowerArm=(_x22d73d08ad4bp[18]),
RightHand=(_x22d73d08ad4bp[19]),LeftUpperArm=(_x22d73d08ad4bp[20]),LeftLowerArm=(_x22d73d08ad4bp[21]),
LeftHand=(_x22d73d08ad4bp[22])};local m={(_x22d73d08ad4bp[23]),(_x22d73d08ad4bp[24])};local n={[(_x22d73d08ad4bp[23])]=
(_x22d73d08ad4bp[25]),[(_x22d73d08ad4bp[24])]=(_x22d73d08ad4bp[26])};local function o(p)if#g.errors<30
then table.insert(g.errors,p);end if c:IsStudio()then warn(
(_x22d73d08ad4bp[27])..p);end end local p={Cubic=Enum.EasingStyle.Cubic,
CubicV2=Enum.EasingStyle.Cubic,Elastic=Enum.EasingStyle.Elastic,Bounce=Enum.
EasingStyle.Bounce};local function q(r,s,t)if s==(_x22d73d08ad4bp[28])then return 0; end
local u=p[s];if not u then return r; end local v=if t==(_x22d73d08ad4bp[29])then Enum.
EasingDirection.Out elseif t==(_x22d73d08ad4bp[30])then Enum.EasingDirection.InOut else Enum.
EasingDirection.In; if s~=(_x22d73d08ad4bp[31])and v~=Enum.EasingDirection.InOut then v=if v
==Enum.EasingDirection.In then Enum.EasingDirection.Out else Enum.
EasingDirection.In; end return b:GetValue(r,u,v);end local function r(s)local t={};
local u=0; local v=(s:GetKeyframes());table.sort(v,function(w,x)return w.Time<x.
Time; end);for w,x in ipairs(v)do u=math.max(u,x.Time);for y,z in ipairs(x:
GetDescendants())do if z:IsA((_x22d73d08ad4bp[32]))and z.Weight>0 then local A=t[z.Name];if not
A then A={t={},cf={},st={},dr={}};t[z.Name]=A; end table.insert(A.t,x.Time);table.
insert(A.cf,z.CFrame);table.insert(A.st,z.EasingStyle.Name);table.insert(A.dr,z.
EasingDirection.Name);end end end return{length=u,loop=s.Loop,tracks=t,curve=
false};end local function s(t)local u={};local v=0; for w,x in ipairs(t:
GetDescendants())do if x:IsA((_x22d73d08ad4bp[33]))then local y=(x):GetKeys();if#y>0 then
v=math.max(v,y[#y].Time);end elseif x:IsA((_x22d73d08ad4bp[34]))then local y=x:FindFirstChild(
(_x22d73d08ad4bp[35]));local z=x:FindFirstChild((_x22d73d08ad4bp[36]));if(y and y:IsA((_x22d73d08ad4bp[37])))or
(z and z:IsA((_x22d73d08ad4bp[38])))then u[x.Name]={pos=if y and y:IsA(
(_x22d73d08ad4bp[37]))then y else nil,rot=if z and z:IsA((_x22d73d08ad4bp[38]))then z
else nil};end end end return{length=v,loop=(t).Loop==true,tracks=u,curve=true};end
local function t(u)if u:IsA((_x22d73d08ad4bp[39]))then return r(u);end if u:IsA(
(_x22d73d08ad4bp[40]))then return s(u);end return nil; end local function u(v,w,x)local
y=v.tracks[w];if not y then return nil; end if v.curve then local z=CFrame.
identity; if y.rot then local A,B=pcall(y.rot.GetRotationAtTime,y.rot,x);if A and
typeof(B)==(_x22d73d08ad4bp[41])then z=B; end end if y.pos then local A,B=pcall(y.pos.
GetValueAtTime,y.pos,x);if A and type(B)==(_x22d73d08ad4bp[42])then z=CFrame.new(B[1]or 0,B[2]
or 0,B[3]or 0)*z; end end return z; end local z=y.t; local A=#z; if x<=z[1]then
return y.cf[1];end if x>=z[A]then return y.cf[A];end for B=1,A-1 do if x<z[B+1]
then local C=(x-z[B])/math.max(z[B+1]-z[B],1e-4);return y.cf[B]:Lerp(y.cf[B+1],q(
C,y.st[B],y.dr[B]));end end return y.cf[A];end local v={};local w={};local function 
x(y)local z=v[y];if type(z)==(_x22d73d08ad4bp[42])then return z; end if z~=nil then return nil;
end v[y]=true; task.spawn(function()local A,B=pcall(a.GetAnimationClipAsync,a,
(_x22d73d08ad4bp[43])..y);local C=A and B and t(B);if C then v[y]=C; else v[y]=false; o(
(_x22d73d08ad4bp[44])..y..
(_x22d73d08ad4bp[45])
..(if not A then(_x22d73d08ad4bp[46])..tostring(B)else(_x22d73d08ad4bp[47])));end end);return nil; end local function y
(z)local A=w[z];if type(A)==(_x22d73d08ad4bp[42])then return A; end if A==false then return nil;
end if z:IsA((_x22d73d08ad4bp[48]))then local B=f.id((z).AnimationId);return if B then x(B)
else nil; end local B,C=pcall(t,z);if B and C then w[z]=C; return C; end w[z]=false;
o(z:GetFullName()..(_x22d73d08ad4bp[49]));
return nil; end local function z(A,B)local C=d:FindFirstChild((_x22d73d08ad4bp[50]));
local D=A and C and C:FindFirstChild(A);return D and D:FindFirstChild(B);end local 
function A()return(e.Game).CharacterAnims or{};end local B={};local function C(D,E
,F)local G=D..(_x22d73d08ad4bp[51])..F; local H=B[G];if H~=nil then return H; end local I=A();local 
function J(K,L)local M=L and type(K)==(_x22d73d08ad4bp[42])and K[L];return if type(M)==(_x22d73d08ad4bp[42])
then M[F]else nil; end H=J(I.Weapons,D)or z(D,F)or J(I.Classes,E)or z(E,F)or(if I
.RobloxKit==true then J(f.Kit,E)else nil)or false; B[G]=H; return H; end local 
function D(E,F,G)local H=C(E,F,G);if not H then return nil; end if typeof(H)==
(_x22d73d08ad4bp[52])then return y(H);end local I=f.id(H);if not I then B[E..(_x22d73d08ad4bp[51])..G]=false; o(
(_x22d73d08ad4bp[53])..G..(_x22d73d08ad4bp[54])..E..(_x22d73d08ad4bp[55])..tostring(H));
return nil; end return x(I);end g.clipFor=D; local function E(F)local G=F.ca; if not
G then G={w={},shots={}};F.ca=G; end return G; end function g.equip(F)local G=E(F);
table.clear(G.shots);if F.gunName then G.shots.Equip=os.clock();end end function g
.fire(F)E(F).shots.Fire=os.clock();end local function F(G)if G:IsA((_x22d73d08ad4bp[56]))then
return G.C0,G.C1; end if G:IsA((_x22d73d08ad4bp[57]))and G.Attachment0 and G.
Attachment1 then return G.Attachment0.CFrame,G.Attachment1.CFrame; end return
CFrame.identity,CFrame.identity; end local function G(H)local I=H.caJoints; if I
then return I; end I={};local J=if H.r15 then k else m; for K,L in ipairs(J)do
local M=if H.r15 then l[L]else n[L];local N=if H.r15 then H.model:FindFirstChild(
L)else H.model:FindFirstChild((_x22d73d08ad4bp[58]));local O=N and N:FindFirstChild(M);if O and(
O:IsA((_x22d73d08ad4bp[56]))or O:IsA((_x22d73d08ad4bp[57])))then local P,Q=F(O);I[L]={j=O,c0=
P,c1=Q};end end H.caJoints=I; return I; end function g.ownsReload(H)if A().Enabled
==false or not H.gunName then return false; end return D(H.gunName,H.class,
(_x22d73d08ad4bp[9]))~=nil or D(H.gunName,H.class,(_x22d73d08ad4bp[10]))~=nil; end function g.reset(H
)H.caJoints=nil; if H.ca then table.clear(H.ca.w);end end function g.apply(H,I,J,K
,L,M,N)local O=A();if O.Enabled==false or not H.gunName then return nil; end local
P=E(H);local Q,R=H.gunName,H.class; local S=if type(O.BlendTime)==(_x22d73d08ad4bp[59])then
math.max(O.BlendTime,0.01)else 0.15; local T=1-math.exp(-I*3/S);local U,V=H.aim,H.
sprint; local W={Hold=(1-U)*(1-V),Aim=U*(1-V),Sprint=V};local X={};local Y=false;
for Z,_ in ipairs(h)do local aa=D(Q,R,_);local ab=P.w[_]or 0; ab+=((if aa then W[_
]else 0)-ab)*T; if ab<1e-3 then ab=0; end P.w[_]=ab; if aa and ab>0 then table.
insert(X,{clip=aa,w=ab,slot=_});Y=true; end end local aa=os.clock();local ab=nil;
local function Z(_,ac,ad,ae)if ac<0 or ac>ae then return; end local af=math.min(S
,ae*0.25);local ag=math.clamp(math.min(ac/af,(ae-ac)/af),0,1);if ag<=0 then return;
end ab={clip=ad,t=ac*(ad.length/math.max(ae,1e-3)),w=ag,slot=_};end if M then
local ac=H.model:FindFirstChild((_x22d73d08ad4bp[60]))or H.gun; local ad=ac and ac:
GetAttribute((_x22d73d08ad4bp[61]))==true; local ae=if ad and D(Q,R,(_x22d73d08ad4bp[10]))
then(_x22d73d08ad4bp[10])else(_x22d73d08ad4bp[9]);local af=D(Q,R,ae);local ag=ac and ac:GetAttribute(
(_x22d73d08ad4bp[62]));if af and type(ag)==(_x22d73d08ad4bp[59])then Z(ae,M*ag,af,ag);end end if not
ab then for ac,ad in ipairs({(_x22d73d08ad4bp[8]),(_x22d73d08ad4bp[7])})do local ae=P.shots[ad];if ae then
local af=D(Q,R,ad);if af and af.length>0 then Z(ad,aa-ae,af,af.length);if ab then
break; end end if aa-ae>5 then P.shots[ad]=nil; end end end end if not Y and not
ab then return nil; end local ac=G(H);if not next(ac)then return nil; end local 
function ad(ae,af,ag)if H.r15 then local _,ah,ai=ac[af..(_x22d73d08ad4bp[63])],ac[af..
(_x22d73d08ad4bp[64])],ac[af..(_x22d73d08ad4bp[65])];if not(_ and ah and ai)then return nil; end local aj=u(
ae,af..(_x22d73d08ad4bp[63]),ag)or CFrame.identity; local ak=u(ae,af..(_x22d73d08ad4bp[64]),ag)or
CFrame.identity; local al=u(ae,af..(_x22d73d08ad4bp[65]),ag)or CFrame.identity; return _.c0*aj*_.
c1:Inverse()*ah.c0*ak*ah.c1:Inverse()*ai.c0*al*ai.c1:Inverse();end local ah=ac[af
..(_x22d73d08ad4bp[66])];if not ah then return nil; end return ah.c0*(u(ae,af..(_x22d73d08ad4bp[66]),ag)or
CFrame.identity)*ah.c1:Inverse()*CFrame.new(0,-1,0);end local ae=CFrame.Angles(0,
-L,0)*CFrame.Angles(K,0,0);local function af(ag,ah,ai)local aj,ak=ad(ag,ah,ai),
ad(ag,ah,0);if not(aj and ak)then return Vector3.zero,CFrame.identity; end local
al=aj.Rotation*ak.Rotation:Inverse();return ae:VectorToWorldSpace(aj.Position-ak.
Position),ae.Rotation*al*ae.Rotation:Inverse();end local ag={Right={p=Vector3.
zero,r=CFrame.identity},Left={p=Vector3.zero,r=CFrame.identity}};local function 
ah(ai,aj,ak)for al,_ in pairs(ag)do local am,an=af(ai,al,aj);_.p=_.p:Lerp(am,ak);_
.r=_.r:Lerp(an,ak);end end local ai=aa; local aj=0; for ak,al in ipairs(X)do aj+=al
.w; ah(al.clip,ai%math.max(al.clip.length,1e-3),al.w/aj);end local ak=math.clamp(
aj,0,1);for al,am in pairs(ag)do am.p*=ak; am.r=CFrame.identity:Lerp(am.r,ak);end
local al=0; if ab then ah(ab.clip,ab.t,ab.w);if not j[ab.slot]then al=ab.w; end end
local am=if H.r15 then H.rGripCF else(if H.anims then H.anims.Gun*CFrame.new(0,
0.35,0)else nil);if not am then return nil; end local an=(J*am).Position; local _=
ag.Right; local ao=CFrame.new(_.p)*CFrame.new(an)*_.r*CFrame.new(-an)*J; local ap=
H.class==(_x22d73d08ad4bp[67])or H.class==(_x22d73d08ad4bp[68]);N((_x22d73d08ad4bp[69]),ao,nil);if not ap then local aq=H.
lGripCF; if aq and H.r15 and al>0 then local ar=ag.Left; local as=(J*aq).Position;
local at=CFrame.new(ar.p)*CFrame.new(as)*ar.r*CFrame.new(-as)*J*aq; local au=ao*
aq; N((_x22d73d08ad4bp[70]),ao,ao:Inverse()*au:Lerp(at,al));else N((_x22d73d08ad4bp[70]),ao,nil);end end return
ao; end return g;