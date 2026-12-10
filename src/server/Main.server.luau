local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Market=game:GetService("MarketplaceService")
local Analytics=game:GetService("AnalyticsService")
local Lighting=game:GetService("Lighting")
local Tween=game:GetService("TweenService")
local Shared=RS:WaitForChild("NeonShared")
local C=require(Shared.Config)
local M=require(Shared.Maze)
local E=require(Shared.Economy)
local P=require(script.Parent.Profile)
Players.CharacterAutoLoads=false
Lighting.ClockTime=0
Lighting.Brightness=2
Lighting.Ambient=Color3.fromRGB(90,95,120)
local bloom=Instance.new("BloomEffect")
bloom.Intensity=.45; bloom.Size=16; bloom.Threshold=1; bloom.Parent=Lighting
local remote=Instance.new("RemoteEvent"); remote.Name="NeonAction"; remote.Parent=RS
local arenas=Instance.new("Folder"); arenas.Name="NeonArenas"; arenas.Parent=workspace
local sessions,slots,limits,passes={},{},{},{}
local rng=Random.new()
local n=C.Size
local closing=false
local function send(p,kind,data)
 if p.Parent==Players then remote:FireClient(p,kind,data) end
end
local function event(p,name,value)
 pcall(function() Analytics:LogCustomEvent(p,name,value or 1) end)
end
local function profile(p)
 local d=P.get(p)
 if not d then send(p,"status","Profile unavailable. Please rejoin."); return end
 local pass=passes[p]
 send(p,"profile",{tokens=d.tokens,shards=d.shards,clears=d.clears,best=d.best,owned=d.owned,equipped=pass and pass.equipped and 25 or d.equipped,mastery=d.mastery,runs=d.runs,pass=pass and pass.owned or false})
end
local function part(parent,name,size,pos,color,material,ball)
 local v=Instance.new("Part")
 v.Name=name; v.Size=size; v.Position=pos; v.Anchored=true; v.CanCollide=false; v.CanTouch=false; v.CanQuery=false; v.CastShadow=false
 v.Color=color; v.Material=material
 if ball then v.Shape=Enum.PartType.Ball end
 v.Parent=parent
 return v
end
local function point(a,k,y)
 local x,z=M.xy(k,n)
 return a.origin+Vector3.new((x-(n+1)/2)*C.Cell,y,(z-(n+1)/2)*C.Cell)
end
local function cleanup(p)
 local a=sessions[p]
 if a then sessions[p]=nil; a.folder:Destroy() end
end
local function hud(p,a)
 send(p,"hud",{score=a.score,lives=a.lives,left=a.left,power=math.max(0,math.ceil(a.power-os.clock())),world=C.Worlds[a.world].name,mode=a.mode,timeLeft=a.mode=="Sprint" and math.max(0,math.ceil(180-a.age)) or nil})
end
local function finish(p,a,cleared)
 if sessions[p]~=a then return end
 local d=P.get(p)
 if d then
  d.runs+=1; d.best=math.max(d.best,a.score)
  if cleared then
   d.clears+=1; d.tokens+=1
   local key=tostring(a.world)..":"..a.mode
   d.mastery[key]=(d.mastery[key] or 0)+1
  end
  task.spawn(event,p,cleared and "MazeCleared" or "MazeFinished",a.score)
 end
 send(p,"finish",{cleared=cleared,score=a.score,tokens=cleared and d and 1 or 0})
 cleanup(p); profile(p)
end
local function start(p,world,mode)
 local d=P.get(p)
 if not d or sessions[p] or not slots[p] then return end
 if type(world)~="number" or world%1~=0 or not C.Worlds[world] or d.clears<C.Worlds[world].unlock then return end
 if mode~="Explore" and mode~="Challenge" and mode~="Sprint" then return end
 local seed=mode=="Sprint" and (math.floor(os.time()/86400)*100+world) or rng:NextInteger(1,1000000000)
 local rules=C.Worlds[world]
 local grid,spawn=M.generate(n,seed,rules.loops)
 local folder=Instance.new("Folder"); folder.Name=tostring(p.UserId); folder.Parent=arenas
 local a={origin=Vector3.new(slots[p]*100,0,0),folder=folder,grid=grid,spawn=spawn,pos=spawn,dir=0,want=0,score=0,lives=mode=="Challenge" and 1 or 3,left=0,power=0,immune=os.clock()+2,world=world,mode=mode,step=0,age=0,ghosts={},pellets={},powers={},rng=Random.new(seed+1),began=false,paused=false,nextTick=os.clock(),tweens={}}
 sessions[p]=a
 local theme=C.Worlds[world].color
 part(folder,"Floor",Vector3.new(n*C.Cell,1,n*C.Cell),a.origin-Vector3.new(0,.6,0),Color3.fromRGB(9,12,24),Enum.Material.SmoothPlastic)
 local dist=M.dist(grid,n,spawn)
 local far={}
 local powerCandidates={}
 for k=1,n*n do
  if grid[k] and k~=spawn and dist[k]>=10 then table.insert(far,k); table.insert(powerCandidates,k) end
 end
 for _=1,math.min(4,#powerCandidates) do a.powers[table.remove(powerCandidates,a.rng:NextInteger(1,#powerCandidates))]=true end
 for k=1,n*n do
  if grid[k] then
   if k~=spawn then
    local special=a.powers[k]
    local size=special and 1.35 or .55
    a.pellets[k]=part(folder,"Spark",Vector3.new(size,size,size),point(a,k,.7),special and Color3.fromRGB(255,110,245) or Color3.fromRGB(255,234,155),Enum.Material.Neon,true)
    a.left+=1
   end
  else
   part(folder,"Wall",Vector3.new(C.Cell,2.4,C.Cell),point(a,k,1.2),Color3.fromRGB(13,25,48),Enum.Material.SmoothPlastic)
   part(folder,"Edge",Vector3.new(C.Cell-.18,.18,C.Cell-.18),point(a,k,2.5),theme,Enum.Material.Neon)
  end
 end
 local skin=passes[p] and passes[p].equipped and 25 or d.equipped
 a.avatar=part(folder,"Runner",Vector3.new(3,3,3),point(a,spawn,1.65),C.Skins[skin].color,Enum.Material.Neon,true)
 local function eye(body,x)
  local v=part(folder,"Eye",Vector3.new(.42,.52,.38),body.Position+Vector3.new(x,.62,1.08),Color3.fromRGB(15,20,35),Enum.Material.SmoothPlastic,true)
  v.Massless=true
  local weld=Instance.new("WeldConstraint"); weld.Part0=body; weld.Part1=v; weld.Parent=v; v.Anchored=false
 end
 eye(a.avatar,-.53); eye(a.avatar,.53)
 local colors={Color3.fromRGB(255,60,90),Color3.fromRGB(80,230,255),Color3.fromRGB(255,100,210),Color3.fromRGB(255,140,35)}
 for i=1,math.min(#far,math.min(4,2+math.floor(world/2)+(mode=="Challenge" and 1 or 0))) do
  local k=table.remove(far,a.rng:NextInteger(1,#far))
  local body=part(folder,"Ghost",Vector3.new(2.8,2.8,2.8),point(a,k,1.5),colors[i],Enum.Material.Neon,true)
  eye(body,-.48); eye(body,.48)
  table.insert(a.ghosts,{pos=k,home=k,body=body,color=colors[i],index=i})
 end
 send(p,"start",{origin=a.origin,world=C.Worlds[world].name}); hud(p,a)
 task.spawn(event,p,"MazeStarted",1)
end
local function move(a,body,k,y,seconds)
 if a.tweens[body] then a.tweens[body]:Cancel() end
 local tween=Tween:Create(body,TweenInfo.new(seconds,Enum.EasingStyle.Linear),{CFrame=CFrame.new(point(a,k,y))})
 a.tweens[body]=tween; tween:Play()
end
local function snap(a,body,k,y)
 if a.tweens[body] then a.tweens[body]:Cancel(); a.tweens[body]=nil end
 body.CFrame=CFrame.new(point(a,k,y))
end
local function collide(p,a,g)
 if a.pos~=g.pos then return false end
 if a.power>os.clock() then
  a.score+=150; g.pos=g.home; snap(a,g.body,g.home,1.5); send(p,"sound","ghost")
  return false
 end
 if a.immune>os.clock() then return false end
 a.lives-=1; send(p,"sound","hit")
 if a.lives<=0 then finish(p,a,false); return true end
 a.pos=a.spawn; a.dir=0; a.want=0; a.began=false; snap(a,a.avatar,a.spawn,1.65)
 a.immune=os.clock()+2; a.power=0
 for _,ghost in ipairs(a.ghosts) do ghost.pos=ghost.home; snap(a,ghost.body,ghost.home,1.5) end
 return true
end
local function tick(p,a,interval)
 if a.paused or not a.began then return end
 a.step+=1; a.age+=interval
 if a.mode=="Sprint" and a.age>=180 then finish(p,a,false); return end
 local desired=M.next(a.grid,n,a.pos,a.want)
 if desired then a.dir=a.want end
 local nextPos=M.next(a.grid,n,a.pos,a.dir)
 if nextPos then a.pos=nextPos; move(a,a.avatar,a.pos,1.65,interval*.85) end
 local pellet=a.pellets[a.pos]
 if pellet then
  pellet:Destroy(); a.pellets[a.pos]=nil; a.left-=1; a.score+=10
  if a.powers[a.pos] then a.power=os.clock()+8; a.score+=40; send(p,"sound","power") else send(p,"sound","pellet") end
 end
 if a.left==0 then finish(p,a,true); return end
 for _,g in ipairs(a.ghosts) do if collide(p,a,g) then if sessions[p]==a then hud(p,a) end; return end end
 local distance=M.dist(a.grid,n,a.pos)
 for _,g in ipairs(a.ghosts) do
  local powered=a.power>os.clock()
  g.body.Color=powered and Color3.fromRGB(70,80,255) or g.color
  local cadence=a.mode=="Challenge" and 2 or C.Worlds[a.world].ghostCadence
  if (a.step+g.index)%cadence==0 then
   local choices={}
   for dir=1,4 do local nk=M.next(a.grid,n,g.pos,dir); if nk then table.insert(choices,nk) end end
   local target
   if #choices>0 then
    if a.rng:NextNumber()<.18 then target=choices[a.rng:NextInteger(1,#choices)] else
     table.sort(choices,function(x,y)
      if powered then return distance[x]>distance[y] end
      return distance[x]<distance[y]
     end)
     target=choices[1]
    end
    g.pos=target; move(a,g.body,target,1.5,interval*.85)
   end
   if collide(p,a,g) then if sessions[p]==a then hud(p,a) end; return end
  end
 end
 hud(p,a)
end
local function checkPass(p)
 if C.PassId<=0 then return end
 local ok,owned=pcall(function() return Market:UserOwnsGamePassAsync(p.UserId,C.PassId) end)
 if ok and passes[p] then passes[p].owned=owned; profile(p) end
end
local function joined(p)
 local slot=0
 local used={}
 for _,s in pairs(slots) do used[s]=true end
 while used[slot] do slot+=1 end
 slots[p]=slot; passes[p]={owned=false,equipped=false}
 if not P.load(p) then if p.Parent==Players then p:Kick("Could not load your profile. Please retry shortly.") end; return end
 profile(p); task.spawn(checkPass,p)
end
Players.PlayerAdded:Connect(joined)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(joined,p) end
Players.PlayerRemoving:Connect(function(p)
 cleanup(p); slots[p]=nil; limits[p]=nil; passes[p]=nil; P.save(p,true)
end)
Market.PromptGamePassPurchaseFinished:Connect(function(p,id,bought)
 if bought and id==C.PassId and passes[p] then task.spawn(checkPass,p) end
end)
remote.OnServerEvent:Connect(function(p,action,x,y)
 if closing or type(action)~="string" or #action>20 then return end
 local now=os.clock(); local l=limits[p]
 if not l or now-l.start>=1 then l={start=now,count=0}; limits[p]=l end
 l.count+=1
 if l.count>25 then return end
 local d=P.get(p)
 if not d then return end
 local a=sessions[p]
 if action=="sync" then profile(p)
 elseif action=="start" then start(p,x,y)
 elseif action=="dir" and a and type(x)=="number" and x%1==0 and x>=1 and x<=4 then a.want=x; a.began=true
 elseif action=="pause" and a then
  if a.mode~="Sprint" then
   a.paused=not a.paused
   if a.paused then a.pauseAt=now else
    local elapsed=now-(a.pauseAt or now)
    if a.power>a.pauseAt then a.power+=elapsed end
    if a.immune>a.pauseAt then a.immune+=elapsed end
    a.nextTick=now; a.pauseAt=nil
   end
   send(p,"pause",a.paused)
  end
 elseif action=="quit" and a then cleanup(p); send(p,"finish",{cleared=false,score=0,tokens=0}); profile(p)
 elseif not a then
  if action=="roll" then
   local id,dupe=E.roll(d,rng)
   if id then send(p,"roll",{id=id,dupe=dupe}); profile(p); task.spawn(event,p,"EarnedCapsuleOpened",1) end
  elseif action=="craft" then if E.craft(d,x) then send(p,"status","Crafted!"); profile(p) end
  elseif action=="equip" and type(x)=="number" and x%1==0 and C.Skins[x] then
   if x==25 and passes[p] and passes[p].owned then passes[p].equipped=true; profile(p)
   elseif x<=24 and d.owned[tostring(x)] then d.equipped=x; if passes[p] then passes[p].equipped=false end; profile(p) end
  elseif action=="pass" and C.PassId>0 then send(p,"passPrompt",C.PassId)
  end
 end
end)
task.spawn(function()
 while not closing do
  task.wait(.035)
  local now=os.clock()
  for p,a in pairs(sessions) do
   if not P.get(p) then cleanup(p); send(p,"finish",{cleared=false,score=0,tokens=0}); send(p,"status","Profile expired. Please rejoin.")
   elseif now>=a.nextTick then
    local interval=C.Worlds[a.world].interval
    a.nextTick=now+interval
    tick(p,a,interval)
   end
  end
 end
end)
game:BindToClose(function()
 closing=true
 local pending=0
 for _,p in ipairs(Players:GetPlayers()) do pending+=1; task.spawn(function() P.save(p,true); pending-=1 end) end
 local deadline=os.clock()+25
 while pending>0 and os.clock()<deadline do task.wait(.1) end
end)
