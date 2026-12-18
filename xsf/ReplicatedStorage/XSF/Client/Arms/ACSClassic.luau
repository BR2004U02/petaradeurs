-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="3cbe6579099c"
local _x240d27bdcb0ap={"\116\072\069\093\065\086\087","\105\075\064\065\072","\124\119\098\101\086\073\087","\118\077\067\076\080\004\101\086\073","\104\065\066\080\004\101\086\073","\108\081\073\069\074\075\077\064","\119\076\077\086\080","\102\075\064\093\103\075\072\075\086\087"};for i,s in ipairs(_x240d27bdcb0ap)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),36))end;_x240d27bdcb0ap[i]=table.concat(t)end;local a=game:GetService((_x240d27bdcb0ap[1]));local b={};b.__index=b; function b.new(c,d)local
e=setmetatable({},b);local f=script.Parent.Parent.Parent.Assets.ArmModel.Arms; e.
model=Instance.new((_x240d27bdcb0ap[2]));e.model.Name=(_x240d27bdcb0ap[3]);e.r=f[(_x240d27bdcb0ap[4])]:Clone();e.l=f
[(_x240d27bdcb0ap[5])]:Clone();local g=a.LocalPlayer and a.LocalPlayer.Character; local h=d
==nil or(d.PlayerClothing~=false and not d.Color);if h and g then local i=
Instance.new((_x240d27bdcb0ap[6]));i.RigType=Enum.HumanoidRigType.R6; i.DisplayDistanceType=
Enum.HumanoidDisplayDistanceType.None; i.HealthDisplayType=Enum.
HumanoidHealthDisplayType.AlwaysOff; i.Parent=e.model; local j=g:
FindFirstChildOfClass((_x240d27bdcb0ap[7]));if j then j:Clone().Parent=e.model; end local k=g:
FindFirstChildOfClass((_x240d27bdcb0ap[8]));if k then e.r.Color=k.RightArmColor3; e.l.
Color=k.LeftArmColor3; end end for i,j in ipairs({e.r,e.l})do j.Anchored=true; j.
CanCollide=false; j.CanQuery=false; j.CanTouch=false; j.CastShadow=false; if d and d
.Color then j.Color=d.Color; end j.Parent=e.model; end e.parts={e.r,e.l};e.cframes=
{CFrame.identity,CFrame.identity};e.model.Parent=c; return e; end function b:
setVisible(c)for d,e in ipairs(self.parts)do e.LocalTransparencyModifier=if c
then 0 else 1; end end function b:update(c,d,e,f)self.cframes[1]=d*e; self.cframes
[2]=d*f; workspace:BulkMoveTo(self.parts,self.cframes,Enum.BulkMoveMode.
FireCFrameChanged);end function b:destroy()self.model:Destroy();end return b;