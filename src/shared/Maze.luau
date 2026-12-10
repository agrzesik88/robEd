local M={}
M.Dirs={{0,-1},{1,0},{0,1},{-1,0}}
function M.key(x,z,n) return (z-1)*n+x end
function M.xy(k,n) return (k-1)%n+1,math.floor((k-1)/n)+1 end
function M.next(g,n,k,d)
 local v=M.Dirs[d]
 if not v then return nil end
 local x,z=M.xy(k,n)
 x+=v[1]; z+=v[2]
 if x<1 or z<1 or x>n or z>n then return nil end
 local nk=M.key(x,z,n)
 return g[nk] and nk or nil
end
function M.generate(n,seed,loops)
 local rng=Random.new(seed)
 local start=M.key(2,2,n)
 local g={[start]=true}
 local stack={start}
 while #stack>0 do
  local k=stack[#stack]
  local x,z=M.xy(k,n)
  local choices={}
  for _,v in ipairs(M.Dirs) do
   local nx,nz=x+2*v[1],z+2*v[2]
   if nx>1 and nz>1 and nx<n and nz<n then
    local nk=M.key(nx,nz,n)
    if not g[nk] then table.insert(choices,{nk,M.key(x+v[1],z+v[2],n)}) end
   end
  end
  if #choices==0 then table.remove(stack) else
   local c=choices[rng:NextInteger(1,#choices)]
   g[c[1]]=true; g[c[2]]=true; table.insert(stack,c[1])
  end
 end
 local candidates={}
 for z=2,n-1 do for x=2,n-1 do
  local k=M.key(x,z,n)
  if not g[k] and ((g[k-1] and g[k+1]) or (g[k-n] and g[k+n])) then table.insert(candidates,k) end
 end end
 for _=1,math.min(loops,#candidates) do g[table.remove(candidates,rng:NextInteger(1,#candidates))]=true end
 return g,start
end
function M.dist(g,n,target)
 local out={[target]=0}; local q={target}; local i=1
 while i<=#q do
  local k=q[i]; i+=1
  for d=1,4 do
   local nk=M.next(g,n,k,d)
   if nk and out[nk]==nil then out[nk]=out[k]+1; table.insert(q,nk) end
  end
 end
 return out
end
return M
