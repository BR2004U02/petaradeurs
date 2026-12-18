-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="2a94e61f018b"
local _xe5c13fcf24fcp={"\181\132\151\145","\178\128\137\129","\181\132\137\136","\181\132\129","\167\132\134\142","\174\139\144\134\142\137\128\150","\163","\175","\177\141\144\136\135\212","\177\141\144\136\135\175","\177\141\144\136\135\215","\177\141\144\136\135\177","\168\138\129\128\137","\189\182\163\164\151\136\150","\183","\169","\176\149\149\128\151","\182\141\138\144\137\129\128\151","\160\137\135\138\146","\163\138\151\128","\166\144\131\131","\178\151\140\150\145","\167\132\150\128\181\132\151\145"};for i,s in ipairs(_xe5c13fcf24fcp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),229))end;_xe5c13fcf24fcp[i]=table.concat(t)end;local a={};a.__index=a; local b=CFrame.Angles(0,math.pi/2,0);local c=math.pi/2;
local d={Sleeve=Color3.fromRGB(104,98,80),SleeveDark=Color3.fromRGB(78,74,60),
Glove=Color3.fromRGB(34,34,36),GlovePad=Color3.fromRGB(56,55,52),SleeveMaterial=
Enum.Material.Fabric,GloveMaterial=Enum.Material.Fabric};local e={{z=-0.105,len={
0.13,0.09,0.075},r=0.078},{z=-0.035,len={0.14,0.1,0.08},r=0.08},{z=0.035,len={
0.13,0.095,0.075},r=0.076},{z=0.1,len={0.1,0.075,0.062},r=0.066}};local function 
f(g,h,i,j,k,l)local m=Instance.new((_xe5c13fcf24fcp[1]));m.Name=h; m.Shape=i; m.Size=j; m.Color=k;
m.Material=l; m.Anchored=true; m.CanCollide=false; m.CanQuery=false; m.CanTouch=
false; m.CastShadow=false; m.Massless=true; m.TopSurface=Enum.SurfaceType.Smooth; m.
BottomSurface=Enum.SurfaceType.Smooth; m.Parent=g; return m; end local function g(h
,i,j)i.Anchored=false; local k=Instance.new((_xe5c13fcf24fcp[2]));k.Part0=h; k.Part1=i; k.C0=j; k.
Parent=i; end local function h(i,j,k)local l=(i+j)*0.5; if(j-i).Magnitude<1e-4
then return CFrame.new(l);end return CFrame.lookAt(l,j,k or Vector3.yAxis)*b; end
local function i(j,k,l,m,n)local o=f(j,k..(_xe5c13fcf24fcp[3]),Enum.PartType.Block,Vector3.
new(0.13,0.34,0.29),n.Glove,n.GloveMaterial);local p=CFrame.new(0,-0.19,0);local 
function q(r,s)g(o,r,p:Inverse()*s);end local r=f(j,k..(_xe5c13fcf24fcp[4]),Enum.PartType.Block,
Vector3.new(0.035,0.12,0.27),n.GlovePad,n.GloveMaterial);q(r,CFrame.new(-l*0.075,
-0.3,0));local s=f(j,k..(_xe5c13fcf24fcp[5]),Enum.PartType.Block,Vector3.new(0.03,0.2,0.24),n.
GlovePad,n.GloveMaterial);q(s,CFrame.new(-l*0.07,-0.14,0));local t=f(j,k..
(_xe5c13fcf24fcp[6]),Enum.PartType.Cylinder,Vector3.new(0.29,0.14,0.14),n.Glove,n.
GloveMaterial);q(t,CFrame.new(0,-0.35,0)*CFrame.Angles(0,c,0));for u,v in ipairs(e
)do local w=Vector3.new(0,-0.35,v.z);local x=0; for y,z in ipairs(v.len)do x+=math
.rad(m[y]or 0);local A=Vector3.new(l*math.sin(x),-math.cos(x),0);local B=w+A*z;
local C=v.r*(1-y*0.07);local D=f(j,k..(_xe5c13fcf24fcp[7])..u..y,Enum.PartType.Cylinder,Vector3.
new(z+C*0.3,C,C),n.Glove,n.GloveMaterial);q(D,h(w,B,Vector3.zAxis));local E=f(j,k
..(_xe5c13fcf24fcp[8])..u..y,Enum.PartType.Ball,Vector3.new(C,C,C),n.Glove,n.GloveMaterial);q(E,
CFrame.new(B));w=B; end end local u=Vector3.new(l*0.03,-0.1,-0.14);local v=Vector3.
new(l*0.45,-0.75,-0.35).Unit; local w=u+v*0.15; local x=Vector3.new(l*0.55,-0.8,-
0.05).Unit; local y=w+x*0.12; local z=f(j,k..(_xe5c13fcf24fcp[9]),Enum.PartType.Cylinder,
Vector3.new(0.17,0.095,0.095),n.Glove,n.GloveMaterial);q(z,h(u,w,Vector3.zAxis));
local A=f(j,k..(_xe5c13fcf24fcp[10]),Enum.PartType.Ball,Vector3.new(0.09,0.09,0.09),n.Glove,n
.GloveMaterial);q(A,CFrame.new(w));local B=f(j,k..(_xe5c13fcf24fcp[11]),Enum.PartType.Cylinder,
Vector3.new(0.13,0.085,0.085),n.Glove,n.GloveMaterial);q(B,h(w,y,Vector3.zAxis));
local C=f(j,k..(_xe5c13fcf24fcp[12]),Enum.PartType.Ball,Vector3.new(0.08,0.08,0.08),n.Glove,n
.GloveMaterial);q(C,CFrame.new(y));return o,p; end function a.new(j,k)k=k or{};local
l=table.clone(d);for m,n in pairs(k.Look or{})do l[m]=n; end local m=setmetatable(
{},a);m.upper=k.UpperLength or 1.2; m.fore=k.ForeLength or 1.15; m.protract=k.
Protract or 0.9; m.wristOffset=k.WristOffset or CFrame.new(0,-0.5,0);m.shoulders={
R=k.RightShoulder or Vector3.new(0.78,-1.1,0.35),L=k.LeftShoulder or Vector3.
new(-0.78,-1.1,0.35)};local n=Instance.new((_xe5c13fcf24fcp[13]));n.Name=(_xe5c13fcf24fcp[14]);m.model=n; m.
parts={};m.cframes={};m.sides={};for o,p in ipairs({{(_xe5c13fcf24fcp[15]),-1,k.RightCurl or{72,78,48
}},{(_xe5c13fcf24fcp[16]),1,k.LeftCurl or{38,62,40}}})do local q,r,s=p[1],p[2],p[3];local t={};t.
upper=f(n,q..(_xe5c13fcf24fcp[17]),Enum.PartType.Cylinder,Vector3.new(m.upper,0.44,0.44),l.
Sleeve,l.SleeveMaterial);t.shoulder=f(n,q..(_xe5c13fcf24fcp[18]),Enum.PartType.Ball,Vector3.
new(0.48,0.48,0.48),l.Sleeve,l.SleeveMaterial);t.elbow=f(n,q..(_xe5c13fcf24fcp[19]),Enum.
PartType.Ball,Vector3.new(0.42,0.42,0.42),l.Sleeve,l.SleeveMaterial);t.fore=f(n,q
..(_xe5c13fcf24fcp[20]),Enum.PartType.Cylinder,Vector3.new(m.fore-0.1,0.38,0.38),l.Sleeve,l.
SleeveMaterial);t.cuff=f(n,q..(_xe5c13fcf24fcp[21]),Enum.PartType.Cylinder,Vector3.new(0.16,
0.415,0.415),l.SleeveDark,l.SleeveMaterial);t.wrist=f(n,q..(_xe5c13fcf24fcp[22]),Enum.PartType.
Cylinder,Vector3.new(0.2,0.3,0.3),l.Glove,l.GloveMaterial);t.palm,t.palmCF=i(n,q,
r,s,l);t.side=r; m.sides[q]=t; for u,v in ipairs({t.upper,t.shoulder,t.elbow,t.fore
,t.cuff,t.wrist,t.palm})do table.insert(m.parts,v);table.insert(m.cframes,CFrame.
identity);end end n.Parent=j; return m; end function a:setVisible(j)local k=if j
then 0 else 1; for l,m in ipairs(self.model:GetDescendants())do if m:IsA(
(_xe5c13fcf24fcp[23]))then m.LocalTransparencyModifier=k; end end end local function j(k,l,m
,n,o,p)local q,r=k.upper,k.fore; local s=o.Position; local t=q+r-0.02; local u=s-n;
local v=u.Magnitude; if v>t then local w=math.min(v-t,k.protract);n+=u.Unit*w; u=s-
n; v=u.Magnitude; end local w=if v>1e-4 then u/v else Vector3.new(0,0,-1);v=math.
clamp(v,math.abs(q-r)+0.05,t);local x=(q*q-r*r+v*v)/(2*v);local y=math.sqrt(math.
max(q*q-x*x,0));local z=p-w*p:Dot(w);if z.Magnitude<1e-4 then z=Vector3.new(0,-1,0
);end z=z.Unit; local A=n+w*x+z*y; local B=n+w*v; local C=(B-A).Unit; local D=k.
cframes; D[m]=h(n,A,z);D[m+1]=CFrame.new(n);D[m+2]=CFrame.new(A);D[m+3]=h(A+C*0.05,B
-C*0.05,z);D[m+4]=h(B-C*0.34,B-C*0.18,z);D[m+5]=h(B-C*0.14,B+C*0.04,z);D[m+6]=o*l.
palmCF; end function a:update(k,l,m,n,o,p)local q=o or Vector3.zero; local r=-k.
UpVector; local s=k.RightVector; local t=-k.LookVector; local u=l*m*self.
wristOffset; local v=l*n*self.wristOffset; if p then v*=p; end j(self,self.sides.R,
1,k*(self.shoulders.R+q),u,r+s*0.55+t*0.15);j(self,self.sides.L,8,k*(self.
shoulders.L+q),v,r-s*0.7+t*0.15);workspace:BulkMoveTo(self.parts,self.cframes,
Enum.BulkMoveMode.FireCFrameChanged);end function a:destroy()self.model:Destroy();
end return a;