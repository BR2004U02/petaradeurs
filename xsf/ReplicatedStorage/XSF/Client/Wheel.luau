-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="a5df54c17cd1"
local _xe6a937c225a7p={"\179\149\131\148\175\136\150\147\146\181\131\148\144\143\133\131","\180\147\136\181\131\148\144\143\133\131","\190\181\160\185\177\142\131\131\138","\177\142\131\131\138","\165\135\136\144\135\149\161\148\137\147\150","\182\137\150","\179\175\181\133\135\138\131","\180\143\136\129","\160\148\135\139\131","\179\175\165\137\148\136\131\148","\179\175\181\146\148\137\141\131","\175\146\131\139","\181\146\148\137\141\131","\161\148\137\145","\175\133\137\136\167\148\131\135","","\170\135\132\131\138","\165\131\136\146\131\148","\168\135\139\131","\146\142\131\198\145\131\135\150\137\136\198\136\135\139\131\198\143\136\198\146\142\131\198\139\143\130\130\138\131","\180\135\130\143\147\149","\136\147\139\132\131\148","\178\131\158\146","\161\147\143\169\132\140\131\133\146","\165\137\138\137\148","\177\131\135\150\137\136\177\142\131\131\138","\173\131\159\132\137\135\148\130\171\137\147\149\131"};for i,s in ipairs(_xe6a937c225a7p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),230))end;_xe6a937c225a7p[i]=table.concat(t)end;local a=game:GetService((_xe6a937c225a7p[1]));local b=game:GetService((_xe6a937c225a7p[2]));
local c=script.Parent.Parent; local d=require(c.Shared.Config);local e=require(
script.Parent.Input);local f=require(script.Parent.UI);local g=require(script.
Parent.WeaponController);local h,i=f.Color,f.Font; local j={};j.open=false; local k=
0.28; local l=175; local m=nil; local n=nil; local o=nil; local p=nil; local q=nil;
local r={};local s=nil; local t=nil; local function u()local v=f.screen((_xe6a937c225a7p[3])
,90);v.Enabled=false; m=v; local w=f.part(v,(_xe6a937c225a7p[4]),(_xe6a937c225a7p[5]),{AnchorPoint=
Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(520
,520),GroupTransparency=1});n=w; f.scale(w);local x=(w:FindFirstChild((_xe6a937c225a7p[6])));if not
x then f.new((_xe6a937c225a7p[7]),w,{Name=(_xe6a937c225a7p[6])});end local y,z=f.part(w,(_xe6a937c225a7p[8]),(_xe6a937c225a7p[9]),{
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.
fromOffset(480,480),BackgroundColor3=h.Ink,BackgroundTransparency=0.35});if not z
then f.new((_xe6a937c225a7p[10]),y,{CornerRadius=UDim.new(1,0)});f.new((_xe6a937c225a7p[11]),y,{Color=h
.Line,Thickness=1});end o=y; p=f.proto(y,(_xe6a937c225a7p[12]),(_xe6a937c225a7p[9]),function(A)A.AnchorPoint=
Vector2.new(0.5,0.5);A.Size=UDim2.fromOffset(128,76);A.BackgroundColor3=h.Panel; A.
BackgroundTransparency=0.2; f.new((_xe6a937c225a7p[10]),A,{CornerRadius=UDim.new(0,8)});f.
new((_xe6a937c225a7p[11]),A,{Name=(_xe6a937c225a7p[13]),Color=h.Line,Thickness=1.5});f.new((_xe6a937c225a7p[7]),A,{
Name=(_xe6a937c225a7p[14])});f.new((_xe6a937c225a7p[9]),A,{Name=(_xe6a937c225a7p[15]),Position=UDim2.fromOffset(6,4),
Size=UDim2.new(1,-12,0,44)});f.text(A,(_xe6a937c225a7p[16]),{Name=(_xe6a937c225a7p[17]),Position=UDim2.new(0,6,1,-
24),Size=UDim2.new(1,-12,0,18),TextXAlignment=Enum.TextXAlignment.Center,
FontFace=i.Display,TextSize=14,TextTruncate=Enum.TextTruncate.AtEnd});end);local A
=f.part(w,(_xe6a937c225a7p[18]),(_xe6a937c225a7p[9]),{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.
fromScale(0.5,0.5),Size=UDim2.fromOffset(200,60)});q=f.text(A,(_xe6a937c225a7p[16]),{Size=UDim2.
fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,FontFace=i.DisplayBold,
TextSize=22},(_xe6a937c225a7p[19]),(_xe6a937c225a7p[20]));f.ready((_xe6a937c225a7p[3]));end
local function v()local w=o; f.clear(w);table.clear(r);local x=#g.inventory; if x==0
then return; end local y=t and t.modules.Inventory; local z=w:GetAttribute(
(_xe6a937c225a7p[21]));local A=if type(z)==(_xe6a937c225a7p[22])then z else math.max(l,x*142/(math.pi*2));if
type(z)~=(_xe6a937c225a7p[22])then w.Size=UDim2.fromOffset(A*2+150,A*2+150);if n then n.Size=
UDim2.fromOffset(A*2+190,A*2+190);end end for B,C in ipairs(g.inventory)do local
D=f.spawn(p,B);local E=(B-1)/x*math.pi*2; D.Position=UDim2.new(0.5,math.sin(E)*A,
0.5,-math.cos(E)*A);local F,G=pcall(d.weapon,C);f.set(D,(_xe6a937c225a7p[17]),(_xe6a937c225a7p[23]),string.
upper(F and G.DisplayName or C));if F and y and y.icon then local H=f.find(D,
(_xe6a937c225a7p[15]),(_xe6a937c225a7p[24]))or D; local I=y.icon(H,C,G,2.6);I.Size=UDim2.fromScale(1,1);
I.Position=UDim2.new();end table.insert(r,{b=D,slot=B});end end local function w(x
)if x==s then return; end s=x; for y,z in ipairs(r)do local A=y==x; f.set(z.b,
(_xe6a937c225a7p[13]),(_xe6a937c225a7p[25]),if A then h.Amber else h.Line);local B=f.find(z.b,(_xe6a937c225a7p[14]),
(_xe6a937c225a7p[7]));if B then f.tween(B,0.12,{Scale=if A then 1.12 else 1});end end if q
then local y=x and g.inventory[x];local z,A=pcall(d.weapon,y or(_xe6a937c225a7p[16]));q.Text=if y
then string.upper(z and A.DisplayName or y)else(_xe6a937c225a7p[16]);end end local x={};local 
function y(z)for A,B in ipairs(d.Game.Keybinds.WeaponWheel or{})do if z.KeyCode.
Name==B or z.UserInputType.Name==B then return true; end end return false; end a.
InputBegan:Connect(function(z)if y(z)then x[if z.KeyCode~=Enum.KeyCode.Unknown
then z.KeyCode else z.UserInputType]=true; end end);a.InputEnded:Connect(function(
z)if y(z)then x[if z.KeyCode~=Enum.KeyCode.Unknown then z.KeyCode else z.
UserInputType]=nil; end end);local function z()return next(x)~=nil; end local 
function A(B)if not j.open then return; end j.open=false; e.setMenu((_xe6a937c225a7p[4]),false);
if B and s and g.inventory[s]and s~=g.slot then g.equip(s);end local C,D=m,n; if D
then f.tween(D,0.12,{GroupTransparency=1});task.delay(0.13,function()if not j.
open and C then C.Enabled=false; end end);end end local function B()if j.open or#g
.inventory<2 or g.blocked or not t.alive then return; end if not m then u();end j.
open=true; s=nil; v();w(g.slot);local C,D=m,n; C.Enabled=true; D.GroupTransparency=1;
local E=(D:FindFirstChild((_xe6a937c225a7p[6])));if E then E.Scale=0.9; f.tween(E,0.18,{Scale=1});
end f.tween(D,0.15,{GroupTransparency=0});e.setMenu((_xe6a937c225a7p[4]),true);end function j.
start(C)t=C; local D=nil; e.Began:Connect(function(E)if E==(_xe6a937c225a7p[26])then D=os.
clock();end end);e.Ended:Connect(function(E)if E~=(_xe6a937c225a7p[26])or j.open then
return; end if D and os.clock()-D<k then g.cycle(1);end D=nil; end);b.RenderStepped:
Connect(function()if D and not j.open and os.clock()-D>=k then D=nil; if z()then
B();end end if not j.open then return; end if not z()then A(true);return; end local
E=e.stick();if E.Magnitude<0.5 and e.Mode==(_xe6a937c225a7p[27])then local F=workspace.
CurrentCamera.ViewportSize; local G=a:GetMouseLocation()-F*0.5; E=if G.Magnitude>
40 then Vector2.new(G.X,-G.Y)/G.Magnitude else Vector2.zero; else E=Vector2.new(E
.X,E.Y);end if E.Magnitude>0.5 and#r>0 then local F=math.atan2(E.X,E.Y)%(math.pi*
2);local G=math.pi*2/#r; w(math.floor(F/G+0.5)%#r+1);end end);end return j;