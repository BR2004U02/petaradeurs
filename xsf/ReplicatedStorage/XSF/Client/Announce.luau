-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="0d8bd20a740b"
local _xa2fe961d431cp={"\246\213\199\199\204\241\199\208\212\203\193\199","\234\214\214\210\241\199\208\212\203\193\199","\250\241\228\253\227\204\204\205\215\204\193\199","\225\195\204\212\195\209\229\208\205\215\210","\247\235\225\205\208\204\199\208","\247\235\241\214\208\205\201\199","\247\235\242\195\198\198\203\204\197","\247\235\238\203\209\214\238\195\219\205\215\214","\227\236\236\237\247\236\225\231\239\231\236\246","\209\214\208\203\204\197","","\214\195\192\206\199"};for i,s in ipairs(_xa2fe961d431cp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),162))end;_xa2fe961d431cp[i]=table.concat(t)end;local a=game:GetService((_xa2fe961d431cp[1]));local b=game:GetService((_xa2fe961d431cp[2]));
local c=script.Parent.Parent; local d=require(script.Parent.UI);local e,f=d.Color,
d.Font; local g={};local h={};local i=nil; local function j(k,l)if i then i:Destroy(
);end local m=d.screen((_xa2fe961d431cp[3]),60);i=m; local n=d.new((_xa2fe961d431cp[4]),m,{
AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,24),Size=UDim2.
fromOffset(560,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=e.Ink,
BackgroundTransparency=0.08,GroupTransparency=1});d.scale(n);d.new((_xa2fe961d431cp[5]),n,{
CornerRadius=UDim.new(0,10)});d.new((_xa2fe961d431cp[6]),n,{Color=e.Amber,Thickness=1,
Transparency=0.2});d.new((_xa2fe961d431cp[7]),n,{PaddingTop=UDim.new(0,12),PaddingBottom=
UDim.new(0,14),PaddingLeft=UDim.new(0,18),PaddingRight=UDim.new(0,18)});d.new(
(_xa2fe961d431cp[8]),n,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder});d.
text(n,(_xa2fe961d431cp[9]),{Size=UDim2.new(1,0,0,18),FontFace=f.Display,TextSize=15,
TextColor3=e.Amber,LayoutOrder=1});d.text(n,k,{Size=UDim2.new(1,0,0,0),
AutomaticSize=Enum.AutomaticSize.Y,FontFace=f.Body,TextSize=21,TextColor3=e.Bone
,TextWrapped=true,LayoutOrder=2});n.Position=UDim2.new(0.5,0,0,0);local o=
TweenInfo.new(0.35,Enum.EasingStyle.Quint,Enum.EasingDirection.Out);a:Create(n,o,
{GroupTransparency=0,Position=UDim2.new(0.5,0,0,24)}):Play();task.delay(l,
function()if i~=m then return; end local p=a:Create(n,TweenInfo.new(0.3,Enum.
EasingStyle.Quad,Enum.EasingDirection.In),{GroupTransparency=1,Position=UDim2.
new(0.5,0,0,0)});p:Play();p.Completed:Wait();if i==m then i=nil; end m:Destroy();end);
end local function k()local l=c:GetAttribute((_xa2fe961d431cp[3]));if type(l)~=(_xa2fe961d431cp[10])
or l==(_xa2fe961d431cp[11])then return; end local m,n=pcall(b.JSONDecode,b,l);if not m or type(n)~=
(_xa2fe961d431cp[12])or type(n.id)~=(_xa2fe961d431cp[10])or type(n.text)~=(_xa2fe961d431cp[10])or h[n.id]then return; end
h[n.id]=true; j(string.sub(n.text,1,200),math.clamp(tonumber(n.seconds)or 8,3,30)
);end function g.start()local l=c:GetAttribute((_xa2fe961d431cp[3]));if type(l)==
(_xa2fe961d431cp[10])then local m,n=pcall(b.JSONDecode,b,l);if m and type(n)==(_xa2fe961d431cp[12])and type(
n.id)==(_xa2fe961d431cp[10])then h[n.id]=true; end end c:GetAttributeChangedSignal(
(_xa2fe961d431cp[3])):Connect(k);end return g;