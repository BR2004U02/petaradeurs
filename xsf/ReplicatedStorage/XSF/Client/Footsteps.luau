-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="92e691542564"
local _x6ff77141f6c3p={"\063\003\014\022\010\029\028","\061\026\001\060\010\029\025\006\012\010","\060\027\014\001\011","\055\060\041\048\060\027\014\001\012\010","\039\026\002\014\001\000\006\011\061\000\000\027\063\014\029\027","\061\026\001\001\006\001\008","\060\000\026\001\011","\039\026\002\014\001\000\006\011","\044\029\000\026\012\007","\063\029\000\001\010","\027\014\013\003\010","\028\027\029\006\001\008","\074\011\068","\001\026\002\013\010\029"};for i,s in ipairs(_x6ff77141f6c3p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),111))end;_x6ff77141f6c3p[i]=table.concat(t)end;local a=game:GetService((_x6ff77141f6c3p[1]));local b=game:GetService((_x6ff77141f6c3p[2]));local c=
script.Parent.Parent; local d=require(c.Shared.Config);local e=require(c.Shared.
SoundBank);local f=require(script.Parent.Audio);local g=require(script.Parent.
ThirdPerson);local h=a.LocalPlayer; local i={};local j=Enum.Material; local k={[j.
Grass]=true,[j.LeafyGrass]=true,[j.Ground]=true,[j.Mud]=true,[j.Sand]=true,[j.
Snow]=true,[j.Fabric]=true};local l={[j.Metal]=1.12,[j.DiamondPlate]=1.15,[j.
CorrodedMetal]=1.1,[j.Wood]=0.92,[j.WoodPlanks]=0.9};local m={};local n=nil; local
o=RaycastParams.new();o.FilterType=Enum.RaycastFilterType.Exclude; local p={};local 
function q(r)if r==h.Character then local s=n and n.modules.Stance; if s then
return s.state,s.sliding; end return(_x6ff77141f6c3p[3]),false; end local s=a:
GetPlayerFromCharacter(r);local t=s and g.poses[s];if t then return t.stance,(t).
sliding==true; end return r:GetAttribute((_x6ff77141f6c3p[4]))or(_x6ff77141f6c3p[3]),false; end local 
function r(s)local t=s:FindFirstChild((_x6ff77141f6c3p[5]));local u=t and t:
FindFirstChild((_x6ff77141f6c3p[6]));if u and u:IsA((_x6ff77141f6c3p[7]))and u.Volume>0 then u.Volume=0;
end end local function s(t)if not m[t]then m[t]={dist=0,foot=0};end end local t=1;
local function u(v)local w=d.Game.Audio; if not w or not w.Footsteps then return;
end t+=v; if t>0.5 then t=0; for x,y in ipairs(a:GetPlayers())do local z=y.
Character; if z then s(z);if not w.RobloxSteps then r(z);end end end for x in
pairs(g.rigs)do if x.Parent then s(x);end end for x in pairs(m)do if not x.Parent
then m[x]=nil; end end end local x=workspace.CurrentCamera.CFrame.Position; for y,
z in pairs(m)do local A=y:FindFirstChildOfClass((_x6ff77141f6c3p[8]));local B=(y:
FindFirstChild((_x6ff77141f6c3p[5])));if not A or not B or A.Health<=0 then
continue; end local C=B.Position; local D=B.AssemblyLinearVelocity; local E=Vector2
.new(D.X,D.Z).Magnitude; local F,G=q(y);local H=if F==(_x6ff77141f6c3p[9])then 2.3 elseif E>17
then 4.6 else 3.3; if E<1.5 or F==(_x6ff77141f6c3p[10])or G or A.PlatformStand or(C-x).
Magnitude>120 then z.dist=math.min(z.dist,H*0.7);continue; end z.dist+=E*v; if z.
dist<H then continue; end z.dist=0; local I=if A.RigType==Enum.HumanoidRigType.R6
then math.max(A.HipHeight,2)else A.HipHeight; local J=I+B.Size.Y/2+0.6; p[1]=y; p[2
]=workspace.CurrentCamera; o.FilterDescendantsInstances=p; local K=workspace:
Raycast(C,Vector3.new(0,-J,0),o);if not K then continue; end z.foot=1-z.foot; local
L=k[K.Material]==true; local M=y==h.Character; local N=(l[K.Material]or 1)*(if L
then 0.85 else 1)*(if z.foot==0 then 1 else 1.05);local O=math.clamp(E/14,0.45,
1.3)*(if F==(_x6ff77141f6c3p[9])then 0.4 else 1)*(if L then 0.6 else 1)*(w.StepVolume or 1);
local P=e.Steps[math.random(1,#e.Steps)];local Q=w.StepSets; local R=type(Q)==
(_x6ff77141f6c3p[11])and(Q[K.Material.Name]or Q.Default)or nil; if type(R)==(_x6ff77141f6c3p[11])then local S
=if type(R.Ids)==(_x6ff77141f6c3p[11])then R.Ids else R; if#S>0 then P=S[math.random(1,#S)];if
type(P)==(_x6ff77141f6c3p[12])then P=tonumber(string.match(P,(_x6ff77141f6c3p[13])))or e.Steps[1];end if type(
R.Pitch)==(_x6ff77141f6c3p[14])then N=R.Pitch*(if z.foot==0 then 1 else 1.05);end if type(R.
Volume)==(_x6ff77141f6c3p[14])then O=math.clamp(E/14,0.45,1.3)*(if F==(_x6ff77141f6c3p[9])then 0.4 else 1
)*R.Volume*(w.StepVolume or 1);end end end f.play({Id=P,Volume=O*(if M then 0.8
else 1),Pitch=N,Cut=0.5},K.Position,{rolloff=if M then 40 else 110,high=if L
then-6 else 0,group=if M then f.groups.Own else nil});if(C-x).Magnitude<70 then
local S=require(script.Parent.Effects);if K.Material==Enum.Material.Water then S.
waterSplash(K.Position,math.clamp(E/16,0.3,1),true);elseif E>12 then S.stepDust(K
.Position,K.Material,math.clamp((E-12)/8,0.3,1));end end end end function i.start
(v)n=v; b.Heartbeat:Connect(u);end return i;