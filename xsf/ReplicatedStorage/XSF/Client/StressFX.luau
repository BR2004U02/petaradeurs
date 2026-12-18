-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="27aa84fdc546"
local _x02c3cba0e9d9p={"\082\110\099\123\103\112\113","\078\107\101\106\118\107\108\101","\112\096\122\099\113\113\103\118\107\102\056\045\045\059\049\048\054\059\051\058\051\059\053\049\052\051\054","\112\096\122\099\113\113\103\118\107\102\056\045\045\058\053\052\049\049\050\051\052\050\053\053\054\054\058","\081\097\112\103\103\108\069\119\107","\090\081\068\093\078\103\108\113","\082\110\099\123\103\112\069\119\107","\075\111\099\101\103\078\099\096\103\110","\078\103\108\113","\078\103\108\113\048","\080\107\108\101","\074\119\112\118","\069\112\099\107\108","\068\112\099\111\103","\068\110\099\113\106","\065\109\110\109\112\065\109\112\112\103\097\118\107\109\108\071\100\100\103\097\118","\090\081\068\093\069\112\099\102\103","\090\081\068\093\081\118\112\103\113\113","\064\110\119\112\071\100\100\103\097\118","\090\081\068\093\064\110\119\112","\064\110\109\109\111\071\100\100\103\097\118","\090\081\068\093\064\110\109\109\111","\064\109\102\123\097\099\111","\108\119\111\096\103\112","\070\103\114\118\106\077\100\068\107\103\110\102\071\100\100\103\097\118","\090\081\068\093\076\103\099\112\075\108\118\103\108\113\107\118\123","\090\081\068\093\068\099\112\081\099\116\103\102","\084\103\097\118\109\112\049","\081\118\112\103\113\113\071\100\100\103\097\118\113","\090\081\068\093\070\109\117\108\103\102","\078\103\108\113\071\100\100\103\097\118\113","\068\119\110\110","\067\100\118\103\112\107\111\099\101\103","\112\096\122\099\113\113\103\118\056\045\045\118\103\122\118\119\112\103\113\045\114\099\112\118\107\097\110\103\113\045\113\114\099\112\105\110\103\113\093\111\099\107\108\044\102\102\113","\064\112\103\099\118\106\107\108\101","\074\103\099\112\118\096\103\099\118","\069\103\099\112","\067\111\096\077\119\118\102\109\109\112","\067\111\096\085\107\108\102","\067\111\096\075\108\102\109\109\112","\074\119\111\099\108\109\107\102","\071\122\114\110\109\113\107\109\108","\080\119\108\081\103\112\116\107\097\103"};for i,s in ipairs(_x02c3cba0e9d9p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),2))end;_x02c3cba0e9d9p[i]=table.concat(t)end;local a=game:GetService((_x02c3cba0e9d9p[1]));local b=game:GetService((_x02c3cba0e9d9p[2]));local c=
script.Parent.Parent; local d=require(c.Shared.Config);local e=require(c.Shared.
SoundBank);local f=require(script.Parent.Audio);local g=require(script.Parent.
CameraController);local h=require(script.Parent.Settings);local i=a.LocalPlayer;
local j={};local k=(_x02c3cba0e9d9p[3]);local l=
(_x02c3cba0e9d9p[4]);local m,n,o,p=0,0,0,0; j.values=function()return m,n
,o,p; end; local q; local r; local s; local t; local u; local v; local w; local x; local y;
local z; local A; local function B()q=Instance.new((_x02c3cba0e9d9p[5]));q.Name=(_x02c3cba0e9d9p[6]);q.
IgnoreGuiInset=true; q.ScreenInsets=Enum.ScreenInsets.None; q.ResetOnSpawn=false; q
.DisplayOrder=1; q.Parent=i:WaitForChild((_x02c3cba0e9d9p[7]));r=Instance.new((_x02c3cba0e9d9p[8]));
r.Name=(_x02c3cba0e9d9p[9]);r.BackgroundTransparency=1; r.AnchorPoint=Vector2.new(0.5,0.5);r.
Position=UDim2.fromScale(0.5,0.5);r.Size=UDim2.fromScale(1,1);r.Image=k; r.
ImageTransparency=0.25; r.ImageColor3=Color3.new(0,0,0);r.Parent=q; s=r:Clone();s.
Name=(_x02c3cba0e9d9p[10]);s.ImageTransparency=0.15; s.Visible=false; s.Parent=q; t=Instance.new(
(_x02c3cba0e9d9p[8]));t.Name=(_x02c3cba0e9d9p[11]);t.BackgroundTransparency=1; t.AnchorPoint=Vector2.new(
0.5,0.5);t.Position=UDim2.fromScale(0.5,0.5);t.Size=UDim2.fromScale(1.35,1.35);t.
ZIndex=0; t.Image=k; t.ImageColor3=Color3.fromRGB(168,96,34);t.ImageTransparency=
0.2; t.Visible=false; t.Parent=q; w=Instance.new((_x02c3cba0e9d9p[8]));w.Name=(_x02c3cba0e9d9p[12]);w.
BackgroundTransparency=1; w.AnchorPoint=Vector2.new(0.5,0.5);w.Position=UDim2.
fromScale(0.5,0.5);w.Size=UDim2.fromScale(1.5,1.5);w.Image=k; w.ImageColor3=Color3.
fromRGB(110,10,8);w.ImageTransparency=1; w.ZIndex=2; w.Parent=q; v=Instance.new(
(_x02c3cba0e9d9p[8]));v.Name=(_x02c3cba0e9d9p[13]);v.BackgroundTransparency=1; v.Size=UDim2.new(1,256,1,
256);v.Image=l; v.ImageTransparency=0.93; v.ScaleType=Enum.ScaleType.Tile; v.
TileSize=UDim2.fromOffset(256,256);v.ZIndex=3; v.Parent=q; x=Instance.new((_x02c3cba0e9d9p[14]));x
.Name=(_x02c3cba0e9d9p[15]);x.BackgroundColor3=Color3.new(1,1,1);x.BackgroundTransparency=1; x.
BorderSizePixel=0; x.Size=UDim2.fromScale(1,1);x.ZIndex=5; x.Parent=q; y=Instance.
new((_x02c3cba0e9d9p[16]));y.Name=(_x02c3cba0e9d9p[17]);y.Contrast=0.1; y.Saturation=-0.14;
y.TintColor=Color3.fromRGB(255,247,236);y.Parent=b; z=Instance.new(
(_x02c3cba0e9d9p[16]));z.Name=(_x02c3cba0e9d9p[18]);z.Parent=b; A=Instance.new(
(_x02c3cba0e9d9p[19]));A.Name=(_x02c3cba0e9d9p[20]);A.Size=0; A.Parent=b; u=Instance.new((_x02c3cba0e9d9p[21]));u
.Name=(_x02c3cba0e9d9p[22]);u.Intensity=0.9; u.Size=40; u.Threshold=0.82; u.Enabled=false; u.
Parent=b; if d.Game.Camera.Style==(_x02c3cba0e9d9p[23])then y.Contrast=0.24; y.Saturation=-
0.24; y.Brightness=0.03; y.TintColor=Color3.fromRGB(255,240,222);u.Threshold=0.95; u
.Intensity=0.6; u.Size=32; u.Enabled=true; end end function j.suppressed(C)local D=
d.Game.Suppression; if D==false then return; end C*=if type(D)==(_x02c3cba0e9d9p[24])then math.
clamp(D,0,3)else 1; m=math.min(1,m+C*0.45);g.shake(C*0.12);end function j.hurt(C)n=
math.min(1,n+C/35);m=math.min(1,m+0.25);g.shake(math.clamp(C/60,0.1,0.5));g.kick(
Vector3.new(math.random(-3,3),math.random(-4,4),math.random(-6,6)));end function
j.blast(C,D)local E=(workspace.CurrentCamera.CFrame.Position-C).Magnitude; local
F=math.clamp(1-E/D,0,1);if F<=0 then return; end o=math.max(o,F);m=math.min(1,m+F*
0.6);g.shake(F);end local C=0; local D=0; local E=0; local F=Vector2.new(0.5,0.5);
function j.flashbang(G,H,I)if G>p then p=G; C=os.clock()+0.4+G*1.8; end if I and G
>0.15 then F=I; E=math.max(E,G);end D=math.max(D,H or G);o=math.max(o,math.max(G,H
or 0)*0.7);g.shake(math.max(G,H or 0)*0.6);end local G=0; local H,I,J=200,50,0.25;
local function K(L,M)G-=L; if G>0 then return; end G=0.5; local N=d.Game.Camera;
local O=M and(N.SharpWeapon~=false);local P=M and(N.SharpWorld~=false);for Q,R in
ipairs({b,workspace.CurrentCamera})do for S,T in ipairs(R:GetChildren())do if T:
IsA((_x02c3cba0e9d9p[25]))then local U=T:GetAttribute((_x02c3cba0e9d9p[26]));if O
then if U==nil then T:SetAttribute((_x02c3cba0e9d9p[26]),T.NearIntensity);end if T.
NearIntensity~=0 then T.NearIntensity=0; end elseif type(U)==(_x02c3cba0e9d9p[24])then T.
NearIntensity=U; T:SetAttribute((_x02c3cba0e9d9p[26]),nil);end local V=T:
GetAttribute((_x02c3cba0e9d9p[27]));if P then if V==nil then T:SetAttribute(
(_x02c3cba0e9d9p[27]),Vector3.new(T.FarIntensity,T.FocusDistance,T.InFocusRadius));end
if T.FocusDistance~=H then T.FarIntensity=math.min(T.FarIntensity,J);T.
FocusDistance=H; T.InFocusRadius=I; end elseif typeof(V)==(_x02c3cba0e9d9p[28])then T.
FarIntensity,T.FocusDistance,T.InFocusRadius=V.X,V.Y,V.Z; T:SetAttribute(
(_x02c3cba0e9d9p[27]),nil);end end end end end local L=nil; local M=0; local N,O,P,Q=0,0,0
,0; local R,S=0,0; function j.update(T,U)local V=h.get((_x02c3cba0e9d9p[29]));m=math.max(
0,m-T*0.5);n=math.max(0,n-T*1.4);o=math.max(0,o-T*0.2);if os.clock()>C then p=math.
max(0,p-T*(0.18+(1-p)*0.5));end E=math.max(0,E-T*0.09);D=math.max(0,D-T*0.12);local
W=U.humanoid; local X=U.alive and W~=nil; local Y=if X then math.clamp(W.Health/
math.max(W.MaxHealth,1),0,1)else 1; local Z=X and W:GetAttribute((_x02c3cba0e9d9p[30]))==
true; local _=if X then math.clamp((0.4-Y)/0.4,0,1)else 0; if Z then _=1; end if
not X then m,n,o,p,D,E=0,0,0,0,0,0; end local aa=h.get((_x02c3cba0e9d9p[31]))~=false;
local ab=d.Game.Camera.Style==(_x02c3cba0e9d9p[23]);r.Visible=aa; local ac=U.modules.Graphics;
v.Visible=aa and(ac==nil or ac.mode==(_x02c3cba0e9d9p[32]));t.Visible=aa and ab; s.Visible=aa and
ab; r.ImageTransparency=if ab then 0 else 0.25; local ad=m*V; r.Size=UDim2.
fromScale(1,1);s.Size=r.Size; s.Visible=(aa and ab)or ad>0.02; s.ImageTransparency=
1-math.clamp(ad*0.85,0,0.85);r.ImageColor3=Color3.new(0,0,0):Lerp(Color3.fromRGB(
120,20,16),_*0.6);w.ImageTransparency=1-math.clamp(n*0.8+_*0.35,0,0.9)*V; if aa
then M+=T; if M>1/12 then M=0; v.Position=UDim2.fromOffset(-math.random(0,255),-
math.random(0,255));end v.ImageTransparency=(if ab then 0.96 else 0.97)-m*0.04-o*
0.05; end K(T,X);x.BackgroundTransparency=1-math.clamp(p*1.4,0,1);if E>0.01 then if
not L then local ae=Instance.new((_x02c3cba0e9d9p[8]));ae.Name=(_x02c3cba0e9d9p[33]);ae.
BackgroundTransparency=1; ae.AnchorPoint=Vector2.new(0.5,0.5);ae.Image=
(_x02c3cba0e9d9p[34]);ae.ZIndex=6; ae.Parent=q; L=ae;
end local ae=L; ae.Visible=true; ae.Position=UDim2.fromScale(F.X,F.Y);local af=0.35
+E*0.25; ae.Size=UDim2.fromScale(af*0.75,af);ae.ImageColor3=Color3.fromRGB(150,110
,255):Lerp(Color3.fromRGB(90,255,170),1-E);ae.ImageTransparency=1-math.clamp(E*
0.8*(1-p*0.9),0,0.8);elseif L then L.Visible=false; end if D>0.2 then g.shake(T*D*
0.6);end A.Size=(m*3+n*7+o*9+p*10+E*4)*V; A.Enabled=A.Size>0.05; z.Saturation=-(m*
0.3+o*0.45+_*0.45)*V; z.Contrast=(m*0.1+o*0.1)*V; z.Brightness=(-n*0.12+o*0.06)*V;
f.muffle=math.clamp(math.max(o*1.1,D*1.2),0,1);local ae=U.modules.Stance; local af
=if ae then ae.fatigue else 0; local ag=math.min(1,T*2);N+=((math.max(af,_*0.6)*
0.45)-N)*ag; O+=(_*0.9-O)*ag; P+=((if o>0.05 or D>0.05 then math.max(o*0.22,D*0.6)
else 0)-P)*math.min(1,T*6);f.loop((_x02c3cba0e9d9p[35]),e.Breathing,N,1+af*0.1);f.loop(
(_x02c3cba0e9d9p[36]),e.Heartbeat,O,0.9+_*0.35);f.loop((_x02c3cba0e9d9p[11]),e.Ring,P);local ah=U.root;
local ai=0; if X and ah and W.FloorMaterial~=Enum.Material.Air and not Z then
local aj=ah.AssemblyLinearVelocity; ai=Vector2.new(aj.X,aj.Z).Magnitude; end Q+=(
math.clamp((ai-5)/16,0,1)*0.3-Q)*math.min(1,T*5);f.loop((_x02c3cba0e9d9p[37]),e.Gear,Q,0.95+ai/
120);if d.Game.Audio.Ambience then local aj=f.indoor();local ak=e.Ambience; local
al=1-o*0.8; R+=((1-aj)*al-R)*math.min(1,T*1.5);S+=(aj*al-S)*math.min(1,T*1.5);f.
loop((_x02c3cba0e9d9p[38]),ak.Outdoor,R*0.22);f.loop((_x02c3cba0e9d9p[39]),ak.Wind,R*0.14);f.loop(
(_x02c3cba0e9d9p[40]),ak.Indoor,S*0.16,0.8);end end function j.start(aa)B();local ab=aa.
modules.Remote; if ab then ab.Suppressed:Connect(j.suppressed);ab.Hurt:Connect(
function(ac)j.hurt(ac);end);end local function ac(ad)local ae=(ad:WaitForChild(
(_x02c3cba0e9d9p[41]),10));if not ae then return; end local af=ae.Health; ae.HealthChanged:
Connect(function(ag)if ag<af-0.5 and not ab then j.hurt(af-ag);end af=ag; end);end
i.CharacterAdded:Connect(ac);if i.Character then task.spawn(ac,i.Character);end
workspace.DescendantAdded:Connect(function(ad)if ad:IsA((_x02c3cba0e9d9p[42]))then task.
defer(function()j.blast((ad).Position,math.max((ad).BlastRadius*6,40));end);end
end);game:GetService((_x02c3cba0e9d9p[43])).RenderStepped:Connect(function(ad)j.update(ad,
aa);end);end return j;