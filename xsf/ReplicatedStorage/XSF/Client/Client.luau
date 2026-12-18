-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="acbb11827a96"
local _xf1328b5ac0cbp={"\161\157\144\136\148\131\130","\163\132\159\162\148\131\135\152\146\148","\164\130\148\131\184\159\129\132\133\162\148\131\135\152\146\148","\162\146\131\152\129\133\178\158\159\133\148\137\133","\169\162\183","\209\141\209","","\185\132\156\144\159\158\152\149","\182\144\156\148\129\144\149","\164\129\129\148\131\165\158\131\130\158","\165\158\131\130\158","\162\132\131\151\144\146\148\182\132\152","\179\152\157\157\147\158\144\131\149\182\132\152","\169\162\183\174\182\132\159","\179\144\130\148\161\144\131\133","\181\148\146\144\157","\176\146\146\148\130\130\158\131\136","\189\148\150","\183\158\158\133","\189\158\134\148\131\165\158\131\130\158","\185\132\156\144\159\158\152\149\163\158\158\133\161\144\131\133","\183\152\131\148","\176\152\156","\169\162\183\174\189\158\146\144\157","\162\129\131\152\159\133","\162\133\144\159\149","\131\148\157\158\144\149","\169\162\183\174\181\131\144\150\150\152\159\150","\159\132\156\147\148\131","\170\169\162\183\172\209\130\129\148\148\149\209\156\158\149\152\151\152\148\131\209\148\131\131\158\131\203\209","\190\151\151","\162\153\158\134\179\158\149\136","\161\131\158\159\148","\179\158\149\136","\161\157\144\136\148\131\162\146\131\152\129\133\130","\170\169\162\183\172\209","\133\153\148\209\151\152\131\130\133\209\129\148\131\130\158\159\209\135\152\148\134","\151\131\144\156\148\203\209","\161\157\144\136\148\131\182\132\152","\169\162\183\174\185\158\133\147\144\131","\169\162\183\174\189\148\159\130","\165\153\152\131\149\161\148\131\130\158\159","\219","\182\131\144\129\153\152\146\130","\161\152\159\150\130","\166\153\148\148\157","\162\133\144\159\146\148","\163\148\156\158\133\148","\183\158\158\133\130\133\148\129\130","\180\156\129\133\136\185\144\159\149\130","\185\164\181","\162\133\131\148\130\130\183\169","\165\158\132\146\153","\164\129\149\144\133\148\191\158\133\152\146\148","\176\159\159\158\132\159\146\148","\181\158\134\159\148\149","\181\148\144\133\153","\182\131\148\159\144\149\148\130","\167\152\130\152\158\159","\167\144\132\157\133","\182\148\144\131","\184\159\135\148\159\133\158\131\136","\178\132\130\133\158\156\152\139\148","\162\148\133\133\152\159\150\130\188\148\159\132","\181\148\135\165\158\158\157\130","\181\148\147\132\150","\162\148\157\151\165\148\130\133","\133\144\147\157\148","\209\151\144\152\157\148\149\209\133\158\209\130\133\144\131\133\203\209","\130\133\144\131\133\209","\203\209","\170\169\162\183\172\209\146\158\132\157\149\209\159\158\133\209\157\158\144\149\209","\157\158\144\149\209","\150\148\133"};for i,s in ipairs(_xf1328b5ac0cbp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),241))end;_xf1328b5ac0cbp[i]=table.concat(t)end;local a=game:GetService((_xf1328b5ac0cbp[1]));local b=game:GetService((_xf1328b5ac0cbp[2]));local c=
game:GetService((_xf1328b5ac0cbp[3]));local d=script.Parent.Parent; local e=require(
d.Shared.Config);local f=require(d.Shared.Net);local g=require(d.Shared.Support);
local h=require(script.Parent.Input);local i=require(script.Parent.
CameraController);local j=require(script.Parent.WeaponController);local k=require(
script.Parent.Settings);local l=a.LocalPlayer; local m={};m.character=nil; m.
humanoid=nil; m.root=nil; m.alive=false; m.modules={};m.hooks={};m.speedMods={};m.
moveState=nil; m.log={};m.frameMs=0; m.showSelf=false; m.thirdPerson=false; game:
GetService((_xf1328b5ac0cbp[4])).Error:Connect(function(n,o,p)if p and p:
IsDescendantOf(d)or(o and o:find((_xf1328b5ac0cbp[5])))then if#m.log<60 then table.insert(m.log
,n..(_xf1328b5ac0cbp[6])..(o or(_xf1328b5ac0cbp[7])));end end end);local n={};local o=0; local p={};local function q(r
)if r:IsA((_xf1328b5ac0cbp[8]))then p[r]=true; r.AncestryChanged:Connect(function(s,t)if
not t then p[r]=nil; end end);end end local r=RaycastParams.new();r.FilterType=Enum
.RaycastFilterType.Exclude; local function s(t,u)local v=e.Game.AimAssist; i.
onTarget=false; i.assistPoint=nil; if not v or not v.Enabled or h.Mode~=(_xf1328b5ac0cbp[9])
or not j.current then return; end o-=t; if o<=0 then o=1; table.clear(n);for w in
pairs(p)do if w.Parent and w.Parent~=u and w.Health>0 then local x=a:
GetPlayerFromCharacter(w.Parent);if not(x and x.Team and x.Team==l.Team and not l
.Neutral)then table.insert(n,w.Parent);end end end end local w,x=j.current.vm:
barrel();local y=math.cos(math.rad(v.Angle));for z,A in ipairs(n)do local B=(A:
FindFirstChild((_xf1328b5ac0cbp[10]))or A:FindFirstChild((_xf1328b5ac0cbp[11])));if B and A.Parent then
local C=B.Position-w; local D=C.Magnitude; if D<v.Range and D>1 and x:Dot(C/D)>y
then r.FilterDescendantsInstances={u,A,workspace.CurrentCamera};if not workspace:
Raycast(w,C,r)then i.onTarget=true; i.assistPoint=B.Position; return; end end end
end end local t=0; local u=0; local v=0; local w=RaycastParams.new();w.FilterType=
Enum.RaycastFilterType.Exclude; local x={};local y={};local z={};local A=true; local
B=nil; local C=nil; local function D(E,F,G)if E~=B then B=E; A=true; E.
DescendantAdded:Connect(function()A=true; end);E.DescendantRemoving:Connect(
function()A=true; end);end if A then A=false; table.clear(x);table.clear(y);table.
clear(z);for H,I in ipairs(E:GetDescendants())do if(I:IsA((_xf1328b5ac0cbp[12]))or I:IsA(
(_xf1328b5ac0cbp[13])))and I:FindFirstAncestor((_xf1328b5ac0cbp[14]))then I.Enabled=false; elseif(I:
IsA((_xf1328b5ac0cbp[15]))or I:IsA((_xf1328b5ac0cbp[16])))and I:FindFirstAncestor((_xf1328b5ac0cbp[14]))then table.
insert(z,I);elseif(I:IsA((_xf1328b5ac0cbp[15]))or I:IsA((_xf1328b5ac0cbp[16])))then local J=I.Name; table.
insert(x,I);local K=if I:IsA((_xf1328b5ac0cbp[15]))then I else I.Parent; local L=I:
FindFirstAncestorOfClass((_xf1328b5ac0cbp[17]))~=nil; local M=if K and K:IsA((_xf1328b5ac0cbp[15]))
then K.Name else(_xf1328b5ac0cbp[7]);local N=if L then 0 elseif M:find((_xf1328b5ac0cbp[18]))~=nil or M:find((_xf1328b5ac0cbp[19])
)~=nil then 1 elseif M==(_xf1328b5ac0cbp[10])or M==(_xf1328b5ac0cbp[11])or M==(_xf1328b5ac0cbp[20])then 2 else 0;
table.insert(y,N);end end end local H=m.showSelf or m.thirdPerson; for I,J in
ipairs(z)do(J).LocalTransparencyModifier=1; end for I,J in ipairs(x)do local K=y[
I];(J).LocalTransparencyModifier=if H or(F and K==1)or(G and K==2)then 0 else 1;
end end local function E(F)m.character=F; local G=(F:WaitForChild((_xf1328b5ac0cbp[8]),10));
local H=(F:WaitForChild((_xf1328b5ac0cbp[21]),10));if not G or not H then return; end
m.humanoid,m.root=G,H; m.alive=true; m.bodyGone=false; j.holstered=false; G.
AutoRotate=false; G.WalkSpeed=e.Game.Movement.WalkSpeed; i.reset();i.setFromCFrame(
H.CFrame);i.eye=H.Position+Vector3.new(0,1.5,0);i.enabled=true; robloxCam=false; j.
blocked=false; task.defer(m.remountGun);G.StateChanged:Connect(function(I,J)if J==
Enum.HumanoidStateType.Landed then local K=math.abs(v);if K>20 then i.landed(K);if
j.current then j.current.motion:landed(K);end local L=require(script.Parent.Audio
);L.play2D({Id=9114523345,Volume=math.clamp(K/60,0.25,0.8),Pitch=0.78},{});L.
play2D({Id=9114564664,Volume=math.clamp(K/90,0.1,0.4),Pitch=1.1},{});end end end);
G.Died:Connect(function()m.alive=false; j.unequip();if m.modules.Death then m.
modules.Death.begin(F);end end);end m.always={};function m.remountGun()local F=m.
character; if j.current and j.slot>0 and F and F.Parent and not F:FindFirstChild(
(_xf1328b5ac0cbp[14]))then pcall(function()f.Equip:FireServer(j.slot);end);end end function m.
addHook(F,G)if G then table.insert(m.always,F);else table.insert(m.hooks,F);end
end local F=false; local function G(H)local I=os.clock();for J,K in ipairs(m.
always)do K(H);end local J,K,L=m.character,m.humanoid,m.root; if not(J and K and L
and m.alive and J.Parent)then return; end local M=workspace.CurrentCamera; local N
=e.Game.Camera.RobloxCameraWhenUnarmed==true and j.current==nil; if N~=F then F=N;
if N then i.enabled=false; M.CameraType=Enum.CameraType.Custom; M.CameraSubject=K;
K.AutoRotate=true; c.MouseBehavior=Enum.MouseBehavior.Default; c.MouseIconEnabled=
true; D(J,true,true);else i.setFromCFrame(M.CFrame);i.enabled=true; K.AutoRotate=
false; end end if F then elseif h.cursorFree()then c.MouseBehavior=Enum.
MouseBehavior.Default; c.MouseIconEnabled=true; if h.isDown((_xf1328b5ac0cbp[22]))then h.release(
(_xf1328b5ac0cbp[22]));end if h.isDown((_xf1328b5ac0cbp[23]))then h.release((_xf1328b5ac0cbp[23]));end elseif not h.isBlocked()
then c.MouseBehavior=Enum.MouseBehavior.LockCenter; c.MouseIconEnabled=false; end
local O=CFrame.fromEulerAnglesYXZ(0,i.yaw,0);local P=L.AssemblyLinearVelocity;
local Q=O:VectorToObjectSpace(P);local R=Vector3.new(Q.X,Q.Y,-Q.Z);v=P.Y; local S=K
.FloorMaterial~=Enum.Material.Air; local T=e.Game.Movement.WalkSpeed; local U=
Vector2.new(P.X,P.Z).Magnitude; u+=(math.clamp(if S then U/T else 0,0,2)-u)*(1-
math.exp(-8*H));if S then t+=H*math.clamp(U/6.5,0,3.4)*math.pi; end i.moveLocal=R;
i.bobPhase=t; i.bobAmount=u; local V=m.modules.Stance; if V then V.update(H,R,S);end
s(H,J);if not F then i.update(H,L,K);end m.thirdPerson=F or i.third>0.3; if not F
and not K.Sit and not K.PlatformStand then L.CFrame=CFrame.new(L.Position)*
CFrame.fromEulerAnglesYXZ(0,i.yaw,0);end local W=if F then M.CFrame else i.viewCF;
w.FilterDescendantsInstances={J,M,(workspace:FindFirstChild((_xf1328b5ac0cbp[24])))};local
X=2.6; local Y=workspace:Raycast(W.Position,W.LookVector*X,w);local Z=if Y then
math.clamp(X-(Y.Position-W.Position).Magnitude,0,1.4)else 0; local _=(m).modules
and(m).modules.Vault; if _ and _.busy then Z=0; end local aa=if V then V.fatigue
else 0; local ab=j.update(H,{view=W,vel=R,grounded=S,walkSpeed=T,fatigue=aa,
sprintHeld=(h.isDown((_xf1328b5ac0cbp[25]))or(V and V.sprintLatched))and not(V and(V.
exhausted or V.sliding)),push=Z,stance=V and V.state or(_xf1328b5ac0cbp[26]),sliding=V and V.
sliding==true});local ac=e.Game.Movement; local ad=ac.WalkSpeed; if j.sprint>0.5 or
j.sprintRun then ad=ac.SprintSpeed; elseif j.aim>0.5 then ad=ac.AimSpeed; elseif
ab and ab.busy==(_xf1328b5ac0cbp[27])then ad=ac.ReloadSpeed; end if V then ad=V.speed(ad);end
if K:GetAttribute((_xf1328b5ac0cbp[28]))then ad=math.min(ad,(e.Game.Downed or{}).
DragSpeed or 6);end if#m.speedMods>0 and m.moveState then local ae=m.moveState();
for af,ag in ipairs(m.speedMods)do local ah,ai=pcall(ag,ad,ae);if ah and type(ai)
==(_xf1328b5ac0cbp[29])and ai==ai then ad=math.max(ai,0);elseif not ah then warn(
(_xf1328b5ac0cbp[30])..tostring(ai));end end end K.WalkSpeed=ad; local ae
=e.Game.Camera.FirstPersonBody; local af=ae~=(_xf1328b5ac0cbp[31])and ae~=false and k.get(
(_xf1328b5ac0cbp[32]))~=false and V~=nil and V.state~=(_xf1328b5ac0cbp[33]);if not F then D(J,af,af and(ae
==(_xf1328b5ac0cbp[34])or ae==true));end local ag=ab and ab.vm; local ah=m.showSelf or m.
thirdPerson; if ah and ag and C~=ag then C=ag; ag:setVisible(false);elseif not ah
and C then if C==ag then ag:setVisible(true);end C=nil; end local ai={vel=R,
grounded=S,weapon=ab,view=W,root=L,humanoid=K};for aj,ak in ipairs(m.hooks)do ak(
H,ai);end m.frameMs=m.frameMs*0.95+(os.clock()-I)*1000*0.05; end function m.start(
)g.watch({d,(l:FindFirstChildOfClass((_xf1328b5ac0cbp[35])))});local aa=(_xf1328b5ac0cbp[7]);b:
BindToRenderStep((_xf1328b5ac0cbp[5]),Enum.RenderPriority.Camera.Value+1,function(ab)local ac,
ad=xpcall(G,debug.traceback,ab);if not ac and ad~=aa then aa=ad; warn((_xf1328b5ac0cbp[36])..
tostring(ad));g.report((_xf1328b5ac0cbp[37]),ad);if#m.log<60 then table.insert(m
.log,(_xf1328b5ac0cbp[38])..tostring(ad));end end end);l.CharacterAdded:Connect(E);if l.
Character then task.spawn(E,l.Character);end l.CharacterRemoving:Connect(function
(ab)if m.character~=ab then return; end m.alive=false; m.bodyGone=true; j.unequip();
end);local ab=l:WaitForChild((_xf1328b5ac0cbp[39]));m.addHook(function()local ac=m.character;
if not m.bodyGone and ac and not ac.Parent then m.alive=false; m.bodyGone=true; j.
unequip();end local ad=m.bodyGone==true; local ae=(ab:FindFirstChild((_xf1328b5ac0cbp[40]))
);if ae then local af=not ad and not m.hudHidden; if ae.Enabled~=af then ae.
Enabled=af; end end local af=(ab:FindFirstChild((_xf1328b5ac0cbp[41])));if af and af.Enabled
==ad then af.Enabled=not ad; end end,true);for ac,ad in ipairs(workspace:
GetDescendants())do q(ad);end workspace.DescendantAdded:Connect(q);i.thirdWanted=k
.get((_xf1328b5ac0cbp[42]))==true; h.Began:Connect(function(ac)if ac==(_xf1328b5ac0cbp[42])and i.
thirdAllowed()and not i.thirdForced()then i.thirdWanted=not i.thirdWanted; k.set(
(_xf1328b5ac0cbp[42]),i.thirdWanted);end end);k.Changed:Connect(function(ac,ad)if ac==
(_xf1328b5ac0cbp[42])then i.thirdWanted=ad==true; elseif ac==(_xf1328b5ac0cbp[43])then i.thirdWanted=k.get(
(_xf1328b5ac0cbp[42]))==true; end end);f.Inventory.OnClientEvent:Connect(function(ac,ad,ae
)j.setInventory(ac,ad,ae);if#ac>0 and(j.slot==0 or not j.current)and not j.
externalSlots and not j.holstered then j.equip(1);else m.remountGun();end end);f.
Ammo.OnClientEvent:Connect(function(ac,ad,ae,af)j.serverAmmo(ac,ad,ae,af);end);for
ac,ad in ipairs({(_xf1328b5ac0cbp[44]),(_xf1328b5ac0cbp[45]),(_xf1328b5ac0cbp[46]),(_xf1328b5ac0cbp[47]),(_xf1328b5ac0cbp[42]),(_xf1328b5ac0cbp[48]),
(_xf1328b5ac0cbp[49]),(_xf1328b5ac0cbp[50]),(_xf1328b5ac0cbp[51]),(_xf1328b5ac0cbp[52]),(_xf1328b5ac0cbp[53]),(_xf1328b5ac0cbp[54]),(_xf1328b5ac0cbp[55]),
(_xf1328b5ac0cbp[56]),(_xf1328b5ac0cbp[57]),(_xf1328b5ac0cbp[58]),(_xf1328b5ac0cbp[59]),(_xf1328b5ac0cbp[60]),(_xf1328b5ac0cbp[61]),(_xf1328b5ac0cbp[62]),(_xf1328b5ac0cbp[63]),
(_xf1328b5ac0cbp[64]),(_xf1328b5ac0cbp[65]),(_xf1328b5ac0cbp[66]),(_xf1328b5ac0cbp[67])})do local ae=script.Parent:
FindFirstChild(ad);if ae then local af,ag=pcall(require,ae);if af and type(ag)==
(_xf1328b5ac0cbp[68])then m.modules[ad]=ag; if ag.start then local ah,ai=pcall(ag.start,m);if
not ah then warn((_xf1328b5ac0cbp[36])..ad..(_xf1328b5ac0cbp[69])..tostring(ai));g.report(ad,ai
);table.insert(m.log,(_xf1328b5ac0cbp[70])..ad..(_xf1328b5ac0cbp[71])..tostring(ai));end end else warn(
(_xf1328b5ac0cbp[72])..ad..(_xf1328b5ac0cbp[71])..tostring(ag));g.report(ad,ag);table.insert(m.
log,(_xf1328b5ac0cbp[73])..ad..(_xf1328b5ac0cbp[71])..tostring(ag));end end end local ac,ad=pcall(function()
return f.Settings:InvokeServer((_xf1328b5ac0cbp[74]));end);if ac then k.load(ad);end m.started=true;
for ae,af in ipairs(m.onReady)do task.spawn(af);end table.clear(m.onReady);end m.
onReady={};return m;