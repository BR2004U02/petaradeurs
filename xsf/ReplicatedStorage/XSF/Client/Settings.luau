-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="3e158e47b414"
local _x0ba322a573bdp={"\091\103\106\114\110\121\120","\089\098\108\099\127","\127\106\105\103\110","\074\126\127\100","\070\098\101\098\102\106\103","\068\109\109","\092\099\098\127\110","\072\121\100\120\120","\077\126\103\103","\070\100\127\098\100\101\091\121\110\120\110\127","\120\127\121\098\101\108","\073\098\101\111\084","\064\098\127\084","\091\121\110\120\110\127","\095\071\084","\079\100\127","\033",""};for i,s in ipairs(_x0ba322a573bdp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),11))end;_x0ba322a573bdp[i]=table.concat(t)end;local a=game:GetService((_x0ba322a573bdp[1]));local b=require(script.Parent.Parent.Shared.
Config);local c=require(script.Parent.Parent.Shared.Signal);local d=b.Game; local e
={};e.Changed=c.new();local f={FieldOfView=d.Camera.FieldOfView,Sensitivity=d.
Camera.Sensitivity,AimSensitivity=d.Camera.AimSensitivity,GamepadSpeed=d.Camera.
GamepadSpeed,AimAssistStrength=1,CameraTilt=d.Camera.Tilt,CameraBob=d.Camera.Bob
,CameraRecoilKick=d.Camera.RecoilKick,CameraLanding=d.Camera.Landing,
MotionInertia=d.Motion.Inertia,MotionLead=d.Motion.Lead,MotionBob=d.Motion.Bob,
MotionBreath=d.Motion.Breath,ViewmodelSide=d.Camera.ViewmodelSide or(_x0ba322a573bdp[2]),
ThirdPerson=type(d.Camera.ThirdPerson)==(_x0ba322a573bdp[3])and d.Camera.ThirdPerson.Default
==true,AimToggle=d.Controls.AimToggle,SprintToggle=d.Controls.SprintToggle,
LeanToggle=d.Controls.LeanToggle==true,CrouchHoldProne=d.Controls.
CrouchHoldProne~=false,StressEffects=1,LensEffects=true,LowEffects=d.Performance
~=nil and d.Performance.LowEffects==true,Graphics=(_x0ba322a573bdp[4]),MasterVolume=1,HudMode=
(_x0ba322a573bdp[5]),ShowLegs=false,ShowBody=true,Crosshair=false,CrosshairStyle=(d.UI and
type(d.UI.Crosshair)==(_x0ba322a573bdp[3])and d.UI.Crosshair.Default)or(_x0ba322a573bdp[6]),CrosshairColor=
(_x0ba322a573bdp[7]),CrosshairSize=6,CrosshairGap=4,CrosshairThickness=2,CrosshairOpacity=0.9
,CrosshairOutline=true,CrosshairDynamic=true,CrosshairFollow=not(d.UI and type(d
.UI.Crosshair)==(_x0ba322a573bdp[3])and d.UI.Crosshair.FollowGun==false),Hitmarkers=d.Damage.
Hitmarkers==true,HitmarkerStyle=(_x0ba322a573bdp[8]),LowAmmoWarning=true,MotionPreset=(_x0ba322a573bdp[9]),
Touch_FIRE=true,Touch_AIM=true,Touch_RELOAD=true,Touch_JUMP=true,Touch_CROUCH=
true,Touch_SPRINT=true,Touch_SWAP=true,Touch_GEAR=true,Touch_L=true,Touch_R=true
,Touch_MODE=true,Touch_HOTBAR=true,Touch_KIT=true,Touch_MENU=true,Touch_DROP=
true,Touch_LOOK=true,Touch_ZERO=true,Touch_PING=true,AutoFire=false,Gyro=(_x0ba322a573bdp[6]),
GyroSensitivity=1,SwipeHotbar=true,TapAmmoReload=true};local g={Comfort={
CameraTilt=0.15,CameraBob=0.1,CameraRecoilKick=0.45,CameraLanding=0.25,MotionBob
=0.5,MotionBreath=0.4,MotionInertia=0.7,MotionLead=0.7,StressEffects=0.35}};e.
defaults=f; local h=table.clone(f);function e.get(i)local j=h[i];if j==nil then
return f[i];end return j; end function e.set(i,j)if h[i]==j then return; end h[i]=j;
e.Changed:Fire(i,j);if i==(_x0ba322a573bdp[10])then local k=g[j];for l in pairs(g.Comfort
)do local m=if k then k[l]else f[l];if h[l]~=m then h[l]=m; e.Changed:Fire(l,m);end
end end end function e.all()return h; end function e.load(i)if type(i)~=(_x0ba322a573bdp[3])
then return; end for j,k in pairs(i)do if f[j]~=nil and type(k)==type(f[j])then h
[j]=k; elseif type(j)==(_x0ba322a573bdp[11])and(j:sub(1,5)==(_x0ba322a573bdp[12])or j:sub(1,4)==(_x0ba322a573bdp[13])or j:
sub(1,6)==(_x0ba322a573bdp[14])or j:sub(1,3)==(_x0ba322a573bdp[15]))and type(k)==(_x0ba322a573bdp[11])then h[j]=k; end end
if i.Crosshair==true and i.CrosshairStyle==nil then h.CrosshairStyle=(_x0ba322a573bdp[16]);end e.
Changed:Fire((_x0ba322a573bdp[17]),nil);end function e.reset()for i in pairs(h)do if type(i)==
(_x0ba322a573bdp[11])and i:sub(1,5)==(_x0ba322a573bdp[12])then h[i]=(_x0ba322a573bdp[18]);end end h=table.clone(f);e.Changed:
Fire((_x0ba322a573bdp[17]),nil);end return e;