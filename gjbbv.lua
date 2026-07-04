local _buterFont = nil
pcall(function()
    local _fontName = "Windows-XP-Tahoma"
    local _fontFolder = "bighook"
    local _fontUrl = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf"
    if not isfolder(_fontFolder) then makefolder(_fontFolder) end
    if not isfile(_fontFolder .. "/" .. _fontName .. ".ttf") then
        writefile(_fontFolder .. "/" .. _fontName .. ".ttf", game:HttpGet(_fontUrl))
    end
    if not isfile(_fontFolder .. "/" .. _fontName .. ".json") then
        local HttpService = game:GetService("HttpService")
        local fontData = {
            name = _fontName,
            faces = {{
                name = "Regular", weight = 400, style = "normal",
                assetId = getcustomasset(_fontFolder .. "/" .. _fontName .. ".ttf")
            }}
        }
        writefile(_fontFolder .. "/" .. _fontName .. ".json", HttpService:JSONEncode(fontData))
    end
    _buterFont = Font.new(getcustomasset(_fontFolder .. "/" .. _fontName .. ".json"))
end)
if not _buterFont then

    pcall(function() _buterFont = Font.fromEnum(Enum.Font.RobotoMono) end)
    if not _buterFont then
        _buterFont = Font.new("rbxasset://fonts/families/RobotoMono.json")
    end
end

local _selectedScript = nil

local _hxSetEnabled = nil

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer
local Camera           = workspace.CurrentCamera
local GuiInset         = game:GetService("GuiService"):GetGuiInset()
local Mouse            = LocalPlayer:GetMouse()

local function GetCamera()
    local cam = workspace.CurrentCamera
    if cam and cam:IsA("Camera") then return cam end
    return nil
end

local function SafeWorldToViewport(cam, pos)
    if not cam or not pcall(function() return cam:IsA("Camera") end) or not cam:IsA("Camera") then
        cam = workspace.CurrentCamera
    end
    if not cam then return nil, false end
    local ok, sp = pcall(function() return cam:WorldToViewportPoint(pos) end)
    if not ok then return nil, false end
    return sp, sp.Z > 0
end

local function GetMyPos()
    local ok,pos = pcall(function()
        local ignoreFolder = workspace:FindFirstChild("Const") and workspace:FindFirstChild("Const"):FindFirstChild("Ignore")
        local localChar = ignoreFolder and ignoreFolder:FindFirstChild("LocalCharacter")
        if localChar then
            local ref = localChar:FindFirstChild("Middle") or localChar:FindFirstChild("Top")
            if ref then return ref.Position end
        end
        return nil
    end)
    return (ok and pos) or nil
end

local S = {

    BigHeadsEnabled=false, HeadSize=3, HeadTransparency=0, TeamCheck=false,
    ExpandPart="Head", BlinkEnabled=false, _blinkState=0, _blinkTimer=0, BlinkSpeed=0.5,

    FovCircleVisible=false, FovCircleRadius=150, FovCircleFilled=false, FovShape="Circle",

    ArmChamsHL=false, ArmChamsColor=Color3.fromRGB(255, 255, 255), ArmChamsTransparency=0,
    FovCircleColor=Color3.fromRGB(255,255,255),
    FovCircleOutline=false,
    FovCircleOutlineColor=Color3.new(1,1,1),
    FovCircleThickness=2,

    ObjEspEnabled=false,
    ObjEspAllowed={},
    ObjEspFontSize=15,
    ObjEspFont=Drawing.Fonts.Monospace,
    ObjEspNameColor={Color3.new(1,1,1),1},
    ObjEspNameOutline=false,
    ObjEspNameOutlineColor=Color3.new(0,0,0),
    OreDistEnabled=false,
    OreCounterEnabled=false,

    EspEnabled=false,
    EspBox=false,
    EspDist=false, EspItem=false,
    VisCheckEnabled=false,
    EspMaxDist=5000,
    EspBoxColor=Color3.fromRGB(255,255,255),
    EspNameColor=Color3.fromRGB(255,255,255),
    EspDistColor=Color3.fromRGB(255,255,255),
    EspItemColor=Color3.fromRGB(255,255,255),

    OreEspEnabled=false, OreOpacity=0.5,
    CrateEspEnabled=false, BagEspEnabled=false,

    NitrateEspEnabled=false, NitrateEspColor=Color3.fromRGB(255,255,255),
    IronEspEnabled=false,    IronEspColor=Color3.fromRGB(255,215,0),
    StoneEspEnabled=false,   StoneEspColor=Color3.fromRGB(100,180,255),

    CrosshairEnabled=false, CrosshairRainbow=false,
    CrosshairColor=Color3.fromRGB(255,255,255), CrosshairThickness=1, CrosshairLength=8,
    CrosshairOpacity=1, CrosshairXOffset=0, CrosshairYOffset=0,
    CrosshairSpin=false, CrosshairSpinSpeed=2,

    HandEnabled=false, HandRainbow=false, HandColor=Color3.fromRGB(0,59,143),
    HandMaterial=Enum.Material.SmoothPlastic, HandOpacity=0,
    SleeveEnabled=false, SleeveRainbow=false, SleeveColor=Color3.fromRGB(163,162,165),
    SleeveMaterial=Enum.Material.Fabric, SleeveOpacity=0,

    FovEnabled=false, FovValue=80,
    RemoveClouds=false, RemoveLeaves=false, RemoveGrass=false, WaterOpt=false,
    FlatTextures=false,

    SkyboxEnabled=false, SkyboxChoice="SpongeBob Sky",

    ColorsEnabled=false, ColorBrightness=0, ColorContrast=0, ColorSaturation=0,
    ThemeColor=Color3.fromRGB(255, 182, 210),

    WatermarkEnabled=false,

    HeadSoundEnabled=false, BodySoundEnabled=false, WoodSoundEnabled=false,

    XrayEnabled=false,

    GrassColorEnabled=false, GrassColor=Color3.fromRGB(93,111,55),

    TracersEnabled=false, TracerColor=Color3.fromRGB(255,255,255), TracerOrigin="Bottom",
    TracerThickness=1, TracerTransparency=0.3,

    CompassEnabled=false,

    SessionTimerEnabled=false,

    AntiAfkEnabled=false,

    PlayerNotifEnabled=false,

    NightModeEnabled=false,

    CrosshairRainbowSpeed=1,
}

local _leavesConn = nil
local _grassConn  = nil

local _SoundService = game:GetService("SoundService")

local _tridentSounds = {
    Neverlose="rbxassetid://8726881116",   Gamesense="rbxassetid://4817809188",
    One="rbxassetid://7380502345",         Bell="rbxassetid://6534947240",
    Rust="rbxassetid://1255040462",        TF2="rbxassetid://2868331684",
    Slime="rbxassetid://6916371803",       ["Among Us"]="rbxassetid://5700183626",
    Minecraft="rbxassetid://4018616850",   ["CS:GO"]="rbxassetid://6937353691",
    Saber="rbxassetid://8415678813",       Baimware="rbxassetid://3124331820",
    Osu="rbxassetid://7149255551",         ["TF2 Critical"]="rbxassetid://296102734",
    Bat="rbxassetid://3333907347",         ["Call of Duty"]="rbxassetid://5952120301",
    Bubble="rbxassetid://6534947588",      Pick="rbxassetid://1347140027",
    Pop="rbxassetid://198598793",          Bruh="rbxassetid://4275842574",
    Bamboo="rbxassetid://3769434519",      Crowbar="rbxassetid://546410481",
    Weeb="rbxassetid://6442965016",        Beep="rbxassetid://8177256015",
    Bambi="rbxassetid://8437203821",       Stone="rbxassetid://3581383408",
    ["Old Fatality"]="rbxassetid://6607142036", Click="rbxassetid://8053704437",
    Ding="rbxassetid://7149516994",        Snow="rbxassetid://6455527632",
    Laser="rbxassetid://7837461331",       Mario="rbxassetid://2815207981",
    Steve="rbxassetid://4965083997",       Snowdrake="rbxassetid://7834724809",
}
local _tridentSoundList = {
    "Neverlose","Gamesense","One","Bell","Rust","TF2","Slime","Among Us","Minecraft",
    "CS:GO","Saber","Baimware","Osu","TF2 Critical","Bat","Call of Duty","Bubble",
    "Pick","Pop","Bruh","Bamboo","Crowbar","Weeb","Beep","Bambi","Stone",
    "Old Fatality","Click","Ding","Snow","Laser","Mario","Steve","Snowdrake",
}

local ChamStorage = CoreGui:FindFirstChild("TridentVisuals") or Instance.new("Folder")
ChamStorage.Name = "TridentVisuals"; ChamStorage.Parent = CoreGui

local OreConfigs = {
    ["Nitrate Ore"] = {FillColor=Color3.fromRGB(255,255,255), Part1Color=Color3.fromRGB(248,248,248), Part2Color=Color3.fromRGB(72,72,72)},
    ["Iron Ore"]    = {FillColor=Color3.fromRGB(255,215,0),   Part1Color=Color3.fromRGB(199,172,120), Part2Color=Color3.fromRGB(72,72,72)},
    Cobblestone     = {FillColor=Color3.fromRGB(100,100,100), Part1Color=Color3.fromRGB(72,72,72),    Part2Color=nil},
}

local activeOres={};local activeCrates={};local activeBags={}

local function IdentifyOre(model)
    if model.Name ~= "Model" then return nil end
    local children = model:GetChildren()
    for _, configName in pairs({"Nitrate Ore","Iron Ore","Cobblestone"}) do
        local config = OreConfigs[configName]
        local p1Match, p2Match = false, (configName == "Cobblestone")
        for _, child in pairs(children) do
            if child:IsA("MeshPart") or child:IsA("Part") then
                if child.Color == config.Part1Color then p1Match = true
                elseif config.Part2Color and child.Color == config.Part2Color then p2Match = true end
            end
        end
        if p1Match and p2Match then return config end
    end
    return nil
end

local function ApplyOreCham(model, config)
    local hl = model:FindFirstChild("OreHL")
    if not hl then
        hl = Instance.new("Highlight"); hl.Name = "OreHL"; hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = model
    end
    hl.Enabled = S.OreEspEnabled
    hl.FillColor = config.FillColor; hl.FillTransparency = 1 - S.OreOpacity
    hl.OutlineColor = Color3.fromRGB(255,255,255); hl.OutlineTransparency = 0
    activeOres[model] = hl
end

local function IsTargetCrate(model)
    if not model:IsA("Model") then return false end
    if model.Name == "InteriorContainer" then return false end
    if model:FindFirstChild("Container-WithDoor") then return false end
    if model:FindFirstChild("State") then return false end
    if model.Name:find("MO-fence") then return false end
    if LocalPlayer.Character and model:IsDescendantOf(LocalPlayer.Character) then return false end
    local ch = {}
    for _,c in pairs(model:GetChildren()) do ch[c.Name] = true end
    return (ch['Bottom'] and ch['Top']) or (ch['Body'] and ch['Wheel'])
        or (ch['box'] and ch['trash']) or (ch['Dispenser'] and ch['Machine'])
end

local function ApplyCrateCham(model)
    if not IsTargetCrate(model) then return end
    local id = model:GetDebugId()
    local hl = ChamStorage:FindFirstChild(id)
    if not hl then
        hl = Instance.new("Highlight"); hl.Name = id; hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = ChamStorage
    end
    hl.Enabled = S.CrateEspEnabled
    hl.FillColor = Color3.fromRGB(0,255,127); hl.FillTransparency = 0.5
    hl.OutlineColor = Color3.fromRGB(255,255,255); hl.OutlineTransparency = 0
    activeCrates[model] = hl
end

local function IsTargetBag(model)
    if not model:IsA("Model") then return false end
    if #model:GetChildren()~= 2 then return false end
    local p1 = model:FindFirstChild("Part")
    if p1 and p1:IsA("BasePart") then
        local s = p1.Size
        if s.Y < 3 and s.X < 3 and s.Z < 3 then return true end
    end
    return false
end

local bagEspDrawings = {}

local function ApplyBagCham(model)
    if not IsTargetBag(model) then return end
    task.defer(function()
        if not model:IsDescendantOf(workspace) then return end
        if bagEspDrawings[model] then return end
        local part = model:FindFirstChild("Part")
        if not part then return end
        local nameD = Drawing.new("Text")
        nameD.Center       = true
        nameD.Visible      = false
        nameD.Font         = Drawing.Fonts.Monospace
        nameD.Size         = 15
        nameD.Color        = Color3.fromRGB(0, 200, 80)
        nameD.Outline      = true
        nameD.OutlineColor = Color3.new(0, 0, 0)
        nameD.Transparency = 1
        bagEspDrawings[model] = { name=nameD, part=part }
        model.AncestryChanged:Connect(function(_, parent)
            if not parent then
                pcall(function() nameD:Remove() end)
                bagEspDrawings[model] = nil
                activeBags[model] = nil
            end
        end)

        activeBags[model] = true
    end)
end

local entityFingerprints = {}
pcall(function()
    local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
    local entities = shared and shared:FindFirstChild("entities")
    if entities then
        for _, v in ipairs(entities:GetChildren()) do
            local model = v:FindFirstChild("Model")
            if model and model.PrimaryPart then
                entityFingerprints[v.Name] = {
                    CollisionGroup = model.PrimaryPart.CollisionGroup,
                    Material = model.PrimaryPart.Material,
                    Color = model.PrimaryPart.Color
                }
            end
        end
    end
    -- also index place-down items so structures get identified
    local placedowns = shared and shared:FindFirstChild("items") and shared.items:FindFirstChild("place downs")
    if placedowns then
        for _, item in ipairs(placedowns:GetChildren()) do
            -- item.Name is the display name e.g. "Advanced Workbench"
            local img = item:FindFirstChild("Image")
            if img then
                for _, model in ipairs(img:GetChildren()) do
                    if model:IsA("Model") and model.PrimaryPart then
                        if not entityFingerprints[item.Name] then
                            entityFingerprints[item.Name] = {
                                CollisionGroup = model.PrimaryPart.CollisionGroup,
                                Material       = model.PrimaryPart.Material,
                                Color          = model.PrimaryPart.Color
                            }
                        end
                    end
                end
            end
        end
    end
end)

local function identify_world_object(model)
    if model.ClassName ~= "Model" then return false, false end

    local meshpart = model:FindFirstChildOfClass("MeshPart")
    if meshpart and meshpart.MeshId == "rbxassetid://12939036056" then
        if #model:GetChildren()== 1 then
            return "Stone", model:GetChildren()[1]
        else
            for _, part in ipairs(model:GetChildren()) do
                if part:IsA("BasePart") then
                    if part.Color == Color3.fromRGB(248,248,248) then return "Nitrate", part
                    elseif part.Color == Color3.fromRGB(199,172,120) then return "Iron", part end
                end
            end
        end
    end
    if not model.PrimaryPart then return false, false end
    local primpart = model.PrimaryPart
    for name, entity in pairs(entityFingerprints) do
        if entity.Color == primpart.Color and entity.Material == primpart.Material
            and entity.CollisionGroup == primpart.CollisionGroup then
            return name, primpart
        end
    end
    return false, false
end

local objEspDrawings = {}

local oreCounterDrawings = {
    bg       = Drawing.new("Square"),
    nitrate  = Drawing.new("Text"),
    iron     = Drawing.new("Text"),
    stone    = Drawing.new("Text"),
    total    = Drawing.new("Text"),
}
do
    local bg = oreCounterDrawings.bg
    bg.Filled = true; bg.Color = Color3.new(0,0,0)
    bg.Transparency = 0.5; bg.Visible = false; bg.ZIndex = 1

    local function initCounterText(d, col)
        d.Font = Drawing.Fonts.Monospace
        d.Size = 10; d.Color = col
        d.Outline = true; d.OutlineColor = Color3.new(0,0,0)
        d.Transparency = 1; d.Visible = false; d.ZIndex = 2
    end
    initCounterText(oreCounterDrawings.nitrate, Color3.fromRGB(255,255,255))
    initCounterText(oreCounterDrawings.iron,    Color3.fromRGB(255,215,0))
    initCounterText(oreCounterDrawings.stone,   Color3.fromRGB(100,180,255))
    initCounterText(oreCounterDrawings.total,   Color3.fromRGB(200,200,200))
end

local function obj_esp_create(model)
    local espname, mainpart = identify_world_object(model)
    if not (espname and mainpart) then return end

    local nameD  = Drawing.new("Text")
    local distD  = Drawing.new("Text")

    nameD.Center = true; nameD.Visible = false; nameD.Text = espname
    distD.Center = true; distD.Visible = false

    objEspDrawings[model] = {
        name     = nameD,
        dist     = distD,
        mainpart = mainpart,
        espname  = espname,
    }
end

local function obj_esp_destroy(model)
    local obj = objEspDrawings[model]
    if not obj then return end
    obj.name:Remove()
    obj.dist:Remove()
    objEspDrawings[model] = nil
end

task.spawn(function()
  while true do
    task.wait(0.1)
    if not S.OreCounterEnabled then
        oreCounterDrawings.bg.Visible      = false
        oreCounterDrawings.nitrate.Visible = false
        oreCounterDrawings.iron.Visible    = false
        oreCounterDrawings.stone.Visible   = false
        oreCounterDrawings.total.Visible   = false
        return
    end

    local counts = {["Nitrate Ore"]=0, ["Iron Ore"]=0, Cobblestone=0}
    for model, hl in pairs(activeOres) do
        if model and model.Parent and hl and hl.Enabled then

            local fc = hl.FillColor
            if fc == Color3.fromRGB(255,255,255) then counts["Nitrate Ore"] = counts["Nitrate Ore"]+1
            elseif fc == Color3.fromRGB(255,215,0) then counts["Iron Ore"] = counts["Iron Ore"]+1
            elseif fc == Color3.fromRGB(100,100,100) then counts.Cobblestone = counts.Cobblestone+1
            end
        end
    end

    local cam = GetCamera()
    local vsize = cam and cam.ViewportSize or Vector2.new(1920,1080)
    local x = vsize.X - 160
    local y = 10
    local lineH = 18

    oreCounterDrawings.nitrate.Text = ("Nitrate:  %d"):format(counts["Nitrate Ore"])
    oreCounterDrawings.iron.Text    = ("Iron:     %d"):format(counts["Iron Ore"])
    oreCounterDrawings.stone.Text   = ("Stone:    %d"):format(counts.Cobblestone)
    oreCounterDrawings.total.Text   = ("Total:    %d"):format(counts["Nitrate Ore"]+counts["Iron Ore"]+counts.Cobblestone)

    oreCounterDrawings.nitrate.Position = Vector2.new(x, y)
    oreCounterDrawings.iron.Position    = Vector2.new(x, y + lineH)
    oreCounterDrawings.stone.Position   = Vector2.new(x, y + lineH*2)
    oreCounterDrawings.total.Position   = Vector2.new(x, y + lineH*3 + 4)

    oreCounterDrawings.bg.Position = Vector2.new(x - 8, y - 4)
    oreCounterDrawings.bg.Size     = Vector2.new(150, lineH*4 + 14)

    oreCounterDrawings.bg.Visible      = true
    oreCounterDrawings.nitrate.Visible = true
    oreCounterDrawings.iron.Visible    = true
    oreCounterDrawings.stone.Visible   = true
    oreCounterDrawings.total.Visible   = true
  end
end)

local function CheckAndTagModel(model)
    if not model:IsA("Model") then return end
    ApplyCrateCham(model)
    ApplyBagCham(model)
    task.delay(0.5, function()
        if not model or not model.Parent then return end
        local ore = IdentifyOre(model)
        if ore then ApplyOreCham(model, ore) end
    end)
    obj_esp_create(model)
end

local _charCache = {}; local _charCacheTime = {}

local function GetIgnoreFolder()
    local c = workspace:FindFirstChild("Const")
    return c and c:FindFirstChild("Ignore")
end

local function GetTridentChar(plr)
    local now = tick()
    if _charCache[plr] and _charCacheTime[plr] and (now-_charCacheTime[plr])<0.5 then
        local cached = _charCache[plr]
        if cached and cached.Parent then return cached end
    end
    local found = nil
    local ignoreFolder = GetIgnoreFolder()
    if ignoreFolder then
        local uid=tostring(plr.UserId); local dname=plr.DisplayName; local uname=plr.Name
        for _, child in ipairs(ignoreFolder:GetChildren()) do
            if child:IsA("Model") and child ~= ignoreFolder:FindFirstChild("LocalCharacter") then
                if child.Name==dname or child.Name==uname or child.Name==uid then
                    if child:FindFirstChildOfClass("Humanoid") or child:FindFirstChild("HumanoidRootPart") or child:FindFirstChild("Middle") then
                        found=child; break
                    end
                end
            end
        end
        if not found then
            for _, child in ipairs(ignoreFolder:GetChildren()) do
                if child:IsA("Model") then
                    local uidVal=child:FindFirstChild("UserId") or child:FindFirstChild("PlayerID") or child:FindFirstChild("ID")
                    if uidVal and tostring(uidVal.Value)==uid then found=child; break end
                end
            end
        end
    end
    if not found then local c=plr.Character; if c and c.Parent then found=c end end
    if not found then
        local c=workspace:FindFirstChild(plr.Name) or workspace:FindFirstChild(plr.DisplayName)
        if c and c:IsA("Model") then found=c end
    end
    _charCache[plr]=found; _charCacheTime[plr]=now
    return found
end

local _tridentItems = {

    "Blunderbuss","Bow","Crossbow","Pipe Pistol","C9","Gauss Rifle",
    "Handmade Assault Rifle","Pipe SMG","Pump Shotgun","RPG-22","SCAR",
    "UZI SMG","M4A1","Energy Rifle","Flintlock","Musket","Revolver",

    "Hammer","Pickaxe","Axe","Hatchet","Machete","Knife","Bat","Crowbar",
    "Wrench","Spear","Sword","Club","Bone Club","Stone Axe","Metal Pipe",

    "Fishing Rod","Flashlight","Torch","Lantern","Rope","Bandage",
    "Med Kit","Food","Water","Can","Bottle","Lighter","Matches",
    "Light Stick","Flare","Smoke Grenade","Grenade","Molotov",
    "Building Hammer","Repair Hammer","Upgrade Hammer",

    "Stone","Rock","Stick","Branch","Plank","Metal","Scrap",
}
local _itemLookup = {}
for _, v in ipairs(_tridentItems) do _itemLookup[v:lower()] = v end

local function _getWeapon(model)
    if not model then return "None" end

    local ok1, res1 = pcall(function()
        local entry = _getEntry(model)
        if not entry then return nil end
        if entry.equippedItem and entry.equippedItem.id then
            local id = tostring(entry.equippedItem.id)
            if id ~= "" and id ~= "nil" then return id end
        end
        if entry.handModel and entry.handModel.Name then
            local n = entry.handModel.Name
            if n ~= "" and n ~= "Handle" and n ~= "HandModel" then return n end
        end
        return nil
    end)
    if ok1 and res1 then return res1 end

    local tool = model:FindFirstChildOfClass("Tool")
    if tool then return tool.Name end

    return "None"
end

local function IsVisible(part)
    local cam=GetCamera(); if not cam or not part then return false end
    local origin=cam.CFrame.Position; local dir=part.Position-origin
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude
    local myChar=LocalPlayer.Character
    local ignoreFolder=GetIgnoreFolder()
    local myTridentChar=ignoreFolder and ignoreFolder:FindFirstChild("LocalCharacter")
    local excludes={}
    if myChar then excludes[#excludes+1]=myChar end
    if myTridentChar then excludes[#excludes+1]=myTridentChar end
    rp.FilterDescendantsInstances=excludes
    local result=workspace:Raycast(origin,dir,rp)
    if not result then return true end
    return result.Instance and (result.Instance:IsDescendantOf(part.Parent) or result.Instance==part)
end

local function IsOnTeam(plr)
    if not S.TeamCheck then return false end
    return plr.Team and plr.Team==LocalPlayer.Team
end

local _Skyboxes = {
    ["Purple Nebula"]    = {Bk="rbxassetid://159454299",Dn="rbxassetid://159454296",Ft="rbxassetid://159454293",Lf="rbxassetid://159454286",Rt="rbxassetid://159454300",Up="rbxassetid://159454288"},
    ["Minecraft"]        = {Bk="rbxassetid://1876545003",Dn="rbxassetid://1876544331",Ft="rbxassetid://1876542941",Lf="rbxassetid://1876543392",Rt="rbxassetid://1876543764",Up="rbxassetid://1876544642"},
    ["Night Sky"]        = {Bk="rbxassetid://12064107",Dn="rbxassetid://12064152",Ft="rbxassetid://12064121",Lf="rbxassetid://12063984",Rt="rbxassetid://12064115",Up="rbxassetid://12064131"},
    ["SpongeBob Sky"]    = {Bk="rbxassetid://10287764626",Dn="rbxassetid://10287766382",Ft="rbxassetid://10287764626",Lf="rbxassetid://10287763421",Rt="rbxassetid://10287764626",Up="rbxassetid://10287767597"},
    ["Purple Sky"]       = {Bk="rbxassetid://17103618635",Dn="rbxassetid://17103622190",Ft="rbxassetid://17103624898",Lf="rbxassetid://17103628153",Rt="rbxassetid://17103636666",Up="rbxassetid://17103639457"},
    ["Pink Sky"]         = {Bk="rbxassetid://271042516",Dn="rbxassetid://271077243",Ft="rbxassetid://271042556",Lf="rbxassetid://271042310",Rt="rbxassetid://271042467",Up="rbxassetid://271077958"},
    ["Red Sky"]          = {Bk="rbxassetid://90546017435179",Dn="rbxassetid://90546017435179",Ft="rbxassetid://90546017435179",Lf="rbxassetid://90546017435179",Rt="rbxassetid://90546017435179",Up="rbxassetid://90546017435179"},
    ["Fire Sky"]         = {Bk="rbxassetid://1012887",Dn="rbxassetid://1012887",Ft="rbxassetid://1012887",Lf="rbxassetid://1012887",Rt="rbxassetid://1012887",Up="rbxassetid://1012887"},
    ["Galaxy Sky"]       = {Bk="rbxassetid://159454293",Dn="rbxassetid://159454293",Ft="rbxassetid://159454293",Lf="rbxassetid://159454293",Rt="rbxassetid://159454293",Up="rbxassetid://159454293"},
    ["Space Sky"]        = {Bk="rbxassetid://11336720418",Dn="rbxassetid://11336720418",Ft="rbxassetid://11336720418",Lf="rbxassetid://11336720418",Rt="rbxassetid://11336720418",Up="rbxassetid://11336720418"},
    ["Moon Night Sky"]   = {Bk="rbxassetid://15536116141",Dn="rbxassetid://15536116141",Ft="rbxassetid://15536116141",Lf="rbxassetid://15536116141",Rt="rbxassetid://15536116141",Up="rbxassetid://15536116141"},
    ["Forest Sky"]       = {Bk="rbxassetid://237593922",Dn="rbxassetid://237593922",Ft="rbxassetid://237593922",Lf="rbxassetid://237593922",Rt="rbxassetid://237593922",Up="rbxassetid://237593922"},
    ["Tornado Sky"]      = {Bk="rbxassetid://149679690",Dn="rbxassetid://149679690",Ft="rbxassetid://149679690",Lf="rbxassetid://149679690",Rt="rbxassetid://149679690",Up="rbxassetid://149679690"},
    ["Purple Space Sky"] = {Bk="rbxassetid://14543257810",Dn="rbxassetid://14543257810",Ft="rbxassetid://14543257810",Lf="rbxassetid://14543257810",Rt="rbxassetid://14543257810",Up="rbxassetid://14543257810"},
    ["Night Sky 2"]      = {Bk="rbxassetid://6285722964",Dn="rbxassetid://6285722964",Ft="rbxassetid://6285722964",Lf="rbxassetid://6285722964",Rt="rbxassetid://6285722964",Up="rbxassetid://6285722964"},
    ["Space Sky 2"]      = {Bk="rbxassetid://16262360469",Dn="rbxassetid://16262360469",Ft="rbxassetid://16262360469",Lf="rbxassetid://16262360469",Rt="rbxassetid://16262360469",Up="rbxassetid://16262360469"},
    ["Purple Night Sky"] = {Bk="rbxassetid://5103949679",Dn="rbxassetid://5103949679",Ft="rbxassetid://5103949679",Lf="rbxassetid://5103949679",Rt="rbxassetid://5103949679",Up="rbxassetid://5103949679"},
    ["Black Mesa Sky"]   = {Bk="rbxassetid://9756659705",Dn="rbxassetid://9756659705",Ft="rbxassetid://9756659705",Lf="rbxassetid://9756659705",Rt="rbxassetid://9756659705",Up="rbxassetid://9756659705"},
    ["Nebula Sky"]       = {Bk="rbxassetid://107665368823185",Dn="rbxassetid://107665368823185",Ft="rbxassetid://107665368823185",Lf="rbxassetid://107665368823185",Rt="rbxassetid://107665368823185",Up="rbxassetid://107665368823185"},
    ["Full Night Sky"]   = {Bk="rbxassetid://1014344",Dn="rbxassetid://1014344",Ft="rbxassetid://1014344",Lf="rbxassetid://1014344",Rt="rbxassetid://1014344",Up="rbxassetid://1014344"},
    ["Black Hole Sky"]   = {Bk="rbxassetid://10042548945",Dn="rbxassetid://10042548945",Ft="rbxassetid://10042548945",Lf="rbxassetid://10042548945",Rt="rbxassetid://10042548945",Up="rbxassetid://10042548945"},
    ["Winter Sky"]       = {Bk="rbxassetid://7307282434",Dn="rbxassetid://7307282434",Ft="rbxassetid://7307282434",Lf="rbxassetid://7307282434",Rt="rbxassetid://7307282434",Up="rbxassetid://7307282434"},
}
local _origSkyData = {}
local function _updateSkybox()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then sky = Instance.new("Sky"); sky.Parent = Lighting end
    if S.SkyboxEnabled then
        if not _origSkyData.Bk then
            _origSkyData = {Bk=sky.SkyboxBk,Dn=sky.SkyboxDn,Ft=sky.SkyboxFt,Lf=sky.SkyboxLf,Rt=sky.SkyboxRt,Up=sky.SkyboxUp}
        end
        local sel = _Skyboxes[S.SkyboxChoice]
        if sel then
            sky.SkyboxBk=sel.Bk; sky.SkyboxDn=sel.Dn; sky.SkyboxFt=sel.Ft
            sky.SkyboxLf=sel.Lf; sky.SkyboxRt=sel.Rt; sky.SkyboxUp=sel.Up
        end
    elseif _origSkyData.Bk then
        sky.SkyboxBk=_origSkyData.Bk; sky.SkyboxDn=_origSkyData.Dn; sky.SkyboxFt=_origSkyData.Ft
        sky.SkyboxLf=_origSkyData.Lf; sky.SkyboxRt=_origSkyData.Rt; sky.SkyboxUp=_origSkyData.Up
    end
end

local function _updateColors()
    local cc = Lighting:FindFirstChildWhichIsA("ColorCorrectionEffect")
    if not cc then cc = Instance.new("ColorCorrectionEffect"); cc.Name="TH_Colors"; cc.Parent=Lighting end
    cc.Enabled    = S.ColorsEnabled
    cc.Brightness = S.ColorBrightness
    cc.Contrast   = S.ColorContrast
    cc.Saturation = S.ColorSaturation
end

local _chGui = nil
local _chBars = {}
local _chAngle = 0
local _chConn = nil

local function SetCrosshair(enabled)
    if _chConn then _chConn:Disconnect(); _chConn = nil end
    if _chGui then _chGui:Destroy(); _chGui = nil end
    _chBars = {}; _chAngle = 0
    if not enabled then return end

    _chGui = Instance.new("ScreenGui")
    _chGui.Name = "TH_Crosshair"
    _chGui.ResetOnSpawn = false
    _chGui.IgnoreGuiInset = true
    _chGui.DisplayOrder = 999
    pcall(function() _chGui.Parent = CoreGui end)
    if not _chGui.Parent then _chGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local container = Instance.new("Frame", _chGui)
    container.Size = UDim2.new(1, 0, 1, 0)
    container.Position = UDim2.new(0, 0, 0, 0)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0

    local arms = {
        {w=false, sign=-1},
        {w=false, sign=1},
        {w=true,  sign=-1},
        {w=true,  sign=1},
    }
    for _, arm in ipairs(arms) do
        local f = Instance.new("Frame", container)
        f.BackgroundColor3 = S.CrosshairColor or Color3.new(1,1,1)
        f.BorderSizePixel = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        table.insert(_chBars, {frame=f, wide=arm.w, sign=arm.sign})
    end

    local function updateBars()
        local col = S.CrosshairColor or Color3.new(1,1,1)
        local thick = S.CrosshairThickness or 2
        local len   = S.CrosshairLength or 8
        local gap   = (S.CrosshairXOffset or 0) + 4
        for _, bar in ipairs(_chBars) do
            local f = bar.frame
            f.BackgroundColor3 = col
            if bar.wide then
                f.Size = UDim2.new(0, len, 0, thick)
                f.Position = UDim2.new(0.5, bar.sign * (gap + len/2), 0.5, 0)
            else
                f.Size = UDim2.new(0, thick, 0, len)
                f.Position = UDim2.new(0.5, 0, 0.5, bar.sign * (gap + len/2))
            end
        end
    end

    updateBars()

    local _chRSThrottle = 0
    local _chLastColor, _chLastThick, _chLastLen, _chLastGap = nil, nil, nil, nil
    _chConn = RunService.RenderStepped:Connect(function(dt)
        if not S.CrosshairEnabled then return end
        _chRSThrottle = _chRSThrottle + dt

        local spinning = S.CrosshairSpin
        if not spinning and _chRSThrottle < 0.033 then return end
        _chRSThrottle = 0
        local col   = S.CrosshairColor or Color3.new(1,1,1)
        local thick = S.CrosshairThickness or 2
        local len   = S.CrosshairLength or 8
        local gap   = (S.CrosshairXOffset or 0) + 4

        if col ~= _chLastColor or thick ~= _chLastThick or len ~= _chLastLen or gap ~= _chLastGap then
            _chLastColor = col; _chLastThick = thick; _chLastLen = len; _chLastGap = gap
            updateBars()
        end
        if spinning then
            _chAngle = (_chAngle + (S.CrosshairSpinSpeed or 2) * dt * 60) % 360
        else
            _chAngle = 0
        end
        container.Rotation = _chAngle
    end)
end

do local old=CoreGui:FindFirstChild("TH_WM"); if old then old:Destroy() end end
local WMGui=Instance.new("ScreenGui"); WMGui.Name="TH_WM"; WMGui.Parent=CoreGui
WMGui.IgnoreGuiInset=true; WMGui.ResetOnSpawn=false; WMGui.DisplayOrder=24

local _uiAccentColor = Color3.fromRGB(255, 0, 85)

local WMFrame = Instance.new("Frame", WMGui)
WMFrame.Name = "Watermark"
WMFrame.Size = UDim2.new(0, 230, 0, 20)
WMFrame.Position = UDim2.new(0, 10, 0, 10)
WMFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
WMFrame.BorderSizePixel = 0
WMFrame.Active = true
Instance.new("UICorner", WMFrame).CornerRadius = UDim.new(0, 0)
local _wmStroke = Instance.new("UIStroke", WMFrame)
_wmStroke.Color = Color3.fromRGB(40, 40, 55); _wmStroke.Thickness = 1

local WMAccent = Instance.new("Frame", WMFrame)
WMAccent.Size = UDim2.new(1, 0, 0, 2)
WMAccent.Position = UDim2.new(0, 0, 0, 0)
WMAccent.BackgroundColor3 = _uiAccentColor
WMAccent.BorderSizePixel = 0
Instance.new("UICorner", WMAccent).CornerRadius = UDim.new(0, 0)


local WMLbl = Instance.new("TextLabel", WMFrame)
WMLbl.Size = UDim2.new(1, -12, 1, -2)
WMLbl.Position = UDim2.new(0, 6, 0, 2)
WMLbl.BackgroundTransparency = 1
WMLbl.BorderSizePixel = 0
WMLbl.Text = "buter.cel"
WMLbl.TextColor3 = Color3.fromRGB(220, 220, 235)
WMLbl.TextStrokeColor3 = Color3.new(0,0,0)
WMLbl.TextStrokeTransparency = 0.6
WMLbl.FontFace = _buterFont
WMLbl.TextSize = 11
WMLbl.TextXAlignment = Enum.TextXAlignment.Left
WMLbl.Visible = true

local _wmDragging, _wmDragStart, _wmStartPos = false, nil, nil
WMFrame.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        _wmDragging = true; _wmDragStart = inp.Position; _wmStartPos = WMFrame.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then _wmDragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if _wmDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - _wmDragStart
        WMFrame.Position = UDim2.new(_wmStartPos.X.Scale, _wmStartPos.X.Offset+d.X, _wmStartPos.Y.Scale, _wmStartPos.Y.Offset+d.Y)
    end
end)

local _handHue=0; local _sleeveHue=0
local _wmFps,_wmFpsTimer,_wmFpsCount=60,tick(),0

local _saSnapTarget         = nil
local _bigSquareEnabled     = false
local _applyBigSquare       = function() end
local _removePlate          = function() end

local Camera = workspace.CurrentCamera
local HitMarker = { color = Color3.fromRGB(255, 255, 255), size = 6 }
local _hmEnabled = false

local function Hitcreate(position)
    if not _hmEnabled then return end
    if typeof(position) ~= "Vector3" then return end
    local distance = (Camera.CFrame.Position - position).Magnitude
    local finalSize = HitMarker.size * math.clamp(distance / 40, 0.8, 3.5)

    local part = Instance.new("Part")
    part.Name = "..Hitmark"
    part.Size = Vector3.new(1, 1, 1)
    part.Transparency = 1
    part.CanCollide = false
    part.Anchored = true
    part.Position = position
    part.Parent = workspace

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = part
    billboard.Size = UDim2.new(finalSize, 0, finalSize, 0)
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.Parent = part

    local imageLabel = Instance.new("ImageLabel")
    imageLabel.Size = UDim2.new(1, 0, 1, 0)
    imageLabel.BackgroundTransparency = 1
    imageLabel.Image = "rbxassetid://113750946560821"
    imageLabel.ImageColor3 = HitMarker.color
    imageLabel.Parent = billboard

    task.delay(2, function() if part then part:Destroy() end end)
end

local function _spawnHitmarker(isHead, worldPos)
    if not _hmEnabled then return end
    if typeof(worldPos) ~= "Vector3" then return end
    Hitcreate(worldPos)
end

local const = workspace:FindFirstChild("Const")
if const and const:FindFirstChild("Ignore") then
    const.Ignore.ChildRemoved:Connect(function(obj)
        if obj.Name == "Arrow" or obj.Name == "Bullet" or obj.Name == "BlueBullet" then
            task.wait(0.05)
            if _hmEnabled and (workspace:FindFirstChild("PlayerHitHeadshot", true) or workspace:FindFirstChild("PlayerHit2", true)) then
                Hitcreate(obj.Position)
            end
        end
    end)
end

local validCharacters = {}
local originalHeadSizes = {}
local originalTorsoSizes = {}
local hitboxEnabled = false
local hitboxConn
local hitboxHeadSizeX = 3
local hitboxHeadSizeY = 3
local headShapeBlocky = false
local hitboxHeadTransparency = 0
local blockyOverlays = {}

local function isCharacterModel(m)
    if not (typeof(m) == "Instance" and m:IsA("Model")) then return false end

    if not m:FindFirstChild("Head") then return false end
    return m:FindFirstChild("Middle") ~= nil
        or m:FindFirstChild("LowerTorso") ~= nil
        or m:FindFirstChild("UpperTorso") ~= nil
end

local function addToVC(obj)
    if isCharacterModel(obj) then

        local ign = GetIgnoreFolder()
        local myChar = ign and ign:FindFirstChild("LocalCharacter")
        if obj == myChar or obj == LocalPlayer.Character then return end
        validCharacters[obj] = true
        local head = obj:FindFirstChild("Head")
        if head and head:IsA("BasePart") and not originalHeadSizes[head] then
            originalHeadSizes[head] = head.Size
        end
        obj.ChildAdded:Connect(function(c)
            task.defer(function()
                pcall(function()
                    if c.Name == "Head" and c:IsA("BasePart") then
                        if not originalHeadSizes[c] then
                            originalHeadSizes[c] = c.Size
                        end
                    end
                end)
            end)
        end)

        if _ghostEnabled then
            task.defer(function() _applyGhost(obj) end)
        end
        if _bigSquareEnabled then
            task.defer(function() _applyBigSquare(obj) end)
        end
    end
end

local _removeGhost

local function removeFromVC(obj)
    if validCharacters[obj] then
        validCharacters[obj] = nil
        if _removeGhost then pcall(_removeGhost, obj) end
        pcall(_removePlate, obj)
    end
end

for _, v in ipairs(workspace:GetChildren()) do addToVC(v) end
workspace.ChildAdded:Connect(function(obj) task.defer(function() pcall(addToVC, obj) end) end)
workspace.ChildRemoved:Connect(function(obj) task.defer(function() pcall(removeFromVC, obj) end) end)

task.spawn(function()
    local ign = nil

    while not ign do
        task.wait(0.5)
        ign = GetIgnoreFolder()
    end
    for _, v in ipairs(ign:GetChildren()) do addToVC(v) end
    ign.ChildAdded:Connect(function(obj) task.defer(function() pcall(addToVC, obj) end) end)
    ign.ChildRemoved:Connect(function(obj) task.defer(function() pcall(removeFromVC, obj) end) end)
end)

local function removeBlockyOverlay(head)
    if blockyOverlays[head] then
        pcall(function() blockyOverlays[head]:Destroy() end)
        blockyOverlays[head] = nil
        pcall(function() head.LocalTransparencyModifier = 0 end)
    end
end

local _blockyApplied = {}

local function applyBlockyToHead(head, size)
    if _blockyApplied[head] then return end
    _blockyApplied[head] = true
    pcall(function()

        local mesh = head:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            mesh.MeshType = Enum.MeshType.Brick
            mesh.MeshId   = ""
            mesh.Scale    = Vector3.new(1, 1, 1)
            return
        end

        local sm = Instance.new("SpecialMesh")
        sm.MeshType = Enum.MeshType.Brick
        sm.MeshId   = ""
        sm.Scale    = Vector3.new(1, 1, 1)
        sm.Parent   = head
        blockyOverlays[head] = sm
    end)
end

local function removeBlockyFromHead(head)
    _blockyApplied[head] = nil
    pcall(function()

        local mesh = head:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            if blockyOverlays[head] == mesh then

                mesh:Destroy()
                blockyOverlays[head] = nil
            else
                mesh.MeshType = Enum.MeshType.Sphere
                mesh.MeshId   = ""
                mesh.Scale    = Vector3.new(1, 1, 1)
            end
        end
    end)
end

local function _setHeadSize(head, size)

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(head, "Size", size)
        end
    end)
end

local _headConns   = {}

local _modelProxies = {}

local function applyHitboxOnce()
    local newSize
    if headShapeBlocky then
        local s = hitboxHeadSizeX
        newSize = Vector3.new(s, s, s)
    else
        newSize = Vector3.new(hitboxHeadSizeX, hitboxHeadSizeY, hitboxHeadSizeX)
    end
    for model, _ in pairs(validCharacters) do
        local head = model and model:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            if not originalHeadSizes[head] then
                originalHeadSizes[head] = head.Size
            end

            _setHeadSize(head, newSize)

            if headShapeBlocky then
                applyBlockyToHead(head, newSize)
            else
                removeBlockyFromHead(head)
            end
        end
    end
end

local function restoreHitbox()
    for head, orig in pairs(originalHeadSizes) do
        if head and head.Parent then
            if _headConns[head] then
                pcall(function() _headConns[head]:Disconnect() end)
                _headConns[head] = nil
            end
            pcall(function()
                if sethiddenproperty then
                    sethiddenproperty(head, "Size", orig)
                end
            end)
            removeBlockyFromHead(head)
        end
    end
    _modelProxies = {}
    _headConns    = {}
end

local _teSize      = Vector3.new(5000, 5000, 5000)
local _teTransp    = 0.5
local _teNeeded    = false
local _teForceHit  = false
local _teDmgBypass = false

local function applyTorsoOnce()
    local ign    = GetIgnoreFolder()
    local myChar = ign and ign:FindFirstChild("LocalCharacter")
    for model, _ in pairs(validCharacters) do
        if model == myChar or model == LocalPlayer.Character then continue end
        if _isSleeper(model) then continue end
        if _teBotCheck and not ESP_IsPlayer(model) then continue end
        if _teTeamCheck and ESP_IsTeam(model) then continue end
        local torso = model:FindFirstChild("Torso")
        if torso and torso:IsA("BasePart") then
            if not originalTorsoSizes[torso] then
                originalTorsoSizes[torso] = torso.Size
            end
            local _teSXZ = (type(_teSizeXZ)=="number" and _teSizeXZ) or _teSize.X
            local _teSY  = (type(_teSizeY) =="number" and _teSizeY)  or _teSize.Y
            torso.Size        = Vector3.new(_teSXZ, _teSY, _teSXZ)
            torso.CanCollide  = false
            torso.Transparency = _teTransp
            if type(_teColor) == "userdata" then pcall(function() torso.Color = _teColor end) end
        end
    end
end

local function restoreTorso()
    for torso, orig in pairs(originalTorsoSizes) do
        if torso and torso.Parent then
            pcall(function() torso.Size = orig end)
            pcall(function() torso.Transparency = 0 end)
        end
    end
    originalTorsoSizes = {}
end

local function setHitboxEnabled(value)
    hitboxEnabled = value
    if hitboxConn then hitboxConn:Disconnect(); hitboxConn = nil end
    if value then
        applyHitboxOnce()
        local _hitboxThrottle = 0
        hitboxConn = RunService.Heartbeat:Connect(function(dt)
            _hitboxThrottle = _hitboxThrottle + dt
            if _hitboxThrottle < 0.05 then return end
            _hitboxThrottle = 0
            applyHitboxOnce()
        end)
    else
        restoreHitbox()
    end
end

local _ghostHitboxes = {}
local _ghostEnabled  = false
local _ghostSize     = 13
local _ghostTransp   = 1

_removeGhost = function(model)
    local g = _ghostHitboxes[model]
    if not g then return end
    pcall(function() g.weld:Destroy() end)
    pcall(function() g.part:Destroy() end)
    _ghostHitboxes[model] = nil
end

local function _applyGhost(model)
    if not _ghostEnabled then return end
    local head = model and model:FindFirstChild("Head")
    if not head or not head:IsA("BasePart") then return end
    local existing = _ghostHitboxes[model]
    if existing and existing.part and existing.part.Parent then
        existing.part.Size        = Vector3.new(_ghostSize, _ghostSize, _ghostSize)
        existing.part.Transparency = _ghostTransp
        return
    end
    local ghost = Instance.new("Part")
    ghost.Name         = "GhostHB"
    ghost.Size         = Vector3.new(_ghostSize, _ghostSize, _ghostSize)
    ghost.Transparency = _ghostTransp
    ghost.CanCollide   = false
    ghost.CanQuery     = false
    ghost.CastShadow   = false
    ghost.Anchored     = false
    ghost.Massless     = true
    ghost.Material     = Enum.Material.ForceField
    ghost.Color        = Color3.fromRGB(255, 0, 0)
    ghost.CFrame       = head.CFrame
    ghost.Parent       = workspace
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = ghost; weld.Part1 = head; weld.Parent = ghost
    _ghostHitboxes[model] = {part = ghost, weld = weld}
    model.AncestryChanged:Connect(function(_, parent)
        if not parent then _removeGhost(model) end
    end)
end

local function _applyAllGhosts()
    for model in pairs(validCharacters) do _applyGhost(model) end
end

local function _removeAllGhosts()
    for model in pairs(_ghostHitboxes) do _removeGhost(model) end
end

local _mainHBThrottle = 0
RunService.Heartbeat:Connect(function(dt)

    _wmFpsCount=_wmFpsCount+1
    if _wmFpsTimer+1<=tick() then
        _wmFpsTimer=tick(); _wmFps=_wmFpsCount; _wmFpsCount=0
        local uname = "guest"
        pcall(function() uname = game:GetService("Players").LocalPlayer.Name end)
        WMLbl.Text = "buter.cel  |  " .. uname .. "  |  " .. _wmFps .. " fps"

        WMFrame.Size = UDim2.new(0, WMLbl.TextBounds.X + 16, 0, 20)
    end

    _mainHBThrottle = _mainHBThrottle + dt
    if _mainHBThrottle >= 0.05 then
        _mainHBThrottle = 0

        local oreOn = S.OreEspEnabled
        local crateOn = S.CrateEspEnabled
        for model,hl in pairs(activeOres) do
            if hl and model.Parent and hl.Enabled ~= oreOn then hl.Enabled = oreOn end
        end
        for _,hl in pairs(activeCrates) do
            if hl and hl.Enabled ~= crateOn then hl.Enabled = crateOn end
        end
    end

    if S.BigHeadsEnabled then
        if S.BlinkEnabled then
            local _now = tick()
            if _now - S._blinkTimer >= S.BlinkSpeed then
                S._blinkState = (S._blinkState + 1) % 2
                S._blinkTimer = _now
                if S._blinkState == 1 then
                        restoreHitbox()
                    else
                        applyHitboxOnce()
                    end
            end
        end
    end
end)

local _playerRegistry = nil

local function _isValidRegistry(t)
    if type(t) ~= "table" then return false end
    local count = 0
    for _, entry in pairs(t) do
        if type(entry) ~= "table" then return false end
        local ok, valid = pcall(function()
            if not entry.model then return false end
            if typeof(entry.model) ~= "Instance" then return false end
            return entry.model:IsA("Model")
        end)
        if not ok or not valid then return false end
        count = count + 1
        if count >= 2 then return true end
    end
    return false
end

local function _findRegistry()
    local gcList = {}
    pcall(function()
        for _, fn in pairs(getgc(true)) do
            if typeof(fn) == "function" then
                gcList[#gcList + 1] = fn
            end
        end
    end)
    local count = 0
    for _, fn in ipairs(gcList) do
        count = count + 1
        if count > 3000 then break end

        if count % 200 == 0 then
            local ok = pcall(task.desync)
            if not ok then task.wait(0) end
        end

        local nups = 0
        pcall(function()
            local ok1, n = pcall(debug.info, fn, "u")
            if ok1 and type(n) == "number" then
                nups = n
            else
                local info = debug.getinfo and debug.getinfo(fn)
                if info and info.nups then nups = info.nups end
            end
        end)

        local limit = (nups > 0) and nups or 20
        for i = 1, limit do
            local ok, val = pcall(debug.getupvalue, fn, i)
            if not ok then break end
            if _isValidRegistry(val) then
                for _, entry in pairs(val) do
                    if entry.equippedItem ~= nil or entry.handModel ~= nil then
                        return val
                    end
                end
            end
        end
    end
    return nil
end

local function _getEntry(model)
    if not _playerRegistry or not model then return nil end
    for _, entry in pairs(_playerRegistry) do
        if entry and entry.model == model then return entry end

        if entry and entry.model and entry.model.Name == model.Name then
            return entry
        end
    end
    return nil
end

local function _getChar(plr)
    return (plr.Character and plr.Character.Parent and plr.Character)
        or GetTridentChar(plr)
end

local function _getHead(char)
    return char:FindFirstChild("Head") or char:FindFirstChild("Top")
end

local function _getRoot(char)
    return char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Middle")
        or (char.PrimaryPart)
        or char:FindFirstChildOfClass("BasePart")
end

local _sleeperCache = setmetatable({}, {__mode = "k"})

local function _isSleeper(char)
    if not char then return false end

    local cached = _sleeperCache[char]
    if cached and tick() - cached.time < 1 then return cached.value end

    local value = false
    local lt = char:FindFirstChild("LowerTorso")
    if lt then
        local rr = lt:FindFirstChild("RootRig")
        if rr then
            local ok, angle = pcall(function() return rr.CurrentAngle end)
            value = ok and type(angle) == "number" and angle ~= 0 or false
        end
    end
    _sleeperCache[char] = {value = value, time = tick()}
    return value
end

local function _isDead(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health <= 0
end

local _ragdollCache = setmetatable({}, {__mode = "k"})
local function _isRagdoll(char)
    local cached = _ragdollCache[char]
    if cached and tick() - cached.t < 0.5 then return cached.v end
    local ac = char:FindFirstChild("AnimationController")
    if not ac then _ragdollCache[char]={v=false,t=tick()}; return false end
    local anim = ac:FindFirstChild("Animator")
    if not anim then _ragdollCache[char]={v=false,t=tick()}; return false end
    local result = false
    for _, track in pairs(anim:GetPlayingAnimationTracks()) do
        if track.Animation and track.Animation.AnimationId == "rbxassetid://13280887764" then
            result = true; break
        end
    end
    _ragdollCache[char]={v=result,t=tick()}
    return result
end

local gui = Instance.new("ScreenGui")
gui.Name           = "ESPHolder"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if not gui or not gui.Parent then
        gui = Instance.new("ScreenGui")
        gui.Name           = "ESPHolder"
        gui.ResetOnSpawn   = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.IgnoreGuiInset = true
        pcall(function() gui.Parent = CoreGui end)
        if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    end
end)

-- ──────────────────────────────────────────────
-- NEW ESP LIBRARY (replaces old drawing system)
-- ──────────────────────────────────────────────
local _cloneref         = cloneref or function(...) return ... end
local _currentCamera    = _cloneref(workspace.CurrentCamera)
local _executor         = identifyexecutor and identifyexecutor() or 'unknown'
local _GLOBAL_FONT      = _executor == 'AWP' and 0 or _executor == 'Zenith' and 3 or 1
local _GLOBAL_SIZE      = _executor == 'AWP' and 16 or _executor == 'Zenith' and 15 or 13

local _createDrawing = function(_type, properties, ...)
    local drawing = Drawing.new(_type)
    for i, value in properties do drawing[i] = value end
    for _, _table in {...} do table.insert(_table, drawing) end
    return drawing
end
local _getBoundingBox = function(model, maxsize)
    local cframe, size = model:GetBoundingBox()
    if maxsize then
        size = Vector3.new(math.min(size.X, 5), math.min(size.Y, 6.7), math.min(size.Z, 5))
    end
    return cframe, size
end
local _worldToViewPoint = function(position)
    local pos, onscreen = _currentCamera:WorldToViewportPoint(position)
    return Vector2.new(pos.X, pos.Y), onscreen, pos.Z
end

-- Drawing cache per entry
local _espDrawingCache = {}
local _espEntryCache   = setmetatable({}, {__mode = "k"})

local function _espNewDrawings(colour)
    local allDrawings = {}
    local d = {
        box = _createDrawing('Square', {
            Visible = false; Thickness = 1; Color = colour; Filled = false; ZIndex = 1;
        }, allDrawings);
        boxOutline = _createDrawing('Square', {
            Visible = false; Thickness = 2; Color = Color3.new(0,0,0); Filled = false; ZIndex = 0;
        }, allDrawings);
        name = _createDrawing('Text', {
            Visible = false; Center = true; Outline = true;
            OutlineColor = Color3.new(0,0,0); Color = Color3.new(1,1,1);
            Transparency = 1; Size = _GLOBAL_SIZE; Text = 'player';
            Font = _GLOBAL_FONT; ZIndex = 1;
        }, allDrawings);
        distance = _createDrawing('Text', {
            Visible = false; Center = true; Outline = true;
            OutlineColor = Color3.new(0,0,0); Color = Color3.new(1,1,1);
            Transparency = 1; Size = _GLOBAL_SIZE; Font = _GLOBAL_FONT; ZIndex = 1;
        }, allDrawings);
        weapon = _createDrawing('Text', {
            Visible = false; Center = true; Outline = true;
            OutlineColor = Color3.new(0,0,0); Color = Color3.new(1,1,1);
            Transparency = 1; Size = _GLOBAL_SIZE; Font = _GLOBAL_FONT; ZIndex = 1;
        }, allDrawings);
    }
    d.all = allDrawings
    return d
end

local function _espGetDrawings(colour)
    local cache = _espDrawingCache[1]
    if cache then
        table.remove(_espDrawingCache, 1)
        cache.box.Color = colour
        return cache
    end
    return _espNewDrawings(colour)
end

local function _espReturnDrawings(d)
    for _, dr in ipairs(d.all) do dr.Visible = false end
    table.insert(_espDrawingCache, d)
end

local function _espHideAll(d)
    for _, dr in ipairs(d.all) do dr.Visible = false end
end

local function _espMakeVisBar()
    local f = Instance.new("Frame")
    f.Name = "VisBar"; f.ZIndex = 3; f.Parent = gui
    f.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    f.BorderSizePixel = 0; f.Visible = false
    return f
end

-- Forward declared; defined after ESP_IsPlayer below
local _espCreateEntry
local _espDestroyEntry

local Esp = {
    settings = {
        enabled = false, boxEnabled = false, nameEnabled = false,
        distanceEnabled = false, weaponEnabled = false, chamsEnabled = false,
        boxOutline = true, renderDistance = 2000,
        nameColor        = Color3.fromRGB(255, 255, 255),
        nameOutline      = true,
        nameOutlineColor = Color3.fromRGB(20, 20, 20),
        distColor        = Color3.fromRGB(255, 255, 255),
        distOutline      = true,
        distOutlineColor = Color3.fromRGB(20, 20, 20),
        weapColor        = Color3.fromRGB(255, 255, 255),
        weapOutline      = true,
        weapOutlineColor = Color3.fromRGB(20, 20, 20),
        weaponDisplayMode = "Text",
        sleepCheck = false, teamCheck = false, aiCheck = false,
    },
    cache = {
        sleep      = setmetatable({}, {__mode = "k"}),
        player     = setmetatable({}, {__mode = "k"}),
        weapon     = setmetatable({}, {__mode = "k"}),
        weaponTime = setmetatable({}, {__mode = "k"}),
    },
    const = {
        V3_UP = Vector3.new(0, 2.8, 0),
        V3_DN = Vector3.new(0, 3.0, 0),
    },
}

local function ESP_IsTeam(m)
    if not m then return false end
    local h = m:FindFirstChild("Head")
    return h and h:FindFirstChild("Dot") and h.Dot.Enabled == true or false
end
local function ESP_IsSleeper(m)
    if not m then return false end
    local c = Esp.cache.sleep[m]
    if c and tick() - c.time < 1 then return c.value end
    local lt = m:FindFirstChild("LowerTorso"); local v = false
    if lt then
        local rr = lt:FindFirstChild("RootRig")
        if rr then
            local ok, a = pcall(function() return rr.CurrentAngle end)
            v = ok and type(a) == "number" and a ~= 0 or false
        end
    end
    Esp.cache.sleep[m] = {value = v, time = tick()}; return v
end
local function ESP_IsPlayer(m)
    local c = Esp.cache.player[m]
    if c and tick() - c.time < 2 then return c.value end
    local t = m:FindFirstChild("Torso")
    local v = t and t:FindFirstChild("LeftBooster") and true or false
    Esp.cache.player[m] = {value = v, time = tick()}; return v
end
local function espShouldSkip(m)
    if not m or not m.Parent then return true end
    local s = Esp.settings
    if ESP_IsSleeper(m) then return true end
    if s.teamCheck and ESP_IsTeam(m) then return true end
    return false
end

-- Real definitions now that ESP_IsPlayer exists
_espCreateEntry = function(m)
    if _espEntryCache[m] then return end
    local entry = {
        model          = m;
        drawings       = _espGetDrawings(Color3.new(1,1,1));
        visBar         = _espMakeVisBar();
        hrp            = m:FindFirstChild("Middle") or m:FindFirstChild("HumanoidRootPart");
        topPart        = m:FindFirstChild("Top");
        botPart        = m:FindFirstChild("Bottom");
        lastCache      = 0;
        isPlayer       = ESP_IsPlayer(m);
        _visBlinkTimer = 0;
        _visBlinkState = true;
        conn           = nil;
    }
    entry.conn = m.ChildAdded:Connect(function()
        task.defer(function()
            pcall(function()
                entry.hrp      = m:FindFirstChild("Middle") or m:FindFirstChild("HumanoidRootPart")
                entry.topPart  = m:FindFirstChild("Top")
                entry.botPart  = m:FindFirstChild("Bottom")
                entry.isPlayer = ESP_IsPlayer(m)
            end)
        end)
    end)
    _espEntryCache[m] = entry
end

_espDestroyEntry = function(m)
    local entry = _espEntryCache[m]
    if not entry then return end
    pcall(function() entry.conn:Disconnect() end)
    _espReturnDrawings(entry.drawings)
    pcall(function() entry.visBar:Destroy() end)
    _espEntryCache[m] = nil
end

local _espWeaponData = {
    Bow={{"Arrow","Fabric","Handle","Meshes/Bow","ADS","Mover"}},
    Ar15={{"AnimSaves","Barrel","Body","Bolt","ChargingHandle","Decor","Grip","Handle","Mag","Rails","Stock","Muzzle"}},
    Blunderbuss={{"Body","Handle","Tube","thing","ADS","Muzzle"}},
    C9={{"Barrel","Body","Bolt","Decor","Grip","Handle","LowerSlide","Mag","Sight1","Sight2","UpperSlide","ADS","Muzzle"}},
    CrossBow={{"Arrow","BackMetal","Body","FrontNails","Handle","Release","SpringSteel","String","Wheel","Slide"}},
    EnergyRifle={{"DefaultSight","FrontCover","Glowing","Grip","Handle","Mag","Metal","Metal2","RearCover","RearDecor","Screws","Tubes"}},
    GaussRifle={{"DefaultSight","Barrel","Body","CoilHolders","Coils","Decals1","Decals2","Grip","Handle","Housing","Mag","StockBack"}},
    Hmar={{"DefaultSight","Body","Bolt","Bolts","Cover","Handle","Mag","Rails","Spring","Stock","Wood","Muzzle"}},
    LeverActionRifle={{"9mm","DefaultSight","Body","Brass","Hammer","Handle","Lever","Metal","Thing","Wood","Muzzle"}},
    M4a1={{"DefaultSight","Body","Bolt","ChargeHandle","Grip","Handle","Mag","Metal","mbrk","Muzzle"}},
    PipePistol={{"DefaultSight","Body","Bolt","Handle","Mag","Muzzle"}},
    PipeSmg={{"DefaultSight","Barrel","Body","Bolt","Flap","Grip","Handle","Mag","Stock","Muzzle"}},
    PumpShotgun={{"Barrel","Body","Handle","MainMetal","RearSight","Shell","Slider","ADS","Muzzle"}},
    Scar={{"DefaultSight","Barrel","Body","ChargingHandle","Decals","Handle","Mag","Rails","ShoulderPad","Stock","Muzzle"}},
    Svd={{"DefaultSight","Body","Bolt","Handle","Magazine","Magazine2","Metal2","Wood"}},
    Usp9={{"Body","Handle","Mag","Slide","ADS","Muzzle"}},
    Uzi={{"DefaultSight","Body","Body2","Bolt","ChargingHandle","Decor","Grip","Handle","Mag","Stock","Muzzle"}},
    Magnum={{"Cylinder","Decor","EjectRod","EjectRodDecal","Frame","Grip"}},
}

local function espDetectWeapon(m)
    local t  = tick()
    local lu = Esp.cache.weaponTime[m]
    if lu and t - lu < 2 then return Esp.cache.weapon[m] or "none" end
    local hand = m:FindFirstChild("HandModel")
    if not hand then
        Esp.cache.weapon[m] = "none"; Esp.cache.weaponTime[m] = t; return "none"
    end
    local best, bestN = "none", 0
    for wn, parts in next, _espWeaponData do
        local cnt = 0
        for _, p in ipairs(parts[1]) do if hand:FindFirstChild(p, true) then cnt = cnt + 1 end end
        if cnt > bestN then best = wn:lower(); bestN = cnt end
    end
    Esp.cache.weapon[m] = best; Esp.cache.weaponTime[m] = t
    return best
end

-- ── NEW LIB RENDER LOOP ──────────────────────────────────────────

RunService.RenderStepped:Connect(function()
    pcall(function()
    local now     = tick()
    local liveCam = workspace.CurrentCamera
    if not liveCam then return end

    local camPos = liveCam.CFrame.Position
    local s      = Esp.settings
    local vp     = liveCam.ViewportSize

    for m, d in next, _espEntryCache do
        if not m or not m.Parent then
            _espDestroyEntry(m); continue
        end
        if not s.enabled then _espHideAll(d.drawings); d.visBar.Visible = false; continue end

        local hrp = d.hrp
        if not hrp or not hrp.Parent then
            d.hrp = m:FindFirstChild("Middle") or m:FindFirstChild("HumanoidRootPart")
                 or m:FindFirstChild("Top") or m:FindFirstChild("Bottom")
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end

        local hrpPos = hrp:GetRenderCFrame().Position
        local dx, dy, dz = hrpPos.X-camPos.X, hrpPos.Y-camPos.Y, hrpPos.Z-camPos.Z
        local distSq = dx*dx + dy*dy + dz*dz
        -- pre-filter at 10000 studs; per-type check happens after dtype is resolved
        if distSq > 10000 * 10000 then
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end

        if espShouldSkip(m) then _espHideAll(d.drawings); d.visBar.Visible = false; continue end

        if now - d.lastCache > 1 then
            d.isPlayer  = ESP_IsPlayer(m)
            d.lastCache = now
        end

        local topWorld = (d.topPart and d.topPart.Parent) and d.topPart:GetRenderCFrame().Position or (hrpPos + Esp.const.V3_UP)
        local botWorld = (d.botPart and d.botPart.Parent) and d.botPart:GetRenderCFrame().Position or (hrpPos - Esp.const.V3_DN)

        local topPos = liveCam:WorldToViewportPoint(topWorld)
        local botPos = liveCam:WorldToViewportPoint(botWorld)

        if topPos.Z <= 0 and botPos.Z <= 0 then
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end
        if topPos.Z <= 0 then topPos = liveCam:WorldToViewportPoint(hrpPos) end
        if botPos.Z <= 0 then botPos = liveCam:WorldToViewportPoint(hrpPos) end

        local h = math.abs(botPos.Y - topPos.Y)
        if h < 6 then h = 6 end

        local px = (topPos.X + botPos.X) * 0.5
        local py = math.min(topPos.Y, botPos.Y) + h * 0.5
        local w  = h * 0.65

        local halfW = w * 0.5
        if px + halfW < 0 or px - halfW > vp.X then
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end
        local topY = math.min(topPos.Y, botPos.Y)
        if topY + h < 0 or topY > vp.Y then
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end

        local dist = math.floor(math.sqrt(distSq))

        -- dtype → per-type settings
        local dtype
        if d.isPlayer then
            dtype = ESP_IsTeam(m) and "team" or "enemy"
        else
            dtype = "bot"
        end
        local boxColour
        if dtype == "team" then
            boxColour = Color3.fromRGB(0, 255, 0)
        elseif dtype == "enemy" then
            boxColour = Color3.fromRGB(255, 0, 0)
        else
            boxColour = Color3.fromRGB(255, 215, 0)
        end

        -- use per-type config if available, else fall back to global
        local tc = Esp.types and Esp.types[dtype]

        -- skip if this specific type is disabled
        if tc and not tc.enabled then _espHideAll(d.drawings); d.visBar.Visible = false; continue end

        -- render distance check per type
        local typeRd = tc and tc.renderDist or s.renderDistance
        if distSq > typeRd * typeRd then
            _espHideAll(d.drawings); d.visBar.Visible = false; continue
        end

        local dr = d.drawings

        -- BOX
        local boxOn = tc and tc.box or s.boxEnabled
        if boxOn then
            local position = Vector2.new(px - halfW, py - h*0.5)
            local size     = Vector2.new(w, h)

            dr.box.Color    = boxColour
            dr.box.Position = position
            dr.box.Size     = size
            dr.box.Visible  = true

            dr.boxOutline.Position = position
            dr.boxOutline.Size     = size
            dr.boxOutline.Visible  = s.boxOutline
        else
            dr.box.Visible        = false
            dr.boxOutline.Visible = false
        end

        -- NAME
        local nameOn = tc and tc.name or s.nameEnabled
        if nameOn then
            dr.name.Text         = dtype
            dr.name.Color        = boxColour
            dr.name.Outline      = true
            dr.name.OutlineColor = Color3.fromRGB(0, 0, 0)
            dr.name.Position     = Vector2.new(px, py - h*0.5 - _GLOBAL_SIZE)
            dr.name.Visible      = true
        else
            dr.name.Visible = false
        end

        -- DISTANCE
        local distOn = tc and tc.dist or s.distanceEnabled
        if distOn then
            local Yoff = dr.weapon.Visible and (_GLOBAL_SIZE + 2) or 0
            dr.distance.Text         = "[" .. dist .. "m]"
            dr.distance.Color        = s.distColor
            dr.distance.Outline      = s.distOutline
            dr.distance.OutlineColor = s.distOutlineColor
            dr.distance.Position     = Vector2.new(px, py + h*0.5 + 4 + Yoff)
            dr.distance.Visible      = true
        else
            dr.distance.Visible = false
        end

        -- WEAPON
        local weapOn = tc and tc.weapon or s.weaponEnabled
        if weapOn then
            local detectedWeap = espDetectWeapon(m)
            dr.weapon.Text         = detectedWeap
            dr.weapon.Color        = s.weapColor
            dr.weapon.Outline      = s.weapOutline
            dr.weapon.OutlineColor = s.weapOutlineColor
            dr.weapon.Position     = Vector2.new(px, py + h*0.5 + 4)
            dr.weapon.Visible      = true
        else
            dr.weapon.Visible = false
        end

        -- VISIBLE CHECK BAR
        local vischeckOn = tc and tc.vischeck or S.VisCheckEnabled
        if vischeckOn then
            local visNow  = IsVisible(hrp)
            local visColor
            if visNow then
                visColor = Color3.fromRGB(0, 255, 80)
            elseif dist < 100 then
                visColor = Color3.fromRGB(255, 200, 0)
            elseif dist < 300 then
                visColor = Color3.fromRGB(255, 120, 0)
            else
                visColor = Color3.fromRGB(220, 0, 0)
            end
            local blinkRate = visNow and 0.15 or 0.5
            if now - d._visBlinkTimer >= blinkRate then
                d._visBlinkTimer = now
                d._visBlinkState = not d._visBlinkState
            end
            d.visBar.BackgroundColor3 = visColor
            d.visBar.Position = UDim2.new(0, px - halfW, 0, py + h*0.5 + 2)
            d.visBar.Size     = UDim2.new(0, w, 0, 3)
            d.visBar.Visible  = d._visBlinkState
        else
            if d.visBar.Visible then d.visBar.Visible = false end
        end
    end
    end) -- end pcall
end)

task.spawn(function()
    while true do
        task.wait(2)
        local ign = workspace:FindFirstChild("Const") and workspace.Const:FindFirstChild("Ignore")
        local myChar = ign and ign:FindFirstChild("LocalCharacter")
        for _, m in next, workspace:GetChildren() do
            if m:IsA("Model") and m ~= myChar and m ~= LocalPlayer.Character then
                if isCharacterModel(m) and not _espEntryCache[m] then
                    _espCreateEntry(m)
                end
            end
        end
    end
end)

workspace.ChildAdded:Connect(function(obj)
    if obj:IsA("Model") then
        task.defer(function()
            pcall(function()
                task.wait(0.3)
                if isCharacterModel(obj) and not _espEntryCache[obj] then
                    local ign = workspace:FindFirstChild("Const") and workspace.Const:FindFirstChild("Ignore")
                    local myChar = ign and ign:FindFirstChild("LocalCharacter")
                    if obj ~= myChar and obj ~= LocalPlayer.Character then
                        _espCreateEntry(obj)
                    end
                end
            end)
        end)
    end
end)

workspace.ChildRemoved:Connect(function(obj)
    if obj:IsA("Model") then
        task.defer(function()
            pcall(function()
                _espDestroyEntry(obj)
                Esp.cache.weapon[obj]     = nil
                Esp.cache.weaponTime[obj] = nil
                Esp.cache.player[obj]     = nil
                Esp.cache.sleep[obj]      = nil
            end)
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(15)
        for m in next, Esp.cache.weapon do
            if not m or not m.Parent then Esp.cache.weapon[m]=nil; Esp.cache.weaponTime[m]=nil end
        end
        for m in next, Esp.cache.sleep do
            if not m or not m.Parent then Esp.cache.sleep[m] = nil end
        end
        for m in next, Esp.cache.player do
            if not m or not m.Parent then Esp.cache.player[m] = nil end
        end
        for m in next, _espEntryCache do
            if not m or not m.Parent then _espDestroyEntry(m) end
        end
    end
end)

for _, m in next, workspace:GetChildren() do
    if m:IsA("Model") then
        task.spawn(function()
            task.wait(0.1)
            if isCharacterModel(m) then _espCreateEntry(m) end
        end)
    end
end

local function worldToScreen(world)
    local cam = GetCamera()
    local s, inB = cam:WorldToViewportPoint(world)
    return Vector2.new(s.X, s.Y), inB, s.Z
end

local FovInlineDrawing = Drawing.new("Circle")
FovInlineDrawing.Thickness  = 1
FovInlineDrawing.Color      = Color3.fromRGB(255, 182, 210)
FovInlineDrawing.Filled     = false
FovInlineDrawing.NumSides   = 64
FovInlineDrawing.Radius     = 150
FovInlineDrawing.Visible    = false
FovInlineDrawing.Position   = Vector2.new(0, 0)

local FovFillDrawing = Drawing.new("Circle")
FovFillDrawing.Thickness     = 1
FovFillDrawing.Color         = Color3.fromRGB(255, 182, 210)
FovFillDrawing.Filled        = true
FovFillDrawing.NumSides      = 64
FovFillDrawing.Radius        = 150
FovFillDrawing.Visible       = false
FovFillDrawing.Position      = Vector2.new(0, 0)
FovFillDrawing.Transparency  = 0.9

local FovOutlineDrawing = Drawing.new("Circle")
FovOutlineDrawing.Thickness = 3
FovOutlineDrawing.Color     = Color3.new(0, 0, 0)
FovOutlineDrawing.Filled    = false
FovOutlineDrawing.NumSides  = 64
FovOutlineDrawing.Radius    = 150
FovOutlineDrawing.Visible   = false
FovOutlineDrawing.Position  = Vector2.new(0, 0)

local FovPolyLines = {}
for i = 1, 12 do
    local line = Drawing.new("Line")
    line.Visible   = false
    line.Color     = Color3.fromRGB(255, 255, 255)
    line.Thickness = 2
    FovPolyLines[i] = line
end

local _BLACK = Color3.new(0,0,0)
local _BAG_ESP_COLOR = Color3.fromRGB(0,200,80)

local _rs_cam, _rs_s, _rs_inB
local function _rs_snap(worldPos)
    _rs_s = _rs_cam:WorldToViewportPoint(worldPos)
    return Vector2.new(_rs_s.X, _rs_s.Y), _rs_s.Z > 0
end
local _objEspFrameSkip = 0
RunService.RenderStepped:Connect(function(dt)
    _objEspFrameSkip = _objEspFrameSkip + 1
    _rs_cam = GetCamera(); if not _rs_cam or not _rs_cam:IsA("Camera") then return end
    local cam    = _rs_cam
    local camCF  = cam.CFrame
    local camPos = camCF.Position
    local vp     = cam.ViewportSize

    local function snapToScreen(worldPos)
        return _rs_snap(worldPos)
    end

    local cx = vp.X/2
    local cy = vp.Y/2
    local pos = Vector2.new(cx, cy)

    local fovVisible  = S.FovCircleVisible
    local fovRadius   = S.FovCircleRadius or 150
    local fovColor    = S.FovCircleColor
    local fovThick    = math.max(S.FovCircleThickness, 1)
    local fovShape    = S.FovShape or "Circle"

    if fovVisible or FovInlineDrawing.Visible or FovOutlineDrawing.Visible then
    if fovShape == "Circle" then

        local isFilled = S.FovCircleFilled == true
        FovInlineDrawing.Position     = pos
        FovInlineDrawing.Radius       = fovRadius
        FovInlineDrawing.Color        = fovColor
        FovInlineDrawing.Thickness    = isFilled and 0 or fovThick
        FovInlineDrawing.Filled       = isFilled
        FovInlineDrawing.Transparency = isFilled and 0.9 or 0
        FovInlineDrawing.Visible      = fovVisible

        FovOutlineDrawing.Position    = pos
        FovOutlineDrawing.Radius      = fovRadius
        FovOutlineDrawing.Color       = fovColor
        FovOutlineDrawing.Thickness   = fovThick
        FovOutlineDrawing.Filled      = false
        FovOutlineDrawing.Visible     = fovVisible and isFilled

        FovFillDrawing.Visible = false
        for _, pl in ipairs(FovPolyLines) do pl.Visible = false end
    else

        FovInlineDrawing.Visible  = false
        FovFillDrawing.Visible    = false
        FovOutlineDrawing.Visible = false

        if not fovVisible then
            for _, pl in ipairs(FovPolyLines) do if pl.Visible then pl.Visible = false end end
        else
            local sides = 12
            local r = fovRadius
            for i = 1, sides do
                local a1 = (math.pi * 2 / sides) * (i - 1) - math.pi / 2
                local a2 = (math.pi * 2 / sides) * i - math.pi / 2
                local p1 = Vector2.new(cx + math.cos(a1) * r, cy + math.sin(a1) * r)
                local p2 = Vector2.new(cx + math.cos(a2) * r, cy + math.sin(a2) * r)
                FovPolyLines[i].From      = p1
                FovPolyLines[i].To        = p2
                FovPolyLines[i].Color     = fovColor
                FovPolyLines[i].Thickness = fovThick
                FovPolyLines[i].Visible   = fovVisible
            end
        end
    end
    end

    if not S.ObjEspEnabled and not S.BagEspEnabled then return end
    local myPos = GetMyPos()
    for model, obj in pairs(objEspDrawings) do
        if not model or not model.Parent then
            obj.name:Remove(); obj.dist:Remove(); objEspDrawings[model]=nil
        elseif not S.ObjEspEnabled or not S.ObjEspAllowed[obj.espname] then
            obj.name.Visible=false; obj.dist.Visible=false
        elseif obj.mainpart and obj.mainpart.Parent then
            local sp, onscreen = snapToScreen(obj.mainpart:GetRenderCFrame().Position)

            local oreCol = (obj.espname=="Nitrate" and S.NitrateEspColor) or (obj.espname=="Iron" and S.IronEspColor) or (obj.espname=="Stone" and S.StoneEspColor) or Color3.new(1,1,1)
            if onscreen then

                local dist = myPos and math.round((myPos - obj.mainpart:GetRenderCFrame().Position).Magnitude) or 0
                obj.name.Visible      = true
                obj.name.Position     = sp
                obj.name.Text         = obj.espname:lower() .. " (" .. dist .. ")"
                obj.name.Color        = oreCol
                obj.name.Transparency = 1
                obj.name.Outline      = true
                obj.name.OutlineColor = Color3.new(0,0,0)
                obj.name.Size         = 10
                obj.name.Font         = Drawing.Fonts.Monospace
                obj.dist.Visible      = false
            else
                obj.name.Visible=false; obj.dist.Visible=false
            end
        else
            obj.name.Visible=false; obj.dist.Visible=false
        end
    end

    for model, obj in pairs(bagEspDrawings) do
        if not model or not model.Parent then
            pcall(function() obj.name:Remove() end)
            bagEspDrawings[model] = nil
        elseif not S.BagEspEnabled then
            obj.name.Visible = false
        elseif obj.part and obj.part.Parent then
            local ok, vp = pcall(function() return cam:WorldToViewportPoint(obj.part:GetRenderCFrame().Position) end)
            if ok and vp and vp.Z > 0 then
                local dist = myPos and math.round((myPos - obj.part:GetRenderCFrame().Position).Magnitude) or 0
                if dist > 1000 then
                    obj.name.Visible = false
                else
                    obj.name.Visible      = true
                    obj.name.Position     = Vector2.new(vp.X, vp.Y)
                    obj.name.Text         = "backpack (" .. dist .. ")"
                    obj.name.Color        = _BAG_ESP_COLOR
                    obj.name.Transparency = 1
                    obj.name.Outline      = true
                    obj.name.OutlineColor = _BLACK
                    obj.name.Size         = 10
                    obj.name.Font         = Drawing.Fonts.Monospace
                end
            else
                obj.name.Visible = false
            end
        else
            obj.name.Visible = false
        end
    end
end)

workspace.ChildAdded:Connect(CheckAndTagModel)
workspace.DescendantAdded:Connect(function(d) if d:IsA("Model") then CheckAndTagModel(d) end end)
task.delay(10, function()
    for _,obj in ipairs(workspace:GetChildren()) do CheckAndTagModel(obj) end
end)
workspace.DescendantRemoving:Connect(function(obj)
    local _debugId=""; pcall(function() _debugId=obj:GetDebugId() end)
    local found=ChamStorage:FindFirstChild(_debugId); if found then found:Destroy() end
    activeCrates[obj]=nil; activeBags[obj]=nil; activeOres[obj]=nil
end)

Players.PlayerAdded:Connect(function(plr) end)
Players.PlayerRemoving:Connect(function(plr)
    _charCache[plr]=nil; _charCacheTime[plr]=nil
end)

local mainColor = Color3.fromRGB(255, 182, 210)
local font      = _buterFont

local repo = "https://raw.githubusercontent.com/mstudio45/LinoriaLib/refs/heads/main/"
local Library     = loadstring(game:HttpGet(repo .. "Library.lua"))()

task.spawn(function()
    while true do
        task.wait(0.5)
        local ok, c = pcall(function() return Library.AccentColor end)
        if ok and typeof(c) == "Color3" then
            if c ~= _uiAccentColor then
                _uiAccentColor = c
                pcall(function() WMAccent.BackgroundColor3 = c end)
            end
        end
    end
end)
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

local function _notify(title, desc, t)
    Library:Notify({Title = title, Description = (desc ~= "" and desc or nil), Time = t or 3})
end

local function _buildMainUI()

local Window = Library:CreateWindow({
    Title             = "buter.cel",
    Footer            = "discord.gg/MvDnxsRFb",
    Center            = true,
    AutoShow          = true,
    NotifySide        = "Right",
    ShowCustomCursor  = true,
    MobileButtonsSide = "Right",
})

local Tabs = {
    Combat    = Window:AddTab("combat"),
    Visuals   = Window:AddTab("visuals"),
    ESP       = Window:AddTab("esp"),
    World     = Window:AddTab("world"),
    Misc      = Window:AddTab("misc"),
    Vehicles  = Window:AddTab("vehicle hack"),
}
-- merged tabs: Resources -> ESP, Skins -> Misc
Tabs.Resources = Tabs.ESP
Tabs.Skins     = Tabs.Misc

local UtilityBox = Tabs.Visuals:AddLeftGroupbox('utility')

    local _hxOrigSizes  = {}
    local _hxOrigTransp = {}
    local _hxConn       = nil

    local function _hxSetHead(head, enable)
        if not head or not head:IsA("BasePart") then return end
        if enable then
            if not _hxOrigSizes[head] then
                _hxOrigSizes[head]  = head.Size
                _hxOrigTransp[head] = head.Transparency
            end
            pcall(sethiddenproperty, head, "Size", Vector3.new(9, 9, 9))
            pcall(function() head.LocalTransparencyModifier = 1 end)
            pcall(function() head.Transparency = 1 end)
        else
            if _hxOrigSizes[head] then
                pcall(sethiddenproperty, head, "Size", _hxOrigSizes[head])
                pcall(function()
                    head.LocalTransparencyModifier = 0
                end)
                pcall(function() head.Transparency = _hxOrigTransp[head] or 0 end)
                _hxOrigSizes[head]  = nil
                _hxOrigTransp[head] = nil
            end
        end
    end

    local function _hxApplyAll()
        for model in pairs(validCharacters) do
            local head = model:FindFirstChild("Head")
            if head then _hxSetHead(head, true) end
        end
    end

    local function _hxRestoreAll()
        for head in pairs(_hxOrigSizes) do _hxSetHead(head, false) end
    end

    _hxSetEnabled = function(v)
        if _hxConn then _hxConn:Disconnect(); _hxConn = nil end
        if v then
            _hxApplyAll()
            local _t = 0
            _hxConn = RunService.Heartbeat:Connect(function(dt)
                _t = _t + dt; if _t < 1.0 then return end; _t = 0
                _hxApplyAll()
            end)
        else
            _hxRestoreAll()
        end
    end

local _pmEnabled = false

SilentAim = {
    Enabled = false,
    SnaplineVisible = false,
    Rainbow = false,
    Thickness = 1.5,
    Color = Color3.fromRGB(255, 0, 0),
    Target = nil,
    HeadAvoid = 0,
    KillIndicatorEnabled = false
}

local _pmDefaultMaxDist = 60
local _pmWeaponMaxDist = {
    Bow              = 20,
    CrossBow         = 28,
    AR15             = 59,
    M4A1             = 62,
    SCAR             = 62,
    SVD              = 75,
    C9               = 20,
    UZI              = 40,
    USP9             = 30,
    Blunderbuss      = 20,
    PumpShotgun      = 63,
    EnergyRifle      = 83,
    GaussRifle       = 79,
    HMAR             = 50,
    LeverActionRifle = 77,
    PipePistol       = 30,
    PipeSMG          = 49,
    Magnum           = 30,
}

_pmMode         = "Pro"
_pmAiCheck      = false
_pmTeamCheck    = false
_pmSleepCheck   = false
_pmIndoorCheck  = false

_pmFovEnabled = false
_pmFovSize    = 150
_pmFovColor   = Color3.fromRGB(255,255,255)

_pmFovCircle  = Drawing.new("Circle")
_pmFovCircle.Thickness    = 1
_pmFovCircle.NumSides     = 64
_pmFovCircle.Radius       = _pmFovSize
_pmFovCircle.Color        = _pmFovColor
_pmFovCircle.Transparency = 0.5
_pmFovCircle.Filled       = false
_pmFovCircle.Visible      = false

PM_BODY_PARTS = {"Head","UpperTorso","LowerTorso","HumanoidRootPart","Middle","LeftArm","RightArm","LeftUpperLeg","RightUpperLeg","LeftLowerArm","RightLowerArm"}

_pmNoVisibilityHitChance = 100

pmTarget    = nil
pmTargetPos = nil
pmCached    = nil

local _equippedItem = { name = nil, speed = 0, drop = 0 }

local _projectileInfo = {
    AR15             = { Speed = 1300, Drop = 3   },
    Blunderbuss      = { Speed = 600,  Drop = 3.5 },
    Bow              = { Speed = 300,  Drop = 3   },
    BowClient        = { Speed = 300,  Drop = 3   },
    C9               = { Speed = 600,  Drop = 3   },
    Conv556          = { Speed = 1300, Drop = 3   },
    Crossbow         = { Speed = 450,  Drop = 3   },
    EnergyRifle      = { Speed = 2000, Drop = 1.1 },
    Flintlock        = { Speed = 500,  Drop = 3.5 },
    GaussRifle       = { Speed = 3000, Drop = 2   },
    HMAR             = { Speed = 1000, Drop = 3.5 },
    LeverActionRifle = { Speed = 1200, Drop = 1.5 },
    M4A1             = { Speed = 1300, Drop = 4   },
    Magnum           = { Speed = 700,  Drop = 3   },
    Minigun          = { Speed = 1300, Drop = 3   },
    Musket           = { Speed = 500,  Drop = 3.5 },
    PipePistol       = { Speed = 500,  Drop = 3   },
    PipeSMG          = { Speed = 600,  Drop = 3   },
    PumpShotgun      = { Speed = 600,  Drop = 2   },
    Revolver         = { Speed = 700,  Drop = 3   },
    RPG              = { Speed = 300,  Drop = 0   },
    ["RPG-22"]       = { Speed = 300,  Drop = 0   },
    RPG22            = { Speed = 300,  Drop = 0   },
    SCAR             = { Speed = 1300, Drop = 4   },
    Sling            = { Speed = 400,  Drop = 3   },
    SVD              = { Speed = 1400, Drop = 2   },
    USP9             = { Speed = 600,  Drop = 3   },
    UZI              = { Speed = 600,  Drop = 3   },
}

local function _updateEquipped(itemName)
    local info = _projectileInfo[tostring(itemName)]
    if info then
        _equippedItem.name  = itemName
        _equippedItem.speed = info.Speed
        _equippedItem.drop  = info.Drop
    else
        _equippedItem.name  = nil
        _equippedItem.speed = 0
        _equippedItem.drop  = 0
    end
end

local _ncHooked        = false
local _ncOldNamecall   = nil
local _ncEnabled       = false
local _ncCachedHeadPos = nil

do

    local _oldNc = clonefunction(getrawmetatable(game).__namecall)
    pcall(setreadonly, getrawmetatable(game), false)
    getrawmetatable(game).__namecall = newcclosure(function(self, ...)

        if checkcaller and checkcaller() then return _oldNc(self, ...) end

        local args = {...}

        if args[1] == 9 and args[4] then
            pcall(_updateEquipped, args[4])
        end

        if args[1] == 10 and args[2] == "Hit" then
            local partName = tostring(args[6] or "")
            local isHead   = (partName == "Head" or partName == "Top")
            local worldPos = nil
            pcall(function()
                if typeof(args[3]) == "CFrame" then worldPos = args[3].Position
                elseif typeof(args[3]) == "Vector3" then worldPos = args[3]
                elseif typeof(args[5]) == "CFrame" then worldPos = args[5].Position
                elseif typeof(args[5]) == "Vector3" then worldPos = args[5] end
            end)
            _spawnHitmarker(isHead, worldPos)
        end

        return _oldNc(self, table.unpack(args))
    end)
    pcall(setreadonly, getrawmetatable(game), true)
    _ncHooked = true
end

task.spawn(function()
    local tcp = Players.LocalPlayer:WaitForChild("TCP", 30)
    if not tcp then return end

    tcp.OnClientEvent:Connect(function(eventCode, hitPart, ...)

        if eventCode == "Hit" or eventCode == "Damage" or eventCode == 10 then
            local partName = tostring(hitPart or "")
            local isHead   = (partName == "Head" or partName == "Top")
            local rest     = {...}
            local worldPos = nil
            pcall(function()
                for _, v in ipairs(rest) do
                    if typeof(v) == "Vector3" then worldPos = v; break end
                    if typeof(v) == "CFrame"  then worldPos = v.Position; break end
                end
            end)
            _spawnHitmarker(isHead, worldPos)
        end
    end)

    pcall(function()
        local origFire = tcp.FireServer
        if not origFire then return end
        local mt = getrawmetatable and getrawmetatable(tcp)
        if not mt then return end
        pcall(setreadonly, mt, false)
        local origIdx = rawget(mt, "__index") or mt.__index
        mt.__newindex = mt.__newindex

        if hookfunction then
            hookfunction(origFire, newcclosure(function(self2, ...)
                local a = {...}
                if a[1] == 10 and a[2] == "Hit" then
                    local partName = tostring(a[6] or "")
                    local worldPos = nil
                    pcall(function()
                        if typeof(a[3]) == "CFrame"  then worldPos = a[3].Position
                        elseif typeof(a[3]) == "Vector3" then worldPos = a[3]
                        elseif typeof(a[5]) == "CFrame"  then worldPos = a[5].Position
                        elseif typeof(a[5]) == "Vector3" then worldPos = a[5] end
                    end)
                    _spawnHitmarker(partName == "Head" or partName == "Top", worldPos)
                end
                return origFire(self2, ...)
            end))
        end
        pcall(setreadonly, mt, true)
    end)
end)

local function _beLOSClear(targetPart)
    if not targetPart then return false end
    local ign      = GetIgnoreFolder()
    local myChar   = LocalPlayer.Character
    local myTrChar = ign and ign:FindFirstChild("LocalCharacter")
    local origin   = nil
    pcall(function()
        local root = myTrChar and (myTrChar:FindFirstChild("Middle") or myTrChar:FindFirstChild("HumanoidRootPart"))
                  or myChar    and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Head"))
        if root then origin = root.Position end
    end)
    if not origin then return true end

    local goal = targetPart.Position
    local dir  = goal - origin
    local rp   = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local excludes = {}
    if myChar   then excludes[#excludes+1] = myChar end
    if myTrChar then excludes[#excludes+1] = myTrChar end

    if targetPart.Parent then excludes[#excludes+1] = targetPart.Parent end
    rp.FilterDescendantsInstances = excludes

    local result = workspace:Raycast(origin, dir, rp)

    return not result or result.Distance >= dir.Magnitude * 0.92
end

local _saEnabled      = false
local _saSnapEnabled  = false
local _saTeamCheck    = false
local _saLastPredicted = nil

local _saSnapLine = Drawing.new("Line")
_saSnapLine.Visible   = false
_saSnapLine.Color     = Color3.fromRGB(255, 255, 255)
_saSnapLine.Thickness = 1

local _Classes      = nil
local _CameraClient = nil
local _FPSClient    = nil
local _PlayerReg    = nil
local _oldGetCFrame = nil
local _saHooked     = false
local _saCamera     = nil

do

local _validGuns = {
    "AR15", "C9", "Crossbow", "Bow", "EnergyRifle", "GaussRifle",
    "HMAR", "KABAR", "LeverActionRifle", "M4A1", "PipePistol",
    "PipeSMG", "PumpShotgun", "SCAR", "SVD", "USP9", "UZI", "Blunderbuss",
    "BowClient", "Conv556", "Flintlock", "Magnum", "Minigun", "Musket",
    "Revolver", "RPG", "RPG-22", "RPG22", "Sling",
}

local function _isValidGun(gun)
    return table.find(_validGuns, tostring(gun)) ~= nil
end

local function _saGetClosest()
    local cam = _saCamera or GetCamera()
    if not cam then return nil, nil end

    local scaledR = _pmFovSize or 199
    local center  = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    local closestTarget, targetVelocity, closestDistance = nil, nil, math.huge
    local lp      = game:GetService("Players").LocalPlayer
    local lpTeam  = lp and lp.Team

    if _PlayerReg then
        for i, v in next, _PlayerReg do
            if v.type == "Player" and not v.sleeping and v.model and v.model:FindFirstChild("HumanoidRootPart") then

                if _saTeamCheck then
                    if ESP_IsTeam(v.model) then continue end
                    local vPlayer = game:GetService("Players"):GetPlayerFromCharacter(v.model)
                    if vPlayer and lpTeam and vPlayer.Team == lpTeam then continue end
                end

                if not _espEntryCache[v.model] then continue end

                local distanceToPlayer = (v.model.HumanoidRootPart.Position - cam.CFrame.Position).Magnitude
                local screenPoint, onScreen = cam:WorldToViewportPoint(v.model.Head.Position)

                if screenPoint.Z <= 0 then continue end
                local distanceFromCenter = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                if distanceToPlayer <= 2000 and distanceFromCenter <= scaledR and distanceToPlayer < closestDistance then
                    closestTarget   = v.model
                    targetVelocity  = v.velocityVector
                    closestDistance = distanceToPlayer
                end
            end
        end
    else
        for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
            if player ~= lp and player.Character then

                if _saTeamCheck then
                    if ESP_IsTeam(char) then continue end
                    if lpTeam and player.Team == lpTeam then continue end
                end

                local char = player.Character

                if not _espEntryCache[char] then continue end

                local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Middle")
                local head = char:FindFirstChild("Head")
                if root and head then
                    local distanceToPlayer = (root.Position - cam.CFrame.Position).Magnitude
                    local screenPoint, onScreen = cam:WorldToViewportPoint(head.Position)

                    if screenPoint.Z <= 0 then continue end
                    local distanceFromCenter = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                    if distanceToPlayer <= 2000 and distanceFromCenter <= scaledR and distanceToPlayer < closestDistance then
                        closestTarget   = char
                        targetVelocity  = nil
                        closestDistance = distanceToPlayer
                    end
                end
            end
        end
    end
    return closestTarget, targetVelocity
end

local function _calcBulletDrop(tPos, tVel, cPos, pSpeed, pDrop)
    if not tPos or not cPos then return tPos end
    pSpeed = (type(pSpeed) == "number" and pSpeed > 0) and pSpeed or 200
    pDrop  = (type(pDrop)  == "number") and pDrop or 0

    local dTT = (tPos - cPos).Magnitude
    local tTT = dTT / pSpeed

    local horizontalVel = tVel and Vector3.new(tVel.X, 0, tVel.Z) * 7 or Vector3.zero
    local verticalVel   = tVel and Vector3.new(0, tVel.Y, 0) * 2   or Vector3.zero
    local adjustedVel   = horizontalVel + verticalVel

    local pTP  = tPos + (adjustedVel * tTT)
    local dP   = pDrop ~= 0 and (-pDrop ^ (tTT * pDrop) + 1) or 0
    return pTP - Vector3.new(0, dP, 0)
end

local function _hookSA()
    if _saHooked then return end
    local ok = pcall(function()
        _Classes      = getrenv()._G.classes
        _CameraClient = _Classes.Camera
        _FPSClient    = _Classes.FPS
        local rawCam  = game:GetService("Workspace").CurrentCamera
        _saCamera     = rawCam and cloneref(rawCam) or rawCam

        local function GetFunction(Script, Line)
            for _, v in pairs(getgc()) do
                if typeof(v) == "function" and debug.info(v, "sl") then
                    local src, lineNum = debug.info(v, "s"), debug.info(v, "l")
                    if src:find(Script) and lineNum == Line then return v end
                end
            end
        end

        local SetInfraredEnabled = GetFunction("PlayerClient", 588)
        if SetInfraredEnabled then
            local ok2, reg = pcall(debug.getupvalue, SetInfraredEnabled, 2)
            if ok2 and type(reg) == "table" then _PlayerReg = reg end
        end
        if not _PlayerReg then
            for _, ln in ipairs({585, 590, 580, 595, 575, 600}) do
                local fn = GetFunction("PlayerClient", ln)
                if fn then
                    local ok2, reg = pcall(debug.getupvalue, fn, 2)
                    if ok2 and type(reg) == "table" then _PlayerReg = reg; break end
                end
            end
        end

        _oldGetCFrame = _CameraClient.GetCFrame
        _CameraClient.GetCFrame = function()
            local function fallback()
                if _oldGetCFrame then return _oldGetCFrame() end
            end
            if not _saEnabled then return fallback() end
            if not _PlayerReg or not _FPSClient then return fallback() end

            local closest, velocityVector = _saGetClosest()
            if not closest then return fallback() end

            local head = closest:FindFirstChild("Head")
            if not head then return fallback() end

            local cam = _saCamera or GetCamera()
            if not cam then return fallback() end

            local equippedData = _FPSClient.GetEquippedItem()
            if not equippedData or not _isValidGun(equippedData.type) then return fallback() end

            local itemClass = _Classes[equippedData.type]
            if not itemClass then return fallback() end

            local pSpeed = itemClass.ProjectileSpeed
            local pDrop  = itemClass.ProjectileDrop
            if not pSpeed then return fallback() end

            local camPos  = cam.CFrame.Position
            local predicted = _calcBulletDrop(head.Position, velocityVector, camPos, pSpeed, pDrop or 0)
            if not predicted then return fallback() end

            _saLastPredicted = predicted
            return CFrame.new(camPos, predicted)
        end
    end)
    if ok then
        _saHooked = true
    end
end

local _saLastTarget = nil

RunService.RenderStepped:Connect(function()
    local cam = _saCamera or GetCamera()
    if not cam then return end

    _pmFovCircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    if not _saEnabled then
        _saLastTarget      = nil
        _saLastPredicted   = nil

        if not _saSnapEnabled then
            _saSnapLine.Visible = false
        end

        if _saSnapEnabled and _pmFovEnabled then
            local closest2, _ = _saGetClosest()
            _saSnapTarget = closest2
            local headPart2 = closest2 and (closest2:FindFirstChild("Head") or closest2:FindFirstChild("Top") or closest2:FindFirstChild("Middle") or closest2:FindFirstChild("HumanoidRootPart"))
            if headPart2 then
                local headPos2 = cam:WorldToViewportPoint(headPart2.Position)
                local center2  = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                _saSnapLine.From    = center2
                _saSnapLine.To      = Vector2.new(headPos2.X, headPos2.Y)
                _saSnapLine.Visible = true
            else
                _saSnapLine.Visible = false
                _saSnapTarget       = nil
            end
        else
            _saSnapLine.Visible = false
            _saSnapTarget       = nil
        end
        return
    end

    local closest, _ = _saGetClosest()
    _saSnapTarget = closest

    local headPart = closest and (closest:FindFirstChild("Head") or closest:FindFirstChild("Top") or closest:FindFirstChild("Middle") or closest:FindFirstChild("HumanoidRootPart"))
    if headPart then
        local headPosition = cam:WorldToViewportPoint(headPart.Position)
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        if _saSnapEnabled and _pmFovEnabled then
            _saSnapLine.From    = center
            _saSnapLine.To      = Vector2.new(headPosition.X, headPosition.Y)
            _saSnapLine.Visible = true
        else
            _saSnapLine.Visible = false
        end
    else
        _saSnapLine.Visible     = false
        _saLastTarget           = nil
    end
end)

local function _hookNamecall()

    _ncHooked = true
end

local _fovArrowEnabled = false
local _fovArrowColor   = Color3.fromRGB(255, 255, 255)
local _fovArrows       = {}
local _FOV_TRI_H       = 16
local _FOV_TRI_W       = 16

local function _fovArrowRotV2(v, a)
    local r = math.rad(a)
    return Vector2.new(v.X * math.cos(r) - v.Y * math.sin(r),
                       v.X * math.sin(r) + v.Y * math.cos(r))
end

RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp     = cam.ViewportSize
    local center = vp * 0.5
    local radius = _pmFovSize

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end

        if not _fovArrows[plr] then
            local t = Drawing.new("Triangle")
            t.Visible = false; t.Filled = true
            t.Thickness = 1; t.Transparency = 1
            t.Color = _fovArrowColor
            _fovArrows[plr] = t
        end
        local tri = _fovArrows[plr]

        if not _fovArrowEnabled then
            if tri.Visible then tri.Visible = false end
            continue
        end

        local char = GetTridentChar(plr)
        local hrp  = char and (char:FindFirstChild("Middle") or char:FindFirstChild("HumanoidRootPart"))
        if not hrp then tri.Visible = false; continue end

        local sp = cam:WorldToViewportPoint(hrp.Position)
        -- only show for players in front of camera
        if sp.Z <= 0 then tri.Visible = false; continue end

        local screenPos = Vector2.new(sp.X, sp.Y)
        local diff = screenPos - center
        if diff.Magnitude < 0.001 then tri.Visible = false; continue end
        local dir = diff.Unit

        -- sit exactly on fov circle edge, pointing outward toward player
        local baseL = dir * radius + _fovArrowRotV2(dir,  90) * (_FOV_TRI_W * 0.5)
        local baseR = dir * radius + _fovArrowRotV2(dir, -90) * (_FOV_TRI_W * 0.5)
        local tip   = dir * (radius + _FOV_TRI_H)

        tri.PointA  = center + baseL
        tri.PointB  = center + baseR
        tri.PointC  = center + tip
        tri.Color   = _fovArrowColor
        tri.Visible = true
    end

    -- clean up arrows for players who left
    for plr, tri in pairs(_fovArrows) do
        if not plr or not plr.Parent then
            pcall(function() tri:Remove() end)
            _fovArrows[plr] = nil
        end
    end
end)

local AimBox = Tabs.Combat:AddRightGroupbox('aim')

AimBox:AddToggle('SilentAimEnabled', {Text='enable silent aim', Default=false,
    Callback=function(v)
        _saEnabled = v
        if v then
            _hookSA()
        else
        end
    end})

AimBox:AddToggle("PMEnable_dm", {
    Text = "player manipulation", Default = false,
    Callback = function(v) _pmEnabled = v end
})

AimBox:AddToggle('FovCircleEnabled', {Text='fov circle', Default=false,
    Callback=function(v)
        _pmFovEnabled = v
        SilentAim.FovEnabled = v
        if not v then _pmFovCircle.Visible = false end
    end})
AimBox:AddSlider("FovCircleSize", {
    Text = "fov size", Min = 30, Max = 500, Default = 199, Rounding = 0,
    Callback = function(v) _pmFovSize = v end
})

-- player arrows removed

AimBox:AddToggle('SnaplineEnabled', {Text='snap line', Default=false,
    Callback=function(v)
        _saSnapEnabled = v
        SilentAim.SnaplineVisible = v
        if not v then
            _saSnapLine.Visible     = false
        else

            task.defer(function()
                if not _saSnapEnabled or not _pmFovEnabled then return end
                local cam = _saCamera or GetCamera()
                if not cam then return end
                local closest2, _ = _saGetClosest()
                _saSnapTarget = closest2
                if closest2 and closest2:FindFirstChild("Head") then
                    local hp = cam:WorldToViewportPoint(closest2.Head.Position)
                    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                    _saSnapLine.From    = center
                    _saSnapLine.To      = Vector2.new(hp.X, hp.Y)
                    _saSnapLine.Visible = true
                end
            end)
        end
    end})

end

local _expanderTcpHooked = false
local _teEnabled = false
local _forceHeadEnabled = false

local function _hookExpanderTCP()
    if _expanderTcpHooked then return end
    pcall(function()
        local framework = getrenv()._G
        if not framework or not framework.functions or not framework.functions.tcp then return end
        local _tcpLastFire = 0
        local _TCP_FIRE_MIN_INTERVAL = 0.08
        framework.functions.tcp = function(self, ...)
            local args = {...}

            if args[1] == "Fire" then
                local now = tick()
                if now - _tcpLastFire < _TCP_FIRE_MIN_INTERVAL then
                    return
                end
                _tcpLastFire = now
            end

            if args[1] == "Fire" and framework.silent_aim and framework.silent_aim.enabled then
                local predicted = _saLastPredicted
                                  or (framework.silent_aim.predicted_position)
                if predicted and typeof(args[3]) == "CFrame" then
                    args[3] = CFrame.new(args[3].Position, predicted)
                end
            end

            if (args[1] == "Hit" and args[5] ~= nil) then

                if _teEnabled then

                    if _teNeeded then
                        local validHit = (args[5] == "Middle" or args[5] == "Torso"
                                       or args[5] == "Head"   or args[5] == "UpperTorso"
                                       or args[5] == "LowerTorso")
                        if not validHit then return end
                        local allowed = false
                        pcall(function()
                            local tgt = framework.silent_target and framework.silent_target.target
                            if not tgt then return end
                            local body = tgt and (tgt:FindFirstChild("Middle")
                                      or tgt:FindFirstChild("Torso")
                                      or tgt:FindFirstChild("HumanoidRootPart"))
                            if not body then return end
                            if not _beLOSClear(body) then return end
                            args[6] = body.Position
                            allowed = true
                        end)
                        if not allowed then return end
                    end

                    if _teForceHit then
                        args[5] = "Head"
                    end

                    if _teDmgBypass then
                        pcall(function()
                            local tgt = framework.silent_target and framework.silent_target.target
                            if not tgt then return end
                            local tgtModel = tgt and (type(tgt) == "table" and tgt.model or tgt)
                            if not tgtModel then return end
                            local headPart = tgtModel:FindFirstChild("Head")
                            if not headPart then return end
                            local targetEntity = framework.classes.EntityClient.GetEntityFromPart(headPart)
                            if not targetEntity then return end
                            local sendCode = (framework.classes.SendCodes and framework.classes.SendCodes.INV_USE_ITEM) or 10
                            local hitPos = headPart.Position
                            framework.classes.NetClient.SendTCP(sendCode, "Hit", 1, args[4] or 0.1, targetEntity.id, "Head", Vector3.new(0, 0, 0), hitPos)
                        end)
                        return
                    end

                elseif framework.silent_aim and framework.silent_aim.enabled
                    and (args[5] == "Middle" or args[5] == "Torso" or args[5] == "Head") then

                    local saAllowed = false
                    pcall(function()
                        local tgt = framework.silent_target and framework.silent_target.target
                        if not tgt then return end
                        local h = tgt:FindFirstChild("Head") or tgt:FindFirstChild("Middle")
                        if not h then return end
                        if not _beLOSClear(h) then return end
                        args[6] = h.Position
                        saAllowed = true
                    end)
                    if not saAllowed then return end
                end

                if _forceHeadEnabled and not _teEnabled then
                    args[5] = "Head"
                end

            end

            return framework.hooks.tcp(self, unpack(args))
        end
        _expanderTcpHooked = true
    end)
end

-- single tabbox: Head tab + Torso tab (declared here so both do blocks can access them)
local ExpanderTabBox = Tabs.Combat:AddLeftTabbox()
local HeadTab        = ExpanderTabBox:AddTab("Head")
local TorsoTab       = ExpanderTabBox:AddTab("Torso")

do
local _heEnabled   = false
local _heSizeY     = 1
local _heSizeXZ    = 1
local _heTransp    = 0.7
local _heColor      = Color3.new(1, 1, 1)
local _heRainbow    = false
local _heRainbowHue = 0
local _heBotCheck   = true
local _heTeamCheck  = false
local _heOrigSizes = {}
local _heOrigColors = {}
local _heConn      = nil

local function _heSetHead(head, enable)
    if not head or not head:IsA("BasePart") then return end
    if head.Name ~= "Head" then return end
    if enable then
        if not _heOrigSizes[head] then
            _heOrigSizes[head] = head.Size
        end
        if not _heOrigColors[head] then
            _heOrigColors[head] = head.Color
        end
        pcall(sethiddenproperty, head, "Size", Vector3.new(_heSizeXZ, _heSizeY, _heSizeXZ))
        pcall(function() head.Transparency = _heTransp end)
        pcall(function() head.Color = _heColor end)
        pcall(function() head.CanCollide = false end)
        applyBlockyToHead(head, Vector3.new(_heSizeXZ, _heSizeY, _heSizeXZ))
    else
        if _heOrigSizes[head] then
            pcall(sethiddenproperty, head, "Size", _heOrigSizes[head])
            _heOrigSizes[head] = nil
        end
        if _heOrigColors[head] then
            pcall(function() head.Color = _heOrigColors[head] end)
            _heOrigColors[head] = nil
        end
        removeBlockyFromHead(head)
    end
end

local function _heApplyAll()
    local ign = GetIgnoreFolder()
    local myChar = ign and ign:FindFirstChild("LocalCharacter")
    for model in pairs(validCharacters) do
        if model == myChar or model == LocalPlayer.Character then continue end
        if _isSleeper(model) then continue end
        if _heBotCheck and not ESP_IsPlayer(model) then continue end
        if _heTeamCheck and ESP_IsTeam(model) then continue end
        local head = model:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            _heSetHead(head, true)
        end
    end
end

local function _heRestoreAll()
    for head in pairs(_heOrigSizes) do _heSetHead(head, false) end
end

local function _heSetEnabled(v)
    _heEnabled = v
    if _heConn then _heConn:Disconnect(); _heConn = nil end
    if v then
        _hookExpanderTCP()
        _heApplyAll()
        local _t = 0
        _heConn = RunService.Heartbeat:Connect(function(dt)
            if _heRainbow then
                _heRainbowHue = (_heRainbowHue + dt * 0.4) % 1
                _heColor = Color3.fromHSV(_heRainbowHue, 1, 1)
            end
            _t = _t + dt; if _t < 0.08 then return end; _t = 0
            _heApplyAll()
        end)
    else
        _heRestoreAll()
    end
end

-- Head expander controls
HeadTab:AddToggle('HeadExpanderEnabled', {Text='enable head expander', Default=false,
    Callback=function(v) _heSetEnabled(v) end})
HeadTab:AddToggle('HeadExpanderBotCheck', {Text='players only (skip bots)', Default=true,
    Callback=function(v)
        _heBotCheck = v
        if _heEnabled then
            if not v then _heApplyAll()
            else
                local ign = GetIgnoreFolder()
                local myChar = ign and ign:FindFirstChild("LocalCharacter")
                for model in pairs(validCharacters) do
                    if model == myChar or model == LocalPlayer.Character then continue end
                    if not ESP_IsPlayer(model) then
                        local head = model:FindFirstChild("Head")
                        if head then _heSetHead(head, false) end
                    end
                end
            end
        end
    end})
HeadTab:AddToggle('HeadExpanderTeamCheck', {Text='team check (skip teammates)', Default=false,
    Callback=function(v)
        _heTeamCheck = v
        if _heEnabled then
            if not v then _heApplyAll()
            else
                local ign = GetIgnoreFolder()
                local myChar = ign and ign:FindFirstChild("LocalCharacter")
                for model in pairs(validCharacters) do
                    if model == myChar or model == LocalPlayer.Character then continue end
                    if ESP_IsTeam(model) then
                        local head = model:FindFirstChild("Head")
                        if head then _heSetHead(head, false) end
                    end
                end
            end
        end
    end})
HeadTab:AddSlider('HeadExpanderSizeY', {Text='height (y)', Default=1, Min=1, Max=9, Rounding=0,
    Callback=function(v)
        _heSizeY = v
        if _heEnabled then _heApplyAll() end
    end})
HeadTab:AddSlider('HeadExpanderSizeXZ', {Text='width (xz)', Default=1, Min=1, Max=9, Rounding=0,
    Callback=function(v)
        _heSizeXZ = v
        if _heEnabled then _heApplyAll() end
    end})
HeadTab:AddSlider('HeadExpanderTransp', {Text='transparency', Default=70, Min=0, Max=100, Rounding=0,
    Callback=function(v)
        _heTransp = v / 100
        if _heEnabled then _heApplyAll() end
    end})

end

do
local _teConn      = nil
local _teBotCheck  = true
local _teTeamCheck = false

local function _teSetEnabled(v)
    _teEnabled = v
    if _teConn then _teConn:Disconnect(); _teConn = nil end
    if v then
        _hookExpanderTCP()
        task.spawn(function()
            local ign = GetIgnoreFolder()
            if ign then
                for _, obj in ipairs(ign:GetChildren()) do addToVC(obj) end
            end
            applyTorsoOnce()
        end)
        local _t = 0
        _teConn = RunService.Heartbeat:Connect(function(dt)
            if _teRainbow then
                _teRainbowHue = (_teRainbowHue + dt * 0.4) % 1
                _teColor = Color3.fromHSV(_teRainbowHue, 1, 1)
            end
            _t = _t + dt; if _t < 0.08 then return end; _t = 0
            applyTorsoOnce()
        end)
    else
        restoreTorso()
    end
end

local _teSizeY      = 1
local _teSizeXZ     = 1
local _teColor      = Color3.new(1, 1, 1)
local _teRainbow    = false
local _teRainbowHue = 0

-- Torso expander controls (reuse the same ExpanderTabBox's Torso tab)
TorsoTab:AddToggle('TorsoExpanderEnabled', {Text='enable torso expander', Default=false,
    Callback=function(v) _teSetEnabled(v) end})
TorsoTab:AddToggle('TorsoExpanderBotCheck', {Text='players only (skip bots)', Default=true,
    Callback=function(v)
        _teBotCheck = v
        if _teEnabled then
            if not v then applyTorsoOnce()
            else
                local ign = GetIgnoreFolder()
                local myChar = ign and ign:FindFirstChild("LocalCharacter")
                for model in pairs(validCharacters) do
                    if model == myChar or model == LocalPlayer.Character then continue end
                    if not ESP_IsPlayer(model) then
                        local torso = model:FindFirstChild("Torso")
                        if torso and originalTorsoSizes[torso] then
                            pcall(function() torso.Size = originalTorsoSizes[torso] end)
                            pcall(function() torso.Transparency = 0 end)
                            originalTorsoSizes[torso] = nil
                        end
                    end
                end
            end
        end
    end})
TorsoTab:AddToggle('TorsoExpanderTeamCheck', {Text='team check (skip teammates)', Default=false,
    Callback=function(v)
        _teTeamCheck = v
        if _teEnabled then
            if not v then applyTorsoOnce()
            else
                local ign = GetIgnoreFolder()
                local myChar = ign and ign:FindFirstChild("LocalCharacter")
                for model in pairs(validCharacters) do
                    if model == myChar or model == LocalPlayer.Character then continue end
                    if ESP_IsTeam(model) then
                        local torso = model:FindFirstChild("Torso")
                        if torso and originalTorsoSizes[torso] then
                            pcall(function() torso.Size = originalTorsoSizes[torso] end)
                            pcall(function() torso.Transparency = 0 end)
                            originalTorsoSizes[torso] = nil
                        end
                    end
                end
            end
        end
    end})
TorsoTab:AddSlider('TorsoExpanderSizeY', {Text='height (y)', Default=1, Min=1, Max=9, Rounding=0,
    Callback=function(v)
        _teSizeY = v
        _teSize = Vector3.new(_teSizeXZ, _teSizeY, _teSizeXZ)
        if _teEnabled then applyTorsoOnce() end
    end})
TorsoTab:AddSlider('TorsoExpanderSizeXZ', {Text='width (xz)', Default=1, Min=1, Max=9, Rounding=0,
    Callback=function(v)
        _teSizeXZ = v
        _teSize = Vector3.new(_teSizeXZ, _teSizeY, _teSizeXZ)
        if _teEnabled then applyTorsoOnce() end
    end})
TorsoTab:AddSlider('TorsoExpanderTransp', {Text='transparency', Default=70, Min=0, Max=100, Rounding=0,
    Callback=function(v)
        _teTransp = v / 100
        if _teEnabled then applyTorsoOnce() end
    end})

end

do
local _pjsEnabled = false
local _pjsConn    = nil
local _pjsHbConn  = nil
local _pjsPart    = nil
local _pjsHooked  = false
local _pjsOldFn   = nil

local function _pjsDestroyPart()
    if _pjsHbConn then _pjsHbConn:Disconnect(); _pjsHbConn = nil end
    if _pjsPart then pcall(function() _pjsPart:Destroy() end); _pjsPart = nil end
end

local function _pjsBuildPart()
    _pjsDestroyPart()
    local constF = workspace:FindFirstChild("Const")
    local ignF   = constF and constF:FindFirstChild("Ignore")
    local localChar = ignF and ignF:FindFirstChild("LocalCharacter")
    if not localChar then return end
    local middle = localChar:FindFirstChild("Middle") or localChar:FindFirstChild("Top") or localChar:FindFirstChild("Bottom")
    if not middle then return end

    local p = Instance.new("Part", game.workspace)
    p.Name         = "TH_JumpAnchor"
    p.Size         = Vector3.new(0.1, 0.1, 0.1)
    p.Transparency = 0
    p.Color        = Color3.fromRGB(255, 255, 255)
    p.Material     = Enum.Material.Neon
    p.CanCollide   = false
    p.CanTouch     = false
    p.Anchored     = true
    p.CastShadow   = false
    p.Massless     = true
    p.Position     = middle.Position
    _pjsPart = p

    _pjsHbConn = RunService.RenderStepped:Connect(function()
        local _c = workspace:FindFirstChild("Const")
        local _i = _c and _c:FindFirstChild("Ignore")
        local lc = _i and _i:FindFirstChild("LocalCharacter")
        local mid = lc and (lc:FindFirstChild("Top") or lc:FindFirstChild("Middle") or lc:FindFirstChild("Bottom"))
        if not mid or not _pjsPart then
            _pjsDestroyPart(); return
        end
        _pjsPart.Position = mid.Position
    end)
end

local function _pjsHook()
    if _pjsHooked then return end
    local ok = false

    pcall(function()
        local Classes = getrenv()._G.classes
        local Char    = Classes.Character
        _pjsOldFn = hookfunction(Char.IsGrounded, newcclosure(function(...)
            if _pjsEnabled then return true end
            return _pjsOldFn(...)
        end))
        ok = true
    end)
    if not ok then

        pcall(function()
            local Classes = getrenv()._G.classes
            local Char    = Classes.Character
            _pjsOldFn = Char.IsGrounded
            Char.IsGrounded = newcclosure(function(...)
                if _pjsEnabled then return true end
                return _pjsOldFn(...)
            end)
            ok = true
        end)
    end
    _pjsHooked = ok
end

local function _pjsUnhook()
    if not _pjsHooked or not _pjsOldFn then return end
    pcall(function()
        local Classes = getrenv()._G.classes
        local Char    = Classes.Character
        Char.IsGrounded = _pjsOldFn
    end)
    _pjsHooked = false; _pjsOldFn = nil
end

local function _setPJS(v)
    _pjsEnabled = v
    if v then
        _pjsHook()
        _pjsBuildPart()
    else
        _pjsDestroyPart()
        _pjsUnhook()
    end
end

UtilityBox:AddToggle('PartJSEnabled', {Text='jump shoot', Default=false,
    Callback=_setPJS})
end

do
local _sjRunning = false
local _sjStop    = false
local _sjGui     = nil

local function _doSlideJump()
    while _sjRunning do
        if _sjStop then break end
        keypress(0x57)
        keypress(0x10)
        task.wait(0.05)
        keypress(0x43)
        keypress(0x20)
        keyrelease(0x20)
        task.wait(0.5)
        keyrelease(0x43)
        keyrelease(0x10)
        task.wait(1.2)
    end
    keyrelease(0x57)
    keyrelease(0x10)
    keyrelease(0x43)
end

local function _createSJButton()
    if _sjGui then _sjGui:Destroy(); _sjGui = nil end
    _sjGui = Instance.new("ScreenGui")
    _sjGui.Name = "TH_SlideJump"
    _sjGui.ResetOnSpawn = false
    _sjGui.IgnoreGuiInset = true
    _sjGui.DisplayOrder = 999
    pcall(function() _sjGui.Parent = game:GetService("CoreGui") end)
    if not _sjGui.Parent then _sjGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame", _sjGui)
    frame.Size = UDim2.new(0, 100, 0, 80)
    frame.Position = UDim2.new(0, 10, 1, -150)
    frame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    frame.BorderSizePixel = 0
    frame.ZIndex = 10
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)
    local fst = Instance.new("UIStroke", frame)
    fst.Color = Color3.fromRGB(40, 40, 40)
    fst.Thickness = 1

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 11
    btn.FontFace = _buterFont
    btn.TextSize = 10
    btn.TextColor3 = mainColor
    btn.Text = "slide jump: off"
    btn.TextWrapped = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    local bst = Instance.new("UIStroke", btn)
    bst.Color = Color3.fromRGB(40, 40, 40)
    bst.Thickness = 1

    local function toggle()
        _sjRunning = not _sjRunning
        _sjStop = not _sjRunning
        if _sjRunning then
            btn.Text = "slide jump: on"
            btn.TextColor3 = Color3.fromRGB(130, 255, 130)
            bst.Color = mainColor
            task.spawn(_doSlideJump)
        else
            btn.Text = "slide jump: off"
            btn.TextColor3 = mainColor
            bst.Color = Color3.fromRGB(40, 40, 40)
        end
    end
    btn.MouseButton1Click:Connect(toggle)
    btn.TouchTap:Connect(toggle)
end

UtilityBox:AddToggle('SlideJumpEnabled', {Text='slide jump', Default=false,
    Callback=function(v)
        if v then
            _createSJButton()
        else
            _sjRunning = false; _sjStop = true
            if _sjGui then _sjGui:Destroy(); _sjGui = nil end
        end
    end})
end

    do
        local _lootGui=nil; local _lootEnabled=false
        local function CreateLootButton()
            if _lootGui then _lootGui:Destroy(); _lootGui=nil end
            _lootGui = Instance.new("ScreenGui")
            _lootGui.Name = "TH_FastLoot"; _lootGui.ResetOnSpawn = false
            _lootGui.IgnoreGuiInset = true; _lootGui.DisplayOrder = 999
            pcall(function() _lootGui.Parent = game:GetService("CoreGui") end)
            if not _lootGui.Parent then _lootGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

            local btn = Instance.new("TextButton", _lootGui)
            btn.Size = UDim2.fromOffset(54, 26)
            btn.Position = UDim2.new(0.5, -27, 0.5, -13)
            btn.BackgroundColor3 = Color3.fromRGB(20, 12, 16)
            btn.BorderSizePixel = 0
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.ZIndex = 10
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 0)
            local st = Instance.new("UIStroke", btn)
            st.Color = Color3.fromRGB(200, 120, 160); st.Thickness = 1

            local accent = Instance.new("Frame", btn)
            accent.Size = UDim2.new(0.6, 0, 0, 1)
            accent.Position = UDim2.new(0.2, 0, 0, 0)
            accent.BackgroundColor3 = Color3.fromRGB(255, 182, 210)
            accent.BorderSizePixel = 0
            Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

            local lbl = Instance.new("TextLabel", btn)
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.Position = UDim2.fromOffset(0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = "loot"
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.FontFace = _buterFont; lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Center
            lbl.ZIndex = 11

            local drg, ds, sp2 = false, nil, nil
            btn.InputBegan:Connect(function(inp)
                local isTouch = inp.UserInputType == Enum.UserInputType.Touch
                local isMouse = inp.UserInputType == Enum.UserInputType.MouseButton1
                if isTouch or isMouse then
                    drg = true; ds = inp.Position; sp2 = btn.Position
                    inp.Changed:Connect(function()
                        if inp.UserInputState == Enum.UserInputState.End then drg = false end
                    end)
                end
            end)
            btn.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then drg = false end
            end)
            local di
            btn.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or
                   inp.UserInputType == Enum.UserInputType.MouseMovement then di = inp end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if inp == di and drg and sp2 then
                    local d = inp.Position - ds
                    btn.Position = UDim2.new(sp2.X.Scale, sp2.X.Offset + d.X, sp2.Y.Scale, sp2.Y.Offset + d.Y)
                end
            end)

            local function _doLoot()
                local tcp = Players.LocalPlayer:FindFirstChild("TCP"); if not tcp then return end
                st.Color = Color3.fromRGB(0, 200, 80)
                lbl.TextColor3 = Color3.fromRGB(180, 255, 200)
                task.spawn(function()
                    for i = 1, 25 do pcall(function() tcp:FireServer(12, i, true) end) end
                    task.wait(0.3)
                    st.Color = Color3.fromRGB(200, 120, 160)
                    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                end)
            end

            btn.TouchTap:Connect(_doLoot)

            btn.MouseButton1Click:Connect(_doLoot)
        end
        UtilityBox:AddToggle('FastLootEnabled',{Text='insta loot',Default=false,
            Callback=function(v) _lootEnabled=v; if v then CreateLootButton() else if _lootGui then _lootGui:Destroy(); _lootGui=nil end end end})
    end

    do
        local FastBox = Tabs.Combat:AddLeftGroupbox('fast attack')
        local _fastDrillEnabled=false; local _fastShootEnabled=false
        local _drillSpoofed=(0.7/100)*10; local _shootSpoofed=(0.10/100)*10
        local _patchedDrill={}; local _patchedShoot={}
        local function _applyFastDrill()
            _patchedDrill={}
            task.defer(function()
                for _,v in pairs(getgc(true)) do
                    if type(v)=="table" and not getmetatable(v) then
                        if rawget(v,"AttackCooldown") then
                            local realACD=v.AttackCooldown; local spoofed=_drillSpoofed
                            rawset(v,"AttackCooldown",spoofed)
                            setmetatable(v,{__index=function(_,k) if k=="AttackCooldown" then return realACD end end,__newindex=function(_,k,val) if k=="AttackCooldown" then realACD=val; rawset(v,k,spoofed) else rawset(v,k,val) end end})
                            table.insert(_patchedDrill,{tbl=v,key="AttackCooldown",real=realACD})
                        end
                    end
                end
            end)
        end
        local function _restoreFastDrill() for _,e in ipairs(_patchedDrill) do pcall(function() setmetatable(e.tbl,nil); rawset(e.tbl,e.key,e.real) end) end; _patchedDrill={} end
        local function _applyFastShoot()
            _patchedShoot={}
            task.defer(function()
                for _,v in pairs(getgc(true)) do
                    if type(v)=="table" and not getmetatable(v) then
                        if rawget(v,"UseRate") then
                            local realUR=v.UseRate; local spoofed=_shootSpoofed
                            rawset(v,"UseRate",spoofed)
                            setmetatable(v,{__index=function(_,k) if k=="UseRate" then return realUR end end,__newindex=function(_,k,val) if k=="UseRate" then realUR=val; rawset(v,k,spoofed) else rawset(v,k,val) end end})
                            table.insert(_patchedShoot,{tbl=v,key="UseRate",real=realUR})
                        end
                    end
                end
            end)
        end
        local function _restoreFastShoot() for _,e in ipairs(_patchedShoot) do pcall(function() setmetatable(e.tbl,nil); rawset(e.tbl,e.key,e.real) end) end; _patchedShoot={} end

        local _fastHBThrottle = 0
        RunService.Heartbeat:Connect(function(dt)
            if not (_fastDrillEnabled or _fastShootEnabled) then return end
            _fastHBThrottle = _fastHBThrottle + dt
            if _fastHBThrottle < 0.083 then return end
            _fastHBThrottle = 0
            pcall(function()
                local g = getrenv and getrenv._G
                if not (g and g.classes) then return end
                if _fastDrillEnabled then
                    for _, cls in ipairs({"MeleeWeaponClient","DrillClient","PickaxeClient","ToolClient"}) do
                        if g.classes[cls] and g.classes[cls].AttackCooldown ~= nil then
                            g.classes[cls].AttackCooldown = _drillSpoofed
                        end
                    end
                end
                if _fastShootEnabled then
                    for _, cls in ipairs({"RangedWeaponClient","BowClient","CrossBowClient","WeaponClient"}) do
                        if g.classes[cls] and g.classes[cls].UseRate ~= nil then
                            g.classes[cls].UseRate = _shootSpoofed
                        end
                    end
                end
            end)
        end)

        FastBox:AddToggle('FastDrillEnabled',{Text='fast drill (attackcooldown)',Default=false,
            Callback=function(v) _fastDrillEnabled=v; if v then _applyFastDrill() else _restoreFastDrill() end end})
        FastBox:AddToggle('FastShootEnabled',{Text='fast shoot (firerate)',Default=false,
            Callback=function(v) _fastShootEnabled=v; if v then _applyFastShoot() else _restoreFastShoot() end end})
    end

    do
        local speedhack = {
            enabled = false,
            silent = false,
            silentActive = false,
            speed = 60,
            downcliff = false,
            downcliffAccel = 50,
            downcliffFall = 10,
            forcesprint = false,
        }

        local function getCharParts()
            local constFolder = workspace:FindFirstChild("Const")
            if not constFolder then return nil, nil, nil end
            local ignFolder = constFolder:FindFirstChild("Ignore")
            if not ignFolder then return nil, nil, nil end
            local char = ignFolder:FindFirstChild("LocalCharacter")
            if not char then return nil, nil, nil end
            return char:FindFirstChild("Middle"), char:FindFirstChild("Bottom"), char:FindFirstChild("Top")
        end

        local speedVars = {niga = 60, wtf = 0, nigasilent = 80, wtfsilent = 0, heightDevi = 2, dcBuildup = 60, slidin = false}

        local _speedHBThrottle = 0
        RunService.Heartbeat:Connect(function(delta)
            _speedHBThrottle = _speedHBThrottle + delta

            if _speedHBThrottle < 0.025 then return end
            delta = _speedHBThrottle; _speedHBThrottle = 0
            local middle, bottom, top = getCharParts()
            if not middle then return end

            local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
            local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.C)
            local space = UserInputService:IsKeyDown(Enum.KeyCode.Space)
            local direction = Vector3.zero
            local camLook = workspace.CurrentCamera.CFrame.LookVector
            camLook = Vector3.new(camLook.X, 0, camLook.Z).Unit

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + camLook end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - camLook end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + Vector3.new(-camLook.Z, 0, camLook.X) end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction + Vector3.new(camLook.Z, 0, -camLook.X) end
            if direction ~= Vector3.zero then direction = direction.Unit end

            if speedhack.silent and speedhack.silentActive then
                if speedVars.heightDevi > 0 then
                    speedVars.nigasilent = math.clamp(speedVars.nigasilent - delta*20, 17, speedhack.speed)
                else
                    speedVars.nigasilent = math.clamp(speedVars.nigasilent - delta*150, 17, speedhack.speed)
                end
                speedVars.heightDevi = speedVars.wtfsilent < 0.85 and 2 or math.clamp(speedVars.heightDevi - delta*15, 0, 3)
                if speedVars.wtfsilent == 0 then
                    speedVars.slidin = true
                    speedVars.nigasilent = speedhack.speed
                end
                local oldM, oldB, oldT = middle.CFrame, bottom and bottom.CFrame, top and top.CFrame
                middle.CFrame = oldM + Vector3.new(0, speedVars.heightDevi, 0)
                if bottom then bottom.CFrame = oldB + Vector3.new(0, speedVars.heightDevi, 0) end
                if top then top.CFrame = oldT + Vector3.new(0, speedVars.heightDevi, 0) end
                task.wait()
                if middle then middle.CFrame = oldM end
                if bottom then bottom.CFrame = oldB end
                if top then top.CFrame = oldT end
                middle.AssemblyLinearVelocity = direction * speedVars.nigasilent
                if top then top.AssemblyLinearVelocity = direction * speedVars.nigasilent end
                if bottom then bottom.AssemblyLinearVelocity = direction * speedVars.nigasilent end
                speedVars.wtfsilent = speedVars.wtfsilent + delta
                if speedVars.wtfsilent > 1.5 then
                    speedVars.slidin = false
                    speedVars.wtfsilent = 0
                end
                return
            end

            if speedhack.enabled and not speedhack.silent and middle and ctrl and shift then
                if direction ~= Vector3.zero then direction = direction.Unit end
                speedVars.niga = math.clamp(speedVars.niga - delta*20, 17, speedhack.speed)
                if speedVars.wtf == 0 then
                    local tp, md, bt = top and top.CFrame, middle.CFrame, bottom and bottom.CFrame
                    middle.CFrame = md + Vector3.new(0, 2, 0)
                    if bottom then bottom.CFrame = bt + Vector3.new(0, 2, 0) end
                    if top then top.CFrame = tp + Vector3.new(0, 2, 0) end
                end
                local yVel = speedVars.wtf < 0.85 and 0 or -7
                middle.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.niga, yVel, direction.Z * speedVars.niga)
                if bottom then bottom.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.niga, yVel, direction.Z * speedVars.niga) end
                if top then top.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.niga, yVel, direction.Z * speedVars.niga) end
                speedVars.wtf = speedVars.wtf + delta
            elseif speedhack.downcliff and middle and ctrl and shift then
                if direction ~= Vector3.zero then direction = direction.Unit end
                if space and speedVars.wtf == 0 then
                    local tp, md, bt = top and top.CFrame, middle.CFrame, bottom and bottom.CFrame
                    middle.CFrame = md + Vector3.new(0, 2, 0)
                    if bottom then bottom.CFrame = bt + Vector3.new(0, 2, 0) end
                    if top then top.CFrame = tp + Vector3.new(0, 2, 0) end
                    speedVars.wtf = speedVars.wtf + delta
                end
                speedVars.dcBuildup = math.clamp(space and speedVars.dcBuildup - delta*25 or speedVars.dcBuildup + delta*speedhack.downcliffAccel, 17, 25)
                local yVel = space and -7 or -speedhack.downcliffFall
                middle.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.dcBuildup, yVel, direction.Z * speedVars.dcBuildup)
                if bottom then bottom.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.dcBuildup, yVel, direction.Z * speedVars.dcBuildup) end
                if top then top.AssemblyLinearVelocity = Vector3.new(direction.X * speedVars.dcBuildup, yVel, direction.Z * speedVars.dcBuildup) end
            elseif speedhack.forcesprint and middle then
                if direction ~= Vector3.zero then direction = direction.Unit end
                middle.AssemblyLinearVelocity = Vector3.new(direction.X * 18, middle.AssemblyLinearVelocity.Y, direction.Z * 18)
            else
                speedVars.niga = speedhack.speed
                speedVars.dcBuildup = 10
                speedVars.wtf = 0
            end
        end)

        local SpeedBox = Tabs.Combat:AddRightGroupbox('speedhack')
        SpeedBox:AddToggle('SpeedhackEnable', {Text='speedhack (shift+c)', Default=false,
            Callback=function(v) speedhack.enabled = v end})
        SpeedBox:AddSlider('SpeedValue', {Text='speed', Min=40, Max=60, Default=55, Rounding=0,
            Callback=function(v) speedhack.speed = v end})

        local _forceSprint = false
        local _forceSprintThrottle = 0
        RunService.Heartbeat:Connect(function(dt)
            if not _forceSprint then return end
            _forceSprintThrottle = _forceSprintThrottle + dt
            if _forceSprintThrottle < 0.025 then return end
            _forceSprintThrottle = 0
            local constFolder = workspace:FindFirstChild("Const")
            if not constFolder then return end
            local ignFolder = constFolder:FindFirstChild("Ignore")
            if not ignFolder then return end
            local char = ignFolder:FindFirstChild("LocalCharacter")
            if not char then return end
            local middle = char:FindFirstChild("Middle")
            if not middle then return end
            local camLook = workspace.CurrentCamera.CFrame.LookVector
            local flat    = Vector3.new(camLook.X, 0, camLook.Z)
            if flat.Magnitude < 0.01 then return end
            flat = flat.Unit
            local right = Vector3.new(-flat.Z, 0, flat.X)
            local dir = Vector3.zero
            local UIS = UserInputService
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + flat  end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - flat  end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + right end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - right end
            if dir.Magnitude > 0.01 then
                dir = dir.Unit
                middle.AssemblyLinearVelocity = Vector3.new(dir.X * 18, middle.AssemblyLinearVelocity.Y, dir.Z * 18)
            end
        end)
        UtilityBox:AddToggle('SpeedForceSprint', {Text='force sprint', Default=false,
            Callback=function(v) _forceSprint = v end})

    end

    do
        local _jpEnabled  = false
        local _jpSpeed    = 60
        local _jpUpSpeed  = 40
        local _jpThrottle = 0

        local function _jpGetMiddle()
            local const = workspace:FindFirstChild("Const")
            local ign   = const and const:FindFirstChild("Ignore")
            local char  = ign and ign:FindFirstChild("LocalCharacter")
            return char and char:FindFirstChild("Middle"), char and char:FindFirstChild("Bottom"), char and char:FindFirstChild("Top")
        end

        RunService.Heartbeat:Connect(function(dt)
            if not _jpEnabled then return end
            _jpThrottle = _jpThrottle + dt
            if _jpThrottle < 0.025 then return end
            _jpThrottle = 0

            local middle, bottom, top = _jpGetMiddle()
            if not middle then return end

            local UIS     = UserInputService
            local cam     = workspace.CurrentCamera
            local look    = cam.CFrame.LookVector
            local flat    = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.01 then flat = flat.Unit end
            local right   = Vector3.new(-flat.Z, 0, flat.X)

            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + flat  end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - flat  end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + right end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - right end
            if dir.Magnitude > 0.01 then dir = dir.Unit end

            local yVel
            if UIS:IsKeyDown(Enum.KeyCode.Space) then
                yVel = _jpUpSpeed
            elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                yVel = -_jpUpSpeed
            else
                yVel = 0
            end

            local vel = Vector3.new(dir.X * _jpSpeed, yVel, dir.Z * _jpSpeed)
            middle.AssemblyLinearVelocity = vel
            if bottom then bottom.AssemblyLinearVelocity = vel end
            if top    then top.AssemblyLinearVelocity    = vel end
        end)

        local JetBox = Tabs.Combat:AddLeftGroupbox('jetpack')
        JetBox:AddToggle('JetpackEnabled', {Text='enable jetpack', Default=false,
            Callback=function(v) _jpEnabled = v end})
        JetBox:AddSlider('JetpackSpeed', {Text='horizontal speed', Default=20, Min=20, Max=20, Rounding=0,
            Callback=function(v) _jpSpeed = v end})
        JetBox:AddSlider('JetpackUpSpeed', {Text='vertical speed', Default=40, Min=10, Max=100, Rounding=0,
            Callback=function(v) _jpUpSpeed = v end})
        JetBox:AddLabel('Space = up  |  Ctrl = down')
    end

    do
        local function getCurrentWeaponName()
            local char = LocalPlayer.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool")
                return tool and tool.Name
            end
            return nil
        end

        local function PM_IsTeam(m)
            if not m then return false end
            local h = m:FindFirstChild("Head")
            return h and h:FindFirstChild("Dot") and h.Dot.Enabled == true or false
        end

        local function PM_IsSleeper(m)
            if not m then return false end
            local lt = m:FindFirstChild("LowerTorso")
            if lt then
                local rr = lt:FindFirstChild("RootRig")
                if rr then
                    local ok, a = pcall(function() return rr.CurrentAngle end)
                    if ok and type(a) == "number" and a ~= 0 then return true end
                end
            end
            return false
        end

        local function PM_IsAI(m)
            local torso = m:FindFirstChild("Torso") or m:FindFirstChild("HumanoidRootPart")
            return torso and torso.CollisionGroup == "NPC" or false
        end

        local INDOOR_RAY_DISTANCE = 35
        local function PM_IsIndoors(model)
            local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
            if not head then return false end
            local pos   = head.Position
            local cf    = head.CFrame
            local look  = cf.LookVector
            local right = look:Cross(Vector3.new(0,1,0))
            local directions = {
                Vector3.new(0,1,0), Vector3.new(0,-1,0),
                look, -look, right, -right,
                (look+right).Unit, (look-right).Unit,
                (-look+right).Unit, (-look-right).Unit,
            }
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            local _constF = workspace:FindFirstChild("Const")
            local _ignF   = _constF and _constF:FindFirstChild("Ignore")
            local localChar = _ignF and _ignF:FindFirstChild("LocalCharacter")
            rayParams.FilterDescendantsInstances = {model, localChar or LocalPlayer.Character}
            for _, dir in ipairs(directions) do
                local result = workspace:Raycast(pos, dir * INDOOR_RAY_DISTANCE, rayParams)
                if not result then return false end
            end
            return true
        end

        pmPlayers = {}
        local function addPmPlayer(obj)
            if not obj then return end
            if obj:FindFirstChild("Head") and (obj:FindFirstChild("Middle") or obj:FindFirstChild("LowerTorso") or obj:FindFirstChild("HumanoidRootPart")) then
                local ign    = workspace:FindFirstChild("Const") and workspace.Const:FindFirstChild("Ignore")
                local myChar = ign and ign:FindFirstChild("LocalCharacter")
                if obj ~= myChar and obj ~= LocalPlayer.Character then
                    pmPlayers[obj] = obj
                end
            end
        end
        for _, v in next, workspace:GetChildren() do addPmPlayer(v) end
        workspace.ChildAdded:Connect(addPmPlayer)
        workspace.ChildRemoved:Connect(function(obj) pmPlayers[obj] = nil end)
        task.spawn(function()
            local const = workspace:WaitForChild("Const", 15)
            local ign   = const and const:FindFirstChild("Ignore")
            if ign then
                for _, v in ipairs(ign:GetChildren()) do addPmPlayer(v) end
                ign.ChildAdded:Connect(addPmPlayer)
                ign.ChildRemoved:Connect(function(obj) pmPlayers[obj] = nil end)
            end
        end)

        local function getHP(model)
            local hum = model and model:FindFirstChild("Humanoid")
            return hum and hum.Health or 100
        end

        local function getClosestPm()
            local cam = workspace.CurrentCamera
            if not cam then return nil, nil end
            local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
            local bestPart, bestPos, bestScore = nil, nil, math.huge
            for _, char in pairs(pmPlayers) do
                if _pmAiCheck      and PM_IsAI(char)      then continue end
                if _pmTeamCheck    and PM_IsTeam(char)    then continue end
                if _pmSleepCheck and PM_IsSleeper(char) then continue end

                local hp = getHP(char)
                for _, partName in ipairs(PM_BODY_PARTS) do
                    local part = char:FindFirstChild(partName)
                    if part and part:IsA("BasePart") then
                        local ok, pos = pcall(function() return cam:WorldToViewportPoint(part.Position) end)
                        if ok and pos.Z > 0 then
                            local dist  = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                            local score = hp + dist * 0.0001
                            if score < bestScore then
                                bestPart  = part
                                bestPos   = Vector2.new(pos.X, pos.Y)
                                bestScore = score
                            end
                        end
                    end
                end
            end
            return bestPart, bestPos
        end

        local function getSilentTarget()
            local cam = workspace.CurrentCamera
            if not cam then return nil end
            local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
            local modelBest = {}
            for _, char in pairs(pmPlayers) do
                if _pmAiCheck      and PM_IsAI(char)      then continue end
                if _pmTeamCheck    and PM_IsTeam(char)    then continue end
                if _pmSleepCheck and PM_IsSleeper(char) then continue end

                local hp = getHP(char)
                local candidates = {}
                for _, partName in ipairs(PM_BODY_PARTS) do
                    local part = char:FindFirstChild(partName)
                    if part and part:IsA("BasePart") then
                        local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen and screenPos.Z > 0 then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if dist <= _pmFovSize then
                                table.insert(candidates, {part=part, dist=dist, isHead=(partName=="Head")})
                            end
                        end
                    end
                end
                if #candidates == 0 then continue end
                table.sort(candidates, function(a,b) return a.dist < b.dist end)
                local chosen = nil
                for _, entry in ipairs(candidates) do
                    if entry.isHead then
                        if math.random(1,100) > SilentAim.HeadAvoid then chosen = entry; break end
                    else
                        chosen = entry; break
                    end
                end
                if not chosen then chosen = candidates[1] end
                if chosen then
                    local score = hp + chosen.dist * 0.0001
                    modelBest[char] = {part=chosen.part, score=score}
                end
            end
            local bestModel, bestScore2 = nil, math.huge
            for model, data in pairs(modelBest) do
                if data.score < bestScore2 then bestModel=model; bestScore2=data.score end
            end
            return bestModel and modelBest[bestModel].part
        end

        local pmFrozenData = {}
        pmTarget, pmTargetPos, pmCached = nil, nil, nil

        local _pmLastScan = 0
        RunService.RenderStepped:Connect(function()
            local _pmNow = tick()
            if not pmCached and (_pmNow - _pmLastScan) >= 0.05 then
                _pmLastScan = _pmNow
                pmTarget, pmTargetPos = getClosestPm()
            end
            local cam = workspace.CurrentCamera
            if not cam then return end
            local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)

            if _pmFovEnabled then
                _pmFovCircle.Position = center
                _pmFovCircle.Radius   = _pmFovSize
                _pmFovCircle.Visible  = true
            else
                _pmFovCircle.Visible = false
            end
        end)

        local function proBulletHandler(obj)
            task.defer(function()
                if not obj or not obj.Parent then return end
                local distToCamera = (obj.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
                local weaponName   = getCurrentWeaponName()
                local maxDist      = _pmWeaponMaxDist[weaponName] or _pmDefaultMaxDist
                if distToCamera > maxDist then return end

                local locked = pmTarget
                if not locked then return end
                local model  = locked:IsA("Model") and locked or locked.Parent
                if not model then return end
                if pmCached and pmCached == model then return end

                local root = model:FindFirstChild("Middle") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                if not root then return end

                local originalRootCFrame = root.CFrame

                local targetHead   = locked:FindFirstChild("Head")
                local targetRoot   = locked:FindFirstChild("HumanoidRootPart") or locked:FindFirstChild("Middle") or root
                local targetLevelY = targetRoot.Position.Y

                local partsData = {}
                for _, part in ipairs(model:GetDescendants()) do
                    if part:IsA("BasePart") then
                        table.insert(partsData, {part=part, position=part.Position})
                    end
                end
                pmFrozenData[model] = {parts=partsData, originalCFrame=originalRootCFrame}

                local connHit, connClean
                local done = false

                local function cleanup(returnToOriginal)
                    if done then return end
                    done = true
                    if connHit   then connHit:Disconnect() end
                    if connClean then connClean:Disconnect() end
                    pmCached = nil
                    if model and pmFrozenData[model] then pmFrozenData[model] = nil end
                    if root and root.Parent and returnToOriginal and originalRootCFrame then
                        pcall(function() root.CFrame = originalRootCFrame end)
                    end
                end

                pmCached = model

                connHit = obj:GetPropertyChangedSignal("CFrame"):Connect(function()
                    if done then return end
                    if not locked or not locked.Parent then cleanup(true); return end

                    local bulletPos = obj.CFrame.Position

                    local targetXZ  = Vector3.new(root.Position.X, bulletPos.Y, root.Position.Z)
                    local horzDist  = (Vector3.new(bulletPos.X, 0, bulletPos.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude

                    local BLEND_START = 18
                    local HIT_DIST    = 4

                    local newY
                    if horzDist < BLEND_START then

                        local t = 1 - (horzDist / BLEND_START)
                        newY = targetLevelY + (bulletPos.Y - targetLevelY) * t
                    else
                        newY = targetLevelY
                    end

                    pcall(function()
                        root.CFrame = CFrame.new(bulletPos.X, newY, bulletPos.Z)
                    end)

                    local fullDist = (bulletPos - root.Position).Magnitude
                    if fullDist < HIT_DIST then
                        pcall(function() root.CFrame = CFrame.new(bulletPos) end)
                        task.wait()
                        cleanup(true)
                    end
                end)

                connClean = RunService.Heartbeat:Connect(function()
                    if not obj or not obj.Parent then
                        if not done then
                            if math.random(1,100) <= _pmNoVisibilityHitChance then cleanup(false)
                            else cleanup(true) end
                        end
                    end
                end)
            end)
        end

        local function oldBulletHandler(obj)
            task.defer(function()
                if not obj or not obj.Parent then return end
                local distToCamera = (obj.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
                local weaponName   = getCurrentWeaponName()
                local maxDist      = _pmWeaponMaxDist[weaponName] or _pmDefaultMaxDist
                if distToCamera > maxDist then return end

                local locked = pmTarget
                if not locked then return end
                local model  = locked:IsA("Model") and locked or locked.Parent
                local originalCFrame  = locked.CFrame
                local targetPart      = locked:FindFirstChild("HumanoidRootPart") or locked:FindFirstChild("Middle")
                local targetLevelY    = targetPart and targetPart.Position.Y or locked.Position.Y

                local partsData = {}
                for _, part in ipairs(model:GetDescendants()) do
                    if part:IsA("BasePart") then
                        table.insert(partsData, {part=part, position=part.Position})
                    end
                end
                pmFrozenData[model] = {parts=partsData, originalCFrame=originalCFrame}

                local connHit, connClean
                local done = false
                local function cleanup()
                    if done then return end
                    done = true
                    if connHit   then connHit:Disconnect() end
                    if connClean then connClean:Disconnect() end
                    pmCached = nil
                    if model and pmFrozenData[model] then pmFrozenData[model] = nil end
                    if locked and locked.Parent then
                        pcall(function() locked.CFrame = originalCFrame end)
                    end
                end
                pmCached = locked

                connHit = obj:GetPropertyChangedSignal("CFrame"):Connect(function()
                    if done then return end
                    if not locked or not locked.Parent then cleanup(); return end
                    local parent = locked.Parent
                    if not parent then cleanup(); return end
                    local root = parent.PrimaryPart or parent:FindFirstChild("Middle") or parent:FindFirstChild("HumanoidRootPart")
                    if not root then cleanup(); return end

                    local bulletPos = obj.CFrame.Position
                    local horzDist  = (Vector3.new(bulletPos.X, 0, bulletPos.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude

                    local BLEND_START = 18
                    local HIT_DIST    = 4

                    local newY
                    if horzDist < BLEND_START then
                        local t = 1 - (horzDist / BLEND_START)
                        newY = targetLevelY + (bulletPos.Y - targetLevelY) * t
                    else
                        newY = targetLevelY
                    end

                    pcall(function() root.CFrame = CFrame.new(bulletPos.X, newY, bulletPos.Z) end)

                    local fullDist = (bulletPos - root.Position).Magnitude
                    if fullDist < HIT_DIST then
                        pcall(function() root.CFrame = CFrame.new(bulletPos) end)
                        task.wait()
                        cleanup()
                    end
                end)
                connClean = RunService.Heartbeat:Connect(function()
                    if not obj or not obj.Parent then cleanup() end
                end)
            end)
        end

        task.spawn(function()
            local const = workspace:WaitForChild("Const", 60)
            local ign   = const and const:FindFirstChild("Ignore")
            if not ign then return end
            ign.ChildAdded:Connect(function(obj)
                if not obj or not obj:FindFirstChild("whiz") or not _pmEnabled or not pmTarget then return end
                proBulletHandler(obj)
            end)
        end)

        local CombatPMBox = Tabs.Combat:AddRightGroupbox("pm settings")

        CombatPMBox:AddToggle("PMTeamCheck_dm", {
            Text = "team check", Default = false,
            Callback = function(v) _pmTeamCheck = v end
        })
        CombatPMBox:AddToggle("PMSleepCheck_dm", {
            Text = "sleep check", Default = false,
            Callback = function(v) _pmSleepCheck = v end
        })

        local CombatSABox = Tabs.Combat:AddRightGroupbox("sa settings")

        CombatSABox:AddToggle("SATeamCheck_pm", {
            Text = "team check", Default = false,
            Callback = function(v)
                _saTeamCheck = v
                if v then
                    _saSnapLine.Visible     = false
                end
            end
        })
        CombatSABox:AddToggle("ForceHeadEnabled", {
            Text = "force head", Default = false,
            Callback = function(v)
                _forceHeadEnabled = v
                if v then _hookExpanderTCP() end
            end
        })
    end

local _noSwayEnabled    = false
local _noSwayHooked     = false
local _origSetSwaySpeed = nil

local function _hookNoSway()
    if _noSwayHooked then return end
    local ok = pcall(function()
        local classes = getrenv()._G.classes
        _origSetSwaySpeed = hookfunction(classes.Camera.SetSwaySpeed, newcclosure(function(...)
            if _noSwayEnabled then return end
            return _origSetSwaySpeed(...)
        end))
    end)
    if ok then _noSwayHooked = true end
end

UtilityBox:AddToggle('NoSwayEnabled', {Text='no sway', Default=false,
    Callback=function(v)
        _noSwayEnabled = v
        if v then _hookNoSway() end
    end})

local _noSlowEnabled        = false
local _noSlowHooked         = false
local _origSetSprintBlocked = nil

local function _hookNoSlow()
    if _noSlowHooked then return end
    local ok = pcall(function()
        local classes = getrenv()._G.classes
        _origSetSprintBlocked = hookfunction(classes.Character.SetSprintBlocked, newcclosure(function(...)
            if _noSlowEnabled then return false end
            return _origSetSprintBlocked(...)
        end))
    end)
    if ok then _noSlowHooked = true end
end

UtilityBox:AddToggle('NoSlowEnabled', {Text='no slow', Default=false,
    Callback=function(v)
        _noSlowEnabled = v
        if v then _hookNoSlow() end
    end})

local _noRecoilEnabled = false
local _noRecoilHooked  = false
local _origRecoil      = nil

local function _hookNoRecoil()
    if _noRecoilHooked then return end
    local ok = pcall(function()
        local classes = getrenv()._G.classes
        _origRecoil = hookfunction(classes.Camera.Recoil, newcclosure(function(...)
            if _noRecoilEnabled then return false end
            return _origRecoil(...)
        end))
    end)
    if ok then _noRecoilHooked = true end
end

UtilityBox:AddToggle('NoRecoilEnabled', {Text='no recoil', Default=false,
    Callback=function(v)
        _noRecoilEnabled = v
        if v then _hookNoRecoil() end
    end})

local _noSpreadEnabled = false
local _noSpreadHooked  = false
local _noSpreadOld     = nil

local function _hookNoSpread()
    if _noSpreadHooked then return end
    local ok = pcall(function()
        _noSpreadOld = hookmetamethod(Random.new(), "__namecall", newcclosure(function(self, ...)
            local args = {...}
            if _noSpreadEnabled and args[1] == -100 and args[2] == 100 then
                return _noSpreadOld(self, -1, 1)
            end
            return _noSpreadOld(self, ...)
        end))
    end)
    if ok then _noSpreadHooked = true end
end

UtilityBox:AddToggle('NoSpreadEnabled', {Text='no spread', Default=false,
    Callback=function(v)
        _noSpreadEnabled = v
        if v then _hookNoSpread() end
    end})

do
        local _noBloodEnabled = false
        local _bloodConn = nil

        local BLOOD_ASSET = "rbxassetid://5989559561"

        local function _isBloodObj(obj)
            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                local img = ""
                pcall(function() img = tostring(obj.Image) end)
                if img == BLOOD_ASSET then return true end
            end
            local n = obj.Name:lower()
            return n == "bloodsplatter" or n:find("blood") or n:find("splatter")
        end

        local function _hideBloodObj(obj)
            pcall(function()
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    obj.ImageTransparency = 1
                    obj.Visible = false
                elseif obj:IsA("ScreenGui") then
                    obj.Enabled = false
                elseif obj:IsA("GuiObject") then
                    obj.Visible = false
                end
            end)
        end

        local function _disableBlood()
            local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
            if not pg then return end
            for _, obj in ipairs(pg:GetDescendants()) do
                if _isBloodObj(obj) then _hideBloodObj(obj) end
            end
        end

        UtilityBox:AddToggle('NoBloodEnabled',{Text='no blood on the screen',Default=false,
            Callback=function(v)
                _noBloodEnabled = v
                if v then
                    _disableBlood()
                    _bloodConn = Players.LocalPlayer.PlayerGui.DescendantAdded:Connect(function(obj)
                        if not _noBloodEnabled then return end
                        if _isBloodObj(obj) then
                            task.defer(function() _hideBloodObj(obj) end)
                        end

                        task.defer(function()
                            if not obj.Parent then return end
                            local n = obj.Parent.Name:lower()
                            if n == "bloodsplatter" or n:find("blood") then
                                _hideBloodObj(obj)
                            end
                        end)
                    end)
                else
                    if _bloodConn then _bloodConn:Disconnect(); _bloodConn = nil end
                    local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
                    if not pg then return end
                    for _, obj in ipairs(pg:GetDescendants()) do
                        if _isBloodObj(obj) then
                            pcall(function()
                                if obj:IsA("ScreenGui") or obj:IsA("Frame") or obj:IsA("ImageLabel") then
                                    obj.Enabled = true
                                elseif obj:IsA("GuiObject") then
                                    obj.Visible = true
                                end
                            end)
                        end
                    end
                end
            end})
    end

    do

        local _acEnabled  = false
        local _acPadX     = 14
        local _acPadY     = 6
        local _acLineH    = 13
        local _acFSize    = 10
        local _acMinW     = 140
        local _acPos      = Vector2.new(20, Camera.ViewportSize.Y / 2 - 60)
        local _acTotalW   = 0
        local _acTotalH   = 0

        local _acAllDrawings = {}

        local function _acDestroyAll()
            for _, d in ipairs(_acAllDrawings) do pcall(function() d:Remove() end) end
            _acAllDrawings = {}
        end

        local function _acMakeText(text, color, x, y, size, zi, center)
            local l = Drawing.new("Text")
            l.Text         = text
            l.Size         = size or _acFSize
            l.Color        = color or Color3.fromRGB(255, 255, 255)
            l.Outline      = true
            l.OutlineColor = Color3.fromRGB(0, 0, 0)
            l.Font         = Drawing.Fonts.Monospace
            l.Position     = Vector2.new(x, y)
            l.Center       = center or false
            l.Visible      = true
            l.ZIndex       = zi or 10
            table.insert(_acAllDrawings, l)
            return l
        end

        local function _acMakeRect(x, y, w, h, color, zi)
            local s = Drawing.new("Square")
            s.Position = Vector2.new(x, y)
            s.Size     = Vector2.new(w, h)
            s.Color    = color
            s.Filled   = true
            s.Thickness = 1
            s.Visible  = true
            s.ZIndex   = zi or 8
            table.insert(_acAllDrawings, s)
            return s
        end

        local function _acIsAI(model)
            if not model then return true end

            local torso = model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart")
            if torso and torso.CollisionGroup == "NPC" then return true end

            local t2 = model:FindFirstChild("Torso")
            if t2 and not t2:FindFirstChild("LeftBooster") then return true end
            return false
        end

        local function _acRedraw()
            _acDestroyAll()
            if not _acEnabled then return end

            local x, y = _acPos.X, _acPos.Y

            local snapModel = _saSnapTarget

            if snapModel and (not snapModel.Parent
                or snapModel == LocalPlayer.Character
                or _acIsAI(snapModel)) then
                snapModel = nil
            end

            local armorItems = {}
            local hasTarget  = snapModel ~= nil
            if hasTarget then
                local folder = snapModel:FindFirstChild("Armor")
                if folder then
                    for _, item in ipairs(folder:GetChildren()) do
                        table.insert(armorItems, item.Name)
                    end
                end
            end

            local HEADER_TEXT = "Player's info"
            local minW = math.max(
                _acMinW,
                #HEADER_TEXT * (_acFSize * 0.6) + _acPadX * 2
            )

            local bodyLines
            if not hasTarget then
                bodyLines = { "No Target" }
            elseif #armorItems == 0 then
                bodyLines = { "None" }
            else
                bodyLines = armorItems
            end

            for _, txt in ipairs(bodyLines) do
                local w = #txt * (_acFSize * 0.6) + _acPadX * 2
                if w > minW then minW = w end
            end

            local panelW = minW
            local headerH = _acLineH + _acPadY * 2
            local bodyH   = #bodyLines * _acLineH + _acPadY
            local panelH  = headerH + bodyH

            _acTotalW = panelW
            _acTotalH = panelH

            _acMakeRect(x - 1, y - 1, panelW + 2, panelH + 2,
                Color3.fromRGB(50, 50, 50), 7)

            _acMakeRect(x, y, panelW, panelH,
                Color3.fromRGB(12, 12, 12), 8)

            _acMakeRect(x, y, panelW, 2,
                Color3.fromRGB(70, 70, 70), 9)

            _acMakeRect(x, y + headerH, panelW, 1,
                Color3.fromRGB(45, 45, 45), 9)

            _acMakeText(HEADER_TEXT, Color3.fromRGB(200, 200, 200),
                x + panelW / 2, y + _acPadY, _acFSize, 10, true)

            local yOff = y + headerH + _acPadY
            for _, txt in ipairs(bodyLines) do
                local col = Color3.fromRGB(210, 210, 210)
                _acMakeText(txt, col, x + panelW / 2, yOff, _acFSize, 10, true)
                yOff = yOff + _acLineH
            end
        end

        local _acThrottle   = 0
        local _acLastModel  = nil
        local _acLastArmor  = ""
        RunService.Heartbeat:Connect(function(dt)
            _acThrottle = _acThrottle + dt
            if _acThrottle < 0.1 then return end
            _acThrottle = 0
            if not _acEnabled then
                if #_acAllDrawings > 0 then _acDestroyAll() end
                return
            end

            local snap = _saSnapTarget
            if snap and (not snap.Parent
                or snap == LocalPlayer.Character
                or _acIsAI(snap)) then
                snap = nil
            end

            local armorSig = ""
            if snap then
                local folder = snap:FindFirstChild("Armor")
                if folder then
                    for _, item in ipairs(folder:GetChildren()) do
                        armorSig = armorSig .. item.Name .. ","
                    end
                end
            end
            if snap ~= _acLastModel or armorSig ~= _acLastArmor then
                _acLastModel = snap
                _acLastArmor = armorSig
                _acRedraw()
            end
        end)

        local AcBox = Tabs.Visuals:AddRightGroupbox('armor check')
        AcBox:AddToggle('ArmorCheckEnabled', {Text='armor check', Default=false,
            Callback=function(v)
                _acEnabled = v
                if v then
                    _acLastModel = nil; _acLastArmor = ""
                    _acRedraw()
                else
                    _acDestroyAll()
                end
            end})
    end

    do
        local _btEnabled   = false
        local _btColor     = Color3.fromRGB(255, 255, 255)
        local _btThickness = 0.1
        local _btLifetime  = 1.5
        local _btMode      = "Laser"
        local _btRainbow   = false
        local _btRainbowHue = 0
        local _btNames     = {"Bullet","BlueBullet","Projectile","Rocket","Missile","Grenade"}
        local Debris        = game:GetService("Debris")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")

        RunService.Heartbeat:Connect(function(dt)
            if _btRainbow then
                _btRainbowHue = (_btRainbowHue + dt * 0.5) % 1
                _btColor = Color3.fromHSV(_btRainbowHue, 1, 1)
            end
        end)

        local function _btIsLocalArrow(obj)
            local fps = workspace:FindFirstChild("Const") and workspace.Const:FindFirstChild("Ignore") and workspace.Const.Ignore:FindFirstChild("FPSArms")
            if not fps then return false end
            local hm = fps:FindFirstChild("HandModel")
            return hm and hm:FindFirstChild("Arrow") == obj
        end

        local function _btSpawnPart(pos, size, cf, color)
            local t = Instance.new("Part")
            t.Anchored = true; t.CanCollide = false; t.CanQuery = false; t.CanTouch = false
            t.Material = Enum.Material.Neon; t.Transparency = 0
            t.Size = size; t.CFrame = cf; t.Color = color; t.Parent = workspace
            Debris:AddItem(t, _btLifetime)
            return t
        end

        local function _btSpawnSphere(pos, size, color)
            local t = Instance.new("Part")
            t.Anchored = true; t.CanCollide = false; t.CanQuery = false; t.CanTouch = false
            t.Material = Enum.Material.Neon; t.Transparency = 0
            t.Shape = Enum.PartType.Ball
            t.Size = Vector3.new(size, size, size)
            t.CFrame = CFrame.new(pos); t.Color = color; t.Parent = workspace
            Debris:AddItem(t, _btLifetime)
        end

        -- heart shape using two spheres + a diamond
        local function _btSpawnHeart(pos, color, scale)
            scale = scale or 0.3
            local offsets = {
                Vector3.new(-scale*0.5, scale*0.3, 0),
                Vector3.new( scale*0.5, scale*0.3, 0),
                Vector3.new(0, -scale*0.4, 0),
            }
            for _, o in ipairs(offsets) do
                _btSpawnSphere(pos + o, scale * 0.55, color)
            end
        end

        local function _btMakeTracer(proj)
            if proj.Name=="Arrow" and _btIsLocalArrow(proj) then return end
            local lastPos = proj.Position or proj.CFrame.Position
            local conn
            local _btdt = 0
            local _swirlAngle = 0
            local _swirlStep  = 0

            conn = RunService.Heartbeat:Connect(function(bdt)
                _btdt = _btdt + bdt; if _btdt < 0.016 then return end; _btdt = 0
                if not _btEnabled or not proj or not proj.Parent then conn:Disconnect(); return end
                if proj.Name=="Arrow" and _btIsLocalArrow(proj) then conn:Disconnect(); return end
                local cur = proj.Position or proj.CFrame.Position
                local d   = (cur - lastPos).Magnitude
                local col = _btColor

                if d > 0.5 and d < 500 then
                    if _btMode == "Laser" then
                        _btSpawnPart(nil,
                            Vector3.new(_btThickness, _btThickness, d),
                            CFrame.new(lastPos, cur) * CFrame.new(0, 0, -d/2),
                            col)

                    elseif _btMode == "Swirl" then
                        local dir = (cur - lastPos).Unit
                        local steps = math.max(1, math.floor(d / 0.4))
                        for i = 0, steps do
                            local t = i / steps
                            local midP = lastPos + dir * (d * t)
                            _swirlAngle = _swirlAngle + 0.4
                            local radius = _btThickness * 1.5
                            local ox = math.cos(_swirlAngle) * radius
                            local oy = math.sin(_swirlAngle) * radius
                            local right = dir:Cross(Vector3.new(0,1,0))
                            if right.Magnitude < 0.01 then right = dir:Cross(Vector3.new(1,0,0)) end
                            right = right.Unit
                            local up = right:Cross(dir).Unit
                            local swirlPos = midP + right * ox + up * oy
                            _btSpawnSphere(swirlPos, _btThickness * 0.5, col)
                        end

                    elseif _btMode == "Hearts" then
                        _swirlStep = _swirlStep + d
                        if _swirlStep >= 1.2 then
                            _swirlStep = 0
                            _btSpawnHeart(cur, col, _btThickness * 2)
                        end

                    elseif _btMode == "Dots" then
                        _swirlStep = _swirlStep + d
                        if _swirlStep >= 0.5 then
                            _swirlStep = 0
                            _btSpawnSphere(cur, _btThickness * 0.6, col)
                        end

                    elseif _btMode == "Zigzag" then
                        _swirlStep = _swirlStep + 1
                        local dir2 = (cur - lastPos).Unit
                        local right2 = dir2:Cross(Vector3.new(0,1,0))
                        if right2.Magnitude < 0.01 then right2 = dir2:Cross(Vector3.new(1,0,0)) end
                        right2 = right2.Unit
                        local zigOffset = right2 * (_btThickness * 2) * ((_swirlStep % 2 == 0) and 1 or -1)
                        local midP2 = (lastPos + cur) / 2 + zigOffset
                        _btSpawnPart(nil, Vector3.new(_btThickness, _btThickness, d/2),
                            CFrame.new(lastPos, midP2) * CFrame.new(0,0,-d/4), col)
                        _btSpawnPart(nil, Vector3.new(_btThickness, _btThickness, d/2),
                            CFrame.new(midP2, cur) * CFrame.new(0,0,-d/4), col)

                    elseif _btMode == "Stars" then
                        _swirlStep = _swirlStep + d
                        if _swirlStep >= 1.0 then
                            _swirlStep = 0
                            local starAngles = {0, 72, 144, 216, 288}
                            local r = _btThickness * 1.5
                            for _, ang in ipairs(starAngles) do
                                local rad = math.rad(ang)
                                local sp = cur + Vector3.new(math.cos(rad)*r, math.sin(rad)*r, 0)
                                _btSpawnSphere(sp, _btThickness * 0.4, col)
                            end
                        end

                    elseif _btMode == "Rainbow Laser" then
                        local rCol = Color3.fromHSV((_swirlStep % 1), 1, 1)
                        _swirlStep = _swirlStep + 0.05
                        _btSpawnPart(nil,
                            Vector3.new(_btThickness, _btThickness, d),
                            CFrame.new(lastPos, cur) * CFrame.new(0, 0, -d/2),
                            rCol)
                    end
                end
                lastPos = cur
            end)
        end

        workspace.DescendantAdded:Connect(function(obj)
            if obj:IsDescendantOf(ReplicatedStorage) then return end
            task.wait()
            if not _btEnabled then return end
            for _,name in ipairs(_btNames) do if obj.Name==name then _btMakeTracer(obj); return end end
            if obj.Name=="Arrow" and not _btIsLocalArrow(obj) then _btMakeTracer(obj) end
        end)

        local BtBox = Tabs.Visuals:AddLeftGroupbox('bullet tracer')
        BtBox:AddToggle('BulletTracersEnabled',{Text='enable bullet tracer',Default=false,Callback=function(v) _btEnabled=v end}):AddColorPicker('BulletTracerColor',{Default=Color3.fromRGB(255, 255, 255),Callback=function(v) if not _btRainbow then _btColor=v end end})
        BtBox:AddDropdown('BulletTracerMode',{Text='mode',Values={"Laser","Swirl","Hearts","Dots","Zigzag","Stars","Rainbow Laser"},Default=1,Callback=function(v) _btMode=v end})
        BtBox:AddToggle('BulletTracerRainbow',{Text='rainbow',Default=false,Callback=function(v) _btRainbow=v end})
        BtBox:AddSlider('BulletTracerThick',{Text='thickness',Default=1,Min=1,Max=10,Rounding=0, Callback=function(v) _btThickness=v/10 end})
        BtBox:AddSlider('BulletTracerLife',{Text='lifetime ',Default=15,Min=5,Max=50,Rounding=0, Callback=function(v) _btLifetime=v/10 end})
    end

    do
        local HudBox  = Tabs.Visuals:AddRightGroupbox('crosshair')
        HudBox:AddToggle('CrosshairEnabled',{Text='crosshair',Default=false,Callback=function(v) S.CrosshairEnabled=v; SetCrosshair(v) end}):AddColorPicker('CrosshairColor',{Default=Color3.fromRGB(255,255,255),Callback=function(v) S.CrosshairColor=v end})
        HudBox:AddSlider('CrosshairThickness',{Text='thickness',Default=1,Min=1,Max=8,Rounding=0, Callback=function(v) S.CrosshairThickness=v end})
        HudBox:AddSlider('CrosshairLength',{Text='length',Default=8,Min=2,Max=40,Rounding=0, Callback=function(v) S.CrosshairLength=v end})
        HudBox:AddToggle('CrosshairSpin',{Text='spin',Default=false,Callback=function(v) S.CrosshairSpin=v end})
        HudBox:AddSlider('CrosshairSpinSpeed',{Text='spin speed',Default=2,Min=1,Max=20,Rounding=0, Callback=function(v) S.CrosshairSpinSpeed=v end})
    end

    do
        local ResBox = Tabs.Visuals:AddLeftGroupbox('resolution')

        local _resEnabled = false
        local _resValue   = 0.65
        local _resConn    = nil

        local function _startRes()
            if _resConn then _resConn:Disconnect(); _resConn = nil end
            if getgenv().Resolution == nil then
                getgenv().Resolution = { [".gg/scripters"] = _resValue }
            else
                getgenv().Resolution[".gg/scripters"] = _resValue
            end
            if getgenv().gg_scripters == nil then
                _resConn = game:GetService("RunService").RenderStepped:Connect(function()
                    if not _resEnabled then return end
                    local cam = workspace.CurrentCamera
                    if cam then
                        local v = getgenv().Resolution[".gg/scripters"]
                        cam.CFrame = cam.CFrame * CFrame.new(0,0,0, 1,0,0, 0,v,0, 0,0,1)
                    end
                end)
                getgenv().gg_scripters = "Aori0001"
            end
        end

        local function _stopRes()
            if _resConn then _resConn:Disconnect(); _resConn = nil end
        end

        ResBox:AddToggle('ResolutionEnabled', {Text='resolution changer', Default=false,
            Callback=function(v)
                _resEnabled = v
                if v then _startRes() else _stopRes() end
            end})
        ResBox:AddSlider('ResolutionValue', {Text='resolution', Default=65, Min=10, Max=100,
            Rounding=0, Callback=function(v)
                _resValue = v / 100
                if getgenv().Resolution then
                    getgenv().Resolution[".gg/scripters"] = _resValue
                end
            end})
    end

    do
        local HmBox = Tabs.Visuals:AddRightGroupbox('hit marker')
        HmBox:AddToggle('HitMarkerEnabled', {Text='enable hit marker', Default=false,
            Callback=function(v)
                _hmEnabled = v
            end}):AddColorPicker('HitMarkerColor', {Default=Color3.fromRGB(255, 255, 255),
            Callback=function(v)
                HitMarker.color = v
            end})
        HmBox:AddSlider('HitMarkerSize', {Text='size', Default=6, Min=1, Max=20, Rounding=0,
            Callback=function(v)
                HitMarker.size = v
            end})
    end

    do
        -- Per-type ESP settings: enemy / bot / team each get independent toggles + render dist
        Esp.types = {
            enemy = { enabled=false, box=false, name=false, dist=false, weapon=false, vischeck=false, renderDist=2000 },
            bot   = { enabled=false, box=false, name=false, dist=false, weapon=false, vischeck=false, renderDist=2000 },
            team  = { enabled=false, box=false, name=false, dist=false, weapon=false, vischeck=false, renderDist=2000 },
        }

        -- entity esp tabbox (Enemy / Bot / Team)
        local ESPTabBox = Tabs.ESP:AddLeftTabbox()
        local EnemyTab  = ESPTabBox:AddTab("Enemy")
        local BotTab    = ESPTabBox:AddTab("Bot")
        local TeamTab   = ESPTabBox:AddTab("Team")

        local function _buildEspTab(tab, espKey, enableKey)
            tab:AddToggle(enableKey, {
                Text = 'enable ' .. espKey .. ' esp',
                Default = false,
                Callback = function(v)
                    Esp.types[espKey].enabled = v
                    local any = false
                    for _, t in pairs(Esp.types) do if t.enabled then any = true; break end end
                    Esp.settings.enabled = any
                end,
            })
            tab:AddToggle(enableKey..'Box', {
                Text = 'box', Default = false,
                Callback = function(v) Esp.types[espKey].box = v end,
            })
            tab:AddToggle(enableKey..'Name', {
                Text = 'name', Default = false,
                Callback = function(v) Esp.types[espKey].name = v end,
            })
            tab:AddToggle(enableKey..'Dist', {
                Text = 'distance', Default = false,
                Callback = function(v) Esp.types[espKey].dist = v end,
            })
            tab:AddToggle(enableKey..'Weapon', {
                Text = 'weapon', Default = false,
                Callback = function(v) Esp.types[espKey].weapon = v end,
            })
            tab:AddToggle(enableKey..'Vischeck', {
                Text = 'visible check bar', Default = false,
                Callback = function(v) Esp.types[espKey].vischeck = v end,
            })
            tab:AddSlider(enableKey..'Rdist', {
                Text = 'render distance', Default = 2000, Min = 50, Max = 10000, Rounding = 0,
                Callback = function(v) Esp.types[espKey].renderDist = v end,
            })
        end

        _buildEspTab(EnemyTab, 'enemy', 'EspEnabled')
        _buildEspTab(BotTab,   'bot',   'BotEspEnabled')
        _buildEspTab(TeamTab,  'team',  'TeamEspEnabled')

    do
        local _pcEnabled      = false
        local _pcOutlineColor = Color3.fromRGB(255, 255, 255)
        local _pcFillColor    = Color3.fromRGB(255, 255, 255)
        local _pcFillTrans    = 0.5
        local _pcOutlineTrans = 0
        local _pcRainbow      = false
        local _pcRainbowHue   = 0
        local _pcDepth        = Enum.HighlightDepthMode.AlwaysOnTop

        local _CORE_PARTS = {
            "Head",
            "UpperTorso","LowerTorso","Torso","Middle",
            "LeftUpperArm","LeftLowerArm","LeftHand",
            "RightUpperArm","RightLowerArm","RightHand",
            "LeftUpperLeg","LeftLowerLeg","LeftFoot",
            "RightUpperLeg","RightLowerLeg","RightFoot",
        }

        local _pcFolder = Instance.new("Folder")
        _pcFolder.Name = "TH_PartChams"
        pcall(function() _pcFolder.Parent = CoreGui end)
        if not _pcFolder.Parent then
            _pcFolder.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        end

        local _pcData = {}

        local function _removePlayer(model)
            local d = _pcData[model]
            if not d then return end
            for _, hl in pairs(d) do pcall(function() hl:Destroy() end) end
            _pcData[model] = nil
        end

        local function _hidePlayer(model)
            local d = _pcData[model]
            if not d then return end
            for _, hl in pairs(d) do hl.Enabled = false end
        end

        local function _makeHL(part)
            local hl = Instance.new("Highlight")
            hl.Adornee             = part
            hl.FillColor           = _pcFillColor
            hl.FillTransparency    = _pcFillTrans
            hl.OutlineColor        = _pcOutlineColor
            hl.OutlineTransparency = _pcOutlineTrans
            hl.DepthMode           = _pcDepth
            hl.Enabled             = false
            hl.Parent              = _pcFolder
            return hl
        end

        workspace.ChildRemoved:Connect(function(obj)
            if _pcData[obj] then _removePlayer(obj) end
        end)

        local _pcHBThrottle = 0
        RunService.Heartbeat:Connect(function(dt)
            if _pcRainbow then
                _pcRainbowHue = (_pcRainbowHue + dt * 0.4) % 1
                local col = Color3.fromHSV(_pcRainbowHue, 1, 1)
                _pcFillColor    = col
                _pcOutlineColor = col

                for _, d in pairs(_pcData) do
                    for _, hl in pairs(d) do
                        if hl and hl.Parent then
                            hl.FillColor    = col
                            hl.OutlineColor = col
                        end
                    end
                end
            end

            _pcHBThrottle = _pcHBThrottle + dt
            if _pcHBThrottle < 0.05 then return end
            _pcHBThrottle = 0

            if not _pcEnabled then
                for model, d in pairs(_pcData) do
                    for _, hl in pairs(d) do hl.Enabled = false end
                end
                return
            end

            local myIgn = GetIgnoreFolder()
            local myChar = myIgn and myIgn:FindFirstChild("LocalCharacter")

            for model in pairs(validCharacters) do
                if not model or not model.Parent then continue end
                if model == myChar or model == LocalPlayer.Character then continue end
                if _isSleeper(model) or _isDead(model) then

                    local d = _pcData[model]
                    if d then for _, hl in pairs(d) do hl.Enabled = false end end
                    continue
                end

                if not _pcData[model] then _pcData[model] = {} end
                local d = _pcData[model]
                for _, name in ipairs(_CORE_PARTS) do
                    local part = model:FindFirstChild(name)
                    if part and part:IsA("BasePart") then
                        if not d[name] then
                            d[name] = _makeHL(part)
                        elseif d[name].Adornee ~= part then
                            d[name].Adornee = part
                        end
                        local hl = d[name]

                        if name == "Head" and _saSnapTarget == model then
                            hl.Enabled = false
                        else
                            hl.Enabled             = true
                            hl.FillColor           = _pcFillColor
                            hl.FillTransparency    = _pcFillTrans
                            hl.OutlineColor        = _pcOutlineColor
                            hl.OutlineTransparency = _pcOutlineTrans
                            hl.DepthMode           = _pcDepth
                        end
                    elseif d[name] then
                        d[name].Enabled = false
                    end
                end
            end

            for model, d in pairs(_pcData) do
                if not validCharacters[model] then
                    for _, hl in pairs(d) do pcall(function() hl:Destroy() end) end
                    _pcData[model] = nil
                end
            end
        end)

        local PlayerChamsBox = Tabs.ESP:AddRightGroupbox('player chams')

        PlayerChamsBox:AddToggle('PlayerChamsEnabled', {
            Text = 'enable player chams', Default = false,
            Callback = function(v)
                _pcEnabled = v
                if not v then
                    for model, d in pairs(_pcData) do
                        for _, hl in pairs(d) do hl.Enabled = false end
                    end
                end
            end
        })
        PlayerChamsBox:AddToggle('PlayerChamsRainbow', {
            Text = 'rainbow', Default = false,
            Callback = function(v)
                _pcRainbow = v
                if not v then
                    _pcFillColor    = Color3.fromRGB(255, 255, 255)
                    _pcOutlineColor = Color3.fromRGB(255, 255, 255)
                end
            end
        })
        PlayerChamsBox:AddToggle('PlayerChamsOutlineToggle', {
            Text = 'outline color', Default = false,
            Callback = function(v) end
        }):AddColorPicker('PlayerChamsOutlineCol', { Default = Color3.fromRGB(255, 255, 255),
            Callback = function(v)
                _pcOutlineColor = v
            end
        })
        PlayerChamsBox:AddToggle('PlayerChamsFillToggle', {
            Text = 'fill color', Default = false,
            Callback = function(v) end
        }):AddColorPicker('PlayerChamsFillCol', { Default = Color3.fromRGB(255, 255, 255),
            Callback = function(v)
                _pcFillColor = v
            end
        })
        PlayerChamsBox:AddSlider('PlayerChamsFillTrans', {
            Text = 'fill transparency', Default = 5, Min = 0, Max = 10, Rounding = 0,
            Callback = function(v)
                _pcFillTrans = v / 10
            end
        })
        PlayerChamsBox:AddSlider('PlayerChamsOutlineTrans', {
            Text = 'outline transparency', Default = 0, Min = 0, Max = 10, Rounding = 0,
            Callback = function(v)
                _pcOutlineTrans = v / 10
            end
        })

    end

    do
        local _vtEnabled       = false
        local _vtColor         = Color3.fromRGB(255, 255, 255)
        local _vtThickness     = 1
        local _vtTransparency  = 1
        local _vtLength        = 15
        local _vtAutoThickness = true
        local _vtLines         = {} -- keyed by model

        local function _vtGetMyRoot()
            local ign = GetIgnoreFolder()
            local lc  = ign and ign:FindFirstChild("LocalCharacter")
            if lc then return lc:FindFirstChild("Middle") or lc:FindFirstChild("HumanoidRootPart") end
            if LocalPlayer.Character then return LocalPlayer.Character:FindFirstChild("HumanoidRootPart") end
            return nil
        end

        local function _vtRemoveModel(model)
            local d = _vtLines[model]
            if d then pcall(function() d.line:Remove() end) end
            _vtLines[model] = nil
        end

        local function _vtAddModel(model)
            local ign    = GetIgnoreFolder()
            local myChar = ign and ign:FindFirstChild("LocalCharacter")
            if model == myChar or model == LocalPlayer.Character then return end
            if _vtLines[model] then return end

            local line = Drawing.new("Line")
            line.Visible      = false
            line.Color        = _vtColor
            line.Thickness    = _vtThickness
            line.Transparency = _vtTransparency
            _vtLines[model] = { line = line }
        end

        local function _vtEnableAll()
            for model in pairs(validCharacters) do _vtAddModel(model) end
        end

        local function _vtDisableAll()
            for model in pairs(_vtLines) do
                local d = _vtLines[model]
                if d then pcall(function() d.line:Remove() end) end
            end
            _vtLines = {}
        end

        -- single RenderStepped loop over all models
        RunService.RenderStepped:Connect(function()
            if not _vtEnabled then
                for _, d in pairs(_vtLines) do
                    if d.line.Visible then d.line.Visible = false end
                end
                return
            end

            local cam    = workspace.CurrentCamera
            if not cam then return end
            local myRoot = _vtGetMyRoot()
            local ign    = GetIgnoreFolder()
            local myChar = ign and ign:FindFirstChild("LocalCharacter")

            -- add any new validCharacters we haven't seen yet
            for model in pairs(validCharacters) do
                if model ~= myChar and model ~= LocalPlayer.Character then
                    if not _vtLines[model] then _vtAddModel(model) end
                end
            end

            for model, d in pairs(_vtLines) do
                local line = d.line
                if not model or not model.Parent or not validCharacters[model] then
                    pcall(function() line:Remove() end)
                    _vtLines[model] = nil
                    continue
                end

                -- skip sleepers
                local lt = model:FindFirstChild("LowerTorso")
                if lt then
                    local rr = lt:FindFirstChild("RootRig")
                    if rr then
                        local ok, angle = pcall(function() return rr.CurrentAngle end)
                        if ok and type(angle) == "number" and angle ~= 0 then
                            line.Visible = false; continue
                        end
                    end
                end

                local head = model:FindFirstChild("Head") or model:FindFirstChild("Top")
                if not head then line.Visible = false; continue end

                local headSP, onScreen = cam:WorldToViewportPoint(head.Position)
                if not onScreen then line.Visible = false; continue end

                if _vtAutoThickness and myRoot then
                    local dist = (myRoot.Position - head.Position).Magnitude
                    line.Thickness = math.clamp(1 / math.max(dist, 1) * 100, 0.1, 3)
                else
                    line.Thickness = _vtThickness
                end

                local offsetCF = CFrame.new(0, 0, -_vtLength)
                local found = false
                for _ = 1, 40 do
                    local dir = head.CFrame:ToWorldSpace(offsetCF)
                    offsetCF = offsetCF * CFrame.new(0, 0, 0.3)
                    local dirSP, vis = cam:WorldToViewportPoint(Vector3.new(dir.X, dir.Y, dir.Z))
                    if vis then
                        line.From        = Vector2.new(headSP.X, headSP.Y)
                        line.To          = Vector2.new(dirSP.X, dirSP.Y)
                        line.Color       = _vtColor
                        line.Transparency = _vtTransparency
                        line.Visible     = true
                        found = true
                        break
                    end
                end
                if not found then line.Visible = false end
            end
        end)

        local VtBox = Tabs.ESP:AddLeftGroupbox('view tracers')
        VtBox:AddToggle('ViewTracerEnabled', {Text='enable view tracers', Default=false,
            Callback=function(v)
                _vtEnabled = v
                if v then _vtEnableAll() else _vtDisableAll() end
            end}):AddColorPicker('ViewTracerColor', {Default=Color3.fromRGB(255,255,255),
            Callback=function(v) _vtColor = v end})
        VtBox:AddToggle('ViewTracerAutoThick', {Text='auto thickness', Default=true,
            Callback=function(v) _vtAutoThickness = v end})
        VtBox:AddSlider('ViewTracerThickness', {Text='thickness', Default=1, Min=1, Max=10, Rounding=0,
            Callback=function(v) _vtThickness = v end})
        VtBox:AddSlider('ViewTracerLength', {Text='length (studs)', Default=15, Min=5, Max=60, Rounding=0,
            Callback=function(v) _vtLength = v end})
        VtBox:AddSlider('ViewTracerTransparency', {Text='transparency', Default=10, Min=1, Max=10, Rounding=0,
            Callback=function(v) _vtTransparency = v / 10 end})
    end

    do
        local _skelLib     = nil
        local _skelEnabled = false
        local _skelColor   = Color3.fromRGB(255, 255, 255)
        local _skelList    = {}
        local _skelPAConn  = nil

        local function _skelApplyColor(col)
            for _, sk in ipairs(_skelList) do
                pcall(function() sk.Color = col end)
                pcall(function() sk:SetColor(col) end)
                if type(sk) == "table" and sk.Lines then
                    for _, l in ipairs(sk.Lines) do
                        pcall(function() l.Color = col end)
                    end
                end
            end
        end

        local function _skelSetVisible(state)
            for _, sk in ipairs(_skelList) do
                pcall(function() sk.Enabled = state end)
                pcall(function() sk:SetEnabled(state) end)
                if type(sk) == "table" and sk.Lines then
                    for _, l in ipairs(sk.Lines) do
                        pcall(function() l.Visible = state end)
                    end
                end
            end
        end

        local function _skelEnable()
            if not _skelLib then
                local ok, lib = pcall(function()
                    return loadstring(game:HttpGet(
                        "https://raw.githubusercontent.com/Blissful4992/ESPs/main/UniversalSkeleton.lua"
                    ))()
                end)
                if not ok or not lib then return end
                _skelLib = lib
            end

            _skelList = {}
            for _, plr in next, game.Players:GetPlayers() do
                if plr ~= LocalPlayer then
                    local char = GetTridentChar(plr)
                    if char then
                        local sk = _skelLib:NewSkeleton(char, true)
                        if sk then
                            table.insert(_skelList, sk)
                            pcall(function() sk.Color = _skelColor end)
                            pcall(function() sk:SetColor(_skelColor) end)
                        end
                    end
                end
            end

            if not _skelPAConn then
                _skelPAConn = game.Players.PlayerAdded:Connect(function(plr)
                    if not _skelEnabled or not _skelLib then return end
                    task.wait(2)
                    local char = GetTridentChar(plr)
                    if char then
                        local sk = _skelLib:NewSkeleton(char, true)
                        if sk then
                            table.insert(_skelList, sk)
                            pcall(function() sk.Color = _skelColor end)
                            pcall(function() sk:SetColor(_skelColor) end)
                        end
                    end
                end)
            end
        end

        local function _skelDisable()
            _skelSetVisible(false)
        end

        -- skeleton esp groupbox removed
    end

        local VehicleEspBox = Tabs.ESP:AddRightGroupbox('vehicle esp')
        local _boatEspEnabled=false; local _boatEspObjs={}
        local _heliEspEnabled=false; local _heliEspConns={}
        local function _getCam()
            local c = workspace.CurrentCamera
            return (c and c:IsA("Camera")) and c or nil
        end

        local function _makeLbl(color)
            local lbl=Drawing.new("Text"); lbl.Size=10; lbl.Center=true; lbl.Outline=true; lbl.Color=color; lbl.Visible=false; lbl.Transparency=1; return lbl
        end

        local _boatEspColor  = Color3.fromRGB(0, 150, 255)
        local _carEspColor   = Color3.fromRGB(255, 0, 0)
        local _atvEspColor   = Color3.fromRGB(255, 182, 210)
        local _heliEspColor  = Color3.fromRGB(138, 43, 226)
        local _totemEspColor = Color3.fromRGB(255, 200, 0)

        local function _addBoatEsp(model)
            if not model:IsA("Model") or not model:FindFirstChild("Hull") then return end
            local lbl=_makeLbl(_boatEspColor)
            local hull=model:FindFirstChild("Hull")

            table.insert(_boatEspObjs,{lbl=lbl,model=model,hull=hull})
        end

        VehicleEspBox:AddToggle('BoatEspEnabled',{Text='boat esp',Default=false,Callback=function(v)
            _boatEspEnabled=v
            for _,e in ipairs(_boatEspObjs) do e.lbl:Remove() end
            _boatEspObjs={}
            if not v then return end
            for _,obj in ipairs(workspace:GetChildren()) do _addBoatEsp(obj) end
            workspace.ChildAdded:Connect(function(obj) if _boatEspEnabled then task.wait(0.3); _addBoatEsp(obj) end end)
        end}):AddColorPicker('BoatEspColor',{Default=Color3.fromRGB(0,150,255),Callback=function(v) _boatEspColor=v end})

        local _carEspEnabled = false
        local _carEspObjs = {}
        local _carEspCadrs = 0
        local function _clearCarEsp()
            for _, text in pairs(_carEspObjs) do
                if text then text.Visible = false end
            end
        end
        VehicleEspBox:AddToggle('CarEspEnabled',{Text='car esp',Default=false,Callback=function(v)
            _carEspEnabled = v
            if not v then
                for _, e in pairs(_carEspObjs) do
                    if e.lbl then pcall(function() e.lbl:Remove() end) end
                end
                _carEspObjs = {}
            end
        end}):AddColorPicker('CarEspColor',{Default=Color3.fromRGB(255,0,0),Callback=function(v) _carEspColor=v end})

        local _atvEspEnabled = false
        local _atvEspObjs = {}
        local _atvEspCadrs = 0
        VehicleEspBox:AddToggle('AtvEspEnabled', {Text='atv esp', Default=false, Callback=function(v)
            _atvEspEnabled = v
            if not v then
                for _, e in pairs(_atvEspObjs) do
                    if e.lbl then pcall(function() e.lbl:Remove() end) end
                end
                _atvEspObjs = {}
            end
        end}):AddColorPicker('AtvEspColor',{Default=Color3.fromRGB(255,182,210),Callback=function(v) _atvEspColor=v end})

        VehicleEspBox:AddToggle('HeliEspEnabled',{Text='helicopter esp',Default=false,Callback=function(v)
            _heliEspEnabled=v
            if v then
                local function makeHeliLbl(model)
                    local part=model:FindFirstChild("HeadLockPart"); if not part then return end
                    local lbl=_makeLbl(_heliEspColor)
                    table.insert(_heliEspConns,{lbl=lbl,part=part})
                end
                for _,obj in ipairs(workspace:GetChildren()) do if obj:IsA("Model") and obj:FindFirstChild("HeadLockPart") then makeHeliLbl(obj) end end
                workspace.ChildAdded:Connect(function(obj) if _heliEspEnabled and obj:IsA("Model") then task.wait(0.5); if obj:FindFirstChild("HeadLockPart") then makeHeliLbl(obj) end end end)
            else
                for _,e in ipairs(_heliEspConns) do e.lbl:Remove() end; _heliEspConns={}
            end
        end}):AddColorPicker('HeliEspColor',{Default=Color3.fromRGB(138,43,226),Callback=function(v) _heliEspColor=v end})

        local _totemEspEnabled = false
        local _totemEspObjs = {}

        local _totemPartName = nil
        pcall(function()
            local prefab = game:GetService("ReplicatedStorage").Shared.items["place downs"].ClaimTotemItem.Image.ClaimTotem
            local state = prefab:FindFirstChild("State")
            if state and state:IsA("BasePart") then
                _totemPartName = state.Name
            end
        end)

        local function _addTotemEsp(obj)
            if not obj:IsA("BasePart") then return end
            local n = obj.Name:lower()
            if not (n:find("totem") or n:find("claim") or (_totemPartName and obj.Name == _totemPartName)) then return end
            for _, e in ipairs(_totemEspObjs) do
                if e.part == obj then return end
            end
            local lbl = Drawing.new("Text")
            lbl.Size = 10; lbl.Center = true; lbl.Font = Drawing.Fonts.Monospace
            lbl.Outline = true; lbl.OutlineColor = Color3.new(0,0,0)
            lbl.Color = _totemEspColor; lbl.Visible = false; lbl.Transparency = 1
            table.insert(_totemEspObjs, {part=obj, lbl=lbl})
        end

        local WorldEspBox = Tabs.ESP:AddRightGroupbox('world esp')

        WorldEspBox:AddToggle('TotemEspEnabled',{Text='claim totem esp',Default=false,Callback=function(v)
            _totemEspEnabled = v
            for _,e in ipairs(_totemEspObjs) do e.lbl:Remove() end
            _totemEspObjs = {}
            if not v then return end
            for _,obj in ipairs(workspace:GetDescendants()) do
                _addTotemEsp(obj)
            end
            workspace.DescendantAdded:Connect(function(obj)
                if _totemEspEnabled then
                    task.wait(0.3)
                    _addTotemEsp(obj)
                end
            end)
        end}):AddColorPicker('TotemEspColor',{Default=Color3.fromRGB(255,200,0),Callback=function(v) _totemEspColor=v end})

        WorldEspBox:AddToggle('BagEspEnabled',{Text='backpack esp',Default=false,Callback=function(v) S.BagEspEnabled=v end}):AddColorPicker('BagEspColor',{Default=Color3.fromRGB(0,200,80),Callback=function(v) _BAG_ESP_COLOR=v end})


        RunService.RenderStepped:Connect(function()
            local cam = _getCam(); if not cam then return end
            local camPos = cam.CFrame.Position

            if _boatEspEnabled then
                for i = #_boatEspObjs, 1, -1 do
                    local e = _boatEspObjs[i]
                    if not e.model or not e.model.Parent then
                        e.lbl:Remove()
                        table.remove(_boatEspObjs, i); continue
                    end
                    local hull = e.model:FindFirstChild("Hull") or e.model:FindFirstChildOfClass("BasePart")
                    if hull then
                        local hullPos = hull:GetRenderCFrame().Position
                        local dist = (camPos - hullPos).Magnitude
                        if dist > 2000 then e.lbl.Visible = false; continue end
                        local ok,vp = pcall(function() return cam:WorldToViewportPoint(hullPos+Vector3.new(0,3,0)) end)
                        if ok and vp and vp.Z > 0 then
                            e.lbl.Position = Vector2.new(vp.X, vp.Y)
                            e.lbl.Text = string.format("boat [%.0f]", dist)
                            e.lbl.Color = _boatEspColor
                            e.lbl.Size = 10; e.lbl.Visible = true
                        else e.lbl.Visible = false end
                    else e.lbl.Visible = false end
                end
            else
                for _,e in ipairs(_boatEspObjs) do e.lbl.Visible = false end
            end

            if _carEspEnabled then

                _carEspCadrs = _carEspCadrs + 1
                if _carEspCadrs >= 6 then
                    _carEspCadrs = 0
                    local seen = {}
                    for _, obj in ipairs(workspace:GetChildren()) do
                        local _carBody = obj:FindFirstChild("Body")
                        local _carBodySize = _carBody and _carBody:IsA("BasePart") and math.abs(_carBody.Size.X - 7.76) < 0.1
                        if obj:IsA("Model") and not _carBodySize and (obj:FindFirstChild("FRWheel") or obj:FindFirstChild("FLWheel")) and (obj:FindFirstChild("Frame") or _carBody) then
                            seen[obj] = true
                            if not _carEspObjs[obj] then
                                local lbl = Drawing.new("Text")
                                lbl.Size = 10
                                lbl.Center = true
                                lbl.Font = Drawing.Fonts.Monospace
                                lbl.Outline = true
                                lbl.OutlineColor = Color3.new(0, 0, 0)
                                lbl.Color = _carEspColor
                                lbl.Visible = false
                                _carEspObjs[obj] = { lbl = lbl, part = obj:FindFirstChild("Frame") or obj:FindFirstChild("Body") }
                            end
                        end
                    end

                    for obj, e in pairs(_carEspObjs) do
                        if not seen[obj] then
                            pcall(function() e.lbl:Remove() end)
                            _carEspObjs[obj] = nil
                        end
                    end
                end

                for obj, e in pairs(_carEspObjs) do
                    local part = e.part
                    if part and part.Parent then
                        local partPos = part:GetRenderCFrame().Position
                        local dist = (camPos - partPos).Magnitude
                        if dist > 2000 then e.lbl.Visible = false; continue end
                        local ok, vp = pcall(function() return cam:WorldToViewportPoint(partPos + Vector3.new(0, 3, 0)) end)
                        if ok and vp and vp.Z > 0 then
                            e.lbl.Position = Vector2.new(vp.X, vp.Y)
                            e.lbl.Text = string.format("car [%.0f]", dist)
                            e.lbl.Color = _carEspColor
                            e.lbl.Visible = true
                        else
                            e.lbl.Visible = false
                        end
                    else
                        e.lbl.Visible = false
                    end
                end
            else
                for _, e in pairs(_carEspObjs) do
                    if e.lbl then e.lbl.Visible = false end
                end
            end

            if _atvEspEnabled then
                _atvEspCadrs = _atvEspCadrs + 1
                if _atvEspCadrs >= 3 then
                    _atvEspCadrs = 0
                    local seen = {}
                    for _, obj in ipairs(workspace:GetChildren()) do
                        local _atvBody = obj:FindFirstChild("Body")
                        local _atvBodySize = _atvBody and _atvBody:IsA("BasePart") and math.abs(_atvBody.Size.X - 7.76) < 0.1
                        if obj:IsA("Model") and _atvBodySize
                            and (obj:FindFirstChild("FRWheel") or obj:FindFirstChild("FLWheel"))
                            and _atvBody then
                            seen[obj] = true
                            if not _atvEspObjs[obj] then
                                local lbl = Drawing.new("Text")
                                lbl.Size = 10
                                lbl.Center = true
                                lbl.Font = Drawing.Fonts.Monospace
                                lbl.Outline = true
                                lbl.OutlineColor = Color3.new(0, 0, 0)
                                lbl.Color = _atvEspColor
                                lbl.Visible = false
                                _atvEspObjs[obj] = {
                                    lbl  = lbl,
                                    part = _atvBody
                                }
                            end
                        end
                    end
                    for obj, e in pairs(_atvEspObjs) do
                        if not seen[obj] then
                            pcall(function() e.lbl:Remove() end)
                            _atvEspObjs[obj] = nil
                        end
                    end
                end
                for obj, e in pairs(_atvEspObjs) do
                    local part = e.part
                    if part and part.Parent then
                        local partPos = part:GetRenderCFrame().Position
                        local dist = (camPos - partPos).Magnitude
                        if dist > 2000 then e.lbl.Visible = false; continue end
                        local ok, vp = pcall(function()
                            return cam:WorldToViewportPoint(partPos + Vector3.new(0, 3, 0))
                        end)
                        if ok and vp and vp.Z > 0 then
                            e.lbl.Position = Vector2.new(vp.X, vp.Y)
                            e.lbl.Text = string.format("atv [%.0f]", dist)
                            e.lbl.Color = _atvEspColor
                            e.lbl.Visible = true
                        else
                            e.lbl.Visible = false
                        end
                    else
                        e.lbl.Visible = false
                    end
                end
            else
                for _, e in pairs(_atvEspObjs) do
                    if e.lbl then e.lbl.Visible = false end
                end
            end

            if _heliEspEnabled then
                for i = #_heliEspConns, 1, -1 do
                    local e = _heliEspConns[i]
                    if not e.part or not e.part.Parent then
                        e.lbl:Remove(); table.remove(_heliEspConns, i); continue
                    end
                    local ok,vp = pcall(function() return cam:WorldToViewportPoint(e.part.Position+Vector3.new(0,3,0)) end)
                    local dist = (camPos-e.part.Position).Magnitude
                    if dist > 2000 then e.lbl.Visible = false; continue end
                    if ok and vp and vp.Z > 0 then
                        e.lbl.Position = Vector2.new(vp.X, vp.Y)
                        e.lbl.Text = string.format("heli [%.0f]", dist)
                        e.lbl.Color = _heliEspColor
                        e.lbl.Size = 10; e.lbl.Visible = true
                    else e.lbl.Visible = false end
                end
            else
                for _,e in ipairs(_heliEspConns) do e.lbl.Visible = false end
            end

            if _totemEspEnabled then
                for i = #_totemEspObjs, 1, -1 do
                    local e = _totemEspObjs[i]
                    if not e.part or not e.part.Parent then
                        e.lbl:Remove(); table.remove(_totemEspObjs, i); continue
                    end
                    local dist = (camPos - e.part.Position).Magnitude
                    if dist > 1000 then e.lbl.Visible = false; continue end
                    local ok,vp = pcall(function() return cam:WorldToViewportPoint(e.part.Position) end)
                    if ok and vp and vp.Z > 0 then
                        e.lbl.Position = Vector2.new(vp.X, vp.Y)
                        e.lbl.Text = string.format("claim totem [%.0f]", dist)
                        e.lbl.Color = _totemEspColor
                        e.lbl.Size = 10; e.lbl.Visible = true
                    else e.lbl.Visible = false end
                end
            else
                for _,e in ipairs(_totemEspObjs) do e.lbl.Visible = false end
            end

        end)

    end

    local _LN = { enabled = false, strength = 5 }
    local _lnNeck = nil
    local _lnOrigCF = nil

    local function _lnGetNeck()
        local ok, result = pcall(function()
            local const = workspace:FindFirstChild("Const")
            local ignore = const and const:FindFirstChild("Ignore")
            local char = ignore and ignore:FindFirstChild("LocalCharacter")
            if not char then return nil end
            local top = char:FindFirstChild("Top")
            return top and top:FindFirstChild("Prism1")
        end)
        return ok and result or nil
    end

    _lnNeck   = _lnGetNeck()
    _lnOrigCF = _lnNeck and _lnNeck.CFrame

    local function _lnApply(state)
        if not _lnNeck then _lnNeck = _lnGetNeck(); _lnOrigCF = _lnNeck and _lnNeck.CFrame end
        if not _lnNeck or not _lnOrigCF then return end
        _lnNeck.CFrame = state
            and CFrame.new(_lnOrigCF.Position - Vector3.new(0, _LN.strength, 0)) * (_lnOrigCF - _lnOrigCF.Position)
            or _lnOrigCF
    end

    do
        local LightBox = Tabs.World:AddLeftGroupbox('lighting')
        local SkyBox   = Tabs.World:AddRightGroupbox('skybox')
        local PerfBox  = Tabs.World:AddRightGroupbox('performance')

        local _isSwimHooked = false
        UtilityBox:AddToggle('ShootInWater', {Text='equip gun in water', Default=false,
            Callback=function(v)
                if v and not _isSwimHooked then
                    pcall(function()
                        local classes = getrenv()._G.classes
                        local char = classes.Character
                        hookfunction(char.IsSwimming, newcclosure(function(...) return false end))
                        _isSwimHooked = true
                    end)
                end
            end})

        local _timeChangerEnabled = false
        local _timeChangerValue   = math.round(Lighting.ClockTime)
        RunService.Heartbeat:Connect(function()
            if _timeChangerEnabled then
                Lighting.ClockTime = _timeChangerValue
            end
        end)
        LightBox:AddToggle('TimeChangerEnabled',{Text='time changer',Default=false,Callback=function(v)
            _timeChangerEnabled = v
        end})
        LightBox:AddSlider('TimeChangerValue',{Text='time',Default=math.round(Lighting.ClockTime),Min=0,Max=24,Rounding=0,Callback=function(v)
            _timeChangerValue = v
        end})

        local _fovSettings = { fovEnabled = false, fovValue = 70 }

        LightBox:AddToggle('FovEnabled',{Text='fov changer',Default=false,Callback=function(v)
            _fovSettings.fovEnabled = v
            S.FovEnabled = v
            if not v then workspace.CurrentCamera.FieldOfView = 70 end
        end})
        LightBox:AddSlider('FovValue',{Text='fov',Default=70,Min=30,Max=120,Rounding=0, Callback=function(v)
            _fovSettings.fovValue = v
            S.FovValue = v
        end})

        RunService.RenderStepped:Connect(function()
            if _fovSettings.fovEnabled then
                workspace.CurrentCamera.FieldOfView = _fovSettings.fovValue
            end
        end)

        local _lnToggle = LightBox:AddToggle('LongNeckToggle', {Text='long neck', Default=false,
            Callback=function(v)
                _LN.enabled = v
                _lnApply(v)
            end})
        LightBox:AddSlider('LongNeckStrength', {
            Text='neck height', Default=5, Min=3, Max=6.5, Rounding=1,
            Callback=function(v)
                _LN.strength = v
                if _LN.enabled then _lnApply(true) end
            end
        })

        SkyBox:AddToggle('SkyboxEnabled',{Text='enable skybox',Default=false,Callback=function(v) S.SkyboxEnabled=v; _updateSkybox() end})
        SkyBox:AddDropdown('SkyboxChoice',{Values={'Purple Nebula','Minecraft','Night Sky','SpongeBob Sky','Purple Sky','Pink Sky','Red Sky','Fire Sky','Galaxy Sky','Space Sky','Moon Night Sky','Forest Sky','Tornado Sky','Purple Space Sky','Night Sky 2','Space Sky 2','Purple Night Sky','Black Mesa Sky','Nebula Sky','Full Night Sky','Black Hole Sky','Winter Sky'},Default=4,Text='select skybox',
            Callback=function(v) S.SkyboxChoice=v; if S.SkyboxEnabled then _updateSkybox() end end})

        PerfBox:AddToggle('RemoveClouds',{Text='remove clouds',Default=false,Callback=function(v) if v then local c=workspace.Terrain:FindFirstChildOfClass("Clouds"); if c then c:Destroy() end end end})
        PerfBox:AddToggle('RemoveLeaves',{Text='remove leaves',Default=false,Callback=function(v)
            if v then

                for _,obj in ipairs(workspace:GetDescendants()) do
                    if obj.Name=="Elm1_Leaves" or obj.Name=="Fir3_Leaves" or obj.Name=="Birch1_Leaves" or obj.Name=="Palm1_Leaves" then
                        pcall(function() obj:Destroy() end)
                    end
                end

                if not _leavesConn then
                    _leavesConn = workspace.DescendantAdded:Connect(function(obj)
                        if not S.RemoveLeaves then return end
                        if obj.Name=="Elm1_Leaves" or obj.Name=="Fir3_Leaves" or obj.Name=="Birch1_Leaves" or obj.Name=="Palm1_Leaves" then
                            pcall(function() obj:Destroy() end)
                        end
                    end)
                end
            else
                if _leavesConn then _leavesConn:Disconnect(); _leavesConn = nil end
            end
        end})
        PerfBox:AddToggle('RemoveGrass',{Text='remove grass',Default=false,Callback=function(v)
            if v then

                pcall(function()
                    local t = workspace:FindFirstChildOfClass("Terrain")
                    if t and sethiddenproperty then sethiddenproperty(t, "Decoration", false) end
                end)

                if not _grassConn then
                    _grassConn = RunService.Heartbeat:Connect(function()
                        if not S.RemoveGrass then return end
                        pcall(function()
                            local t = workspace:FindFirstChildOfClass("Terrain")
                            if t and sethiddenproperty then sethiddenproperty(t, "Decoration", false) end
                        end)
                    end)
                end
            else
                if _grassConn then _grassConn:Disconnect(); _grassConn = nil end
                pcall(function()
                    local t = workspace:FindFirstChildOfClass("Terrain")
                    if t and sethiddenproperty then sethiddenproperty(t, "Decoration", true) end
                end)
            end
        end})
        PerfBox:AddToggle('WaterOpt',{Text='water optimization',Default=false,Callback=function(v)
            if v then local t=workspace.Terrain; t.WaterColor=Color3.fromRGB(33,233,255); t.WaterTransparency=0.25; t.WaterReflectance=0; t.WaterWaveSize=0; t.WaterWaveSpeed=0 end
        end})

        PerfBox:AddToggle('FlatTextures',{Text='flat textures',Default=false,Callback=function(v)
            if v then
                for _,obj in ipairs(game:GetDescendants()) do
                    pcall(function()
                        if obj:IsA("Part") or obj:IsA("UnionOperation") or obj:IsA("BasePart") then obj.Material=Enum.Material.SmoothPlastic
                        elseif obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Fire") then obj.Enabled=false
                        elseif obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or obj:IsA("DepthOfFieldEffect") or obj:IsA("SunRaysEffect") then obj.Enabled=false
                        elseif obj:IsA("Decal") or obj:IsA("Texture") then obj.Texture="" end
                    end)
                end
            end
        end})

        local XrayBox = Tabs.World:AddLeftGroupbox('x-ray')
        local _xrayTransparency = 0.6
        XrayBox:AddToggle('XrayEnabled',{Text='x-ray',Default=false,Callback=function(v)
            S.XrayEnabled=v
            for _,obj in pairs(game:GetDescendants()) do
                if obj:FindFirstChild('Hitbox') then pcall(function() obj.Hitbox.Transparency=v and _xrayTransparency or 0 end) end
            end
        end})
        XrayBox:AddSlider('XrayTransparency',{Text='transparency',Default=60,Min=0,Max=100,
            Rounding=0, Callback=function(v)
                _xrayTransparency = v / 100
                if S.XrayEnabled then
                    for _,obj in pairs(game:GetDescendants()) do
                        if obj:FindFirstChild('Hitbox') then pcall(function() obj.Hitbox.Transparency=_xrayTransparency end) end
                    end
                end
            end})

        do
            local _mmEnabled  = false
            local _mmRadius   = 100
            local _mmScale    = 1
            local _mmPos      = Vector2.new(200, 200)

            local _mmColBack   = Color3.fromRGB(10, 10, 10)
            local _mmColBorder = Color3.fromRGB(75, 75, 75)
            local _mmColTeam   = Color3.fromRGB(0, 255, 0)
            local _mmColEnemy  = Color3.fromRGB(255, 0, 0)
            local _mmColBot    = Color3.fromRGB(255, 215, 0)
            local _mmColSelf   = Color3.fromRGB(255, 255, 255)

            local function _mmNewCircle(trans, col, r, filled, thick)
                local c = Drawing.new("Circle")
                c.Transparency = trans; c.Color = col; c.Visible = false
                c.Thickness = thick; c.Position = Vector2.new(0,0)
                c.Radius = r; c.NumSides = math.clamp(r*55/100, 10, 75)
                c.Filled = filled
                return c
            end

            local _mmBg = _mmNewCircle(0.85, _mmColBack,   _mmRadius, true,  1)
            local _mmBd = _mmNewCircle(0.6,  _mmColBorder, _mmRadius, false, 3)

            -- Self arrow: two triangles making a proper arrow shape
            local _mmArrow = Drawing.new("Triangle")
            _mmArrow.Filled = true; _mmArrow.Visible = false
            _mmArrow.Thickness = 1; _mmArrow.Color = _mmColSelf

            local _mmArrowTail = Drawing.new("Triangle")
            _mmArrowTail.Filled = true; _mmArrowTail.Visible = false
            _mmArrowTail.Thickness = 1; _mmArrowTail.Color = _mmColSelf

            local function _mmUpdateSelf()
                if not _mmEnabled then
                    _mmArrow.Visible = false; _mmArrowTail.Visible = false; return
                end
                local p = _mmPos
                -- Arrow tip (forward = up on radar since we're camera-relative)
                -- Head: sharp upward triangle
                _mmArrow.PointA = p + Vector2.new(0,  -9)   -- tip
                _mmArrow.PointB = p + Vector2.new(-5,  2)
                _mmArrow.PointC = p + Vector2.new( 5,  2)
                _mmArrow.Color   = _mmColSelf
                _mmArrow.Visible = true
                -- Tail: small notched base to make it look like an arrow
                _mmArrowTail.PointA = p + Vector2.new( 0,  5)  -- bottom center notch
                _mmArrowTail.PointB = p + Vector2.new(-4,  1)
                _mmArrowTail.PointC = p + Vector2.new( 4,  1)
                _mmArrowTail.Color   = Color3.fromRGB(160, 160, 160)
                _mmArrowTail.Visible = true
            end

            local _mmDots = {}

            local function _mmGetRelative(pos)
                local cam  = workspace.CurrentCamera
                -- Trident Survival stores the local character under workspace/Const/Ignore/LocalCharacter
                local ignoreFolder = GetIgnoreFolder()
                local localChar = (ignoreFolder and ignoreFolder:FindFirstChild("LocalCharacter"))
                                  or LocalPlayer.Character
                if not localChar then return 0, 0 end
                local hrp = localChar:FindFirstChild("Middle")
                           or localChar:FindFirstChild("HumanoidRootPart")
                           or localChar.PrimaryPart
                if not hrp then return 0, 0 end
                local pp = hrp.Position
                local cp = cam.CFrame.Position
                local cf = CFrame.new(pp, Vector3.new(cp.X, pp.Y, cp.Z))
                local r  = cf:PointToObjectSpace(pos)
                return r.X, r.Z
            end

            local function _mmGetDotColor(plr, char)
                if not ESP_IsPlayer(char) then return _mmColBot end
                if ESP_IsTeam(char)       then return _mmColTeam end
                return _mmColEnemy
            end

            RunService.RenderStepped:Connect(function()
                _mmBg.Visible = false; _mmBd.Visible = false
                _mmArrow.Visible = false; _mmArrowTail.Visible = false
                if true then return end -- minimap removed

                if not _mmEnabled then
                    for _, dot in pairs(_mmDots) do
                        if dot.Visible then dot.Visible = false end
                    end
                    return
                end

                local alive = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr == LocalPlayer then continue end
                    alive[plr] = true
                    if not _mmDots[plr] then
                        _mmDots[plr] = _mmNewCircle(1, _mmColEnemy, 3, true, 1)
                    end
                    local dot  = _mmDots[plr]
                    local char = GetTridentChar(plr)
                    local hrp  = char and (char:FindFirstChild("Middle") or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
                    local hum  = char and char:FindFirstChildOfClass("Humanoid")
                    if not hrp or not hum or hum.Health <= 0 then dot.Visible = false; continue end

                    local rx, rz = _mmGetRelative(hrp.Position)
                    local newPos = _mmPos - Vector2.new(rx * _mmScale, rz * _mmScale)
                    local dist   = (newPos - _mmPos).Magnitude
                    if dist < _mmRadius - 2 then
                        dot.Radius = 3; dot.Position = newPos
                    else
                        dot.Radius = 2
                        dot.Position = _mmPos + (newPos - _mmPos).Unit * (_mmRadius - 3)
                    end
                    dot.Color = _mmGetDotColor(plr, char); dot.Visible = true
                end
                for plr, dot in pairs(_mmDots) do
                    if not alive[plr] then
                        pcall(function() dot:Remove() end); _mmDots[plr] = nil
                    end
                end
            end)

            -- ── Drag: use raw inp.Position throughout, no inset ──────────────────
            local _mmDragging = false
            local _mmDragOff  = Vector2.new(0, 0)

            UserInputService.InputBegan:Connect(function(inp)
                if not _mmEnabled then return end
                if inp.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                local mp = Vector2.new(inp.Position.X, inp.Position.Y)
                if (mp - _mmPos).Magnitude < _mmRadius then
                    _mmDragOff  = _mmPos - mp
                    _mmDragging = true
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if not _mmDragging then return end
                if inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                _mmPos = Vector2.new(inp.Position.X, inp.Position.Y) + _mmDragOff
            end)
            UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    _mmDragging = false
                end
            end)


        end

        local EnvBox = Tabs.World:AddRightGroupbox('environment color')
        EnvBox:AddToggle('GrassColorEnabled',{Text='grass color',Default=false,Callback=function(v)
            S.GrassColorEnabled=v; pcall(function() workspace.Terrain:SetMaterialColor(Enum.Material.Grass,v and S.GrassColor or Color3.fromRGB(93,111,55)) end)
        end}):AddColorPicker('GrassColor',{Default=Color3.fromRGB(93,111,55),Callback=function(v)
            S.GrassColor=v; if S.GrassColorEnabled then pcall(function() workspace.Terrain:SetMaterialColor(Enum.Material.Grass,v) end) end
        end})

        local ZoneBox = Tabs.World:AddLeftGroupbox('zone highlight')

        local _zoneTransparency = 0.75
        local _szEnabled = false
        local _szColor   = Color3.fromRGB(0,255,0)
        local _szPart    = workspace:FindFirstChild("World") and
                           workspace.World:FindFirstChild("Zones") and
                           workspace.World.Zones:FindFirstChild("SafeZones") and
                           workspace.World.Zones.SafeZones:FindFirstChild("SAFEZONE_Town")

        local _nbEnabled = false
        local _nbColor   = Color3.fromRGB(255,0,0)
        local _nbParts   = workspace:FindFirstChild("World") and
                           workspace.World:FindFirstChild("Zones") and
                           workspace.World.Zones:FindFirstChild("NoBuildZones")

        local function _applyZoneTransparency()
            if _szEnabled and _szPart then _szPart.Transparency = _zoneTransparency end
            if _nbEnabled and _nbParts then
                for _,p in ipairs(_nbParts:GetDescendants()) do
                    if p:IsA("BasePart") then p.Transparency = _zoneTransparency end
                end
            end
        end

        ZoneBox:AddToggle('SafeZoneCharm',{Text='safe zone',Default=false,Callback=function(v)
            _szEnabled=v
            if not _szPart then return end
            if v then _szPart.Transparency=_zoneTransparency; _szPart.Material=Enum.Material.ForceField; _szPart.Color=_szColor
            else  _szPart.Transparency=1; _szPart.Material=Enum.Material.Neon end
        end}):AddColorPicker('SafeZoneColor',{Default=Color3.fromRGB(0,255,0),Callback=function(v)
            _szColor=v; if _szEnabled and _szPart then _szPart.Color=v end
        end})
        ZoneBox:AddToggle('NoBuildZoneCharm',{Text='no build zone',Default=false,Callback=function(v)
            _nbEnabled=v
            if not _nbParts then return end
            for _,p in ipairs(_nbParts:GetDescendants()) do
                if p:IsA("BasePart") then
                    if v then p.Transparency=_zoneTransparency; p.Material=Enum.Material.ForceField; p.Color=_nbColor
                    else  p.Transparency=1; p.Material=Enum.Material.Neon end
                end
            end
        end}):AddColorPicker('NoBuildZoneColor',{Default=Color3.fromRGB(255,0,0),Callback=function(v)
            _nbColor=v
            if _nbEnabled and _nbParts then
                for _,p in ipairs(_nbParts:GetDescendants()) do if p:IsA("BasePart") then p.Color=v end end
            end
        end})
        ZoneBox:AddSlider('ZoneTransparency',{Text='transparency',Default=0.75,Min=0,Max=1,Rounding=2,Callback=function(v)
            _zoneTransparency=v; _applyZoneTransparency()
        end})

    end

    do

        local Viewmodel = game:GetService("ReplicatedStorage"):FindFirstChild("HandModels")
        local Visuals = {
            Chams = {
                WeaponChams = false, WeaponChams_Color = Color3.fromRGB(255, 255, 255), WeaponChams_Material = "ForceField",
                ArmChams    = false, ArmChams_Color    = Color3.fromRGB(255, 255, 255), ArmChams_Material    = "ForceField",
                Section     = Tabs.World,
            },
            Cache = { WeaponMaterial = {}, WeaponColor = {}, ArmMaterial = {}, ArmColor = {} },
        }

        if Viewmodel then
            for _, Child in pairs(Viewmodel:GetChildren()) do
                if Child:IsA("Model") then
                    for _, Part in pairs(Child:GetDescendants()) do
                        if Part:IsA("BasePart") then
                            Visuals.Cache.WeaponMaterial[Part] = Part.Material
                            Visuals.Cache.WeaponColor[Part]    = Part.Color
                        end
                    end
                end
            end
        end

        local _vcArmPartNames = {
            {"Const","Ignore","FPSArms","RightHand"},
            {"Const","Ignore","FPSArms","RightLowerArm"},
            {"Const","Ignore","FPSArms","LeftLowerArm"},
            {"Const","Ignore","FPSArms","LeftHand"},
            {"Const","Ignore","FPSArms","Fake","c_RightLowerArm"},
            {"Const","Ignore","FPSArms","Fake","c_LeftLowerArm"},
        }
        local function _vcFindPath(root, paths)
            local cur = root
            for _, p in ipairs(paths) do cur = cur:FindFirstChild(p); if not cur then return nil end end
            return cur
        end
        local function _vcGetArmParts()
            local parts = {}
            for _, paths in ipairs(_vcArmPartNames) do
                local p = _vcFindPath(workspace, paths)
                if p and p:IsA("BasePart") then table.insert(parts, p) end
            end
            return parts
        end

        local _cachedArmParts = {}
        local function _vcRecacheArms()
            Visuals.Cache.ArmMaterial = {}; Visuals.Cache.ArmColor = {}
            for _, paths in ipairs(_vcArmPartNames) do
                local p = _vcFindPath(workspace, paths)
                if p and p:IsA("BasePart") then
                    Visuals.Cache.ArmMaterial[p] = p.Material
                    Visuals.Cache.ArmColor[p]    = p.Color
                end
            end
            _cachedArmParts = _vcGetArmParts()
        end
        _vcRecacheArms()

        local _vcFpsArms = _vcFindPath(workspace, {"Const","Ignore","FPSArms"})
        if _vcFpsArms then
            _vcFpsArms.ChildAdded:Connect(function()
                task.wait(0.2); _vcRecacheArms()
                if Visuals.Chams.ArmChams then Visuals.Chams.Update() end
            end)
        end

        Visuals.Chams.Update = function()
            if Viewmodel then
                for _, Child in pairs(Viewmodel:GetChildren()) do
                    if Child:IsA("Model") then
                        for _, Part in pairs(Child:GetDescendants()) do
                            if Part:IsA("BasePart") then
                                if Visuals.Chams.WeaponChams then
                                    Part.Material = Enum.Material[Visuals.Chams.WeaponChams_Material]
                                    Part.Color    = Visuals.Chams.WeaponChams_Color
                                else
                                    local origMat = Visuals.Cache.WeaponMaterial[Part]
                                    local origCol = Visuals.Cache.WeaponColor[Part]
                                    if origMat then Part.Material = origMat end
                                    if origCol then Part.Color    = origCol end
                                end
                            end
                        end
                    end
                end
            end
            local armParts = _vcGetArmParts()
            for _, part in ipairs(armParts) do
                if part and part.Parent then
                    if Visuals.Chams.ArmChams then
                        part.Material = Enum.Material[Visuals.Chams.ArmChams_Material]
                        part.Color    = Visuals.Chams.ArmChams_Color
                    else
                        local origMat = Visuals.Cache.ArmMaterial[part]
                        local origCol = Visuals.Cache.ArmColor[part]
                        if origMat then part.Material = origMat end
                        if origCol then part.Color    = origCol end
                    end
                end
            end
        end

        local _armChamsThrottle = 0
        RunService.Heartbeat:Connect(function(dt)
            if not Visuals.Chams.ArmChams then return end
            _armChamsThrottle = _armChamsThrottle + dt
            if _armChamsThrottle < 0.033 then return end
            _armChamsThrottle = 0
            local mat = Enum.Material[Visuals.Chams.ArmChams_Material]
            local col = Visuals.Chams.ArmChams_Color
            for _, part in ipairs(_cachedArmParts) do
                if part and part.Parent then
                    part.Material = mat
                    part.Color    = col
                end
            end
        end)

        local ArmBox = Tabs.World:AddRightGroupbox('arm cham')
        local WeaponBox = Tabs.World:AddRightGroupbox('gun cham')

        local _vcMaterials = {"ForceField","Neon","CrackedLava","Glass","SmoothPlastic","Metal","DiamondPlate","Plastic"}

        local WeaponChamsTog = WeaponBox:AddToggle('WeaponChams', {
            Text = 'weapon chams', Default = false,
            Callback = function(v) Visuals.Chams.WeaponChams = v; Visuals.Chams.Update() end
        }):AddColorPicker('WeaponChamsColor', { Default = Color3.fromRGB(255, 255, 255),
            Callback = function(v) Visuals.Chams.WeaponChams_Color = v; if Visuals.Chams.WeaponChams then Visuals.Chams.Update() end end
        })
        WeaponBox:AddDropdown('WeaponMaterial', {
            Text = 'weapon material', Default = 1, Values = _vcMaterials,
            Callback = function(v) Visuals.Chams.WeaponChams_Material = v; if Visuals.Chams.WeaponChams then Visuals.Chams.Update() end end
        })

        local ArmChamsTog = ArmBox:AddToggle('ArmChamsHL', {
            Text = 'enable arm chams', Default = false,
            Callback = function(v) Visuals.Chams.ArmChams = v; Visuals.Chams.Update() end
        }):AddColorPicker('ArmChamsColor', { Default = Color3.fromRGB(255, 255, 255),
            Callback = function(v) Visuals.Chams.ArmChams_Color = v; if Visuals.Chams.ArmChams then Visuals.Chams.Update() end end
        })
        ArmBox:AddDropdown('ArmMaterial', {
            Text = 'arm material', Default = 1, Values = _vcMaterials,
            Callback = function(v) Visuals.Chams.ArmChams_Material = v; if Visuals.Chams.ArmChams then Visuals.Chams.Update() end end
        })
    end

    do
        local LootESP2 = {
            enabled     = false,
            maxDistance = 2000,
            cache       = setmetatable({}, {__mode="k"}),
            data        = setmetatable({}, {__mode="k"}),
            Bucket   = { textColor=Color3.fromRGB(255,165,0),   textSize=10, label="bucket",        textEnabled=false },
            Box      = { textColor=Color3.fromRGB(230,182,0),   textSize=10, label="defaultbox",    textEnabled=false },
            Chest    = { textColor=Color3.fromRGB(150,150,150), textSize=10, label="metalbox",      textEnabled=false },
            Crafting = { textColor=Color3.fromRGB(255,0,207),   textSize=10, label="healthmachine", textEnabled=false },
            Crate    = { textColor=Color3.fromRGB(44,97,0),     textSize=10, label="greencrate",    textEnabled=false },
            Vault    = { textColor=Color3.fromRGB(100,100,100), textSize=10, label="safe",          textEnabled=false },
            Gas      = { textColor=Color3.fromRGB(200,0,0),     textSize=10, label="gasoline",      textEnabled=false },
        }
        local lootTypes2 = {"Bucket","Box","Chest","Crafting","Crate","Vault","Gas"}

        local function _isSalvage2(model)
            local cached = LootESP2.cache[model]
            if cached ~= nil then return cached end
            if not model:IsA("Model") then LootESP2.cache[model]=false; return false end
            if model:FindFirstChild("default") then
                local n=0
                for _,c in ipairs(model:GetChildren()) do if c:IsA("BasePart") and c.Name=="Part" then n=n+1 end end
                if n>=10 then LootESP2.cache[model]="Bucket"; return "Bucket" end
            end
            local boxM=model:FindFirstChild("box"); local trash=model:FindFirstChild("trash")
            if boxM and boxM:IsA("MeshPart") and trash and trash:IsA("MeshPart") then LootESP2.cache[model]="Box"; return "Box" end
            local bodyM=model:FindFirstChild("Body"); local defP=model:FindFirstChild("default")
            if bodyM and bodyM:IsA("MeshPart") and defP and defP:IsA("BasePart") then LootESP2.cache[model]="Chest"; return "Chest" end
            if model:FindFirstChild("Dispenser") and model:FindFirstChild("Machine") and model:FindFirstChild("Sign") then LootESP2.cache[model]="Crafting"; return "Crafting" end
            if model:FindFirstChild("Bottom") and model:FindFirstChild("Handles") and model:FindFirstChild("Top") then LootESP2.cache[model]="Crate"; return "Crate" end
            if model:FindFirstChild("Body") and model:FindFirstChild("Bolts") and model:FindFirstChild("Dials") and model:FindFirstChild("Hinge") and model:FindFirstChild("Pins") and model:FindFirstChild("Wheel") then LootESP2.cache[model]="Vault"; return "Vault" end
            local prim=model:FindFirstChild("Prim")
            if prim and prim:FindFirstChildWhichIsA("SpecialMesh") then LootESP2.cache[model]="Gas"; return "Gas" end
            LootESP2.cache[model]=false; return false
        end

        local function _newLootText2(s)
            local t=Drawing.new("Text")
            t.Text=s.label; t.Size=s.textSize; t.Center=true; t.Font=2
            t.Outline=true; t.OutlineColor=Color3.new(0,0,0); t.Color=s.textColor; t.Visible=false
            return t
        end

        local function _createLootESP2(model)
            if LootESP2.data[model] then return end
            local kind=_isSalvage2(model)
            if not kind then return end
            local s=LootESP2[kind]; if not s then return end
            local anchor=model:FindFirstChildWhichIsA("BasePart"); if not anchor then return end
            local t=_newLootText2(s)
            local conn=model.AncestryChanged:Connect(function()
                if not model.Parent then t:Remove(); LootESP2.data[model]=nil; LootESP2.cache[model]=nil end
            end)
            LootESP2.data[model]={t=t,anchor=anchor,conn=conn,kind=kind}
        end

        local function _removeLootESP2(model)
            local d=LootESP2.data[model]; if not d then return end
            d.conn:Disconnect(); if d.t then d.t:Remove() end
            LootESP2.data[model]=nil; LootESP2.cache[model]=nil
        end

        for _,m in ipairs(workspace:GetChildren()) do task.spawn(_createLootESP2, m) end
        workspace.ChildAdded:Connect(function(m) task.spawn(_createLootESP2, m) end)
        workspace.ChildRemoved:Connect(_removeLootESP2)

        local _loot2FrameSkip = 0
        RunService.RenderStepped:Connect(function()
            _loot2FrameSkip = _loot2FrameSkip + 1
            if _loot2FrameSkip % 2 ~= 0 then return end
            local cam2 = workspace.CurrentCamera
            if not cam2 then return end
            local camPos2 = cam2.CFrame.Position
            local vp2     = cam2.ViewportSize
            if LootESP2.enabled then
                local maxDSq = LootESP2.maxDistance * LootESP2.maxDistance
                for model, d in pairs(LootESP2.data) do
                    if not model or not model.Parent or not d.anchor or not d.anchor.Parent then
                        _removeLootESP2(model); continue
                    end
                    local s = LootESP2[d.kind]; if not s then _removeLootESP2(model); continue end
                    local aPos = d.anchor:GetRenderCFrame().Position
                    local diff = aPos - camPos2
                    if d.t then
                        if s.textEnabled and (diff.X*diff.X + diff.Y*diff.Y + diff.Z*diff.Z) <= maxDSq then
                            local ok, sp = pcall(function() return cam2:WorldToViewportPoint(aPos) end)
                            if ok and sp and sp.Z > 0 then
                                d.t.Position = Vector2.new(
                                    math.clamp(sp.X, 20, vp2.X - 20),
                                    math.clamp(sp.Y - 20, 20, vp2.Y - 20))
                                d.t.Color   = s.textColor
                                d.t.Visible = true
                            else d.t.Visible = false end
                        else d.t.Visible = false end
                    end
                end
            else
                for _, d in pairs(LootESP2.data) do if d.t then d.t.Visible = false end end
            end
        end)

        local BoxEspBox2 = Tabs.Resources:AddLeftGroupbox('box esp')

        BoxEspBox2:AddToggle('LootEsp2Master',{Text='enable box esp',Default=false,Callback=function(v)
            LootESP2.enabled=v
            for _,d in pairs(LootESP2.data) do if d and d.t then d.t.Visible=LootESP2[d.kind].textEnabled and v end end
        end})
        BoxEspBox2:AddSlider('LootEsp2MaxDist',{Text='max distance',Default=2000,Min=250,Max=2000,Rounding=0,Callback=function(v) LootESP2.maxDistance=v end})
        BoxEspBox2:AddDivider()
        for _,key in ipairs(lootTypes2) do
            BoxEspBox2:AddToggle('LootEsp2_'..key,{Text=LootESP2[key].label,Default=false,Callback=function(v)
                LootESP2[key].textEnabled=v
                for _,d in pairs(LootESP2.data) do
                    if d and d.kind==key and d.t then d.t.Visible=v and LootESP2.enabled end
                end
            end}):AddColorPicker('LootEsp2_'..key..'Color',{Default=LootESP2[key].textColor,Callback=function(v)
                LootESP2[key].textColor=v
                for _,d in pairs(LootESP2.data) do if d and d.kind==key and d.t then d.t.Color=v end end
            end})
        end

        local OreBox = Tabs.Resources:AddRightGroupbox('ore esp')

        local function _rebuildOreAllowed()
            S.ObjEspAllowed={}
            if S.NitrateEspEnabled then S.ObjEspAllowed["Nitrate"]=true end
            if S.IronEspEnabled    then S.ObjEspAllowed["Iron"]=true end
            if S.StoneEspEnabled   then S.ObjEspAllowed["Stone"]=true end
            S.ObjEspEnabled=S.NitrateEspEnabled or S.IronEspEnabled or S.StoneEspEnabled
        end

        OreBox:AddToggle('NitrateEspEnabled',{Text='nitrate ore',Default=false,Callback=function(v) S.NitrateEspEnabled=v; _rebuildOreAllowed(); if not v then for _,o in pairs(objEspDrawings) do if o.espname=="Nitrate" then o.name.Visible=false; o.dist.Visible=false end end end end}):AddColorPicker('NitrateEspColor',{Default=Color3.fromRGB(255,255,255),Callback=function(v) S.NitrateEspColor=v; for _,o in pairs(objEspDrawings) do if o.espname=="Nitrate" then o.name.Color=v end end end})
        OreBox:AddToggle('IronEspEnabled',{Text='iron ore',Default=false,Callback=function(v) S.IronEspEnabled=v; _rebuildOreAllowed(); if not v then for _,o in pairs(objEspDrawings) do if o.espname=="Iron" then o.name.Visible=false; o.dist.Visible=false end end end end}):AddColorPicker('IronEspColor',{Default=Color3.fromRGB(255,215,0),Callback=function(v) S.IronEspColor=v; for _,o in pairs(objEspDrawings) do if o.espname=="Iron" then o.name.Color=v end end end})
        OreBox:AddToggle('StoneEspEnabled',{Text='stone ore',Default=false,Callback=function(v) S.StoneEspEnabled=v; _rebuildOreAllowed(); if not v then for _,o in pairs(objEspDrawings) do if o.espname=="Stone" then o.name.Visible=false; o.dist.Visible=false end end end end}):AddColorPicker('StoneEspColor',{Default=Color3.fromRGB(100,180,255),Callback=function(v) S.StoneEspColor=v; for _,o in pairs(objEspDrawings) do if o.espname=="Stone" then o.name.Color=v end end end})
    end

    do
        local HsBox = Tabs.Misc:AddRightGroupbox('head hit sound')
        local BsBox = Tabs.Misc:AddRightGroupbox('body hit sound')

        HsBox:AddToggle('HeadSoundEnabled',{Text='enabled',Default=false,Callback=function(v) S.HeadSoundEnabled=v end})
        HsBox:AddDropdown('HeadSoundChoice',{Values=_tridentSoundList,Default=1,Text='sound',
            Callback=function(v) local id=_tridentSounds[v]; if id then pcall(function() _SoundService.PlayerHitHeadshot.SoundId=id end) end end})
        HsBox:AddSlider('HeadSoundVolume',{Text='volume',Default=5,Min=0,Max=10,Rounding=0, Callback=function(v) pcall(function() _SoundService.PlayerHitHeadshot.Volume=v end) end})

        BsBox:AddToggle('BodySoundEnabled',{Text='enabled',Default=false,Callback=function(v) S.BodySoundEnabled=v end})
        BsBox:AddDropdown('BodySoundChoice',{Values=_tridentSoundList,Default=1,Text='sound',
            Callback=function(v) local id=_tridentSounds[v]; if id then pcall(function() _SoundService.PlayerHit2.SoundId=id end) end end})
        BsBox:AddSlider('BodySoundVolume',{Text='volume',Default=5,Min=0,Max=10,Rounding=0, Callback=function(v) pcall(function() _SoundService.PlayerHit2.Volume=v end) end})
    end

    local function _buildBoatSpeed()
        local BSBox  = Tabs.Vehicles:AddLeftGroupbox('boat speed')

        local _bsEnabled    = false
        local _bsSpeed      = 250
        local _bsRotSpeed   = 3
        local _bsConn       = nil
        local _bsBuildup    = 0
        local _bsYaw        = 0
        local _bsLastDir    = Vector3.new(0,0,1)
        local _bsLockedY    = nil
        local _bsAnchorCache = {}
        local YAW_RATE      = 0.5
        local ACCEL         = 500

        local _bsNEXT = nil
        pcall(function() _bsNEXT = _G.NEXT end)

        local function _bsFindBoat()
            if _bsNEXT and _bsNEXT.model and _bsNEXT.model:FindFirstChild("Hull") then
                _bsNEXT.model.PrimaryPart = _bsNEXT.model.Hull
                return _bsNEXT.model
            end
            local workspaceChildren = workspace:GetChildren()
            if workspaceChildren[381] and workspaceChildren[381]:FindFirstChild("Hull") then
                workspaceChildren[381].PrimaryPart = workspaceChildren[381].Hull
                return workspaceChildren[381]
            end
            for _, v in pairs(workspaceChildren) do
                if v:IsA("Model") and v:FindFirstChild("Hull") then
                    v.PrimaryPart = v.Hull
                    return v
                end
            end
            return nil
        end

        local function _bsAnchor(boat, state)
            if not boat then return end
            for _, p in pairs(boat:GetDescendants()) do
                if p:IsA("BasePart") then
                    if state then
                        _bsAnchorCache[p] = p.Anchored
                        p.Anchored = true
                    else
                        p.Anchored = (_bsAnchorCache[p] ~= nil) and _bsAnchorCache[p] or false
                        _bsAnchorCache[p] = nil
                    end
                end
            end
        end

        local function _bsStop(boat)
            if _bsConn then _bsConn:Disconnect(); _bsConn = nil end
            _bsBuildup = 0; _bsYaw = 0; _bsLockedY = nil
            _bsAnchor(boat, false)
            _bsAnchorCache = {}
            if boat and boat:FindFirstChild("Hull") then
                pcall(function()
                    boat.Hull.AssemblyLinearVelocity  = Vector3.zero
                    boat.Hull.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end

        local function _bsStart()
            if _bsConn then _bsConn:Disconnect(); _bsConn = nil end

            local boat = _bsFindBoat()
            if not boat or not boat:FindFirstChild("Hull") then return end

            _bsAnchorCache = {}
            _bsAnchor(boat, true)
            local waterLevel = workspace:GetAttribute("WaterLevel") or 0
            _bsLockedY = math.max(boat.Hull.CFrame.Position.Y, waterLevel + 1)
            _bsYaw = math.atan2(-boat.Hull.CFrame.LookVector.X, -boat.Hull.CFrame.LookVector.Z)

            _bsConn = RunService.Heartbeat:Connect(function(delta)

                if not boat or not boat.Parent then
                    _bsStop(nil)
                    pcall(function()
                        if Toggles.BoatSpeedActive then
                            Toggles.BoatSpeedActive:SetValue(false)
                        end
                    end)
                    return
                end
                local hull = boat:FindFirstChild("Hull")
                if not hull then return end

                if not hull.Anchored then
                    _bsAnchor(boat, true)
                end

                local camLook = workspace.CurrentCamera.CFrame.LookVector
                camLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
                local direction = Vector3.zero
                local isMoving  = false

                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    direction = direction + camLook; isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    direction = direction - camLook; isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    direction = direction + Vector3.new(-camLook.Z, 0, camLook.X); isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    direction = direction + Vector3.new(camLook.Z, 0, -camLook.X); isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    _bsYaw = _bsYaw + YAW_RATE * delta
                elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    _bsYaw = _bsYaw - YAW_RATE * delta
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then _bsYaw = _bsYaw + math.rad(_bsRotSpeed) end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then _bsYaw = _bsYaw - math.rad(_bsRotSpeed) end

                if isMoving and direction ~= Vector3.zero then
                    direction  = direction.Unit
                    _bsBuildup = math.clamp(_bsBuildup + delta * ACCEL, 0, _bsSpeed)
                    _bsLastDir = direction
                else
                    _bsBuildup = math.max(_bsBuildup - delta * ACCEL * 2, 0)
                    if _bsBuildup == 0 then direction = Vector3.zero end
                end

                local newPos = Vector3.new(
                    hull.CFrame.Position.X + direction.X * _bsBuildup * delta,
                    _bsLockedY,
                    hull.CFrame.Position.Z + direction.Z * _bsBuildup * delta
                )
                pcall(function()
                    boat:PivotTo(CFrame.new(newPos) * CFrame.Angles(0, _bsYaw, 0))
                end)
            end)
        end

        local _bsActive     = false

        local BSInfo = Tabs.Vehicles:AddRightGroupbox('control')

        BSBox:AddToggle('BoatSpeedEnabled', {Text='enable boat speed', Default=false,
            Callback=function(v)
                _bsEnabled = v
                if not v then
                    _bsActive = false
                    if Toggles.BoatSpeedActive then
                        Toggles.BoatSpeedActive:SetValue(false)
                    end
                    _bsStop(_bsFindBoat())
                end
            end})

        BSBox:AddToggle('BoatSpeedActive', {Text='activate speed  (x key)', Default=false,
            Callback=function(v)
                if not _bsEnabled then
                    if Toggles.BoatSpeedActive then
                        Toggles.BoatSpeedActive:SetValue(false)
                    end
                    return
                end
                _bsActive = v
                if v then
                    _bsStart()
                else
                    _bsStop(_bsFindBoat())
                end
            end})

        BSBox:AddSlider('BoatSpeedValue', {Text='speed', Default=250, Min=5, Max=250,
            Rounding=0, Callback=function(v) _bsSpeed = v end})

        BSBox:AddSlider('BoatRotSpeed', {Text='turn speed', Default=3, Min=1, Max=10, Rounding=1,
            Callback=function(v) _bsRotSpeed = v end})

        BSInfo:AddLabel('x  =  enable boat speed')
        BSInfo:AddLabel('w a s d  =  move')
        BSInfo:AddLabel('q  =  rotate left')
        BSInfo:AddLabel('e  =  rotate right')
    end

    _buildBoatSpeed()

    do
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if not Toggles.BoatSpeedEnabled or not Toggles.BoatSpeedEnabled.Value then return end
            if input.KeyCode == Enum.KeyCode.X then
                local newVal = not Toggles.BoatSpeedActive.Value
                Toggles.BoatSpeedActive:SetValue(newVal)
            end
        end)
    end

    local function _buildCarFly()
    do
        local CFBox   = Tabs.Vehicles:AddLeftGroupbox('car fly')
        local InfoBox = Tabs.Vehicles:AddRightGroupbox('control')

        local _cf = {
            enabled      = false,
            flightActive = false,
            noClip       = false,
            stabilize    = true,
            speed        = 10,
            vertSpeed    = 10,
            rotSpeed     = 3,
            activeVehicles = {},
            lastScan     = 0,
            hoverGlue    = false,
            hoverHeight  = 3,
            proxSlow     = false,
            proxSlowDist = 6,
            proxSlowSpeed= 5,
        }
        local _cfRotYaw  = 0
        local _cfHoldUp  = false
        local _cfHoldDn  = false
        local _cfHoldRotL = false
        local _cfHoldRotR = false

        local _cfAnchorCache = {}

        local function _anchorVehicle(v, state)
            if not v or not v.model then return end
            for _, p in pairs(v.model:GetDescendants()) do
                if p:IsA("BasePart") then
                    if state then
                        _cfAnchorCache[p] = p.Anchored
                        p.Anchored = true
                    else
                        p.Anchored = (_cfAnchorCache[p] ~= nil) and _cfAnchorCache[p] or false
                        _cfAnchorCache[p] = nil
                    end
                end
            end
        end

        local function _anchorAllVehicles(state)
            for _, v in pairs(_cf.activeVehicles) do
                _anchorVehicle(v, state)
            end
        end

        local _cfScan

        _cfScan = function()
            if tick() - _cf.lastScan < 2 then return end
            _cf.lastScan = tick()
            _cf.activeVehicles = {}

            local bestModel, bestDist, bestMp = nil, 50, nil

            local myPos = nil
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildOfClass("BasePart")
                    if root then myPos = root.Position end
                end
            end)
            if not myPos then myPos = Camera.CFrame.Position end

            for _, obj in ipairs(workspace:GetChildren()) do
                if obj:IsA("Model") and obj.Name ~= "ATV" and (obj:FindFirstChild("FRWheel") or obj:FindFirstChild("FLWheel")) and (obj:FindFirstChild("Frame") or obj:FindFirstChild("Body")) then
                    local mp = obj:FindFirstChild("Frame") or obj:FindFirstChild("Body")
                    local dist = (mp.Position - myPos).Magnitude
                    if dist < bestDist then
                        bestDist  = dist
                        bestModel = obj
                        bestMp    = mp
                    end
                end
            end

            if bestModel then
                table.insert(_cf.activeVehicles, {
                    model    = bestModel,
                    mainPart = bestMp,
                })
            end
        end

        UserInputService.InputBegan:Connect(function(inp, gp)
            if gp then return end
            if not _cf.enabled then return end
            if inp.KeyCode == Enum.KeyCode.B  then
                local turningOff = _cf.flightActive
                _cf.flightActive = not _cf.flightActive

                if turningOff then
                    -- soft land: raycast down and place car on ground before unanchoring
                    local _landParams = RaycastParams.new()
                    _landParams.FilterType = Enum.RaycastFilterType.Exclude
                    for _, v in pairs(_cf.activeVehicles) do
                        if v.model and v.mainPart then
                            _landParams.FilterDescendantsInstances = {v.model}
                            local pos = v.mainPart.CFrame.Position
                            local hit = workspace:Raycast(pos, Vector3.new(0, -500, 0), _landParams)
                            if hit then
                                -- move car to just above ground so it doesn't fall from height
                                local groundY = hit.Position.Y
                                local carBottomOffset = (v.model:GetExtentsSize().Y / 2) + 0.5
                                local safePos = Vector3.new(pos.X, groundY + carBottomOffset, pos.Z)
                                local currentCF = v.mainPart.CFrame
                                local rotation  = CFrame.new(Vector3.zero, currentCF.LookVector - Vector3.new(0, currentCF.LookVector.Y, 0))
                                pcall(function() v.model:PivotTo(CFrame.new(safePos) * rotation) end)
                            end
                        end
                        if v.model then
                            for _, p in pairs(v.model:GetDescendants()) do
                                if p:IsA("BasePart") then
                                    p.Anchored   = (_cfAnchorCache[p] ~= nil) and _cfAnchorCache[p] or false
                                    _cfAnchorCache[p] = nil
                                    p.CanCollide = true
                                    p.AssemblyLinearVelocity  = Vector3.zero
                                    p.AssemblyAngularVelocity = Vector3.zero
                                end
                            end
                        end
                    end
                    _cfAnchorCache = {}
                    _cfVelMap      = {}
                    _cf.lastScan   = 0
                else
                    _cf.lastScan = 0
                    _cfScan()
                    _anchorAllVehicles(true)
                end
            end
            if inp.KeyCode == Enum.KeyCode.Q  then _cfHoldRotL = true end
            if inp.KeyCode == Enum.KeyCode.E  then _cfHoldRotR = true end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if inp.KeyCode == Enum.KeyCode.Q then _cfHoldRotL = false end
            if inp.KeyCode == Enum.KeyCode.E then _cfHoldRotR = false end
        end)

        local _cfVel          = Vector3.zero
        local _cfVelMap       = {}
        local _cfNCFrame      = 0
        local _cfWasActive    = false

        local _lp = game:GetService("Players").LocalPlayer

        local function _hookTCP()
            pcall(function()
                local tcp = _lp:WaitForChild("TCP", 10)
                if not tcp then return end
                local origFire = tcp.OnClientEvent

                local conn = tcp.OnClientEvent:Connect(function(...)

                    if _cf.flightActive then return end
                end)

                pcall(function()
                    local meta = getrawmetatable(tcp)
                    local oldIndex = meta.__index
                    setreadonly(meta, false)
                    meta.__index = newcclosure(function(self, key)
                        if key == "OnClientEvent" and _cf.flightActive then

                            return {Connect = function() return {Disconnect=function()end} end}
                        end
                        return oldIndex(self, key)
                    end)
                    setreadonly(meta, true)
                end)
            end)
        end
        task.spawn(_hookTCP)

        local _cfHealthLoop = nil
        local function _startHealthGuard(hum)
            if _cfHealthLoop then _cfHealthLoop:Disconnect() end
            _cfHealthLoop = RunService.Heartbeat:Connect(function()
                if not _cf.flightActive then return end
                pcall(function()
                    if hum and hum.Parent then
                        if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
                        local root = hum.Parent:FindFirstChild("HumanoidRootPart")
                        if root then
                            root.AssemblyLinearVelocity  = Vector3.zero
                            root.AssemblyAngularVelocity = Vector3.zero
                        end
                    end

                    local ign = workspace:FindFirstChild("Const") and workspace.Const:FindFirstChild("Ignore")
                    local tc  = ign and ign:FindFirstChild("LocalCharacter")
                    if tc then
                        for _, p in ipairs(tc:GetChildren()) do
                            if p:IsA("BasePart") then
                                p.AssemblyLinearVelocity  = Vector3.zero
                                p.AssemblyAngularVelocity = Vector3.zero
                            end
                        end
                    end
                end)
            end)
        end

        local _cfDmgConns = {}
        local function _hookDamage(char)
            local hum = char:FindFirstChildWhichIsA("Humanoid")
            if not hum then return end
            pcall(function()
                local orig = hum.TakeDamage
                hookfunction(orig, newcclosure(function(self, amount)
                    if _cf.flightActive then return end
                    return orig(self, amount)
                end))
            end)
            local conn = hum:GetPropertyChangedSignal("Health"):Connect(function()
                if _cf.flightActive and hum.Health < hum.MaxHealth then
                    hum.Health = hum.MaxHealth
                end
            end)
            table.insert(_cfDmgConns, conn)
            _startHealthGuard(hum)
        end
        if _lp.Character then _hookDamage(_lp.Character) end
        _lp.CharacterAdded:Connect(function(char)
            for _, c in ipairs(_cfDmgConns) do c:Disconnect() end
            _cfDmgConns = {}
            if _cfHealthLoop then _cfHealthLoop:Disconnect(); _cfHealthLoop = nil end
            _hookDamage(char)
        end)

        local CF_ACCEL = 8
        local CF_DECEL = 12
        local V3_ZERO  = Vector3.zero

        local CF_SAFE_HSPD       = 10
        local CF_SAFE_HSPD_UP    = 20
        local CF_SAFE_VSPD_DN    = 10
        local CF_SAFE_ALT_MAX    = 800
        local CF_SAFE_UP_DIST    = 12
        local CF_SAFE_DN_DIST    = 5
        local CF_SAFE_HORIZ_RAY  = 8
        local CF_SAFE_HORIZ_TRIG = 6
        local CF_SAFE_LERP_VERT  = 5
        local CF_SAFE_LERP_OUT   = 2

        local _cfSafeUpMul    = 1.0
        local _cfSafeDnMul    = 1.0
        local _cfSafeHorizMul = 1.0

        local _cfSafeRayParams = RaycastParams.new()
        _cfSafeRayParams.FilterType = Enum.RaycastFilterType.Exclude

        local _cfHoverRayParams = RaycastParams.new()
        _cfHoverRayParams.FilterType = Enum.RaycastFilterType.Exclude

        local _cfHorizDirs = {
            Vector3.new( 1, 0, 0), Vector3.new(-1, 0, 0),
            Vector3.new( 0, 0, 1), Vector3.new( 0, 0,-1),
        }

        local function _cfUpdateSafety(mp, model, dt)
            _cfSafeRayParams.FilterDescendantsInstances = {model}
            local origin = mp.CFrame.Position

            local dangerUp = (origin.Y > CF_SAFE_ALT_MAX)
            if not dangerUp then
                local upHit = workspace:Raycast(origin, Vector3.new(0, CF_SAFE_UP_DIST, 0), _cfSafeRayParams)
                if upHit then
                    dangerUp = (upHit.Position - origin).Magnitude < CF_SAFE_UP_DIST
                end
            end
            local targetUpMul = dangerUp and (CF_SAFE_HSPD_UP / math.max(_cf.vertSpeed, CF_SAFE_HSPD_UP)) or 1.0
            _cfSafeUpMul = _cfSafeUpMul + (targetUpMul - _cfSafeUpMul) * math.min(1, (dangerUp and CF_SAFE_LERP_VERT or CF_SAFE_LERP_OUT) * dt)

            local dangerDn = false
            local downHit = workspace:Raycast(origin, Vector3.new(0, -CF_SAFE_DN_DIST, 0), _cfSafeRayParams)
            if downHit then
                dangerDn = (origin.Y - downHit.Position.Y) < CF_SAFE_DN_DIST
            end
            local targetDnMul = dangerDn and (CF_SAFE_VSPD_DN / math.max(_cf.vertSpeed, CF_SAFE_VSPD_DN)) or 1.0
            _cfSafeDnMul = _cfSafeDnMul + (targetDnMul - _cfSafeDnMul) * math.min(1, (dangerDn and CF_SAFE_LERP_VERT or CF_SAFE_LERP_OUT) * dt)

            local dangerH = false
            for _, dir in ipairs(_cfHorizDirs) do
                local hit = workspace:Raycast(origin, dir * CF_SAFE_HORIZ_RAY, _cfSafeRayParams)
                if hit and (hit.Position - origin).Magnitude <= CF_SAFE_HORIZ_TRIG then
                    dangerH = true
                    break
                end
            end

            if dangerH then
                _cfSafeHorizMul = CF_SAFE_HSPD / math.max(_cf.speed, CF_SAFE_HSPD)
            else

                _cfSafeHorizMul = _cfSafeHorizMul + (1.0 - _cfSafeHorizMul) * math.min(1, CF_SAFE_LERP_OUT * dt)
            end
        end

        local KC_W    = Enum.KeyCode.W
        local KC_S    = Enum.KeyCode.S
        local KC_A    = Enum.KeyCode.A
        local KC_D    = Enum.KeyCode.D
        local KC_N    = Enum.KeyCode.N
        local KC_LCTL = Enum.KeyCode.V
        local KC_RCTL = Enum.KeyCode.V

        RunService.Heartbeat:Connect(function(dt)
            if not _cf.enabled then return end
            if tick() - _cf.lastScan > 5 then _cfScan() end

            if _cfHoldRotL then _cfRotYaw = (_cfRotYaw - _cf.rotSpeed) % 360 end
            if _cfHoldRotR then _cfRotYaw = (_cfRotYaw + _cf.rotSpeed) % 360 end

            local UIS = UserInputService
            local kW = UIS:IsKeyDown(KC_W)
            local kS = UIS:IsKeyDown(KC_S)
            local kA = UIS:IsKeyDown(KC_A)
            local kD = UIS:IsKeyDown(KC_D)
            local kU = UIS:IsKeyDown(KC_N)    or _cfHoldUp
            local kDn= UIS:IsKeyDown(KC_LCTL) or _cfHoldDn
            if _cf.hoverGlue and _cf.flightActive then kU = false; kDn = false end

            local camLook = workspace.CurrentCamera.CFrame.LookVector
            local mx, mz  = camLook.X, camLook.Z
            local mlen    = math.sqrt(mx*mx + mz*mz)
            if mlen > 0 then mx = mx/mlen; mz = mz/mlen end
            local sx, sz  = -mz, mx

            _cfNCFrame = _cfNCFrame + 1
            local doNC = _cf.noClip and (_cfNCFrame % 30 == 0)

            if _cf.flightActive then
                for _, v in pairs(_cf.activeVehicles) do
                    if v.mainPart and v.mainPart.Parent then
                        _cfUpdateSafety(v.mainPart, v.model, dt)
                    end
                end
            else
                _cfSafeUpMul = 1.0
                _cfSafeDnMul = 1.0
                _cfSafeHorizMul = 1.0
            end

            local spd  = _cf.speed * _cfSafeHorizMul

            local vspdUp = _cf.vertSpeed * _cfSafeUpMul
            local vspdDn = _cf.vertSpeed * _cfSafeDnMul
            local yr   = math.rad(_cfRotYaw)
            local faceX, faceZ = math.sin(yr), -math.cos(yr)

            for _, v in pairs(_cf.activeVehicles) do
                local mp = v.mainPart
                if not mp or not mp.Parent then continue end

                local curVel = _cfVelMap[mp] or V3_ZERO

                if _cf.flightActive then
                    local tx, ty, tz = 0, 0, 0
                    if kW  then tx = tx + mx*spd;        tz = tz + mz*spd  end
                    if kS  then tx = tx - mx*spd;        tz = tz - mz*spd  end
                    if kA  then tx = tx - sx*spd*0.7;    tz = tz - sz*spd*0.7 end
                    if kD  then tx = tx + sx*spd*0.7;    tz = tz + sz*spd*0.7 end
                    if kU  then ty =  vspdUp end
                    if kDn then ty = -vspdDn end

                    local nx, ny, nz

                    if _cf.proxSlow then
                        local origin = mp.CFrame.Position
                        local _proxRay = RaycastParams.new()
                        _proxRay.FilterType = Enum.RaycastFilterType.Exclude
                        _proxRay.FilterDescendantsInstances = {v.model}
                        local dist = _cf.proxSlowDist
                        local dirs = {
                            Vector3.new( dist, 0, 0), Vector3.new(-dist, 0, 0),
                            Vector3.new(0,  dist, 0), Vector3.new(0, -dist, 0),
                            Vector3.new(0, 0,  dist), Vector3.new(0, 0, -dist),
                        }
                        local minDist = math.huge
                        for _, dir in ipairs(dirs) do
                            local hit = workspace:Raycast(origin, dir, _proxRay)
                            if hit then
                                local d = (hit.Position - origin).Magnitude
                                if d < minDist then minDist = d end
                            end
                        end
                        local _proxMul = minDist < dist and math.clamp(minDist / dist, 0.05, 1.0) or 1.0
                        local alpha = math.min(1, _cf.proxSlowSpeed * dt)
                        nx = curVel.X + (tx * _proxMul - curVel.X) * alpha
                        ny = curVel.Y + (ty * _proxMul - curVel.Y) * alpha
                        nz = curVel.Z + (tz * _proxMul - curVel.Z) * alpha
                    else
                        nx = tx
                        ny = ty
                        nz = tz
                    end
                    local newVel = Vector3.new(nx, ny, nz)
                    _cfVelMap[mp] = newVel

                    local pos = mp.CFrame.Position

                    local newPos = Vector3.new(pos.X + nx*dt, pos.Y + ny*dt, pos.Z + nz*dt)

                    if _cf.hoverGlue then
                        _cfHoverRayParams.FilterDescendantsInstances = {v.model}
                        local hHit = workspace:Raycast(pos, Vector3.new(0, -200, 0), _cfHoverRayParams)
                        if hHit then
                            local targetY = hHit.Position.Y + _cf.hoverHeight
                            local deltaY  = targetY - pos.Y
                            local finalY
                            if _cf.proxSlow and math.abs(deltaY) <= 1.5 then
                                finalY = pos.Y + deltaY * math.min(1, 14 * dt)
                            else
                                finalY = targetY
                            end
                            newPos = Vector3.new(newPos.X, finalY, newPos.Z)
                        else
                            newPos = Vector3.new(newPos.X, pos.Y, newPos.Z)
                        end

                        _cfVelMap[mp] = Vector3.new(nx, 0, nz)
                    end

                    local targetCF = CFrame.new(newPos) * CFrame.Angles(0, yr, 0)
                    v.model:PivotTo(targetCF)

                    mp.AssemblyLinearVelocity  = V3_ZERO
                    mp.AssemblyAngularVelocity = V3_ZERO
                else

                    if curVel ~= V3_ZERO then
                        local alpha = math.min(1, CF_DECEL * dt)
                        local nx = curVel.X * (1 - alpha)
                        local ny = curVel.Y * (1 - alpha)
                        local nz = curVel.Z * (1 - alpha)
                        local mag = nx*nx + ny*ny + nz*nz
                        _cfVelMap[mp] = mag > 0.01 and Vector3.new(nx, ny, nz) or nil
                    end

                end

                if doNC and _cf.flightActive then
                    for _, p in pairs(v.model:GetDescendants()) do
                        if p:IsA("BasePart") and p.CanCollide then
                            p.CanCollide = false
                        end
                    end
                end
            end

            _cfWasActive = _cf.flightActive
        end)

        CFBox:AddToggle('CarFlyEnabled', {Text='enable car fly', Default=false, Callback=function(v)
            _cf.enabled = v
            if not v then
                _cf.flightActive = false; _cfRotYaw = 0

                _cf.lastScan = 0
                _cfScan()

                _anchorAllVehicles(false)
                for _, veh in pairs(_cf.activeVehicles) do
                    if veh.model then
                        for _, p in pairs(veh.model:GetDescendants()) do
                            if p:IsA("BasePart") then
                                p.Anchored        = (_cfAnchorCache[p] ~= nil) and _cfAnchorCache[p] or false
                                _cfAnchorCache[p] = nil
                                p.CanCollide      = true
                            end
                        end
                    end
                    if veh.mainPart then
                        veh.mainPart.AssemblyLinearVelocity  = Vector3.zero
                        veh.mainPart.AssemblyAngularVelocity = Vector3.zero
                    end
                end
                _cfAnchorCache = {}
                _cfVelMap = {}
            else
                _cf.lastScan = 0
            end
        end})
        CFBox:AddToggle('CarFlyActive', {Text='activate flight  (b key)', Default=false, Callback=function(v)
            _cf.flightActive = v
            _anchorAllVehicles(v)
        end})
        CFBox:AddToggle('CarFlyNoClip', {Text='noclip', Default=false, Callback=function(v)
            _cf.noClip = v
        end})
        CFBox:AddToggle('CarFlyStabilize', {Text='auto-stabilize', Default=true, Callback=function(v)
            _cf.stabilize = v
        end})
        CFBox:AddSlider('CarFlySpeed',    {Text='flight speed',    Default=10, Min=1, Max=200, Rounding=0, Callback=function(v) _cf.speed     = v end})
        CFBox:AddSlider('CarFlyVertSpeed',{Text='vertical speed',  Default=10, Min=1, Max=200, Rounding=0, Callback=function(v) _cf.vertSpeed = v end})
        CFBox:AddSlider('CarFlyRotSpeed', {Text='rotation speed',  Default=3,  Min=1, Max=10,  Rounding=0, Callback=function(v) _cf.rotSpeed  = v end})
        CFBox:AddDivider()
        CFBox:AddToggle('CarFlySmoothSlow', {Text='smooth slow', Default=false, Callback=function(v)
            _cf.proxSlow = v
        end})
        CFBox:AddSlider('CarFlyProxSlowDist', {Text='detect distance (studs)', Default=6, Min=1, Max=30, Rounding=0, Callback=function(v)
            _cf.proxSlowDist = v
        end})
        CFBox:AddSlider('CarFlyProxSlowSpeed', {Text='slow down speed', Default=5, Min=1, Max=20, Rounding=0, Callback=function(v)
            _cf.proxSlowSpeed = v
        end})
        CFBox:AddDivider()
        CFBox:AddToggle('CarFlyHoverGlue', {Text='hover', Default=false, Callback=function(v)
            _cf.hoverGlue = v
        end})
        CFBox:AddSlider('CarFlyHoverHeight', {Text='hover height (studs)', Default=3, Min=2, Max=6, Rounding=0, Callback=function(v)
            _cf.hoverHeight = v
        end})


        InfoBox:AddLabel('b  =  toggle flight on/off')
        InfoBox:AddLabel('w a s d  =  move')
        InfoBox:AddLabel('n  =  go up')
        InfoBox:AddLabel('v  =  go down')
        InfoBox:AddLabel('q  =  rotate left')
        InfoBox:AddLabel('e  =  rotate right')
    end

    end

    _buildCarFly()

    do
        local MiscBox = Tabs.Misc:AddLeftGroupbox('keybind')

        local _kbEntries = {}
        local _kbGui     = nil
        local _kbVisible = false
        local _kbPos     = UDim2.fromOffset(20, 120)

        local function _setReg(key, val)
            if Toggles[key] then
                pcall(function() Toggles[key]:SetValue(val) end)
            elseif Options[key] then
                pcall(function() Options[key]:SetValue(val) end)
            end
        end

        local function _kbAdd(label, callback)
            local e = { label=label, key=nil, state=false, shown=false, callback=callback }
            table.insert(_kbEntries, e)
            return e
        end

        local _kbLootEntry = _kbAdd("Insta Loot", function(v)
            if v then
                task.spawn(function()
                    local tcp = Players.LocalPlayer:FindFirstChild("TCP")
                    if not tcp then return end
                    for i = 1, 25 do pcall(function() tcp:FireServer(12, i, true) end) end
                end)
            end
        end)
        _kbLootEntry.momentary = true

        _kbAdd("Free Cam", function(v) _setReg("FreeCamEnabled", v) end)

        _kbAdd("X-Ray", function(v) _setReg("XrayEnabled", v) end)

        _kbAdd("Zone ESP (Safe+NoBuild)", function(v)
            _setReg("SafeZoneCharm", v)
            _setReg("NoBuildZoneCharm", v)
        end)

        _kbAdd("Vehicle ESP (Car/ATV/Boat/Heli)", function(v)
            _setReg("CarEspEnabled",  v)
            _setReg("AtvEspEnabled",  v)
            _setReg("BoatEspEnabled", v)
            _setReg("HeliEspEnabled", v)
        end)

        _kbAdd("All Ores ESP (Nitrate/Stone/Iron)", function(v)
            _setReg("NitrateEspEnabled", v)
            _setReg("StoneEspEnabled",   v)
            _setReg("IronEspEnabled",    v)
        end)

        _kbAdd("All Items ESP", function(v)
            _setReg("LootEsp2Master", v)
            _setReg("LootEsp2_Bucket",   v)
            _setReg("LootEsp2_Box",      v)
            _setReg("LootEsp2_Chest",    v)
            _setReg("LootEsp2_Crafting", v)
            _setReg("LootEsp2_Crate",    v)
            _setReg("LootEsp2_Vault",    v)
            _setReg("LootEsp2_Gas",      v)
        end)

        _kbAdd("Backpack ESP", function(v) _setReg("BagEspEnabled", v) end)

        _kbAdd("Claim Totem ESP", function(v) _setReg("TotemEspEnabled", v) end)

        _kbAdd("Jetpack Fly", function(v) _setReg("JetpackEnabled", v) end)

        _kbAdd("Car Hover", function(v) _setReg("CarFlyHoverGlue", v) end)

        _kbAdd("Long Neck", function(v)
            _LN.enabled = v
            _lnApply(v)
            pcall(function() Toggles.LongNeckToggle:SetValue(v) end)
        end)

        local _panel = nil

        local function _buildPanel()
            if _kbGui then pcall(function() _kbGui:Destroy() end); _kbGui = nil; _panel = nil end
            if not _kbVisible then return end

            local visEntries = {}
            for _, e in ipairs(_kbEntries) do
                if e.shown then table.insert(visEntries, e) end
            end

            _kbGui = Instance.new("ScreenGui")
            _kbGui.Name = "TH_KbList"
            _kbGui.ResetOnSpawn = false
            _kbGui.IgnoreGuiInset = true
            _kbGui.DisplayOrder = 600
            pcall(function() _kbGui.Parent = CoreGui end)
            if not _kbGui.Parent then _kbGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

            local C_BG     = Color3.fromRGB(10, 10, 10)
            local C_ACCENT = _uiAccentColor
            local C_WHITE  = Color3.fromRGB(255, 255, 255)

            local PANEL_W = 210
            local ROW_H   = 16
            local TITLE_H = 18
            local PAD_X   = 7
            local totalH  = TITLE_H + #visEntries * ROW_H + 6

            if _kbPos == UDim2.fromOffset(20, 120) then
                local _vpCam = workspace.CurrentCamera
                local _vpW   = _vpCam and _vpCam.ViewportSize.X or 1920
                _kbPos = UDim2.fromOffset(math.floor(_vpW / 2) - math.floor(PANEL_W / 2), 4)
            end

            local panel = Instance.new("Frame", _kbGui)
            panel.Size                   = UDim2.fromOffset(PANEL_W, totalH)
            panel.Position               = _kbPos
            panel.BackgroundColor3       = C_BG
            panel.BackgroundTransparency = 0
            panel.BorderSizePixel        = 0
            panel.ClipsDescendants       = false
            _panel = panel

            local accentLine = Instance.new("Frame", panel)
            accentLine.Size             = UDim2.new(1, 0, 0, 2)
            accentLine.Position         = UDim2.fromOffset(0, 0)
            accentLine.BackgroundColor3 = C_ACCENT
            accentLine.BorderSizePixel  = 0

            local titleLbl = Instance.new("TextLabel", panel)
            titleLbl.Size                   = UDim2.new(1, 0, 0, TITLE_H)
            titleLbl.Position               = UDim2.fromOffset(0, 2)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text                   = "keybinds"
            titleLbl.TextColor3             = C_WHITE
            titleLbl.TextSize               = 10
            titleLbl.FontFace               = _buterFont
            titleLbl.TextXAlignment         = Enum.TextXAlignment.Center

            local _drag      = false
            local _dragOff   = Vector2.new(0, 0)
            local _panAbsPos = Vector2.new(_kbPos.X.Offset, _kbPos.Y.Offset)

            panel.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1
                or inp.UserInputType == Enum.UserInputType.Touch then
                    _drag = true
                    _dragOff = Vector2.new(
                        inp.Position.X - _panAbsPos.X,
                        inp.Position.Y - _panAbsPos.Y
                    )
                    inp.Changed:Connect(function()
                        if inp.UserInputState == Enum.UserInputState.End then _drag = false end
                    end)
                end
            end)
            UserInputService.InputChanged:Connect(function(inp)
                if not _drag then return end
                if inp.UserInputType == Enum.UserInputType.MouseMovement
                or inp.UserInputType == Enum.UserInputType.Touch then
                    local nx = inp.Position.X - _dragOff.X
                    local ny = inp.Position.Y - _dragOff.Y
                    _panAbsPos = Vector2.new(nx, ny)
                    local np   = UDim2.fromOffset(nx, ny)
                    panel.Position = np
                    _kbPos = np
                end
            end)

            local BADGE_W  = 36
            local CHECK_W  = 12
            for i, entry in ipairs(visEntries) do
                local yOff = TITLE_H + (i - 1) * ROW_H + 4

                local lbl = Instance.new("TextLabel", panel)
                lbl.Size                   = UDim2.new(1, -(BADGE_W + PAD_X + 2), 0, ROW_H)
                lbl.Position               = UDim2.fromOffset(PAD_X, yOff)
                lbl.BackgroundTransparency = 1
                lbl.Text                   = entry.label
                lbl.TextColor3             = C_WHITE
                lbl.TextSize               = 9
                lbl.FontFace               = _buterFont
                lbl.TextXAlignment         = Enum.TextXAlignment.Left
                lbl.TextTruncate           = Enum.TextTruncate.AtEnd

                local badge = Instance.new("TextButton", panel)
                badge.Size                   = UDim2.fromOffset(BADGE_W, ROW_H - 2)
                badge.Position               = UDim2.new(1, -(BADGE_W + 2), 0, yOff + 1)
                badge.BackgroundTransparency = 1
                badge.BorderSizePixel        = 0
                badge.Text                   = entry.key and ("["..entry.key.Name.."]") or "[ ]"
                badge.TextColor3             = C_WHITE
                badge.TextSize               = 8
                badge.FontFace               = _buterFont
                badge.AutoButtonColor        = false

                local _listening  = false
                local _listenConn = nil

                local function _refreshBadge()
                    badge.Text       = entry.key and ("["..entry.key.Name.."]") or "[ ]"
                    badge.TextColor3 = C_WHITE
                end

                badge.MouseButton1Click:Connect(function()
                    if _listening then
                        entry.key = nil
                        if _listenConn then _listenConn:Disconnect(); _listenConn = nil end
                        _listening = false; _refreshBadge(); return
                    end
                    _listening = true
                    badge.Text       = "[?]"
                    badge.TextColor3 = C_ACCENT
                    _listenConn = UserInputService.InputBegan:Connect(function(inp, gp)
                        if gp then return end
                        if inp.KeyCode == Enum.KeyCode.Unknown then return end
                        entry.key = inp.KeyCode
                        if _listenConn then _listenConn:Disconnect(); _listenConn = nil end
                        _listening = false; _refreshBadge()
                    end)
                end)
            end
        end

        UserInputService.InputBegan:Connect(function(inp, gp)
            if gp then return end
            for _, entry in ipairs(_kbEntries) do
                if entry.shown and entry.key and inp.KeyCode == entry.key then
                    if entry.momentary then
                        pcall(function() entry.callback(true) end)
                    else
                        entry.state = not entry.state
                        pcall(function() entry.callback(entry.state) end)
                        _notify("Keybind", entry.label..": "..(entry.state and "ON" or "OFF"), 1.5)
                    end
                end
            end
        end)

        MiscBox:AddToggle('KbListVisible', {Text='show keybind list', Default=false,
            Callback=function(v)
                _kbVisible = v
                _buildPanel()
            end})

        MiscBox:AddDivider()

        for _, entry in ipairs(_kbEntries) do
            local _capEntry = entry
            MiscBox:AddToggle('KbShow_' .. _capEntry.label:gsub('[^%w]','_'), {
                Text    = _capEntry.label,
                Default = false,
                Callback = function(v)
                    _capEntry.shown = v
                    if _kbVisible then _buildPanel() end
                end,
            })
        end

    end

        do
            local FCBox = Tabs.Misc:AddRightGroupbox('free cam')

            local _fc = {
                enabled = false,
                speed   = 10,
                part    = "top",
            }
            local _fcOffset = Vector3.zero
            local _fcConn   = nil

            local function _fcGetParts()
                local ok, mid, bot, top = pcall(function()
                    local _c = workspace:FindFirstChild("Const")
                    local _i = _c and _c:FindFirstChild("Ignore")
                    local lc = _i and _i:FindFirstChild("LocalCharacter")
                    if not lc then return nil, nil, nil end
                    return lc.Middle, lc.Bottom, lc.Top
                end)
                if ok and mid then return mid, bot, top end
                return nil, nil, nil
            end

            local function _fcStop()
                if _fcConn then _fcConn:Disconnect(); _fcConn = nil end
                _fcOffset = Vector3.zero
                pcall(function()
                    local m, b, t = _fcGetParts()
                    if m then m.CanCollide = true end
                    if b then b.CanCollide = true end
                    if t then t.CanCollide = true end
                end)
            end

            local function _fcStart()
                _fcStop()
                local middle, bottom, top = _fcGetParts()
                if not middle then return end

                middle.CanCollide = false
                bottom.CanCollide = false
                top.CanCollide    = false

                local mdpos = middle.CFrame
                local bmpos = bottom.CFrame
                local tppos = top.CFrame
                _fcOffset   = Vector3.zero

                _fcConn = RunService.Heartbeat:Connect(function(delta)
                    if not _fc.enabled then return end
                    local m = middle
                    if not m or not m.Parent then return end

                    if _fc.part == "middle" then m.CFrame      = mdpos end
                    if _fc.part == "bottom" then bottom.CFrame = bmpos end
                    if _fc.part == "top"    then top.CFrame    = tppos end

                    local camLook = workspace.CurrentCamera.CFrame.LookVector
                    local dir     = Vector3.zero
                    local UIS     = UserInputService
                    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + camLook end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - camLook end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + Vector3.new(-camLook.Z, 0, camLook.X) end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir + Vector3.new(camLook.Z, 0, -camLook.X) end
                    if dir ~= Vector3.zero then dir = dir.Unit end

                    _fcOffset = _fcOffset + (dir * delta * _fc.speed)

                    if _fc.part == "middle" then m.CFrame      = mdpos + _fcOffset end
                    if _fc.part == "bottom" then bottom.CFrame = bmpos + _fcOffset end
                    if _fc.part == "top"    then top.CFrame    = tppos + _fcOffset end

                    m.AssemblyLinearVelocity      = Vector3.zero
                    bottom.AssemblyLinearVelocity = Vector3.zero
                    top.AssemblyLinearVelocity    = Vector3.zero
                end)
            end

            FCBox:AddToggle('FreeCamEnabled', {
                Text    = 'free cam',
                Default = false,
                Callback = function(v)
                    _fc.enabled = v
                    if v then _fcStart() else _fcStop() end
                end,
            })
            FCBox:AddSlider('FreeCamSpeed', {
                Text     = 'speed',
                Default  = 10,
                Min      = 1,
                Max      = 150,
                Rounding = 0,
                Suffix   = ' sps',
                Compact  = false,
                Callback = function(v) _fc.speed = v end,
            })
            FCBox:AddLabel('w/s/a/d  =  move')

        end

    do
        local UITab = Window:AddTab("ui settings")

        local MenuGroup = UITab:AddLeftGroupbox("menu")
        MenuGroup:AddLabel("Menu bind")
            :AddKeyPicker("MenuKeybind", {Default = "RightShift", NoUI = true, Text = "Menu keybind"})
        Library.ToggleKeybind = Options.MenuKeybind



        MenuGroup:AddToggle("ShowCustomCursor", {
            Text    = "Custom Cursor",
            Default = true,
            Callback = function(v) Library.ShowCustomCursor = v end,
        })
        MenuGroup:AddDropdown("NotificationSide", {
            Values  = {"Left", "Right"},
            Default = "Right",
            Text    = "Notification Side",
            Callback = function(v) Library:SetNotifySide(v) end,
        })
        MenuGroup:AddButton({Text = "Unload", Func = function() Library:Unload() end})

        do
            local UIMoverGroup = UITab:AddRightGroupbox("ui mover")
            UIMoverGroup:AddLabel("drag health / food bars")

            local _uiMoverEnabled  = false
            local _uiMoverConns    = {}
            local _uiOrigPositions = {}

            local _UI_TARGETS = {
                { name = "Vitals",       label = "health / food / water" },
                { name = "CompassFrame", label = "compass"               },
                { name = "Crosshair",    label = "crosshair"             },
                { name = "Indicators",   label = "indicators"            },
                { name = "Map",          label = "map"                   },
                { name = "BottomCenter", label = "bottom center"         },
            }

            local function _findFrame(_, name)
                local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
                if not pg then return nil end
                return pg:FindFirstChild(name, true)
            end

            local function _makeDraggable(frame)
                if not frame then return end
                frame.Active = true
                if not _uiOrigPositions[frame] then
                    _uiOrigPositions[frame] = frame.Position
                end
                local dragging, dragStart, startPos = false, nil, nil
                local UIS2 = UserInputService
                local c1 = frame.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging  = true
                        dragStart = UIS2:GetMouseLocation()
                        startPos  = frame.Position
                    end
                end)
                local c2 = UIS2.InputChanged:Connect(function(inp)
                    if not dragging then return end
                    if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                        local cur   = UIS2:GetMouseLocation()
                        local delta = cur - dragStart
                        frame.Position = UDim2.new(
                            startPos.X.Scale, startPos.X.Offset + delta.X,
                            startPos.Y.Scale, startPos.Y.Offset + delta.Y
                        )
                    end
                end)
                local c3 = UIS2.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                return {c1, c2, c3}
            end

            local function _enableMover()
                for _, t in ipairs(_UI_TARGETS) do
                    local frame = _findFrame(nil, t.name)
                    if frame then
                        local conns = _makeDraggable(frame)
                        if conns then
                            for _, c in ipairs(conns) do
                                table.insert(_uiMoverConns, c)
                            end
                        end
                    end
                end
            end

            local function _disableMover()
                for _, c in ipairs(_uiMoverConns) do
                    pcall(function() c:Disconnect() end)
                end
                _uiMoverConns = {}
            end

            UIMoverGroup:AddToggle("UIMoverEnabled", {
                Text    = "enable ui mover",
                Default = false,
                Callback = function(v)
                    _uiMoverEnabled = v
                    if v then _enableMover() else _disableMover() end
                end,
            })
            UIMoverGroup:AddLabel("enable then drag any bar")
            UIMoverGroup:AddButton({Text = "Reset Positions", Func = function()
                _disableMover()
                for frame, origPos in pairs(_uiOrigPositions) do
                    pcall(function()
                        if frame and frame.Parent then
                            frame.Position = origPos
                        end
                    end)
                end
                if _uiMoverEnabled then _enableMover() end
            end})
        end

        ThemeManager:SetLibrary(Library)
        SaveManager:SetLibrary(Library)
        SaveManager:IgnoreThemeSettings()
        SaveManager:SetIgnoreIndexes({"MenuKeybind"})
        ThemeManager:SetFolder("BuferCel")
        SaveManager:SetFolder("BuferCel/trident")
        SaveManager:BuildConfigSection(UITab)
        ThemeManager:ApplyToTab(UITab)
        SaveManager:LoadAutoloadConfig()

        task.defer(function()
            pcall(function() ThemeManager:ApplyTheme("Fatality") end)
        end)
    end

    do
        local RS = game:GetService("ReplicatedStorage")

        local SKIN_LIST = {

            {name="Woodland",   rarity="Common"},
            {name="Slate",      rarity="Common"},
            {name="Scale",      rarity="Common"},
            {name="Melon",      rarity="Common"},
            {name="GunCamo",    rarity="Common"},
            {name="Imperial",   rarity="Common"},
            {name="Floral",     rarity="Common"},
            {name="ForestCamo", rarity="Common"},

            {name="Asylum",     rarity="Rare"},
            {name="Bones",      rarity="Rare"},
            {name="BlackAndWhite", rarity="Rare"},
            {name="Corruption", rarity="Rare"},
            {name="Danger",     rarity="Rare"},
            {name="Webbed",     rarity="Rare"},
            {name="GreenWebbed",rarity="Rare"},
            {name="Clipped",    rarity="Rare"},

            {name="Eyes",       rarity="Exotic"},
            {name="Frost",      rarity="Exotic"},
            {name="Frozen",     rarity="Exotic"},
            {name="Galaxy",     rarity="Exotic"},
            {name="Golden",     rarity="Exotic"},
            {name="Jack",       rarity="Exotic"},
            {name="Magma",      rarity="Exotic"},
            {name="Matrix",     rarity="Exotic"},
            {name="Obsidian",   rarity="Exotic"},
            {name="RadioActive",rarity="Exotic"},
            {name="Rainbow",    rarity="Exotic"},
            {name="Trippy",     rarity="Exotic"},
            {name="Universe",   rarity="Exotic"},
            {name="Void",       rarity="Exotic"},
            {name="Water",      rarity="Exotic"},
            {name="Groovy",     rarity="Exotic"},
            {name="FrostCamo",  rarity="Exotic"},
            {name="Studs",      rarity="Exotic"},
            {name="PinkCamo",   rarity="Exotic"},
            {name="Troll",      rarity="Exotic"},
            {name="CyberNet",   rarity="Exotic"},
            {name="Bree",       rarity="Exotic"},

            {name="SpongeBob",    rarity="Limited"},
            {name="AmongUs",      rarity="Limited"},
            {name="Checkerboard", rarity="Limited"},
            {name="Banana",       rarity="Limited"},
            {name="Steff",        rarity="Limited"},
            {name="Grass",        rarity="Limited"},
        }

        local RARITY_COLORS = {
            Common  = Color3.fromRGB(180, 180, 180),
            Rare    = Color3.fromRGB(80,  140, 255),
            Exotic  = Color3.fromRGB(255, 160, 40),
            Limited = Color3.fromRGB(255, 80,  80),
        }

        local _skinCache = {}
        local function _getSkinModule(name)
            if _skinCache[name] then return _skinCache[name] end
            local ok, m = pcall(function()
                return RS.Shared.ItemSkins.GenericSkinInfo:FindFirstChild(name)
            end)
            if not ok or not m then return nil end
            local ok2, data = pcall(require, m)
            if ok2 and type(data) == "table" then
                _skinCache[name] = data
                return data
            end
            return nil
        end

        local function _getLocalHandModel()
            local fps = workspace:FindFirstChild("Const")
                and workspace.Const:FindFirstChild("Ignore")
                and workspace.Const.Ignore:FindFirstChild("FPSArms")
            if fps then

                local hm = fps:FindFirstChild("HandModel")
                if hm then return hm end

                for _, v in ipairs(fps:GetChildren()) do
                    if v:IsA("Model") then return v end
                end

                for _, v in ipairs(fps:GetDescendants()) do
                    if v:IsA("Model") and v:FindFirstChildWhichIsA("MeshPart") then
                        return v
                    end
                end
            end
            return nil
        end

        local _currentSkin = "None"
        local _autoReapply = false
        local _autoConn = nil

        local function _applySkin(skinName)
            if skinName == "None" then
                _currentSkin = "None"
                return
            end
            local data = _getSkinModule(skinName)
            if not data then return end
            local fn = data.GetApplyFunction
            if type(fn) ~= "function" then return end
            local hm = _getLocalHandModel()
            if not hm then return end

            local weaponName = _equippedItem and _equippedItem.name
            local skinners = RS.Shared.ItemSkins.Skinners
            local applied = false

            local skinnerScript = weaponName and skinners:FindFirstChild(weaponName)
            if not skinnerScript then
                skinnerScript = skinners:GetChildren()[1]
            end

            if skinnerScript then
                local okS, skinnerData = pcall(require, skinnerScript)
                if okS and type(skinnerData) == "table" then
                    local _typeToClass = {
                        Color3    = "Color3Value",
                        number    = "NumberValue",
                        string    = "StringValue",
                        boolean   = "BoolValue",
                        BrickColor= "BrickColorValue",
                        Vector3   = "Vector3Value",
                    }
                    local function _seedValues(source)
                        for attrKey, attrVal in pairs(source) do
                            local cls = _typeToClass[typeof(attrVal)]
                            if cls then
                                local existing = hm:FindFirstChild(attrKey)
                                if existing then pcall(function() existing:Destroy() end) end
                                pcall(function()
                                    local inst = Instance.new(cls)
                                    inst.Name  = attrKey
                                    inst.Value = attrVal
                                    inst.Parent = hm
                                end)
                            end
                        end
                    end
                    _seedValues(skinnerData)
                    _seedValues(data)

                    if not applied then
                        local okC, applierC = pcall(fn, skinnerData)
                        if okC and type(applierC) == "function" then
                            local okC2 = pcall(applierC, hm)
                            if okC2 then applied = true end
                        end
                    end

                    if not applied then
                        local okD, errD = pcall(fn, hm, skinnerData)
                        if okD and type(errD) ~= "function" then
                            applied = true
                        elseif okD and type(errD) == "function" then
                            local okD2 = pcall(errD)
                            if okD2 then applied = true end
                        end
                    end

                    if not applied and type(data.SkinAll) == "function" then
                        local okE = pcall(data.SkinAll, data, hm, skinnerData)
                        if okE then
                            applied = true
                        else
                            local okE2 = pcall(data.SkinAll, hm, skinnerData)
                            if okE2 then applied = true end
                        end
                    end

                    if not applied and type(data.ColorAll) == "function" then
                        local okF = pcall(data.ColorAll, data, hm, skinnerData)
                        if okF then
                            applied = true
                        else
                            local okF2 = pcall(data.ColorAll, hm, skinnerData)
                            if okF2 then applied = true end
                        end
                    end

                    if not applied then
                        local okA, applier = pcall(fn, hm)
                        if okA and type(applier) == "function" then
                            local okA2 = pcall(applier, skinnerData)
                            if okA2 then applied = true end
                        end
                    end

                    if not applied then
                        local okB, errB = pcall(fn, skinnerData, hm)
                        if okB and type(errB) ~= "function" then
                            applied = true
                        end
                    end
                end
            end

            if applied then
                _currentSkin = skinName
            end
        end

        local function _startAutoReapply()
            if _autoConn then _autoConn:Disconnect(); _autoConn = nil end

            task.spawn(function()
                local lastHM = nil
                local hmWasNil = false
                while _autoReapply do
                    task.wait(0.3)
                    if _currentSkin == "None" then continue end
                    local hm = _getLocalHandModel()
                    if not hm then

                        if lastHM ~= nil then hmWasNil = true end
                        lastHM = nil
                    elseif hm ~= lastHM or hmWasNil then
                        lastHM = hm
                        hmWasNil = false
                        task.wait(0.15)
                        _applySkin(_currentSkin)
                    end
                end
            end)
        end

        local skLeft  = Tabs.Skins:AddLeftGroupbox("skin changer")

        skLeft:AddToggle("SkinEnabled", {
            Text    = "enable skin changer",
            Default = false,
            Callback = function(v)
                _autoReapply = v
                if v then
                    _startAutoReapply()
                    if _currentSkin ~= "None" then _applySkin(_currentSkin) end
                end
            end,
        })

        local skinDropValues = {"None"}
        for _, s in ipairs(SKIN_LIST) do
            table.insert(skinDropValues, s.name)
        end

        skLeft:AddDropdown("SkinSelect", {
            Text    = "select skin",
            Values  = skinDropValues,
            Default = "None",
            Callback = function(v)
                _currentSkin = v
                if Toggles.SkinEnabled.Value and v ~= "None" then
                    _applySkin(v)
                end
            end,
        })

        skLeft:AddButton({
            Text = "  apply now  ",
            Func = function()
                if _currentSkin ~= "None" then
                    _applySkin(_currentSkin)
                end
            end,
        })

        skLeft:AddDivider()

        skLeft:AddLabel("all skins work on all weapons")

    end

    _notify('buter.cel', 'discord.gg/MvDnxsRFb', 4)

end

_selectedScript = "trident"
_buildMainUI()

-- Scrollbar patch: make LinoriaLib tab scrollbars visible
task.spawn(function()
    task.wait(0.5)
    local function patchScrollbars(parent)
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("ScrollingFrame") then
                obj.ScrollBarThickness         = 4
                obj.ScrollBarImageColor3       = Color3.fromRGB(180, 180, 180)
                obj.ScrollBarImageTransparency = 0.3
            end
        end
    end
    pcall(function() patchScrollbars(game:GetService("CoreGui")) end)
    pcall(function() patchScrollbars(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")) end)
    local function watchFor(guiRoot)
        pcall(function()
            guiRoot.DescendantAdded:Connect(function(obj)
                if obj:IsA("ScrollingFrame") then
                    task.wait()
                    obj.ScrollBarThickness         = 4
                    obj.ScrollBarImageColor3       = Color3.fromRGB(180, 180, 180)
                    obj.ScrollBarImageTransparency = 0.3
                end
            end)
        end)
    end
    watchFor(game:GetService("CoreGui"))
    pcall(function()
        watchFor(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
    end)
end)

do
    local _pcPlayers = game:GetService("Players")
    local _pcGui = Instance.new("ScreenGui")
    _pcGui.Name = "BH_PlayerCount"
    _pcGui.ResetOnSpawn = false
    _pcGui.IgnoreGuiInset = true
    _pcGui.DisplayOrder = 9998
    pcall(function() _pcGui.Parent = game:GetService("CoreGui") end)
    if not _pcGui.Parent then _pcGui.Parent = _pcPlayers.LocalPlayer:WaitForChild("PlayerGui") end

    local box = Instance.new("Frame", _pcGui)
    box.Name = "PCBox"
    box.Size = UDim2.fromOffset(44, 26)
    box.Position = UDim2.new(1, -52, 0, 8)
    box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    box.BorderSizePixel = 0
    box.ZIndex = 2
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 0)
    local _boxStroke = Instance.new("UIStroke", box)
    _boxStroke.Color = Color3.fromRGB(40, 40, 40)
    _boxStroke.Thickness = 1

    local labelTop = Instance.new("TextLabel", box)
    labelTop.Size = UDim2.new(1, 0, 0, 11)
    labelTop.Position = UDim2.fromOffset(0, 2)
    labelTop.BackgroundTransparency = 1
    labelTop.Text = "player"
    labelTop.TextColor3 = Color3.fromRGB(120, 120, 120)
    labelTop.FontFace = _buterFont
    labelTop.TextSize = 7
    labelTop.ZIndex = 3

    local labelCount = Instance.new("TextLabel", box)
    labelCount.Size = UDim2.new(1, 0, 0, 14)
    labelCount.Position = UDim2.fromOffset(0, 11)
    labelCount.BackgroundTransparency = 1
    labelCount.Text = tostring(#_pcPlayers:GetPlayers())
    labelCount.TextColor3 = Color3.fromRGB(255, 255, 255)
    labelCount.FontFace = _buterFont
    labelCount.TextSize = 11
    labelCount.ZIndex = 3

    local function _updateCount()
        labelCount.Text = tostring(#_pcPlayers:GetPlayers())
    end
    _pcPlayers.PlayerAdded:Connect(_updateCount)
    _pcPlayers.PlayerRemoving:Connect(function()
        task.wait()
        _updateCount()
    end)

    local _pcDragging, _pcDragStart, _pcBoxStart = false, nil, nil
    box.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            _pcDragging  = true
            _pcDragStart = input.Position
            _pcBoxStart  = box.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    _pcDragging = false
                end
            end)
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if _pcDragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement or
            input.UserInputType == Enum.UserInputType.Touch
        ) then
            local d = input.Position - _pcDragStart
            box.Position = UDim2.new(
                _pcBoxStart.X.Scale, _pcBoxStart.X.Offset + d.X,
                _pcBoxStart.Y.Scale, _pcBoxStart.Y.Offset + d.Y
            )
        end
    end)
end
