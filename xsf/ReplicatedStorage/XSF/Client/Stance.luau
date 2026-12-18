-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="625d3b1f0c6c"
local _x740afa769fdfp={"\036\024\021\013\017\006\007","\033\007\017\006\061\026\004\001\000\039\017\006\002\029\023\017","\039\000\021\026\016","\038\066","\038\069\065","\055\006\027\001\023\028","\036\006\027\026\017","\044\039\050\043\048\027\003\026\017\016","\038\027\027\000\053\000\000\021\023\028\025\017\026\000","\053\000\000\021\023\028\025\017\026\000","\056\029\026\017\021\006\034\017\024\027\023\029\000\013","\044\039\050\043\039\024\029\016\017","\051\021\025\017\004\021\016","\032\027\001\023\028","\055\006\027\001\023\028\060\027\024\016\036\006\027\026\017","\056\017\021\026\056\017\018\000","\056\017\021\026\038\029\019\028\000","\056\017\021\026\032\027\019\019\024\017","\039\004\006\029\026\000","\039\004\006\029\026\000\032\027\019\019\024\017","\034\021\001\024\000"};for i,s in ipairs(_x740afa769fdfp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),116))end;_x740afa769fdfp[i]=table.concat(t)end;local a=game:GetService((_x740afa769fdfp[1]));local b=game:GetService((_x740afa769fdfp[2]));
local c=script.Parent.Parent; local d=require(c.Shared.Config);local e=require(c.
Shared.Spring);local f=require(c.Shared.Signal);local g=require(c.Shared.Net);local
h=require(script.Parent.Input);local i=require(script.Parent.CameraController);
local j=require(script.Parent.WeaponController);local k=require(script.Parent.
Settings);local l=require(script.Parent.ThirdPerson);local m=require(script.Parent
.Audio);local n=require(c.Shared.SoundBank);local o=a.LocalPlayer; local p=d.Game;
local q={};q.state=(_x740afa769fdfp[3]);q.lean=0; q.fatigue=0; q.stamina=1; q.sprintLatched=false;
q.sliding=false; q.Changed=f.new();q.Slid=f.new();local r=e.new(3.2,0.9,0);local s=e
.new(2.5,1,0);local t=e.new(3.4,0.85,0);local u=e.new(3,0.8,0);local v=0; local w=
Vector3.zero; local x=0; local y=nil; local z=0; local A=nil; local B=0; local C=0;
local D=false; local E=0; local F=nil; local G=nil; local H=nil; local I=0; local J=
RaycastParams.new();J.FilterType=Enum.RaycastFilterType.Exclude; local function K(
)return G and G.humanoid; end local function L()local M=K();return if M and M.
RigType==Enum.HumanoidRigType.R6 then(_x740afa769fdfp[4])else(_x740afa769fdfp[5]);end local function M(N)local O
=G and G.root; if not O then return true; end J.FilterDescendantsInstances={G.
character,workspace.CurrentCamera};return workspace:Raycast(O.Position,Vector3.
new(0,N,0),J)==nil; end local N=0; local O=nil; local P=0; local function Q(R)if R==
q.state then return; end local S=K();local T=G and G.root; if not S or not T then
return; end if R==(_x740afa769fdfp[6])and not p.Stances.Crouch then return; end if R==(_x740afa769fdfp[7])
and not p.Stances.Prone then return; end if R==(_x740afa769fdfp[3])and not M(if q.state==
(_x740afa769fdfp[7])then 3.2 else 2.6)then if q.state==(_x740afa769fdfp[7])then R=(_x740afa769fdfp[6]);else return; end
end if R==(_x740afa769fdfp[6])and q.state==(_x740afa769fdfp[7])and not M(2.2)then return; end local U=q.
state; q.state=R; if not F then F=S.HipHeight; end if U==(_x740afa769fdfp[7])then O=T.Position;
end if R==(_x740afa769fdfp[6])and L()==(_x740afa769fdfp[5])then S.HipHeight=math.max(0.35,(F)-1.05);elseif R
~=(_x740afa769fdfp[6])then S.HipHeight=F; end if R==(_x740afa769fdfp[7])then S.PlatformStand=true; end q.
Changed:Fire(R,U);end q.set=Q; local R=0; function q.speed(S)if q.sliding then
return R; end if q.state==(_x740afa769fdfp[6])then return S*p.Movement.CrouchMultiplier; end
if q.state==(_x740afa769fdfp[7])then return p.Movement.ProneSpeed; end return S; end local 
function S()local T=p.Movement.Slide; local U=K();local V=G and G.root; if not T or
not T.Enabled or not p.Stances.Crouch or not U or not V then return false; end if
q.sliding or os.clock()<x or q.state~=(_x740afa769fdfp[3])then return false; end if(j.sprint<
0.5 and not q.sprintLatched)or U.FloorMaterial==Enum.Material.Air or U:
GetAttribute((_x740afa769fdfp[8]))then return false; end local W=V.AssemblyLinearVelocity;
return Vector2.new(W.X,W.Z).Magnitude>p.Movement.WalkSpeed*0.75; end local 
function T()if A then A:Destroy();A=nil; end if q.sliding then q.sliding=false; x=
os.clock()+p.Movement.Slide.Cooldown; end end local function U()local V=G.root;
local W=V.AssemblyLinearVelocity; w=Vector3.new(W.X,0,W.Z).Unit; v=0; R=p.Movement.
Slide.Speed; P=0; Q((_x740afa769fdfp[6]));if q.state~=(_x740afa769fdfp[6])then return; end q.sliding=true; q.
sprintLatched=false; local X=(V:FindFirstChild((_x740afa769fdfp[9])));if not X then
local Y=Instance.new((_x740afa769fdfp[10]));Y.Name=(_x740afa769fdfp[9]);Y.Parent=V; X=Y; end
local Y=Instance.new((_x740afa769fdfp[11]));Y.Name=(_x740afa769fdfp[12]);Y.Attachment0=X; Y.
RelativeTo=Enum.ActuatorRelativeTo.World; Y.VelocityConstraintMode=Enum.
VelocityConstraintMode.Plane; Y.PrimaryTangentAxis=Vector3.xAxis; Y.
SecondaryTangentAxis=Vector3.zAxis; Y.MaxForce=V.AssemblyMass*4000; Y.
PlaneVelocity=Vector2.new(w.X,w.Z)*p.Movement.Slide.Speed; Y.Parent=V; A=Y; m.
play2D(n.Slide);i.shake(0.08);q.Slid:Fire();end local function V(W)if W==(_x740afa769fdfp[6])
and S()then U();return; end if W==(_x740afa769fdfp[6])then if(h.Mode==(_x740afa769fdfp[13])or h.Mode==
(_x740afa769fdfp[14]))and k.get((_x740afa769fdfp[15]))then H=os.clock();return; end Q(if q.state==
(_x740afa769fdfp[6])then(_x740afa769fdfp[3])else(_x740afa769fdfp[6]));elseif W==(_x740afa769fdfp[7])then Q(if q.state==(_x740afa769fdfp[7])then
(_x740afa769fdfp[3])else(_x740afa769fdfp[7]));elseif W==(_x740afa769fdfp[16])or W==(_x740afa769fdfp[17])then local X=if W==
(_x740afa769fdfp[16])then-1 else 1; if k.get((_x740afa769fdfp[18]))then C=if C==X then 0 else X; end
elseif W==(_x740afa769fdfp[19])then if k.get((_x740afa769fdfp[20]))or h.Mode==(_x740afa769fdfp[13])then q.
sprintLatched=not q.sprintLatched; end if q.state~=(_x740afa769fdfp[3])then Q((_x740afa769fdfp[3]));end end
end local function W(X)if X==(_x740afa769fdfp[6])and H then local Y=os.clock()-H; H=nil; if Y<
0.35 then Q(if q.state==(_x740afa769fdfp[3])then(_x740afa769fdfp[6])else(_x740afa769fdfp[3]));end end end function q.
update(X,Y,Z)local _=K();local aa=G and G.root; if not _ or not aa then return; end
if H and os.clock()-H>=0.35 then H=nil; Q(if q.state==(_x740afa769fdfp[7])then(_x740afa769fdfp[3])else
(_x740afa769fdfp[7]));end if q.sliding then local ab=p.Movement.Slide; v+=X; local ac=math.
clamp(v/ab.Duration,0,1);local ad=ab.Speed+(ab.EndSpeed-ab.Speed)*ac^1.7; local ae
=aa.AssemblyLinearVelocity; local af=Vector2.new(ae.X,ae.Z).Magnitude; R=ad; local
ag=v>0.2 and af<ad*0.35; P=if Z then 0 else P+X; local ah=P>0.3; if _.Jump then T();
if M(2.6)then Q((_x740afa769fdfp[3]));_.Jump=true; _:ChangeState(Enum.HumanoidStateType.Jumping
);end elseif ac>=1 or ag or ah or q.state~=(_x740afa769fdfp[6])or _.Health<=0 then T();if ac>=
1 and h.isDown((_x740afa769fdfp[19]))and not D then Q((_x740afa769fdfp[3]));end elseif A then A.
PlaneVelocity=Vector2.new(w.X,w.Z)*ad; end end if _.Jump and q.state~=(_x740afa769fdfp[3])then
_.Jump=false; Q(if q.state==(_x740afa769fdfp[7])then(_x740afa769fdfp[6])else(_x740afa769fdfp[3]));end local ab=j.sprint>
0.5 or j.sprintRun==true; local ac=p.Movement; if ab then q.stamina=math.max(q.
stamina-X/ac.Stamina,0);E=0; if q.stamina<=0 then D=true; end else E+=X; if E>0.8
then q.stamina=math.min(q.stamina+X/ac.StaminaRegen,1);end if D and q.stamina>0.3
then D=false; end end if D then q.sprintLatched=false; end q.exhausted=D; local ad=
math.clamp((1-q.stamina)*1.2,0,1);q.fatigue+=(ad-q.fatigue)*(1-math.exp(-X*(if ad
>q.fatigue then 3 else 0.5)));if q.sprintLatched and Y.Z<1 then z+=X; if z>0.6
then q.sprintLatched=false; end else z=0; end if p.Stances.Lean and q.state~=
(_x740afa769fdfp[7])and j.sprint<0.3 then if k.get((_x740afa769fdfp[18]))then B=C; else B=(if h.isDown(
(_x740afa769fdfp[17]))then 1 else 0)-(if h.isDown((_x740afa769fdfp[16]))then 1 else 0);end else B=0; C=
0; end local ae=B; if ae~=0 then J.FilterDescendantsInstances={G.character,
workspace.CurrentCamera};local af=i.aimCF.RightVector*ae; local ag=workspace:
Raycast(i.aimCF.Position,af*(p.Stances.LeanOffset+0.6),J);if ag then ae*=math.
clamp(((ag.Position-i.aimCF.Position).Magnitude-0.6)/p.Stances.LeanOffset,0,1);
end end t.target=ae; q.lean=t:update(X);u.target=if q.sliding then 1 else 0; local
af=u:update(X);i.leanRoll=-q.lean*p.Stances.LeanAngle*0.55+af*4; i.slideFov=af*6; i
.leanOffset=Vector3.new(q.lean*p.Stances.LeanOffset,-math.abs(q.lean)*0.12,0);
local ag=0; local ah=0; if q.state==(_x740afa769fdfp[6])then ag=if L()==(_x740afa769fdfp[5])then-0.3 else-1.2;
elseif q.state==(_x740afa769fdfp[7])then ag=-(i.eyeY or 1.6)+0.85; ah=1.35; end r.target=ag-(if
q.sliding then 0.45 else 0);s.target=ah; i.heightOffset=r:update(X);i.eyeForward=s:
update(X);local ai=_:GetAttribute((_x740afa769fdfp[8]))==true; if ai then i.heightOffset=-
(i.eyeY or 1.6)+0.8; i.eyeForward=1.35; r:set(i.heightOffset);s:set(1.35);end if q.
state~=(_x740afa769fdfp[7])and not ai then y=nil; end local aj=q.state==(_x740afa769fdfp[7])or ai; N+=((if
aj then 1 else 0)-N)*(1-math.exp(-X*(if aj then 7 else 9)));if aj then O=nil; end
if O and not aj then _.PlatformStand=true; local ak=O+Vector3.new(0,1.4*(1-N),0);
aa.CFrame=CFrame.new(ak)*CFrame.fromEulerAnglesYXZ(0,i.yaw,0)*CFrame.Angles(math
.rad(-86)*N,0,0);aa.AssemblyLinearVelocity=Vector3.zero; aa.
AssemblyAngularVelocity=Vector3.zero; if N<0.08 then O=nil; _.PlatformStand=false;
_:ChangeState(Enum.HumanoidStateType.GettingUp);end end if aj then _.
PlatformStand=true; if _:GetState()~=Enum.HumanoidStateType.PlatformStanding then
_:ChangeState(Enum.HumanoidStateType.PlatformStanding);end local ak=CFrame.
fromEulerAnglesYXZ(0,i.yaw,0);local al=_.MoveDirection; local am=Vector3.new(al.X,
0,al.Z);if am.Magnitude>1 then am=am.Unit; end local an=if ai then((p.Downed and p
.Downed.CrawlSpeed)or 2.5)else p.Movement.ProneSpeed; local ao=aa.
AssemblyLinearVelocity; aa.AssemblyLinearVelocity=Vector3.new(am.X*an,math.min(ao
.Y,0),am.Z*an);local ap=aa.Position; if am.Magnitude<0.05 then y=y or ap; ap=
Vector3.new(y.X,ap.Y,y.Z);else y=nil; end aa.CFrame=CFrame.new(ap)*ak*CFrame.
Angles(math.rad(-86)*N,0,0);aa.AssemblyAngularVelocity=Vector3.zero; end local ak=
p.Stances.Brace or{};local al=j.current; if q.sliding then j.brace=ak.Slide or 1;
elseif q.state==(_x740afa769fdfp[7])then j.brace=if al and al.stats and al.stats.Bipod then(
ak.Bipod or 1)else(ak.Prone or 1);elseif q.state==(_x740afa769fdfp[6])then j.brace=ak.Crouch
or 1; else j.brace=1; end j.noFire=q.sliding and p.Movement.Slide.CanShoot==false;
local am=if G.modules.Vault and G.modules.Vault.busy then(_x740afa769fdfp[21])else q.state; l.
localPose={pitch=i.pitch,aim=j.aim,stance=am,lean=q.lean,sprint=j.sprint>0.5,
sliding=q.sliding};I+=X; if I>1/15 then I=0; local an=G.modules.Gear; local ao=(if
an then an.flags()else 0)+(if q.sliding then 4 else 0);pcall(function()g.State:
FireServer(i.pitch,j.aim,am,q.lean,j.sprint>0.5,ao);end);end end function q.start(
aa)G=aa; h.Began:Connect(V);h.Ended:Connect(W);o.CharacterAdded:Connect(function()
T();u:set(0);q.state=(_x740afa769fdfp[3]);N,O=0,nil; F=nil; q.stamina=1; q.fatigue=0; t:set(0);r:set(
0);s:set(0);end);end return q;