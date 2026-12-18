-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="8b18484aca64"
local _x9b068c372009p={"\245\238\246\249\254\233","\195\200\221\196\203\254\245\254\239\233\250\239\242\244\245\216\244\232\239","\217\250\232\254\203\250\233\239","\214\244\255\254\247","\211\238\246\250\245\244\242\255"};for i,s in ipairs(_x9b068c372009p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),155))end;_x9b068c372009p[i]=table.concat(t)end;local a=require(script.Parent.Config);local b=require(script.Parent.Glass);local c
={};local d={[Enum.Material.Glass]=0.15,[Enum.Material.ForceField]=0,[Enum.
Material.Fabric]=0.2,[Enum.Material.Plastic]=0.55,[Enum.Material.SmoothPlastic]=
0.55,[Enum.Material.Wood]=0.6,[Enum.Material.WoodPlanks]=0.6,[Enum.Material.
Cardboard]=0.25,[Enum.Material.Ice]=0.9,[Enum.Material.Grass]=3,[Enum.Material.
Sand]=4,[Enum.Material.Ground]=4,[Enum.Material.Brick]=2.4,[Enum.Material.
Concrete]=2.8,[Enum.Material.Cobblestone]=3,[Enum.Material.Granite]=3.5,[Enum.
Material.Marble]=3.5,[Enum.Material.Slate]=3.2,[Enum.Material.Rock]=4,[Enum.
Material.Metal]=3.2,[Enum.Material.DiamondPlate]=4,[Enum.Material.CorrodedMetal]
=2.6,[Enum.Material.Foil]=0.4};c.MaterialCost=d; local e={Pistol=0.45,SMG=0.55,
Rifle=1.3,DMR=1.8,Sniper=2.4,Shotgun=0.35};function c.penetration(f)return f.Fire
.Penetration or e[f.Class]or 1; end function c.directions(f,g,h)local i=f.Fire;
local j=Random.new(h);local k=table.create(i.Pellets);local l=CFrame.lookAt(
Vector3.zero,g);for m=1,i.Pellets do local n=math.rad(i.Dispersion+(if i.Pellets>
1 then i.PelletSpread else 0));local o=n*math.sqrt(j:NextNumber());local p=j:
NextNumber()*math.pi*2; k[m]=(l*CFrame.Angles(math.sin(p)*o,math.cos(p)*o,0)).
LookVector; end return k; end function c.new(f,g,h,i,j)local k=a.Game.Ballistics.
StudsPerMeter; local l=c.penetration(f)*(j or 1);local m=(f.Fire and f.Fire.
MaxRange)or a.Game.Ballistics.MaxRange; if type(m)~=(_x9b068c372009p[1])or m<=0 then m=nil;
end return{maxDist=m,pos=g,vel=h.Unit*f.Fire.MuzzleVelocity*k*(i or 1),t=0,power
=l,power0=l,alive=true,dist=0,last=nil};end local f=RaycastParams.new();f.
FilterType=Enum.RaycastFilterType.Include; local function g(h,i)local j=(h):
GetAttribute((_x9b068c372009p[2]));if type(j)==(_x9b068c372009p[1])then return j; end local k
=b.cost(h);if k then return k; end return d[i]or 2; end function c.step(h,i,j,k,l)
local m=a.Game.Ballistics; local n=m.Gravity*m.StudsPerMeter; local o=h.pos; local
p=h.vel; local q=o+p*i+Vector3.new(0,-0.5*n*i*i,0);h.vel=p+Vector3.new(0,-n*i,0);h.
t+=i; local r=(h).maxDist; local s=false; if r then local t=r-h.dist; local u=q-o; if
t<=0 then h.alive=false; return o,o; elseif u.Magnitude>t then q=o+u.Unit*t; s=true;
end end local t=o; local u=0; while u<6 do u+=1; local v=q-t; if v.Magnitude<1e-3
then break; end local w=workspace:Raycast(t,v,j);if not w then break; end local x=
k(w,h,false);if x then h.alive=false; h.pos=w.Position; h.dist+=(w.Position-o).
Magnitude; return o,w.Position; end local y=w.Instance; local z=v.Unit; local A=-z:
Dot(w.Normal);local B=(d[w.Material]or 2)>=2.4; local C=math.clamp(0.14+0.1/math.
max((h).power0 or 1,0.3),0.14,0.38);if B and A<C and not h.bounced and m.Ricochet
~=false then h.bounced=true; local D=z-2*z:Dot(w.Normal)*w.Normal; h.vel=D.Unit*h.
vel.Magnitude*0.45; h.power*=0.4; h.ricochet=w.Position; k(w,h,true);h.pos=w.
Position+w.Normal*0.02; h.dist+=(w.Position-o).Magnitude; return o,w.Position; end
f.FilterDescendantsInstances={y};local D=w.Position+z*6; local E=workspace:
Raycast(D,w.Position-D,f);local F=if E then(E.Position-w.Position).Magnitude else
6; local G=F*g(y,w.Material);if G>=h.power or not E or m.Penetration==false then h
.alive=false; h.pos=w.Position; h.dist+=(w.Position-o).Magnitude; return o,w.
Position; end h.power-=G; h.vel*=math.clamp(1-G*0.35,0.3,1);k(w,h,true);if l then l(
E,z);end t=E.Position+z*0.02; end h.pos=q; h.dist+=(q-o).Magnitude; if s or h.t>m.
MaxLife or q.Y<workspace.FallenPartsDestroyHeight then h.alive=false; end return
o,q; end function c.push(h,i)local j=h.Instance; if not j:IsA((_x9b068c372009p[3]))or j.
Anchored then return; end local k=j:FindFirstAncestorOfClass((_x9b068c372009p[4]));if k and k:
FindFirstChildOfClass((_x9b068c372009p[5]))then return; end local l=j.AssemblyMass; if l<=0
or l>1500 or i.vel.Magnitude<1 then return; end local m=math.clamp(((i).power0 or
1),0.4,2.5);local n=math.clamp(16*m/math.sqrt(l),0.3,20);pcall(function()j:
ApplyImpulseAtPosition(i.vel.Unit*n*l,h.Position);end);end function c.falloff(h,i)
local j=h.Damage; local k,l=j.FalloffStart,j.FalloffEnd; if i<=k then return 1; end
if i>=l then return j.MinMultiplier; end return 1-(1-j.MinMultiplier)*(i-k)/(l-k);
end return c;