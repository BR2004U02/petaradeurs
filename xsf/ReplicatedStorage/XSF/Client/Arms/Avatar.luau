-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="3fee24993295"
local _xbd0b737ab4dfp={"\237\209\220\196\216\207\206","\239\212\218\213\201\232\205\205\216\207\252\207\208","\239\212\218\213\201\241\210\202\216\207\252\207\208","\239\212\218\213\201\245\220\211\217","\241\216\219\201\232\205\205\216\207\252\207\208","\241\216\219\201\241\210\202\216\207\252\207\208","\241\216\219\201\245\220\211\217","\239\212\218\213\201\157\252\207\208","\241\216\219\201\157\252\207\208","\247\210\212\211\201\244\211\206\201\220\211\222\216","\254\210\211\206\201\207\220\212\211\201","\252\201\201\220\222\213\208\216\211\201","\241\200\220\238\210\200\207\222\216\254\210\211\201\220\212\211\216\207","\238\210\200\211\217","\234\207\220\205\233\220\207\218\216\201","\234\207\220\205\241\220\196\216\207","\255\210\217\196\254\210\209\210\207\206","\239","\240\210\217\216\209","\229\238\251\252\207\208\206","\245\200\208\220\211\210\212\217","\238\213\212\207\201","\241","\255\220\206\216\237\220\207\201","\254\210\209\210\207\142","\232\205\205\216\207"};for i,s in ipairs(_xbd0b737ab4dfp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),189))end;_xbd0b737ab4dfp[i]=table.concat(t)end;local a=game:GetService((_xbd0b737ab4dfp[1]));local b={};b.__index=b; local c={R={
(_xbd0b737ab4dfp[2]),(_xbd0b737ab4dfp[3]),(_xbd0b737ab4dfp[4])},L={(_xbd0b737ab4dfp[5]),(_xbd0b737ab4dfp[6]),
(_xbd0b737ab4dfp[7])}};local d={R={(_xbd0b737ab4dfp[8])},L={(_xbd0b737ab4dfp[9])}};local function e(f)for g,h
in f:GetDescendants()do if h:IsA((_xbd0b737ab4dfp[10]))or h:IsA((_xbd0b737ab4dfp[11]))or h:IsA(
(_xbd0b737ab4dfp[12]))or h:IsA((_xbd0b737ab4dfp[13]))or h:IsA((_xbd0b737ab4dfp[14]))or h:IsA(
(_xbd0b737ab4dfp[15]))or h:IsA((_xbd0b737ab4dfp[16]))then h:Destroy();end end f.Anchored=true; f.
CanCollide=false; f.CanQuery=false; f.CanTouch=false; f.CastShadow=false; f.Massless
=true; f.Transparency=0; end local function f(g,h)local i=g and g:
FindFirstChildOfClass((_xbd0b737ab4dfp[17]));if i then return if h==(_xbd0b737ab4dfp[18])then i.
RightArmColor3 else i.LeftArmColor3; end return Color3.fromRGB(234,184,146);end
function b.new(g,h)h=h or{};local i=setmetatable({},b);local j=a.LocalPlayer and a
.LocalPlayer.Character; i.model=Instance.new((_xbd0b737ab4dfp[19]));i.model.Name=(_xbd0b737ab4dfp[20]);local
k=Instance.new((_xbd0b737ab4dfp[21]));k.DisplayDistanceType=Enum.HumanoidDisplayDistanceType
.None; k.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff; local l=j and
j:FindFirstChildOfClass((_xbd0b737ab4dfp[21]));k.RigType=if l then l.RigType else Enum.
HumanoidRigType.R6; k.Parent=i.model; if j and h.PlayerClothing~=false then local
m=j:FindFirstChildOfClass((_xbd0b737ab4dfp[22]));if m then m:Clone().Parent=i.model; end local n
=j:FindFirstChildOfClass((_xbd0b737ab4dfp[17]));if n then n:Clone().Parent=i.model; end end
i.sides={};i.parts={};i.cframes={};local m=if k.RigType==Enum.HumanoidRigType.R15
then c else d; local n=script.Parent.Parent.Parent.Assets.ArmModel.Arms; for o,p
in{(_xbd0b737ab4dfp[18]),(_xbd0b737ab4dfp[23])}do local q=n[if p==(_xbd0b737ab4dfp[18])then(_xbd0b737ab4dfp[8])else(_xbd0b737ab4dfp[9])];local r={};local s
=j~=nil; for t,u in m[p]do local v=j and j:FindFirstChild(u);if not(v and v:IsA(
(_xbd0b737ab4dfp[24])))then s=false; break; end end if s then for t,u in m[p]do local v=((j):
FindFirstChild(u):Clone());e(v);if h.PlayerClothing==false then v.Color=f(nil,p);
end if typeof(h.SleeveColor)==(_xbd0b737ab4dfp[25])and u:find((_xbd0b737ab4dfp[26]))then v.Color=h.
SleeveColor; end v.Parent=i.model; table.insert(r,v);end else local t=q:Clone();e(t);
t.Color=f(j,p);t.Parent=i.model; table.insert(r,t);end local t=0; for u,v in r do t=
math.max(t,v.Size.X,v.Size.Z);end local u=math.min(q.Size.X/math.max(t,0.01),1);
local v={};local w=0; for x=#r,1,-1 do local y=r[x];y.Size*=u; local z=y.Size.Y; v[x]
=CFrame.new(0,-q.Size.Y/2+w+z/2,0);w+=z; end for x,y in r do table.insert(i.parts,
y);table.insert(i.cframes,CFrame.identity);end i.sides[p]={list=r,offs=v};end i.
model.Parent=g; return i; end function b:setVisible(g)for h,i in ipairs(self.parts
)do i.LocalTransparencyModifier=if g then 0 else 1; end end function b:update(g,h
,i,j)local k=0; for l,m in{(_xbd0b737ab4dfp[18]),(_xbd0b737ab4dfp[23])}do local n=self.sides[m];local o=h*(if m==(_xbd0b737ab4dfp[18])
then i else j);for p=1,#n.list do k+=1; self.cframes[k]=o*n.offs[p];end end
workspace:BulkMoveTo(self.parts,self.cframes,Enum.BulkMoveMode.FireCFrameChanged
);end function b:destroy()self.model:Destroy();end return b;