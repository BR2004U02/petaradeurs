-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="34aa1627c77c"
local _x843d4c02e11ep={"\214\241\234\215\225\246\242\237\231\225","\214\225\233\235\240\225\193\242\225\234\240","\209\234\246\225\232\237\229\230\232\225\214\225\233\235\240\225\193\242\225\234\240","\214\225\233\235\240\225\194\241\234\231\240\237\235\234","\202\225\240","\194\235\232\224\225\246","\223\220\215\194\217\164\233\237\247\247\237\234\227\164\246\225\233\235\240\225\164"};for i,s in ipairs(_x843d4c02e11ep)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),132))end;_x843d4c02e11ep[i]=table.concat(t)end;local a=game:GetService((_x843d4c02e11ep[1]));local b={Equip=(_x843d4c02e11ep[2]),Fire=
(_x843d4c02e11ep[2]),Reload=(_x843d4c02e11ep[2]),State=(_x843d4c02e11ep[3]),FireMode=
(_x843d4c02e11ep[2]),Revive=(_x843d4c02e11ep[2]),Settings=(_x843d4c02e11ep[4]),Customize=
(_x843d4c02e11ep[4]),Shot=(_x843d4c02e11ep[3]),Hit=(_x843d4c02e11ep[2]),Hurt=
(_x843d4c02e11ep[2]),Ammo=(_x843d4c02e11ep[2]),Inventory=(_x843d4c02e11ep[2]),Downed=(_x843d4c02e11ep[2]),
Blast=(_x843d4c02e11ep[2]),Poses=(_x843d4c02e11ep[3]),Throw=(_x843d4c02e11ep[2]),Melee=
(_x843d4c02e11ep[2]),Detonate=(_x843d4c02e11ep[2]),Drop=(_x843d4c02e11ep[2]),Report=(_x843d4c02e11ep[2]),
Ping=(_x843d4c02e11ep[2])};local c={};local d; if a:IsServer()then d=(script.Parent.Parent
:FindFirstChild((_x843d4c02e11ep[5])))or Instance.new((_x843d4c02e11ep[6]));d.Name=(_x843d4c02e11ep[5]);for e,f in pairs(b)
do if not d:FindFirstChild(e)then local g=Instance.new(f);g.Name=e; g.Parent=d; end
end d.Parent=script.Parent.Parent; else d=(script.Parent.Parent:WaitForChild(
(_x843d4c02e11ep[5])));end setmetatable(c,{__index=function(e,f)local g=d:FindFirstChild(f)or d:
WaitForChild(f,10);if not g then error((_x843d4c02e11ep[7])..tostring(f));end
rawset(c,f,g);return g; end});return c;