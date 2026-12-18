-- Copyright 2026 XSF (xsfshooter.com). Proprietary XSF; existing license terms apply.
-- XSF-BUILD {"version":"3.1.1","owner":"XSF","fingerprint":"runtime-marker","encoding":"xor-string-pool-v1"}
local _xsfBuildFingerprint="7ca6a249adf1"
local _x5ced231c4072p={"\026\046\061\049\057","\029","\030\109","\030\110"};for i,s in ipairs(_x5ced231c4072p)do local t=table.create(#s);for j=1,#s do t[j]=string.char(bit32.bxor(string.byte(s,j),92))end;_x5ced231c4072p[i]=table.concat(t)end;local a=require(script.Parent.UI);local b={};function b.mark(c,d,e)local f=a.new(
(_x5ced231c4072p[1]),c,{Size=UDim2.fromOffset(d,d)});local g=math.max(math.floor(d*0.075+0.5),
1);local h=math.floor(d*0.3);for i,j in ipairs({{0,0},{1,0},{0,1},{1,1}})do local
k,l=j[1],j[2];a.new((_x5ced231c4072p[1]),f,{AnchorPoint=Vector2.new(k,l),Position=UDim2.
fromScale(k,l),Size=UDim2.fromOffset(h,g),BackgroundColor3=e,
BackgroundTransparency=0});a.new((_x5ced231c4072p[1]),f,{AnchorPoint=Vector2.new(k,l),Position
=UDim2.fromScale(k,l),Size=UDim2.fromOffset(g,h),BackgroundColor3=e,
BackgroundTransparency=0});end local i=math.floor(d*0.66);local j=math.max(math.
floor(d*0.13+0.5),2);a.new((_x5ced231c4072p[1]),f,{Name=(_x5ced231c4072p[2]),AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(j,i),Rotation=45,
BackgroundColor3=e,BackgroundTransparency=0});local k=i*0.5-j*0.6; local l=(k*0.5+
j*0.6)/math.sqrt(2);a.new((_x5ced231c4072p[1]),f,{Name=(_x5ced231c4072p[3]),AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.new(0.5,-l,0.5,-l),Size=UDim2.fromOffset(j,k),Rotation=-45,
BackgroundColor3=e,BackgroundTransparency=0});a.new((_x5ced231c4072p[1]),f,{Name=(_x5ced231c4072p[4]),
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,l,0.5,l),Size=UDim2.
fromOffset(j,k),Rotation=-45,BackgroundColor3=e,BackgroundTransparency=0});return
f; end return b;