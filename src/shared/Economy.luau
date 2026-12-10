local C=require(script.Parent.Config)
local E={}
function E.new()
 return {tokens=0,shards=0,clears=0,best=0,owned={["1"]=true},equipped=1,mastery={},runs=0}
end
function E.roll(p,rng)
 if p.tokens<1 then return nil end
 p.tokens-=1
 local roll=rng:NextInteger(1,1000); local sum=0
 for r,row in ipairs(C.Rarities) do
  sum+=row[2]
  if roll<=sum then
   local id=(r-1)*4+rng:NextInteger(1,4)
   local dupe=p.owned[tostring(id)]==true
   if dupe then p.shards+=2 else p.owned[tostring(id)]=true end
   return id,dupe
  end
 end
end
function E.craft(p,id)
 if type(id)~="number" or id%1~=0 or id<1 or id>24 or p.owned[tostring(id)] or p.shards<8 then return false end
 p.shards-=8; p.owned[tostring(id)]=true; return true
end
return E
