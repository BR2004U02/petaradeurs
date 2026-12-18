-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="b1211e2cb24c"
local _x73e1e012853cp={"\035\031\018\010\022\001\000","\033\006\029\032\022\001\005\026\016\022","\038\000\022\001\058\029\003\006\007\032\022\001\005\026\016\022","\035\001\028\011\026\030\026\007\010\035\001\028\030\003\007\032\022\001\005\026\016\022","\035\001\028\029\022","\032\007\018\029\023","\043\032\053\044\033\022\005\026\005\022","\043\032\053\044\055\001\018\020","\043\032\053\044\039\022\018\030","\043\032\053\044\039\022\018\030\060\029\031\010","\000\007\001\026\029\020","","\035\001\028\011\026\030\026\007\010\035\001\028\030\003\007","\048\001\028\006\016\027","\020\026\005\022\006\003"};for i,s in ipairs(_x73e1e012853cp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),115))end;_x73e1e012853cp[i]=table.concat(t)end;local a=game:GetService((_x73e1e012853cp[1]));local b=game:GetService((_x73e1e012853cp[2]));local c=
game:GetService((_x73e1e012853cp[3]));local d=game:GetService(
(_x73e1e012853cp[4]));local e=script.Parent.Parent; local f=require(e.Shared.
Config);local g=require(e.Shared.Net);local h=require(script.Parent.Input);local i=
require(script.Parent.CameraController);local j=require(script.Parent.
WeaponController);local k=a.LocalPlayer; local l={};l.active=false; local m=0; local
n=0; local function o(p,q,r)l.active=p; local s=r.humanoid; local t=r.root; local u=
r.modules.HUD; if p then if u then u.setDowned(q);end n=j.slot; j.unequip();j.
blocked=true; local v=r.modules.Stance; if v then v.state=(_x73e1e012853cp[5]);end if s then s.
PlatformStand=true; end else j.blocked=false; if s then s.PlatformStand=false; s:
ChangeState(Enum.HumanoidStateType.GettingUp);end local v=r.modules.Stance; if v
then v.state=(_x73e1e012853cp[6]);end if t then t.CFrame=CFrame.new(t.Position+Vector3.new(0,
1.5,0))*CFrame.fromEulerAnglesYXZ(0,i.yaw,0);end if n>0 then j.equip(n);end end
end local function p(q)if q.Name~=(_x73e1e012853cp[7])and q.Name~=(_x73e1e012853cp[8])then return
true; end local r=k.Character; if r and q:IsDescendantOf(r)then return false; end
if l.active then return false; end local s=q:GetAttribute((_x73e1e012853cp[9]));if q:
GetAttribute((_x73e1e012853cp[10]))and type(s)==(_x73e1e012853cp[11])and s~=(_x73e1e012853cp[12])then return k.Team~=
nil and k.Team.Name==s; end return true; end local q={};local function r(s)if s:
IsA((_x73e1e012853cp[13]))and(s.Name==(_x73e1e012853cp[7])or s.Name==(_x73e1e012853cp[8]))then q[s]=
true; s.AncestryChanged:Connect(function(t,u)if not u then q[s]=nil; end end);end
end function l.start(s)g.Downed.OnClientEvent:Connect(function(t,u)o(t==true,u,s
);end);k.CharacterAdded:Connect(function()l.active=false; j.blocked=false; end);d.
PromptShown:Connect(function(t)if not p(t)then t.Enabled=false; end end);for t,u
in ipairs(workspace:GetDescendants())do r(u);end workspace.DescendantAdded:
Connect(r);b.Heartbeat:Connect(function()for t in pairs(q)do local u=p(t);if t.
Enabled~=u then t.Enabled=u; end end end);s.addHook(function(t,u)if not l.active
then m=0; return; end local v=c:IsKeyDown(Enum.KeyCode.G)or h.isDown((_x73e1e012853cp[14]));if v
then m+=t; if m>2 then m=-999; g.Downed:FireServer((_x73e1e012853cp[15]));end else m=0; end end);
end return l;