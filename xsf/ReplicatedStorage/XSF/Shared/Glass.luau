-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="f36b9d4511db"
local _x971f57895d63p={"\197\226\249\196\242\229\225\254\244\242","\211\242\245\229\254\228","\196\242\229\225\242\229\196\244\229\254\231\227\196\242\229\225\254\244\242","\207\196\209","\227\246\245\251\242","\228\227\229\254\249\240","\208\251\246\228\228","","\213\246\228\242\199\246\229\227","\207\196\209\200\208\251\246\228\228","\217\248\229\250\246\251","\213\226\251\251\242\227\231\229\248\248\241","\207\196\209\200\208\251\246\228\228\213\229\248\252\242\249","\207\196\209\200\208\251\246\228\228\192\246\228","\178\240\187\178\228\187\178\228\187\178\228","\201\191\204\201\187\202\188\190\187\191\178\246\188\190\187\191\178\246\188\190\187\191\178\246\188\190\179","\227\229\226\242","\207\196\209\200\208\251\246\228\228\223\254\227\228","\207\196\209\200\208\251\246\228\228\219\246\228\227","\207\196\209\200\219\248\244\246\251","\209\248\251\243\242\229","\193\242\244\227\248\229\164","\192\242\243\240\242\199\246\229\227","\196\255\246\229\243","\201\204\201\187\202\188"};for i,s in ipairs(_x971f57895d63p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),151))end;_x971f57895d63p[i]=table.concat(t)end;local a=game:GetService((_x971f57895d63p[1]));local b=game:GetService((_x971f57895d63p[2]));local c=
require(script.Parent.Config);local d={};local e,f; if a:IsServer()then local g=
game:GetService((_x971f57895d63p[3])):WaitForChild((_x971f57895d63p[4]));f=require(g.Perf);e=
require(g.License);f.fingerprints.Glass=_xsfBuildFingerprint; end local function g
()if not a:IsServer()or type(e)~=(_x971f57895d63p[5])or e.ok~=true or type(e.key)~=(_x971f57895d63p[6])
then return false; end local h=e.receipt; local i=f.grants.Glass; return type(h)==
(_x971f57895d63p[5])and type(i)==(_x971f57895d63p[5])and i.receipt==h and i.module==(_x971f57895d63p[7])and i.gameId==
game.GameId and h.gameId==game.GameId and h.job==(game.JobId or(_x971f57895d63p[8]))and type(h.
nonce)==(_x971f57895d63p[6])and#h.nonce>=16 and i.nonce==h.nonce and h.key==e.key; end local 
function h()return c.Game.Glass or{};end function d.kind(i)if not i:IsA(
(_x971f57895d63p[9]))then return nil; end local j=h();if j.Enabled==false then return nil;
end local k=i:GetAttribute((_x971f57895d63p[10]));if k==(_x971f57895d63p[11])or k==(_x971f57895d63p[12])then
return k; end if k~=nil then return nil; end if j.AutoDetect~=false and i.Material
==Enum.Material.Glass and i.Anchored then local l=i.Size; if math.min(l.X,l.Y,l.Z
)<=1.2 and math.max(l.X,l.Y,l.Z)>=1.5 then return(_x971f57895d63p[11]);end end return nil; end
function d.cost(i)local j=d.kind(i);if j==(_x971f57895d63p[12])then return 1000; end
return nil; end local i={};local function j(k)if not g()or not d.kind(k)or not k.
Parent then return; end if k:GetAttribute((_x971f57895d63p[13]))then return; end k:
SetAttribute((_x971f57895d63p[14]),string.format((_x971f57895d63p[15]),k.Transparency,tostring(
k.CanCollide),tostring(k.CanQuery),tostring(k.CanTouch)));k:SetAttribute(
(_x971f57895d63p[13]),true);k.Transparency=1; k.CanCollide=false; k.CanQuery=false; k.
CanTouch=false; local l=tonumber(h().Respawn)or 90; if l>0 then i[k]=os.clock()+l;
end end local function k(l)if not a:IsServer()then return; end i[l]=nil; local m=l
:GetAttribute((_x971f57895d63p[14]));if type(m)==(_x971f57895d63p[6])then local n,o,p,q=string.
match(m,(_x971f57895d63p[16]));l.Transparency=tonumber(n)or 0.5; l.
CanCollide=o==(_x971f57895d63p[17]);l.CanQuery=p==(_x971f57895d63p[17]);l.CanTouch=q==(_x971f57895d63p[17]);end l:SetAttribute(
(_x971f57895d63p[14]),nil);l:SetAttribute((_x971f57895d63p[18]),nil);l:SetAttribute(
(_x971f57895d63p[13]),nil);end d.repair=k; function d.hit(l,m)if not g()then return;
end local n=d.kind(l);if not n then return; end local o=l; if o:GetAttribute(
(_x971f57895d63p[13]))then return; end local p=(tonumber(o:GetAttribute(
(_x971f57895d63p[18])))or 0)+1; o:SetAttribute((_x971f57895d63p[18]),p);o:SetAttribute(
(_x971f57895d63p[19]),m);local q=h();local r=if n==(_x971f57895d63p[11])then(tonumber(q.NormalHits)or
1)else(tonumber(q.BulletproofHits)or 0);if r>0 and p>=r then task.defer(j,o);end
end local l=OverlapParams.new();function d.blast(m,n)if not g()or h().Enabled==
false then return; end local o=n or tonumber(h().BlastRadius)or 14; if o<=0 then
return; end for p,q in ipairs(workspace:GetPartBoundsInRadius(m,o,l))do if d.
kind(q)==(_x971f57895d63p[11])then q:SetAttribute((_x971f57895d63p[19]),m);j(q);end end end if a:
IsServer()then task.spawn(function()while true do task.wait(1);local m=os.clock();
for n,o in pairs(i)do if not n.Parent then i[n]=nil; elseif m>=o then k(n);end end
end end);end local m={};local n=nil; local function o(p)local q=n; if not q then
local r=workspace:FindFirstChild((_x971f57895d63p[20]))or Instance.new((_x971f57895d63p[21]));r.Name=
(_x971f57895d63p[20]);r.Parent=workspace; q=r; n=q; end local r,s=p.CFrame,p.Size; local t=p:
GetAttribute((_x971f57895d63p[19]));local u=if typeof(t)==(_x971f57895d63p[22])then t else r.
Position; local v=false; pcall(function()local w=require(script.Parent.Parent.
Client.Effects);v=w.isLow();w.clearMarksOn(p);end);local w=s.X*s.Y+s.Y*s.Z+s.X*s.Z;
local x=math.clamp(math.floor(w/2),8,if v then 8 else 30);local y=math.min(s.X,s.
Y,s.Z);for z=1,x do local A=Vector3.new((math.random()-0.5)*s.X,(math.random()-
0.5)*s.Y,(math.random()-0.5)*s.Z);local B=Instance.new((_x971f57895d63p[23]));B.Name=(_x971f57895d63p[24]);
local C,D=0.25+math.random()*0.7,0.25+math.random()*0.7; B.Size=Vector3.new(math.
max(y,0.05),C,D);B.Color=p.Color; B.Material=Enum.Material.Glass; B.Transparency=
math.clamp(p:GetAttribute((_x971f57895d63p[14]))and tonumber(string.match(tostring(p:
GetAttribute((_x971f57895d63p[14]))),(_x971f57895d63p[25])))or 0.5,0.2,0.8);B.CanQuery=false; B.
CanTouch=false; B.CastShadow=false; local E=r*CFrame.new(A);B.CFrame=E*CFrame.
Angles(math.random()*6.28,math.random()*6.28,math.random()*6.28);B.Parent=q; local
F=(E.Position-u);local G=if F.Magnitude>0.01 then F.Unit else r.LookVector; B.
AssemblyLinearVelocity=G*(4+math.random()*10)+Vector3.new(0,math.random()*3,0);B.
AssemblyAngularVelocity=Vector3.new(math.random(-12,12),math.random(-12,12),math
.random(-12,12));b:AddItem(B,3+math.random()*2);end local z=tonumber(h().SoundId);
if z and z>0 then pcall(function()require(script.Parent.Parent.Client.Audio).
play({Id=z,Volume=0.8,Pitch=0.92+math.random()*0.16},r.Position,{rolloff=120});
end);end end local function p(q)if not q:IsA((_x971f57895d63p[9]))or m[q]then return; end if
not d.kind(q)then return; end m[q]=true; q:GetAttributeChangedSignal(
(_x971f57895d63p[13])):Connect(function()if q:GetAttribute((_x971f57895d63p[13]))==true
then o(q);end end);q.AncestryChanged:Connect(function(r,s)if not s then m[q]=nil;
end end);end local q=false; function d.startClient()if q or not a:IsClient()then
return; end q=true; task.spawn(function()local r=0; for s,t in ipairs(workspace:
GetDescendants())do p(t);r+=1; if r%4000==0 then task.wait();end end end);workspace.
DescendantAdded:Connect(p);end return d;