-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="b141bc424f0d"
local _xd6c2ede43494p={"\134\186\183\175\179\164\165","\154\191\177\190\162\191\184\177","\132\163\184\133\179\164\160\191\181\179","\158\163\187\183\184\185\191\178","\149\185\186\185\164\149\185\164\164\179\181\162\191\185\184\147\176\176\179\181\162","\142\133\144\137\128\191\165\191\185\184","\148\186\185\185\187\147\176\176\179\181\162","\142\133\144\137\128\191\165\191\185\184\148\186\185\185\187","\133\181\164\179\179\184\145\163\191","\142\133\144\137\128\191\165\191\185\184\145\164\183\191\184","\159\187\183\177\179\154\183\180\179\186","\152\185\191\165\179","\164\180\174\183\165\165\179\162\236\249\249\162\179\174\162\163\164\179\165\249\166\183\164\162\191\181\186\179\165\249\165\187\185\189\179\137\187\183\191\184\248\178\178\165","\134\186\183\175\179\164\145\163\191","\152\191\177\190\162","\155\185\178\179\186","\158\163\187\183\184\185\191\178\132\185\185\162\134\183\164\162","\130\185\164\165\185","\131\166\166\179\164\130\185\164\165\185","\148\183\165\179\134\183\164\162","\158\191\177\190\186\191\177\190\162","\142\133\144\137\130\190\179\164\187\183\186","\130\190\179\164\187\183\186"};for i,s in ipairs(_xd6c2ede43494p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),214))end;_xd6c2ede43494p[i]=table.concat(t)end;local a=game:GetService((_xd6c2ede43494p[1]));local b=game:GetService((_xd6c2ede43494p[2]));local c=
game:GetService((_xd6c2ede43494p[3]));local d=script.Parent.Parent; local e=require(d.
Shared.Attachments);local f=require(script.Parent.WeaponController);local g={};
local h=a.LocalPlayer; local i=nil; local j=nil; local k=nil; local l=nil; local m={};
local n={};local o=nil; local p={};local function q(r)if r:IsA((_xd6c2ede43494p[4]))then p[r]
=true; r.AncestryChanged:Connect(function(s,t)if not t then p[r]=nil; end end);end
end local function r()if not i then local s=Instance.new((_xd6c2ede43494p[5])
);s.Name=(_xd6c2ede43494p[6]);s.Enabled=false; s.Parent=b; i=s; local t=Instance.new(
(_xd6c2ede43494p[7]));t.Name=(_xd6c2ede43494p[8]);t.Enabled=false; t.Parent=b; j=t; end return
i,j; end local function s()local t=Instance.new((_xd6c2ede43494p[9]));t.Name=
(_xd6c2ede43494p[10]);t.IgnoreGuiInset=true; t.ResetOnSpawn=false; t.DisplayOrder=-6; t.
Enabled=false; local u=Instance.new((_xd6c2ede43494p[11]));u.Name=(_xd6c2ede43494p[12]);u.Size=UDim2.
fromScale(1.2,1.2);u.AnchorPoint=Vector2.new(0.5,0.5);u.Position=UDim2.fromScale(
0.5,0.5);u.BackgroundTransparency=1; u.Image=
(_xd6c2ede43494p[13]);u.ImageTransparency=0.93; u.
ScaleType=Enum.ScaleType.Tile; u.TileSize=UDim2.fromOffset(64,64);u.Parent=t; t.
Parent=h:FindFirstChildOfClass((_xd6c2ede43494p[14]));return t; end local function t()for u,
v in pairs(m)do v:Destroy();m[u]=nil; end end local function u()if not l then
return; end l=nil; local v,w=r();v.Enabled=false; w.Enabled=false; if k then b.
ExposureCompensation=k.Exposure; b.Ambient=k.Ambient; b.OutdoorAmbient=k.Outdoor; k
=nil; end t();if o then o.Enabled=false; end end local function v(w)if l==w then
return; end u();l=w; k={Exposure=b.ExposureCompensation,Ambient=b.Ambient,Outdoor=b
.OutdoorAmbient};local x,y=r();x.Enabled=true; if w==(_xd6c2ede43494p[15])then b.
ExposureCompensation=k.Exposure+1.6; b.Ambient=Color3.fromRGB(110,110,110);b.
OutdoorAmbient=Color3.fromRGB(140,140,140);x.TintColor=Color3.fromRGB(120,255,140
);x.Saturation=-0.85; x.Contrast=0.25; x.Brightness=0.08; y.Enabled=true; y.Intensity
=1.4; y.Size=36; y.Threshold=0.82; else x.TintColor=Color3.fromRGB(255,255,255);x.
Saturation=-1; x.Contrast=0.45; x.Brightness=-0.22; y.Enabled=true; y.Intensity=0.7;
y.Size=24; y.Threshold=0.9; end o=o or s();if o then o.Enabled=true; end end local 
function w(x)local y=x and x.atts; local z=y and y.Sight; local A=z and e.List[z];
return A and A.Vision or nil; end local function x()local y=workspace.
CurrentCamera; local z=y.CFrame.Position; local A=y.CFrame.LookVector; local B={};
for C in pairs(p)do do local D=C.Parent; if D and D:IsA((_xd6c2ede43494p[16]))and D~=h.
Character then local E=D:FindFirstChild((_xd6c2ede43494p[17]))or D:FindFirstChild(
(_xd6c2ede43494p[18]))or D:FindFirstChild((_xd6c2ede43494p[19]));if E and E:IsA((_xd6c2ede43494p[20]))then local F=
E.Position-z; local G=F.Magnitude; if G<1500 and(G<8 or F.Unit:Dot(A)>0.5)then
table.insert(B,{m=D,d=G,dead=C.Health<=0});end end end end end table.sort(B,
function(C,D)return C.d<D.d; end);local C={};local D=os.clock();for E=1,math.min(#B,
28)do local F=B[E];C[F.m]=true; local G=m[F.m];if not G then local H=Instance.new(
(_xd6c2ede43494p[21]));H.Name=(_xd6c2ede43494p[22]);H.FillColor=Color3.fromRGB(255,255,255);H.
OutlineColor=Color3.fromRGB(255,255,255);H.OutlineTransparency=0.6; H.DepthMode=
Enum.HighlightDepthMode.Occluded; H.Adornee=F.m; H.Parent=F.m; m[F.m]=H; G=H; end
local H=1; if F.dead then n[F.m]=n[F.m]or D; H=math.clamp(1-(D-n[F.m])/30,0.15,1);
else n[F.m]=nil; end(G).FillTransparency=0.05+(1-H)*0.75; end for E,F in pairs(m)
do if not C[E]or not E.Parent then F:Destroy();m[E]=nil; end end end local y=0;
local function z()local A=f.current; local B=w(A);local C=A~=nil and A.vm~=nil and
A.vm.scoped==true and A.vm.visible~=false; if B and C then v(B);local D=i; if B==
(_xd6c2ede43494p[15])then D.Brightness=0.06+math.noise(os.clock()*7,0.3)*0.04; end if o then
local E=(o:FindFirstChild((_xd6c2ede43494p[12])));if E then E.Position=UDim2.fromScale(0.5+(
math.random()-0.5)*0.08,0.5+(math.random()-0.5)*0.08);end end if B==(_xd6c2ede43494p[23])then
local E=os.clock();if E-y>0.25 then y=E; x();end end elseif l then u();end end
function g.start(A)for B,C in ipairs(workspace:GetDescendants())do q(C);end
workspace.DescendantAdded:Connect(q);c:BindToRenderStep((_xd6c2ede43494p[6]),Enum.
RenderPriority.Camera.Value+5,z);h.CharacterRemoving:Connect(u);end return g;