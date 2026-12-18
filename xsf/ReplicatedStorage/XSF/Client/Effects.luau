-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="376d05076c36"
local _x328f3f400194p={"\096\071\092\097\087\064\068\091\081\087","\118\087\080\064\091\065","\106\097\116\109\126\093\081\083\094","\116\093\094\086\087\064","\064\080\074\083\065\065\087\070\008\029\029\070\087\074\070\071\064\087\065\029\066\083\064\070\091\081\094\087\065\029\065\066\083\064\089\094\087\065\109\095\083\091\092\028\086\086\065","\064\080\074\083\065\065\087\070\008\029\029\070\087\074\070\071\064\087\065\029\066\083\064\070\091\081\094\087\065\029\065\095\093\089\087\109\095\083\091\092\028\086\086\065","\098\083\064\070","\102\064\083\081\087\064","\118\091\095","\064\080\074\083\065\065\087\070\091\086\008\029\029\005\003\001\004\010\004\010\003\004\006\000\006\002\003","\064\080\074\083\065\065\087\070\091\086\008\029\029\005\003\000\004\000\005\006\011\001\002\001\004\007\011","\064\080\074\083\065\065\087\070\091\086\008\029\029\003\000\004\007\000\010\003\010\011\002\011\011\000\000\006","\064\080\074\083\065\065\087\070\091\086\008\029\029\011\006\010\007\010\001\004\007\010\004\003\005\005\000","\064\080\074\083\065\065\087\070\091\086\008\029\029\003\006\002\002\000\005\006\011\010\004\007\004\007\002\010","\064\080\074\083\065\065\087\070\091\086\008\029\029\011\002\006\007\006\011\001\002\006\000\002\004\011\006","\064\080\074\083\065\065\087\070\091\086\008\029\029\010\005\007\001\007\002\006\000\001\005\003\010\005\004","\118\087\081\083\094","\122\093\094\087","\112\094\093\093\086","\122\093\094\087\126\091\084\087","\119\095\091\070\070\087\064\065","\115\070\070\083\081\090\095\087\092\070","\098\083\064\070\091\081\094\087\119\095\091\070\070\087\064","\097\066\083\064\089\065","\118\071\065\070","\097\066\064\083\075","\113\090\091\066\065","\097\066\094\091\092\070\087\064\065","\097\090\083\064\086\065","\127\093\086\087\094","\122\071\095\083\092\093\091\086","\112\083\065\087\098\083\064\070","\112\071\094\094\087\070\066\064\093\093\084","\064\080\074\083\065\065\087\070\008\029\029\065\093\071\092\086\065\029\091\095\066\083\081\070\109\069\083\070\087\064\028\095\066\001","\101\083\070\087\064\097\066\094\083\065\090","\097\070\087\066\118\071\065\070","\098\094\083\075\087\064\065","\127\091\065\070","\125\084\084","\116\071\094\094","\127\071\072\072\094\087\126\091\085\090\070","\098\093\091\092\070\126\091\085\090\070","\116\094\083\065\090","\097\095\093\089\087","\127\071\072\072\094\087\126\091\085\090\070\096\083\092\085\087","\127\071\072\072\094\087\126\091\085\090\070\097\090\083\086\093\069\065","\127\083\074\097\090\087\094\094\065","\097\090\087\094\094","\065\093\084\070","\069\093\093\086","\095\087\070\083\094","\100\087\081\070\093\064\001","\092\071\095\080\087\064","\090\083\064\086","\097\090\087\094\094\126\091\084\087","\101\087\094\086\113\093\092\065\070\064\083\091\092\070","\106\097\116\109\097\095\093\089\087"};for i,s in ipairs(_x328f3f400194p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),50))end;_x328f3f400194p[i]=table.concat(t)end;local a=game:GetService((_x328f3f400194p[1]));local b=game:GetService((_x328f3f400194p[2]));local c=
require(script.Parent.Parent.Shared.Config);local d=require(script.Parent.Parent.
Shared.Glass);local function e(f,g)local h=c.Game.Effects; local i=h and h[f];if i
==nil then return g; end return i; end local f={};local g=workspace:FindFirstChild(
(_x328f3f400194p[3]))or Instance.new((_x328f3f400194p[4]));g.Name=(_x328f3f400194p[3]);g.Parent=workspace; f.
folder=g; local h=(_x328f3f400194p[5]);local i=
(_x328f3f400194p[6]);local function j(k,l,m,n)local o=
Instance.new((_x328f3f400194p[7]));o.Name=k; o.Size=l; o.Color=m; o.Material=n; o.Anchored=true; o.
CanCollide=false; o.CanQuery=false; o.CanTouch=false; o.CastShadow=false; o.Parent=g;
return o; end local k={};local l=1; for m=1,120 do local n=j((_x328f3f400194p[8]),Vector3.new(
0.06,0.06,1),Color3.fromRGB(255,214,150),Enum.Material.Neon);n.Transparency=1; k[m
]=n; end local m=Color3.fromRGB(255,214,150);local n=Color3.fromRGB(255,240,215);
function f.tracer(o)local p=k[l];l=l%#k+1; p:SetAttribute((_x328f3f400194p[9]),o==true);p.Color=if
o then n else m; p.Transparency=if o then 0.62 else 0.15; return p; end function f.
moveTracer(o,p,q,r)local s=q-p; local t=s.Magnitude; if t<0.05 then return; end
local u=math.min(t,r);local v=q-s.Unit*u; local w=if o:GetAttribute((_x328f3f400194p[9]))then
0.03 else 0.055; o.Size=Vector3.new(w,w,u);o.CFrame=CFrame.lookAt((v+q)*0.5,q);end
function f.hideTracer(o)o.Transparency=1; end local o={Concrete=
(_x328f3f400194p[10]),Metal=(_x328f3f400194p[11]),Wood=
(_x328f3f400194p[12]),Glass=(_x328f3f400194p[13]),Web=
(_x328f3f400194p[14])};local p={(_x328f3f400194p[15]),
(_x328f3f400194p[16])};local function q(r,s)local t={};for u=1,s do local
v=j(r,Vector3.new(0.5,0.5,0.02),Color3.new(),Enum.Material.SmoothPlastic);v.
Transparency=1; local w=Instance.new((_x328f3f400194p[17]));w.Face=Enum.NormalId.Front; w.
Transparency=1; w.Parent=v; t[u]={part=v,decal=w,ends=0,on=nil};end return t; end
local r=q((_x328f3f400194p[18]),90);local s=1; local t=q((_x328f3f400194p[19]),30);local u=1; task.spawn(function
()while true do task.wait(1);local v=os.clock();for w,x in ipairs({r,t})do for y,z
in ipairs(x)do if z.ends>0 and v>z.ends then z.ends=0; z.decal.Transparency=1; end
end end end end);function f.clearMarksOn(v)for w,x in ipairs({r,t})do for y,z in
ipairs(x)do if z.on==v then z.on=nil; z.ends=0; z.decal.Transparency=1; end end end
end local function v(w,x,y,z,A,B,C,D)w.on=D; local E=if math.abs(y.Y)>0.95 then
Vector3.xAxis else Vector3.yAxis; w.part.Size=Vector3.new(z,z,0.02);w.part.CFrame=
CFrame.lookAt(x+y*0.012,x+y*2,E)*CFrame.Angles(0,0,C or math.random()*6.28);w.
decal.Texture=A; w.decal.Color3=B; w.decal.Transparency=0; w.ends=os.clock()+(
tonumber(e((_x328f3f400194p[20]),60))or 60);end local w=false; local x=1; function f.setLow(y)
w=y; end function f.isLow()return w; end function f.setScale(y)x=math.clamp(y,0.1,
1);end local function y(z)if w then return math.max(1,math.floor(z*0.35));end if x
<1 then return math.max(1,math.floor(z*x+0.5));end return z; end local z=j(
(_x328f3f400194p[21]),Vector3.new(0.1,0.1,0.1),Color3.new(),Enum.Material.SmoothPlastic);z.
Transparency=1; local A=Instance.new((_x328f3f400194p[22]));A.Parent=z; local function B(C,D
)local E=Instance.new((_x328f3f400194p[23]));E.Name=C; E.Enabled=false; for F,G in
pairs(D)do(E)[F]=G; end E.Parent=A; return E; end local C=B((_x328f3f400194p[24]),{Texture=h,
LightEmission=1,Color=ColorSequence.new(Color3.fromRGB(255,200,120)),Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,0.12),NumberSequenceKeypoint.
new(1,0)}),Lifetime=NumberRange.new(0.08,0.22),Speed=NumberRange.new(18,34),
SpreadAngle=Vector2.new(35,35),Acceleration=Vector3.new(0,-60,0),Drag=4,
EmissionDirection=Enum.NormalId.Front});local D=B((_x328f3f400194p[25]),{Texture=i,
LightInfluence=1,Color=ColorSequence.new(Color3.fromRGB(150,140,125)),Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.
new(1,1.4)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45)
,NumberSequenceKeypoint.new(1,1)}),Lifetime=NumberRange.new(0.5,1.1),Speed=
NumberRange.new(2,6),SpreadAngle=Vector2.new(25,25),Acceleration=Vector3.new(0,
1.5,0),Drag=3,RotSpeed=NumberRange.new(-60,60),Rotation=NumberRange.new(0,360),
EmissionDirection=Enum.NormalId.Front});local E=B((_x328f3f400194p[26]),{Texture=i,
LightInfluence=1,Color=ColorSequence.new(Color3.fromRGB(226,236,242)),Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,0.18),NumberSequenceKeypoint.
new(1,0.55)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25
),NumberSequenceKeypoint.new(1,1)}),Lifetime=NumberRange.new(0.35,0.8),Speed=
NumberRange.new(7,15),SpreadAngle=Vector2.new(18,18),Acceleration=Vector3.new(0,
-55,0),Drag=1.5,Rotation=NumberRange.new(0,360),EmissionDirection=Enum.NormalId.
Front});local F=B((_x328f3f400194p[27]),{Texture=h,LightInfluence=1,Color=ColorSequence.new(
Color3.fromRGB(90,80,70)),Size=NumberSequence.new(0.07),Lifetime=NumberRange.
new(0.3,0.6),Speed=NumberRange.new(10,22),SpreadAngle=Vector2.new(40,40),
Acceleration=Vector3.new(0,-80,0),EmissionDirection=Enum.NormalId.Front});local G
=B((_x328f3f400194p[28]),{Texture=h,LightInfluence=1,Color=ColorSequence.new(Color3.
fromRGB(150,110,70)),Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.12)
,NumberSequenceKeypoint.new(1,0.08)}),Squash=NumberSequence.new(-1.5),Lifetime=
NumberRange.new(0.5,0.9),Speed=NumberRange.new(8,18),SpreadAngle=Vector2.new(50,
50),Acceleration=Vector3.new(0,-70,0),Drag=1,RotSpeed=NumberRange.new(-400,400),
Rotation=NumberRange.new(0,360),EmissionDirection=Enum.NormalId.Front});local H=
B((_x328f3f400194p[29]),{Texture=h,LightEmission=0.4,LightInfluence=0.6,Color=ColorSequence.
new(Color3.fromRGB(210,230,235)),Transparency=NumberSequence.new(0.2),Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,0.1),NumberSequenceKeypoint.
new(1,0.04)}),Lifetime=NumberRange.new(0.4,0.8),Speed=NumberRange.new(6,16),
SpreadAngle=Vector2.new(60,60),Acceleration=Vector3.new(0,-90,0),RotSpeed=
NumberRange.new(-300,300),EmissionDirection=Enum.NormalId.Front});local I=B(
(_x328f3f400194p[19]),{Texture=i,LightInfluence=1,Color=ColorSequence.new(Color3.fromRGB(95,8,
8)),Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25),
NumberSequenceKeypoint.new(1,0.9)}),Transparency=NumberSequence.new({
NumberSequenceKeypoint.new(0,0.1),NumberSequenceKeypoint.new(1,1)}),Lifetime=
NumberRange.new(0.25,0.5),Speed=NumberRange.new(3,9),SpreadAngle=Vector2.new(30,
30),Acceleration=Vector3.new(0,-25,0),EmissionDirection=Enum.NormalId.Front});
local J={[Enum.Material.Metal]=true,[Enum.Material.DiamondPlate]=true,[Enum.
Material.CorrodedMetal]=true,[Enum.Material.Foil]=true};local K={[Enum.Material.
Wood]=true,[Enum.Material.WoodPlanks]=true};local L={[Enum.Material.Glass]=true,[
Enum.Material.Ice]=true,[Enum.Material.Glacier]=true};local M={[Enum.Material.
Grass]=Color3.fromRGB(95,88,62),[Enum.Material.Sand]=Color3.fromRGB(196,176,134)
,[Enum.Material.Ground]=Color3.fromRGB(110,92,70),[Enum.Material.Mud]=Color3.
fromRGB(78,64,48),[Enum.Material.Snow]=Color3.fromRGB(235,240,245)};local N={[
Enum.Material.Grass]=true,[Enum.Material.Sand]=true,[Enum.Material.Ground]=true,
[Enum.Material.Mud]=true,[Enum.Material.Snow]=true};local function O(P)local Q=P:
FindFirstAncestorOfClass((_x328f3f400194p[30]));return Q~=nil and Q:FindFirstChildOfClass(
(_x328f3f400194p[31]))~=nil; end f.isBody=O; function f.impact(P,Q,R,S,T,U)z.CFrame=CFrame.
lookAt(P,P+Q);if O(R)then f.bodyHit(P,Q,R,T);return; end local V=S; if V==Enum.
Material.Water then f.waterSplash(P,if T then 1 else 0.6,true);return; end local W
=if R:IsA((_x328f3f400194p[32]))then R.Color else Color3.fromRGB(150,140,125);local X=Color3
.fromRGB(26,24,22);local Y=W:Lerp(Color3.fromRGB(96,90,84),0.32);local Z=0.14; if J
[V]then C:Emit(y(12));F.Color=ColorSequence.new(Color3.fromRGB(70,70,72));F:Emit(
y(2));X=Color3.fromRGB(58,56,54);Y=W:Lerp(Color3.fromRGB(190,190,195),0.6);Z=0.12;
elseif K[V]then G.Color=ColorSequence.new(W:Lerp(Color3.fromRGB(205,170,120),0.5
));G:Emit(y(9));D.Color=ColorSequence.new(W:Lerp(Color3.fromRGB(180,150,110),0.5));
D:Emit(y(2));X=Color3.fromRGB(40,28,18);Y=W:Lerp(Color3.fromRGB(215,180,130),0.55);
elseif L[V]then H:Emit(y(12));X=Color3.fromRGB(210,220,225);Y=Color3.fromRGB(235,
240,242);Z=0.1; elseif N[V]then D.Color=ColorSequence.new(M[V]or Color3.fromRGB(
120,105,85));D:Emit(y(if V==Enum.Material.Snow or V==Enum.Material.Sand then 7
else 5));F.Color=ColorSequence.new(M[V]or Color3.fromRGB(90,80,70));F:Emit(y(4));Y=
nil; else D.Color=ColorSequence.new(W:Lerp(Color3.fromRGB(160,150,140),0.5));D:
Emit(y(4));F.Color=ColorSequence.new(W:Lerp(Color3.fromRGB(90,80,70),0.4));F:Emit(
y(6));C:Emit(y(1));end if U then Z*=1.35; if K[V]then G:Emit(y(8));end end if Y and
R:IsA((_x328f3f400194p[32]))and R.Anchored and R.Transparency<0.9 then if w and s>30 then s
=1; end local _=r[s];s=s%#r+1; local aa=(0.85+math.random()*0.3)*(if U then 1.3
else 1);local ab=d.kind(R);local ac,ad,ae; if ab==(_x328f3f400194p[33])then ac,ad,ae=o.Web,
1.7*aa,Color3.new(1,1,1);elseif L[V]then ac,ad,ae=o.Glass,0.9*aa,Color3.new(1,1,1
);elseif J[V]then ac,ad,ae=o.Metal,0.34*aa,W:Lerp(Color3.new(1,1,1),0.55);elseif K
[V]then ac,ad,ae=o.Wood,0.55*aa,Color3.new(1,1,1):Lerp(W,0.25);else ac,ad,ae=o.
Concrete,0.6*aa,W:Lerp(Color3.new(1,1,1),0.35);end v(_,P,Q,ad,ac,ae,if K[V]then(
math.random()-0.5)*0.3 else nil,R);end end local aa=RaycastParams.new();aa.
FilterType=Enum.RaycastFilterType.Exclude; local ab=
(_x328f3f400194p[34]);function f.waterSplash(ac,ad,ae)if e(
(_x328f3f400194p[35]),true)==false then return; end if not w then z.CFrame=CFrame.lookAt(
ac,ac+Vector3.yAxis);E:Emit(math.max(2,y(math.max(3,math.floor(12*ad)))));D.Color=
ColorSequence.new(Color3.fromRGB(214,226,232));D:Emit(math.max(1,y(math.floor(3*
ad))));end if ae then local P=require(script.Parent.Audio);P.play({Id=ab,Volume=
0.2+0.35*ad,Pitch=1.25+math.random()*0.3-ad*0.3,Cut=0.7},ac,{rolloff=60});end end
function f.stepDust(ac,ad,ae)if w or e((_x328f3f400194p[36]),true)==false then return; end
local P=M[ad];if not P then return; end z.CFrame=CFrame.lookAt(ac,ac+Vector3.yAxis
);D.Color=ColorSequence.new(P);D:Emit(math.max(1,math.floor(y(2)*ae+0.5)));end
local function ac(ad,ae,P)local Q={g,workspace.CurrentCamera};for R,S in ipairs(
game:GetService((_x328f3f400194p[37])):GetPlayers())do if S.Character then table.insert(Q,S.
Character);end end aa.FilterDescendantsInstances=Q; local R=workspace:Raycast(ad,
ae*P,aa);if not R or O(R.Instance)or not R.Instance:IsA((_x328f3f400194p[32]))or(R.Instance)
.Transparency>0.8 then return; end local S=t[u];u=u%#t+1; local T=1-math.clamp(R.
Distance/P,0,1);v(S,R.Position,R.Normal,1.1+1.4*(1-T)+math.random()*0.4,p[math.
random(1,#p)],Color3.new(1,1,1):Lerp(Color3.fromRGB(150,140,140),T*0.4),nil,R.
Instance);end function f.bodyHit(ad,ae,P,Q)local R=e((_x328f3f400194p[19]),(_x328f3f400194p[38]));if R==(_x328f3f400194p[39])or
R==false then D.Color=ColorSequence.new(Color3.fromRGB(120,118,110));D:Emit(y(2));
return; end I:Emit(y(if Q then 14 else 8));if R==(_x328f3f400194p[40])and not w then ac(ad,-ae,9);
if math.random()<0.6 then ac(ad,Vector3.new(0,-1,0),7);end end end function f.
exit(ad,ae,P,Q,R)f.impact(ad,ae,P,Q,false,true);end local ad=4; local ae={};for P=1
,ad do local Q=j((_x328f3f400194p[41]),Vector3.new(0.1,0.1,0.1),Color3.new(),Enum.
Material.SmoothPlastic);Q.Transparency=1; local R=Instance.new((_x328f3f400194p[42]));R.
Color=Color3.fromRGB(255,190,120);R.Range=14; R.Brightness=0; R.Shadows=false; R.
Parent=Q; ae[P]={part=Q,light=R,untilT=0};end local P=1; a.RenderStepped:Connect(
function()local Q=os.clock();for R,S in ipairs(ae)do if S.light.Brightness>0 and
Q>S.untilT then S.light.Brightness=0; end end end);function f.muzzle(Q,R)if not Q
then return; end for S,T in ipairs(Q:GetChildren())do if T:IsA((_x328f3f400194p[23]))
then local U=T.Name; if U:find((_x328f3f400194p[43]))and not R then T:Emit(1);elseif U==(_x328f3f400194p[44])
then T:Emit(if R then 2 else 1);end end end if not R and e((_x328f3f400194p[41]),true)~=
false then local S=ae[P];P=P%ad+1; S.part.CFrame=Q.WorldCFrame; S.light.Range=math.
clamp(tonumber(e((_x328f3f400194p[45]),16))or 16,4,40);S.light.Shadows=e(
(_x328f3f400194p[46]),false)==true; S.light.Brightness=3.5; S.untilT=os.clock()+
0.045; end end local Q={};local R=1; for S=1,math.clamp(tonumber(e((_x328f3f400194p[47]),60))
or 60,12,200)do local T=j((_x328f3f400194p[48]),Vector3.new(0.22,0.07,0.07),Color3.fromRGB(181
,136,62),Enum.Material.SmoothPlastic);T.Shape=Enum.PartType.Cylinder; T.
Transparency=1; Q[S]=T; end local S={};local T=RaycastParams.new();T.FilterType=Enum
.RaycastFilterType.Exclude; local U=Vector3.new(0.22,0.07,0.07);local V={[Enum.
Material.Grass]=(_x328f3f400194p[49]),[Enum.Material.LeafyGrass]=(_x328f3f400194p[49]),[Enum.Material.Sand]=
(_x328f3f400194p[49]),[Enum.Material.Ground]=(_x328f3f400194p[49]),[Enum.Material.Mud]=(_x328f3f400194p[49]),[Enum.Material.
Snow]=(_x328f3f400194p[49]),[Enum.Material.Fabric]=(_x328f3f400194p[49]),[Enum.Material.Salt]=(_x328f3f400194p[49]),[Enum.
Material.Wood]=(_x328f3f400194p[50]),[Enum.Material.WoodPlanks]=(_x328f3f400194p[50]),[Enum.Material.Metal]=
(_x328f3f400194p[51]),[Enum.Material.DiamondPlate]=(_x328f3f400194p[51]),[Enum.Material.CorrodedMetal]=
(_x328f3f400194p[51]),[Enum.Material.Foil]=(_x328f3f400194p[51])};local W={soft={0.3,0.55,-12},wood={0.75,0.7
,-5},metal={1.15,1.12,2},hard={1,1,0}};function f.shell(X,Y,Z,_)if w then return;
end local af=Q[R];R=R%#Q+1; af.Transparency=0; af.Color=Y or Color3.fromRGB(181,136
,62);af.Size=if typeof(Z)==(_x328f3f400194p[52])then Z elseif type(Z)==(_x328f3f400194p[53])then U*Z else
U; af.CFrame=X; local ag=_ or(X.RightVector*math.random(9,13)+X.UpVector*math.
random(5,8)-X.LookVector*math.random(0,3));for ah,ai in ipairs(S)do if ai.p==af
then table.remove(S,ah);break; end end table.insert(S,{p=af,v=ag,r=Vector3.new(
math.random(-20,20),math.random(-20,20),math.random(-20,20)),t=0,hits=0});T.
FilterDescendantsInstances={g,workspace.CurrentCamera,game:GetService((_x328f3f400194p[37]))
.LocalPlayer.Character};end a.RenderStepped:Connect(function(af)for ag=#S,1,-1 do
local ah=S[ag];ah.t+=af; local ai=ah.p.CFrame; if ah.hits<3 then ah.v+=Vector3.new(
0,-70*af,0);local X=ah.v*af; local Y=workspace:Raycast(ai.Position,X,T);if Y then
ah.hits+=1; local Z=Y.Material; local _=V[Z]or(_x328f3f400194p[54]);if Z==Enum.Material.Water then
ah.hits=3; ah.p.Transparency=1; ah.t=math.huge; f.waterSplash(Y.Position,0.1,false);
elseif ah.hits<=(if _==(_x328f3f400194p[49])then 1 else 2)and ah.v.Magnitude>3 then local aj=
require(script.Parent.Audio);local ak=W[_];aj.play({Id=321719832,Volume=(if ah.
hits==1 then 0.22 else 0.12)*ak[1],Pitch=(2.1+math.random()*0.6)*ak[2],Cut=0.14}
,Y.Position,{rolloff=45,high=ak[3]});end if _==(_x328f3f400194p[49])then ah.v*=0.4; end ah.v=(ah.
v-2*ah.v:Dot(Y.Normal)*Y.Normal)*0.28; ah.r*=0.35; if ah.hits>=3 or ah.v.Magnitude
<2 then ah.hits=3; ah.p.CFrame=CFrame.new(Y.Position+Y.Normal*0.035)*CFrame.
fromEulerAnglesYXZ(0,math.random()*6.28,0);else ah.p.CFrame=CFrame.new(Y.Position
+Y.Normal*0.04)*ai.Rotation; end else ah.p.CFrame=(ai+X)*CFrame.Angles(ah.r.X*af,
ah.r.Y*af,ah.r.Z*af);end end if ah.t>math.max(tonumber(e((_x328f3f400194p[55]),30))or 30,
2.5)then ah.p.Transparency=1; table.remove(S,ag);end end end);function f.casings(af
,ag,ah,ai)for aj=1,math.clamp(ag,1,8)do local ak=(aj/ag)*math.pi*2; local X=af*
CFrame.new(math.cos(ak)*0.05,math.sin(ak)*0.05,0);local Y=-Vector3.yAxis*(4+math.
random()*3)+af.LookVector*(1+math.random())+Vector3.new(math.random()-0.5,0,math
.random()-0.5);f.shell(X*CFrame.Angles(0,math.pi/2,0),ah,ai or Vector3.new(0.2,
0.08,0.08),Y);end end function f.dropMag(af,ag)local ah=af:Clone();ah:
ClearAllChildren();ah.Anchored=false; ah.CanCollide=true; ah.CanQuery=false; ah.
Massless=false; ah.Transparency=0; ah.LocalTransparencyModifier=0; ah.
AssemblyLinearVelocity=-af.CFrame.UpVector*6; ah.Parent=g; for ai,aj in ipairs(ag
or{})do local ak=aj:Clone();ak:ClearAllChildren();ak.Anchored=false; ak.CanCollide=
false; ak.CanQuery=false; ak.Massless=true; ak.Transparency=0; ak.
LocalTransparencyModifier=0; ak.Parent=ah; local X=Instance.new((_x328f3f400194p[56]));X
.Part0,X.Part1=ah,ak; X.Parent=ak; end local ai=false; ah.Touched:Connect(function(
aj)if ai or aj:IsDescendantOf(workspace.CurrentCamera)then return; end ai=true;
local ak=require(script.Parent.Audio);ak.play({Id=9114482147,Volume=0.35,Pitch=
0.75+math.random()*0.1,Cut=0.3},ah.Position,{rolloff=50});end);b:AddItem(ah,8);end
local af=0; local ag=0; local ah=nil; function f.muzzleSmoke(ai)if w then return;
end if not ai then return; end local aj=os.clock();af=math.max(0,af-(aj-ag)*1.5)+1;
ag=aj; local ak=ah; if not ak or ak.Parent~=ai then if ak then ak:Destroy();end
local X=Instance.new((_x328f3f400194p[23]));X.Name=(_x328f3f400194p[57]);X.Texture=
(_x328f3f400194p[6]);X.Color=ColorSequence.new(Color3.
fromRGB(200,200,200));X.LightInfluence=1; X.Transparency=NumberSequence.new({
NumberSequenceKeypoint.new(0,0.82),NumberSequenceKeypoint.new(1,1)});X.Size=
NumberSequence.new({NumberSequenceKeypoint.new(0,0.12),NumberSequenceKeypoint.
new(1,0.9)});X.Lifetime=NumberRange.new(0.9,1.6);X.Speed=NumberRange.new(0.4,1.1);X
.Acceleration=Vector3.new(0,1.6,0);X.Drag=2; X.SpreadAngle=Vector2.new(25,25);X.
RotSpeed=NumberRange.new(-40,40);X.Rate=0; X.LockedToPart=false; X.Parent=ai; ah=X;
ak=X; end(ak):Emit(if af>6 then 3 else 1);end d.startClient();return f;