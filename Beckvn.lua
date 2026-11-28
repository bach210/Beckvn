-- [Beckvn] V4.0 | Ultimate Edition | Standalone Luau | Mobile | Blox Fruits
-- No keys or third-party loaders. Optional fruit-hop reload uses the existing Beckvn GitHub URL; server list uses Roblox API.
-- Experimental build: live Blox Fruits / Delta compatibility is not runtime verified.
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local Run = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local Workspace = game:GetService('Workspace')
local Collection = game:GetService('CollectionService')
local VU = game:GetService('VirtualUser')
local player = Players.LocalPlayer
if not player then return end
local env = (type(getgenv) == 'function' and getgenv()) or _G
if type(env.BeckvnShutdown) == 'function' then pcall(env.BeckvnShutdown) end
local alive = true
local connections, marks = {}, {}
local S = { mode = 'Idle', status = 'Sẵn sàng', target = '—', quest = '—', performance = false,
    players = false, fruits = false, bosses = false, chests = false, compact = false,
    speed = 220, height = 5, fastAttack = false, attackDelay = .13, autoFruit = false, autoFruitPatrol = true, bossName = 'Nearest', fps = 0, errors = 0, lastError = 'Không có' }
S.fixLag=false; S.quality='ultra'; S.smartReach=true; S.attackRates={.20,.17,.15,.13,.10,.08,.06,.05,.04,.03,.025,.02,.015,.01}; S.farmHeights={4,5,6,7,8,9,10,12,14,16,18,20,24,28,32}; S.notifications=true; S.targetEnabled=false; S.targetLevel=0
S.bringMob=false; S.bringRadius=120; S.autoEquip=false; S.weaponType='Melee'; S.weaponName=''; S.smartZone=false; S.autoStats=false; S.statBatch=3; S.statChoices={Melee=true,Defense=true,Sword=false,Gun=false,['Demon Fruit']=false}; S.autoStore=false; S.autoHopFruit=false; S.notifyWeapons=true; S.notifyTypes={Melee=true,Sword=true,Gun=true,['Blox Fruit']=true}; S.hopWait=90
local V6={cleanupGraphics=function() end,cleanupBlack=function() end,configPath='Beckvn_Ultimate_Config.json',hasFileAPI=type(readfile)=='function' and type(writefile)=='function'}
;(function()
    if not V6.hasFileAPI then return end
    if type(isfile)=='function' then local ok,exists=pcall(isfile,V6.configPath); if ok and not exists then return end end
    local ok,raw=pcall(readfile,V6.configPath); if not ok or type(raw)~='string' or #raw>16384 then return end
    local good,d=pcall(function() return game:GetService('HttpService'):JSONDecode(raw) end)
    if not good or type(d)~='table' or d.version~=1 then return end
    for _,k in ipairs({'performance','compact','fastAttack','fixLag','notifications','autoFruitPatrol','smartReach','smartZone','notifyWeapons'}) do
        if type(d[k])=='boolean' then S[k]=d[k] end
    end
    if d.quality=='balanced' or d.quality=='low' or d.quality=='ultra' then S.quality=d.quality end
    for k,opts in pairs({speed={120,180,220,280},height=S.farmHeights,attackDelay=S.attackRates}) do
        if table.find(opts,d[k]) then S[k]=d[k] end
    end
    if type(d.targetLevel)=='number' and d.targetLevel>=1 and d.targetLevel<=1000000 then S.targetLevel=math.floor(d.targetLevel) end
    if type(d.weaponType)=='string' and table.find({'Melee','Sword','Gun','Blox Fruit'},d.weaponType) then S.weaponType=d.weaponType end
    if type(d.weaponName)=='string' then S.weaponName=d.weaponName:sub(1,100) end
    if type(d.statChoices)=='table' then for k in pairs(S.statChoices) do if type(d.statChoices[k])=='boolean' then S.statChoices[k]=d.statChoices[k] end end end
    if type(d.notifyTypes)=='table' then for k in pairs(S.notifyTypes) do if type(d.notifyTypes[k])=='boolean' then S.notifyTypes[k]=d.notifyTypes[k] end end end
    if table.find({1,3,5,10,20,50},d.statBatch) then S.statBatch=d.statBatch end
    if table.find({60,90,120,180},d.hopWait) then S.hopWait=d.hopWait end
    if type(d.bx)=='number' and type(d.by)=='number' then V6.bubblePosition={x=math.clamp(d.bx,0,1),y=math.clamp(d.by,0,1)} end
    if type(d.x)=='number' and type(d.y)=='number' and d.x>=0 and d.x<=1 and d.y>=0 and d.y<=1 then V6.savedPosition={x=d.x,y=d.y} end
end)()
local started = os.clock()
local movementRoot, movementGoal, travelGoal
local motion, motionHold, motionError = nil, false, 0
local fruitTick, resetFruit
local questText, nearbyNames = '—', '—'
local attackMethod, methodSince, methodDamage = nil,0,0
local damageTotal = 0
-- Track replicated quest progress; never count arbitrary enemy kills as confirmed quest completion.
local QP={key=nil,done=nil,total=nil,holdUntil=0,completeAt=nil,confirmed=0,firstLevel=nil,firstBeli=nil}
local function resetProgress(key)
    QP.pinned=nil; QP.seen=false; QP.acceptedAt=nil; QP.unknownAt=nil; QP.pendingAt=nil; QP.hiddenAt=nil; QP.lastVisibleAt=nil; QP.phase="Idle"; QP.key=key; QP.done=nil; QP.total=nil; QP.holdUntil=0; QP.completeAt=nil; QP.scanAt=-10; QP.scanDone=nil; QP.scanTotal=nil; QP.kills=0; QP.lastKillAt=nil; QP.tracked=nil; QP.observed={}; QP.lastAliveHP=nil; QP.forceStart=false
end
local function parseProgress(text,expected)
    if type(text)~='string' or type(expected)~='number' then return nil end
    local clean=text:gsub('<[^>]+>',''):lower()
    for _,pattern in ipairs({'(%d+)%s*/%s*(%d+)','(%d+)%s+of%s+(%d+)'}) do
        for a,b in clean:gmatch(pattern) do
            local n,d=tonumber(a),tonumber(b)
            if d==expected and n>=0 and n<=d then return n,d end
        end
    end
end
local epoch=0
local lastAttack, lastQuest, lastRemoteError = 0, 0, 0
local questCache, guideCache, questLevelCache, selectedQuest, selectedQuestSea
local lastQuestResolve, questResolveError = -10, nil
local remoteBusy = false
local refreshToggles = function() end
local lockedEnemy, lastHP, lastDamage, attackAttempts, lastAttackMethod = nil,nil,0,0,'—'
local chestTarget, chestArrival, chestCooldown, patrolIndex = nil,0,{},0
local fruitCount, chestCount = 0,0
local spawnMemory = {}
local chestTick
local modeVN={Idle='Đang chờ',Level='Cày cấp độ',Mastery='Cày thông thạo',Boss='Săn boss',Travel='Di chuyển',Chest='Nhặt rương'}
local function connect(signal, fn)
    local c = signal:Connect(fn); table.insert(connections, c); return c
end
local function report(context, err)
    S.errors = S.errors + 1; S.lastError = context .. ': ' .. tostring(err):sub(1, 140)
end
local function safe(context, fn, ...)
    local ok, result = pcall(fn, ...)
    if not ok then report(context, result); return nil end
    return result
end
local function status(s, target) S.status = s; S.target = target or '—' end
local function character()
    local c = player.Character
    local h = c and c:FindFirstChildOfClass('Humanoid')
    local r = c and c:FindFirstChild('HumanoidRootPart')
    if c and h and r and h.Health > 0 then return c, h, r end
end
local function sea()
    return ({[2753915549] = 1, [4442272183] = 2, [7449423635] = 3})[game.PlaceId] or 0
end
local function dataValue(name)
    local d = player:FindFirstChild('Data'); local v = d and d:FindFirstChild(name)
    if v and v:IsA('ValueBase') then return v.Value end
end
local function level() return tonumber(dataValue('Level')) end
local function norm(s)
    return tostring(s or ''):lower():gsub('%b[]', ''):gsub('[^%a%d]', '')
end
local function mobKey(v)
    return norm(tostring(v):gsub('[Ll][Vv]%.?%s*%d+', ''):gsub('%s*%d+$',''))
end
local function sameMob(a,b)
    local x,y=mobKey(a),mobKey(b)
    if x=='' or y=='' then return false end
    return x==y or x==y..'s' or y==x..'s' or x==y..'es' or y==x..'es' or (y:sub(-1)=='y' and x==y:sub(1,-2)..'ies') or (x:sub(-1)=='y' and y==x:sub(1,-2)..'ies')
end
local function contains(s, part)
    return tostring(s):lower():find(tostring(part):lower(), 1, true) ~= nil
end
local function positionOf(v)
    if typeof(v) == 'CFrame' then return v end
    if typeof(v) == 'Vector3' then return CFrame.new(v) end
    if typeof(v) == 'Instance' then
        if v:IsA('BasePart') then return v.CFrame end
        if v:IsA('Model') then return v:GetPivot() end
        if v:IsA('Attachment') then return v.WorldCFrame end
    end
    if type(v) == 'table' then
        local cf = v.CFrame or v.Position
        if typeof(cf) == 'CFrame' then return cf end
        if typeof(cf) == 'Vector3' then return CFrame.new(cf) end
    end
end
-- One physical controller for travel and hover; no overlapping tweens or root snaps.
local function stopMove()
    if S.releaseGroup then S.releaseGroup() end
    if motion then
        for _,obj in ipairs(motion.objects) do if obj.Parent then obj:Destroy() end end
        if movementRoot and movementRoot.Parent then movementRoot.AssemblyLinearVelocity=Vector3.zero; movementRoot.AssemblyAngularVelocity=Vector3.zero end
        if motion.hum and motion.hum.Parent then motion.hum.AutoRotate=motion.autoRotate end
        for part,old in pairs(motion.collisions) do if part.Parent then part.CanCollide=old end end
    end
    motion=nil; movementRoot=nil; movementGoal=nil; motionHold=false; motionError=0; S.hoverAnchor=nil
end
local function moveTo(cf,hold)
    local c,h,root=character()
    if not root or typeof(cf)~='CFrame' then stopMove(); return false end
    local distance=(root.Position-cf.Position).Magnitude
    if not hold and distance<=3 then stopMove(); return true end
    if not motion or movementRoot~=root then
        stopMove()
        local a=Instance.new('Attachment'); a.Name='BeckvnMotion'; a.Parent=root
        local pos=Instance.new('AlignPosition'); pos.Name='BeckvnPosition'; pos.Mode=Enum.PositionAlignmentMode.OneAttachment
        pos.Attachment0=a; pos.ApplyAtCenterOfMass=true; pos.RigidityEnabled=false
        pos.MaxForce=math.max(100000,root.AssemblyMass*4500); pos.MaxVelocity=S.speed; pos.Responsiveness=35
        pos.Position=root.Position; pos.Parent=root
        local rot=Instance.new('AlignOrientation'); rot.Name='BeckvnOrientation'; rot.Mode=Enum.OrientationAlignmentMode.OneAttachment
        rot.Attachment0=a; rot.RigidityEnabled=false; rot.MaxTorque=math.max(100000,root.AssemblyMass*4500)
        rot.Responsiveness=18; rot.CFrame=root.CFrame.Rotation; rot.Parent=root
        motion={objects={pos,rot,a},pos=pos,rot=rot,hum=h,autoRotate=h.AutoRotate,collisions={},character=c}
        movementRoot=root; h.AutoRotate=false
    end
    movementGoal=cf; motionHold=hold==true; motionError=distance
    return distance<=3
end
connect(Run.Heartbeat,function(dt)
    if not alive or not motion then return end
    local _,h,r=character()
    if not r or r~=movementRoot or not movementGoal then stopMove(); return end
    local m=motion
    -- Keep the controller's goal continuous, including when the enemy moves.
    local goal=movementGoal.Position
    motionError=(r.Position-goal).Magnitude
    m.pos.MaxVelocity=motionHold and math.min(S.speed,math.max(12,motionError*7)) or S.speed
    if motionHold and (r.Position-goal).Magnitude<16 then
        m.pos.Position=m.pos.Position:Lerp(goal,1-math.exp(-dt*20))
    else m.pos.Position=goal end
    m.rot.CFrame=movementGoal.Rotation
    for _,part in ipairs(m.character:GetChildren()) do
        if part:IsA('BasePart') then
            if m.collisions[part]==nil then m.collisions[part]=part.CanCollide end
            if part.CanCollide then part.CanCollide=false end
        end
    end
end)
local function clearMarks()
    for part, m in pairs(marks) do m.gui:Destroy(); marks[part] = nil end
end
local function shutdown()
    if not alive then return end
    alive = false; stopMove(); clearMarks(); V6.cleanupGraphics(); V6.cleanupBlack()
    for _, c in ipairs(connections) do c:Disconnect() end
    env.BeckvnShutdown = nil
end
-- Native UI, no asset libraries.
local C = {bg=Color3.fromRGB(10,15,15), panel=Color3.fromRGB(15,24,23), card=Color3.fromRGB(21,32,29),
    stroke=Color3.fromRGB(42,65,55), green=Color3.fromRGB(133,230,182), selected=Color3.fromRGB(25,58,44),
    text=Color3.fromRGB(238,245,241), muted=Color3.fromRGB(161,179,170), danger=Color3.fromRGB(242,151,146)}
local function create(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent; return obj
end
local function round(o,n) create('UICorner',o,{CornerRadius=UDim.new(0,n or 10)}) end
local function outline(o) return create('UIStroke',o,{Color=C.stroke,Thickness=1,Transparency=.25,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function label(p,t,x,y,w,h,size,color,bold)
    return create('TextLabel',p,{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),Size=UDim2.new(1,w,0,h),
        Text=t,TextColor3=color or C.text,TextSize=size or 13,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(p,t,sz,pos,bg,fn)
    local b=create('TextButton',p,{Text=t,Size=sz,Position=pos or UDim2.new(),BackgroundColor3=bg or C.card,
        TextColor3=C.text,TextSize=13,Font=Enum.Font.GothamMedium,BorderSizePixel=0,AutoButtonColor=true})
    round(b,13); if fn then connect(b.Activated,fn) end; return b
end
-- Lucide image IDs from public Roblox icon mapping. No runtime library or loader.
local icons={Home='10723407389',Farm='10734975486',ESP='10723346959',Travel='10734886004',Settings='10734950309',Chest='10734909540',Bolt='10734963191',Arrow='10709791437'}
local function drawIcon(parent,kind,color,x,y)
    local f=create('ImageLabel',parent,{Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(x or 0,y or 0),BackgroundTransparency=1,Image='rbxassetid://'..(icons[kind] or icons.Settings),ImageColor3=color,ScaleType=Enum.ScaleType.Fit})
    return f,{f}
end
local gui = create('ScreenGui',nil,{Name='BeckvnHub',ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=1000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local mounted = false
if type(gethui) == 'function' then mounted = pcall(function() gui.Parent = gethui() end) and gui.Parent ~= nil end
if not mounted then mounted = pcall(function() gui.Parent = game:GetService('CoreGui') end) and gui.Parent ~= nil end
if not mounted then gui.Parent = player:WaitForChild('PlayerGui') end
local parent = gui.Parent
for _,o in ipairs(parent:GetChildren()) do if o ~= gui and o.Name == gui.Name and o:IsA('ScreenGui') then o:Destroy() end end
connect(gui.Destroying,shutdown)
env.BeckvnShutdown = function() shutdown(); if gui.Parent then gui:Destroy() end end
local shell=create('Frame',gui,{BackgroundColor3=C.bg,BorderSizePixel=0,Active=true,ClipsDescendants=true,Size=UDim2.fromOffset(500,340)})
round(shell,20); outline(shell)
local header=create('Frame',shell,{BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0,Active=true,Size=UDim2.new(1,0,0,54)})
create('UIGradient',header,{Color=ColorSequence.new(Color3.fromRGB(32,65,51),Color3.fromRGB(13,21,20)),Rotation=8})
create('Frame',header,{BackgroundColor3=C.stroke,BorderSizePixel=0,Size=UDim2.new(1,-24,0,1),Position=UDim2.new(0,12,1,-1)})
local logo=create('TextLabel',header,{BackgroundColor3=C.selected,Position=UDim2.fromOffset(12,10),Size=UDim2.fromOffset(34,34),Text='B',Font=Enum.Font.GothamBold,TextSize=23,TextColor3=C.green,BorderSizePixel=0}); round(logo,12); outline(logo); create('UIGradient',logo,{Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(176,211,191)),Rotation=90})
label(header,'[Beckvn]',55,7,-145,22,17,C.text,true)
label(header,'ULTIMATE  /  V4.0',55,29,-145,16,10,C.muted,false)
local hide=button(header,'−',UDim2.fromOffset(36,34),UDim2.new(1,-82,0,10),C.card)
local close=button(header,'×',UDim2.fromOffset(36,34),UDim2.new(1,-42,0,10),C.card,function() env.BeckvnShutdown() end)
local bubble
bubble=button(gui,'B',UDim2.fromOffset(56,56),UDim2.fromOffset(14,78),C.selected)
bubble.TextColor3=C.green; bubble.TextSize=24; bubble.Visible=false; bubble.AutoButtonColor=false; bubble:FindFirstChildOfClass('UICorner').CornerRadius=UDim.new(0,28); outline(bubble)
;(function()
    local assetFn=getcustomasset or getsynasset
    if type(assetFn)~='function' or type(writefile)~='function' then return end
    local ok,asset=pcall(function()
        local encoded='iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAIAAAAErfB6AAABCGlDQ1BJQ0MgUHJvZmlsZQAAeJxjYGA8wQAELAYMDLl5JUVB7k4KEZFRCuwPGBiBEAwSk4sLGHADoKpv1yBqL+viUYcLcKakFicD6Q9ArFIEtBxopAiQLZIOYWuA2EkQtg2IXV5SUAJkB4DYRSFBzkB2CpCtkY7ETkJiJxcUgdT3ANk2uTmlyQh3M/Ck5oUGA2kOIJZhKGYIYnBncAL5H6IkfxEDg8VXBgbmCQixpJkMDNtbGRgkbiHEVBYwMPC3MDBsO48QQ4RJQWJRIliIBYiZ0tIYGD4tZ2DgjWRgEL7AwMAVDQsIHG5TALvNnSEfCNMZchhSgSKeDHkMyQx6QJYRgwGDIYMZAKbWPz9HbOBQAAAiXklEQVR42u1de1hU1drfe/bsud8ZZrjOKKCggOIlE8UQNEmsTLOEvNVRM7/UU32nOuc7ZfacL+05ejIz03g+TS21UkQ0b6koYoqIxsUbiCAwXOUywFz39ftj6W7iMg4KwwzM+4cPwszaa6/fet/13hdMURTU0wTDMARBNE13+ifm97Y/9x51OhnnPPrJZ25nku3+2tWHWZCH+jXBj8HBztz+doRBHw7VgyN3ZMQemSQY5zEB7tXVefI3ZEZwfKg+lNi9t+08Itojop2lL/S2Nuc6mpHzycPB/ZxYj8033aJeYl+aprsa+TGe+Bjv9eTPhWH4CZ/b6QjdU7KcL3a6pXk9np7S29qNK5jREASx3WKu/RiGvhHRPSKsnmQoIHv/kDN2pZAdQf3IR7ggzz3h+jNrBV7Qo2T1c4nV5Rnc4/6HxzsC3eikdE2n9wOAHfRcu8XK9nvtyWMHe6gDwLYaTW9v/ye3/OwrWe0UNKdZwH2yCB4OHujU+RnsXkrHQDt0u6Wf9n240EM9hXpHyGEY9ohojxb9BJqC85UXD7WjJ/JF2z8G3MuY7udKloc8ItpFlUkPeexgD8A9oU85n/oqZ8OZ6wDbkIeDe2VPeJQsD/WjM9gJgtoFzwIXV/3sr5hHyern5HJJd+5+TDp//vaf6OFgDwe7Env1m8hgu1Oz997Io0X38/3kEdGuqBh7AHYqmUwmHMfdFGYPwI8gi8Wiq9QhCOKmgtoD8CMoLy9PIpUgCOIR0f3w6C0uLjYajT4+Pu6rZ3kA7hJds9l84sSJ0aNGu/WLsAYyhPb1pj179gQGBMoVco+Z1A+xz83NzTqfNS1hmru/y8AFuKv6YBiGDQbDmjVrXnn1FaFQ6O5eM3an5nz/8AU+9lts3LiRy+VOnz69H6wDG/LQn7dFTk5OSkrK/v373df2/dMbdeqLHpgpzUBzTkxMHDRo0HfffefuK+BOTVicthybNm26ffv2tm3b+s17sbpSQAYgxvn5+V988cVbb70VGhrq+J5wcS3SvcOFPdib1WKxJCcn19fXH04/7KX06jdbnO2ysPXe5zullJSUzMzM7du3eym9uhrTHVF3RQ42mUx6vd5gMGAYRpKkxWIBk6RpmiAIgiBAhwaKokiSJAgCx3GCIEiSJHDCilkJgqAoisViga/AEAyzYBiGWSwWiqICgeBBZTQMs9lsgiDGjRuHYVhiYuKIESN27NhRUFAAngtBEIqiQqFQIBDIZDKFQsHlct0ObFfkYJIkzSZzc3Pz/fv3q6qqysrKqqura2pqdDpdQ0OD0WjEcRxBEARBGBRt/2Xwe/CGDwl8HuwS8AEMw7Ra7cGDB7/44gsURT/55JO8vLykpCSj0YhhGPgMiqIoisrlcl9f36CgoLFjx0ZHR0dERKAo6hYwPyYH92ouS6fi0WQ0tbW11dXV3bx18/r167m5uUVFRffv38dxHODX6RcRBEFRlM1mA8OPoiiwA4AAQBBkx44dJEmuWrVqwYIFH3/88cKFC48cOQLDMEmS7VxdFEVRFAXDsJeX19NPP71gwYKEhAQ+n+/iGLtcx3cHISdJsrq6+trVa2cyzmRlZRUVFZEkyeVyAY9CD2MJCILweDwAGCNaAStbrdbly5evWLFi5cqVGIZ99dVXd+7cSU5OtlqtQPi3ey4zIIqiHA5HIBBER0d/+OGHYWFhzMid9ud3RN0d6ADbh1yv12dlZR08ePDUqVMNDQ0cDgdACA5d2waQLBYL/IkgiOjo6JSUlO3bt+fn58+YMeOlmS8lJScdO3YMgiDmmEceEiMPOBwOj8fj8XgCgYDP5w8dOvS9d98bMXIE1KEV1YOzxmy2WCxGo9FsNgPJT9M0l8uVSCRSqVQikfB4vF6FuT9kVTLLev369R07duzbtw/HcZqm2Ww2iqI0TQNcAbRAXAcFBW3YsMFgMHz//fdKpXLJkiWYFfu/7f8HFpokSJzAm5qadDpdeXl5RUUFQIXNZgOABQKBWCxWKBQSiSQ8PPzdd98ViUQkSer1+urq6rq6utLS0traWp1OV19f39TU1NLSotfrzWYzSZJsNpvH46EoyufzfX19NRrN+PHjExISAgMDewPm/pM2C2CuqqqaOnVqbW0tgiBA6UUQhNGzUJRNUVRY2LCtW7ciCPLtt9/Gx8erVCo/Xz+Ug3aUqBRF1dXVnT179ptvvvn9998FAgEAWCgUSqVSlUrl6+s7ePDgSZMmBQcH19TU6PV6oBNwOBwURREEYSNsCIZwHG9qaqqoqCgpKSkoKCgsLGxta+VyuDAMUzTF5XD9/f3nz5//l7/8hcPheADuUrzDMJzybcp7//0ej8cD5zFgWbDcKIoCLly9evXUqVOPHDkydOhQrVZ77eq18dHjOz0vmV82NzevWLHi6NGjIpGIx+NJJBKZTKpSeWu1g41GY0tLy9atW0UikSNzxnE8Pz9/185d2ZezURQFMwS6/XvvvvfynJd7lonZrgmV49442xEwDDuQeoCiKGbhALrMwclmsydET4iPjy8tLQ0ODg4NDT129JhGq2FUM2YoW9MLgiC5XL527dq8vLympiYg6hGEjRNEYWFBeXmFRCJpbWkViUSOzB9F0bFjx0ZFRf3nP/+5feu2QCiAIIjL5XI4nOrqaoIgAN792Q5+bLp69erVq1fFYjGCIMCPAXDl8/kCgUAkEonF4jmvzGGxWFKpdPDgwfX19ZnnMz/99FNHBtdqtXFxcfv372e0p8bGxsbGRgAPQRLd2pRsNnvOnDlnz5719fWFIIjP53M4HL1e3+P+bVcBuEf27KFDh2iaBpozOHqBPSORSGQymVQqnTBhQkREBEVTXl5eEATt3r1boVAweqydyQANGYAB0G1tbQUqMYZhLBZLwBd0d7Z8Pn/UqFEjRoygKIrNZt++fdvPz6/Hg9D9JGUHhuH79++fO3eOy+XaWqt8Pl8sEisUCh8fn+Dg4GeffRaGYYiGIAi6d+9eenp6dHS04ydIU1MTQRBWq7W1tbWtrc1isVitVpPJ5O/vr/BSdHfO9+7dq6urKy8vRxCksbHR0GYYPHhwj2vR/UdEnz9/vqKigrGFGHVXIpUolUq1Wj1u3Dhvb29gNVEU9f333yMIEhkZ6aD8IAjizp07BEEYDAbweaCfWiyW8ePHtzvFH7ldMAz75ptvamtrX3vtNcyK3W+4P/7p8b2xLKz+wb4kSaalpZEkybAvl8vl8/kikUihUKhUKq1GGxUVxfBidnb2uXPnBg0aJJPJHHxKcXHxtWvXQLSDJEmSJCmKwnFcrVbPmjWru+rktm3bjh07ptFoaJouLSt96qmnuDyuB+Au6datW1euXGGUZ+BGEAqFQLGSy+WRIyKFQiH4cFNTU3p6usFgCA0NdTw5ae/evXV1dbY1LDAMW63W5OTksLCwbonWQ4cOrVu3bvjw4RKJRK1WJyQkCASCXvJksdsZBm5KqampDQ0NIpGIzWaDEBOCIF5eXmFhYRERERqNJigoiHElHj16FIKg6urqkJCQrqw1W7MN1LD88MMPHA7HdpWsVmt4ePhf//rXbvFuWlraypUr5XJ5REREUlLS+PHje9Ud7fZnMAzDTU1Nx48fB1kZQqHQ399/woQJEydOjIiIUKvVIK7HUF5eXm1tLZ/Pb2tr02g0joyP4/jq1aurq6tt48EYhimVyi1btgQGBjp4gy2O49u3b1+3bh2fz58/b/7SN5cCnaBX14fdq55u59Dhw4eLi4uDgoJiYmKmT58+evRob2/vTj9ZUVGRlZUVHx//0UcfQTAEfE+d+lgY3oUg6LPPPktLS2OciDRNW63WwMDALVu2PPPMMw52Xq+qqtq4cePevXsjIyM/+OCD+Ph4J91w7+6uSpIkv/nmGy8vr8TERKAx0TTd1tbW1tb2QOdiIRiO1dXWGU1GFEV5PB6CIDNmzLBYLHFxcfPmzRs/fry/v3+n45tMpnXr1v373/+GIAhIfhASjouLW79+fURERMcQYSczJMijx45u2bKlpaUlKSnp9UWvy+QypzGVuwLMeHwIgmhpaampqSkuLi4oKLh37151dXVLS4vFYmGz2WKxWCaVyeQyhUIxceLEZ599ViKRrF69eu3atWKxGHgYfH19hw0bNmLEiCFDhvj7+/v4+Ci9lHKF3GKxrFu3DvAuTdMgPcjXx/f1119/ec7LPB6P4fKuSmAgCCq5U7Ljux0XLlyIjo5e9uayoOAgJ8tLdwLY1o3X2Nh48+bNixcv5uTklJeX19TUwDAMIgHACEYQxGg0Njc3t7a2stlsmUwml8vlcjmXyy0rK2tsbAQcCUgoFPr5+Q0bNmz48OHBwcHA88Dlcpubm4VCIY/H43K4QpFQJBL5+/l7q7ztu73APOvr648ePXr69GmtVjv31bkjo0b2yVHoHgAz0FZVVeXk5GRkZOTk5LS2tqrV6qCgoPDw8NDQ0MCAQJlcJhQKQYyBxWK1tbVVVlbeuHHj3Llzv/32W2VlJYhDhISEgGSriIiI6OjoyMjIgIAAuVyOY3jxneJTp06lp6ffvXsXsCawd1ksFggiyeVytVodFhY2evToMWPGBAcH2+aFgXk2NzdfvHgxNzeXy+VOmTJl7Nixfditx9UBBkuDYdhvv/32448/5ubm8ni8kSNHjhkzZvTo0XK5XK/X63S6yspKEFFnsVgcDkckEjEmJgCgpqbmjTfeyMjIkMvlgwYNeu65515f9LpGqwF2LU3ThYWFGRkZmZmZt2/fBkc4EPKMcxikdIGsLnASq1SqyMjIpKSkl19+GehrJSUlmZmZ5eXlarV68uTJw8KGsRAWZPfmYydp0S4LbVtb27Fjx/bv39/U1BQZGfm///rfcePGgdRlmqYXLlx45swZIJMZv5VMJmOxWAaDYfr06Qzrg5zIM2fOiMViLy+vJUuWtMugiIyMjIiIePvtty0WS11d3Y0bN3799deMjIzS0lKQDcJk8IBkPAzD6uvry8vLS0pKDAZDRUXFvn37dDrdcwnPLV68WKvVOmKeOIGnXTfx3WAwHDx48PDhw15eXosWLpoYM1Gh+JND/9KlS2fPngUsC/xWfD4fgiC9Xo9hmEQiSUxMtD22wcHM4/FmzpwJ0G3v1XuYxiUWi0NCQmbOnNnQ0PDTTz9t2rSpoqICGME4juM4LhaLExIS5s2bN2rUqLt3765evfrEiRPPP//8119/DfxlrmN2sl0QXRzHjx07lp6ertVqP/7444iICEaQ2gJ24MABs9kskUiYvDgcxy0WC0EQJpNx+vTpAQEBtskeIBvL19d39uzZUBcxwXa/USqVb7/99rRp05b/1/LzmedRFNVqtYmJia+++qpQKDx9+vTWrVuLi4sbGxspijpx4sSyZctGjhzpUk4FtqsxbkFBwU8//SQWiz/55BOtVmtoM9TX1YslYgFfALP+QLe2tjYjI4MJDoJtYbVaCYLAMKtEIp45c2a78cGZ+vzzzzvuPwIfGzJkyI7tOz766KPo6Oj4+Piqqqrt27cfP368sbERSGyQ1KfT6davX79r1y4WwoJoD8Ad0G1paTlx4kRDQ8OyZcs0Go2uUpeTk+Pj4+Pr44ty0HaQnDx5srq6WiAQAN4FsXcQ5zEaja++Ojc4OLjdVxoaGrRa7cuzX36MbafRaN5///2zZ88uXbr05s2bFosFJOHaOsJQFM3MzNRV6rSDtDTkEdF/1iTLysoKCgrGjBkTEhJSVFSUnp7u7+8fEREBwiwMVEBKYxiWnp4OYkdA36EeEkEQcrl80cJF7RAiCbK1tXXatGkBgQHdMsz0ev2ZM2fAzrt06RKwqm2hbbdHKysrtYO0rhO8Yfc5ujiOl5eXQxA0c+bM27dvf/nll97e3omJiXK5vCtt5ffffy8sLERRlInLMmUpZrN54cKFIUNC2n3RaDRCEDRnzhwHoSVJ8tq1a0eOHCkoKAgKCpo/f37UyKgXXnzhypUr9r9otphd6sjrY4ApisIwLCgoqKKi4uOPPyZJcsH8BcOGD+sKWjDp9PT01tZWDocDQIUeFg5RFKVUKt9444125ygMwy2tLVqtduzYsXZMUvBDfV39iZMn0tPTWSzWlClTlixZAoJOVqu1U12P+ToMwxwOx1vpbce95Uy2fpDd17dbDMjbr7766ty5c4sWLZo7d+4js85qampOnjwJWN92yVgsFo7jr7zySqf1+fX19TExMe0CurZLj+P45cuXjxw5cuPGjdDQ0Hfffffpp59mSghhGDYajbW1tV1BC9KAAgICAjWBA52DmTXCcXzfvn2bN28ePnz4tm3bBg8e7MgeP3r0aHl5OahJASvLYrHAD/7+/kuXLu10kKamJhBa7ziNsrKyI0eOXLhwQSgUTpky5b333lOr1bbcD0Mw8FK1A5h5OlPNFhMT46Xwsu/TcBor2+PgHtQRuhoqJyfn008/zc7O/uc///nOO+84krQGUmT2798PTCNmcYHzGcfx+fPng8yNdt8iSVIkEgUEBNjiajAYLl28dPjIYV2lLmpU1P/8439GRo3suPo0TUMwBEPw6VOnW1tbgS+F9ZCYpyMIIhAIZs2aBcF9773qMyWLCbNs3LgxJSVFoVCkpqZOnjzZ8dfOzc0tLi4Gzg2Qe8WEFlQq1dy5czv9Fo7jAf4BwBVFUdT169dPnjx59epVHx+f559/Pjo6WiKR2Fl9GILb2toOpR8CejvwdjETAETT9IQJE2JiYlxEMj+Cg3twl7UTTcePH1+zZk1OTk5UVNQPP/wQHh7u4LPA148dO8bn8/l8PqjkZIjFYs2bN8/Pz6/T0Xg8nn+Af0VFxfnz5y9cuGA2m2Ofid2wfgNjMj1yDgcOHLhx4wYwuxloQb0Jh8Ph8Th8vmDx4sWdnvFOpnYTYDttWzU1Na1du3bv3r0Gg2HChAk7d+4cMmRIt5ajuro6Ly9PpVLx+Xwul8vlckElJ4fDEQqFU6dO7XRPNDQ0XL58+dy5c/X19VFRUStWrBg+fDgTDG7X8qFTFUyn023evBk8FLUhLpcrEAjEYpHVannmmdh2Z/xAcXSAhbt27dqaNWsuX77MZrM1Gs3XX3/dXXQhCMrOzhYIBCqVSiDkCYVioUDI9FUZOXKkXC5nEmjAQ69fv56WllZUVDRs2LA5c+aMiBzBF/A7bnP7CTc4jq9du7aqqkoqlYKwFZfLFfAFfAFPIOCLRBKr1SoUihYvXuKamalsJ6D7yy+//Otf/2psbFQqlTiBr1q1atSoUd3SJ4GVotPpoqKixGIxBNE8Hl8oFGo1Wh9fHz8/P4FAwAwIOhLu2bOnuLg4MTFx1apVUqn0kXB2ZT5t3br19OnTKpWKzWZzuVyhUCgUCEVikUwmVSjkNTV1JSUlW7du9fX1dc3ERXZvo7tr167NmzeTJCmXy0mS1Gg0tsEcx4vpiouLhULh0KFD5XKFSuUtEok4HA5N0TRE2xZNl5aWnjxxcvf3u0NDQ7/44gsmwtipd+KRGvu33367a9cuhULBxJulUqlMJvPx8eHzOTk5uYWF1zdt2hQVFeWyaam9y8EHDhwAfR9ZLBZoUqFSqRzhp47YazQapVJJEASGYY2NjW1tbVKJVO2j5vF4BEFcv379woULZ8+evXLlSlVV1bI3l33++ecCocAW147mkx3GLS0t3bRpU3Z2tlwuB9WnMplMqVT6+PhIpdKKyvLvv98Jw8iOHd/Z8Y65hLujl1J2YBguKCx4Lfk1k8nE9CqjKIrD4axfv37+/PmODGIymRoaGqqqqmpqakCwz8fHJ8A/IFATiKJoW1tbQUHBqVOncnNz8/PzGxsbQfX0mjVr3n//fRiGaYqG4EcA2VGQNNxv+GHPD/v37wclxSAPS6GQBwYGKpXedXV1qampmZmZL7z4wn82bAgICBygbZRgGN62bdvf/vY32+RyULsuFApnzJgxKWaSf4C/QqHg8/kQDREEYTKbGh9SQ0NDS0sLDMNSqXTQoEFhYWGaQI1UJjUajWWlZVdyr1y6dOnmzZv37t0zGAwMVAKB4LPPPmvni3aQmpubb968+euvv6alpVmt1uHDhyuVSqlUqlartVqtWCysq6s/fPiXM2dOazSav//978nJyd2qKOyHAN+5c2flypV5eXmMxweYFgiCgDZjCIKABBccx7lcrkgkEglFQ4YOGTJkSGBAYFBQkI+vD2iqn5ubm5eX9/vvv9+4caOiosJkMoF2NWB9mXK/WbNmzZkzB/yJ6ayDsJB2mW8gqgiOjObmZp1OV1paWlRUdPfuXYqioqOjx4wZIxKJ/Pz8/Pz8KIq6devWoUOHCgoKBg8evHTp0nnz5oGj3S3KQXoxqxKG4dbW1osXL966dau6utpkMlmtVpBCBYp3QaMamUymVqvVarWXwksildimKwPavXv36tWrmYAgE9KxbVTJ5K6C2DDgaeCj7qhbMUMx/yVJksViRUREPPfcc6GhoVKpFMOwysrK7OzsgoICGIYnTpw4e/bsSZMmAZ+XG1X69G7a7J/ugaBonMAhGoJZMNNm0r65AsNwVVXVokWLdDodgiAgIAg6KGAYBpqUAmEA/bkk8E/PhWiaou000SFJ0svL64UXXpg4caLFYtHpdPfv36+pqZHL5WFhYdHjoyNHRCqVyr5yJru0Fm3rp4RZcMcmUPYXi6Ko3bt36/V6iUQCWNNsNuM4PnHixHHjxhEEAVBvNwjYskwWQFcaFgzBCPuBFA8KCtJqtGaLmSCIMWPGeHt7q1Qqpp7YHXF1tqvy8ToV5ufn5+TkKJVKq9UKQVBLS4tKpVqyZElycnLHzil9PucBDfBjkMlkSk1NBc5Ik8kEQdDs2bOXL18O8isG5qUD/Qrgw4cPX7x4kaIoq9Wq0WiWL18eGxvrgbY/AAzDcElJyfYd28vLyxUKxcKFC5OSkoCa89joumyPit6emCtWNhAEsWHDhsKCwpiYmA8++GDcuHHQw8rr/negPrKEvB9y8P79+7Ozs99///1ly5YxDSDd9Ib1Pt98bFdj35KSkosXL6akpADG9Zy4T+iBcK36YODgVCqVIHrvwam/AQz1RYJ4/yaX63TX1bW+j72FXZbDnDNDtpNZswe1j0cO6PiNyI7PzfFxOs0vYMhoNIJ+uP2hhQMMw9XV1akHUouKi8ClVEyzC1Bcy5iDIFikVCrj4uLi4uJsG0N2HLOqqmrnzp1Wq7W5uRl4qsGfHninYQhlo+CuneTk5JiYGDtVSbm5ucePH6+oqIBoCIL/gIcpniAIQigSzp41Oy4uzs44Op1u3759JpNp1apVTBIg+GtTU1PR7aLsy9kVFRVisTgmJmbSpEnOWHynncF1tXUnfz154sQJq9UKWpS129dgJk1NTVevXkVR9HD64djJsXZWs6GhITY2tri4eNSoUYGBgWBM+iExzTTmzZv34osv2nYhbDfOnj173nnnHYqixo4dy3wM7DzmFi0Oh7N48eLY2FimPVanQ23evHnVqlVTn5169JejILJC03R+fv6+ffsOHjyo1+vHjBkzd+7chIQEPz8/J6kalLOIdoyuXbumVCp5PF5mZibT2KbT0fLy8nx8fAIDA4uKijodirm9rKtxQFNCUI7w2Wef2X6+K7IzH5IgZ8+ejSDI559/TtN0TXXN7l27Z8yYIZPJgoODV65cmZWVZbVYbcexM2BPLbhT7eBDhw4VFhRCMARkL0ESFEnZimgIgrKysiwWy5IlS5566in7o/32229NTU2+vr579+5FURTDMNDLgSRJf3//hQsXAna0zyXl5eVlZWUymWzy5MldhagddEfU1dUVFhaCuzWWL19+5syZ2trauLi4LVu2xMfH+/j49JRbo1uGBtsJZgl4xI3rN1atWlVfXx8REcGIr44rWFZWJhQKn376aTvXAoIBL1++DI7YjIwMmqZBih1FUTiBi4Si2NjYoUOHPvK9cnNz6+vrQ0JCQNHpk6xDUXFRXV0dm80+ePCgt7d3XV0di8UKCQl55plnukK3XV2PgxPoVoMRyDnCmaKohQsWQhD0xhtv2JeBr732GgRBSUlJ9uVha0vr6NGjORxOWlpap4K03c9djbNixQoIgubPn+/I8WH/HdeuXYuiaGxs7M2bN00mE2isxGKx1Gr1p2s+ra2ttX9Y9JK4dpKIPnXq1KH0Q3w+X61WHzx4EMdx0B/wT0k2NFR/vz4rKwuG4SlTptgfsLCw8O7du2KxWKfTpaam4jjOaFiguJSmaRzH/f39QZCxUzGA4/itW7eAZvfTTz/Z0TdJkpw8eXJXTWnBuXD16lWCIKZMmTJs2DAIghISEuLj49MOpW36ctPadWt/3v/zm2++uWDBAtvWFL0aZnigxva2Fg3DcGVl5bJlywoLC4EKShAEg6ttfT6AxNvb+9VXXn3n3Xe66nIPwk3/+Mc/9u7dKxAI2mlwwKoBn8EwLCQk5Oeff+6q6hCCoB9//HHjxo3379/HMIzprsJMjLmJevLkyZu+3KRQKDptnwPDcEVFxYQJE1Qq1c6dO0eMGGEbIDEajampqV9t+urmrZvh4eErVqx46aWXQPZ/P+kXrdfrGxsb/7hR+aGtCUEQ8zPYywiCKBQKJhmqq/cnSVKn09nnAGDnsFgsLy8vULXd1f4zGAygk9mffBE0+OeBIevv7w+KgLsapLS09MKFC4mJiUqlslMXh16vLykpKSoqysvLUygUs2fPDg0N7ScAd9eHZat6PLJnSneHZY6GjgrOk2g3j9SSbJ9iNputVqttCU9/cHQ439nbkZPMZvPdu3fDw8O7pbW6dUCFBQ0kMpvN586d6/P0nZ4KqDgJYPgh9WAYhxmwXdTlkUEYZjKdrmBNTc0vR34BjQgfY5WdFgJyLYC7Mt67tTnaUbu90vH39r/Y1XczMjIuXrqYn5/f1daxT45/sqtZ9cFx0IdnMLgaDsMwDMOsVqvVasUwDDRkxjAMXCIHLoAEV0KCf61WKyhdsVqtOI6TJAmsauIhkSRptVrfWvZW7ORYIJaLioouXbp0+vTp8+fPm81mPz+/SZMmTZky5amnntJqtcCttmP7jpwrOaALB0jGZnqsgNvUwI154L5a0KMDXF/L4XCYW4of3jOOMr9EHlJfwdzHne5AsxxwHTvAhqIokiBxAmdqy0B5GUESJE7iBI7jOIETGP5gKwCAwYeB7QuAlyvkjCHL4/LAdex8Pt9gMKAoqlKpvLy8UDYKQw96eqAclM/nA/CYXklshA1mCPomAVwf1CwyXhqKpikaTKNdFAGCILA/uttfoL9p0b308h3TMVNSUj788MOzZ8+Ciyo79Qb33kwGBAd3qv706vvbtt4BV96Fh4c/oergRlbiwDKT/Pz8pk2bZscn1f+I7YjY7MEsuD5ZWeahfD5/6tSp3brJ2U2Z+4+jh/GqD5Ad3Yf6jrvawW53OA2o92XZd+i4o+/GszUHNAcPNGI98sTyVJG4CMs+BhAwDHs42A004ScZwQOwR4v2kAdgD7kZwB0vbRvIpqTr62J2EIFBNmH/UJV73L3aI1Pqq7SvgRhsGIj83V+zKvtckLiICPFwcD8ntmcJepxcSqFhOaKhuYja7OA0PAESj4j2KFluoke0m4anx5aHgz0AO6xHOH6nlTO1Gw/7toPgMXt0PPJbzinf88DpEdEeJcvjyXI3wdstueXh4H5OHk+WO9Fj6BweDnaSNutRsjzkwgB73L8ua8h5ONjDwY7t04Hgc+hBQfWIRKonfpDrXsrhIY+I9lA36P8B4zw0rTQdQJMAAAAASUVORK5CYII='
        local chars='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
        local lookup={}; for i=1,#chars do lookup[chars:sub(i,i)]=i-1 end
        local bytes={}; local buffer,bits=0,0
        for i=1,#encoded do local n=lookup[encoded:sub(i,i)]; if n then
            buffer=buffer*64+n; bits=bits+6
            if bits>=8 then bits=bits-8; local div=2^bits; bytes[#bytes+1]=string.char(math.floor(buffer/div)); buffer=buffer%div end
        end end
        writefile('Beckvn_Logo.png',table.concat(bytes)); return assetFn('Beckvn_Logo.png')
    end)
    if ok and type(asset)=='string' and asset~='' then
        local image=create('ImageLabel',bubble,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Image=asset,ScaleType=Enum.ScaleType.Fit})
        round(image,28); bubble.ClipsDescendants=true
        task.delay(8,function() if alive and image.Parent then if image.IsLoaded then bubble.Text='' else image:Destroy() end end end)
    end
end)()
;(function()
    local input,start,origin,dragged
    local function place(x,y)
        local v,sz=gui.AbsoluteSize,bubble.AbsoluteSize
        bubble.Position=UDim2.fromOffset(math.clamp(x,0,math.max(0,v.X-sz.X)),math.clamp(y,0,math.max(0,v.Y-sz.Y)))
    end
    connect(bubble.InputBegan,function(i)
        if input or (i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        input=i; start=i.Position; origin=bubble.AbsolutePosition; dragged=false
    end)
    connect(UIS.InputChanged,function(i)
        if not input or (i~=input and not (input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then return end
        local d=i.Position-start; if d.Magnitude>7 then dragged=true end
        if dragged then place(origin.X+d.X,origin.Y+d.Y) end
    end)
    connect(UIS.InputEnded,function(i)
        if i~=input then return end
        local wasDrag=dragged or (i.Position-start).Magnitude>7; input=nil
        if wasDrag then if V6.saveConfig then V6.saveConfig() end
        elseif bubble.Visible then shell.Visible=true; bubble.Visible=false end
    end)
    connect(gui:GetPropertyChangedSignal('AbsoluteSize'),function() local p=bubble.AbsolutePosition; place(p.X,p.Y) end)
    task.defer(function() if V6.bubblePosition then local v,sz=gui.AbsoluteSize,bubble.AbsoluteSize; place(V6.bubblePosition.x*math.max(0,v.X-sz.X),V6.bubblePosition.y*math.max(0,v.Y-sz.Y)) end end)
end)()
connect(hide.Activated,function() shell.Visible=false; bubble.Visible=true end)
-- Use explicit drag handling; do not bind camera or movement controls.
local dragInput, dragStart, dragPos, dragged
connect(header.InputBegan,function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragInput=input; dragStart=input.Position; dragPos=shell.AbsolutePosition; dragged=false
    end
end)
connect(UIS.InputChanged,function(input)
    if not dragInput then return end
    if input ~= dragInput and not (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
    local d=input.Position-dragStart; if d.Magnitude>4 then dragged=true end
    if dragged then
        local view=gui.AbsoluteSize; local sz=shell.AbsoluteSize
        shell.Position=UDim2.fromOffset(math.clamp(dragPos.X+d.X,0,math.max(0,view.X-sz.X)),math.clamp(dragPos.Y+d.Y,0,math.max(0,view.Y-sz.Y)))
    end
end)
connect(UIS.InputEnded,function(input) if input == dragInput then dragInput=nil end end)
local nav=create('Frame',shell,{BackgroundColor3=C.bg,BorderSizePixel=0,Position=UDim2.fromOffset(0,54),Size=UDim2.new(0,100,1,-82)})
local navLayout=create('UIListLayout',nav,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
create('UIPadding',nav,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7)})
local body=create('Frame',shell,{BackgroundTransparency=1,Position=UDim2.fromOffset(100,54),Size=UDim2.new(1,-100,1,-82)})
local footer=create('Frame',shell,{BackgroundColor3=C.panel,BorderSizePixel=0,Position=UDim2.new(0,0,1,-28),Size=UDim2.new(1,0,0,28)})
create('Frame',footer,{BackgroundColor3=C.stroke,BorderSizePixel=0,Size=UDim2.new(1,-24,0,1),Position=UDim2.fromOffset(12,0)})
local foot=label(footer,'● Sẵn sàng',12,0,-90,28,11,C.green,false)
local version=label(footer,'V4.0',0,0,-10,28,10,C.muted,true); version.TextXAlignment=Enum.TextXAlignment.Right
local pages, tabs, toggles = {}, {}, {}
local function page(name,sub)
    local p=create('ScrollingFrame',body,{Name=name,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=3,ScrollBarImageColor3=C.green,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false,Active=true})
    create('UIPadding',p,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
    create('UIListLayout',p,{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder})
    local intro=create('Frame',p,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,42)})
    label(intro,({Home='Tổng quan',Farm='Chiến đấu',ESP='Vật phẩm & ESP',Travel='Di chuyển',Settings='Cài đặt'})[name] or name,2,0,-2,22,18,C.text,true); label(intro,sub,2,23,-2,17,11,C.muted,false)
    pages[name]=p; return p
end
local function card(p,h)
    local f=create('Frame',p,{Size=UDim2.new(1,0,0,h or 64),BackgroundColor3=C.card,BorderSizePixel=0}); round(f,18); return f
end
local function group(p,title)
    local f=create('Frame',p,{BackgroundColor3=C.panel,BorderSizePixel=0,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y}); round(f,16); outline(f)
    create('UIPadding',f,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
    create('UIListLayout',f,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
    local h=label(f,title,0,0,0,23,12,C.green,true); h.Size=UDim2.new(1,0,0,23)
    return f
end
local function textCard(p,t,desc)
    local f=card(p,62); local a=label(f,t,14,6,-26,20,14,C.text,true); local b=label(f,desc,14,27,-26,30,12,C.muted,false)
    b.TextWrapped=true; b.TextTruncate=Enum.TextTruncate.None
    return a,b
end
local function toggle(p,t,desc,get,set)
    local f=card(p,64); label(f,t,13,6,-72,22,14,C.text,true)
    local d=label(f,desc,13,27,-68,30,12,C.muted,false); d.TextWrapped=true; d.TextTruncate=Enum.TextTruncate.None
    local b=create('Frame',f,{Size=UDim2.fromOffset(46,26),Position=UDim2.new(1,-56,.5,-13),BackgroundColor3=C.panel,BorderSizePixel=0}); round(b,20)
    local hit=create('TextButton',f,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text='',AutoButtonColor=false,ZIndex=4})
    connect(hit.Activated,function() set(not get()); refreshToggles() end)
    local knob=create('Frame',b,{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(4,4),BackgroundColor3=C.muted,BorderSizePixel=0}); round(knob,20)
    table.insert(toggles,function() local on=get(); b.BackgroundColor3=on and C.green or C.stroke; knob.BackgroundColor3=on and C.bg or C.muted; knob.Position=UDim2.fromOffset(on and 24 or 4,4); f.BackgroundColor3=on and C.selected or C.card end)
end
local function action(p,t,desc,fn)
    local f=card(p,60); label(f,t,13,5,-61,22,14,C.text,true)
    local d=label(f,desc,13,27,-61,29,12,C.muted,false); d.TextWrapped=true; d.TextTruncate=Enum.TextTruncate.None
    local b=button(f,'',UDim2.fromOffset(38,38),UDim2.new(1,-46,.5,-19),C.panel); drawIcon(b,'Arrow',C.green,9,9)
    local hit=create('TextButton',f,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text='',AutoButtonColor=false,ZIndex=4}); connect(hit.Activated,fn)
    return d
end
function S.slider(p,t,desc,values,get,set,format)
    local f=card(p,92); label(f,t,13,5,-112,22,14,C.text,true)
    local val=label(f,format(get()),0,4,-13,22,13,C.green,true); val.TextXAlignment=Enum.TextXAlignment.Right
    local d=label(f,desc,13,26,-26,23,11,C.muted,false); d.TextWrapped=true; d.TextTruncate=Enum.TextTruncate.None
    local track=create('Frame',f,{Position=UDim2.fromOffset(20,66),Size=UDim2.new(1,-40,0,8),BackgroundColor3=C.stroke,BorderSizePixel=0}); round(track,6)
    local fill=create('Frame',track,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.green,BorderSizePixel=0}); round(fill,6)
    local knob=create('Frame',track,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(22,22),BackgroundColor3=C.green,BorderSizePixel=0}); round(knob,12); outline(knob)
    local hit=create('TextButton',f,{Position=UDim2.fromOffset(6,47),Size=UDim2.new(1,-12,0,44),Text='',BackgroundTransparency=1,AutoButtonColor=false,ZIndex=4})
    local drag,scroll,prior
    local function draw()
        local i=table.find(values,get()) or 1; local ratio=(i-1)/math.max(1,#values-1)
        fill.Size=UDim2.fromScale(ratio,1); knob.Position=UDim2.fromScale(ratio,.5); val.Text=format(get())
    end
    local function update(input)
        if track.AbsoluteSize.X<=0 then return end
        local ratio=math.clamp((input.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        local i=math.floor(ratio*(#values-1)+.5)+1
        if get()~=values[i] then set(values[i]); draw() end
    end
    connect(hit.InputBegan,function(input)
        if drag or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        drag=input; scroll=f:FindFirstAncestorWhichIsA('ScrollingFrame'); if scroll then prior=scroll.ScrollingEnabled; scroll.ScrollingEnabled=false end; update(input)
    end)
    connect(UIS.InputChanged,function(input)
        if drag and (input==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then update(input) end
    end)
    connect(UIS.InputEnded,function(input)
        if input==drag then drag=nil; if scroll and scroll.Parent then scroll.ScrollingEnabled=prior end; scroll=nil end
    end)
    draw(); return draw
end
refreshToggles=function() for _,f in ipairs(toggles) do f() end end
local function show(name)
    for n,p in pairs(pages) do p.Visible=n==name end
    for n,t in pairs(tabs) do local on=n==name; t.button.BackgroundColor3=on and C.selected or C.bg; t.indicator.Visible=on; t.title.TextColor3=on and C.green or C.text; for _,l in ipairs(t.lines) do l.ImageColor3=on and C.green or C.muted end end
end
local home=page('Home','Tổng quan hoạt động')
local farm=page('Farm','Quản lý nhiệm vụ và chiến đấu')
local esp=page('ESP','Hiển thị toàn bộ đối tượng client đã tải')
local travel=page('Travel','Địa điểm trong Sea hiện tại')
local settings=page('Settings','Cấu hình và chẩn đoán')
local navVN={Home='Trang chủ',Farm='Chiến đấu',ESP='Vật phẩm',Travel='Di chuyển',Settings='Cài đặt'}
for i,n in ipairs({'Home','Farm','ESP','Travel','Settings'}) do
    local b=button(nav,'',UDim2.new(1,0,0,39),nil,C.bg,function() show(n) end); b.LayoutOrder=i
    local _,lines=drawIcon(b,n,C.muted,7,9)
    local t=label(b,navVN[n],32,0,-35,39,12,C.text,true)
    local indicator=create('Frame',b,{Size=UDim2.fromOffset(3,21),Position=UDim2.fromOffset(1,9),BackgroundColor3=C.green,BorderSizePixel=0,Visible=false}); round(indicator,3)
    tabs[n]={button=b,title=t,lines=lines,indicator=indicator}
end
local function fit(center)
    local v=gui.AbsoluteSize; if v.X < 1 or v.Y < 1 then return end
    local w=math.min(S.compact and 420 or 570,math.max(180,v.X-16))
    local h=math.min(S.compact and 280 or 390,math.max(150,v.Y-16))
    shell.Size=UDim2.fromOffset(w,h)
    local narrow=w<430
    local nw=128
    if narrow then
        navLayout.FillDirection=Enum.FillDirection.Horizontal
        nav.Position=UDim2.new(0,0,1,-82); nav.Size=UDim2.new(1,0,0,54)
        body.Position=UDim2.fromOffset(0,54); body.Size=UDim2.new(1,0,1,-136)
    else
        navLayout.FillDirection=Enum.FillDirection.Vertical
        nav.Position=UDim2.fromOffset(0,54); nav.Size=UDim2.new(0,nw,1,-82)
        body.Position=UDim2.fromOffset(nw,54); body.Size=UDim2.new(1,-nw,1,-82)
    end
    for _,t in pairs(tabs) do
        t.button.Size=narrow and UDim2.new(.2,-4,0,42) or UDim2.new(1,0,0,39)
        t.title.Position=narrow and UDim2.fromOffset(0,23) or UDim2.fromOffset(32,0)
        t.title.Size=narrow and UDim2.new(1,0,0,17) or UDim2.new(1,-35,0,39)
        t.indicator.Size=narrow and UDim2.new(.55,0,0,2) or UDim2.fromOffset(3,21)
        t.indicator.Position=narrow and UDim2.new(.225,0,1,-2) or UDim2.fromOffset(1,9)
        t.title.TextSize=narrow and 10 or 12
        t.title.TextXAlignment=narrow and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        for _,i in ipairs(t.lines) do i.Position=narrow and UDim2.new(.5,-10,0,3) or UDim2.fromOffset(7,9) end
    end
    if center then shell.Position=UDim2.fromOffset((v.X-w)/2,(v.Y-h)/2) else
        local p=shell.AbsolutePosition; shell.Position=UDim2.fromOffset(math.clamp(p.X,0,math.max(0,v.X-w)),math.clamp(p.Y,0,math.max(0,v.Y-h)))
    end
end
connect(gui:GetPropertyChangedSignal('AbsoluteSize'),function() fit(false) end)
task.defer(function()
    if not alive then return end
    fit(true)
    if V6.savedPosition then
        local v,sz=gui.AbsoluteSize,shell.AbsoluteSize
        shell.Position=UDim2.fromOffset(V6.savedPosition.x*math.max(0,v.X-sz.X),V6.savedPosition.y*math.max(0,v.Y-sz.Y))
    end
end)
local playerTitle,playerInfo=textCard(home,'Nhân vật','Đang đọc dữ liệu nhân vật...')
local activityTitle,activityInfo=textCard(home,'Hoạt động','Sẵn sàng')
local perfTitle,perfInfo=textCard(home,'Hiệu suất','Đang đo FPS...')
local questTitle,questInfo=textCard(farm,'Nhiệm vụ hiện tại','Chưa chạy')
do
    local f=card(farm,54); QP.progressLabel=label(f,'Tiến độ nhiệm vụ • —',13,3,-26,23,12,C.text,true)
    local track=create('Frame',f,{BackgroundColor3=C.stroke,BorderSizePixel=0,Position=UDim2.fromOffset(13,31),Size=UDim2.new(1,-26,0,8)}); round(track,5); track.ClipsDescendants=true
    QP.track=track; QP.fill=create('Frame',track,{BackgroundColor3=C.green,BorderSizePixel=0,Size=UDim2.fromScale(0,1)}); round(QP.fill,5)
end
do
    local _,info=textCard(home,'Thống kê phiên chơi','Đang đọc cấp độ và Beli...'); QP.statsLabel=info
end
local levelGroup=group(farm,'CÀY CẤP & THÔNG THẠO')
local combatGroup=group(farm,'TÙY CHỈNH CHIẾN ĐẤU')
local bossGroup=group(farm,'SĂN BOSS')
local fruitGroup=group(esp,'TRÁI ÁC QUỶ')
local chestGroup=group(esp,'RƯƠNG KHO BÁU')
local otherESP=group(esp,'NGƯỜI CHƠI & BOSS')
local function setMode(mode)
    resetProgress(nil); epoch=epoch+1; if not remoteBusy then lastQuest=-10 end; stopMove(); if resetFruit then resetFruit() end; travelGoal=nil; S.mode=mode; attackMethod=nil; selectedQuest=nil; lastQuestResolve=-10; lockedEnemy=nil; chestTarget=nil; chestArrival=0; lastHP=nil; attackAttempts=0; status(mode=='Idle' and 'Đã dừng' or 'Bắt đầu '..(modeVN[mode] or mode)); refreshToggles()
end
local function modeToggle(t,d,m) local dest= m=='Boss' and bossGroup or m=='Chest' and chestGroup or levelGroup; toggle(dest,t,d,function() return S.mode==m end,function(on) setMode(on and m or 'Idle') end) end
action(home,'Đặt lại thống kê','Bắt đầu lại bộ đếm cấp độ, Beli và quest',function() QP.firstLevel=level(); QP.firstBeli=tonumber(dataValue('Beli')); QP.confirmed=0 end)
action(home,'Dừng tất cả','Dừng ngay tất cả tác vụ và trả quyền di chuyển',function() S.autoFruit=false; S.autoHopFruit=false; S.autoStats=false; S.autoStore=false; S.autoEquip=false; setMode('Idle') end)
modeToggle('Auto Farm Level','Nhận nhiệm vụ, tìm quái, đánh và lặp lại','Level')
modeToggle('Auto Farm Mastery','Cày thông thạo với vũ khí đang cầm hoặc đã chọn','Mastery')
modeToggle('Auto Boss','Săn và đánh boss đang xuất hiện','Boss')
modeToggle('Auto Chest','Tìm và bay tới rương tự động','Chest')
toggle(combatGroup,'Fast Attack','Tăng tốc đánh; tắt để đánh thường',function() return S.fastAttack end,function(on) S.fastAttack=on; attackMethod=nil end)
local bossInfo=select(2,textCard(bossGroup,'Boss đang chọn','Gần nhất'))
local bossList, bossIndex={},0
local bossNames={['The Gorilla King']=true,Bobby=true,Yeti=true,['Mob Leader']=true,['Vice Admiral']=true,['Warden']=true,['Chief Warden']=true,['Swan']=true,['Magma Admiral']=true,['Fishman Lord']=true,['Wysper']=true,['Thunder God']=true,['Cyborg']=true,['Diamond']=true,['Jeremy']=true,['Fajita']=true,['Don Swan']=true,['Smoke Admiral']=true,['Awakened Ice Admiral']=true,['Tide Keeper']=true,['Stone']=true,['Island Empress']=true,['Kilo Admiral']=true,['Captain Elephant']=true,['Beautiful Pirate']=true,['Cake Queen']=true,['Longma']=true,['Soul Reaper']=true}
local function isBoss(m)
    if not m:IsA('Model') then return false end
    local name=m.Name:gsub('%s*%b[]','')
    return contains(m.Name,'boss') or m:GetAttribute('IsBoss')==true or m:GetAttribute('Boss')==true or Collection:HasTag(m,'Boss') or bossNames[name]==true
end
local function enemyFolder() return Workspace:FindFirstChild('Enemies') end
local function enemyParts(m)
    local h=m:FindFirstChildOfClass('Humanoid'); local r=m:FindFirstChild('HumanoidRootPart') or (h and h.RootPart)
    if h and r and h.Health>0 then spawnMemory[mobKey(m.Name)]=r.CFrame; return h,r end
end
-- Optional local NPC grouping. No global simulation-radius modification, no player models.
do
    local groupState={members={},nextAt=0,anchor=nil,key=nil}
    local function restore(m,old)
        if old.h and old.h.Parent then
            pcall(function() old.h.WalkSpeed=old.speed; old.h.AutoRotate=old.rotate end)
        end
        if old.r and old.r.Parent then pcall(function() old.r.CanCollide=old.collide end) end
        groupState.members[m]=nil
    end
    S.releaseGroup=function()
        for m,old in pairs(groupState.members) do restore(m,old) end
        groupState.anchor=nil; groupState.key=nil; groupState.nextAt=0
    end
    local function owned(r)
        if type(isnetworkowner)=='function' then
            local ok,v=pcall(isnetworkowner,r); if ok then return v==true end
        end
        return nil
    end
    S.groupTick=function(m,r,playerRoot)
        if not S.bringMob or (S.mode~='Level' and S.mode~='Mastery') or isBoss(m) then S.releaseGroup(); return end
        if (playerRoot.Position-r.Position).Magnitude>math.max(20,S.height+5) then return end
        local f=enemyFolder(); if not f then S.releaseGroup(); return end
        local key=mobKey(m.Name); local now=os.clock()
        if groupState.key~=key or not groupState.anchor then
            S.releaseGroup(); groupState.key=key; groupState.anchor=r.Position
        end
        if now<groupState.nextAt then return end
        groupState.nextAt=now+.16
        for npc,old in pairs(groupState.members) do
            if npc.Parent~=f or old.h.Health<=0 or not sameMob(npc.Name,m.Name) or owned(old.r)==false then restore(npc,old) end
        end
        local candidates={}
        for _,npc in ipairs(f:GetChildren()) do
            if npc:IsA('Model') and not isBoss(npc) and sameMob(npc.Name,m.Name) then
                local h,part=enemyParts(npc)
                if h and part and (part.Position-groupState.anchor).Magnitude<=S.bringRadius then
                    local owner=owned(part)
                    if owner==true or (owner==nil and (part.Position-playerRoot.Position).Magnitude<=45) then
                        candidates[#candidates+1]={m=npc,h=h,r=part,d=(part.Position-groupState.anchor).Magnitude}
                    end
                end
            end
        end
        table.sort(candidates,function(a,b) if a.m==m then return b.m~=m elseif b.m==m then return false end return a.d<b.d end)
        local active={}
        for i=1,math.min(#candidates,8) do
            local v=candidates[i]; active[v.m]=true
            local old=groupState.members[v.m]
            if not old then old={h=v.h,r=v.r,speed=v.h.WalkSpeed,rotate=v.h.AutoRotate,collide=v.r.CanCollide}; groupState.members[v.m]=old end
            local offset=i==1 and Vector3.zero or Vector3.new(math.cos(i*2.4)*1.8,0,math.sin(i*2.4)*1.8)
            local target=groupState.anchor+offset
            pcall(function()
                v.h.WalkSpeed=0; v.h.AutoRotate=false; v.r.CanCollide=false
                if (v.r.Position-target).Magnitude>.8 then v.r.CFrame=CFrame.new(target)*v.r.CFrame.Rotation end
                v.r.AssemblyLinearVelocity=Vector3.zero; v.r.AssemblyAngularVelocity=Vector3.zero
            end)
        end
        for npc,old in pairs(groupState.members) do if not active[npc] then restore(npc,old) end end
    end
    S.groupHits=function(m,part,root)
        local hits={{m,part}}
        if not S.bringMob or not groupState.members[m] then return hits end
        local limit=8
        if S.mode=='Level' and QP.done~=nil and QP.total then limit=math.clamp(QP.total-QP.done,1,8) end
        for npc,old in pairs(groupState.members) do
            if #hits>=limit then break end
            if npc~=m and old.h.Health>0 and sameMob(npc.Name,m.Name) and (old.r.Position-root.Position).Magnitude<=math.max(13,S.height+3) then
                hits[#hits+1]={npc,npc:FindFirstChild('Head') or old.r}
            end
        end
        return hits
    end
end
toggle(combatGroup,'Bring Mob','Gom quái cùng loại gần mục tiêu • thử nghiệm',function() return S.bringMob end,function(on) S.bringMob=on; if not on then S.releaseGroup() end end)
local function pickEnemy(filter)
    local _,_,root=character(); local folder=enemyFolder(); if not root or not folder then return end
    if lockedEnemy and lockedEnemy.Parent==folder and filter(lockedEnemy) and enemyParts(lockedEnemy) then return lockedEnemy end
    local best, bestD=nil,math.huge; local names={}; local occupied={}
    if S.smartZone then for _,pl in ipairs(Players:GetPlayers()) do local c=pl~=player and pl.Character; local pr=c and c:FindFirstChild('HumanoidRootPart'); if pr then occupied[#occupied+1]=pr.Position end end end
    for _,m in ipairs(folder:GetChildren()) do
        if m:IsA('Model') then local h=enemyParts(m); if h and #names<8 then names[#names+1]=m.Name end end
        if m:IsA('Model') and filter(m) then local h,r=enemyParts(m); if h then
            local d=(r.Position-root.Position).Magnitude; for _,p in ipairs(occupied) do if (p-r.Position).Magnitude<80 then d=d+500 end end; if d<bestD then best,bestD=m,d end
        end end
    end
    nearbyNames=table.concat(names,', '); if lockedEnemy~=best then lastHP=nil; attackAttempts=0; attackMethod=nil end; lockedEnemy=best; return best
end
action(bossGroup,'Chọn boss','Đổi mục tiêu săn boss',function()
    bossList={'Nearest'}; local seen={}; local f=enemyFolder()
    if f then for _,m in ipairs(f:GetChildren()) do if isBoss(m) and enemyParts(m) and not seen[m.Name] then seen[m.Name]=true; table.insert(bossList,m.Name) end end end
    table.sort(bossList); local old=table.find(bossList,S.bossName) or 0; bossIndex=old%#bossList+1; S.bossName=bossList[bossIndex]; bossInfo.Text=S.bossName=='Nearest' and 'Gần nhất' or S.bossName; stopMove()
end)

-- Quest resolution: inspect the game's own replicated modules, with structural checks.
local function readModule(name)
    local m=RS:FindFirstChild(name); if not m or not m:IsA('ModuleScript') then return end
    local value=safe('Module '..name,require,m); if type(value)=='table' then return value end
end
local function getQuest(lv, target)
    if not lv then return nil,'Không đọc được cấp độ' end
    if not questCache then questCache=readModule('Quests') end
    if not guideCache then guideCache=readModule('GuideModule') end
    local npcs=guideCache and guideCache.Data and guideCache.Data.NPCList
    if type(questCache)~='table' or type(npcs)~='table' then return nil,'Không tìm thấy Quests / GuideModule' end
    local positions={}
    for npc,meta in pairs(npcs) do
        if type(meta)=='table' and type(meta.Levels)=='table' then
            local cf=positionOf(npc) or positionOf(meta)
            if cf then for _,req in pairs(meta.Levels) do
                if type(req)=='number' then positions[req]=cf end
            end end
        end
    end
    local best
    for name,group in pairs(questCache) do
        if type(name)=='string' and type(group)=='table' then
            for index,q in pairs(group) do
                if type(q)=='table' and type(q.LevelReq)=='number' and q.LevelReq<=lv and positions[q.LevelReq] and type(q.Task)=='table' then
                    local mob,count=next(q.Task)
                    if type(mob)=='string' and type(count)=='number' and count>1 and (not target or sameMob(mob,target)) and (not best or q.LevelReq>best.req or (q.LevelReq==best.req and tostring(name)..':'..tostring(index)<tostring(best.name)..':'..tostring(best.index))) then
                        best={name=name,index=index,mob=mob,req=q.LevelReq,cf=positions[q.LevelReq],count=count}
                    end
                end
            end
        end
    end
    if best then return best end
    return nil,'Không tìm thấy nhiệm vụ hoặc vị trí NPC'
end
-- One objective reader; unrelated counters must never advance the quest state.
function QP.objective(text)
    if type(text)~='string' then return nil end
    local clean=text:gsub('<[^>]+>',''):lower():gsub('^%s+','')
    local target=clean:match('^defeat%s+(.+)') or clean:match('^kill%s+(.+)') or clean:match('^eliminate%s+(.+)')
    if not target then return nil end
    target=target:gsub('^%d+%s+',''):gsub('%s*%(%s*%d+%s*/%s*%d+%s*%)',''):gsub('%s*%d+%s*/%s*%d+%s*$',''):gsub('%s*%d+%s+of%s+%d+%s*$',''):gsub('%s+$','')
    if target=='' then return nil end
    return target
end
function QP.panel()
    local pg=player:FindFirstChildOfClass('PlayerGui'); local main=pg and pg:FindFirstChild('Main')
    if not main then return nil end
    local q=main:FindFirstChild('Quest') or main:FindFirstChild('Quest',true)
    if q and q:IsA('GuiObject') then return q,true,pg end
    return nil
end
local function questGui(expected)
    local q,canonical,pg=QP.panel(); if not q then return nil,nil end
    if not q.Visible then QP.scanAt=-10; return false,nil end
    if os.clock()-(QP.scanAt or -10)<.25 and QP.scanPanel==q and QP.scanExpected==expected then
        return true,QP.scanTitle,QP.scanDone,QP.scanTotal,QP.scanObjective
    end
    QP.scanAt=os.clock(); QP.scanPanel=q; QP.scanExpected=expected
    QP.scanTitle=nil; QP.scanDone=nil; QP.scanTotal=nil; QP.scanObjective=nil
    local function shown(v)
        while v and v~=q do
            if v:IsA('GuiObject') and not v.Visible then return false end
            v=v.Parent
        end
        return v==q
    end
    local group=q:FindFirstChild('QuestTitle',true)
    local function inspect(v)
        if not (v:IsA('TextLabel') or v:IsA('TextButton')) or not shown(v) then return end
        local t=v.Text; local obj=QP.objective(t)
        if not obj then return end
        local n,d=parseProgress(t,expected)
        if not QP.scanObjective or (QP.scanDone==nil and n~=nil) then
            QP.scanTitle=t; QP.scanObjective=obj; QP.scanDone=n; QP.scanTotal=d
        end
    end
    if group then
        inspect(group)
        for _,v in ipairs(group:GetDescendants()) do inspect(v) end
    end
    if not QP.scanObjective then for _,v in ipairs(q:GetDescendants()) do inspect(v) end end
    if QP.scanObjective and QP.scanDone==nil and group then
        for _,name in ipairs({'Progress','ProgressText','Count','Counter'}) do
            local v=group:FindFirstChild(name,true)
            if v and v:IsA('TextLabel') and shown(v) then
                local n,d=parseProgress(v.Text,expected)
                if n~=nil then QP.scanDone=n; QP.scanTotal=d; break end
            end
        end
    end
    return true,QP.scanTitle,QP.scanDone,QP.scanTotal,QP.scanObjective
end
-- Unknown HUD is not a hard startup gate. A successful request is provisional evidence only.
function QP.decide(state,now,visible,matching,done,total)
    -- Quest visibility is the primary signal; text is optional, progress is display/early-stop only.
    if visible==true then
        state.hiddenAt=nil; state.unknownAt=nil
        if matching==false and not state.seen and not state.acceptedAt then
            state.phase='Mismatch'; return 'mismatch'
        end
        if state.acceptedAt and not state.seen and done~=nil and total and done>=total and now-state.acceptedAt<2 then
            state.phase='Accepting'; return 'wait'
        end
        state.seen=true; state.lastVisibleAt=now
        if matching==true and done~=nil and total and done<=total then
            if state.done~=nil and done<state.done then
                -- A new counter appeared; do not retain stale completion.
                state.completeAt=nil
            end
            state.done=done; state.total=total
        end
        if state.completeAt or (state.done~=nil and state.total and state.done>=state.total) then
            if not state.completeAt then state.completeAt=now; state.confirmed=state.confirmed+1 end
            state.phase='Complete'
            if now-state.completeAt>=3 then return 'close' end
            return 'wait'
        end
        state.phase='Active'; return 'farm'
    end
    if visible==false then
        state.unknownAt=nil; state.hiddenAt=state.hiddenAt or now
        if state.seen or state.completeAt then
            state.phase='Closing'; return now-state.hiddenAt>=.8 and 'close' or 'wait'
        end
        if state.pendingAt then state.phase='Accepting'; return 'wait' end
        if state.acceptedAt then
            if now-state.acceptedAt<10 then state.phase='ActiveUnverified'; return 'farm' end
            if state.expected and (state.kills or 0)>0 and state.kills<state.expected then state.phase='ActiveUnverified'; return 'farm' end
            if state.expected and (state.kills or 0)>=state.expected then
                state.phase='UnverifiedCycle'; return state.lastKillAt and now-state.lastKillAt>=1.2 and 'close' or 'wait'
            end
            -- A hidden panel and no observed activity after the startup grace: retry acquisition.
            state.phase='Closing'; return now-state.hiddenAt>=.8 and 'close' or 'wait'
        end
        state.phase='Idle'; return 'start'
    end
    state.hiddenAt=nil; state.unknownAt=state.unknownAt or now
    if state.completeAt then
        state.phase='Complete'; return now-state.completeAt>=2 and 'close' or 'wait'
    end
    if state.pendingAt then state.phase='Accepting'; return 'wait' end
    if state.seen or state.acceptedAt then
        -- Missing panel is unknown, not completion. Observed deaths are fallback hints only.
        if state.expected and (state.kills or 0)>=state.expected and state.lastKillAt and now-state.lastKillAt>=1.2 then
            state.phase='UnverifiedCycle'; return 'recheck'
        end
        if state.expected and (state.kills or 0)>=state.expected then state.phase='UnverifiedCycle'; return 'wait' end
        state.phase='ActiveUnverified'; return 'farm'
    end
    state.phase='Idle'; return 'start'
end
local function questRemote(command,...)
    if command~='StartQuest' or remoteBusy or os.clock()-lastQuest<1.5 then return end
    local rem=RS:FindFirstChild('Remotes'); local comm=rem and rem:FindFirstChild('CommF_')
    if not comm or not comm:IsA('RemoteFunction') then status('Không tìm thấy API nhiệm vụ'); return end
    lastQuest=os.clock(); QP.pendingAt=lastQuest; QP.phase='Accepting'; remoteBusy=true
    local args={...}; local ticket=epoch
    task.spawn(function()
        local ok,err=pcall(function() return comm:InvokeServer(command,table.unpack(args)) end)
        -- A remote returning successfully does not establish quest acceptance.
        -- Never clear progress here: the HUD may have advanced before this reply.
        remoteBusy=false
        if alive and ticket==epoch then
            if ok and err~=false then QP.acceptedAt=os.clock(); QP.pendingAt=nil; QP.forceStart=false
            else QP.pendingAt=nil; QP.acceptedAt=nil; report('Quest '..command,ok and 'Máy chủ từ chối' or err); lastRemoteError=os.clock() end
        end
    end)
end
local function findSpawn(mob)
    S.spawnCache=S.spawnCache or {}; local cacheKey=mobKey(mob); local cached=S.spawnCache[cacheKey]
    if cached and os.clock()-cached.at<1 then return cached.cf or spawnMemory[cacheKey] end
    local world=Workspace:FindFirstChild('_WorldOrigin'); local spawns=(world and world:FindFirstChild('EnemySpawns')) or Workspace:FindFirstChild('EnemySpawns')
    local _,_,root=character(); if not root then return end
    local best,d=nil,math.huge; local key=mobKey(mob)
    local function consider(item,tagged)
        local n=mobKey(item.Name):gsub('spawn%d*$',''):gsub('%d+$','')
        local named=sameMob(n,key) or sameMob(item:GetAttribute('EnemyName') or '',key)
        local parent=item.Parent
        if parent and parent~=spawns then named=named or sameMob(parent.Name,key) end
        if tagged or named then
            local cf=positionOf(item)
            if not cf and item:IsA('Folder') then
                local part=item:FindFirstChildWhichIsA('BasePart',true) or item:FindFirstChildWhichIsA('Attachment',true)
                if part then cf=positionOf(part) end
            end
            if cf then local dist=(cf.Position-root.Position).Magnitude; if dist<d then best,d=cf,dist end end
        end
    end
    if spawns then for _,item in ipairs(spawns:GetDescendants()) do consider(item,false) end end
    for _,item in ipairs(Collection:GetTagged(mob)) do if item:IsDescendantOf(Workspace) then consider(item,true) end end
    -- Never use storage dummy coordinates as a live spawn.
    local result=best or spawnMemory[key]; S.spawnCache[cacheKey]={at=os.clock(),cf=result}; return result
end
local function attack(m,mastery)
    local c,hum,root=character(); local h,r=enemyParts(m)
    if not c or not h then stopMove(); lockedEnemy=nil; return end
    local now=os.clock()
    if lastHP==nil or lockedEnemy~=m then
        lastHP=h.Health; lastDamage=now; attackAttempts=0; attackMethod=nil
    end
    lockedEnemy=m
    if h.Health<lastHP then
        damageTotal=damageTotal+lastHP-h.Health; lastDamage=now; methodDamage=methodDamage+lastHP-h.Health
        attackAttempts=0
    end
    lastHP=h.Health
    local tool=c:FindFirstChildOfClass('Tool')
    if S.autoEquip and S.equipSelected then tool=S.equipSelected(c,hum) end
    local requested=math.clamp(S.height+(mastery and 1 or 0),4,32)
    local reach=S.reachState
    if not reach or reach.enemy~=m or reach.requested~=requested or reach.tool~=tool or reach.adaptive~=S.smartReach then
        reach={enemy=m,requested=requested,height=requested,tool=tool,adaptive=S.smartReach,adjusted=now}; S.reachState=reach
    end
    if S.smartReach and tool and reach.height>4 and now-lastDamage>3 and now-reach.adjusted>3 and (root.Position-r.Position).Magnitude<=reach.height+4 then
        reach.height=math.max(4,reach.height-3); reach.adjusted=now; S.hoverAnchor=nil
    end
    local height=reach.height; S.effectiveHeight=height
    if S.groupTick then S.groupTick(m,r,root) end
    -- Hover target has a stable yaw and a small dead zone instead of orbiting with NPC rotation.
    local anchor=S.hoverAnchor
    if not anchor or anchor.enemy~=m or anchor.height~=height or (anchor.position-r.Position).Magnitude>2.5 then
        local yaw=anchor and anchor.enemy==m and anchor.yaw or root.CFrame.Rotation
        local direction=yaw.LookVector; local flat=Vector3.new(direction.X,0,direction.Z)
        if flat.Magnitude<.01 then flat=Vector3.new(0,0,-1) end
        local p=r.Position+Vector3.new(0,height,0)
        anchor={enemy=m,height=height,position=r.Position,yaw=CFrame.lookAt(Vector3.zero,flat.Unit).Rotation,cf=CFrame.new(p)*CFrame.lookAt(Vector3.zero,flat.Unit).Rotation}
        S.hoverAnchor=anchor
    end
    moveTo(anchor.cf,true); S.hoverAnchor=anchor
    if (root.Position-r.Position).Magnitude>math.max(13,height+3) then status('Đang bay tới quái',m.Name); return end
    if not tool then status('Hãy chọn vũ khí hoặc đấm',m.Name); return end
    local left=tool:FindFirstChild('LeftClickRemote')
    local mods=RS:FindFirstChild('Modules'); local net=mods and mods:FindFirstChild('Net')
    local a=net and net:FindFirstChild('RE/RegisterAttack'); local b=net and net:FindFirstChild('RE/RegisterHit')
    local hasNet=a and b and a:IsA('RemoteEvent') and b:IsA('RemoteEvent') and tool.ToolTip~='Gun'
    local hasLeft=left and left:IsA('RemoteEvent')
    local preferred=S.fastAttack and (hasLeft and 'Fruit M1' or hasNet and 'RegisterHit') or 'Tool M1'
    if not attackMethod then attackMethod=preferred; methodSince=now; methodDamage=0 end
    -- Keep a successful method; only try another after a measured no-damage interval.
    if now-methodSince>3 and methodDamage==0 then
        local options={'Tool M1'}
        if hasLeft then options[#options+1]='Fruit M1' end
        if hasNet then options[#options+1]='RegisterHit' end
        options[#options+1]='VirtualUser'
        local idx=table.find(options,attackMethod) or 0
        attackMethod=options[idx%#options+1]; methodSince=now; methodDamage=0
    elseif now-methodSince>3 and methodDamage>0 and now-lastDamage>3 then
        methodSince=now; methodDamage=0
    end
    local delay=S.fastAttack and S.attackDelay or .20
    if now-lastAttack>=delay then
        lastAttack=now; attackAttempts=attackAttempts+1; lastAttackMethod=attackMethod
        if S.mode=='Level' then
            QP.observed=QP.observed or {}; QP.observed[m]={h=h}
        end
        if attackMethod=='Fruit M1' and hasLeft then
            safe('Fruit M1',function() local dir=r.Position-root.Position; if dir.Magnitude>.01 then left:FireServer(dir.Unit,1) end end)
        elseif attackMethod=='RegisterHit' and hasNet then
            local part=m:FindFirstChild('Head') or r
            safe('RegisterHit',function()
                local hits=S.groupHits(m,part,root)
                if S.mode=='Level' then for _,v in ipairs(hits) do local h=v[1]:FindFirstChildOfClass('Humanoid'); if h then QP.observed[v[1]]={h=h} end end end
                a:FireServer(delay); b:FireServer(part,hits)
            end)
        elseif attackMethod=='VirtualUser' then
            safe('Input M1',function() local cam=Workspace.CurrentCamera; if cam then VU:CaptureController(); VU:ClickButton1(Vector2.new(0,0),cam.CFrame) end end)
        else
            safe('Tool M1',function() tool:Activate(); tool:Deactivate() end)
        end
    end
    if now-lastDamage>3 then status('Chưa giảm HP • '..lastAttackMethod,m.Name)
    else status('Đang đánh • '..tool.Name,m.Name) end
end
local function farmTick()
    if S.teleporting then return end
    if S.autoFruit and fruitTick and character() and sea()~=0 and fruitTick() then if S.releaseGroup then S.releaseGroup() end; return end
    if S.mode=='Idle' then return end
    if not character() then stopMove(); status('Chờ hồi sinh'); return end
    if sea()==0 then setMode('Idle'); status('Không đúng trò chơi'); return end
    if S.mode=='Travel' then
        if not travelGoal then setMode('Idle'); return end
        if moveTo(travelGoal.cf) then local n=travelGoal.name; setMode('Idle'); status('Đã đến nơi',n) else status('Đang di chuyển',travelGoal.name) end; return
    end
    if S.mode=='Chest' then if chestTick then chestTick() end; return end
    if S.mode=='Boss' then
        local m=pickEnemy(function(e) return isBoss(e) and (S.bossName=='Nearest' or S.bossName==e.Name) end)
        if m then attack(m,false) else stopMove(); status('Chờ boss xuất hiện',S.bossName) end; return
    end
    local lv=level()
    if not (S.mode=='Level' and QP.pinned) and (lv~=questLevelCache or sea()~=selectedQuestSea or (not selectedQuest and os.clock()-lastQuestResolve>=2)) then
        lastQuestResolve=os.clock(); local q,err=getQuest(lv); selectedQuest=q; questResolveError=err; questLevelCache=lv; selectedQuestSea=sea()
    end
    local q=(S.mode=='Level' and QP.pinned) or selectedQuest
    if not q and S.mode=='Level' then stopMove(); S.quest='Không tìm thấy'; status(questResolveError or 'Không đọc được nhiệm vụ'); return end
    S.quest=q and (q.mob..' • Lv.'..q.req) or 'Chưa có nhiệm vụ'
    if S.mode=='Mastery' then
        local m=pickEnemy(function(e) return not isBoss(e) and (not q or sameMob(e.Name,q.mob)) end)
        if m then attack(m,true) else local cf=q and findSpawn(q.mob); if cf then moveTo(cf*CFrame.new(0,5,0),true); status('Đang tìm quái',q.mob) else stopMove(); status('Chờ quái xuất hiện') end end
        return
    end
    if not q then return end
    local qkey=tostring(q.name)..':'..tostring(q.index)
    local visible,title,done,total,objective=questGui(q.count)
    questText=title or '—'
    -- Resume the actual visible quest, even when the player has already leveled up.
    if visible and not QP.forceStart and objective and not sameMob(objective,q.mob) and not QP.seen and not QP.acceptedAt and not QP.pendingAt and not remoteBusy then
        local existing=getQuest(lv,objective)
        if existing then QP.pinned=nil; q=existing; qkey=tostring(q.name)..':'..tostring(q.index); visible,title,done,total,objective=questGui(q.count); questText=title or '—' end
    end
    if QP.key~=qkey then local force=QP.forceStart; resetProgress(qkey); QP.forceStart=force end
    QP.expected=q.count
    for npc,tr in pairs(QP.observed or {}) do
        if tr.h and tr.h.Health<=0 then QP.kills=(QP.kills or 0)+1; QP.lastKillAt=os.clock(); QP.observed[npc]=nil
        elseif not npc.Parent then QP.observed[npc]=nil end
    end
    if QP.forceStart and not QP.acceptedAt then visible=false; objective=nil; done=nil; total=nil end
    if visible and (not objective or sameMob(objective,q.mob)) and not QP.pinned then QP.pinned=q end
    S.quest=q.mob..' • Lv.'..q.req
    local decision=QP.decide(QP,os.clock(),visible,objective and sameMob(objective,q.mob),done,total)
    if decision=='mismatch' then stopMove(); status('Nhiệm vụ hiện tại khác mục tiêu • hoàn thành hoặc hủy thủ công',q.mob); return end
    if decision=='close' or decision=='recheck' then
        if remoteBusy then stopMove(); status('Chờ yêu cầu nhiệm vụ hiện tại',q.mob); return end
        epoch=epoch+1
        local stale=visible==true and QP.completeAt~=nil
        resetProgress(nil); QP.forceStart=stale; selectedQuest=nil; lastQuestResolve=-10; lockedEnemy=nil; lastHP=nil; attackMethod=nil; stopMove(); status(decision=='recheck' and 'Không đọc được HUD • thử nhận lại sau đủ số quái quan sát' or 'Nhiệm vụ đã đóng • chọn chu kỳ tiếp theo',q.mob); return
    end
    if decision=='retry' then
        -- Failed or unconfirmed acquisition, not a completed quest.
        resetProgress(nil); selectedQuest=nil; lastQuestResolve=-10; lockedEnemy=nil; lastHP=nil; attackMethod=nil; stopMove(); status('Chưa nhận được nhiệm vụ • kiểm tra lại',q.mob); return
    end
    if remoteBusy or (decision=='start' and S.inventoryBusy) then stopMove(); status('Chờ yêu cầu hiện tại hoàn tất',q.mob); return end
    if decision=='start' then
        QP.pinned=q
        lockedEnemy=nil; lastHP=nil; attackMethod=nil
        local _,_,r=character(); if not r then return end
        if (r.Position-q.cf.Position).Magnitude>9 then moveTo(q.cf); status('Bay tới NPC nhiệm vụ',q.mob) else
            stopMove(); status('Đang nhận nhiệm vụ',q.mob); QP.pinned=q; questRemote('StartQuest',q.name,q.index)
        end; return
    end
    if decision~='farm' then
        stopMove(); status(QP.phase=='Complete' and 'Đủ số quái • chờ nhiệm vụ đóng' or QP.phase=='Closing' and 'Xác nhận nhiệm vụ đã kết thúc' or QP.phase=='Accepting' and 'Chờ game xác nhận nhiệm vụ' or QP.phase=='Mismatch' and 'Quest hiện tại khác mục tiêu • kiểm tra nhiệm vụ' or 'Đang kiểm tra nhiệm vụ',q.mob); return
    end
    if lockedEnemy and (not lockedEnemy.Parent or not enemyParts(lockedEnemy)) then
        QP.holdUntil=os.clock()+((QP.done==nil or QP.done>=q.count-1) and 1.1 or .3)
        lockedEnemy=nil; lastHP=nil; attackMethod=nil
    end
    if os.clock()<QP.holdUntil then status('Xác nhận tiến độ nhiệm vụ',q.mob); return end
    local m=pickEnemy(function(e) return sameMob(e.Name,q.mob) end)
    if m then attack(m,false) else
        lastHP=nil
        local cf=findSpawn(q.mob)
        if cf then moveTo(cf*CFrame.new(0,6,0),true); status('Tới bãi quái / chờ hồi sinh',q.mob)
        else stopMove(); status('Chưa tìm được bãi quái',q.mob) end
    end
end
-- ESP registry: one managed billboard per replicated part; no per-object loops.
local colors={players=Color3.fromRGB(117,210,158),fruits=Color3.fromRGB(248,184,110),bosses=Color3.fromRGB(255,129,135),chests=Color3.fromRGB(120,190,255)}
local function mark(part,name,kind,seen,root)
    if not part or not part:IsA('BasePart') or not part:IsDescendantOf(Workspace) then return end
    seen[part]=true; local m=marks[part]
    if not m then
        local b=create('BillboardGui',gui,{Name='BeckvnMarker',Adornee=part,AlwaysOnTop=true,Size=UDim2.fromOffset(160,30),StudsOffset=Vector3.new(0,3,0),MaxDistance=0})
        local l=create('TextLabel',b,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=colors[kind],TextStrokeTransparency=.25,TextWrapped=true})
        m={gui=b,label=l}; marks[part]=m
    end
    m.label.TextColor3=colors[kind]; m.label.Text=name..'  •  '..tostring(math.floor((root.Position-part.Position).Magnitude))..' studs'
end
local function partOf(v)
    if v:IsA('BasePart') then return v end
    if v:IsA('Model') then return v.PrimaryPart or v:FindFirstChildWhichIsA('BasePart',true) end
    local h=v:FindFirstChild('Handle'); if h and h:IsA('BasePart') then return h end
    return v:FindFirstChildWhichIsA('BasePart',true)
end
local fruitNames={rocket=true,spin=true,blade=true,spring=true,bomb=true,smoke=true,spike=true,flame=true,ice=true,sand=true,dark=true,eagle=true,diamond=true,light=true,rubber=true,ghost=true,magma=true,quake=true,buddha=true,love=true,spider=true,creation=true,sound=true,phoenix=true,portal=true,rumble=true,pain=true,blizzard=true,gravity=true,mammoth=true,trex=true,dough=true,shadow=true,venom=true,control=true,gas=true,spirit=true,leopard=true,yeti=true,kitsune=true,dragon=true,dragoneast=true,dragonwest=true,tiger=true,lightning=true}
local function isGroundFruit(v)
    if not v:IsA('Tool') or not v:IsDescendantOf(Workspace) then return false end
    local a=v.Parent
    while a and a~=Workspace do
        if a:IsA('Model') and a:FindFirstChildOfClass('Humanoid') then return false end
        if a:IsA('Backpack') then return false end
        a=a.Parent
    end
    local n=norm(v.Name)

    return contains(v.Name,'fruit') or contains(v.ToolTip,'fruit') or v:FindFirstChild('Fruit')~=nil or fruitNames[n]==true
end
local fruitRegistry={}
local fruitCache,fruitCacheAt={},-10
local function registerFruit(v) if v:IsA('Tool') then fruitRegistry[v]=true; fruitCacheAt=-10 end end
for _,v in ipairs(Workspace:GetDescendants()) do registerFruit(v) end
connect(Workspace.DescendantAdded,registerFruit)
connect(Workspace.DescendantRemoving,function(v) if fruitRegistry[v] then fruitRegistry[v]=nil; fruitCacheAt=-10 end end)
local function fruits()
    local now=os.clock(); if now-fruitCacheAt<.3 then return fruitCache end
    local list={}
    for v in pairs(fruitRegistry) do if isGroundFruit(v) then local part=partOf(v); if part then list[#list+1]={object=v,part=part,name=v.Name} end end end
    fruitCache=list; fruitCacheAt=now; return list
end
local chestCache,chestCacheAt={},-10
local function chests()
    local now=os.clock(); if now-chestCacheAt<.35 then return chestCache end
    local list,seen={},{}
    local function add(v)
        if not v:IsDescendantOf(Workspace) or v:GetAttribute('IsDisabled')==true then return end
        local model=v:IsA('Model') and v or v:FindFirstAncestorOfClass('Model')
        local obj=v
        if model and (contains(model.Name,'chest') or Collection:HasTag(model,'_ChestTagged')) then obj=model end
        if obj:GetAttribute('IsDisabled')==true then return end
        local part=partOf(obj)
        if part and part:IsA('BasePart') and not seen[obj] then seen[obj]=true; list[#list+1]={object=obj,part=part,name=obj.Name} end
    end
    for _,v in ipairs(Collection:GetTagged('_ChestTagged')) do add(v) end
    local folder=Workspace:FindFirstChild('ChestModels')
    if folder then for _,v in ipairs(folder:GetChildren()) do if v:IsA('Model') or v:IsA('BasePart') then add(v) end end end
    for _,v in ipairs(Workspace:GetChildren()) do if v.Name:lower():match('^chest%d*$') or v.Name=='SilverChest' or v.Name=='GoldenChest' then add(v) end end
    chestCache=list; chestCacheAt=now; return list
end
local patrolGoal, patrolAt=nil,0
chestTick=function()
    local _,_,r=character(); if not r then return end
    local now=os.clock(); local list=chests(); chestCount=#list
    for obj,t in pairs(chestCooldown) do if t<now or not obj.Parent then chestCooldown[obj]=nil end end
    if chestTarget and (not chestTarget.object:IsDescendantOf(Workspace) or not chestTarget.part:IsDescendantOf(Workspace) or chestTarget.object:GetAttribute('IsDisabled')==true) then chestTarget=nil; chestArrival=0; stopMove() end
    if not chestTarget then
        local d=math.huge
        for _,v in ipairs(list) do if not chestCooldown[v.object] and v.object:IsDescendantOf(Workspace) and v.part:IsDescendantOf(Workspace) and v.object:GetAttribute('IsDisabled')~=true then local n=(v.part.Position-r.Position).Magnitude; if n<d then chestTarget=v; d=n end end end
        if chestTarget then patrolGoal=nil; chestArrival=0 end
    end
    if chestTarget then
        local v=chestTarget; local distance=(r.Position-v.part.Position).Magnitude
        if chestArrival==0 and distance>4 then moveTo(v.part.CFrame,true); status('Bay tới rương',v.name); return end
        stopMove()
        if chestArrival==0 then
            chestArrival=now
            if type(firetouchinterest)=='function' then safe('Chest touch',function() firetouchinterest(r,v.part,0); firetouchinterest(r,v.part,1) end) end
        end
        if now-chestArrival<1.2 then status('Chờ nhặt rương',v.name); return end
        chestCooldown[v.object]=now+25; chestTarget=nil; chestArrival=0; status('Chuyển sang rương tiếp theo',v.name); return
    end
    if not patrolGoal then
        local w=Workspace:FindFirstChild('_WorldOrigin'); local loc=w and w:FindFirstChild('Locations'); local points={}
        if loc then for _,v in ipairs(loc:GetChildren()) do local cf=positionOf(v); if cf then points[#points+1]={cf=cf,name=v.Name} end end end
        table.sort(points,function(a,b) return a.name<b.name end)
        if #points>0 then patrolIndex=patrolIndex%#points+1; patrolGoal=points[patrolIndex]; patrolAt=0 end
    end
    if patrolGoal then
        if moveTo(patrolGoal.cf*CFrame.new(0,12,0),true) then if patrolAt==0 then patrolAt=now end; if now-patrolAt>2 then patrolGoal=nil end end
        status('Quét địa điểm tìm rương',patrolGoal and patrolGoal.name or '—')
    else stopMove(); status('Chờ rương được tải') end
end
-- Fruit collection has priority over other tasks, then returns control to that task.
local fruitTarget,fruitArrival,fruitPatrol,fruitPatrolAt=nil,0,nil,0
local fruitCooldown={}; local fruitPatrolIndex=0
resetFruit=function() fruitTarget=nil; fruitArrival=0; fruitPatrol=nil; fruitPatrolAt=0 end
fruitTick=function()
    local _,_,r=character(); if not r then return false end
    local now=os.clock(); local list=fruits(); fruitCount=#list
    for obj,t in pairs(fruitCooldown) do if t<=now or not obj.Parent then fruitCooldown[obj]=nil end end
    if fruitTarget and (not isGroundFruit(fruitTarget.object) or not fruitTarget.part:IsDescendantOf(Workspace)) then
        resetFruit(); stopMove(); lockedEnemy=nil; lastHP=nil; attackMethod=nil
    end
    if not fruitTarget then
        local dist=math.huge
        for _,v in ipairs(list) do
            local d=(r.Position-v.part.Position).Magnitude
            if not fruitCooldown[v.object] and isGroundFruit(v.object) and v.part:IsDescendantOf(Workspace) and d<dist then fruitTarget=v; dist=d end
        end
        if fruitTarget then fruitPatrol=nil; fruitArrival=0; lockedEnemy=nil; lastHP=nil; attackMethod=nil end
    end
    if fruitTarget then
        local v=fruitTarget
        if fruitArrival==0 and (r.Position-v.part.Position).Magnitude>3 then moveTo(v.part.CFrame,true); status('Bay tới trái ác quỷ',v.name); return true end
        stopMove()
        if fruitArrival==0 then
            fruitArrival=now
            if type(firetouchinterest)=='function' then safe('Fruit touch',function() firetouchinterest(r,v.part,0); firetouchinterest(r,v.part,1) end) end
            local prompt=v.object:FindFirstChildWhichIsA('ProximityPrompt',true)
            if prompt and type(fireproximityprompt)=='function' then safe('Fruit prompt',fireproximityprompt,prompt) end
        end
        if now-fruitArrival<2 then status('Đang chờ nhặt trái',v.name); return true end
        fruitCooldown[v.object]=now+30; resetFruit(); stopMove(); return false
    end
    if S.mode~='Idle' or not S.autoFruitPatrol then return false end
    if not fruitPatrol then
        local w=Workspace:FindFirstChild('_WorldOrigin'); local loc=w and w:FindFirstChild('Locations'); local points={}
        if loc then for _,v in ipairs(loc:GetChildren()) do local cf=positionOf(v); if cf then points[#points+1]={cf=cf,name=v.Name} end end end
        table.sort(points,function(a,b) return a.name<b.name end)
        if #points>0 then fruitPatrolIndex=fruitPatrolIndex%#points+1; fruitPatrol=points[fruitPatrolIndex]; fruitPatrolAt=0 end
    end
    if fruitPatrol then
        if moveTo(fruitPatrol.cf*CFrame.new(0,10,0),true) then
            if fruitPatrolAt==0 then fruitPatrolAt=now end
            if now-fruitPatrolAt>2 then fruitPatrol=nil end
        end
        status('Quét đảo tìm trái',fruitPatrol and fruitPatrol.name or '—'); return true
    end
    stopMove(); status('Chờ trái được tải'); return true
end
local function espTick()
    local _,_,root=character(); local seen={}
    if not root then clearMarks(); return end
    if S.players then for _,p in ipairs(Players:GetPlayers()) do if p~=player and p.Character then
        mark(p.Character:FindFirstChild('HumanoidRootPart'),p.Name,'players',seen,root)
    end end end
    if S.bosses then local f=enemyFolder(); if f then for _,m in ipairs(f:GetChildren()) do if isBoss(m) and enemyParts(m) then mark(m:FindFirstChild('HumanoidRootPart'),m.Name,'bosses',seen,root) end end end end
    if S.fruits then local list=fruits(); fruitCount=#list; for _,v in ipairs(list) do mark(v.part,v.name,'fruits',seen,root) end elseif not S.autoFruit then fruitCount=0 end
    if S.chests then local list=chests(); chestCount=#list; for _,v in ipairs(list) do mark(v.part,v.name,'chests',seen,root) end elseif S.mode~='Chest' then chestCount=0 end
    for part,m in pairs(marks) do if not seen[part] then m.gui:Destroy(); marks[part]=nil end end
end
for _,item in ipairs({{'Player ESP','Người chơi đã được tải','players'},{'Fruit ESP','Hiển thị trái rơi trên bản đồ','fruits'},{'Boss ESP','Boss đang xuất hiện','bosses'},{'Chest ESP','Rương nhận diện được','chests'}}) do
    local key=item[3]; local dest=key=='fruits' and fruitGroup or key=='chests' and chestGroup or otherESP; toggle(dest,item[1],item[2],function() return S[key] end,function(on) S[key]=on; safe('ESP refresh',espTick) end)
end
toggle(fruitGroup,'Auto Fruit','Tự bay tới nhặt trái, rồi tiếp tục farm',function() return S.autoFruit end,function(on) S.autoFruit=on; if not on then resetFruit(); stopMove() end end)
toggle(fruitGroup,'Fruit Patrol','Tuần tra đảo khi không cày cấp',function() return S.autoFruitPatrol end,function(on) S.autoFruitPatrol=on; if not on and not fruitTarget then resetFruit(); stopMove() end end)
do local _,info=textCard(esp,'Radar vật phẩm','Bật ESP hoặc Auto Fruit / Chest để theo dõi vật phẩm'); S.radarInfo=info end
action(esp,'Tắt toàn bộ ESP','Tắt toàn bộ đánh dấu',function() S.players=false; S.fruits=false; S.bosses=false; S.chests=false; clearMarks(); refreshToggles() end)
-- Travel: real replicated Locations, not invented coordinate tables.
local locContainer=create('Frame',travel,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y})
create('UIListLayout',locContainer,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
local seaInfo=select(2,textCard(travel,'Biển hiện tại','Đọc danh sách địa điểm...'))
local locConnections={}
local searchBox=create('TextBox',travel,{Size=UDim2.new(1,0,0,36),BackgroundColor3=C.card,BorderSizePixel=0,PlaceholderText='Tìm đảo / Search...',Text='',TextColor3=C.text,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false}); round(searchBox,9)
local function rebuildLocations()
    for _,c in ipairs(locConnections) do c:Disconnect() end; table.clear(locConnections)
    for _,v in ipairs(locContainer:GetChildren()) do if v:IsA('TextButton') or v:IsA('TextLabel') then v:Destroy() end end
    local world=Workspace:FindFirstChild('_WorldOrigin'); local locations=world and world:FindFirstChild('Locations')
    local list={}; local seen={}
    if locations then for _,v in ipairs(locations:GetChildren()) do
        local cf=positionOf(v)
        if cf and not seen[v.Name] then seen[v.Name]=true; table.insert(list,{name=v.Name,cf=cf}) end
    end end
    table.sort(list,function(a,b) return a.name<b.name end)
    seaInfo.Text='Biển '..tostring(sea())..'  •  '..#list..' địa điểm'
    local n=0
    for _,v in ipairs(list) do if searchBox.Text=='' or contains(v.name,searchBox.Text) then
        local item=v; n=n+1
        local b=button(locContainer,item.name..'  ›',UDim2.new(1,0,0,38),nil,C.card)
        local c=b.Activated:Connect(function()
            if sea()==0 then status('Không đúng trò chơi'); return end
            setMode('Travel'); travelGoal={cf=item.cf*CFrame.new(0,6,0),name=item.name}; status('Đang di chuyển',item.name)
        end); table.insert(locConnections,c)
    end end
    if n==0 then local l=label(locContainer,'Không tìm thấy địa điểm',4,0,-8,30,11,C.muted,false); l.LayoutOrder=1 end
end
action(travel,'Cập nhật địa điểm','Cập nhật danh sách hiện có',rebuildLocations)
action(travel,'Dừng di chuyển','Dừng di chuyển hiện tại',function() if S.mode=='Travel' then setMode('Idle') end end)
connect(searchBox:GetPropertyChangedSignal('Text'),rebuildLocations)
-- Move the location list after controls (explicit layout order).
for i,v in ipairs(travel:GetChildren()) do if v:IsA('GuiObject') then v.LayoutOrder=i end end
locContainer.LayoutOrder=999
connect(gui.Destroying,function() for _,c in ipairs(locConnections) do c:Disconnect() end end)
-- Reversible client graphics profiles. No instance deletion or collision changes.
;(function()
    local Lighting=game:GetService('Lighting')
    local originals=setmetatable({},{__mode='k'})
    local detached={} -- strong references only for temporarily detached visual-only objects
    local queue,head,tail={},1,0
    local generation=0
    local changed,failed=0,0
    local qualityNames={balanced='Cân bằng',low='Thấp',ultra='Cực thấp'}
    local perfGroup=group(settings,'HIỆU SUẤT & ĐỒ HỌA')
    local qualityInfo,graphicsInfo
    local function patch(obj,prop,value)
        local ok,old=pcall(function() return obj[prop] end)
        if not ok then failed=failed+1; return end
        if old==value then return end
        local bag=originals[obj]
        if not bag then bag={}; originals[obj]=bag end
        if bag[prop]==nil then bag[prop]={value=old} end
        local applied=pcall(function() obj[prop]=value end)
        if applied then bag[prop].applied=value; changed=changed+1 else failed=failed+1 end
    end
    local function restore()
        generation=generation+1; queue={}; head=1; tail=0
        for obj,bag in pairs(originals) do
            for prop,entry in pairs(bag) do
                pcall(function() if obj[prop]==entry.applied then obj[prop]=entry.value end end)
            end
        end
        originals=setmetatable({},{__mode='k'})
        for obj,oldParent in pairs(detached) do
            pcall(function() if obj.Parent==nil and oldParent.Parent~=nil then obj.Parent=oldParent end end)
        end
        detached={}; queue={}; head=1; tail=0
    end
    local function detachVisual(obj)
        if detached[obj] or not obj.Parent then return end
        local oldParent=obj.Parent
        local ok=pcall(function() obj.Parent=nil end)
        if ok then detached[obj]=oldParent; changed=changed+1 else failed=failed+1 end
    end
    V6.cleanupGraphics=restore
    local function simplify(o)
        local q=S.quality
        if o:IsA('PostEffect') or o:IsA('ParticleEmitter') or o:IsA('Trail') or o:IsA('Beam') or o:IsA('Smoke') or o:IsA('Fire') or o:IsA('Sparkles') then
            patch(o,'Enabled',false)
        elseif o:IsA('BasePart') then
            patch(o,'CastShadow',false)
            if q~='balanced' then patch(o,'Reflectance',0) end
            if q=='ultra' then
                patch(o,'Material',Enum.Material.SmoothPlastic); patch(o,'MaterialVariant','')
                if o:IsA('MeshPart') then
                    patch(o,'TextureID',''); patch(o,'RenderFidelity',Enum.RenderFidelity.Performance)
                end
                -- Keep collision, shape and identifiers unchanged; use a small flat color palette.
                local c=o.Color
                local function channel(v) return math.floor(v*5+.5)/5 end
                patch(o,'Color',Color3.new(channel(c.R),channel(c.G),channel(c.B)))
            end
        elseif q=='ultra' and (o:IsA('Decal') or o:IsA('Texture')) then
            patch(o,'Transparency',1)
        elseif q~='balanced' and o:IsA('Light') then
            patch(o,'Enabled',false)
        elseif q=='ultra' and o:IsA('Clouds') then
            patch(o,'Enabled',false)
        elseif q=='ultra' and o:IsA('SpecialMesh') then
            patch(o,'TextureId',''); patch(o,'VertexColor',Vector3.new(1,1,1))
        elseif q=='ultra' and (o:IsA('SurfaceAppearance') or o:IsA('Sky')) then
            -- PBR maps and skybox asset properties can be protected; detach locally instead.
            detachVisual(o)
        elseif q=='ultra' and o:IsA('Atmosphere') then
            patch(o,'Density',0); patch(o,'Haze',0); patch(o,'Glare',0)
        end
    end
    local function enqueue(o)
        if not S.fixLag then return end
        tail=tail+1; queue[tail]=o
    end
    connect(Workspace.DescendantAdded,enqueue); connect(Lighting.DescendantAdded,enqueue)
    local function refreshGraphics()
        restore(); changed=0; failed=0
        if not S.fixLag then if graphicsInfo then graphicsInfo.Text='Đồ họa gốc đã được khôi phục nếu thuộc tính còn hợp lệ' end; return end
        local token=generation
        patch(Lighting,'GlobalShadows',false)
        if S.quality=='ultra' then
            patch(Lighting,'EnvironmentDiffuseScale',0); patch(Lighting,'EnvironmentSpecularScale',0)
            patch(Lighting,'Brightness',0); patch(Lighting,'Ambient',Color3.fromRGB(170,170,170)); patch(Lighting,'OutdoorAmbient',Color3.fromRGB(170,170,170))
            patch(Lighting,'ColorShift_Top',Color3.new()); patch(Lighting,'ColorShift_Bottom',Color3.new()); patch(Lighting,'ExposureCompensation',0)
            pcall(function() patch(Lighting,'LightingStyle',Enum.LightingStyle.Soft) end)
            local terrain=Workspace:FindFirstChildOfClass('Terrain')
            if terrain then patch(terrain,'WaterWaveSize',0); patch(terrain,'WaterWaveSpeed',0); patch(terrain,'WaterReflectance',0); patch(terrain,'Decoration',false) end
        end
        local ok,ugs=pcall(function() return UserSettings():GetService('UserGameSettings') end)
        if ok and ugs then
            local q=S.quality=='balanced' and Enum.SavedQualitySetting.QualityLevel4 or S.quality=='low' and Enum.SavedQualitySetting.QualityLevel2 or Enum.SavedQualitySetting.QualityLevel1
            patch(ugs,'SavedQualityLevel',q)
        else failed=failed+1 end
        task.spawn(function()
            for _,root in ipairs({Lighting,Workspace}) do
                if not alive or not S.fixLag or token~=generation then return end
                local all=root:GetDescendants()
                for i,o in ipairs(all) do
                    if not alive or not S.fixLag or token~=generation then return end
                    enqueue(o)
                    if i%250==0 then task.wait() end
                end
            end
        end)
    end
    toggle(perfGroup,'Fix Lag','Cực thấp: bỏ PBR, texture, bóng, giảm mesh LOD',function() return S.fixLag end,function(on) S.fixLag=on; refreshGraphics() end)
    do
        local f=card(perfGroup,73); label(f,'Mức đồ họa',13,4,-26,23,14,C.text,true)
        local bs={}; local options={'balanced','low','ultra'}; local function refresh()
            for k,b in pairs(bs) do local on=S.quality==k; b.BackgroundColor3=on and C.selected or C.panel; b.TextColor3=on and C.green or C.muted end
        end
        for i,k in ipairs(options) do
            local b=button(f,qualityNames[k],UDim2.new(1/3,-12,0,34),UDim2.new((i-1)/3,8,0,31),C.panel,function()
                if S.quality~=k then S.quality=k; refresh(); if S.fixLag then refreshGraphics() end end
            end)
            b.TextSize=11; bs[k]=b
        end
        refresh()
    end
    graphicsInfo=select(2,textCard(perfGroup,'Trạng thái đồ họa','Chưa bật Fix Lag'))
    toggle(perfGroup,'Tiết kiệm tài nguyên','Giảm tần suất cập nhật ESP',function() return S.performance end,function(on) S.performance=on end)
    local blackout=create('ScreenGui',gui.Parent,{Name='BeckvnBlackScreen',DisplayOrder=1001,ResetOnSpawn=false,IgnoreGuiInset=true,Enabled=false})
    local cover=create('TextButton',blackout,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Text='Chạm để trở lại',TextColor3=Color3.fromRGB(105,105,105),Font=Enum.Font.Gotham,TextSize=14,AutoButtonColor=false,Modal=true})
    V6.cleanupBlack=function() if blackout.Parent then blackout:Destroy() end end
    connect(cover.Activated,function() blackout.Enabled=false; refreshToggles() end)
    toggle(perfGroup,'Black Screen','Màn hình đen • chạm để thoát',function() return blackout.Enabled end,function(on) blackout.Enabled=on end)
    task.spawn(function()
        local lastStatus=''
        while alive do
            if S.fixLag then
                for _=1,100 do
                    if head>tail then queue={}; head=1; tail=0; break end
                    local o=queue[head]; queue[head]=nil; head=head+1
                    if o and o.Parent then pcall(simplify,o) end
                end
                local message=qualityNames[S.quality]..' • '..changed..' đổi • '..failed..' bị giới hạn • '..S.fps..' FPS'
                if graphicsInfo and message~=lastStatus then graphicsInfo.Text=message; lastStatus=message end
            else lastStatus=''
            end
            task.wait(.15)
        end
    end)
    if S.fixLag then refreshGraphics() end
end)()
;(function()
local preferences=group(settings,'TÙY CHỌN')
toggle(preferences,'Menu thu gọn','Thu gọn menu',function() return S.compact end,function(on) S.compact=on; fit(false) end)
toggle(preferences,'Thông báo thông minh','Trái, boss, lên cấp và lỗi mới',function() return S.notifications end,function(on) S.notifications=on end)
do
    local configInfo
    V6.saveConfig=function()
        if not V6.hasFileAPI then return false end
        local d={version=1}
        for _,k in ipairs({'performance','compact','fastAttack','fixLag','notifications','autoFruitPatrol','quality','speed','height','attackDelay','targetLevel','smartReach','smartZone','notifyWeapons','weaponType','weaponName','statChoices','statBatch','notifyTypes','hopWait'}) do d[k]=S[k] end
        local v,sz,pos=gui.AbsoluteSize,shell.AbsoluteSize,shell.AbsolutePosition
        d.x=math.clamp(pos.X/math.max(1,v.X-sz.X),0,1); d.y=math.clamp(pos.Y/math.max(1,v.Y-sz.Y),0,1)
        local bp,bs=bubble.AbsolutePosition,bubble.AbsoluteSize; d.bx=math.clamp(bp.X/math.max(1,v.X-bs.X),0,1); d.by=math.clamp(bp.Y/math.max(1,v.Y-bs.Y),0,1)
        return pcall(function() writefile(V6.configPath,game:GetService('HttpService'):JSONEncode(d)) end)
    end
    configInfo=action(preferences,'Save Config','Lưu thiết lập và vị trí menu trên thiết bị',function()
        local ok=V6.saveConfig()
        configInfo.Text=ok and 'Đã lưu • tự đọc ở lần mở tiếp theo' or 'Không ghi được file cấu hình'
    end)
end
end)()
-- Target level only stops Level mode; no other modes are changed.
;(function()
    local targetGroup=group(farm,'CẤP ĐỘ MỤC TIÊU')
    local f=card(targetGroup,64); label(f,'Cấp độ muốn đạt',13,3,-26,23,13,C.text,true)
    local input=create('TextBox',f,{Size=UDim2.new(1,-26,0,29),Position=UDim2.fromOffset(13,29),BackgroundColor3=C.panel,BorderSizePixel=0,Text=S.targetLevel>0 and tostring(S.targetLevel) or '',PlaceholderText='Nhập cấp độ',TextColor3=C.text,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false}); round(input,8)
    connect(input.FocusLost,function()
        local n=tonumber(input.Text)
        if n and n==math.floor(n) and n>=1 and n<=1000000 then S.targetLevel=n; input.Text=tostring(n)
        else S.targetLevel=0; S.targetEnabled=false; input.Text=''; refreshToggles() end
    end)
    toggle(targetGroup,'Target Level','Tự dừng cày cấp khi đạt mốc đã nhập',function() return S.targetEnabled end,function(on)
        S.targetEnabled=on and S.targetLevel>0
        if on and not S.targetEnabled then input:CaptureFocus() end
    end)
end)()
S.slider(travel,'Tốc độ di chuyển','Tốc độ bay', {120,180,220,280},function() return S.speed end,function(v) S.speed=v end,function(v) return v..' studs/s' end)
S.slider(combatGroup,'Tốc độ đánh','Thời gian giữa lần thử • bật Fast Attack', S.attackRates,function() return S.attackDelay end,function(v) S.attackDelay=v end,function(v) return string.format('%.3fs',v) end)
S.slider(combatGroup,'Độ cao farm','Khoảng cách trên quái • tối đa 32 studs', S.farmHeights,function() return S.height end,function(v) S.height=v; S.hoverAnchor=nil; S.reachState=nil end,function(v) return v..' studs' end)
toggle(combatGroup,'Smart Reach','Tự hạ độ cao nếu không gây sát thương',function() return S.smartReach end,function(on) S.smartReach=on; S.reachState=nil; S.hoverAnchor=nil end)
local diagTitle,diagInfo=textCard(settings,'Chẩn đoán','Chưa có lỗi')
local combatInfo=select(2,textCard(settings,'Theo dõi chiến đấu','Theo dõi máu mục tiêu'))
local scanInfo=select(2,textCard(settings,'Quét vật phẩm','Số trái và rương đã phát hiện'))
S.nearbyInfo=select(2,textCard(farm,'Khu vực farm','Theo dõi người chơi gần nhân vật'))
local detailInfo=select(2,textCard(settings,'Lỗi gần nhất','Không có'))
local diagnostic=card(settings,150)
local diagnosticText=create('TextLabel',diagnostic,{BackgroundTransparency=1,Position=UDim2.fromOffset(9,5),Size=UDim2.new(1,-18,1,-10),Text='Đang kiểm tra hệ thống...',TextColor3=C.muted,TextSize=11,Font=Enum.Font.Gotham,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
action(settings,'Đặt lại chẩn đoán','Xóa lỗi và đọc lại module',function() S.errors=0; S.lastError='Không có'; questCache=nil; guideCache=nil; selectedQuest=nil; S.spawnCache={}; lastQuestResolve=-10 end)
if type(setclipboard)=='function' then
    action(settings,'Sao chép chẩn đoán','Sao chép trạng thái để báo lỗi',function()
        safe('Clipboard',setclipboard,diagnosticText.Text..'\n'..combatInfo.Text)
    end)
end
action(settings,'Đóng hub','Dừng tác vụ và xóa giao diện',function() env.BeckvnShutdown() end)
local fpsCount,fpsTime=0,os.clock()
connect(Run.RenderStepped,function()
    fpsCount=fpsCount+1; local now=os.clock(); local dt=now-fpsTime
    if dt>=1 then S.fps=math.floor(fpsCount/dt+.5); fpsCount=0; fpsTime=now end
end)
connect(player.CharacterRemoving,function() stopMove(); resetFruit(); lockedEnemy=nil; lastHP=nil; attackMethod=nil; clearMarks(); status('Đang hồi sinh') end)
-- Recovery is automatic; do not reset S.mode, selected options, or the travel destination.
connect(player.CharacterAdded,function(c)
    local h=c:WaitForChild('Humanoid',10); local r=c:WaitForChild('HumanoidRootPart',10)
    if not alive or player.Character~=c or not h or not r then return end
    lockedEnemy=nil; lastHP=nil; attackMethod=nil; chestTarget=nil; chestArrival=0; QP.tracked=nil; QP.observed={}
    status(S.mode=='Idle' and 'Sẵn sàng' or 'Tiếp tục tác vụ sau hồi sinh')
end)
;(function()
    local known=setmetatable({},{__mode='k'}); local previousLevel=level(); local previousErrors=S.errors
    local lastToast=-10
    local function toast(title,body)
        if os.clock()-lastToast<2 then return false end
        local ok=pcall(function() game:GetService('StarterGui'):SetCore('SendNotification',{Title='[Beckvn] • '..title,Text=body,Duration=4}) end)
        if ok then lastToast=os.clock() end
        return ok
    end
    task.spawn(function()
        while alive do
            local lv=level()
            if S.notifications then
                if lv and previousLevel and lv>previousLevel then if toast('Lên cấp','Cấp độ hiện tại: '..lv) then previousLevel=lv end
                elseif previousLevel==nil then previousLevel=lv end
                if S.errors<previousErrors then previousErrors=S.errors end
                if S.errors>previousErrors then if toast('Lỗi tác vụ',S.lastError) then previousErrors=S.errors end end
                for _,v in ipairs(fruits()) do if not known[v.object] and toast('Phát hiện trái',v.name) then known[v.object]=true end end
                local f=enemyFolder(); if f then for _,m in ipairs(f:GetChildren()) do if isBoss(m) and enemyParts(m) and not known[m] and toast('Boss xuất hiện',m.Name) then known[m]=true end end end
            else previousLevel=lv; previousErrors=S.errors end
            task.wait(4)
        end
    end)
end)()
local function refreshDashboard()
    local lv=level(); local elapsed=math.floor(os.clock()-started)
    local beli=tonumber(dataValue('Beli'))
    if QP.firstLevel==nil and lv then QP.firstLevel=lv end
    if QP.firstBeli==nil and beli then QP.firstBeli=beli end
    if QP.statsLabel then
        local dl=lv and QP.firstLevel and string.format('%+d',lv-QP.firstLevel) or '—'
        local db=beli and QP.firstBeli and string.format('%+d',beli-QP.firstBeli) or '—'
        QP.statsLabel.Text='Cấp: '..dl..'  |  Beli: '..db..'\nQuest đủ số trên UI: '..QP.confirmed
    end
    if QP.progressLabel then
        local valid=S.mode=='Level' and QP.done~=nil and QP.total and QP.total>0
        QP.progressLabel.Text=valid and ('Tiến độ nhiệm vụ  •  '..QP.done..' / '..QP.total) or 'Tiến độ nhiệm vụ  •  chưa đọc được'
        QP.track.Visible=not not valid; QP.fill.Size=UDim2.fromScale(valid and math.clamp(QP.done/QP.total,0,1) or 0,1)
    end
    playerTitle.Text=player.Name..'  •  Sea '..tostring(sea())
    playerInfo.Text='Cấp '..tostring(lv or '?')..'  |  Beli '..tostring(dataValue('Beli') or '?')
    activityTitle.Text=(modeVN[S.mode] or S.mode)..'  •  '..string.format('%02d:%02d',math.floor(elapsed/60),elapsed%60)
    activityInfo.Text=S.status..'  |  '..S.target
    local count=0; for _ in pairs(marks) do count=count+1 end
    perfTitle.Text=tostring(S.fps)..' FPS  •  '..count..' đánh dấu'
    perfInfo.Text=S.performance and 'Đang tiết kiệm tài nguyên' or 'Chế độ tiêu chuẩn'
    questTitle.Text=S.quest; questInfo.Text=S.status..'  |  '..S.target
    diagTitle.Text='Diagnostics  •  '..S.errors..' lỗi'; diagInfo.Text=remoteBusy and 'Đang gửi yêu cầu nhiệm vụ' or 'Hệ thống đang hoạt động'
    combatInfo.Text='HP: '..tostring(lastHP or '—')..' | '..lastAttackMethod..' | DMG: '..math.floor(damageTotal)..' | Cao: '..tostring(S.effectiveHeight or '—')
    scanInfo.Text='Trái: '..fruitCount..' | Rương: '..chestCount
    if S.radarInfo then
        local _,_,root=character()
        local function nearest(list)
            local best,dist=nil,math.huge
            if root then for _,v in ipairs(list) do if v.part:IsDescendantOf(Workspace) then local d=(root.Position-v.part.Position).Magnitude; if d<dist then best=v; dist=d end end end end
            return best and (best.name..' • '..math.floor(dist)..' studs') or 'Chưa phát hiện'
        end
        local f=(S.fruits or S.autoFruit) and nearest(fruits()) or 'Đang tắt'
        local c=(S.chests or S.mode=='Chest') and nearest(chests()) or 'Đang tắt'
        S.radarInfo.Text='Trái: '..f..'\nRương: '..c
    end
    if S.nearbyInfo then
        local _,_,r=character(); local count=0; local nearest=math.huge
        if r and (S.mode=='Level' or S.mode=='Mastery' or S.mode=='Boss') then
            for _,other in ipairs(Players:GetPlayers()) do
                local c=other~=player and other.Character; local p=c and c:FindFirstChild('HumanoidRootPart')
                if p then local d=(p.Position-r.Position).Magnitude; if d<80 then count=count+1; nearest=math.min(nearest,d) end end
            end
            S.nearbyInfo.Text=count>0 and ('Có '..count..' người gần • '..math.floor(nearest)..' studs') or 'Không thấy người chơi trong 80 studs'
        else S.nearbyInfo.Text='Chỉ theo dõi khi đang farm' end
    end
    detailInfo.Text=S.lastError
    diagnosticText.Text='Mã game: '..tostring(game.PlaceId)..' | Biển: '..sea()..'\nQuests: '..tostring(RS:FindFirstChild('Quests')~=nil)..' | Guide: '..tostring(RS:FindFirstChild('GuideModule')~=nil)..'\nEnemies: '..tostring(enemyFolder()~=nil)..' | Giao diện quest: '..tostring(QP.panel()~=nil)..'\nNhiệm vụ: '..questText..' • '..tostring(QP.phase)..'\nQuái: '..nearbyNames..'\nLệch vị trí: '..math.floor(motionError)..' studs\n'..S.lastError
    foot.Text='● '..S.status; foot.TextColor3=S.errors>0 and C.danger or C.green
end
-- Independent automation module; no additional top-level locals.
;(function()
    local TS=game:GetService('TeleportService'); local HS=game:GetService('HttpService')
    local types={'Melee','Sword','Gun','Blox Fruit'}
    local vn={Melee='Võ thuật',Sword='Kiếm',Gun='Súng',['Blox Fruit']='Trái ác quỷ',Defense='Phòng thủ',['Demon Fruit']='Trái ác quỷ'}
    local function comm()
        local f=RS:FindFirstChild('Remotes'); local r=f and f:FindFirstChild('CommF_')
        if r and r:IsA('RemoteFunction') then return r end
    end
    local function toolsOwned()
        local list={}; local bp=player:FindFirstChildOfClass('Backpack'); local c=player.Character
        for _,container in pairs({bp=bp,character=c}) do for _,t in ipairs(container:GetChildren()) do if t:IsA('Tool') then list[#list+1]=t end end end
        table.sort(list,function(a,b) return a.Name<b.Name end); return list
    end
    local function physicalFruit(t)
        local tip=t.ToolTip:lower(); local n=t.Name:lower()
        return tip~='melee' and tip~='sword' and tip~='gun' and (t:FindFirstChild('Fruit')~=nil or (n:match('%sfruit$')~=nil and t:FindFirstChild('Handle')~=nil))
    end
    local function category(t)
        if physicalFruit(t) then return nil end
        local tip=t.ToolTip:lower()
        if tip=='melee' then return 'Melee' elseif tip=='sword' then return 'Sword' elseif tip=='gun' then return 'Gun' elseif tip=='blox fruit' or tip=='devil fruit' then return 'Blox Fruit' end
    end
    local equipGroup=group(farm,'VŨ KHÍ TỰ ĐỘNG')
    local equipInfo=select(2,textCard(equipGroup,'Vũ khí đã chọn',vn[S.weaponType]))
    local row=card(equipGroup,92); local buttons={}
    local function redrawWeapon()
        for k,b in pairs(buttons) do b.BackgroundColor3=k==S.weaponType and C.selected or C.panel; b.TextColor3=k==S.weaponType and C.green or C.muted end
    end
    local weaponBox
    for i,k in ipairs(types) do
        local b=button(row,k..' / '..vn[k],UDim2.new(.5,-10,0,35),UDim2.new((i-1)%2*.5,7,0,7+math.floor((i-1)/2)*42),C.panel,function()
            S.weaponType=k; S.weaponName=''; S.autoEquip=true; if weaponBox then weaponBox.Text='' end; redrawWeapon(); refreshToggles()
        end); b.TextSize=11; buttons[k]=b
    end
    redrawWeapon()
    weaponBox=create('TextBox',equipGroup,{Size=UDim2.new(1,0,0,42),BackgroundColor3=C.card,BorderSizePixel=0,PlaceholderText='Tên vũ khí cụ thể (không bắt buộc)',Text=S.weaponName,TextColor3=C.text,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12,ClearTextOnFocus=false}); round(weaponBox,12)
    connect(weaponBox.FocusLost,function() S.weaponName=weaponBox.Text:sub(1,100); S.autoEquip=true; refreshToggles() end)
    toggle(equipGroup,'Auto Equip','Tự trang bị loại đã chọn khi chiến đấu',function() return S.autoEquip end,function(on) S.autoEquip=on end)
    local lastEquip=-10
    S.equipSelected=function(c,h)
        local function matches(t) return t and category(t)==S.weaponType and (S.weaponName=='' or t.Name:lower()==S.weaponName:lower()) end
        local current=c:FindFirstChildOfClass('Tool'); if matches(current) then equipInfo.Text=current.Name..' • Đã trang bị'; return current end
        if os.clock()-lastEquip<.6 then return nil end
        lastEquip=os.clock()
        for _,t in ipairs(toolsOwned()) do if matches(t) then
            safe('Equip',function() h:EquipTool(t) end); equipInfo.Text=t.Name..' • Đang trang bị'; return t.Parent==c and t or nil
        end end
        equipInfo.Text='Không có '..(S.weaponName~='' and S.weaponName or vn[S.weaponType]); return nil
    end
    task.spawn(function() while alive do
        if S.autoEquip and not S.teleporting and S.mode=='Idle' and not S.autoFruit then
            local c,h=character(); if c and h then safe('Equip selected',S.equipSelected,c,h) end
        end
        task.wait(.8)
    end end)
    toggle(combatGroup,'Smart Farm Zone','Ưu tiên quái xa người chơi khác',function() return S.smartZone end,function(on) S.smartZone=on end)
    local stats=group(farm,'AUTO STATS • CỘNG ĐIỂM')
    local statInfo=select(2,textCard(stats,'Điểm chưa sử dụng','Đang đọc dữ liệu'))
    toggle(stats,'Auto Stats','Tự cộng điểm theo mục đã chọn • không hoàn tác',function() return S.autoStats end,function(on) S.autoStats=on end)
    local order={'Melee','Defense','Sword','Gun','Demon Fruit'}
    for _,k in ipairs(order) do toggle(stats,k,vn[k],function() return S.statChoices[k] end,function(on) S.statChoices[k]=on end) end
    S.slider(stats,'Điểm mỗi lượt','Chia lần lượt giữa các mục bật',{1,3,5,10,20,50},function() return S.statBatch end,function(v) S.statBatch=v end,tostring)
    local index=0; local statBackoff=0
    task.spawn(function() while alive do
        local n=tonumber(dataValue('Points')); statInfo.Text=n and tostring(n)..' điểm còn lại' or 'Chưa đọc được Points'
        if S.autoStats and sea()~=0 and not S.teleporting and not remoteBusy and not S.inventoryBusy and n and n>0 and os.clock()>=statBackoff then
            local r=comm(); local k
            for _=1,#order do index=index%#order+1; if S.statChoices[order[index]] then k=order[index]; break end end
            if r and k then
                S.inventoryBusy=true; local ok,res=pcall(function() return r:InvokeServer('AddPoint',k,math.min(n,S.statBatch)) end); S.inventoryBusy=false
                if not ok or res==false then statBackoff=os.clock()+5; report('Auto Stats',ok and 'Máy chủ từ chối' or res) else task.wait(.5); local after=tonumber(dataValue('Points')); if after and after>=n then statBackoff=os.clock()+3 end end
            end
        end
        task.wait(1.2)
    end end)
    local storeInfo=select(2,textCard(fruitGroup,'Kho trái','Chưa bật lưu tự động'))
    toggle(fruitGroup,'Auto Store Fruit','Lưu trái vật lý nếu chưa có trong kho',function() return S.autoStore end,function(on) S.autoStore=on end)
    local attempted=setmetatable({},{__mode='k'}); local catalog,catAt={},-1000
    local function fruitID(t)
        local n=norm(t.Name):gsub('fruit$','')
        local original=t:GetAttribute('OriginalName'); if type(original)=='string' and catalog[original] then return original end
        for id,aliases in pairs(catalog) do if aliases[n] then return id end end
    end
    local function heldFruit()
        for _,t in ipairs(toolsOwned()) do if physicalFruit(t) then return t end end
    end
    local function refreshCatalog(r)
        if os.clock()-catAt<180 and next(catalog) then return true end
        catAt=os.clock(); local result=r:InvokeServer('GetFruits',false)
        if type(result)~='table' then return false end
        local map={}
        for _,v in pairs(result) do if type(v)=='table' then
            local id=v.OriginalName or v.Name
            if type(id)=='string' and id:find('-',1,true) then
                local aliases={}; local first,last=id:match('^(.-)%-(.+)$')
                for _,name in ipairs({id,first or '',last or '',v.DisplayName or '',v.Name or ''}) do local n=norm(name):gsub('fruit$',''); if n~='' then aliases[n]=true end end
                map[id]=aliases
            end
        end end
        if next(map) then catalog=map; return true end; return false
    end
    local function storeTick()
        if not S.autoStore or S.teleporting or remoteBusy or S.inventoryBusy or sea()==0 then return end
        local t=heldFruit(); if not t or (attempted[t] and os.clock()-attempted[t]<45) then return end
        local r=comm(); if not r then return end
        attempted[t]=os.clock(); S.inventoryBusy=true
        local ok,err=pcall(function()
            if not refreshCatalog(r) then storeInfo.Text='Không đọc được danh mục trái'; return end
            local id=fruitID(t); if not id then storeInfo.Text='Chưa xác minh ID: '..t.Name; return end
            local inv=r:InvokeServer('getInventory'); if type(inv)~='table' then storeInfo.Text='Không đọc được kho • giữ nguyên trái'; return end
            for _,v in pairs(inv) do if type(v)=='table' and (v.Name==id or v.OriginalName==id) and (tonumber(v.Count) or 1)>0 then storeInfo.Text='Đã có '..id..' • không lưu trùng'; return end end
            if not S.autoStore or not t.Parent then return end
            local name=t.Name; r:InvokeServer('StoreFruit',id,t); task.wait(.5)
            if not t.Parent or (t.Parent~=player:FindFirstChildOfClass('Backpack') and t.Parent~=player.Character) then storeInfo.Text='Đã rời túi: '..name..' • kiểm tra kho' else storeInfo.Text='Chưa xác nhận lưu: '..name end
        end)
        S.inventoryBusy=false; if not ok then report('Store Fruit',err); storeInfo.Text='Lưu trái thất bại • giữ nguyên vật phẩm' end
    end
    task.spawn(function() while alive do storeTick(); task.wait(2.5) end end)
    local notifyGroup=group(esp,'THÔNG BÁO TRANG BỊ')
    toggle(notifyGroup,'Weapon Notifications','Báo khi nhận thêm trang bị vào túi',function() return S.notifyWeapons end,function(on) S.notifyWeapons=on end)
    for _,k in ipairs(types) do toggle(notifyGroup,k,vn[k],function() return S.notifyTypes[k] end,function(on) S.notifyTypes[k]=on end) end
    local known={}; local initialized=false; local pending={}
    task.spawn(function() while alive do
        local now={}; for _,t in ipairs(toolsOwned()) do local k=category(t) or (physicalFruit(t) and 'Blox Fruit'); if k then
            local key=k..':'..t.Name; now[key]=true
            if initialized and not known[key] and S.notifications and S.notifyWeapons and S.notifyTypes[k] then pending[#pending+1]=vn[k]..': '..t.Name end
        end end
        known=now; initialized=true
        if #pending>0 then local msg=table.remove(pending,1); pcall(function() game:GetService('StarterGui'):SetCore('SendNotification',{Title='[Beckvn] • Trang bị',Text=msg,Duration=4}) end) end
        task.wait(3)
    end end)
    local server=group(travel,'MÁY CHỦ • SERVER')
    local serverInfo=select(2,textCard(server,'Trạng thái server','Sẵn sàng'))
    local queueFn=queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    local resumeKey='BeckvnFruitHopV4'; local visited={[game.JobId]=true}; local fruitSince=os.clock(); local nextHop=0
    local function setResume(on)
        local ids={}; for id in pairs(visited) do if #ids<60 then ids[#ids+1]=id end end
        local raw=HS:JSONEncode({active=on,place=game.PlaceId,source=game.JobId,expires=os.time()+180,wait=S.hopWait,store=S.autoStore,visited=ids})
        return pcall(function() TS:SetTeleportSetting(resumeKey,raw) end)
    end
    local function prepareResume()
        if type(queueFn)~='function' then return false,'Delta không có queue_on_teleport' end
        if not setResume(true) then return false,'Không lưu được trạng thái chuyển server' end
        local ok,e=pcall(queueFn,[[task.wait(5); local ok,s=pcall(function() return game:HttpGet('https://raw.githubusercontent.com/bach210/Beckvn/main/Beckvn.lua') end); if ok then local f=loadstring(s); if f then f() end end]])
        if not ok then setResume(false); return false,tostring(e) end; return true
    end
    local function hop(rejoin,auto)
        if S.teleporting or os.clock()<nextHop or sea()==0 then return end
        if heldFruit() then serverInfo.Text='Đang cầm trái chưa lưu • không chuyển'; return end
        S.teleporting=true; nextHop=os.clock()+20; stopMove()
        task.spawn(function()
            local ok,err=pcall(function()
                local id=game.JobId
                if not rejoin then
                    local cursor=nil; local best,bestCount=nil,math.huge
                    for _=1,3 do
                        local url='https://games.roblox.com/v1/games/'..game.PlaceId..'/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true'
                        if cursor then url=url..'&cursor='..HS:UrlEncode(cursor) end
                        local page=HS:JSONDecode(game:HttpGet(url))
                        for _,v in ipairs(page.data or {}) do if type(v.id)=='string' and v.id~=game.JobId and not visited[v.id] and type(v.playing)=='number' and type(v.maxPlayers)=='number' and v.playing<v.maxPlayers and v.playing<bestCount then best,bestCount=v.id,v.playing end end
                        cursor=page.nextPageCursor; if best or not cursor then break end
                    end
                    if not best then error('Không tìm thấy server khác còn chỗ') end; id=best
                end
                visited[id]=true
                if auto then if not S.autoHopFruit then error('Đã dừng tìm trái') end; local ready,why=prepareResume(); if not ready then S.autoHopFruit=false; refreshToggles(); error(why) end else setResume(false) end
                serverInfo.Text=rejoin and 'Đang vào lại máy chủ' or 'Đang chuyển server ít người'
                TS:TeleportToPlaceInstance(game.PlaceId,id,player)
            end)
            if not ok then S.teleporting=false; setResume(false); serverInfo.Text='Chuyển server thất bại'; report('Server',err) end
            task.delay(20,function() if alive and S.teleporting then S.teleporting=false; setResume(false); serverInfo.Text='Chưa chuyển được • có thể thử lại' end end)
        end)
    end
    connect(TS.TeleportInitFailed,function(p,_,msg) if p==player and S.teleporting then S.teleporting=false; setResume(false); serverInfo.Text='Không vào được máy chủ'; report('Teleport',msg) end end)
    action(server,'Rejoin Server','Vào lại máy chủ hiện tại',function() S.autoHopFruit=false; refreshToggles(); hop(true,false) end)
    action(server,'Server Hop','Tìm máy chủ công khai ít người',function() S.autoHopFruit=false; refreshToggles(); hop(false,false) end)
    toggle(server,'Auto Hop Fruit','Tìm trái, nhặt và chuyển server khi chưa thấy',function() return S.autoHopFruit end,function(on)
        if on and type(queueFn)~='function' then serverInfo.Text='Thiếu API tiếp tục sau chuyển server'; return end
        S.autoHopFruit=on; fruitSince=os.clock(); if on then setMode('Idle'); S.autoFruit=true; S.autoStore=true; S.autoFruitPatrol=true else setResume(false); S.autoFruit=false; stopMove(); resetFruit() end; refreshToggles()
    end)
    S.slider(server,'Thời gian quét','Chờ tải và tuần tra trước khi chuyển',{60,90,120,180},function() return S.hopWait end,function(v) S.hopWait=v end,function(v) return v..'s' end)
    do
        local ok,raw=pcall(function() return TS:GetTeleportSetting(resumeKey) end)
        if ok and type(raw)=='string' then local good,d=pcall(function() return HS:JSONDecode(raw) end)
            setResume(false)
            if good and type(d)=='table' and d.active==true and d.place==game.PlaceId and d.source~=game.JobId and type(d.expires)=='number' and d.expires>=os.time() and type(queueFn)=='function' then
                if type(d.visited)=='table' then for i,id in ipairs(d.visited) do if i<=60 and type(id)=='string' then visited[id]=true end end end
                S.autoHopFruit=true; S.autoFruit=true; S.autoStore=d.store==true; S.autoFruitPatrol=true; if table.find({60,90,120,180},d.wait) then S.hopWait=d.wait end
            end
        end
    end
    task.spawn(function() while alive do
        if S.autoHopFruit and not S.teleporting then
            if not S.autoFruit or S.mode~='Idle' then S.autoHopFruit=false; refreshToggles(); serverInfo.Text='Đã dừng chuyển server tìm trái'
            elseif #fruits()>0 or heldFruit() then fruitSince=os.clock(); serverInfo.Text='Có trái hoặc đang giữ trái • chưa chuyển'
            else local remain=math.max(0,math.ceil(S.hopWait-(os.clock()-fruitSince))); serverInfo.Text='Quét server • còn '..remain..'s'; if remain==0 then hop(false,true); fruitSince=os.clock() end end
        end
        task.wait(3)
    end end)
end)()

local function assignOrder(p)
    local order=0
    for _,v in ipairs(p:GetChildren()) do
        if v:IsA('GuiObject') then order=order+1; v.LayoutOrder=order
            if v:FindFirstChildOfClass('UIListLayout') then assignOrder(v) end
        end
    end
end
for _,p in pairs(pages) do assignOrder(p) end
locContainer.LayoutOrder=999
show('Home'); refreshToggles(); safe('Locations',rebuildLocations)
task.spawn(function()
    while alive do
        if S.mode=='Level' and S.targetEnabled and S.targetLevel>0 and (level() or 0)>=S.targetLevel then
            setMode('Idle'); status('Đã đạt cấp độ mục tiêu',tostring(S.targetLevel))
        else safe('Farm task',farmTick) end
        task.wait(S.fastAttack and (S.mode=='Level' or S.mode=='Mastery' or S.mode=='Boss') and math.min(.03,S.attackDelay) or (S.performance and .10 or .05))
    end
end)
task.spawn(function()
    while alive do
        if S.players or S.fruits or S.bosses or S.chests then safe('ESP task',espTick) end
        task.wait(S.performance and 1.5 or .65)
    end
end)
task.spawn(function()
    while alive do safe('Dashboard',refreshDashboard); task.wait(shell.Visible and 1.2 or 4) end
end)
