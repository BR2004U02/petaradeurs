-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="ee1900e60ae3"
local _x763e69392ea8p={"\036\003\024\037\019\004\000\031\021\019","\062\019\023\018","\046\037\048\041\050\019\023\002\030","\048\023\018\019","\048\004\023\027\019","\002\030\019\086\016\023\018\019\086\002\025\086\020\026\023\021\029","\049\003\031\057\020\028\019\021\002","\034\019\014\002\058\023\020\019\026","\034\019\014\002\052\003\002\002\025\024","\063\027\023\017\019\058\023\020\019\026","\063\027\023\017\019\052\003\002\002\025\024","\038\026\023\015\019\004\005"};for i,s in ipairs(_x763e69392ea8p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),118))end;_x763e69392ea8p[i]=table.concat(t)end;local a=game:GetService((_x763e69392ea8p[1]));local b=require(script.Parent.UI);local c=
require(script.Parent.CameraController);local d={};local e=nil; function d.start(f)
d.client=f; end local function f(g)if e then e:Disconnect();end e=nil; if g then g:
Destroy();end end function d.begin(g)local h=(g:FindFirstChild((_x763e69392ea8p[2])));local i=
workspace.CurrentCamera; c.enabled=false; if not h then return; end local j=b.
screen((_x763e69392ea8p[3]),50);local k=b.part(j,(_x763e69392ea8p[4]),(_x763e69392ea8p[5]),{Size=UDim2.fromScale(1,1)
,BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1},
(_x763e69392ea8p[6]));k.BackgroundTransparency=1; local l={};for m,n in ipairs(j:
GetDescendants())do if n~=k and n:IsA((_x763e69392ea8p[7]))then l[n]=0; if n:IsA(
(_x763e69392ea8p[8]))or n:IsA((_x763e69392ea8p[9]))then(n).TextTransparency=1; end if n:IsA(
(_x763e69392ea8p[10]))or n:IsA((_x763e69392ea8p[11]))then(n).ImageTransparency=1; end end end b.
ready((_x763e69392ea8p[3]));local m=i.CFrame; local n=h.CFrame:ToObjectSpace(m);local o=0; f(
nil);e=a.RenderStepped:Connect(function(p)o+=p; if not h.Parent then f(j);return;
end i.CameraType=Enum.CameraType.Scriptable; local q=h.CFrame*n; i.CFrame=m:Lerp(q
,math.clamp(o/0.35,0,1));local r=math.clamp((o-1.8)/1.5,0,1);k.
BackgroundTransparency=1-r; for s in pairs(l)do if s:IsA((_x763e69392ea8p[8]))or s:IsA(
(_x763e69392ea8p[9]))then(s).TextTransparency=1-r; end if s:IsA((_x763e69392ea8p[10]))or s:IsA(
(_x763e69392ea8p[11]))then(s).ImageTransparency=1-r; end end end);g.AncestryChanged:
Connect(function(p,q)if not q then f(j);end end);local p=game:GetService((_x763e69392ea8p[12])
).LocalPlayer; local q; q=p.CharacterAdded:Connect(function()q:Disconnect();f(j);end
);end return d;