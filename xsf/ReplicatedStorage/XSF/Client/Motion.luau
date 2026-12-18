-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="110e94b5d856"
local _x33c5df6cf9cbp={"\126\092\071\090\092\093\122\093\086\065\071\090\082","\126\092\071\090\092\093\127\086\082\087","\126\092\071\090\092\093\113\092\081","\126\092\071\090\092\093\113\065\086\082\071\091","\096\071\082\093\087","\099\065\092\093\086","\112\065\092\070\080\091","\096\095\090\087\086"};for i,s in ipairs(_x33c5df6cf9cbp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),51))end;_x33c5df6cf9cbp[i]=table.concat(t)end;local a=script.Parent.Parent.Shared; local b=require(a.Spring);local c=require(a.
Util);local d=require(a.Config);local e=require(script.Parent.Settings);local f=c.
soft; local g={};g.__index=g; function g.new(h)local i=h.Sway; local j=math.sqrt(3.5
/math.max(h.Handling.Mass,0.3));local k=setmetatable({},g);k.cfg=i; k.massK=j; k.
inertia=b.new(i.InertiaSpring[1]*j,i.InertiaSpring[2],Vector3.zero);k.lead=b.new(
i.LeadSpring[1]*j,i.LeadSpring[2],Vector3.zero);k.move=b.new(i.MoveSpring[1],i.
MoveSpring[2],Vector3.zero);k.moveRot=b.new(i.MoveSpring[1],i.MoveSpring[2],
Vector3.zero);k.land=b.new(5,0.4,Vector3.zero);k.push=b.new(9,0.9,0);k.vert=b.new(
3.2*j,0.42,Vector3.zero);k.stanceRot=b.new(2.4,0.82,Vector3.zero);k.stancePos=b.
new(2.4,0.82,Vector3.zero);k.bobAmp=0; k.runAmp=0; k.phase=0; k.lastVY=0; k.
wasGrounded=true; k.t=math.random()*100; k.rot=Vector3.zero; k.pos=Vector3.zero; k.
shoulder=Vector3.zero; return k; end function g:landed(h)local i=math.clamp(h/50,0
,1.3);self.land:impulse(Vector3.new(-i*40,0,0));self.vert:impulse(Vector3.new(-i*
30,(math.random()-0.5)*i*20,-i*0.5));end local h={Stand={Vector3.zero,Vector3.
zero},Crouch={Vector3.new(-1.5,2,7),Vector3.new(-0.025,-0.02,0.03)},Prone={
Vector3.new(2,0,3),Vector3.new(0,-0.03,0.02)},Slide={Vector3.new(-6,10,22),
Vector3.new(-0.05,-0.08,0.06)}};function g:update(i,j)local k=self.cfg; local l=1-
j.aim*(1-k.AimMultiplier);local m=e.get((_x33c5df6cf9cbp[1]));local n=e.get(
(_x33c5df6cf9cbp[2]));local o=e.get((_x33c5df6cf9cbp[3]));local p=e.get((_x33c5df6cf9cbp[4]));local q,r=j.
yawRate,j.pitchRate; local s,t=k.InertiaGain,k.InertiaMax; self.inertia.target=
Vector3.new(-f(r*s,t*0.7),-f(q*s,t),f(q*s*k.InertiaRoll,t))*m*l; local u=self.
inertia:update(i);local v=j.vel; local w=math.max(j.walkSpeed,1);local x=math.
clamp((q*v.X)/(70*w),0,1);local y=k.LeadGain*(1+k.LeadPeek*x);local z=1-j.aim*0.8;
self.lead.target=Vector3.new(f(r*y*0.5,k.LeadMax*0.5),f(q*y,k.LeadMax),-f(q*y*
0.4,k.LeadMax*0.5))*n*z*(1-j.sprint);local A=self.lead:update(i);local B=j.stance
or(_x33c5df6cf9cbp[5]);local C=if B==(_x33c5df6cf9cbp[6])then 0.35 elseif B==(_x33c5df6cf9cbp[7])then 0.7 else 1; local
D=Vector2.new(v.X,v.Z).Magnitude; local E=if j.grounded then math.clamp(D/w,0,2)
else 0; self.bobAmp=c.damp(self.bobAmp,E,8,i);self.runAmp=c.damp(self.runAmp,j.
sprint,6,i);local F=math.clamp(D/6.5,0,3.4);if j.grounded then self.phase+=i*F*
math.pi; end local G=self.phase; local H=self.runAmp; local I=self.bobAmp*o*(1-j.
aim*0.85)*C; local J=math.cos(G*2);local K=(J*J*J);local L=Vector3.new(math.sin(G)*
(0.05+H*0.05),(J*0.034+K*0.012)*(1+H*0.9),math.abs(math.sin(G))*-0.012*H)*I;
local M=Vector3.new((J*1.5+K*0.6)*(1+H*1.2),math.sin(G)*(1.6+H*2.2),math.sin(G)*
(2.2+H*3.4))*I; self.move.target=Vector3.new(-v.X*0.0045,-math.abs(v.Z)*0.0016,
math.clamp(v.Z,-w,w)*0.003)*(1-j.aim*0.6);local N=self.move:update(i);self.moveRot
.target=Vector3.new(-math.clamp(v.Z/w,-1.5,1.5)*1.2,0,-math.clamp(v.X/w,-1.5,1.5
)*4.2)*(1-j.aim*0.6);local O=self.moveRot:update(i);local P=if j.grounded then v.Y
else 0; local Q=1-j.aim*0.75; self.vert.target=Vector3.new(f(-P*0.45,6),0,f(-P*
0.008,0.11))*Q; if j.grounded and self.wasGrounded then local R=P-self.lastVY; if
R>1.2 then local S=math.min(R,16)*Q; self.vert:impulse(Vector3.new(-S*5.5,(math.
random()-0.5)*S*2.5,-S*0.075));elseif R<-1.2 then local S=math.min(-R,16)*Q; self.
vert:impulse(Vector3.new(S*2.5,0,S*0.03));end end self.lastVY=P; self.wasGrounded=
j.grounded; local R=self.vert:update(i);local S=if j.sliding then(_x33c5df6cf9cbp[8])else B;
local T=h[S]or h.Stand; local U=1-j.aim*0.9; self.stanceRot.target=T[1]*U; self.
stancePos.target=T[2]*U; local V,W=self.stanceRot:update(i),self.stancePos:
update(i);self.t+=i; local X=self.t; local Y=k.BreathAmount*p*(1+(j.fatigue or 0)*
2.5)*(1-j.aim*0.35)*(1-(j.steady or 0)*0.88);local Z=Vector3.new(math.noise(X*
0.32,3.1)*1.4+math.sin(X*1.6)*0.35*(1+(j.fatigue or 0)*3),math.noise(X*0.27,9.4)
*1.8,math.noise(X*0.2,5.5)*0.8)*Y; local _=self.land:update(i);self.push.target=j.
push or 0; local aa=math.max(self.push:update(i),0);self.rot=u+A+M+O+Z+_+V+Vector3
.new(R.X,0,R.Y)+Vector3.new(aa*28,aa*10,aa*-12);self.pos=L+N+W+Vector3.new(0,_.X*
0.004+R.Z,aa*0.9);self.shoulder=L*0.5+N*0.5+Vector3.new(0,R.Z*0.6,0);return self.
rot,self.pos; end return g;