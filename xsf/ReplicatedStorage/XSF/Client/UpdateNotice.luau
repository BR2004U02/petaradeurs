-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="fd56377fa31f"
local _x4c9b5905ae1ap={"\030\057\034\031\041\062\058\037\047\041","\028\032\045\053\041\062\063","\028\032\045\053\041\062\011\057\037","\020\031\010\019\025\060\040\045\056\041","\010\062\045\033\041","\025\005\031\056\062\035\039\041","\020\031\010\108\025\028\008\013\024\009\108\013\026\013\005\000\013\014\000\009","\024\036\037\063\108\047\035\060\053\108\037\063\108\020\031\010\108\105\063\098\108\024\036\041\108\032\045\056\041\063\056\108\037\063\108\105\063\098\108\011\041\056\108\037\056\108\042\062\035\033\108\052\063\042\063\036\035\035\056\041\062\098\047\035\033","\024\036\037\063\108\034\035\056\041\108\035\034\032\053\108\063\036\035\059\063\108\037\034\108\030\035\046\032\035\052\108\031\056\057\040\037\035\096\108\034\041\058\041\062\108\056\035\108\060\032\045\053\041\062\063\108\037\034\108\043\045\033\041\098","\024\041\052\056\014\057\056\056\035\034","\020","\020\031\010\019\000\045\056\041\063\056","\063\056\062\037\034\043"};for i,s in ipairs(_x4c9b5905ae1ap)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),76))end;_x4c9b5905ae1ap[i]=table.concat(t)end;local a=game:GetService((_x4c9b5905ae1ap[1]));local b=game:GetService((_x4c9b5905ae1ap[2]));local c=
script.Parent.Parent; local d=require(script.Parent.UI);local e,f=d.Color,d.Font;
local g={};local function h(i)local j=b.LocalPlayer:WaitForChild((_x4c9b5905ae1ap[3]));if j
:FindFirstChild((_x4c9b5905ae1ap[4]))then return; end local k=d.screen((_x4c9b5905ae1ap[4]),50);
local l=d.new((_x4c9b5905ae1ap[5]),k,{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0
,0,70),Size=UDim2.fromOffset(460,118),BackgroundColor3=e.Ink,
BackgroundTransparency=0.05});d.scale(l);d.new((_x4c9b5905ae1ap[6]),l,{Color=e.Amber,
Thickness=1});d.text(l,(_x4c9b5905ae1ap[7]),{Position=UDim2.fromOffset(18,12),
Size=UDim2.new(1,-60,0,20),FontFace=f.Display,TextSize=17,TextColor3=e.Amber});d.
text(l,((_x4c9b5905ae1ap[8])):
format(require(c.Version),i),{Position=UDim2.fromOffset(18,38),Size=UDim2.new(1,
-36,0,40),FontFace=f.Body,TextSize=15,TextWrapped=true});d.text(l,
(_x4c9b5905ae1ap[9]),{Position=
UDim2.fromOffset(18,84),Size=UDim2.new(1,-36,0,20),FontFace=f.Body,TextSize=12,
TextColor3=e.Faint});local m=d.new((_x4c9b5905ae1ap[10]),l,{AnchorPoint=Vector2.new(1,0),
Position=UDim2.new(1,-10,0,10),Size=UDim2.fromOffset(28,28),Text=(_x4c9b5905ae1ap[11]),FontFace=f.
Display,TextSize=16,TextColor3=e.Bone,BackgroundColor3=e.Panel,AutoButtonColor=
true});m.Activated:Connect(function()k:Destroy();end);end function g.start()if not
a:IsStudio()then return; end local function i()local j=c:GetAttribute(
(_x4c9b5905ae1ap[12]));if type(j)==(_x4c9b5905ae1ap[13])then h(j);end end c:GetAttributeChangedSignal(
(_x4c9b5905ae1ap[12])):Connect(i);i();end return g;