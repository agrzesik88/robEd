-- Optional manual Studio test: place in ServerScriptService and run Play.
local shared=game:GetService("ReplicatedStorage"):WaitForChild("NeonShared")
local M=require(shared.Maze)
local C=require(shared.Config)
local E=require(shared.Economy)
local weights=0
for _,r in ipairs(C.Rarities) do weights+=r[2] end
assert(weights==1000)
local sum=0
for i=1,24 do sum+=C.Skins[i].chance end
assert(math.abs(sum-100)<.001)
for i=1,250 do
 local g,start=M.generate(C.Size,i,10)
 local dist=M.dist(g,C.Size,start)
 local count=0
 for k in pairs(g) do
  assert(dist[k]~=nil,"Disconnected path")
  local x,z=M.xy(k,C.Size)
  assert(x>1 and x<C.Size and z>1 and z<C.Size,"Open border")
  count+=1
 end
 assert(count>=97)
end
local p=E.new()
assert(E.roll(p,Random.new(1))==nil)
p.tokens=100
for i=1,100 do assert(E.roll(p,Random.new(i))) end
assert(p.tokens==0)
p.shards=8
local id
for i=2,24 do if not p.owned[tostring(i)] then id=i; break end end
if id then
 assert(E.craft(p,id)); assert(p.shards==0); assert(not E.craft(p,id))
end
assert(not E.craft(p,25)); assert(not E.craft(p,1.5))
print("NEON MAZE tests passed")
