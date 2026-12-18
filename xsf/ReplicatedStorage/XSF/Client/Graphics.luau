-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="99736b13c224"
local _xfcd105e22cc2p={"\172\144\157\133\153\142\143","\174\137\146\175\153\142\138\149\159\153","\176\149\155\148\136\149\146\155","\186\137\144\144","\172\153\142\154\147\142\145\157\146\159\153","\190\157\144\157\146\159\153\152","\169\143\153\142\181\146\140\137\136\175\153\142\138\149\159\153","\170\174\175\153\142\138\149\159\153","\170\174","\187\137\149\175\153\142\138\149\159\153","\191\147\146\143\147\144\153","\172\148\147\146\153","\168\157\158\144\153\136","\172\191","\175\159\142\149\140\136\191\147\146\136\153\132\136","\164\175\186\163\190\147\147\136","\198\220","\175\137\146\174\157\133\143\185\154\154\153\159\136","\185\146\157\158\144\153\152","\172\147\143\136\185\154\154\153\159\136","\162\164\175\186\163","\191\147\144\147\142\191\147\142\142\153\159\136\149\147\146\185\154\154\153\159\136","\187\144\147\158\157\144\175\148\157\152\147\139\143","\164\175\186\163\190\144\147\147\145","\172\144\157\133\153\142\187\137\149","\164\175\186\163\178\147\136\149\159\153","\175\159\142\153\153\146\187\137\149","\191\157\146\138\157\143\187\142\147\137\140","\169\181\191\147\142\146\153\142","\187\142\157\140\148\149\159\143","\176\147\139\185\154\154\153\159\136\143","\189\137\136\147","\143\136\142\149\146\155","\214","\187\142\157\140\148\149\159\143\220\143\153\136\220\136\147\220\217\143\220\136\147\220\151\153\153\140\220\136\148\153\220\155\157\145\153\220\143\145\147\147\136\148\210\220\191\148\157\146\155\153\220\149\136\220\149\146\220\175\153\136\136\149\146\155\143\210","\186\147\144\152\153\142","\164\175\186\163\187\144\157\143\143\186\149\132","\190\157\143\153\172\157\142\136","\164\175\186\163\187\144\157\143\143\191\147\140\133","\181\146\143\136\157\146\159\153"};for i,s in ipairs(_xfcd105e22cc2p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),252))end;_xfcd105e22cc2p[i]=table.concat(t)end;local a=game:GetService((_xfcd105e22cc2p[1]));local b=game:GetService((_xfcd105e22cc2p[2]));local c=
game:GetService((_xfcd105e22cc2p[3]));local d=require(script.Parent.Parent.Shared.Config);
local e=require(script.Parent.Parent.Shared.Signal);local f=require(script.Parent
.Settings);local g=require(script.Parent.Effects);local h=require(script.Parent.UI
);local i={};i.Changed=e.new();i.mode=(_xfcd105e22cc2p[4]);i.measuredFps=nil; i.fps=60; local j={
(_xfcd105e22cc2p[5]),(_xfcd105e22cc2p[6]),(_xfcd105e22cc2p[4])};local k={Performance=1,Balanced=2,Full=3};local 
function l()return d.Game.Graphics or{};end local function m()local n=game:
GetService((_xfcd105e22cc2p[7]));local o,p=pcall(function()return game:GetService(
(_xfcd105e22cc2p[8])).VREnabled; end);if o and p then return(_xfcd105e22cc2p[9]);end if game:GetService(
(_xfcd105e22cc2p[10])):IsTenFootInterface()then return(_xfcd105e22cc2p[11]);end if n.TouchEnabled and
not n.KeyboardEnabled then local q=workspace.CurrentCamera.ViewportSize; return
if math.min(q.X,q.Y)<600 then(_xfcd105e22cc2p[12])else(_xfcd105e22cc2p[13]);end return(_xfcd105e22cc2p[14]);end local n={};do
local o=game:GetService((_xfcd105e22cc2p[15]));local p=script.Parent.Parent; o.Error:
Connect(function(q,r,s)if#n>=3 or not s then return; end if s:IsDescendantOf(p)or
s.Name==(_xfcd105e22cc2p[16])then table.insert(n,string.sub(s.Name..(_xfcd105e22cc2p[17])..q,1,200));end end);
end local o={};local function p(q,r,s)local t=o[q];if not t then t={};o[q]=t; end if
t[r]==nil then t[r]=(q)[r];end(q)[r]=s; end local function q()for r,s in pairs(o)
do if r.Parent then for t,u in pairs(s)do pcall(function()(r)[t]=u; end);end end
end table.clear(o);end local function r(s)q();g.setLow(s==(_xfcd105e22cc2p[5]));g.
setScale(if s==(_xfcd105e22cc2p[4])then 1 elseif s==(_xfcd105e22cc2p[6])then 0.6 else 0.35);if s~=(_xfcd105e22cc2p[4])
then for t,u in ipairs(c:GetChildren())do if u:IsA((_xfcd105e22cc2p[18]))then p(u,
(_xfcd105e22cc2p[19]),false);end if s==(_xfcd105e22cc2p[5])and u:IsA((_xfcd105e22cc2p[20]))and not string.
find(u.Name,(_xfcd105e22cc2p[21]))then if not u:IsA((_xfcd105e22cc2p[22]))then p(u,(_xfcd105e22cc2p[19])
,false);end end end end if s==(_xfcd105e22cc2p[5])then p(c,(_xfcd105e22cc2p[23]),false);local t
=c:FindFirstChild((_xfcd105e22cc2p[24]));if t then p(t,(_xfcd105e22cc2p[19]),false);end end if s~=i.mode
then i.mode=s; i.Changed:Fire(s);end end local function s(t)local u=a.LocalPlayer:
FindFirstChildOfClass((_xfcd105e22cc2p[25]));if not u then return; end local v=(u:
FindFirstChild((_xfcd105e22cc2p[26])));if not v then v=h.new((_xfcd105e22cc2p[27]),u,{Name=
(_xfcd105e22cc2p[26]),ResetOnSpawn=false,DisplayOrder=40,IgnoreGuiInset=true});end local w
=h.new((_xfcd105e22cc2p[28]),v,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,
0,70),Size=UDim2.fromOffset(460,34),BackgroundColor3=h.Color.Ink,
BackgroundTransparency=0.2,GroupTransparency=1});h.new((_xfcd105e22cc2p[29]),w,{CornerRadius
=UDim.new(0,6)});h.text(w,t,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.
TextXAlignment.Center,FontFace=h.Font.Mono,TextSize=13});h.tween(w,0.3,{
GroupTransparency=0});task.delay(4,function()h.tween(w,0.6,{GroupTransparency=1});
task.wait(0.7);w:Destroy();end);end local function t()local u=f.get((_xfcd105e22cc2p[30]));if u
==(_xfcd105e22cc2p[4])or u==(_xfcd105e22cc2p[6])or u==(_xfcd105e22cc2p[5])then return u; end return i.autoMode
or(_xfcd105e22cc2p[4]);end local function u(v)if v>=75 then return(_xfcd105e22cc2p[4]);end if v>=45 then
return(_xfcd105e22cc2p[6]);end return(_xfcd105e22cc2p[5]);end local v=240; local w=table.create(v,1/
60);local x=0; local y=0; local function z(A)x=x%v+1; w[x]=A; if y<v then y+=1; end
end function i.start(A)if f.get((_xfcd105e22cc2p[31]))==true and f.get((_xfcd105e22cc2p[30]))==
(_xfcd105e22cc2p[32])then f.set((_xfcd105e22cc2p[30]),(_xfcd105e22cc2p[5]));end local B=l().Default; if type(B)==
(_xfcd105e22cc2p[33])and k[B]then i.autoMode=B; end r(t());f.Changed:Connect(function(C)if C==
(_xfcd105e22cc2p[30])or C==(_xfcd105e22cc2p[34])then r(t());end end);c.ChildAdded:Connect(function()task.defer(
r,i.mode);end);local C,D,E=0,0,0; local F=require(script.Parent.Parent.Shared.Net);
task.spawn(function()while true do task.wait(60);if C>0 and d.Game.
PerformanceReports~=false then local G=table.clone(n);table.clear(n);pcall(
function()F.Report:FireServer(D/C,E/C,m(),i.mode,G);end);end C,D,E=0,0,0; end end);
local G=false; local H,I=0,0; local J,K=0,0; local L=0; local M=0; b.RenderStepped:
Connect(function(N)z(N);J+=N; K+=1; if J>=1 then i.fps=K/J; J,K=0,0; if A.alive then
C+=1; D+=i.fps; if i.fps<30 then E+=1; end end local O=l();if f.get((_xfcd105e22cc2p[30]))==
(_xfcd105e22cc2p[32])and O.AdaptDown~=false and i.measuredFps then if i.fps<35 and A.alive then
L+=1; else L=0; end if L>=6 and i.mode~=(_xfcd105e22cc2p[5])and os.clock()-M>30 then L=0;
M=os.clock();local P=j[k[i.mode]-1];i.autoMode=P; r(P);s((
(_xfcd105e22cc2p[35])):format(
string.upper(P)));end end end if G then H+=N; I+=1; end end);task.spawn(function()
while not A.alive do task.wait(0.5);end task.wait(5);G=true; task.wait(6);G=false;
local N=table.create(y);for O=1,y do N[O]=w[O];end table.sort(N);local O=N[math.
max(1,math.floor(#N/2))];local P=if O and O>0 then 1/O else 60; i.measuredFps=P; if
f.get((_xfcd105e22cc2p[30]))==(_xfcd105e22cc2p[32])and not(type(l().Default)==(_xfcd105e22cc2p[33])and k[l().Default])
then local Q=u(P);i.autoMode=Q; r(Q);end end);local N=Enum.Material.Glass; local O=
Instance.new((_xfcd105e22cc2p[36]));O.Name=(_xfcd105e22cc2p[37]);local P={};local Q={};local R=false;
local function S(T)return T:IsA((_xfcd105e22cc2p[38]))and(T).Material==N and(T).
Transparency>0 and(T).Transparency<1; end local function T(U)local V,W=pcall(
function()return U:Clone();end);if not V or not W then return nil; end W:
ClearAllChildren();W.Material=Enum.Material.SmoothPlastic; W.Anchored=true; W.
CanCollide,W.CanQuery,W.CanTouch=false,false,false; W.CastShadow=false; W.Name=
(_xfcd105e22cc2p[39]);return W; end local function U(V)local W=P[V];if W==true then W=T(V
);P[V]=W or false; end if typeof(W)==(_xfcd105e22cc2p[40])then(W).CFrame=V.CFrame;(W).Parent=
O; V.LocalTransparencyModifier=1; if not V.Anchored then Q[V]=W; end end end local 
function V(W)local X=P[W];if typeof(X)==(_xfcd105e22cc2p[40])then(X).Parent=nil; end if W.
Parent then W.LocalTransparencyModifier=0; end Q[W]=nil; end local function W(X)if
X.Parent==O or P[X]~=nil then return; end if S(X)then P[X]=true; if R then U(X);end
end end task.defer(function()for X,Y in ipairs(workspace:GetDescendants())do W(Y
);if X%4000==0 then task.wait();end end end);workspace.DescendantAdded:Connect(W);
workspace.DescendantRemoving:Connect(function(X)local Y=P[X];if Y~=nil then if
typeof(Y)==(_xfcd105e22cc2p[40])then(Y):Destroy();end P[X]=nil; Q[X]=nil; end end);local X=nil;
local Y=0; b.Heartbeat:Connect(function(Z)Y+=Z; if Y>=0.2 then Y=0; X=X or require(
script.Parent.WeaponController);local _=((l())).GlassFix~=false and A.alive and X
.current~=nil and not(A.thirdPerson or A.showSelf);if _~=R then R=_; O.Parent=if R
then workspace.CurrentCamera else nil; for aa in pairs(P)do if R then U(aa);else
V(aa);end end elseif R then for aa,ab in pairs(P)do if typeof(ab)==(_xfcd105e22cc2p[40])then
local ac=ab; if S(aa)then if ac.Parent~=O then U(aa);end ac.Transparency=aa.
Transparency; ac.CFrame=aa.CFrame; elseif ac.Parent==O then V(aa);end end end end
end if R then for aa,ab in pairs(Q)do ab.CFrame=aa.CFrame; end end end);end return
i;