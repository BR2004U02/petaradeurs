-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="8336dc909737"
local _xedccb753e9c6p={"\189\129\140\148\136\159\158","\191\152\131\190\136\159\155\132\142\136","\181\190\171\178\161\130\142\140\129","\171\130\129\137\136\159","\189\140\159\153","\161\140\158\136\159","\169\130\153","\181\190\171\178\161\132\138\133\153","\190\157\130\153\161\132\138\133\153","\134","\175\140\158\136\189\140\159\153","\161\132\138\133\153","\170\136\140\159\185\130\138\138\129\136","\181\190\171\178\170\136\140\159","\171\129\140\158\133\189\130\132\131\153","\161\140\158\136\159\189\130\132\131\153","\136\156\152\132\157"};for i,s in ipairs(_xedccb753e9c6p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),237))end;_xedccb753e9c6p[i]=table.concat(t)end;local a=game:GetService((_xedccb753e9c6p[1]));local b=game:GetService((_xedccb753e9c6p[2]));local c=
require(script.Parent.Input);local d=require(script.Parent.WeaponController);local
e=require(script.Parent.ThirdPerson);local f=require(script.Parent.Audio);local g=
{};g.light=false; g.laser=false; local h={};local i=a.LocalPlayer; local j=
RaycastParams.new();j.FilterType=Enum.RaycastFilterType.Exclude; local k=workspace
:FindFirstChild((_xedccb753e9c6p[3]))or Instance.new((_xedccb753e9c6p[4]));k.Name=(_xedccb753e9c6p[3]);k.Parent=
workspace; local l={};local function m(n)local o=l[n];if o then return o; end local
p=Instance.new((_xedccb753e9c6p[5]));p.Name=(_xedccb753e9c6p[6]);p.Anchored=true; p.CanCollide=false; p.
CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Material=Enum.Material.Neon;
p.Color=Color3.fromRGB(255,40,40);p.Transparency=0.55; p.Size=Vector3.new(0.02,
0.02,1);p.Parent=k; local q=p:Clone();q.Name=(_xedccb753e9c6p[7]);q.Shape=Enum.PartType.Ball; q.Size
=Vector3.new(0.12,0.12,0.12);q.Transparency=0; q.Parent=k; o={part=p,dot=q};l[n]=o;
return o; end local function n(o)local p=l[o];if p then p.part.Transparency=1; p.
dot.Transparency=1; end end local function o(p,q,r)local s=m(p);j.
FilterDescendantsInstances=r; local t=workspace:Raycast(q.Position,q.LookVector*
400,j);local u=if t then t.Position else q.Position+q.LookVector*400; local v=(u-q
.Position).Magnitude; s.part.Size=Vector3.new(0.02,0.02,v);s.part.CFrame=CFrame.
lookAt((q.Position+u)*0.5,u);s.part.Transparency=0.6; s.dot.CFrame=CFrame.new(u);s.
dot.Transparency=if t then 0 else 1; end local function p(q,r)local s=(q:
FindFirstChild((_xedccb753e9c6p[8])));if r and not s then local t=Instance.new((_xedccb753e9c6p[9])
);t.Name=(_xedccb753e9c6p[8]);t.Face=Enum.NormalId.Front; t.Brightness=4; t.Range=55; t.Angle=
48; t.Shadows=true; t.Color=Color3.fromRGB(255,244,226);t.Parent=q; elseif not r and
s then s:Destroy();end end local q=(setmetatable({},{__mode=(_xedccb753e9c6p[10])}));local function 
r(s,t)local u=q[s];if not u then u={};q[s]=u; end local v=u[t];if not v then v={};for
w,x in ipairs(s:GetDescendants())do if x.Name==t and x:IsA((_xedccb753e9c6p[11]))then table
.insert(v,x);end end u[t]=v; end return v; end function g.flags()return(if g.light
then 1 else 0)+(if g.laser then 2 else 0);end function g.start(s)c.Began:Connect(
function(t)local u=d.current; if not u or not u.stats then return; end if t==
(_xedccb753e9c6p[12])and u.stats.Light then g.light=not g.light; f.play2D({Id=321717411,Volume=
0.4,Pitch=1.3},{group=f.groups.Own});elseif t==(_xedccb753e9c6p[6])and u.stats.Laser then g.
laser=not g.laser; f.play2D({Id=321717411,Volume=0.4,Pitch=1.5},{group=f.groups.
Own});elseif t==(_xedccb753e9c6p[13])and(u.stats.Light or u.stats.Laser)then local v={0};if
u.stats.Light then table.insert(v,1);end if u.stats.Laser then table.insert(v,2);
end if u.stats.Light and u.stats.Laser then table.insert(v,3);end local w=table.
find(v,g.flags())or 1; local x=v[w%#v+1];g.light,g.laser=bit32.band(x,1)~=0,bit32.
band(x,2)~=0; f.play2D({Id=321717411,Volume=0.4,Pitch=1.4},{group=f.groups.Own});
end end);b:BindToRenderStep((_xedccb753e9c6p[14]),Enum.RenderPriority.Camera.Value+3,
function()local t=d.current; local u=k; if t and t.vm and t.vm.model.Parent then
for v,w in ipairs(r(t.vm.model,(_xedccb753e9c6p[15])))do p(w,g.light and t.stats.Light);
end local v=r(t.vm.model,(_xedccb753e9c6p[16]))[1];if v and g.laser and t.stats.Laser then
local w,x=t.vm:barrel();o(u,CFrame.lookAt(v.Position,v.Position+x),{workspace.
CurrentCamera,i.Character,k});else n(u);end else n(u);end for v,w in pairs(l)do if
v~=u and not v.Parent then w.part:Destroy();w.dot:Destroy();l[v]=nil; end end for v
,w in pairs(e.rigs)do local x=(w).visual; if x and v~=i.Character then local y=a:
GetPlayerFromCharacter(v);local z=y and e.poses[y];local A=(z and(z).flags)or(v:
GetAttribute((_xedccb753e9c6p[14]))or 0);for B,C in ipairs(r(x.model,(_xedccb753e9c6p[15])))do p(C,
bit32.band(A,1)~=0);end local B=r(x.model,(_xedccb753e9c6p[16]))[1];if B and bit32.band(A,2
)~=0 then o(x.model,CFrame.lookAt(B.Position,B.Position+x.handle.CFrame.
LookVector),{v,x.model,k});else n(x.model);end end end end);local t=nil; d.Changed:
Connect(function(u)if u==(_xedccb753e9c6p[17])then if t then h[t]=g.flags();end local v=d.
current; t=if v then v.slot else nil; local w=(v and h[v.slot])or 0; local x=v and
v.stats; g.light=bit32.band(w,1)~=0 and x~=nil and x.Light==true; g.laser=bit32.
band(w,2)~=0 and x~=nil and x.Laser==true; end end);end return g;