local DS=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local E=require(game.ReplicatedStorage.NeonShared.Economy)
local P={}
local sessions={}
local studio=Run:IsStudio()
local store=DS:GetDataStore("NeonProfiles_v1")
local function key(p) return "u:"..p.UserId end
function P.load(p)
 local token=Http:GenerateGUID(false)
 local data
 if studio then data=E.new() else
  local ok,result=pcall(function()
   return store:UpdateAsync(key(p),function(old)
    if type(old)=="table" and old.owner and (old.expires or 0)>os.time() then return nil end
    return {owner=token,expires=os.time()+180,data=type(old)=="table" and old.data or E.new()}
   end)
  end)
  if not ok or not result or result.owner~=token then return false end
  data=result.data
 end
 local defaults=E.new()
 for k,v in pairs(defaults) do if type(data[k])~=type(v) then data[k]=v end end
 data.owned["1"]=true
 if not data.owned[tostring(data.equipped)] or data.equipped>24 then data.equipped=1 end
 sessions[p]={token=token,data=data,expires=os.time()+180,busy=false,closing=false}
 if p.Parent~=Players then P.save(p,true); return false end
 return true
end
function P.get(p)
 local s=sessions[p]
 if not s or s.closing or (not studio and s.expires<=os.time()+10) then return nil end
 return s.data
end
function P.save(p,release)
 local s=sessions[p]
 if not s then return end
 if release then
  s.closing=true
  local deadline=os.clock()+12
  while s.busy and os.clock()<deadline do task.wait(.1) end
 end
 if s.busy then return end
 s.busy=true
 if studio then
  s.busy=false
  if release then sessions[p]=nil end
  return
 end
 local snapshot=Http:JSONDecode(Http:JSONEncode(s.data))
 local ok,result=pcall(function()
  return store:UpdateAsync(key(p),function(old)
   if type(old)~="table" or old.owner~=s.token or (old.expires or 0)<=os.time() then return nil end
   if release then return {data=snapshot,expires=0} end
   return {data=snapshot,owner=s.token,expires=os.time()+180}
  end)
 end)
 if ok and result then s.expires=result.expires
 elseif ok then s.expires=0
 else warn("NeonMaze save failed",p.UserId) end
 s.busy=false
 if release then sessions[p]=nil end
end
task.spawn(function()
 while task.wait(45) do
  for p,s in pairs(sessions) do if not s.closing then task.spawn(P.save,p,false) end end
 end
end)
return P
