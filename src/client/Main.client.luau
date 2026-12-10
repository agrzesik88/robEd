local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local SoundService=game:GetService("SoundService")
local Market=game:GetService("MarketplaceService")
local C=require(RS:WaitForChild("NeonShared").Config)
local remote=RS:WaitForChild("NeonAction")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="NeonMaze"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.Parent=player:WaitForChild("PlayerGui")
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent; return o
end
local dark=Color3.fromRGB(9,13,27)
local panel=Color3.fromRGB(20,29,53)
local accent=Color3.fromRGB(65,195,255)
local yellow=Color3.fromRGB(255,235,0)
local white=Color3.fromRGB(235,243,255)
local function round(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r or 10)}) end
local function label(parent,text,size,position,dimensions)
 return make("TextLabel",parent,{BackgroundTransparency=1,Text=text,TextColor3=white,TextSize=size,Font=Enum.Font.GothamBold,Position=position,Size=dimensions,TextWrapped=true})
end
local function button(parent,text,pos,size,fn)
 local b=make("TextButton",parent,{Text=text,TextColor3=white,TextSize=15,Font=Enum.Font.GothamBold,BackgroundColor3=panel,Position=pos,Size=size,TextWrapped=true,AutoButtonColor=true})
 round(b); b.Activated:Connect(fn); return b
end
local soundIds={pellet={"rbxasset://sounds/electronicpingshort.wav",1.3,.24},power={"rbxasset://sounds/electronicpingshort.wav",.7,.5},ghost={"rbxasset://sounds/electronicpingshort.wav",1.8,.4},hit={"rbxasset://sounds/uuhhh.mp3",1,.5},clear={"rbxasset://sounds/electronicpingshort.wav",1.05,.6},roll={"rbxasset://sounds/electronicpingshort.wav",.9,.5}}
local sounds={}
local muted=false
for name,def in pairs(soundIds) do
 sounds[name]=make("Sound",SoundService,{Name="Neon_"..name,SoundId=def[1],PlaybackSpeed=def[2],Volume=def[3]})
end
local function play(name)
 if not muted and sounds[name] then sounds[name]:Stop(); sounds[name]:Play() end
end
local root=make("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=dark,BorderSizePixel=0})
local title=label(root,"N E O N   M A Z E",32,UDim2.fromScale(.03,.025),UDim2.fromScale(.94,.1)); title.TextColor3=accent
local sub=label(root,"ARCADE  /  COLLECT  /  EXPLORE",15,UDim2.fromScale(.04,.12),UDim2.fromScale(.92,.045))
local stats=label(root,"Connecting...",16,UDim2.fromScale(.04,.17),UDim2.fromScale(.92,.07))
local status=label(root,"Collect sparks. Avoid ghosts. Earn capsules.",15,UDim2.fromScale(.04,.9),UDim2.fromScale(.92,.085))
local worldPanel=make("ScrollingFrame",root,{Position=UDim2.fromScale(.035,.26),Size=UDim2.fromScale(.44,.62),BackgroundColor3=panel,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
round(worldPanel)
local collection=make("ScrollingFrame",root,{Position=UDim2.fromScale(.5,.26),Size=UDim2.fromScale(.465,.62),BackgroundColor3=panel,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
round(collection)
local function layout(parent)
 make("UIPadding",parent,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
 make("UIListLayout",parent,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
end
layout(worldPanel); layout(collection)
local world=1
local modes={"Explore","Challenge","Sprint"}
local modeIndex=1
local profile
local playing=false
local origin=Vector3.new()
local worldButtons={}
local skinButtons={}
local function listButton(parent,text,height,fn)
 return button(parent,text,UDim2.new(),UDim2.new(1,-6,0,height),fn)
end
local function listLabel(parent,text,height)
 return label(parent,text,14,UDim2.new(),UDim2.new(1,-6,0,height))
end
listLabel(worldPanel,"SELECT WORLD",30)
for i,w in ipairs(C.Worlds) do
 worldButtons[i]=listButton(worldPanel,w.name,42,function()
  if profile and profile.clears>=w.unlock then world=i; for j,b in ipairs(worldButtons) do b.BackgroundColor3=j==world and Color3.fromRGB(38,88,125) or dark end end
 end)
end
local modeButton
modeButton=listButton(worldPanel,"Mode: Explore",42,function()
 modeIndex=modeIndex%#modes+1; modeButton.Text="Mode: "..modes[modeIndex]
end)
local startButton=listButton(worldPanel,"PLAY",48,function()
 if profile and not playing then remote:FireServer("start",world,modes[modeIndex]) end
end)
startButton.BackgroundColor3=Color3.fromRGB(20,115,155)
listLabel(worldPanel,"Explore: 3 lives | Challenge: 1 life | Daily Sprint: 180 sec",60)
local rollButton=listButton(collection,"Open earned capsule (1 token)",44,function() remote:FireServer("roll") end)
rollButton.BackgroundColor3=Color3.fromRGB(112,60,155)
listLabel(collection,"Free capsules only. Duplicates = 2 shards. Craft any standard skin for 8 shards.",68)
for i=1,24 do
 local s=C.Skins[i]
 skinButtons[i]=listButton(collection,s.name,55,function()
  if not profile then return end
  if profile.owned[tostring(i)] then remote:FireServer("equip",i) else remote:FireServer("craft",i) end
 end)
 skinButtons[i].TextColor3=s.color
end
if C.PassId>0 then
 skinButtons[25]=listButton(collection,"Chrome Founder (guaranteed)",55,function()
  if profile and profile.pass then remote:FireServer("equip",25) else remote:FireServer("pass") end
 end)
end
local function refresh(d)
 profile=d
 stats.Text=string.format("Capsules %d   |   Shards %d   |   Clears %d   |   Best %d",d.tokens,d.shards,d.clears,d.best)
 for i,w in ipairs(C.Worlds) do
  local locked=d.clears<w.unlock
  local total=0
  for _,mode in ipairs(modes) do total+=(d.mastery[tostring(i)..":"..mode] or 0) end
  worldButtons[i].Text=w.name..(locked and ("  •  "..w.unlock.." clears") or ("  •  "..total.." wins"))
  worldButtons[i].TextColor3=locked and Color3.fromRGB(140,150,175) or white
  worldButtons[i].BackgroundColor3=i==world and Color3.fromRGB(38,88,125) or dark
 end
 for i,b in pairs(skinButtons) do
  local s=C.Skins[i]
  local owned=i==25 and d.pass or d.owned[tostring(i)]
  local action=d.equipped==i and "Equipped" or owned and "Equip" or i==25 and "View purchase" or "Craft: 8 shards"
  b.Text=string.format("%s • %s%s\n%s",s.name,s.rarity,i<=24 and string.format(" • %.3g%%",s.chance) or "",action)
  b.BackgroundColor3=d.equipped==i and Color3.fromRGB(45,75,105) or dark
 end
end
local hud=make("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false})
local top=make("Frame",hud,{Position=UDim2.fromScale(.05,.01),Size=UDim2.fromScale(.9,.105),BackgroundColor3=dark,BackgroundTransparency=.18})
round(top)
local info=label(top,"",18,UDim2.fromScale(.02,0),UDim2.fromScale(.96,1))
local function direction(d) if playing then remote:FireServer("dir",d) end end
local controls=make("Frame",hud,{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(.025,.97),Size=UDim2.fromOffset(156,156),BackgroundTransparency=1})
button(controls,"▲",UDim2.fromOffset(52,0),UDim2.fromOffset(50,50),function() direction(1) end)
button(controls,"◀",UDim2.fromOffset(0,52),UDim2.fromOffset(50,50),function() direction(4) end)
button(controls,"▶",UDim2.fromOffset(104,52),UDim2.fromOffset(50,50),function() direction(2) end)
button(controls,"▼",UDim2.fromOffset(52,104),UDim2.fromOffset(50,50),function() direction(3) end)
button(hud,"Pause",UDim2.fromScale(.8,.78),UDim2.fromScale(.17,.075),function() remote:FireServer("pause") end)
button(hud,"Exit",UDim2.fromScale(.8,.87),UDim2.fromScale(.17,.075),function() remote:FireServer("quit") end)
local mute
local function toggleMute()
 muted=not muted; mute.Text=muted and "Sound OFF" or "Sound ON"
 if muted then for _,s in pairs(sounds) do s:Stop() end end
end
mute=button(gui,"Sound ON",UDim2.fromScale(.8,.13),UDim2.fromScale(.17,.055),toggleMute)
local pauseLabel=label(hud,"PAUSED",36,UDim2.fromScale(.2,.4),UDim2.fromScale(.6,.15)); pauseLabel.Visible=false
local keys={[Enum.KeyCode.W]=1,[Enum.KeyCode.Up]=1,[Enum.KeyCode.D]=2,[Enum.KeyCode.Right]=2,[Enum.KeyCode.S]=3,[Enum.KeyCode.Down]=3,[Enum.KeyCode.A]=4,[Enum.KeyCode.Left]=4,[Enum.KeyCode.DPadUp]=1,[Enum.KeyCode.DPadRight]=2,[Enum.KeyCode.DPadDown]=3,[Enum.KeyCode.DPadLeft]=4}
UIS.InputBegan:Connect(function(input,processed)
 if processed then return end
 local d=keys[input.KeyCode]
 if d then direction(d) elseif input.KeyCode==Enum.KeyCode.P and playing then remote:FireServer("pause") elseif input.KeyCode==Enum.KeyCode.M then toggleMute() end
end)
Run.RenderStepped:Connect(function()
 local camera=workspace.CurrentCamera
 if not camera then return end
 camera.CameraType=Enum.CameraType.Scriptable
 if playing then
  local ratio=camera.ViewportSize.X/math.max(1,camera.ViewportSize.Y)
  local scale=math.max(1,1.35/math.max(.4,ratio))
  camera.FieldOfView=55
  camera.CFrame=CFrame.lookAt(origin+Vector3.new(0,105*scale,48*scale),origin)
 else camera.CFrame=CFrame.lookAt(Vector3.new(0,110,50),Vector3.zero) end
end)
remote.OnClientEvent:Connect(function(kind,data)
 if kind=="profile" then refresh(data)
 elseif kind=="start" then
  origin=data.origin; playing=true; root.Visible=false; hud.Visible=true; pauseLabel.Visible=false
  info.Text=data.world.." | Move with WASD or arrows"
 elseif kind=="hud" then
  info.Text=string.format("%s  |  Score %d  |  Lives %d  |  Left %d%s",data.world,data.score,data.lives,data.left,(data.power>0 and ("  |  POWER "..data.power.."s") or "")..(data.timeLeft and ("  |  "..data.timeLeft.."s") or ""))
 elseif kind=="finish" then
  playing=false; root.Visible=true; hud.Visible=false; pauseLabel.Visible=false
  status.Text=string.format("%s   •   Score %d   •   Capsules +%d",data.cleared and "MAZE CLEARED!" or "Run ended",data.score,data.tokens)
  if data.cleared then play("clear") end
 elseif kind=="roll" then
  local s=C.Skins[data.id]
  status.Text=s.name.."  •  "..s.rarity..(data.dupe and "  •  Duplicate +2 shards" or "  •  New collection item!")
  play("roll")
 elseif kind=="sound" then play(data)
 elseif kind=="pause" then pauseLabel.Visible=data
 elseif kind=="status" then status.Text=data
 elseif kind=="passPrompt" and C.PassId>0 and data==C.PassId then Market:PromptGamePassPurchase(player,data) end
end)
task.spawn(function()
 for _=1,12 do
  if profile then break end
  remote:FireServer("sync"); task.wait(2)
 end
 if not profile then status.Text="Unable to load profile. Try rejoining." end
end)
