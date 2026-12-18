-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="92167fc57e26"
local _x31d5b49cc957p={"\097\093\080\072\084\067\066","\105\098\119\110\125\094\082\080\093","\105\098\119\110\112\068\085\088\094","\105\098\119\110\101\089\067\094\070\095","\124\084\093\084\084","\118\067\084\095\080\085\084","\118\068\095","\098\094\068\095\085","\082\080\093\093","\097\093\080\072","\025\106\111\020\031\108\026\024\021","","\066\084\069","\082\093\094\095\084","\124\080\086\021","\115\080\066\084\097\080\067\069","\087\073","\114\089\080\092\083\084\067","\066\089\084\093\093","\084\091\084\082\069","\124\080\086","\067\084\086\067\088\065","\082\080\067\067\072","\066\084\080\069","\089\080\095\085\066","\082\094\071\084\067","\067\088\085\084","\098\065\067\088\095\069\112\095\088\092","\125\094\070\099\084\080\085\072","\120\085\093\084\112\095\088\092","\067\084\093\094\080\085","\082\089\084\082\090","\065\068\092\065","\082\093\084\080\067","\112\066\066\084\069\066","\118\068\095\124\094\085\084\093\066","\118\067\084\095\080\085\084\124\094\085\084\093\066","\114\094\095\069\084\095\069\097\067\094\071\088\085\084\067","\088\095\071\084\095\069\094\067\072","\084\064\068\088\065","\082\094\094\090","\069\089\067\094\070","\089\094\093\066\069\084\067","\069\080\083\093\084","\125\084\069\089\080\093","\101\080\082\069\088\082\080\093","\096\068\088\082\090","\095\068\092\083\084\067","\098\093\088\085\084","\115\094\093\069","\101\067\088\086\086\084\067","\121\080\092\092\084\067","\114\094\071\084\067","\116\064\068\088\065\112\095\088\092","\117\067\080\070","\075\094\094\092","\100\066\084\067\120\095\065\068\069\098\084\067\071\088\082\084","\098\084\092\088","\077","\097\068\092\065","\106\105\098\119\108\017","\017\066\089\094\069\017\084\087\087\084\082\069\066\011\017","\118\080\092\084\065\080\085","\121\080\065\069\088\082\098\084\067\071\088\082\084","\087\088\067\084","\091\080\092","\084\092\065\069\072","\097\068\092\065\112\095\088\092","\114\093\088\082\090","\115\068\067\066\069","\101\080\082\069\088\082\080\093\099\084\093\094\080\085\112\095\088\092","\099\084\093\094\080\085\112\095\088\092","\123\080\092\092\084\085\112\095\088\092","\066\069\080\067\069","\085\094\095\084","\080\092\092\094","\120\095\066\065\084\082\069\112\095\088\092","\088\095\066\065\084\082\069","\124\080\086\114\089\084\082\090","\112\068\069\094","\092\094\085\084","\112\088\092\101\094\086\086\093\084","\097\088\066\069\094\093","\105\098\119\110\097\088\095","\103\084\082\069\094\067\002","\099\084\071\094\093\071\084\067","\115\068\069\069\094\095","\117\097\080\085","\097\067\094\073\088\092\088\069\072\097\067\094\092\065\069","\105\098\119\110\097\088\082\090\068\065","\105\098\119\110\097\088\082\090\068\065\066","\097\067\094\073\088\092\088\069\072\097\067\094\092\065\069\098\084\067\071\088\082\084","\120\095\066\065\084\082\069","\119\088\067\084","\112\088\092","\099\084\093\094\080\085","\119\088\067\084\124\094\085\084","\114\089\084\082\090\124\080\086","\117\067\094\065","\096\068\088\082\090\125\084\069\089\080\093","\096\068\088\082\090\101\080\082\069\088\082\080\093","\121\094\093\066\069\084\067","\107\094\094\092\120\095","\107\094\094\092\126\068\069","\107\084\067\094\100\065","\107\084\067\094\117\094\070\095","\075\084\067\094","\127\084\073\069\102\084\080\065\094\095","\097\067\084\071\102\084\080\065\094\095","\111\098\093\094\069\025\020\085\026\024\021"};for i,s in ipairs(_x31d5b49cc957p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),49))end;_x31d5b49cc957p[i]=table.concat(t)end;local a=game:GetService((_x31d5b49cc957p[1]));local b=script.Parent.Parent; local c=b.Shared;
local d=require(c.Config);local e=require(c.Spring);local f=require(c.Signal);local
g=require(c.Ballistics);local h=require(c.Net);local i=require(script.Parent.Input
);local j=require(script.Parent.CameraController);local k=require(script.Parent.
Viewmodel);local l=require(script.Parent.Motion);local m=require(script.Parent.
Recoil);local n=require(script.Parent.Effects);local o=require(script.Parent.Audio
);local p=require(script.Parent.Settings);local q=require(c.Attachments);local r=a.
LocalPlayer; local s={};s.Changed=f.new();s.Fired=f.new();s.Equipped=f.new();s.
ReloadStarted=f.new();s.Reloaded=f.new();s.ArmsBuilt=f.new();s.inventory={};s.ammo={
};j.weaponController=s; s.atts={};s.slot=0; s.current=nil; s.aim=0; s.sprint=0; s.
lowered=false; s.blocked=false; s.hotbar=nil; s.hotbarOrder=nil; local t=e.new(3,1,0
);local u=e.new(3.2,1,0);local v=e.new(3.2,0.78,Vector3.zero);local w=e.new(3.2,
0.85,Vector3.zero);local x={Vector3.new(-6,50,8),Vector3.new(-0.3,0.18,-0.45)};
local y={Vector3.new(-26,14,28),Vector3.new(0.22,-0.16,-0.12)};local z={Vector3.
new(-28,10,10),Vector3.new(-0.02,0.24,0.04)};local A={Vector3.new(10,-24,-34),
Vector3.new(-0.14,0.22,-0.4)};local B=2.9; local C=Vector3.new; local D={{Rot=C(-4,
16,6),Pos=C(-0.06,0.05,-0.08),Hold=0.45},{Rot=C(-7,50,10),Pos=C(-0.28,0.16,-0.42
),Hold=1.05},{Rot=C(-15,57,-2),Pos=C(-0.31,0.2,-0.45),Hold=0.75},{Rot=C(3,18,-26
),Pos=C(-0.2,0.19,-0.37),Hold=0.5},{Rot=C(10,-24,-36),Pos=C(-0.14,0.22,-0.4),
Hold=1.05},{Rot=C(-16,-10,-16),Pos=C(-0.1,0.1,-0.32),Hold=0.8},{Rot=C(8,8,18),
Pos=C(-0.05,0,-0.14),Hold=0.65},{Rot=C(0,0,0),Pos=C(0,0,0),Hold=0.45}};local E={{
Rot=C(-6,22,8),Pos=C(-0.04,0.06,-0.06),Hold=0.4},{Rot=C(-10,62,12),Pos=C(-0.18,
0.14,-0.22),Hold=1},{Rot=C(-22,64,0),Pos=C(-0.2,0.18,-0.24),Hold=0.7},{Rot=C(4,
10,-40),Pos=C(-0.12,0.16,-0.2),Hold=0.45},{Rot=C(12,-36,-58),Pos=C(-0.08,0.2,-
0.24),Hold=1},{Rot=C(-20,-6,-12),Pos=C(-0.06,0.08,-0.18),Hold=0.7},{Rot=C(0,0,0)
,Pos=C(0,0,0),Hold=0.45}};local F={};local G=RaycastParams.new();G.FilterType=Enum.
RaycastFilterType.Exclude; local H=false; local I=0; local J=false; local function K
()local L={workspace.CurrentCamera};local M=r.Character; if M then table.insert(L,
M);end for N,O in ipairs({(_x31d5b49cc957p[2]),(_x31d5b49cc957p[3]),(_x31d5b49cc957p[4])})do local P=
workspace:FindFirstChild(O);if P then table.insert(L,P);end end return L; end local 
function L(M)return M.Kind or(if M.Class==(_x31d5b49cc957p[5])then(_x31d5b49cc957p[5])elseif M.Class==
(_x31d5b49cc957p[6])then(_x31d5b49cc957p[6])else(_x31d5b49cc957p[7]));end local function M(N)local O=N.cfg.Ammo; return
O.Magazine+(if O.Chamber and N.mag>0 then 1 else 0);end local function N(O,P,Q)
local R=O.cfg.Sounds[P];if R then o.play2D(R,{group=o.groups.Own});elseif Q and Q:
IsA((_x31d5b49cc957p[8]))then Q:Play();end end local function O(P,Q,R)if Q.k==(_x31d5b49cc957p[9])and Q.m==
(_x31d5b49cc957p[10])then local S=string.match(Q.p,(_x31d5b49cc957p[11]))or(_x31d5b49cc957p[12]);local T=R(Q.p);if P.kind==
(_x31d5b49cc957p[5])and not P.cfg.Sounds[S]and T and T:IsA((_x31d5b49cc957p[8]))then o.play2D({Id=T.
SoundId,Volume=0.3*(1-0.5*o.indoor()),Pitch=1.05,Cut=0.6},{group=o.groups.Own,
low=-8,high=-3});return; end N(P,S,T);elseif Q.k==(_x31d5b49cc957p[13])then local S=R(Q.p);if S then
pcall(function()(S)[Q.prop]=Q.v; end);end elseif Q.k==(_x31d5b49cc957p[14])and string.match(Q.p,
(_x31d5b49cc957p[15]))then local S=R(Q.p);if S and S:IsA((_x31d5b49cc957p[16]))and not P.stowMag then local
T={};for U,V in ipairs(P.vm.companions or{})do if V.leader==S then table.insert(T
,V.part);end end n.dropMag(S,T);end elseif Q.k==(_x31d5b49cc957p[17])then local S=((if fxMuzzle and
fxMuzzle.Parent then fxMuzzle.Parent else P.vm.handle):FindFirstChild((_x31d5b49cc957p[18]))
);if Q.m==(_x31d5b49cc957p[19])and S and P.rackOnly then elseif Q.m==(_x31d5b49cc957p[19])and S then n.shell(
S.WorldCFrame,P.cfg.ShellColor,P.cfg.ShellSize);elseif Q.m==(_x31d5b49cc957p[20])then local T=(
P.vm.model:FindFirstChild((_x31d5b49cc957p[21])));if T then n.casings(T.CFrame,Q.n or 6,P.cfg.
ShellColor,P.cfg.ShellSize);end elseif Q.m==(_x31d5b49cc957p[22])then local T=P.vm and(P.vm).
arms; if T then T.regripTarget=tonumber(Q.v)or 1; T.regripUntil=os.clock()+(
tonumber(Q.d)or 0.3);end elseif Q.m==(_x31d5b49cc957p[23])then P.vm.carryOffset=Q.v; elseif Q.m
==(_x31d5b49cc957p[24])then P.vm.carryOffset=nil; elseif Q.m==(_x31d5b49cc957p[25])then P.inspectHands=Q.v==
true; elseif Q.m==(_x31d5b49cc957p[26])then P.coverOpen=Q.v==true; elseif Q.m==(_x31d5b49cc957p[27])then P.vm:
setRide(Q.v==true);end end end local function P(Q)if not Q or Q.busy then return;
end local R=Q.inspectT~=nil and Q.inspectClip==true; Q.vm.handsBusy=R and Q.
inspectHands~=false; Q.vm.noMag=R; if R then return; end local S=s.sprint>0.5 and Q
.kind~=(_x31d5b49cc957p[7]);local T=if S then(_x31d5b49cc957p[28])elseif s.lowered then(_x31d5b49cc957p[29])else
(_x31d5b49cc957p[30]);if Q.basePose~=T then Q.basePose=T; Q.vm.pose:play(T);end end local 
function Q(R,S,T,U,V)R.busy=S; R.vm.carryOffset=nil; local W=T and R.vm.pose.anims
.Clips[T];R.vm.handsBusy=S==(_x31d5b49cc957p[31])or S==(_x31d5b49cc957p[32])or(S==(_x31d5b49cc957p[33])and not(W and W.
ownsAction));R.vm.noMag=S==(_x31d5b49cc957p[34])or(W~=nil and W.noMag==true);R.vm.magCheck=S==
(_x31d5b49cc957p[32]);R.basePose=nil; if T and R.vm.pose:has(T)then R.vm.pose:play(T,U,function(
)if R~=s.current then return; end R.busy=nil; if V then V();end P(R);end);else task.
delay(0.3/(U or 1),function()if R~=s.current then return; end R.busy=nil; if V
then V();end P(R);end);end end local R={};local function S(T)local U=script.Parent.
Parent:FindFirstChild((_x31d5b49cc957p[35]));if not U then return; end local V={};for W,X in
ipairs(T)do if W>16 then break; end if not R[X]then R[X]=true; local Y,Z=U:
FindFirstChild((_x31d5b49cc957p[36])),U:FindFirstChild((_x31d5b49cc957p[37]));local _=(Y and Y:
FindFirstChild(X))or(Z and Z:FindFirstChild(X));if _ then table.insert(V,_);end
end end if#V==0 then return; end task.spawn(function()pcall(function()game:
GetService((_x31d5b49cc957p[38])):PreloadAsync(V);end);end);end function s.setInventory
(T,U,V)s.inventory=T; S(T);table.clear(s.ammo);local W=s.atts; s.atts={};for X=1,#T
do s.atts[X]=q.decode(V and V[X]);end for X,Y in ipairs(T)do local Z=d.weapon(Y);s
.ammo[X]=(U and U[X])or{mag=Z.Ammo.Magazine,reserve=Z.Ammo.Reserve};end local X=s
.current; if X and T[X.slot]==X.name and q.encode(W[X.slot])~=q.encode(s.atts[X.
slot])then local Y=X.slot; s.unequip();s.equip(Y);X=nil; end if X and T[X.slot]~=X.
name then local Y=table.find(T,X.name);if Y then X.slot=Y; s.slot=Y; else s.
unequip();end end s.Changed:Fire((_x31d5b49cc957p[39]));end function s.unequip()local T=s.
current; if not T then return; end s.current=nil; s.sprintRun=false; T.vm:destroy();s
.slot=0; t:set(0);s.aim=0; j.targetFov=nil; s.Changed:Fire((_x31d5b49cc957p[40]));end s.holstered=
false; s.lastSlot=0; function s.holster()local T=s.current; if T and(T.busy==(_x31d5b49cc957p[41])
or T.busy==(_x31d5b49cc957p[42]))then return false; end if T then s.lastSlot=T.slot; end s.
unequip();s.holstered=true; pcall(function()h.Equip:FireServer(0);end);s.Changed:
Fire((_x31d5b49cc957p[43]));return true; end local T={};local U=false; local V={Frag=true,C4=
true,Claymore=true};local function W(X)local Y,Z=pcall(d.weapon,X);if not Y or Z.
Class~=(_x31d5b49cc957p[6])or type(Z.Grenade)~=(_x31d5b49cc957p[44])then return nil; end if Z.Grenade.
Quick==(_x31d5b49cc957p[45])or Z.Grenade.Quick==(_x31d5b49cc957p[46])then return Z.Grenade.Quick; end
return if V[Z.Grenade.Type]then(_x31d5b49cc957p[45])else(_x31d5b49cc957p[46]);end function s.quickThrow(X
,Y)local Z=(_x31d5b49cc957p[47])..X; T[Z]=Y; if not Y or U or s.blocked or s.externalSlots then
return; end local _=s.current; if _ and(_.busy==(_x31d5b49cc957p[41])or _.busy==(_x31d5b49cc957p[42]))then
return; end local aa=nil; for ab,ac in ipairs(s.inventory)do local ad=s.ammo[ab];if
W(ac)==X and(not ad or ad.mag>0 or ad.reserve>0)then aa=ab; break; end end if not
aa then return; end local ab=if _ then _.slot else 0; U=true; task.spawn(function()
if not(_ and _.slot==aa)then s.equip(aa);end local ac=os.clock();local ad=s.
current; while os.clock()-ac<2.5 do ad=s.current; if ad and ad.slot==aa and not ad
.busy then break; end task.wait();end if not(ad and ad.slot==aa and not ad.busy)
then U=false; return; end s.triggerDown();while T[Z]and s.current==ad and os.clock(
)-ac<12 do task.wait();end if s.current==ad then s.triggerUp();end local ae=os.
clock();while s.current==ad and ad.busy and os.clock()-ae<3 do task.wait();end U=
false; if ab==aa then return; end if ab>0 and s.inventory[ab]then if s.slot~=ab
then s.equip(ab);end elseif ab==0 then s.holster();end end);end local aa=0; function
s.equip(ab)if s.blocked then return; end local ac=s.inventory[ab];if not ac then
return; end if s.slot==ab and s.current then return; end s.holstered=false; s.
unequip();aa+=1; local ad=aa; local ae=d.weapon(ac);local X={slot=ab,name=ac,cfg=ae,
kind=L(ae)};local Y=s.atts[ab]or ae.Attachments or{};X.atts=Y; X.stats=q.stats(Y);X.
recoilMods={Vertical=X.stats.Vertical,Horizontal=X.stats.Horizontal,Kick=X.stats
.Kick};X.suppressed=X.stats.Suppressed; X.aimFov=X.stats.AimFov; local Z=X.stats.
Zoom or(type(ae.Handling.Zoom)==(_x31d5b49cc957p[44])and#ae.Handling.Zoom>1 and ae.Handling.
Zoom)or nil; X.zoomList=Z; if Z then local _=X.aimFov or ae.Handling.AimFov; local
af,ag=1,math.huge; for ah,ai in ipairs(Z)do if math.abs(ai-_)<ag then af,ag=ah,
math.abs(ai-_);end end X.zoomIndex=af; X.aimFov=Z[af];end X.vm=k.new(ae,function(af
,ag)O(X,af,ag);end,Y);if ad~=aa or s.current then X.vm:destroy();return; end X.
recoil=m.new(ae);local af=if X.stats and type(X.stats.Mass)==(_x31d5b49cc957p[48])then X.stats
.Mass else 0; if af>0 then local ag=table.clone(ae);ag.Handling=table.clone(ae.
Handling);ag.Handling.Mass=(ae.Handling.Mass or 3.5)+af; X.motion=l.new(ag);else X.
motion=l.new(ae);end local ag=s.ammo[ab];X.mag,X.reserve=ag.mag,ag.reserve; X.
modeIndex=1; X.nextShot=0; X.burstLeft=0; X.shots=0; X.slideT=1; X.slide=(X.vm.handle
:FindFirstChild((_x31d5b49cc957p[49])));X.bolt=(X.vm.handle:FindFirstChild((_x31d5b49cc957p[50])));X.trig=(X.vm
.handle:FindFirstChild((_x31d5b49cc957p[51])));X.hammer=(X.vm.handle:FindFirstChild((_x31d5b49cc957p[52]))
);X.cover=(X.vm.handle:FindFirstChild((_x31d5b49cc957p[53])));X.trigK,X.coverK,X.shotAt,X.
cockReady=0,0,-1,true; X.slideBack=ae.SlideTravel or CFrame.new(0,0,-0.4);X.
needsPump=false; local ah=X.vm.pose.anims.Clips.PumpAnim; X.ownsCycle=ah~=nil and
ah.ownsAction==true; v:set(Vector3.zero);w:set(Vector3.zero);s.current=X; s.slot=ab;
t:tune(0.75/math.max(ae.Handling.AimTime*X.stats.AimTime,0.05),1);pcall(function(
)h.Equip:FireServer(ab);end);if X.mag<=0 and X.slide and ae.SlideLock~=false then
X.slide.C0=X.slideBack:Inverse();end s.showRound(X);Q(X,(_x31d5b49cc957p[40]),(_x31d5b49cc957p[54]),ae.
Handling.EquipSpeed or 1);N(X,(_x31d5b49cc957p[55]),nil);s.Changed:Fire((_x31d5b49cc957p[40]));s.Equipped:Fire(X
.name,ab);if X.vm and X.vm.arms and X.vm.arms.model then s.ArmsBuilt:Fire(X.vm.
arms.model,X.name);end end function s.zoom(ab)local ac=s.current; local ad=ac and
ac.zoomList; if not ad or s.aim<0.5 or ac.busy==(_x31d5b49cc957p[31])then return false; end
local ae=math.clamp((ac.zoomIndex or 1)+ab,1,#ad);if ae==ac.zoomIndex then return
false; end ac.zoomIndex=ae; ac.aimFov=ad[ae];if ac.vm and ac.vm.setZoom then ac.vm:
setZoom(ad[ae]);end o.play2D({Id=321719832,Volume=0.28,Pitch=if ab>0 then 1.7
else 1.5},{group=o.groups.Own});s.Changed:Fire((_x31d5b49cc957p[56]));return true; end game:
GetService((_x31d5b49cc957p[57])).InputChanged:Connect(function(ab,ac)if ac or ab.
UserInputType~=Enum.UserInputType.MouseWheel then return; end if s.aim<0.5 or s.
blocked or i.isBlocked()then return; end s.zoom(if ab.Position.Z>0 then 1 else-1);
end);function s.mode()local ab=s.current; if not ab then return(_x31d5b49cc957p[12]);end return ab.cfg
.Fire.Modes[ab.modeIndex]or(_x31d5b49cc957p[58]);end local function ab(ac)local ad=ac.cfg.
Projectile; if not(ad and ad.ShowRound)then return; end local ae=(ac.vm.model:
FindFirstChild((_x31d5b49cc957p[21])));if ae then ae.Transparency=if ac.mag>0 then 0 else 1; end
end s.showRound=ab; local ac={};local function ad(ae,af)local ag=tostring(ae)..(_x31d5b49cc957p[59])
..af; if ac[ag]then return ac[ag];end local ah=d.Game.Ballistics; local ai=ah.
StudsPerMeter; local X=ah.Gravity*ai*(ae.Drop or 1);local Y=(ae.Speed or 60)*ai;
local Z=ae.MaxSpeed and ae.MaxSpeed*ai; local _,aj=ae.Ignite or 0,ae.Burn or 1;
local ak=if Z then(Z-Y)/math.max(aj,0.05)else 0; local al=af*ai; local am=ae.Life
or 6; local an=0; for ao=1,4 do local ap,aq,ar,as,at=Y*math.cos(an),Y*math.sin(an)
,0,0,0; local au=1/120; while ar<al and at<am do if Z and at>=_ and at<_+aj then
local av=math.sqrt(ap*ap+aq*aq);if av<Z then local aw=math.min(av+ak*au,Z)/av; ap
*=aw; aq*=aw; end end aq-=X*au; ar+=ap*au; as+=aq*au; at+=au; end if ar<=0 then break;
end an+=math.atan(-as/ar);end an=math.clamp(an,0,math.rad(45));ac[ag]=an; return an;
end local function ae(af,ag,ah,ai)local aj=g.directions(af.cfg,ah,ai);af.shots+=1;
local ak=af.cfg.Fire.TracerEvery; for al,am in ipairs(aj)do local an=g.new(af.cfg
,ag,am,af.stats and af.stats.Velocity,af.stats and af.stats.Penetration);if al==1
then an.tracer=n.tracer(not(ak>0 and(af.shots%ak==0)));end table.insert(F,an);end
end local function af(ag)local ah=ag.cfg; ag.mag-=1; local ai=s.ammo[ag.slot];ai.
mag=ag.mag; local aj=j.viewCF.Position; local ak,al=ag.vm:barrel();local am=ag.vm.
muzzle; if j.third>0.5 then local an=require(script.Parent.ThirdPerson).muzzle(r.
Character);if an then ak=an.WorldPosition; am=an; end end if j.third>0.5 and j.
aimPoint and(j.aimPoint-ak).Magnitude>1 then al=(j.aimPoint-ak).Unit; end G.
FilterDescendantsInstances=K();local an=workspace:Raycast(aj,ak-aj,G);if an then
ak=an.Position-(ak-aj).Unit*0.05; end local ao=ag.zero or ah.Fire.Zero; if ao and
ao>0 then local ap=d.Game.Ballistics; local aq=ah.Fire.MuzzleVelocity*ap.
StudsPerMeter*((ag.stats and ag.stats.Velocity)or 1);local ar=ap.Gravity*ap.
StudsPerMeter; local as=ah.Projectile; local at; if as then at=ad(as,ao);else at=
math.atan(ar*ao*ap.StudsPerMeter/(2*aq*aq));end local au=al:Cross(Vector3.yAxis);
if au.Magnitude>1e-3 then al=(CFrame.fromAxisAngle(au.Unit,at)*al).Unit; end end
local ap=math.random(1,2^30);if ah.Projectile then require(script.Parent.
Explosions).launch(ah,ak,al,r);ab(ag);else ae(ag,ak,al,ap);end local aq=ag.
suppressed==true; local ar=(ag.vm.handle:FindFirstChild((_x31d5b49cc957p[18])));local as,at=
pcall(function()n.muzzle(am,aq or ag.stats.NoFlash);if ar and not ah.Projectile
and ah.Fire.Modes[1]~=(_x31d5b49cc957p[60])and ah.Fire.Modes[1]~=(_x31d5b49cc957p[50])then n.shell(ar.
WorldCFrame,ah.ShellColor,ah.ShellSize);end n.muzzleSmoke(am);end);if not as then
warn((_x31d5b49cc957p[61])..ag.name..(_x31d5b49cc957p[62])..tostring(at));end o.gunshot(ah,ak,true
,aq,ag.stats.Quiet,ag.name);if ag.mag<=math.max(3,math.floor(ah.Ammo.Magazine*
0.15))and ag.mag>0 then o.play2D({Id=321719832,Volume=0.14,Pitch=1.55},{group=o.
groups.Own});end ag.recoil:shot(s.aim,ag.recoilMods,s.brace);ag.slideT=0; ag.shotAt
=os.clock();ag.coverOpen=true; ag.cockReady=false; pcall(function()h.Fire:
FireServer(ag.slot,ak,al,ap,workspace:GetServerTimeNow());end);pcall(function()
require(script.Parent.ThirdPerson).kick(game:GetService((_x31d5b49cc957p[1])).LocalPlayer.
Character,ag.cfg);end);s.Fired:Fire(ag.name,ak,al);local au=d.Game.Rumble; if au and
au.Enabled and i.Mode==(_x31d5b49cc957p[63])then local av=game:GetService((_x31d5b49cc957p[64]));
local aw=math.clamp(((ag.cfg.Recoil.Kick or 1)/2)*(au.Strength or 1),0.15,1);
pcall(function()av:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.
Large,aw);av:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.Small,aw*
0.6);end);task.delay(0.07,function()pcall(function()av:SetMotor(Enum.UserInputType
.Gamepad1,Enum.VibrationMotor.Large,0);av:SetMotor(Enum.UserInputType.Gamepad1,
Enum.VibrationMotor.Small,0);end);end);end s.Changed:Fire((_x31d5b49cc957p[65]));local av=d.Game.
Malfunctions; ag.heat=(ag.heat or 0)+1; if av and av.Enabled and ag.mag>0 then
local aw=(av.Chance or 0.003)*(1+math.min(ag.heat,40)/20)*(if aq then 1.3 else 1
);if math.random()<aw then ag.jammed=true; ag.trigger=false; ag.burstLeft=0; o.
play2D({Id=321719832,Volume=0.4,Pitch=0.7},{group=o.groups.Own});s.Changed:Fire(
(_x31d5b49cc957p[66]));end end if ag.mag<=0 then s.Changed:Fire((_x31d5b49cc957p[67]));if d.Game.Controls.
AutoReload~=false and ag.reserve>0 then task.delay(0.3,function()for aw=1,30 do
if s.current~=ag or ag.mag>0 then return; end if not ag.busy and not ag.trigger
and not ag.needsPump then break; end task.wait(0.1);end if s.current==ag and ag.
mag<=0 then s.reload();end end);end end local aw=ah.Fire.Modes[ag.modeIndex];if aw
==(_x31d5b49cc957p[60])or aw==(_x31d5b49cc957p[50])then ag.needsPump=true; task.delay(60/ah.Fire.RPM*0.35,
function()if s.current==ag and ag.needsPump and not ag.busy then Q(ag,(_x31d5b49cc957p[33]),
(_x31d5b49cc957p[68]),ah.Handling.CycleSpeed or 1,function()ag.needsPump=false; end);end end);
end end local function ag(ah)if s.blocked or s.noFire or i.isBlocked()then
return false; end if ah.busy or ah.needsPump then return false; end if ah.jammed
and ah.trigger then return false; end if s.sprint>0.35 then return false; end
return true; end function s.triggerDown()local ah=s.current; if not ah then return;
end if ah.kind~=(_x31d5b49cc957p[7])then if ah.inspectT then ah.inspectT=math.huge; end if s.
onAltFire then s.onAltFire(ah,true);end return; end if ah.jammed and ag(ah)then N(
ah,(_x31d5b49cc957p[69]),nil);s.Changed:Fire((_x31d5b49cc957p[66]));return; end if not ag(ah)then return; end if
ah.mag<=0 then N(ah,(_x31d5b49cc957p[69]),nil);return; end local ai=s.mode();ah.trigger=true; o.
play2D({Id=105680817413742,Volume=0.18},{group=o.groups.Own});if ai==(_x31d5b49cc957p[70])then
ah.burstLeft=ah.cfg.Fire.Burst; end local aj=os.clock();if aj>=ah.nextShot then
af(ah);ah.nextShot=aj+60/ah.cfg.Fire.RPM; if ai==(_x31d5b49cc957p[70])then ah.burstLeft-=1; end
end end function s.triggerUp()local ah=s.current; if not ah then return; end if ah
.trigger and ah.kind==(_x31d5b49cc957p[7])then o.play2D({Id=129736332599398,Volume=0.14},{group
=o.groups.Own});end ah.trigger=false; ah.cockReady=true; if ah.kind~=(_x31d5b49cc957p[7])and s.
onAltFire then s.onAltFire(ah,false);end end local function ah(ai)return d.Game.
RealMagazines~=false and not ai.ShellInsert and type(ai.Ammo)==(_x31d5b49cc957p[44])and(ai.
Ammo.Magazine or 0)>1; end local function ai(aj)local ak=s.ammo[aj.slot];if not ak
.mags then local al,am,an={},aj.reserve,aj.cfg.Ammo.Magazine; while am>0 and#al<
64 do local ao=math.min(an,am);table.insert(al,ao);am-=ao; end ak.mags=al; end
return ak.mags; end local function aj(ak)local al,am=-1,nil; for an,ao in ipairs(
ai(ak))do if ao>al then al,am=ao,an; end end return al,am; end s.realMags=ah;
function s.reload()local ak=s.current; if not ak or ak.busy or ak.kind~=(_x31d5b49cc957p[7])or s
.blocked then return; end if not ak.jammed and(ak.reserve<=0 or ak.mag>=M(ak))
then return; end local al=ak.cfg; if not ak.jammed and ah(al)then local am=if al.
Ammo.Chamber and ak.mag>0 then 1 else 0; if aj(ak)<=ak.mag-am then return; end end
ak.stowMag=ah(al)and ak.mag>0; local am=al.ShellInsert; if am and ak.mag<=0 and
not ak.jammed then ak.shellDry=true; end local an=ak.mag>0 and ak.vm.pose:has(
(_x31d5b49cc957p[71]))and not am; local ao=if an then(_x31d5b49cc957p[71])else
(_x31d5b49cc957p[72]);local ap=ak.jammed and ak.mag>1 and ak.vm.pose:has((_x31d5b49cc957p[73]));if
ap then ao=(_x31d5b49cc957p[73]);end local aq=al.Handling.ReloadSpeed or 1; if not ap then
pcall(function()h.Reload:FireServer(ak.slot,(_x31d5b49cc957p[74]));end);end s.Changed:Fire(
(_x31d5b49cc957p[31]));if not ap then s.ReloadStarted:Fire(ak.name,ak.slot);end local function 
ar()if ak.jammed then ak.jammed=false; ak.mag=math.max(ak.mag-1,0);end if am then
ak.mag+=1; ak.reserve-=1; elseif ah(al)then local as=ai(ak);local at=if al.Ammo.
Chamber and ak.mag>0 then 1 else 0; local au=ak.mag-at; local av,aw=aj(ak);if aw
and av>au then table.remove(as,aw);if au>0 then table.insert(as,au);end ak.mag=av+
at; local X=0; for Y,Z in ipairs(as)do X+=Z; end ak.reserve=X; end else local as=al.
Ammo.Magazine+(if al.Ammo.Chamber and ak.mag>0 then 1 else 0);local at=math.max(
math.min(as-ak.mag,ak.reserve),0);ak.mag+=at; ak.reserve-=at; end s.ammo[ak.slot].
mag,s.ammo[ak.slot].reserve=ak.mag,ak.reserve; if ak.slide then ak.slide.C0=
CFrame.identity; end ab(ak);ak.needsPump=false; pcall(function()h.Reload:
FireServer(ak.slot,(_x31d5b49cc957p[75]));end);s.Changed:Fire((_x31d5b49cc957p[76]));s.Reloaded:Fire(ak.name,ak.
slot,ak.mag,ak.reserve);if am and ak.reserve>0 and ak.mag<al.Ammo.Magazine and
not(ak.trigger)then task.defer(s.reload);elseif am and ak.shellDry and(ak.vm.pose
:has((_x31d5b49cc957p[73]))or ak.vm.pose:has((_x31d5b49cc957p[68])))then ak.shellDry=nil; local as=if
al.Fire.Modes[1]==(_x31d5b49cc957p[60])and ak.vm.pose:has((_x31d5b49cc957p[68]))then(_x31d5b49cc957p[68])elseif ak.vm
.pose:has((_x31d5b49cc957p[73]))then(_x31d5b49cc957p[73])else(_x31d5b49cc957p[68]);task.defer(function()if s.
current~=ak or ak.busy then return; end ak.rackOnly=true; Q(ak,(_x31d5b49cc957p[34]),as,aq,
function()ak.rackOnly=nil; end);ak.vm.handsBusy=true; end);end end if ap then Q(ak,
(_x31d5b49cc957p[34]),ao,aq,function()ak.jammed=false; ak.mag=math.max(ak.mag-1,0);s.ammo[ak.
slot].mag=ak.mag; s.Changed:Fire((_x31d5b49cc957p[76]));end);ak.vm.handsBusy=true; return; end Q(ak,
(_x31d5b49cc957p[31]),ao,aq,ar);end function s.inspect()local ak=s.current; if not ak or ak.
kind==(_x31d5b49cc957p[6])or ak.busy or s.aim>0.2 or s.sprint>0.3 or s.blocked then return;
end ak.inspectT=0; local al=ak.vm.pose.anims.Clips.InspectAnim; ak.inspectKeys=al
and al.keys; ak.inspectHands=if ak.inspectKeys then false else nil; ak.inspectLen=
if ak.kind~=(_x31d5b49cc957p[7])and al then al.length else nil; ak.inspectClip=ak.vm.pose:play(
(_x31d5b49cc957p[77]));ak.basePose=nil; s.Changed:Fire((_x31d5b49cc957p[78]));end function s.checkMag()
local ak=s.current; if not ak or ak.busy or ak.kind~=(_x31d5b49cc957p[7])then return; end if ak.
cfg.ShellInsert or not ak.vm.pose:has((_x31d5b49cc957p[79]))then s.inspect();return; end s.
Changed:Fire((_x31d5b49cc957p[32]));Q(ak,(_x31d5b49cc957p[32]),(_x31d5b49cc957p[79]),1.7);end function s.cycleMode()local
ak=s.current; if not ak or ak.kind~=(_x31d5b49cc957p[7])then return; end local al=ak.cfg.Fire.
Modes; if#al<2 then return; end ak.modeIndex=ak.modeIndex%#al+1; local am=require(c
.SoundBank).Layers; local an=al[ak.modeIndex];o.play2D({Id=if an==(_x31d5b49cc957p[80])then am.
Auto elseif an==(_x31d5b49cc957p[70])then am.Auto else am.Semi,Volume=0.6},{group=o.groups.Own
});pcall(function()h.FireMode:FireServer(ak.slot,ak.modeIndex);end);s.Changed:Fire(
(_x31d5b49cc957p[81]));end function s.setAimHeld(ak)if p.get((_x31d5b49cc957p[82]))then if ak then J=not J;
end H=J; else H=ak; end end function s.serverAmmo(ak,al,am,an)local ao=s.ammo[ak];
if not ao then return; end ao.mag,ao.reserve=al,am; ao.mags=if type(an)==(_x31d5b49cc957p[44])
then table.clone(an)else nil; local ap=s.current; if ap and ap.slot==ak and not ap
.busy then ap.mag,ap.reserve=al,am; end s.Changed:Fire((_x31d5b49cc957p[76]));end local function 
ak(al)if#F==0 then return; end G.FilterDescendantsInstances=K();for am=#F,1,-1 do
local an=F[am];local ao,ap=g.step(an,al,G,function(ao,ap,aq)n.impact(ao.Position,
ao.Normal,ao.Instance,ao.Material,false);if n.isBody(ao.Instance)then return true;
end g.push(ao,an);return false; end,function(ao,ap)n.exit(ao.Position,ao.Normal,ao
.Instance,ao.Material,ap);end);if an.ricochet then local aq=an.ricochet; an.
ricochet=nil; if(workspace.CurrentCamera.CFrame.Position-aq).Magnitude<120 and
math.random()<0.6 then o.play({Id=9118168612,Volume=0.45,Cut=0.9},aq,{rolloff=
160});end end if an.tracer then if an.alive then n.moveTracer(an.tracer,ao,ap,14);
else n.hideTracer(an.tracer);end end if not an.alive then table.remove(F,am);end
end end function s.update(al,am)if s.timeScale then al*=s.timeScale; end ak(al);
local an=s.current; if not an then local ao=am.sprintHeld and am.vel.Z>4 and am.
grounded and not s.blocked; s.sprintRun=false; u.target=if ao then 1 else 0; s.
sprint=u:update(al);t:set(0);s.aim=0; j.aimAlpha=0; return nil; end if an.heat then
an.heat=math.max(an.heat-al*1.5,0);end local ao=an.cfg; if an.kind==(_x31d5b49cc957p[7])and an.
trigger and not an.busy then local ap=s.mode();local aq=os.clock();if(ap==(_x31d5b49cc957p[80])or
(ap==(_x31d5b49cc957p[70])and an.burstLeft>0))and ag(an)then if an.mag<=0 then an.trigger=
false; N(an,(_x31d5b49cc957p[69]),nil);elseif aq>=an.nextShot then af(an);an.nextShot=math.max(an
.nextShot,aq-al)+60/ao.Fire.RPM; if ap==(_x31d5b49cc957p[70])then an.burstLeft-=1; if an.
burstLeft<=0 then an.trigger=false; end end end end end local ap=am.sprintHeld
and am.vel.Z>4 and am.grounded and not an.busy and not H; local aq=d.Game.
Movement.SprintReload==true and am.sprintHeld and an.busy==(_x31d5b49cc957p[31]);if aq and am.
vel.Z>4 and am.grounded then I=os.clock();end s.sprintRun=(aq and os.clock()-I<
0.2)or(s.sprintRun==true and ap and s.sprint<=0.5);u.target=if ap then 1 else 0; s
.sprint=u:update(al);P(an);local ar=H and not(an.busy==(_x31d5b49cc957p[31])or an.busy==(_x31d5b49cc957p[40])
or an.busy==(_x31d5b49cc957p[32]))and s.sprint<0.4 and an.kind==(_x31d5b49cc957p[7])and not s.blocked; t.
target=if ar then 1 else 0; s.aim=math.clamp(t:update(al),0,1);local as=t.target>
0.5; if as~=an.wasAiming then an.wasAiming=as; o.play2D({Id=if as then 619576578
else 619578856,Volume=0.22,Pitch=0.95+math.random()*0.1},{group=o.groups.Own});
end j.aimAlpha=s.aim; local at=an.aimFov or ao.Handling.AimFov; j.scopeAim=(an.
aimFov~=nil and an.aimFov<=30)or ao.Handling.Scoped==true; local au=j.viewBase();
if j.third>0.5 and not j.scopeAim then local av=d.Game.Camera.ThirdPerson; local
aw=if type(av)==(_x31d5b49cc957p[44])and type(av.AimZoom)==(_x31d5b49cc957p[48])then av.AimZoom else 0.82; j
.targetFov=au*(1-(1-aw)*s.aim);else j.targetFov=au+(at-au)*s.aim; end if(an.slide
or an.bolt)and not an.ownsCycle then local av=60/ao.Fire.RPM; if an.slideT<1 then
an.slideT=math.min(an.slideT+al/math.max(av*0.9,0.04),1);local aw=an.slideT; local
X=if aw<0.35 then aw/0.35 else 1-(aw-0.35)/0.65; local Y=an.mag<=0 and ao.
SlideLock~=false; if Y and aw>=0.35 then X=1; end local Z=CFrame.identity:Lerp(an.
slideBack:Inverse(),X);if an.slide and(ao.Class==(_x31d5b49cc957p[83])or not an.bolt)then an.
slide.C0=Z; end if an.bolt then an.bolt.C0=Z; end end end if an.trig or an.hammer
or an.cover then local av=ao.Handling; local aw=1-math.exp(-al*40);an.trigK+=((if
an.trigger then 1 else 0)-an.trigK)*aw; local function X(Y,Z,_)local ax=Y:
GetAttribute((_x31d5b49cc957p[84]));if typeof(ax)==(_x31d5b49cc957p[85])then Y.C0=CFrame.new(ax)*CFrame.
Angles(Z,0,_);end end if an.trig then X(an.trig,-math.rad(av.TriggerSwing or 14)*
an.trigK,0);end if an.hammer then local ax=os.clock()-an.shotAt; local Y; if ao.
Feed==(_x31d5b49cc957p[86])then Y=if an.cockReady then an.trigK else 0; else Y=if ax<0.035
then-1 else 0; end X(an.hammer,math.rad(av.HammerSwing or 40)*Y*(av.HammerDir or
1),0);end if an.cover then an.coverK+=((if an.coverOpen then 1 else 0)-an.coverK)
*(1-math.exp(-al*30));X(an.cover,0,-math.rad(av.CoverSwing or 100)*an.coverK);end
end if an.inspectT then an.inspectT+=al; local av=an.inspectKeys or ao.Handling.
Inspect; if not av then av=if ao.Class==(_x31d5b49cc957p[83])then E else D; end local aw=av and
av[1]and(av[1]).Hold~=nil; local ax=B; if aw then ax=0; for X,Y in ipairs(av)do ax
+=Y.Hold; end end if an.inspectLen then ax=an.inspectLen; end if an.trigger or H
or an.busy or s.sprint>0.3 or an.inspectT>=ax then local X=an.inspectT<ax; an.
inspectT=nil; if an.inspectClip then an.inspectClip=false; an.vm.noMag=false; an.
basePose=nil; if an.inspectKeys then if X then if an.vm.pose:playing()==
(_x31d5b49cc957p[77])then an.vm.pose:stop();end local Y=an.mag<=0 and ao.SlideLock~=false
and an.slide~=nil; an.vm:settle(if Y then an.slideBack:Inverse()else nil);local Z=
(an.vm.model:FindFirstChild((_x31d5b49cc957p[21])));if Z then Z.Transparency=0; end end an.vm:
setRide(false);an.vm.carryOffset=nil; end an.inspectHands=nil; end v.target,w.
target=Vector3.zero,Vector3.zero; elseif an.kind~=(_x31d5b49cc957p[7])then v.target,w.target=
Vector3.zero,Vector3.zero; elseif aw then local X=an.inspectT; for Y,Z in ipairs(
av)do if X<Z.Hold then v.target,w.target=Z.Rot,Z.Pos; break; end X-=Z.Hold; end
else local X=if an.inspectT<1.45 then(av and av[1]or x)else(av and av[2]or A);v.
target,w.target=X[1],X[2];end end local av,aw=v:update(al),w:update(al);local ax=
math.clamp(av.Magnitude/35,0,1);aw+=Vector3.new(-0.14,-0.05,-0.55)*ax; local X=d.
Game.HoldBreath; local Y=s.breath; if not Y then Y={left=1,steady=0,shaky=0,out=
false};s.breath=Y; end local Z=if type(X)==(_x31d5b49cc957p[44])and type(X.Seconds)==(_x31d5b49cc957p[48])
then math.max(X.Seconds,0.5)else 4; local _=if type(X)==(_x31d5b49cc957p[44])and type(X.Recover
)==(_x31d5b49cc957p[48])then math.max(X.Recover,0.5)else 3; local ay=s.aim>0.85 and an.kind==
(_x31d5b49cc957p[7])and(ao.Handling.Scoped==true or(an.stats and type(an.stats.AimFov)==
(_x31d5b49cc957p[48])and an.stats.AimFov<=32));local az=X~=false and not(type(X)==(_x31d5b49cc957p[44])and X
.Enabled==false)and ay and am.sprintHeld and not Y.out and Y.left>0; if az then Y
.left-=al/Z; if Y.left<=0 then Y.out=true; Y.shaky=1; end else Y.left=math.min(1,Y.
left+al/_);if Y.out and Y.left>0.35 and not am.sprintHeld then Y.out=false; end
end Y.steady+=((if az then 1 else 0)-Y.steady)*(1-math.exp(-al*7));Y.shaky=math.
max(0,Y.shaky-al/_);s.holdingBreath=az; local aA,aB=an.motion:update(al,{yawRate=j
.yawRate,pitchRate=j.pitchRate,vel=am.vel,grounded=am.grounded,aim=s.aim,sprint=
s.sprint,walkSpeed=am.walkSpeed,fatigue=math.min((am.fatigue or 0)+Y.shaky*0.9,
1.5),push=am.push,stance=am.stance,sliding=am.sliding,steady=Y.steady});local aC,
aD=an.recoil:update(al);local aE=Vector3.new(j.freePitch,j.freeYaw,0);local aF=if
an.kind~=(_x31d5b49cc957p[7])then nil else(ao.Handling.Sprint or(if ao.Class==(_x31d5b49cc957p[83])then z
else y));local aG=math.max(s.sprint,s.carryPreview or 0);if aF and aG>0.001 then
aA+=aF[1]*aG; aB+=aF[2]*aG; end if s.vaultRot then aA+=s.vaultRot; aB+=s.vaultPos
or Vector3.zero; end an.vm:update(al,am.view,s.aim,aA+aC+aE+av,aB+aD+aw,an.motion
.shoulder);return an; end function s.cycle(al)local am=(s).hotbarOrder; if not am
then am={};for an=1,#s.inventory do table.insert(am,an);end end local an=#am; if an
==0 then return; end local ao=table.find(am,s.slot);local ap=if ao then am[(ao-1+
al)%an+1]else(if al>0 then am[1]else am[an]);s.equip(ap);end i.AimContext=function
()local al=s.current; if not al or al.kind~=(_x31d5b49cc957p[7])or s.aim<0.5 then return false,
false; end return true,al.cfg.Fire.ZeroSteps~=nil; end; function s.drop()if not s.
current or s.blocked then return; end pcall(function()h.Drop:FireServer();end);end
local function al()local am,an=nil,nil; for ao,ap in ipairs(d.Game.Keybinds.
Pickup or{})do local aq,ar=pcall(function()return(Enum.KeyCode)[ap];end);if aq and
ar then if ap:sub(1,6)==(_x31d5b49cc957p[87])or ap:sub(1,4)==(_x31d5b49cc957p[88])then an=an or ar; else am=
am or ar; end end end return am,an; end local function am(an)if not an:IsA(
(_x31d5b49cc957p[89]))or an.Name~=(_x31d5b49cc957p[90])then return; end local ao,ap=al();if ao
then an.KeyboardKeyCode=ao; end if ap then an.GamepadKeyCode=ap; end end local 
function an()local ao=workspace:FindFirstChild((_x31d5b49cc957p[91]));if ao then for ap,
aq in ipairs(ao:GetDescendants())do am(aq);end end end task.spawn(function()local
ao=workspace:WaitForChild((_x31d5b49cc957p[91]),30);if not ao then return; end ao.
DescendantAdded:Connect(am);an();end);game:GetService((_x31d5b49cc957p[92])).
PromptShown:Connect(am);i.Rebound:Connect(an);local ao=0; local ap=false; local 
function aq()if i.Mode~=(_x31d5b49cc957p[63])then s.inspect();return; end ao+=1; ap=false; local
ar=ao; task.delay(0.55,function()if ar==ao and i.isDown((_x31d5b49cc957p[93]))then ap=true; s.
drop();end end);end local function ar()if i.Mode~=(_x31d5b49cc957p[63])then return; end ao+=1;
if not ap then s.inspect();end ap=false; end i.Began:Connect(function(as)if as==
(_x31d5b49cc957p[94])then s.triggerDown();elseif as==(_x31d5b49cc957p[95])then s.setAimHeld(true);elseif as==
(_x31d5b49cc957p[96])then s.reload();elseif as==(_x31d5b49cc957p[97])then s.cycleMode();elseif as==
(_x31d5b49cc957p[98])then s.checkMag();elseif as==(_x31d5b49cc957p[93])then aq();elseif as==(_x31d5b49cc957p[99])then s.
drop();elseif as==(_x31d5b49cc957p[100])or as==(_x31d5b49cc957p[101])then s.quickThrow(string.
sub(as,6),true);elseif as==(_x31d5b49cc957p[102])then local at=d.Game.Holster; if(at and at.
Enabled==false)or s.externalSlots then return; end if s.current then s.holster();
else local au=if s.inventory[s.lastSlot]then s.lastSlot else 1; s.equip(au);end
elseif as==(_x31d5b49cc957p[103])or as==(_x31d5b49cc957p[104])then s.zoom(if as==(_x31d5b49cc957p[103])then 1 else-1);
elseif as==(_x31d5b49cc957p[105])or as==(_x31d5b49cc957p[106])then local at=s.current; if at and at.
zoomList and s.aim>=0.5 then s.zoom(if as==(_x31d5b49cc957p[105])then 1 else-1);return; end
local au=at and at.cfg.Fire.ZeroSteps; if at and au then local av=at.zero or at.
cfg.Fire.Zero; local aw=table.find(au,av)or 1; aw=math.clamp(aw+(if as==(_x31d5b49cc957p[105])
then 1 else-1),1,#au);at.zero=au[aw];o.play2D({Id=321719832,Volume=0.35,Pitch=1.4}
,{group=o.groups.Own});s.Changed:Fire((_x31d5b49cc957p[107]));end elseif as==(_x31d5b49cc957p[108])or as==
(_x31d5b49cc957p[109])then if s.externalSlots then return; end s.cycle(if as==(_x31d5b49cc957p[108])
then 1 else-1);else local at=string.match(as,(_x31d5b49cc957p[110]));if at and not s.
externalSlots then local au=(tonumber(at));local av=if s.hotbar then s.hotbar[au]
else au; local aw=d.Game.Holster; if av and av==s.slot and s.current and aw and aw
.Enabled~=false and aw.Reselect then s.holster();elseif av then s.equip(av);end
end end end);i.Ended:Connect(function(as)if as==(_x31d5b49cc957p[100])or as==
(_x31d5b49cc957p[101])then s.quickThrow(string.sub(as,6),false);end if as==(_x31d5b49cc957p[93])then
ar();end if as==(_x31d5b49cc957p[94])then s.triggerUp();elseif as==(_x31d5b49cc957p[95])then s.setAimHeld(false);
end end);return s;