-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="d50cc75c0909"
local _xbe31d3109894p={"\237\209\203\208\218\237\219\204\200\215\221\219","\236\203\208\237\219\204\200\215\221\219","\238\210\223\199\219\204\205","\237\209\203\208\218\249\204\209\203\206","\230\237\248\225\233\209\204\210\218","\230\237\248\225\241\201\208","\230\237\248\225\252\209\218\199","\247\208\205\202\223\208\221\219","\205\202\204\215\208\217","","\229\230\237\248\227\158\255\203\218\215\209\144\238\223\204\219\208\202\249\204\209\203\206\132\158\208\209\158\237\209\203\208\218\249\204\209\203\206\158\153","\153\158\216\209\203\208\218","\251\207\203\223\210\215\196\219\204\237\209\203\208\218\251\216\216\219\221\202","\230\237\248\225\255\203\218\215\209","\248\209\210\218\219\204","\230\237\248\225\248\210\223\202","\238\223\204\202","\232\209\215\221\219","\237\209\203\208\218","\236\219\200\219\204\220\237\209\203\208\218\251\216\216\219\221\202","\194\201\219\202","\194\140\218","\234\201\219\219\208\237\219\204\200\215\221\219","\250\219\220\204\215\205","\204\220\198\223\205\205\219\202\215\218\132\145\145","\253\209\208\202\219\208\202\238\204\209\200\215\218\219\204","\243\223\205\202\219\204\232\209\210\203\211\219","\230\237\248\225\236\209\209\211","\230\237\248\225\242\209\221\223\210","\230\237\248\225\234\214\215\204\218\238\219\204\205\209\208","\230\237\248\225\234\214\204\209\201\208","\243\209\218\219\210","\246\203\211\223\208\209\215\218","\252\223\205\219\238\223\204\202","\202\223\220\210\219","\229\230\237\248\227\158\217\203\208\205\214\209\202\158\214\223\208\218\210\219\204\158\219\204\204\209\204\132\158","\208\203\211\220\219\204"};for i,s in ipairs(_xbe31d3109894p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),190))end;_xbe31d3109894p[i]=table.concat(t)end;local a=game:GetService((_xbe31d3109894p[1]));local b=game:GetService((_xbe31d3109894p[2]));
local c=game:GetService((_xbe31d3109894p[3]));local d=script.Parent.Parent.Shared; local e=
require(d.Config);local f=require(d.SoundBank);local g=require(script.Parent.
Settings);local h={};local function i(j,k)local l=(a:FindFirstChild(j));if not l
then l=Instance.new((_xbe31d3109894p[4]));l.Name=j; l.Parent=a; end(l).Volume=k; return l;
end local j=i((_xbe31d3109894p[5]),1);local k=i((_xbe31d3109894p[6]),1);local l=i((_xbe31d3109894p[7]),1);h.
groups={World=j,Own=k,Body=l};local function m()local n=e.Game.Audio and e.Game.
Audio.ParentGroup; local o=nil; if typeof(n)==(_xbe31d3109894p[8])and n:IsA((_xbe31d3109894p[4]))
then o=n; elseif type(n)==(_xbe31d3109894p[9])and n~=(_xbe31d3109894p[10])then o=a:FindFirstChild(n)or a:
WaitForChild(n,10);if o and not o:IsA((_xbe31d3109894p[4]))then o=nil; end end if not o
then if n~=nil then warn((_xbe31d3109894p[11])..tostring(n)
..(_xbe31d3109894p[12]));end return; end for p,q in pairs(h.groups)do q.Parent=o; end end if e.
Game.Audio and e.Game.Audio.ParentGroup~=nil then task.spawn(m);end local 
function n(o)local p=Instance.new((_xbe31d3109894p[13]));p.LowGain,p.MidGain,p.
HighGain=0,0,0; p.Priority=1; p.Parent=o; return p; end local o,p=n(j),n(k);h.muffle=
0; local q=workspace:FindFirstChild((_xbe31d3109894p[14]))or Instance.new((_xbe31d3109894p[15]));q.Name=
(_xbe31d3109894p[14]);q.Parent=workspace; local r=a:FindFirstChild((_xbe31d3109894p[16]))or Instance.
new((_xbe31d3109894p[15]));r.Name=(_xbe31d3109894p[16]);r.Parent=a; local function s(t,u)local v=nil; if not
u then local w=Instance.new((_xbe31d3109894p[17]));w.Name=(_xbe31d3109894p[18]);w.Anchored=true; w.CanCollide=
false; w.CanQuery=false; w.CanTouch=false; w.Transparency=1; w.Size=Vector3.one*0.1;
w.Parent=q; v=w; end local w=Instance.new((_xbe31d3109894p[19]));w.Parent=v or r; local x=Instance
.new((_xbe31d3109894p[13]));x.Parent=w; local y=nil; if t then local z=Instance.
new((_xbe31d3109894p[20]));z.Density=1; z.Diffusion=1; z.DryLevel=-80; z.Priority=2; z.
Parent=w; y=z; end return{part=v,sound=w,eq=x,verb=y,busyUntil=0,stopAt=0};end
local t={};local function u(v,w,x)local y=v..(if w then(_xbe31d3109894p[21])else(_xbe31d3109894p[10]))..(if x then
(_xbe31d3109894p[22])else(_xbe31d3109894p[10]));local z=t[y];if not z then z={list={},next=1};t[y]=z; end local A=z.
list; local B=os.clock();for C=1,#A do local D=A[z.next];z.next=z.next%#A+1; if D.
busyUntil<=B then return D; end end local C=tonumber(e.Game.Audio.Voices);if#A<(if
w then 4 else math.max(C or 8,1))then local D=s(w,x);D.sound.SoundId=v; table.
insert(A,D);return D; end local D=A[z.next];z.next=z.next%#A+1; local E=D.sound; if E
.IsPlaying and E.Volume>0.01 then local F=tonumber(e.Game.Audio.StealFade)or
0.08; if F>0 then local G=E:Clone();G.Parent=E.Parent; G.TimePosition=E.
TimePosition; G:Play();game:GetService((_xbe31d3109894p[23])):Create(G,TweenInfo.new(F,
Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Volume=0}):Play();game:
GetService((_xbe31d3109894p[24])):AddItem(G,F+0.05);end end return D; end local function v(w)if
type(w)==(_xbe31d3109894p[9])then return w; end return(_xbe31d3109894p[25])..tostring(w);end task.
spawn(function()local w={};local function x(y,z,A)table.insert(w,u(v(y),z,A).
sound);end for y,z in pairs(f.Gunshot)do for A,B in ipairs(z.Takes)do x(B,false,
false);x(B,false,true);end if z.Body then x(z.Body.Id,false,true);end end for y,z
in ipairs(f.Steps)do x(z,false,false);end for y,z in ipairs(f.Whiz)do x(z,false,
false);end pcall(function()game:GetService((_xbe31d3109894p[26])):PreloadAsync(w);end);
end);local w=game:GetService((_xbe31d3109894p[23]));function h.play(x,y,z)if not x or not
x.Id then return; end local A=z or{};local B=A.tail or 0; local C=u(v(x.Id),false,y
==nil);local D=C.sound; D.Volume=(x.Volume or 1)*(A.volume or 1)*g.get(
(_xbe31d3109894p[27]));D.PlaybackSpeed=(x.Pitch or 1)*(A.pitch or 1)*(0.96+math.random()
*0.08);D.SoundGroup=A.group or j; D.RollOffMode=Enum.RollOffMode.InverseTapered; D.
RollOffMinDistance=if y then 8 else 10000; D.RollOffMaxDistance=A.rolloff or 900;
C.eq.LowGain,C.eq.MidGain,C.eq.HighGain=A.low or 0,A.mid or 0,A.high or 0; if C.
part and y then C.part.Position=y; end local E=x.Cut or 3; local F=A.delay or 0;
local G=if B>0 then B elseif x.Fade then math.max(x.Fade,0.02)else math.clamp(E*
0.35,0.05,0.18);C.busyUntil=os.clock()+F+E+G+0.1; local H=C.busyUntil; local I=D.
Volume; local function J()if C.busyUntil~=H then return; end D.Volume=I; D.
TimePosition=0; D:Play();end if F>0 then task.delay(F,J);else J();end if x.Cut then
task.delay(F+E,function()if C.busyUntil~=H then return; end w:Create(D,TweenInfo.
new(G,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Volume=0}):Play();end);task
.delay(F+E+G,function()if C.busyUntil==H then D:Stop();end end);end return D; end
function h.play2D(x,y)return h.play(x,nil,y);end local x=0; local y=RaycastParams.
new();y.FilterType=Enum.RaycastFilterType.Exclude; local z={Vector3.new(0,1,0),
Vector3.new(0.5,0.8,0),Vector3.new(-0.5,0.8,0),Vector3.new(0,0.8,0.5),Vector3.
new(0,0.8,-0.5)};local A={Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.
zAxis};local B=0; local C=100; a.AmbientReverb=Enum.ReverbType.NoReverb; local D={
wet=-80,decay=0.5,curWet=-80,curDecay=0.5};local function E(F)local G=(F:
FindFirstChild((_xbe31d3109894p[28])));if not G then local H=Instance.new(
(_xbe31d3109894p[20]));H.Name=(_xbe31d3109894p[28]);H.Density=0.9; H.Diffusion=1; H.DryLevel=0; H.
WetLevel=-80; H.DecayTime=0.5; H.Priority=0; H.Parent=F; G=H; end return G; end local
F={E(j),E(k)};local function G()local H=workspace.CurrentCamera; local I=H.CFrame.
Position; local J={q,H};local K=c.LocalPlayer.Character; if K then table.insert(J,K
);end local L=workspace:FindFirstChild((_xbe31d3109894p[29]));if L then table.insert(J,L);end
y.FilterDescendantsInstances=J; local M=workspace:Raycast(I,Vector3.new(0,45,0),y
);local N,O,P=0,0,0; for Q=0,7 do local R=Q*math.pi/4; local S=workspace:Raycast(I,
Vector3.new(math.cos(R),0,math.sin(R))*40,y);if S and S.Instance~=workspace.
Terrain then N+=1; P+=S.Distance; if S.Distance<16 then O+=1; end else P+=40; end
end C=P/8; local Q=M~=nil and M.Instance~=workspace.Terrain; if Q and N>=7 and O>=
5 then x=1; D.wet,D.decay=if C<10 then-9 else-10,if C<10 then 0.7 else 1.3; elseif
Q and N>=6 and C>14 then x=0.7; D.wet,D.decay=-12,1.1; elseif Q and O>=2 then x=
0.5; D.wet,D.decay=-16,0.6; else x=0; D.wet,D.decay=-80,0.5; end end function h.
indoor()return x; end b.Heartbeat:Connect(function()local H=os.clock();if H-B>0.3
then B=H; G();end local I=0.12; D.curWet+=(D.wet-D.curWet)*I; D.curDecay+=(D.decay-D
.curDecay)*I; for J,K in ipairs(F)do K.WetLevel=D.curWet-(if K.Parent==k then 3
else 0);K.DecayTime=D.curDecay; end if a.AmbientReverb~=Enum.ReverbType.NoReverb
then a.AmbientReverb=Enum.ReverbType.NoReverb; end local J=h.muffle; o.HighGain=-J
*40; o.MidGain=-J*14; p.HighGain=-J*36; p.MidGain=-J*12; end);local H=343; local I=
RaycastParams.new();I.FilterType=Enum.RaycastFilterType.Exclude; function h.
wallsBetween(J,K)local L=workspace.CurrentCamera; local M={L};local N=c.
LocalPlayer.Character; if N then table.insert(M,N);end for O,P in ipairs({
(_xbe31d3109894p[29]),(_xbe31d3109894p[14]),(_xbe31d3109894p[30]),(_xbe31d3109894p[31])})do local Q=workspace:
FindFirstChild(P);if Q then table.insert(M,Q);end end I.FilterDescendantsInstances
=M; local O=0; local P=J; for Q=1,8 do local R=K-P; if R.Magnitude<2 then break; end
local S=workspace:Raycast(P,R,I);if not S then break; end local T=S.Instance; local
U=T:FindFirstAncestorOfClass((_xbe31d3109894p[32]));local V=U~=nil and U:FindFirstChildOfClass(
(_xbe31d3109894p[33]))~=nil; local W=if T:IsA((_xbe31d3109894p[34]))then T.Size else Vector3.zero; local
X=not V and T:IsA((_xbe31d3109894p[34]))and T.Transparency<0.6 and S.Material~=Enum.
Material.Glass and math.min(W.X,W.Y,W.Z)>0.25; if X and(S.Position-K).Magnitude>3
then O+=1; if O>=4 then break; end end table.insert(M,T);I.
FilterDescendantsInstances=M; P=S.Position; end return O; end local function J(K)if
type(K)==(_xbe31d3109894p[35])then return if#K>0 then K[math.random(1,#K)]else nil; end return
K; end h.gunshotHandler=nil; function h.gunshot(K,L,M,N,O,P)local Q=f.Gunshot[K.
Class]or f.Gunshot.Rifle; local R=K.Sounds or{};if h.gunshotHandler then local S=
workspace.CurrentCamera.CFrame.Position; local T,U=pcall(h.gunshotHandler,{weapon
=P,class=K.Class,position=L,own=M,suppressed=N==true,subsonic=O==true,distance=(
S-L).Magnitude,indoor=x});if not T then warn((_xbe31d3109894p[36])..
tostring(U));elseif U==true then return; end end local S=if R.Tail==false then 0
elseif type(R.Tail)==(_xbe31d3109894p[37])then R.Tail else 1; local T=Q.Pitch*(R.Pitch or 1);
local U=R.Cut or Q.Cut; local V=tonumber(R.Fade)or tonumber(e.Game.Audio.CutFade);
local W=Q.Volume*(R.Volume or 1);local X=Q.Takes[math.random(1,#Q.Takes)];if type(
R.Fire)==(_xbe31d3109894p[35])and#R.Fire>0 then X=R.Fire[math.random(1,#R.Fire)];elseif R.Fire
then X=R.Fire; end local Y=1-x; if M then if N then h.play2D({Id=J(R.
FireSuppressed)or X,Volume=W*0.5,Pitch=T*1.12,Cut=0.14},{group=k,low=-8,high=-2}
);if Q.Body then h.play2D(Q.Body,{group=k,pitch=T*1.25,low=-6,high=2});end return;
end local Z=X; local _=if O then W*0.72 else W; h.play2D({Id=Z,Volume=_,Pitch=T,
Cut=U,Fade=V},{group=k,low=3,high=if O then-4 else 0});if Q.Body then h.play2D(Q.
Body,{group=k,pitch=T,low=4,high=-6});end if Y>0.3 and S>0 then h.play2D({Id=Z,
Volume=W*0.16*Y*S,Pitch=T*0.94,Cut=U},{group=k,tail=Q.Tail,low=2,high=-9});end
return; end local Z=workspace.CurrentCamera; local _=(Z.CFrame.Position-L).
Magnitude; local aa=e.Game.Ballistics.StudsPerMeter; local ab=(_/aa)/H; local ac=
math.clamp((_-150)/450,0,1);local ad=-math.clamp(_/40,0,26);local ae=c.LocalPlayer
.Character; y.FilterDescendantsInstances={q,Z,ae,(workspace:FindFirstChild(
(_xbe31d3109894p[29]))),(workspace:FindFirstChild((_xbe31d3109894p[30])))};local af=h.
wallsBetween(Z.CFrame.Position,L);local ag=1; if af>0 then ad-=10+(af-1)*7; ac=math
.min(ac+0.12*af,1);ag=0.72^af; end if N then h.play({Id=J(R.FireSuppressed)or X,
Volume=W*0.45*ag,Pitch=T*1.12,Cut=0.14},L,{rolloff=300,delay=ab,low=-8,high=ad-3
});return; end local ah=J(R.FireThird)or X; if O then ac=math.min(1,ac*2.2+_/700);ad
-=5; end if ac<1 then h.play({Id=ah,Volume=W,Pitch=T,Cut=U,Fade=V},L,{volume=(1-
ac)*ag,high=ad,rolloff=1400,delay=ab});end if _>40 and S>0 then local ai=Q.Tail*(
1+ac*0.8)*(0.5+Y*0.5);h.play({Id=ah,Volume=W*0.8*S,Pitch=T*(0.9-ac*0.12),Cut=U},L
,{volume=0.4+ac*0.9,low=4,high=ad-6,tail=ai,rolloff=3000,delay=ab});end end
function h.whiz(aa,ab)local ac=f.Whiz[math.random(1,#f.Whiz)];h.play({Id=ac,
Volume=0.5+ab*0.6,Cut=0.7},aa,{rolloff=60});end local aa={};function h.loop(ab,ac,
ad,ae)local af=aa[ab];if not af then af=Instance.new((_xbe31d3109894p[19]));af.Name=ab; af.Looped
=true; af.SoundId=v(ac);af.SoundGroup=l; af.Volume=0; af.Parent=a; aa[ab]=af; end
local ag=af; ag.Volume=ad*g.get((_xbe31d3109894p[27]));if ae then ag.PlaybackSpeed=ae; end
if ad>0.001 and not ag.IsPlaying then ag:Play();end if ad<=0.001 and ag.IsPlaying
then ag:Stop();end end return h;