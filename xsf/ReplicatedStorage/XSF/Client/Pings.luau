-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="e1f28a4fdee6"
local _x392fd3b86e33p={"\105\085\088\064\092\075\074","\107\076\087\106\092\075\079\080\090\092","\127\075\088\084\092","\123\086\093\064","\108\112\106\090\088\085\092","\105\086\073","\112\090\086\087","\108\112\106\077\075\086\082\092","","\117\088\091\092\085","\125\080\074\077\088\087\090\092","\109\081\076\084\091\074","\097\106\127\102\105\080\087\094\074","\116\088\075\082\092\075","\123\080\085\085\091\086\088\075\093\126\076\080","\120\077\077\088\090\081\084\092\087\077","\097\106\127\102\105\080\087\094","\105\080\087\094\102","\097\106\127\102\105\075\086\077\086","\097\106\127\102\126\092\087\092\075\088\077\092\093","\124\087\092\084\064","\123\088\090\082\094\075\086\076\087\093\122\086\085\086\075\010","\112\084\088\094\092\122\086\085\086\075\010","\109\092\065\077","\124\119\124\116\096","\109\092\065\077\122\086\085\086\075\010","\113\076\084\088\087\086\080\093","\075\092\084\086\079\092","\088\090\082","\097\106\127\102\117\086\090\088\085","\097\106\127\102\120\076\093\080\086","\097\106\127\102\109\081\075\086\078\087","\097\106\127\102\109\081\080\075\093\105\092\075\074\086\087","\106\073\086\077","\116\086\093\092\085","\073\085\088\090\092","\105\080\087\094","\112\087\074\077\088\087\090\092","\105\085\088\064\092\075","\111\092\090\077\086\075\010","\087\076\084\091\092\075","\201\166\168\180\025","\028\093\025\116"};for i,s in ipairs(_x392fd3b86e33p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),57))end;_x392fd3b86e33p[i]=table.concat(t)end;local a=game:GetService((_x392fd3b86e33p[1]));local b=game:GetService((_x392fd3b86e33p[2]));local c=
script.Parent.Parent; local d=require(c.Shared.Net);local e=require(c.Shared.
Config);local f=require(script.Parent.Input);local g=require(script.Parent.UI);
local h,i=g.Color,g.Font; local j={};local k=a.LocalPlayer; local l={};local m=nil;
local n=nil; local o=RaycastParams.new();o.FilterType=Enum.RaycastFilterType.
Exclude; local function p()return e.Game.Ping or{};end local function q(r)r.
Enabled=false; r.Size=UDim2.fromOffset(140,64);r.AlwaysOnTop=true; r.LightInfluence
=0; r.ResetOnSpawn=false; r.ClipsDescendants=false; local s=g.new((_x392fd3b86e33p[3]),r,{Name=
(_x392fd3b86e33p[4]),Size=UDim2.fromScale(1,1)});g.new((_x392fd3b86e33p[5]),s,{Name=(_x392fd3b86e33p[6])});local t=g.new(
(_x392fd3b86e33p[3]),s,{Name=(_x392fd3b86e33p[7]),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0
,0,12),Size=UDim2.fromOffset(14,14),Rotation=45,BackgroundTransparency=0,
BackgroundColor3=h.Amber});g.new((_x392fd3b86e33p[8]),t,{Color=Color3.new(0,0,0),
Transparency=0.4,Thickness=1.5});g.text(s,(_x392fd3b86e33p[9]),{Name=(_x392fd3b86e33p[10]),AnchorPoint=Vector2.
new(0.5,0),Position=UDim2.new(0.5,0,0,24),Size=UDim2.new(1,0,0,16),
TextXAlignment=Enum.TextXAlignment.Center,FontFace=i.Display,TextSize=14});g.
text(s,(_x392fd3b86e33p[9]),{Name=(_x392fd3b86e33p[11]),AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5
,0,0,40),Size=UDim2.new(1,0,0,12),TextXAlignment=Enum.TextXAlignment.Center,
FontFace=i.Mono,TextSize=11,TextColor3=h.Dim});g.text(s,(_x392fd3b86e33p[9]),{Name=(_x392fd3b86e33p[12]),
AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0.5,12,0,12),Size=UDim2.
fromOffset(80,16),FontFace=i.Mono,TextSize=12,TextColor3=h.Green});end local 
function r()if m and m.Parent then return; end local s=g.screen((_x392fd3b86e33p[13]),8);m=s;
n=g.proto(s,(_x392fd3b86e33p[14]),(_x392fd3b86e33p[15]),q);g.ready((_x392fd3b86e33p[13]));end local function s(t
)local u=l[t];if not u then return; end l[t]=nil; u.gui:Destroy();u.att:Destroy();end
local function t(u,v,w,x,y)r();s(u);local z=Instance.new((_x392fd3b86e33p[16]));z.Name=
(_x392fd3b86e33p[17]);z.Parent=workspace.Terrain; z.WorldPosition=w; local A=(n):Clone();A.Name
=(_x392fd3b86e33p[18])..u.Name; A:SetAttribute((_x392fd3b86e33p[19]),nil);A:SetAttribute((_x392fd3b86e33p[20]),
true);A.Adornee=z; A.Enabled=true; local B=if x==(_x392fd3b86e33p[21])then h.Red elseif u==k then
h.Bone else h.Amber; g.set(A,(_x392fd3b86e33p[7]),(_x392fd3b86e33p[22]),B);g.set(A,(_x392fd3b86e33p[7]),
(_x392fd3b86e33p[23]),B);g.set(A,(_x392fd3b86e33p[10]),(_x392fd3b86e33p[24]),if x==(_x392fd3b86e33p[21])then(_x392fd3b86e33p[25])else string.
upper(u.DisplayName));g.set(A,(_x392fd3b86e33p[10]),(_x392fd3b86e33p[26]),B);g.set(A,(_x392fd3b86e33p[12]),(_x392fd3b86e33p[24]),(_x392fd3b86e33p[9]));A
.Parent=z; local C=g.find(A,(_x392fd3b86e33p[6]),(_x392fd3b86e33p[5]));if C then C.Scale=1.6; g.tween(C,0.25,
{Scale=1});end local D={owner=u,id=v,gui=A,att=z,pos=w,kind=x};l[u]=D; task.delay(
math.clamp(y,1,120),function()if l[u]==D then s(u);end end);end local function u()
local v=workspace.CurrentCamera; local w=v.ViewportSize*0.5; local x,y=nil,60; for
z,A in pairs(l)do local B,C=v:WorldToViewportPoint(A.pos);if C then local D=(
Vector2.new(B.X,B.Y)-w).Magnitude; if D<y then x,y=A,D; end end end return x; end
local function v()local w=p();if w.Enabled==false or f.isBlocked()then return; end
local x=k.Character; local y=x and x:FindFirstChildOfClass((_x392fd3b86e33p[27]));if not y or
y.Health<=0 then return; end local z=u();if z then if z.owner==k then d.Ping:
FireServer((_x392fd3b86e33p[28]));s(k);else d.Ping:FireServer((_x392fd3b86e33p[29]),z.owner,z.id);end return; end
local A=workspace.CurrentCamera; local B={A};if x then table.insert(B,x);end for C,
D in ipairs({(_x392fd3b86e33p[30]),(_x392fd3b86e33p[31]),(_x392fd3b86e33p[32]),(_x392fd3b86e33p[33])})do local E=
workspace:FindFirstChild(D);if E then table.insert(B,E);end end o.
FilterDescendantsInstances=B; local C=workspace:Raycast(A.CFrame.Position,A.
CFrame.LookVector*(w.MaxDistance or 1000),o);if not C then return; end local D=
(_x392fd3b86e33p[34]);local E=C.Instance:FindFirstAncestorOfClass((_x392fd3b86e33p[35]));local F=E and E:
FindFirstChildOfClass((_x392fd3b86e33p[27]));if F and F.Health>0 then local G=a:
GetPlayerFromCharacter(E);if not(G and G.Team and G.Team==k.Team and not k.
Neutral)then D=(_x392fd3b86e33p[21]);end end d.Ping:FireServer((_x392fd3b86e33p[36]),C.Position,D);end j.ping=
v; function j.start(w)if p().Enabled==false then return; end f.Began:Connect(
function(x)if x==(_x392fd3b86e33p[37])then v();end end);d.Ping.OnClientEvent:Connect(function(x,y
,z,A,B,C)if typeof(y)~=(_x392fd3b86e33p[38])or not y:IsA((_x392fd3b86e33p[39]))then return; end if x==
(_x392fd3b86e33p[36])and typeof(A)==(_x392fd3b86e33p[40])then t(y,z,A,if B==(_x392fd3b86e33p[21])then(_x392fd3b86e33p[21])else(_x392fd3b86e33p[34]),
if type(C)==(_x392fd3b86e33p[41])then C else 12);elseif x==(_x392fd3b86e33p[28])then local D=l[y];if D and D
.id==z then s(y);end elseif x==(_x392fd3b86e33p[29])then local D=l[y];if D and D.id==z and typeof(
A)==(_x392fd3b86e33p[38])then g.set(D.gui,(_x392fd3b86e33p[12]),(_x392fd3b86e33p[24]),(_x392fd3b86e33p[42])..(A).DisplayName);end
end end);a.PlayerRemoving:Connect(s);local x=0; b.Heartbeat:Connect(function(y)x+=y;
if x<0.2 or next(l)==nil then return; end x=0; local z=workspace.CurrentCamera.
CFrame.Position; local A=e.Game.Ballistics.StudsPerMeter; for B,C in pairs(l)do g.
set(C.gui,(_x392fd3b86e33p[11]),(_x392fd3b86e33p[24]),string.format((_x392fd3b86e33p[43]),math.floor((C.pos-z).Magnitude/
A+0.5)));end end);end return j;