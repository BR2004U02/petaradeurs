-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="66371629cf47"
local _x5aaea0c15351p={"\018\046\046\042\009\063\040\044\051\057\063","\049","\002\009\028\005\021\045\052\063\062","\041\046\040\051\052\061","","\046\059\056\054\063","\028\023\016","\096","\112"};for i,s in ipairs(_x5aaea0c15351p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),90))end;_x5aaea0c15351p[i]=table.concat(t)end;local a=game:GetService((_x5aaea0c15351p[1]));local b=require(script.Parent.Config);local
c={};local d=(setmetatable({},{__mode=(_x5aaea0c15351p[2])}));function c.data(e)local f=e:
GetAttribute((_x5aaea0c15351p[3]));if type(f)~=(_x5aaea0c15351p[4])or f==(_x5aaea0c15351p[5])then return{Attachments={},
Skins={}};end local g=d[e];if g and g.raw==f then return g.data; end local h,i=
pcall(a.JSONDecode,a,f);local j={Attachments={},Skins={}};if h and type(i)==
(_x5aaea0c15351p[6])then for k,l in ipairs(i.Attachments or{})do j.Attachments[l]=true; end
for k,l in ipairs(i.Skins or{})do j.Skins[l]=true; end end d[e]={raw=f,data=j};
return j; end function c.required(e)local f=b.Game.Customization or{};local g=f.
Ownership; if g==false then return false; end if type(g)==(_x5aaea0c15351p[6])and g[e]==false
then return false; end return true; end function c.has(e,f,g,h,i)if not c.
required(f)then return true; end if i and type(i.Attachments)==(_x5aaea0c15351p[6])then for j,
k in pairs(i.Attachments)do if k==h then return true; end end end local j=b.Game.
Customization or{};local k=if j.Starter==nil then{(_x5aaea0c15351p[7])}else j.Starter; if type(k)
==(_x5aaea0c15351p[6])then if table.find(k,h)or table.find(k,g..(_x5aaea0c15351p[8])..h)then return true; end
end if not e then return false; end local l=((c.data(e)))[f]or{};return l[h]==true
or l[g..(_x5aaea0c15351p[8])..h]==true or l[(_x5aaea0c15351p[9])]==true; end return c;