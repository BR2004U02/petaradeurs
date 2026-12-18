-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="c39286a1aa6b"
local _x4c848695d39cp={"\025\063\041\062\005\034\060\057\056\031\041\062\058\037\047\041","\011\057\037\031\041\062\058\037\047\041","\028\032\045\053\041\062\063","\007\041\053\046\035\045\062\040\001\035\057\063\041","\023\020\031\010\017\108\057\034\039\034\035\059\034\108\039\041\053\108\107","\107\108\046\035\057\034\040\108\056\035\108","\007\041\053\046\037\034\040\063","\011\057\037\003\046\038\041\047\056","\000\045\053\041\062\015\035\032\032\041\047\056\035\062","\028\032\045\053\041\062\011\057\037","\011\057\037\014\057\056\056\035\034","\001\035\040\045\032","\024\041\052\056\014\035\052","\031\047\062\041\041\034\011\057\037","\020\031\010\019","\024\035\057\047\036","\011\045\033\041\060\045\040","\001\035\057\063\041","\000\041\045\034\000\041\042\056","\000\041\045\034\030\037\043\036\056","\022\041\062\035\025\060","\022\041\062\035\008\035\059\034"};for i,s in ipairs(_x4c848695d39cp)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),76))end;_x4c848695d39cp[i]=table.concat(t)end;local a=game:GetService((_x4c848695d39cp[1]));local b=game:GetService((_x4c848695d39cp[2]));
local c=game:GetService((_x4c848695d39cp[3]));local d=require(script.Parent.Parent.Shared.
Signal);local e=require(script.Parent.Parent.Shared.Config);local f={};f.Began=d.
new();f.Ended=d.new();f.Mode=(_x4c848695d39cp[4]);f.ModeChanged=d.new();f.Rebound=d.new();
f.MenuChanged=d.new();local g={};local h={};local i=Vector2.zero; local j=Vector2.
zero; local k=0; local function l(m)table.clear(h);for n,o in pairs(m)do for p,q in
ipairs(o)do local r,s=pcall(function()return(Enum.KeyCode)[q];end);if not r then s
=nil; end if not s then local t,u=pcall(function()return(Enum.UserInputType)[q];
end);s=t and u or nil; end if s then h[s]=h[s]or{};table.insert(h[s],n);else warn(
(_x4c848695d39cp[5])..tostring(q)..(_x4c848695d39cp[6])..n);require(script.Parent.
Parent.Shared.Support).report((_x4c848695d39cp[7]),(_x4c848695d39cp[5])..tostring(q)..
(_x4c848695d39cp[6])..n);end end end f.Rebound:Fire();end local m={};for n,o in pairs(e.
Game.Keybinds)do m[n]=table.clone(o);end l(e.Game.Keybinds);function f.
defaultBinds(n)return table.clone(m[n]or{});end function f.resetBinds()for n,o in
pairs(m)do e.Game.Keybinds[n]=table.clone(o);end l(e.Game.Keybinds);end function f
.rebind(n,o)e.Game.Keybinds[n]=o; l(e.Game.Keybinds);end function f.isDown(n)
return g[n]==true; end function f.press(n)if k>0 then return; end if g[n]then
return; end g[n]=true; f.Began:Fire(n);end function f.release(n)if not g[n]then
return; end g[n]=false; f.Ended:Fire(n);end function f.releaseAll()for n,o in
pairs(g)do if o then f.release(n);end end end function f.block()k+=1; f.
releaseAll();end function f.unblock()k=math.max(k-1,0);end function f.isBlocked()
return k>0; end local n={};local o=0; function f.setMenu(p,q)if(n[p]==true)==q then
return; end n[p]=if q then true else nil; if q then f.block();else f.unblock();o=os.
clock();end f.MenuChanged:Fire(p,q);end function f.menuOpen(p)if p then return n[p
]==true; end return next(n)~=nil; end function f.openMenus()local p={};for q in
pairs(n)do table.insert(p,q);end return p; end local p={};local function q(r)local
s=r; while s do if s:IsA((_x4c848695d39cp[8]))and not s.Visible then return false; end if s
:IsA((_x4c848695d39cp[9]))then return s.Enabled; end s=s.Parent; end return false; end
function f.modalOpen()for r=#p,1,-1 do local s=p[r];if not s.Parent then table.
remove(p,r);elseif s.Modal and q(s)then return true; end end return false; end task
.defer(function()local r=c.LocalPlayer:WaitForChild((_x4c848695d39cp[10]));local function s
(t)if t:IsA((_x4c848695d39cp[11]))and not table.find(p,t)then if t.Modal then table.
insert(p,t);end t:GetPropertyChangedSignal((_x4c848695d39cp[12])):Connect(function()if t.Modal
and not table.find(p,t)then table.insert(p,t);end end);end end for t,u in ipairs(r
:GetDescendants())do s(u);end r.DescendantAdded:Connect(s);end);function f.
clickInside(r,s)local t=c.LocalPlayer:FindFirstChildOfClass((_x4c848695d39cp[10]));if not t
then return false; end local u,v=pcall(t.GetGuiObjectsAtPosition,t,r.Position.X,r
.Position.Y);if not u then return false; end for w,x in ipairs(v)do if x==s or x:
IsDescendantOf(s)then return true; end end return false; end function f.cursorFree
()return next(n)~=nil or g.FreeCursor==true or f.modalOpen();end local r={[Enum.
UserInputType.MouseButton1]=true,[Enum.UserInputType.MouseButton2]=true,[Enum.
UserInputType.MouseButton3]=true};local function s(t)if a.MouseBehavior==Enum.
MouseBehavior.LockCenter then return false; end local u=c.LocalPlayer:
FindFirstChildOfClass((_x4c848695d39cp[10]));if not u then return false; end local v,w=
pcall(u.GetGuiObjectsAtPosition,u,t.Position.X,t.Position.Y);if not v then return
false; end for x,y in ipairs(w)do if(y:IsA((_x4c848695d39cp[11]))or y:IsA((_x4c848695d39cp[13]))or y.
Active or y.BackgroundTransparency<1)and q(y)then local z=y:
FindFirstAncestorWhichIsA((_x4c848695d39cp[14]));if not(z and z.Name:sub(1,4)==(_x4c848695d39cp[15]))then
return true; end end end return false; end local t=0.18; function f.stick()local u=
Vector2.zero; for v,w in ipairs(a:GetConnectedGamepads())do local x,y=pcall(a.
GetGamepadState,a,w);if x then for z,A in ipairs(y)do if A.KeyCode==Enum.KeyCode.
Thumbstick2 then local B=Vector2.new(A.Position.X,A.Position.Y);if B.Magnitude>u.
Magnitude then u=B; end end end end end if u.Magnitude<t then return Vector2.zero;
end return u.Unit*math.min((u.Magnitude-t)/(1-t),1);end function f.takeTouchLook(
)local u=j; j=Vector2.zero; return u; end function f.addTouchLook(u)j+=u; end local 
function u(v)if f.Mode~=v then f.Mode=v; f.ModeChanged:Fire(v);end end local 
function v(w)if w==Enum.UserInputType.Touch then u((_x4c848695d39cp[16]));elseif w.Name:find(
(_x4c848695d39cp[17]))then u((_x4c848695d39cp[17]));elseif w==Enum.UserInputType.Keyboard or w.Name:find(
(_x4c848695d39cp[18]))then u((_x4c848695d39cp[4]));end end local function w(x)return h[x.KeyCode]or
h[x.UserInputType];end f.AimContext=nil; local x={[Enum.KeyCode.DPadLeft]=
(_x4c848695d39cp[19]),[Enum.KeyCode.DPadRight]=(_x4c848695d39cp[20]),[Enum.KeyCode.DPadUp]=(_x4c848695d39cp[21]),[
Enum.KeyCode.DPadDown]=(_x4c848695d39cp[22])};local y={};local function z(A)local B=x[A.
KeyCode];if not B or not f.AimContext then return nil; end local C,D=f.AimContext(
);if not C then return nil; end if(B==(_x4c848695d39cp[21])or B==(_x4c848695d39cp[22]))and not D then
return nil; end return B; end a.InputBegan:Connect(function(A,B)v(A.UserInputType);
if B then return; end if r[A.UserInputType]and(f.cursorFree()or s(A)or os.clock()
-o<0.25)then return; end local C=z(A);if C then y[A.KeyCode]=C; f.press(C);return;
end local D=w(A);if D then for E,F in ipairs(D)do f.press(F);end end end);a.
InputEnded:Connect(function(A)local B=y[A.KeyCode];if B then y[A.KeyCode]=nil; f.
release(B);return; end local C=w(A);if C then for D,E in ipairs(C)do f.release(E);
end end end);a.InputChanged:Connect(function(A)if A.KeyCode==Enum.KeyCode.
Thumbstick2 then local B=Vector2.new(A.Position.X,A.Position.Y);i=if B.Magnitude<
0.12 then Vector2.zero else B; if B.Magnitude>0.3 then u((_x4c848695d39cp[17]));end elseif A.
UserInputType==Enum.UserInputType.MouseMovement then if A.Delta.Magnitude>2 then
u((_x4c848695d39cp[4]));end elseif A.KeyCode==Enum.KeyCode.ButtonR2 or A.KeyCode==Enum
.KeyCode.ButtonL2 then local B=w(A);if B then for C,D in ipairs(B)do if A.
Position.Z>0.45 then f.press(D);elseif A.Position.Z<0.3 then f.release(D);end end
end end end);a.WindowFocusReleased:Connect(f.releaseAll);b.MenuOpened:Connect(f.
releaseAll);if a.TouchEnabled and not a.KeyboardEnabled then f.Mode=(_x4c848695d39cp[16]);elseif
a.GamepadEnabled and not a.KeyboardEnabled then f.Mode=(_x4c848695d39cp[17]);end return f;