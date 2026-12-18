-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="9d8391160a8c"
local _xacd1d58a20f7p={"\227\202\202","\232\195\216","\239\222\195\223\223","\239\222\195\223\223\140\135\140\200\195\216","\239\197\222\207\192\201","\248","\251\196\197\216\201","\235\222\201\201\194","\239\213\205\194","\245\201\192\192\195\219","\254\201\200","\252\197\194\199","\216\205\206\192\201","\234\222\205\193\201","\249\229\239\195\222\194\201\222","\249\229\255\216\222\195\199\201","\227\217\216\192\197\194\201","\254\197\194\203","\224\197\194\201","\239\222\195\223\223\196\205\197\222\255\216\213\192\201","\239\222\195\223\223\196\205\197\222\255\197\214\201","\239\222\195\223\223\196\205\197\222\235\205\220","\239\222\195\223\223\196\205\197\222\248\196\197\207\199\194\201\223\223","\239\222\195\223\223\196\205\197\222\239\195\192\195\222","\239\222\195\223\223\196\205\197\222\227\220\205\207\197\216\213","\239\222\195\223\223\196\205\197\222\227\217\216\192\197\194\201","\248\195\220"};for i,s in ipairs(_xacd1d58a20f7p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),172))end;_xacd1d58a20f7p[i]=table.concat(t)end;local a=require(script.Parent.Parent.Shared.Config);local b=require(script.Parent
.Settings);local c=require(script.Parent.UI);local d={};d.STYLES={(_xacd1d58a20f7p[1]),(_xacd1d58a20f7p[2]),
(_xacd1d58a20f7p[3]),(_xacd1d58a20f7p[4]),(_xacd1d58a20f7p[5]),(_xacd1d58a20f7p[6])};d.COLORS={White=Color3.fromRGB(245,245,240),
Green=Color3.fromRGB(80,255,110),Cyan=Color3.fromRGB(80,240,255),Yellow=Color3.
fromRGB(255,232,64),Red=Color3.fromRGB(255,72,72),Pink=Color3.fromRGB(255,100,
215)};d.COLOR_NAMES={(_xacd1d58a20f7p[7]),(_xacd1d58a20f7p[8]),(_xacd1d58a20f7p[9]),(_xacd1d58a20f7p[10]),(_xacd1d58a20f7p[11]),(_xacd1d58a20f7p[12])};function d.
allowed()local e=(a.Game.UI or{}).Crosshair; return not(type(e)==(_xacd1d58a20f7p[13])and e.
Allowed==false);end local e={Top=Vector2.new(0,-1),Bottom=Vector2.new(0,1),Left=
Vector2.new(-1,0),Right=Vector2.new(1,0)};function d.build(f)local g={};local h={};
local function i(j,k)local l=(f:FindFirstChild(j));if not l then local m=(c.new(
(_xacd1d58a20f7p[14]),f,{Name=j,AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0}));if k then
c.new((_xacd1d58a20f7p[15]),m,{CornerRadius=UDim.new(1,0)});end c.new((_xacd1d58a20f7p[16]),m,{Name=
(_xacd1d58a20f7p[17]),Color=Color3.new(0,0,0),Thickness=1,Transparency=0.35,ApplyStrokeMode=
Enum.ApplyStrokeMode.Border});l=m; end local m=(l):FindFirstChild((_xacd1d58a20f7p[17]));if m
and m:IsA((_xacd1d58a20f7p[16]))then table.insert(h,m);end g[j]=l; return l; end for j in
pairs(e)do i(j,false);end i((_xacd1d58a20f7p[2]),true);local j=(f:FindFirstChild((_xacd1d58a20f7p[18])));if not j
then local k=(c.new((_xacd1d58a20f7p[14]),f,{Name=(_xacd1d58a20f7p[18]),AnchorPoint=Vector2.new(0.5,0.5),
BackgroundTransparency=1,Position=UDim2.fromScale(0.5,0.5)}));c.new((_xacd1d58a20f7p[15]),k,
{CornerRadius=UDim.new(1,0)});c.new((_xacd1d58a20f7p[16]),k,{Name=(_xacd1d58a20f7p[19]),Thickness=2});j=k;
end local k=((j):FindFirstChild((_xacd1d58a20f7p[19])));local l=0; local m,n,o,p=(_xacd1d58a20f7p[1]),6,4,2;
local function q()local r=o+l; for s,t in pairs(e)do local u=g[s];local v=t.Y==0; u
.Size=if v then UDim2.fromOffset(n,p)else UDim2.fromOffset(p,n);local w=r+n/2; u.
Position=UDim2.new(0.5,t.X*w,0.5,t.Y*w);end local s=math.max(r,2)*2+p+4;(j).Size=
UDim2.fromOffset(s,s);end local function r()m=b.get((_xacd1d58a20f7p[20]));if not d.
allowed()or not table.find(d.STYLES,m)then m=(_xacd1d58a20f7p[1]);end n=b.get((_xacd1d58a20f7p[21]));o=
b.get((_xacd1d58a20f7p[22]));p=b.get((_xacd1d58a20f7p[23]));local s=d.COLORS[b.get(
(_xacd1d58a20f7p[24]))]or d.COLORS.White; local t=1-math.clamp(b.get(
(_xacd1d58a20f7p[25])),0,1);local u=b.get((_xacd1d58a20f7p[26]))==true; local v=m==
(_xacd1d58a20f7p[3])or m==(_xacd1d58a20f7p[4])or m==(_xacd1d58a20f7p[6]);for w,x in pairs(g)do x.BackgroundColor3=s; x.
BackgroundTransparency=t; if w==(_xacd1d58a20f7p[2])then x.Visible=m==(_xacd1d58a20f7p[2])or m==(_xacd1d58a20f7p[4])or
m==(_xacd1d58a20f7p[5]);local y=math.max(p+1,3);x.Size=UDim2.fromOffset(y,y);x.Position=UDim2.
fromScale(0.5,0.5);else x.Visible=v and not(m==(_xacd1d58a20f7p[6])and w==(_xacd1d58a20f7p[27]));end end for w,x in
ipairs(h)do x.Enabled=u; x.Transparency=math.max(t,0.35);end j.Visible=m==(_xacd1d58a20f7p[5]);
if k then k.Color=s; k.Thickness=math.max(1,p-0.5);k.Transparency=t; end q();end
local function s(t)if math.abs(t-l)<0.25 then return; end l=t; if m~=(_xacd1d58a20f7p[1])and m~=
(_xacd1d58a20f7p[2])then q();end end r();return{root=f,apply=r,setOpen=s};end return d;