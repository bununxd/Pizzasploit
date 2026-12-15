
if not game:IsLoaded() then game.Loaded:Wait() end
while not game:GetService("Players").LocalPlayer do task.wait() end

local CFG = {
    TITLE_TEXT = "PIZZASPLOIT",
    TITLE_AUTHOR = "BY BUNUNXD",
    TITLE_TAG = "Standard",
    TITLE_ICON_ID = "5822600836",
    START_OPEN = true,
    FlingPower = 9000,
    SpinPower = 400,
    FlingDuration = 0.1,
    RENDER_BIND_NAME = "ESP_Lock_GUI_Aim",
    ESP_BIND_NAME = "ESP_Lock_GUI_ESP",
    CAMERA_BLOCK_ACTION = "ESP_Lock_BlockCameraInput",
    LEGACY_ATTR_PREFIX = "ESP_Lock_",
    FPS_DEFAULT = 60,
    SPECTATE_DISTANCE = 12,
}

-- fling tuning

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local genv = (type(getgenv) == "function" and getgenv()) or _G


local floor = math.floor
local clamp = math.clamp
local sqrt = math.sqrt
local exp = math.exp
local maxn = math.max
local minn = math.min
local huge = math.huge
local absn = math.abs
local rad = math.rad
local deg = math.deg
local atan2 = math.atan2
local acos = math.acos

local NAME_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
local function randomName()
    local n = math.random(9, 14)
    local out = table.create(n)
    for i = 1, n do
        local k = math.random(1, #NAME_CHARS)
        out[i] = NAME_CHARS:sub(k, k)
    end
    return table.concat(out)
end

CFG.GUI_NAME = randomName()
CFG.HL_NAME = randomName()

--// Look
local THEME = {
    Shell = Color3.fromRGB(10, 10, 10),
    ShellLine = Color3.fromRGB(38, 38, 38),
    CardLine = Color3.fromRGB(52, 52, 52),
    Window = Color3.fromRGB(16, 16, 16),
    Title = Color3.fromRGB(16, 16, 16),
    Side = Color3.fromRGB(8, 8, 8),
    Row = Color3.fromRGB(14, 14, 14),
    RowActive = Color3.fromRGB(58, 58, 58),
    Button = Color3.fromRGB(23, 23, 23),
    ButtonActive = Color3.fromRGB(64, 64, 64),
    ButtonLine = Color3.fromRGB(48, 48, 48),
    Line = Color3.fromRGB(32, 32, 32),
    Text = Color3.fromRGB(205, 205, 205),
    Dim = Color3.fromRGB(122, 122, 122),
    On = Color3.fromRGB(255, 255, 255),
    Off = Color3.fromRGB(20, 20, 20),
    Track = Color3.fromRGB(23, 23, 23),
    Fill = Color3.fromRGB(240, 240, 240),
    Ink = Color3.fromRGB(8, 8, 8),
    InkDim = Color3.fromRGB(100, 100, 100),
    Accent = Color3.fromRGB(240, 240, 240),
    PanelT = 0.06,
}
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local STAR_ON = Color3.fromRGB(246, 128, 32) -- brand accent, pizza orange (was yellow 255,214,10)
local STAR_OFF = Color3.fromRGB(90, 90, 90)

--// Helpers
local function tween(object, properties, duration, style, direction)
    local t = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out),
        properties
    )
    t:Play()
    return t
end

local function round(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
    return c
end

local function keyToString(key)
    if typeof(key) ~= "EnumItem" then return "K:E" end
    if key.EnumType == Enum.KeyCode then return "K:" .. key.Name end
    if key.EnumType == Enum.UserInputType then return "M:" .. key.Name end
    return "K:E"
end

local function stringToKey(value, fallback)
    fallback = fallback or Enum.KeyCode.E
    if type(value) ~= "string" then return fallback end
    local kind, name = value:match("^([KM]):([%w_]+)$")
    if kind == "K" then
        local ok, result = pcall(function() return Enum.KeyCode[name] end)
        if ok and result then return result end
    elseif kind == "M" then
        local ok, result = pcall(function() return Enum.UserInputType[name] end)
        if ok and (result == Enum.UserInputType.MouseButton1
            or result == Enum.UserInputType.MouseButton2
            or result == Enum.UserInputType.MouseButton3) then
            return result
        end
    end
    return fallback
end

local function isFiniteNumber(value)
    return type(value) == "number" and value == value
        and value ~= huge and value ~= -huge
end

local function isPointerBegin(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function pointerPos(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        local inset = GuiService:GetGuiInset()
        return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
    end
    return UserInputService:GetMouseLocation()
end

local function shortKeyName(key)
    if typeof(key) ~= "EnumItem" or key == Enum.KeyCode.Unknown then return "none" end
    if key == Enum.UserInputType.MouseButton1 then return "mouse1" end
    if key == Enum.UserInputType.MouseButton2 then return "rmb" end
    if key == Enum.UserInputType.MouseButton3 then return "mouse3" end
    if key.EnumType == Enum.KeyCode then return key.Name:lower() end
    return "none"
end

--// Settings
local state = {
    ESP = false, ShowName = true, ShowDistance = true, ShowHealth = true, ShowTool = false,
    ShowBox = true, BoxStyle = "Full", BoxFill = false,
    ShowTracer = false, TracerOrigin = "Bottom", TracerThickness = 1,
    ShowHighlight = false, TeamColor = false, HideTeammates = false,
    FadeWithDistance = true, TextSize = 14,
    ESPColor = Color3.fromRGB(255, 255, 255),
    FriendColor = Color3.fromRGB(90, 170, 255),
    EnemyColor = Color3.fromRGB(255, 70, 70),
    MaxESPDistance = 3000,
    ShowSkeleton = false, ShowChams = false, ChamsOpacity = 50,
    OutlineGlobal = true, ChamsGlobal = true,
    OutlineColor = Color3.fromRGB(255, 255, 255),
    ChamsColor = Color3.fromRGB(255, 255, 255),

    Lock = false, HoldMode = false, MaxLockDistance = 500,
    IgnoreTeammates = false,
    WallCheck = true, UseFOV = true, FOVRadius = 100,
    ShowFOV = true, Sensitivity = 0.4, LeashAngle = 20,
    TargetBone = "UpperTorso", RandomizeBone = false,
    LockKey = Enum.UserInputType.MouseButton2,
    CircleColor = Color3.fromRGB(255, 255, 255),
    MenuKey = Enum.KeyCode.RightShift,
    AimType = "Mouse",
    HealthCheck = false, StickyAim = false, Humanized = false,
    RageMethod = false, RageType = "Camera Teleport",

    SilentAim = false, SilentAimToggleKey = Enum.KeyCode.E,
    SilentAimKey = Enum.UserInputType.MouseButton1,
    SilentAimMode = "Always", SilentAimFOV = 80, SilentAimBone = "Head",
    SilentAimDistance = 500, SilentAimShowFOV = true,
    SilentAimWallCheck = false, SilentAimIgnoreTeammates = true,
    SilentAimHealthCheck = false, SilentAimSticky = false,

    TriggerBot = false, TriggerBotKey = Enum.KeyCode.Q,
    TriggerBotTeamCheck = true, TriggerBotWallCheck = true,
    TriggerBotHitboxMul = 1, TriggerBotDelay = 1, TriggerBotRelease = 10,

    Resolver = false,

    FPSUnlock = true, FPSCap = 9999,

    Fly = false, FlySpeed = 55, FlyKey = Enum.KeyCode.Unknown, FlyMode = "Velocity",
    Sprint = false, SprintSpeed = 25, SprintKey = Enum.KeyCode.Unknown,
    Noclip = false,
    Spin = false, SpinSpeed = 180,
    Bhop = false, BhopSpeed = 30,

    SkyPreset = "Off", TimeMode = "Off",
    ViewmodelOn = false, ViewFOVOn = false, ViewFOV = 70, ViewX = 0, ViewY = 0, ViewZ = 0,
    InfJump = false, JumpBoost = false, JumpPowerValue = 100, LowGravity = false, GravityValue = 60,
    JumpVisuals = false, JumpRainbow = false, JumpSize = 14, JumpColor = Color3.new(1, 1, 1),
    BloomOn = false, BloomIntensity = 1.2, BloomSize = 36, BloomThreshold = 0.4,
    ColorOn = false, ColorBrightness = 0, ColorContrast = 0.1, ColorSaturation = 0.2,
    ColorTint = Color3.fromRGB(255, 255, 255),
    StretchOn = false, StretchAmount = 70,
    TrailOn = false, TrailRainbow = false, TrailColor = Color3.fromRGB(255, 255, 255), TrailWidth = 1, TrailLength = 0.5,
    CrosshairOn = false, CrosshairStyle = "Cross", CrosshairColor = Color3.new(1, 1, 1), CrosshairSize = 8, CrosshairThickness = 2, CrosshairGap = 3, CrosshairOutline = true, CrosshairSpin = false, CrosshairSpinSpeed = 180,

    AntiFling = true,
    AntiAFK = true,
    KeepLocalCopy = true,
    NoSpread = false, NoSpreadScan = false, NoSpreadMouse = false,
    BulletTracers = false, BulletTracerColor = Color3.fromRGB(255, 255, 255), BulletTracerLifetime = 1.5, BulletTracerOpacity = 90,
    MuzzleFlash = false, MuzzleFlashColor = Color3.new(1, 1, 1), MuzzleFlashSize = 1.5,
    ImpactSparks = false, ImpactSparksColor = Color3.fromRGB(255, 170, 60), ImpactSparksAmount = 20,
    ImpactRing = false, ImpactRingColor = Color3.fromRGB(255, 255, 255), ImpactRingSize = 5,
    ShotSoundOverride = false, ShotSoundPreset = "Bubble Pop", ShotSoundVolume = 1,

    WeaponChams = false, WeaponOutline = true, WeaponOutlineColor = Color3.new(1, 1, 1), WeaponRainbow = false,
    WeaponFill = true, WeaponFillColor = Color3.new(1, 1, 1),
    KillBurstColor = Color3.new(1, 1, 1), KillBurstAmount = 40, KillBurstSize = 1.8, WeaponFillOpacity = 35, WeaponViewmodel = true,
    WeaponWrap = false, WeaponWrapPreset = "Galaxy", WeaponWrapOpacity = 85, WeaponWrapScale = 4,
    WeaponWrapTint = Color3.fromRGB(255, 255, 255), WeaponWrapAnimate = true, WeaponWrapSpeed = 6, WrapCustomId = "",

    BulletTracerTexture = false, BulletTracerTexturePreset = "Galaxy", BulletTracerTextureScroll = true, BulletTracerWidth = 0.35,
    HitMarker = false, HitMarkerStyle = "X", HitMarkerColor = Color3.fromRGB(255, 255, 255),
    HitMarkerKillColor = Color3.fromRGB(255, 70, 70), HitMarkerSize = 14, HitMarkerTime = 0.3,
    DamageNumbers = false, DamageNumberColor = Color3.fromRGB(246, 128, 32), DamageNumberSize = 22,
    HitSound = false, HitSoundPreset = "Crisp Click", HitSoundVolume = 1,
    KillSound = false, KillSoundPreset = "Satisfying Pop",
    HitBurst = false, HitBurstTexture = "None", HitBurstColor = Color3.fromRGB(255, 255, 255), HitBurstAmount = 12, HitBurstSize = 1,
    HitFlash = false, HitFlashColor = Color3.fromRGB(255, 70, 70), HitFlashTime = 0.3,
    KillEffect = false, KillEffectTexture = "None",

    SpamText = "pizzasploit is tuff", SpamDelay = 4,
    TungMode = false,
    FakeLag = false, FakeLagMs = 250, FakeLagKey = Enum.KeyCode.Unknown,
    RageTP = false, RageTPKey = Enum.KeyCode.Unknown, RageWeapon = "Held", RageFire = "Tool Activate", RageSide = "Around",
    RageTeamCheck = true, RageRadius = 6, RageFireDelay = 80, RageBurst = 4, RageCooldown = 2,
    RageRetreatHealth = 30, RageMaxDistance = 1000,
    AntiAim = false, AntiAimMode = "Jitter", AntiAimAngle = 60,
    HitboxOn = false, HitboxPart = "HumanoidRootPart", HitboxSize = 8, HitboxTransparency = 70, HitboxTeamCheck = true,
    AutoFire = false, AutoFireFOV = 120, AutoFireWall = true, AutoFireTeam = true, AutoFireSnap = true, AutoFireDelay = 60,
    RapidFire = false, RapidFireDelay = 40,
    PreviewWeapon = false, PreviewSpin = true,

    HUDEnabled = false, HUDX = 12, HUDY = 12,
    HUDShowTitle = true, HUDShowPlayer = true,
    HUDShowFPS = true, HUDShowPing = true, HUDShowLock = true,
    HUDShowClock = false, HUDShowGraph = false, HUDShowModules = false,
    HUDMoved = false, HUDOpacity = 75,
}

local validBones = {
    Head = true, UpperTorso = true, LowerTorso = true,
    Torso = true, HumanoidRootPart = true,
}

local BOOL_PREFS = {
    "ESP", "ShowName", "ShowDistance", "ShowHealth", "ShowTool", "ShowBox", "BoxFill",
    "ShowTracer", "ShowHighlight", "TeamColor", "HideTeammates",
    "FadeWithDistance",
    "WallCheck", "UseFOV", "ShowFOV", "RandomizeBone", "HoldMode", "FPSUnlock",
    "AntiFling", "IgnoreTeammates", "ShowSkeleton", "ShowChams", "AntiAFK", "KeepLocalCopy",
    "OutlineGlobal", "ChamsGlobal",
    "JumpVisuals", "JumpRainbow", "BloomOn", "ColorOn", "StretchOn", "NoSpread",
    "TrailOn", "TrailRainbow", "CrosshairOn", "CrosshairOutline", "CrosshairSpin",
    "SilentAim", "SilentAimWallCheck", "SilentAimIgnoreTeammates",
    "HealthCheck", "StickyAim", "Humanized", "RageMethod",
    "SilentAimHealthCheck", "SilentAimSticky", "SilentAimShowFOV",
    "TriggerBot", "TriggerBotTeamCheck", "TriggerBotWallCheck", "Resolver",
    "TungMode", "NoSpreadScan", "NoSpreadMouse", "FakeLag", "BulletTracers",
    "MuzzleFlash", "ImpactSparks", "ImpactRing", "ShotSoundOverride",
    "WeaponChams", "WeaponOutline", "WeaponRainbow", "WeaponFill", "WeaponViewmodel", "WeaponWrap", "WeaponWrapAnimate",
    "BulletTracerTexture", "BulletTracerTextureScroll", "HitMarker", "DamageNumbers", "HitSound", "KillSound",
    "HitBurst", "HitFlash", "KillEffect", "InfJump", "JumpBoost", "LowGravity",
    "HUDEnabled", "HUDShowTitle", "HUDShowPlayer", "HUDShowFPS", "HUDShowPing", "HUDShowLock",
    "HUDShowClock", "HUDShowGraph", "HUDShowModules", "HUDMoved",
    "ViewmodelOn", "ViewFOVOn", "Bhop", "RageTeamCheck",
    "HitboxTeamCheck", "AutoFireWall", "AutoFireTeam", "AutoFireSnap",
}
local NUM_PREFS = {
    TextSize = {10, 22},
    MaxLockDistance = {20, 1000}, FOVRadius = {30, 600},
    Sensitivity = {0.05, 1}, LeashAngle = {5, 60}, FPSCap = {30, 9999},
    SprintSpeed = {16, 300}, FlySpeed = {10, 300}, SpamDelay = {0.1, 5.5},
    ChamsOpacity = {10, 100}, SpinSpeed = {30, 20000},
    JumpSize = {6, 40},
    BloomIntensity = {0, 3}, BloomSize = {0, 56}, BloomThreshold = {0, 2},
    ColorBrightness = {-0.5, 0.5}, ColorContrast = {-0.5, 1}, ColorSaturation = {-1, 2},
    StretchAmount = {40, 100},
    TrailWidth = {0.2, 3}, TrailLength = {0.1, 2},
    CrosshairSize = {2, 30}, CrosshairThickness = {1, 6}, CrosshairGap = {0, 20}, CrosshairSpinSpeed = {10, 1080},
    SilentAimFOV = {10, 600}, SilentAimDistance = {50, 2000},
    TriggerBotHitboxMul = {0.1, 3}, TriggerBotDelay = {0, 500}, TriggerBotRelease = {0, 500},
    FakeLagMs = {100, 1000},
    BulletTracerLifetime = {0.2, 5}, BulletTracerOpacity = {10, 100},
    MuzzleFlashSize = {0.5, 6}, ImpactSparksAmount = {5, 60}, ImpactRingSize = {1, 12},
    ShotSoundVolume = {0, 2},
    WeaponFillOpacity = {5, 100}, WeaponWrapOpacity = {5, 100}, WeaponWrapScale = {1, 20}, WeaponWrapSpeed = {1, 30},
    BulletTracerWidth = {0.1, 2}, HitMarkerSize = {6, 40}, HitMarkerTime = {0.1, 1}, DamageNumberSize = {12, 48},
    HUDX = {0, 8000}, HUDY = {0, 8000},
    HUDOpacity = {20, 100},
    ViewFOV = {30, 120}, ViewX = {-3, 3}, ViewY = {-3, 3}, ViewZ = {-3, 3},
    BhopSpeed = {16, 150},
    RageRadius = {2, 20}, RageFireDelay = {30, 500}, RageBurst = {1, 15}, RageCooldown = {0.5, 10},
    RageRetreatHealth = {0, 90}, RageMaxDistance = {50, 2000},
    AntiAimAngle = {10, 180}, HitboxSize = {2, 30}, HitboxTransparency = {0, 100},
    AutoFireFOV = {20, 600}, AutoFireDelay = {20, 500}, RapidFireDelay = {20, 300},
    JumpPowerValue = {50, 300}, GravityValue = {10, 196},
    KillBurstAmount = {5, 100}, KillBurstSize = {0.3, 6},
    HitSoundVolume = {0, 2}, HitBurstAmount = {3, 40}, HitBurstSize = {0.3, 4}, HitFlashTime = {0.1, 1},
}
local STR_PREFS = {
    BoxStyle = {"Full", "Corners"},
    TracerOrigin = {"Bottom", "Center", "Mouse"},
    SilentAimMode = {"Always", "Hold"},
    AimType = {"Mouse", "Controller"},
    RageType = {"Camera Teleport", "Camera Lerp"},
    CrosshairStyle = {"Cross", "Dot", "Cross + Dot", "Big Yahu"},
    FlyMode = {"Velocity", "Swim"},
    RageWeapon = {"Held", "Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5"},
    RageFire = {"Tool Activate", "Mouse Click"},
    RageSide = {"Around", "Behind"},
    AntiAimMode = {"Jitter", "Backwards", "Random"},
    HitboxPart = {"HumanoidRootPart", "Head"},
    TimeMode = {"Off", "Day", "Night"},
    HitMarkerStyle = {"Cross", "X", "Dot"},
    -- ShotSoundPreset options are filled in once Config.shotSounds exists, same as SkyPreset below
}
local COLOR_PREFS = {"ESPColor", "FriendColor", "EnemyColor", "CircleColor", "JumpColor", "ColorTint", "OutlineColor", "ChamsColor", "TrailColor", "CrosshairColor", "BulletTracerColor", "MuzzleFlashColor", "ImpactSparksColor", "ImpactRingColor", "WeaponOutlineColor", "WeaponFillColor", "WeaponWrapTint", "HitMarkerColor", "HitMarkerKillColor", "DamageNumberColor", "HitBurstColor", "HitFlashColor", "KillBurstColor"}

local stateVersion = 0

--// Config
local Config = {
    folder = "Pizzasploit",
    dir = "Pizzasploit/configs",
    auto = "Pizzasploit/autosave.json",
    refresh = {},
    toggles = {},
    visualApplies = {},
    cleanups = {},
    skies = {
        {name = "Default", ids = {
            "rbxasset://textures/sky/sky512_bk.tex", "rbxasset://textures/sky/sky512_dn.tex",
            "rbxasset://textures/sky/sky512_ft.tex", "rbxasset://textures/sky/sky512_lf.tex",
            "rbxasset://textures/sky/sky512_rt.tex", "rbxasset://textures/sky/sky512_up.tex",
        }},
    },
    -- weapon wraps: model assets are skyboxes, a face of the sky is lifted out and tiled over the gun
    wraps = {
        {name = "Galaxy", model = "138820118883293"},
        {name = "Pizza", id = "5822600836"},
        {name = "Red Abyss", id = "1619172547"},
        {name = "Marble", id = "10698734855"},
        {name = "Void", id = "125645553922186"},
        {name = "Jade", id = "81166040969551"},
        {name = "Dark Matter", model = "110290405998332"},
        {name = "Purple Nebula", model = "570559352"},
        {name = "Blood Sky", model = "136055162054954"},
        {name = "Candy", model = "76584711398016"},
        {name = "Frost", model = "4604073339"},
        {name = "Retro Grid", model = "15081949"},
        {name = "Skybox HD", model = "16553683517"},
        {name = "Money", id = "1197675337"},
        {name = "Diamond", id = "120284194185461"},
        {name = "Amethyst", id = "82509587439453"},
        {name = "Red", id = "118048170977673"},
        {name = "Emerald", id = "377997888"},
        {name = "Tide", id = "98344497753654"},
        {name = "Trippy", id = "12220043298"},
    },
    -- presets, not uploads: short, punchy pop/click SFX picked for feel on every shot, not for the joke
    shotSounds = {
        {name = "Bubble Pop", id = "rbxassetid://9113263649"},
        {name = "Balloon Pop", id = "rbxassetid://9113263647"},
        {name = "Satisfying Pop", id = "rbxassetid://9113537815"},
        {name = "Soft Pop", id = "rbxassetid://15675055424"},
        {name = "Crisp Click", id = "rbxassetid://131237241"},
        {name = "Suction Pop", id = "rbxassetid://9119669074"},
    },
    after = nil,
    http = game:GetService("HttpService"),
    keyFallbacks = {
        LockKey = Enum.KeyCode.E, MenuKey = Enum.KeyCode.RightShift,
        FlyKey = Enum.KeyCode.Unknown, SprintKey = Enum.KeyCode.Unknown,
        SilentAimKey = Enum.UserInputType.MouseButton1,
        SilentAimToggleKey = Enum.KeyCode.E,
        TriggerBotKey = Enum.KeyCode.Q,
        FakeLagKey = Enum.KeyCode.Unknown,
        RageTPKey = Enum.KeyCode.Unknown,
    },
}

-- settings with no menu control are pinned, so an old save cannot leave one stuck on
Config.fixed = {
    UseFOV = true, HealthCheck = false, MaxLockDistance = 1000,
    RandomizeBone = false, RageMethod = false, Humanized = false, LeashAngle = 20,
    SilentAimMode = "Always", SilentAimHealthCheck = false, SilentAimSticky = false, SilentAimDistance = 2000,
    TriggerBotHitboxMul = 1, TriggerBotRelease = 10,
    -- Resolver / NoSpread are menu controls on the Aimbot tab now, so they are no longer pinned
    ImpactSparks = false, ImpactRing = false, DamageNumbers = false,
    HitMarker = false, HitFlash = false,
}

function Config.hasFS()
    return type(writefile) == "function" and type(readfile) == "function"
        and type(isfile) == "function" and type(makefolder) == "function"
        and type(isfolder) == "function"
end

function Config.ensureFolders()
    pcall(function()
        if not isfolder(Config.folder) then makefolder(Config.folder) end
        if not isfolder(Config.dir) then makefolder(Config.dir) end
    end)
end

function Config.encodeColor(color)
    return {floor(color.R * 255 + 0.5), floor(color.G * 255 + 0.5), floor(color.B * 255 + 0.5)}
end

function Config.decodeColor(value)
    if typeof(value) == "Color3" then return value end
    if type(value) == "table" and isFiniteNumber(value[1]) and isFiniteNumber(value[2]) and isFiniteNumber(value[3]) then
        return Color3.fromRGB(clamp(value[1], 0, 255), clamp(value[2], 0, 255), clamp(value[3], 0, 255))
    end
    return nil
end

function Config.snapshot()
    local snap = {
        TargetBone = state.TargetBone,
        LockKey = keyToString(state.LockKey),
        MenuKey = keyToString(state.MenuKey),
        FlyKey = keyToString(state.FlyKey),
        SprintKey = keyToString(state.SprintKey),
        SilentAimKey = keyToString(state.SilentAimKey),
        SilentAimToggleKey = keyToString(state.SilentAimToggleKey),
        TriggerBotKey = keyToString(state.TriggerBotKey),
        FakeLagKey = keyToString(state.FakeLagKey),
        RageTPKey = keyToString(state.RageTPKey),
        SilentAimBone = state.SilentAimBone,
        SpamText = state.SpamText,
        WrapCustomId = state.WrapCustomId,
        Palette = 2,
    }
    for _, key in ipairs(BOOL_PREFS) do snap[key] = state[key] end
    for key in pairs(NUM_PREFS) do snap[key] = state[key] end
    for key in pairs(STR_PREFS) do snap[key] = state[key] end
    for _, key in ipairs(COLOR_PREFS) do snap[key] = Config.encodeColor(state[key]) end
    return snap
end

function Config.parse(data)
    local out = {}
    if type(data) ~= "table" then return table.clone(Config.fixed) end
    for _, key in ipairs(BOOL_PREFS) do
        if type(data[key]) == "boolean" then out[key] = data[key] end
    end
    for key, range in pairs(NUM_PREFS) do
        local value = data[key]
        if isFiniteNumber(value) then
            local scale = range[1] < 1 and 100 or 1
            out[key] = clamp(floor(value * scale + 0.5) / scale, range[1], range[2])
        end
    end
    for key, options in pairs(STR_PREFS) do
        local value = data[key]
        if type(value) == "string" and table.find(options, value) then out[key] = value end
    end
    -- sky names from before the skyboxes and wraps were merged into one library
    if type(data.SkyPreset) == "string" then
        local renames = {Snow = "Frost", Retro = "Retro Grid", ["Scary Red Sky"] = "Blood Sky", ["Purple Sky"] = "Purple Nebula"}
        local renamed = renames[data.SkyPreset] or data.SkyPreset:gsub("^Wrap ", "")
        if table.find(STR_PREFS.SkyPreset, renamed) then out.SkyPreset = renamed end
    end
    for _, key in ipairs(COLOR_PREFS) do
        local color = Config.decodeColor(data[key])
        if color then out[key] = color end
    end
    if type(data.TargetBone) == "string" and validBones[data.TargetBone] then
        out.TargetBone = data.TargetBone
    end
    if type(data.SilentAimBone) == "string" and validBones[data.SilentAimBone] then
        out.SilentAimBone = data.SilentAimBone
    end
    if type(data.WrapCustomId) == "string" then
        out.WrapCustomId = data.WrapCustomId:match("^%d+$") and data.WrapCustomId:sub(1, 20) or ""
    end
    if type(data.SpamText) == "string" and data.SpamText ~= "" then
        out.SpamText = data.SpamText:sub(1, 200)
    end
    for field, fallback in pairs(Config.keyFallbacks) do
        if data[field] ~= nil then out[field] = stringToKey(data[field], fallback) end
    end
    for key, value in pairs(Config.fixed) do out[key] = value end
    return out
end

function Config.apply(out, live)
    for key, value in pairs(out) do
        local set = live and Config.toggles[key]
        if set then set(value) else state[key] = value end
        local redraw = live and Config.refresh[key]
        if redraw then redraw() end
    end
    if live then
        stateVersion += 1
        if Config.after then pcall(Config.after) end
    end
end

function Config.readFile(path)
    if not Config.hasFS() then return nil end
    local ok, data = pcall(function()
        if not isfile(path) then return nil end
        return Config.http:JSONDecode(readfile(path))
    end)
    if ok and type(data) == "table" then return data end
    return nil
end

function Config.writeFile(path, snapshot)
    if not Config.hasFS() then return false end
    Config.ensureFolders()
    return (pcall(function() writefile(path, Config.http:JSONEncode(snapshot)) end))
end

function Config.cleanName(text)
    local name = tostring(text or ""):gsub("[^%w _%-]", "")
    name = name:match("^%s*(.-)%s*$")
    return name:sub(1, 32)
end

function Config.list()
    local names = {}
    if not Config.hasFS() or type(listfiles) ~= "function" then return names end
    Config.ensureFolders()
    pcall(function()
        for _, path in ipairs(listfiles(Config.dir)) do
            local name = tostring(path):match("([^/\\]+)%.json$")
            if name then names[#names + 1] = name end
        end
    end)
    table.sort(names, function(a, b) return a:lower() < b:lower() end)
    return names
end

function Config.save(name)
    return Config.writeFile(Config.dir .. "/" .. name .. ".json", Config.snapshot())
end

function Config.load(name)
    local data = Config.readFile(Config.dir .. "/" .. name .. ".json")
    if not data then return false end
    Config.apply(Config.parse(data), true)
    return true
end

function Config.delete(name)
    if type(delfile) ~= "function" then return false end
    return (pcall(function() delfile(Config.dir .. "/" .. name .. ".json") end))
end

-- shared texture library: skybox, gun wrap, tracers and particles all read Config.wraps
do
    local file = Config.folder .. "/textures.json"
    local taken = {off = true, none = true, default = true}
    for _, entry in ipairs(Config.wraps) do taken[entry.name:lower()] = true end

    for _, saved in ipairs(Config.readFile(file) or {}) do
        if type(saved) == "table" and type(saved.name) == "string" and type(saved.id) == "string"
            and saved.id:match("^%d+$") and not taken[saved.name:lower()] then
            taken[saved.name:lower()] = true
            Config.wraps[#Config.wraps + 1] = {name = saved.name, id = saved.id, custom = true}
        end
    end

    local textureOptions = {}
    for _, entry in ipairs(Config.wraps) do textureOptions[#textureOptions + 1] = entry.name end
    local skyOptions = {"Off", "Default", table.unpack(textureOptions)}
    local particleOptions = {"None", table.unpack(textureOptions)}

    Config.textureOptions, Config.skyOptions, Config.particleOptions = textureOptions, skyOptions, particleOptions
    STR_PREFS.SkyPreset = skyOptions
    STR_PREFS.WeaponWrapPreset = textureOptions
    STR_PREFS.BulletTracerTexturePreset = textureOptions
    STR_PREFS.HitBurstTexture = particleOptions
    STR_PREFS.KillEffectTexture = particleOptions

    local function saveLibrary()
        local list = {}
        for _, entry in ipairs(Config.wraps) do
            if entry.custom then list[#list + 1] = {name = entry.name, id = entry.id} end
        end
        Config.writeFile(file, list)
    end

    function Config.addTexture(name, id)
        name = Config.cleanName(name)
        id = tostring(id):match("%d+")
        if name == "" or not id or #id > 20 or taken[name:lower()] then return nil end
        taken[name:lower()] = true
        Config.wraps[#Config.wraps + 1] = {name = name, id = id, custom = true}
        for _, list in ipairs({textureOptions, skyOptions, particleOptions}) do list[#list + 1] = name end
        saveLibrary()
        return name
    end

    function Config.removeTexture(name)
        for index, entry in ipairs(Config.wraps) do
            if entry.name == name and entry.custom then
                table.remove(Config.wraps, index)
                taken[name:lower()] = nil
                for _, list in ipairs({textureOptions, skyOptions, particleOptions}) do
                    local at = table.find(list, name)
                    if at then table.remove(list, at) end
                end
                saveLibrary()
                return true
            end
        end
        return false
    end
end

do
    local options = {}
    for _, entry in ipairs(Config.shotSounds) do options[#options + 1] = entry.name end
    Config.shotSoundOptions = options
    STR_PREFS.ShotSoundPreset = options
    STR_PREFS.HitSoundPreset = options
    STR_PREFS.KillSoundPreset = options
end

do
    local source = genv.__ESP_LOCK_PREFS
    if type(source) ~= "table" then source = Config.readFile(Config.auto) end
    local parsed = Config.parse(source)
    -- one-time reset to the white palette; saves written before it still hold the old colours
    if type(source) == "table" and source.Palette ~= 2 then
        for _, key in ipairs(COLOR_PREFS) do
            if key ~= "FriendColor" and key ~= "EnemyColor" then parsed[key] = nil end
        end
    end
    Config.apply(parsed, false)
end

state.Lock = false
state.FakeLag = false

local function savePreferences()
    local snapshot = Config.snapshot()
    genv.__ESP_LOCK_PREFS = snapshot
    Config.writeFile(Config.auto, snapshot)
end

local scheduleSave
do
    local saveQueued = false
    scheduleSave = function()
        stateVersion += 1
        if saveQueued then return end
        saveQueued = true
        task.delay(0.65, function()
            saveQueued = false
            savePreferences()
        end)
    end
end

--// Cleanup previous
do
    local prevUnload = genv.__ESP_LOCK_UNLOAD
    if type(prevUnload) == "function" then pcall(prevUnload) end
    genv.__ESP_LOCK_UNLOAD = nil
end

do
    local oldGui = PlayerGui:FindFirstChild("ESP_Lock_GUI")
    if oldGui then oldGui:Destroy() end
end

pcall(function() RunService:UnbindFromRenderStep(CFG.RENDER_BIND_NAME) end)
pcall(function() RunService:UnbindFromRenderStep(CFG.ESP_BIND_NAME) end)
pcall(function() ContextActionService:UnbindAction(CFG.CAMERA_BLOCK_ACTION) end)

pcall(function()
    for name in pairs(LocalPlayer:GetAttributes()) do
        if name:sub(1, #CFG.LEGACY_ATTR_PREFIX) == CFG.LEGACY_ATTR_PREFIX then
            LocalPlayer:SetAttribute(name, nil)
        end
    end
end)

for _, child in ipairs(PlayerGui:GetChildren()) do
    if child.Name == "LocalPlayerESP_Label" or child.Name == "LocalPlayerESPLabel" then
        child:Destroy()
    end
end
for _, player in ipairs(Players:GetPlayers()) do
    local character = player.Character
    if character then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Highlight")
                and (child.Name == "LocalPlayerESP_Highlight" or child.Name == "LocalPlayerESP") then
                child:Destroy()
            end
        end
    end
end

local connections = {}

local targetPlayer, targetPart = nil, nil
local lockAcquired = false
local lockedRotation = nil
local smoothedAim = nil
local lockBound = false
local lockErrorWarned = false

local function trackConnection(connection)
    connections[#connections + 1] = connection
    return connection
end

local function getAlive(player)
    local character = player and player.Character
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return nil end
    return character, humanoid
end

-- runs one menu module on its own: if it errors while loading, the error is printed and the rest of the script still starts
local function safeModule(name, build)
    local ok, err = xpcall(build, debug.traceback)
    if not ok then warn("[Pizzasploit] " .. name .. " failed to load:\n" .. tostring(err)) end
end

local function aimCenter()
    Camera = workspace.CurrentCamera
    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
        return UserInputService:GetMouseLocation()
    end
    return (Camera and Camera.ViewportSize or Vector2.zero) / 2
end

--// Resolver
local Resolver = (function()
    local history = setmetatable({}, {__mode = "k"})
    local stamp = setmetatable({}, {__mode = "k"})
    local function point(part)
        if not part then return nil end
        if not state.Resolver then return part.Position end
        local list = history[part]
        if not list then
            list = {}
            history[part] = list
        end
        -- one sample per ~frame, otherwise repeated calls in the same frame flood the history
        local now = os.clock()
        if now - (stamp[part] or 0) >= 1 / 120 then
            stamp[part] = now
            list[#list + 1] = part.Position
            if #list > 4 then table.remove(list, 1) end
        end
        local sum = Vector3.zero
        for i = 1, #list do sum += list[i] end
        return sum / #list
    end
    return { point = point }
end)()

--// Targeting
local hasLineOfSight
do
    local losParams = RaycastParams.new()
    losParams.FilterType = Enum.RaycastFilterType.Exclude
    losParams.IgnoreWater = true

    hasLineOfSight = function(part, character)
        if not Camera or not part or not character then return false end
        local localCharacter = LocalPlayer.Character
        losParams.FilterDescendantsInstances = localCharacter and {character, localCharacter} or {character}
        local origin = Camera.CFrame.Position
        return workspace:Raycast(origin, part.Position - origin, losParams) == nil
    end
end

local resolveTargetPart
do
    local randomBoneNames = {
        "Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart",
        "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg",
    }

    local boneFallbacks = {
        Head = {"Head"},
        UpperTorso = {"UpperTorso", "Torso", "HumanoidRootPart", "Head"},
        LowerTorso = {"LowerTorso", "Torso", "HumanoidRootPart", "Head"},
        Torso = {"Torso", "UpperTorso", "LowerTorso", "HumanoidRootPart"},
        HumanoidRootPart = {"HumanoidRootPart", "UpperTorso", "Torso", "Head"},
    }

    resolveTargetPart = function(character, boneName)
        if not character then return nil end
        if not boneName and state.RandomizeBone then
            local available = {}
            for _, name in ipairs(randomBoneNames) do
                local part = character:FindFirstChild(name)
                if part and part:IsA("BasePart") then available[#available + 1] = part end
            end
            if #available > 0 then return available[math.random(1, #available)] end
        end
        for _, name in ipairs(boneFallbacks[boneName or state.TargetBone] or boneFallbacks.UpperTorso) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then return part end
        end
        return character:FindFirstChildWhichIsA("BasePart")
    end
end

local function chooseTarget()
    Camera = workspace.CurrentCamera
    if not Camera then return nil, nil end
    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not localRoot then return nil, nil end

    local localPos = localRoot.Position
    local center = aimCenter()
    local maxDistance = state.MaxLockDistance
    local bestPlayer, bestPart, bestScore = nil, nil, huge

    for _, player in ipairs(Players:GetPlayers()) do
        local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
        if player ~= LocalPlayer and not (state.IgnoreTeammates and isTeammate) then
            local character, humanoid = getAlive(player)
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local healthOk = not state.HealthCheck
                or (humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Dead)
            if root and healthOk then
                local distance = (root.Position - localPos).Magnitude
                if distance <= maxDistance then
                    local aimPart = resolveTargetPart(character)
                    if aimPart then
                        local score = distance
                        local allowed = true
                        if state.UseFOV then
                            local screenPoint, onScreen = Camera:WorldToViewportPoint(aimPart.Position)
                            score = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                            allowed = onScreen and screenPoint.Z > 0 and score <= state.FOVRadius
                        end
                        if allowed and score < bestScore
                            and (not state.WallCheck or hasLineOfSight(aimPart, character)) then
                            bestPlayer, bestPart, bestScore = player, aimPart, score
                        end
                    end
                end
            end
        end
    end
    return bestPlayer, bestPart
end

--// Lock
local cameraBlocked = false

local function sinkInput() return Enum.ContextActionResult.Sink end

local function setCameraBlock(on)
    if on == cameraBlocked then return end
    if on then
        cameraBlocked = pcall(function()
            ContextActionService:BindActionAtPriority(
                CFG.CAMERA_BLOCK_ACTION, sinkInput, false,
                Enum.ContextActionPriority.High.Value + 1000,
                Enum.UserInputType.MouseMovement, Enum.KeyCode.Thumbstick2
            )
        end)
    else
        pcall(function() ContextActionService:UnbindAction(CFG.CAMERA_BLOCK_ACTION) end)
        cameraBlocked = false
    end
end

local Wheel = {name = randomName(), on = false}

function Wheel.set(on)
    if on == Wheel.on then return end
    if on then
        Wheel.on = pcall(function()
            ContextActionService:BindActionAtPriority(
                Wheel.name, sinkInput, false,
                Enum.ContextActionPriority.High.Value + 2000,
                Enum.UserInputType.MouseWheel
            )
        end)
    else
        pcall(function() ContextActionService:UnbindAction(Wheel.name) end)
        Wheel.on = false
    end
end

local function releaseLock()
    setCameraBlock(false)
    targetPlayer, targetPart = nil, nil
    lockAcquired = false
    lockedRotation = nil
    smoothedAim = nil
end

local function dropTarget()
    targetPlayer, targetPart = nil, nil
    smoothedAim = nil
    lockAcquired = false
end

local function angleBetween(a, b)
    return acos(clamp(a.LookVector:Dot(b.LookVector), -1, 1))
end

-- relative-mouse aiming keeps its sub-pixel remainder here between frames
local MouseAim = {rx = 0, ry = 0}

local function usesMouseAim()
    return state.AimType == "Mouse" and type(mousemoverel) == "function"
end

local function lockStep(deltaTime)
    Camera = workspace.CurrentCamera
    if not Camera or not state.Lock then return end
    if not getAlive(LocalPlayer) then
        if lockAcquired or cameraBlocked then releaseLock() end
        return
    end

    deltaTime = clamp(
        (type(deltaTime) == "number" and deltaTime == deltaTime) and deltaTime or (1 / 60),
        1 / 240, 1 / 15
    )

    local mouseMode = usesMouseAim()

    if not lockAcquired then
        local selectedPlayer, selectedPart = chooseTarget()
        if not (selectedPlayer and selectedPart) then
            if cameraBlocked then releaseLock() end
            return
        end
        local wasBlocked = cameraBlocked
        targetPlayer, targetPart = selectedPlayer, selectedPart
        lockAcquired = true
        MouseAim.rx, MouseAim.ry = 0, 0
        if not wasBlocked or not lockedRotation then
            lockedRotation = Camera.CFrame.Rotation
        end
        setCameraBlock(not mouseMode)
    end

    -- switching Aim Type while locked: hand the camera back / take it over cleanly
    if mouseMode and cameraBlocked then
        setCameraBlock(false)
    elseif not mouseMode and not cameraBlocked then
        lockedRotation = Camera.CFrame.Rotation
        setCameraBlock(true)
    end

    if not targetPlayer or targetPlayer.Parent ~= Players then dropTarget(); return end
    local character = getAlive(targetPlayer)
    if not character then dropTarget(); return end
    if not targetPart or not targetPart:IsDescendantOf(character) then
        targetPart = resolveTargetPart(character)
        if not targetPart then return end
    end

    if state.WallCheck and not state.StickyAim and not hasLineOfSight(targetPart, character) then
        dropTarget()
        return
    end

    local rage = state.RageMethod
    local teleport = rage and state.RageType == "Camera Teleport"
    local smoothness = maxn(1, 1 + (1 - state.Sensitivity) * 19)

    local rawAim = Resolver.point(targetPart) or targetPart.Position
    if rage or smoothness <= 1 or not smoothedAim or (smoothedAim - rawAim).Magnitude > 30 then
        smoothedAim = rawAim
    else
        smoothedAim = smoothedAim:Lerp(rawAim, 1 - exp(-60 * deltaTime))
    end
    local aimPosition = smoothedAim

    -- Mouse aim type: drive the real cursor with relative mouse movement
    if mouseMode then
        local screenPoint = Camera:WorldToViewportPoint(aimPosition)
        if screenPoint.Z <= 0 then
            local rel = Camera.CFrame:PointToObjectSpace(aimPosition)
            pcall(mousemoverel, rel.X >= 0 and 80 or -80, 0)
            return
        end
        local mouseLocation = UserInputService:GetMouseLocation()
        local dx, dy = screenPoint.X - mouseLocation.X, screenPoint.Y - mouseLocation.Y
        local errLen = sqrt(dx * dx + dy * dy)

        local alpha = 1
        if teleport then
            alpha = 1
        elseif rage then
            alpha = 1 - exp(-45 * deltaTime)
        elseif smoothness > 1 then
            alpha = 1 - exp(-(60 / (smoothness ^ 0.65)) * deltaTime)
        end

        -- hard leash: after correction the cursor may never sit further than leashPx from the target
        if not rage and errLen > 0.001 then
            local pxPerDeg = Camera.ViewportSize.Y / maxn(Camera.FieldOfView, 1)
            local leashPx = maxn(2, pxPerDeg * state.LeashAngle * 0.05)
            if errLen * (1 - alpha) > leashPx then
                alpha = 1 - leashPx / errLen
            end
        end
        dx, dy = dx * alpha, dy * alpha

        if state.Humanized then
            dx += (math.random() - 0.5) * 0.8
            dy += (math.random() - 0.5) * 0.8
        end

        MouseAim.rx += dx
        MouseAim.ry += dy
        local ix = MouseAim.rx >= 0 and floor(MouseAim.rx) or math.ceil(MouseAim.rx)
        local iy = MouseAim.ry >= 0 and floor(MouseAim.ry) or math.ceil(MouseAim.ry)
        MouseAim.rx -= ix
        MouseAim.ry -= iy
        if ix ~= 0 or iy ~= 0 then pcall(mousemoverel, ix, iy) end
        return
    end

    -- Controller aim type: drive the camera itself
    if not lockedRotation or lockedRotation.X ~= lockedRotation.X then
        lockedRotation = Camera.CFrame.Rotation
    end

    local controllerCFrame = Camera.CFrame
    local focusPosition = Camera.Focus.Position
    local localOffset = controllerCFrame.Rotation:Inverse() * (controllerCFrame.Position - focusPosition)
    local useOrbit = localOffset.Magnitude < 200
        and (focusPosition - controllerCFrame.Position).Magnitude < 200

    local function positionFor(rotation)
        return useOrbit and (focusPosition + rotation * localOffset) or controllerCFrame.Position
    end

    local cameraPosition = positionFor(lockedRotation)

    if (aimPosition - cameraPosition).Magnitude < 0.05 then
        Camera.CFrame = CFrame.new(cameraPosition) * lockedRotation
        return
    end

    local desiredRotation = CFrame.lookAt(cameraPosition, aimPosition).Rotation
    if useOrbit then
        for _ = 1, 2 do
            local p = positionFor(desiredRotation)
            if (aimPosition - p).Magnitude < 0.05 then break end
            desiredRotation = CFrame.lookAt(p, aimPosition).Rotation
        end
    end

    if rage then
        -- Camera Teleport snaps instantly; Camera Lerp closes the gap very fast but still eases
        local alpha = teleport and 1 or (1 - exp(-45 * deltaTime))
        lockedRotation = lockedRotation:Lerp(desiredRotation, alpha)
    else
        local alpha = 1
        if smoothness > 1 then
            alpha = 1 - exp(-(60 / (smoothness ^ 0.65)) * deltaTime)
        end

        local leash = rad(state.LeashAngle)
        local errBefore = angleBetween(lockedRotation, desiredRotation)
        local boost = clamp((errBefore / leash - 0.6) / 0.4, 0, 1)
        alpha = clamp(alpha + (1 - alpha) * boost * boost, 0, 1)

        lockedRotation = lockedRotation:Lerp(desiredRotation, alpha)
        local errAfter = angleBetween(lockedRotation, desiredRotation)
        if errAfter > leash then
            lockedRotation = lockedRotation:Lerp(desiredRotation, 1 - leash / errAfter)
        end
    end

    if state.Humanized then
        local jitter = CFrame.Angles(
            (math.random() - 0.5) * 0.003, (math.random() - 0.5) * 0.003, 0
        )
        lockedRotation = lockedRotation * jitter
    end

    Camera.CFrame = CFrame.new(positionFor(lockedRotation)) * lockedRotation
end

local function safeLockStep(deltaTime)
    local ok, err = pcall(lockStep, deltaTime)
    if not ok and not lockErrorWarned then
        lockErrorWarned = true
        warn("[HUD] camlock error (camlock stays active):", err)
    end
end

local function bindLock()
    if lockBound then return end
    lockBound = pcall(function()
        RunService:BindToRenderStep(CFG.RENDER_BIND_NAME, Enum.RenderPriority.Last.Value, safeLockStep)
    end)
end

local function unbindLock()
    setCameraBlock(false)
    pcall(function() RunService:UnbindFromRenderStep(CFG.RENDER_BIND_NAME) end)
    lockBound = false
end

--// Silent Aim
local SilentAim = (function()
    local lastTarget, lastPart, lastSeenAt = nil, nil, 0
    local lastPick = 0

    local function held()
        if state.SilentAimMode == "Hold" then
            local ok, down = pcall(function()
                if state.SilentAimKey.EnumType == Enum.UserInputType then
                    return UserInputService:IsMouseButtonPressed(state.SilentAimKey)
                end
                return UserInputService:IsKeyDown(state.SilentAimKey)
            end)
            return ok and down
        end
        return true
    end

    local function pick()
        Camera = workspace.CurrentCamera
        if not Camera then return nil, nil end
        local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not localRoot then return nil, nil end

        local localPos = localRoot.Position
        local center = aimCenter()
        local bestPlayer, bestPart, bestScore = nil, nil, huge

        for _, player in ipairs(Players:GetPlayers()) do
            local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
            if player ~= LocalPlayer and not (state.SilentAimIgnoreTeammates and isTeammate) then
                local character, humanoid = getAlive(player)
                if character then
                    local healthOk = not state.SilentAimHealthCheck
                        or humanoid:GetState() ~= Enum.HumanoidStateType.Dead
                    local troot = character:FindFirstChild("HumanoidRootPart")
                    local distOk = troot and (troot.Position - localPos).Magnitude <= state.SilentAimDistance
                    if healthOk and distOk then
                        local part = resolveTargetPart(character, state.SilentAimBone)
                        if part then
                            local screenPoint, onScreen = Camera:WorldToViewportPoint(part.Position)
                            if onScreen and screenPoint.Z > 0 then
                                local score = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                                if score <= state.SilentAimFOV and score < bestScore
                                    and (not state.SilentAimWallCheck or hasLineOfSight(part, character)) then
                                    bestPlayer, bestPart, bestScore = player, part, score
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestPlayer, bestPart
    end

    -- refreshed at most every 0.05s: called from inside the namecall hook, must stay cheap
    local function resolve()
        local now = os.clock()
        if now - lastPick > 0.05 or not lastTarget or lastTarget.Parent ~= Players then
            lastPick = now
            local p, part = pick()
            if p then
                lastTarget, lastPart, lastSeenAt = p, part, now
            end
        end
        local window = state.SilentAimSticky and 0.25 or 0.06
        if lastTarget and lastPart and lastPart.Parent and (now - lastSeenAt) <= window then
            return lastPart
        end
        return nil
    end

    local function aimOrigin()
        Camera = workspace.CurrentCamera
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then return root.Position end
        return Camera and Camera.CFrame.Position or Vector3.zero
    end

    -- NoSpread: snap shots to the camlock target, works with silent aim off.
    local lastLock = {player = nil, part = nil, at = 0}

    local function lockShot()
        if not state.NoSpread then return nil end
        local now = os.clock()
        local player, part = nil, nil
        if lockAcquired and targetPlayer and targetPart and targetPart.Parent then
            player, part = targetPlayer, targetPart
            lastLock.player, lastLock.part, lastLock.at = player, part, now
        elseif state.Lock and lastLock.part and now - lastLock.at <= 0.35 then
            -- camlock dropped the target for a moment (jump broke line of sight): keep the shot on it
            player, part = lastLock.player, lastLock.part
        end
        if not (player and part and part.Parent and getAlive(player)) then return nil end
        return part, part.Position
    end

    -- current aim point for the silent-aim hooks (nil when nothing to redirect to)
    local function computeTarget()
        local lockPart, lockPoint = lockShot()
        if lockPart then return lockPart, lockPoint end
        if not (state.SilentAim and held()) then return nil end
        local part = resolve()
        if not part then return nil end
        local point = Resolver.point(part) or part.Position
        return part, point
    end

    -- hooks can ask for the aim point many times per frame: compute it once per ~20ms
    local cacheAt, cachePart, cachePoint = 0, nil, nil
    local function target()
        local now = os.clock()
        if now - cacheAt < 0.02 then return cachePart, cachePoint end
        cacheAt = now
        cachePart, cachePoint = computeTarget()
        return cachePart, cachePoint
    end

    return { resolve = resolve, held = held, aimOrigin = aimOrigin, target = target }
end)()

--// Bullet effects
-- Shots are picked up inside the namecall hook below (workspace:Raycast and the legacy FindPartOnRay
-- family), so the effects only show up in games that fire their bullets from a local script through those calls.
-- Tracer: a thin neon part from the muzzle to the hit point that fades out over its lifetime.
-- Muzzle flash: a short neon flash plus light at the muzzle. Impact sparks / ring: drawn on the surface that was hit.
SilentAim.bulletEffects = (function() -- attached to SilentAim so the script gains no extra top-level local (200 limit)
    local THICKNESS = 0.12 -- studs, uncalibrated
    local MAX_LENGTH = 1500
    local MAX_ACTIVE = 120
    local MIN_GAP = 0.04 -- seconds between two tracers, uncalibrated; stops per-frame raycasts from flooding the world
    local MUZZLE_WORDS = {"muzzle", "firepoint", "fireposition", "barrel", "shootpoint"}
    local FLASH_TIME = 0.1 -- seconds, uncalibrated
    local RING_TIME = 0.45 -- seconds, uncalibrated

    local active = {}
    local muzzleCache = setmetatable({}, {__mode = "k"})
    local lastPress, lastShot, pressValid = 0, 0, false
    local api = {}

    trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not isPointerBegin(input) then return end
        lastPress = os.clock()
        -- a click that landed on a gui or on this menu started no shot, and neither does holding it afterwards
        pressValid = not gameProcessed and not (Config.overMenu and Config.overMenu())
    end))

    -- only raycasts that happen while the fire button is down (or was just pressed) count as shots
    local function firing()
        if not pressValid then return false end
        if os.clock() - lastPress < 0.25 then return true end
        local ok, down = pcall(function()
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
        return ok and down
    end

    -- true if a model has at least one part that's actually drawn, as opposed to an invisible
    -- holder left behind when the real Tool is hidden in favour of a viewmodel
    local function hasVisibleGeometry(model)
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 0.95 then return true end
        end
        return false
    end

    -- a first person viewmodel that is only arms and hands holds nothing
    local function hasWeaponGeometry(model)
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 0.95 then
                local lowered = part.Name:lower()
                if not (lowered:find("arm", 1, true) or lowered:find("hand", 1, true) and lowered ~= "handle"
                    or lowered:find("sleeve", 1, true) or lowered:find("glove", 1, true)
                    or lowered:find("torso", 1, true) or lowered:find("head", 1, true)
                    or lowered:find("leg", 1, true) or lowered:find("rootpart", 1, true)) then
                    return true
                end
            end
        end
        return false
    end

    -- muzzle attachment of the equipped tool if it has one, else the tool handle, else the right hand
    local function gunModel(character)
        local camera = workspace.CurrentCamera
        local head = character:FindFirstChild("Head")
        -- first person: a viewmodel parented somewhere under the camera is what is actually on
        -- screen, the real Tool is usually left in the character with its parts made invisible
        if camera and head and (camera.CFrame.Position - head.Position).Magnitude < 4 then
            local camPos = camera.CFrame.Position
            for _, child in ipairs(camera:GetDescendants()) do
                if child:IsA("Model") and not child:FindFirstChildOfClass("Humanoid")
                    and (child:GetPivot().Position - camPos).Magnitude < 8 and hasWeaponGeometry(child) then
                    return child
                end
            end
        end
        local tool = character:FindFirstChildOfClass("Tool")
        return tool
    end

    local function namedMuzzle(model)
        local found = muzzleCache[model]
        if found and found.Parent then return found end
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("Attachment") or descendant:IsA("BasePart") then
                local lowered = descendant.Name:lower()
                for _, word in ipairs(MUZZLE_WORDS) do
                    if lowered:find(word, 1, true) then
                        muzzleCache[model] = descendant
                        return descendant
                    end
                end
            end
        end
        return nil
    end

    -- no named muzzle: take the visible gun part that reaches furthest towards the hit point
    local function gunTip(model, finish)
        local handle = model:FindFirstChild("Handle", true)
        local base = handle and handle:IsA("BasePart") and handle.Position or model:GetPivot().Position
        local offset = finish - base
        if offset.Magnitude < 1 then return nil end
        local direction = offset.Unit

        local tip, best = nil, -huge
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 0.95 then
                local lowered = part.Name:lower()
                if not (lowered:find("arm") or lowered:find("hand") and lowered ~= "handle" or lowered:find("sleeve")) then
                    local cf, half = part.CFrame, part.Size / 2
                    local extent = absn(direction:Dot(cf.RightVector)) * half.X
                        + absn(direction:Dot(cf.UpVector)) * half.Y
                        + absn(direction:Dot(cf.LookVector)) * half.Z
                    local reach = (part.Position - base):Dot(direction) + extent
                    if reach > best then
                        tip, best = part.Position + direction * extent, reach
                    end
                end
            end
        end
        return tip
    end

    local function muzzleOf(fallback, finish)
        local character = LocalPlayer.Character
        local model = character and gunModel(character)
        if model then
            local named = namedMuzzle(model)
            if named then
                return named:IsA("Attachment") and named.WorldPosition or named.Position
            end
            local tip = gunTip(model, finish)
            if tip then return tip end
        end
        local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
        if hand and hand:IsA("BasePart") then return hand.Position end
        return fallback
    end

    -- textured tracer: a thin shell drawn inside a private ViewportFrame, so no part of it ever enters the game's tree
    local tracerGui, tracerWorld, tracerCamera, tracerSync = nil, nil, nil, nil
    local records = {}

    local function dropTracerLayer()
        if tracerSync then tracerSync:Disconnect() end
        tracerSync = nil
        if tracerGui then pcall(function() tracerGui:Destroy() end) end
        tracerGui, tracerWorld, tracerCamera = nil, nil, nil
        table.clear(records)
    end

    local function stepTracers()
        local camera = workspace.CurrentCamera
        if camera and tracerCamera then
            tracerCamera.CFrame = camera.CFrame
            tracerCamera.FieldOfView = camera.FieldOfView
        end

        local now = os.clock()
        for i = #records, 1, -1 do
            local record = records[i]
            local t = (now - record.born) / record.life
            if t >= 1 then
                pcall(function() record.part:Destroy() end)
                table.remove(records, i)
            else
                local value = record.start + (1 - record.start) * t
                local offset = state.BulletTracerTextureScroll and ((now - record.born) * 3) % record.tile or 0
                for _, layer in ipairs(record.layers) do
                    layer.Transparency = value
                    layer.OffsetStudsU = offset
                    layer.OffsetStudsV = offset
                end
            end
        end
        if #records == 0 then dropTracerLayer() end
    end

    local function ensureTracerLayer()
        if tracerGui and tracerGui.Parent then return end

        tracerGui = Instance.new("ScreenGui")
        tracerGui.Name = randomName()
        tracerGui.ResetOnSpawn = false
        tracerGui.IgnoreGuiInset = true
        tracerGui.DisplayOrder = 0
        tracerGui.Parent = Config.getGuiParent()

        local viewport = Instance.new("ViewportFrame")
        viewport.Name = randomName()
        viewport.BackgroundTransparency = 1
        viewport.BorderSizePixel = 0
        viewport.Active = false
        viewport.Size = UDim2.fromScale(1, 1)
        viewport.Ambient = Color3.fromRGB(220, 220, 220)
        viewport.LightColor = Color3.fromRGB(255, 255, 255)
        viewport.Parent = tracerGui

        tracerWorld = Instance.new("WorldModel")
        tracerWorld.Parent = viewport
        tracerCamera = Instance.new("Camera")
        tracerCamera.Parent = viewport
        viewport.CurrentCamera = tracerCamera

        tracerSync = RunService.RenderStepped:Connect(stepTracers)
    end

    local function drawTextured(from, to, length, lifetime, up)
        local texture = Config.wrapTexture and Config.wrapTexture(state.BulletTracerTexturePreset)
        if not texture then return false end
        ensureTracerLayer()

        local width = state.BulletTracerWidth
        local start = 1 - state.BulletTracerOpacity / 100
        local tile = maxn(1, width * 4)

        local part = Instance.new("Part")
        part.Name = randomName()
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        -- only the texture is visible, so the plain tracer colour cannot show through
        part.Transparency = 1
        part.Size = Vector3.new(width, width, length)
        part.CFrame = CFrame.lookAt(from, to, up) * CFrame.new(0, 0, -length / 2)

        local layers = {}
        for _, face in ipairs({Enum.NormalId.Top, Enum.NormalId.Bottom, Enum.NormalId.Left, Enum.NormalId.Right}) do
            local layer = Instance.new("Texture")
            layer.Name = randomName()
            layer.Face = face
            layer.Texture = texture
            layer.Color3 = state.BulletTracerColor
            layer.Transparency = start
            layer.StudsPerTileU = tile
            layer.StudsPerTileV = tile
            layer.Parent = part
            layers[#layers + 1] = layer
        end
        part.Parent = tracerWorld

        if #records >= MAX_ACTIVE then
            local oldest = table.remove(records, 1)
            if oldest then pcall(function() oldest.part:Destroy() end) end
        end
        records[#records + 1] = {part = part, layers = layers, born = os.clock(), life = lifetime, start = start, tile = tile}
        return true
    end

    local function draw(from, to)
        local delta = to - from
        local length = delta.Magnitude
        if length ~= length or length < 1 or length == huge then return end
        if length > MAX_LENGTH then
            to = from + delta.Unit * MAX_LENGTH
            length = MAX_LENGTH
        end

        local lifetime = state.BulletTracerLifetime
        local up = absn(delta.Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
        if state.BulletTracerTexture then
            -- textured mode never shows the plain colour, even on the shot before the texture finishes resolving
            drawTextured(from, to, length, lifetime, up)
            return
        end

        local part = Instance.new("Part")
        part.Name = randomName()
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = state.BulletTracerColor
        part.Transparency = 1 - state.BulletTracerOpacity / 100
        part.Size = Vector3.new(THICKNESS, THICKNESS, length)
        part.CFrame = CFrame.lookAt(from, to, up) * CFrame.new(0, 0, -length / 2)
        api.ownParts[part] = true
        part.Parent = workspace.CurrentCamera or workspace

        if #active >= MAX_ACTIVE then
            local oldest = table.remove(active, 1)
            if oldest then pcall(function() oldest:Destroy() end) end
        end
        active[#active + 1] = part

        -- opacity starts at the Opacity setting and fades linearly to fully transparent over the lifetime
        TweenService:Create(part, TweenInfo.new(lifetime, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
        task.delay(lifetime + 0.05, function()
            local index = table.find(active, part)
            if index then table.remove(active, index) end
            pcall(function() part:Destroy() end)
        end)
    end

    -- shared pool for muzzle flash / impact spark / impact ring instances, capped independently
    -- of the tracer pool so a heavy burst of one effect can't crowd out the others
    local MAX_FX = 40
    local SPARK_LIFETIME = 0.35
    local FX_CULL_DISTANCE = 350 -- studs; effects past this never get created
    local fxActive = {}

    local function poolFx(inst, lifetime)
        if #fxActive >= MAX_FX then
            local oldest = table.remove(fxActive, 1)
            if oldest then pcall(function() oldest:Destroy() end) end
        end
        fxActive[#fxActive + 1] = inst
        task.delay(lifetime + 0.05, function()
            local index = table.find(fxActive, inst)
            if index then table.remove(fxActive, index) end
            pcall(function() inst:Destroy() end)
        end)
    end

    local function withinFxRange(position)
        local camera = workspace.CurrentCamera
        if not camera then return true end
        return (camera.CFrame.Position - position).Magnitude <= FX_CULL_DISTANCE
    end

    -- anchor+emitter billboards for muzzle flash / impact ring: always face the camera, so these
    -- read correctly from any angle instead of the flat-shape-in-3D-space look a hand-built part gives
    local function spawnMuzzleFlash(position)
        if not withinFxRange(position) then return end
        local size = state.MuzzleFlashSize

        local anchor = Instance.new("Part")
        anchor.Name = randomName()
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.CanTouch = false
        anchor.CastShadow = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(0.05, 0.05, 0.05)
        anchor.CFrame = CFrame.new(position)
        anchor.Parent = workspace.CurrentCamera or workspace

        -- fire_main is the same flare sprite Roblox's own Fire instance renders with
        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
        emitter.Color = ColorSequence.new(state.MuzzleFlashColor)
        emitter.Lifetime = NumberRange.new(FLASH_TIME)
        emitter.Speed = NumberRange.new(0)
        emitter.Rotation = NumberRange.new(0, 360)
        emitter.Rate = 0
        emitter.LightEmission = 1
        emitter.LightInfluence = 0
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, size * 2.2),
            NumberSequenceKeypoint.new(1, size * 0.4),
        })
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Parent = anchor
        emitter:Emit(1)

        local light = Instance.new("PointLight")
        light.Color = state.MuzzleFlashColor
        light.Range = size * 6
        light.Brightness = 3
        light.Parent = anchor
        TweenService:Create(light, TweenInfo.new(FLASH_TIME, Enum.EasingStyle.Linear), {Brightness = 0}):Play()

        poolFx(anchor, FLASH_TIME)
    end

    local function spawnImpactRing(position, normal)
        if not withinFxRange(position) then return end
        local size = state.ImpactRingSize
        local look = (typeof(normal) == "Vector3" and normal.Magnitude > 0.01) and normal or Vector3.yAxis

        local anchor = Instance.new("Part")
        anchor.Name = randomName()
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.CanTouch = false
        anchor.CastShadow = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(0.05, 0.05, 0.05)
        anchor.CFrame = CFrame.new(position + look * 0.05) -- lifted off the surface, avoids z-fighting
        anchor.Parent = workspace.CurrentCamera or workspace

        -- explosion02_rings_alpha is the expanding shockwave ring Roblox's own Explosion uses
        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = "rbxasset://textures/particles/explosion02_rings_alpha.dds"
        emitter.Color = ColorSequence.new(state.ImpactRingColor)
        emitter.Lifetime = NumberRange.new(RING_TIME)
        emitter.Speed = NumberRange.new(0)
        emitter.Rate = 0
        emitter.LightEmission = 1
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, size * 0.6),
            NumberSequenceKeypoint.new(1, size * 2.4),
        })
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Parent = anchor
        emitter:Emit(1)

        poolFx(anchor, RING_TIME)
    end

    local function spawnImpactSparks(position, normal)
        if not withinFxRange(position) then return end
        local amount = clamp(floor(state.ImpactSparksAmount), 1, 60)
        local look = (typeof(normal) == "Vector3" and normal.Magnitude > 0.01) and normal or Vector3.yAxis

        -- invisible anchor part hosts the emitter; keeps the same pooled-instance shape as tracers/flash/ring
        local anchor = Instance.new("Part")
        anchor.Name = randomName()
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.CanTouch = false
        anchor.CastShadow = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(0.05, 0.05, 0.05)
        anchor.CFrame = CFrame.new(position, position + look)
        anchor.Parent = workspace.CurrentCamera or workspace

        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = "rbxasset://textures/particles/sparks_main.dds"
        emitter.Color = ColorSequence.new(state.ImpactSparksColor)
        emitter.Lifetime = NumberRange.new(SPARK_LIFETIME * 0.6, SPARK_LIFETIME)
        emitter.Speed = NumberRange.new(6, 16)
        emitter.SpreadAngle = Vector2.new(40, 40)
        emitter.Rate = 0
        emitter.Size = NumberSequence.new(0.15, 0.02)
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        emitter.EmissionDirection = Enum.NormalId.Top
        emitter.Parent = anchor
        emitter:Emit(amount)

        poolFx(anchor, SPARK_LIFETIME + 0.1)
    end

    -- sounds this script creates, so the shot muter leaves them alone
    api.ownSounds = setmetatable({}, {__mode = "k"})
    api.ownParts = setmetatable({}, {__mode = "k"})

    -- the game's own tracer: a beam, trail or long thin part that appears while we are firing
    local function hideGameTracer(inst)
        if not state.BulletTracers or api.ownParts[inst] or not firing() then return end
        if inst:IsA("Beam") or inst:IsA("Trail") then
            inst.Enabled = false
            return
        end
        if not inst:IsA("BasePart") then return end
        local mesh = inst:FindFirstChildWhichIsA("DataModelMesh")
        local size = mesh and inst.Size * mesh.Scale or inst.Size
        local longest = maxn(size.X, size.Y, size.Z)
        local shortest = minn(size.X, size.Y, size.Z)
        local middle = size.X + size.Y + size.Z - longest - shortest
        -- a close-range shot shrinks the game's own tracer part down with it, so judge by how thin
        -- and elongated the shape is rather than an absolute minimum length
        if middle > 0.6 or longest < 0.5 or longest < middle * 4 then return end
        inst.LocalTransparencyModifier = 1
        inst.Transparency = 1
        for _, child in ipairs(inst:GetDescendants()) do
            if child:IsA("Decal") then child.Transparency = 1 end
        end
    end

    -- some games create a tracer Beam/Trail once and reuse it, just flipping Enabled per shot,
    -- so DescendantAdded alone only ever catches it the first time it's parented
    local hookedTracers = setmetatable({}, {__mode = "k"})
    local function watchTracerCandidate(inst)
        if hookedTracers[inst] or not (inst:IsA("Beam") or inst:IsA("Trail")) then return end
        hookedTracers[inst] = true
        trackConnection(inst:GetPropertyChangedSignal("Enabled"):Connect(function()
            if inst.Enabled then pcall(hideGameTracer, inst) end
        end))
    end

    trackConnection(workspace.DescendantAdded:Connect(function(inst)
        pcall(hideGameTracer, inst)
        pcall(watchTracerCandidate, inst)
        -- some games size the tracer just after parenting it
        task.defer(pcall, hideGameTracer, inst)
    end))

    -- cover Beams/Trails that already existed in the workspace before this loaded
    for _, inst in ipairs(workspace:GetDescendants()) do
        pcall(watchTracerCandidate, inst)
    end

    local function currentShotSoundId()
        for _, entry in ipairs(Config.shotSounds) do
            if entry.name == state.ShotSoundPreset then return entry.id end
        end
        return nil
    end

    local function spawnShotSound(position)
        local soundId = currentShotSoundId()
        if not soundId then return end

        local anchor = Instance.new("Part")
        anchor.Name = randomName()
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.CanTouch = false
        anchor.CastShadow = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(0.05, 0.05, 0.05)
        anchor.CFrame = CFrame.new(position)
        anchor.Parent = workspace.CurrentCamera or workspace

        local sound = Instance.new("Sound")
        api.ownSounds[sound] = true
        sound.SoundId = soundId
        sound.Volume = state.ShotSoundVolume
        sound.RollOffMode = Enum.RollOffMode.InverseTapered
        sound.Parent = anchor
        sound:Play()

        poolFx(anchor, 2) -- generous fixed lifetime; most presets are under a couple seconds
    end

    local function record(origin, finish, normal)
        if not (state.BulletTracers or state.MuzzleFlash or state.ImpactSparks or state.ImpactRing or state.ShotSoundOverride) then return end
        if typeof(origin) ~= "Vector3" or typeof(finish) ~= "Vector3" then return end
        -- a shot needs a live character that is holding a weapon; a bare click on the screen is never one
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 or not gunModel(character) then return end
        if UserInputService:GetFocusedTextBox() then return end
        local now = os.clock()
        if now - lastShot < MIN_GAP or not firing() then return end
        lastShot = now
        local muzzle = muzzleOf(origin, finish)

        if state.BulletTracers then draw(muzzle, finish) end
        if state.MuzzleFlash then spawnMuzzleFlash(muzzle) end
        if (finish - muzzle).Magnitude > 2 then
            if state.ImpactSparks then spawnImpactSparks(finish, normal) end
            if state.ImpactRing then spawnImpactRing(finish, normal) end
        end
        if state.ShotSoundOverride then
            spawnShotSound(muzzle)
        end
    end

    -- called from inside the namecall hook: an error here must never reach the game's own call
    function api.shot(origin, finish, normal)
        pcall(record, origin, finish, normal)
    end

    function api.clear()
        dropTracerLayer()
        for i = #active, 1, -1 do
            local part = active[i]
            active[i] = nil
            pcall(function() part:Destroy() end)
        end
        for i = #fxActive, 1, -1 do
            local inst = fxActive[i]
            fxActive[i] = nil
            pcall(function() inst:Destroy() end)
        end
    end

    Config.cleanups[#Config.cleanups + 1] = api.clear
    return api
end)()

do
    local isOurs = type(checkcaller) == "function" and checkcaller or function() return false end

    local mouse = nil
    pcall(function() mouse = LocalPlayer:GetMouse() end)

    -- only redirect rays that look like weapon shots: long, and starting near the camera or the character
    local function plausibleShot(origin, direction)
        if direction.Magnitude < 40 then return false end
        local cam = workspace.CurrentCamera
        if cam and (origin - cam.CFrame.Position).Magnitude <= 15 then return true end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        return root ~= nil and (origin - root.Position).Magnitude <= 20
    end

    local SHOT_NAMES = {
        "shoot", "fire", "hit", "dmg", "damage", "bullet", "gun", "weapon",
        "shot", "attack", "projectile", "cast", "aim", "target", "swing", "throw",
    }

    -- only touch remotes that look like shots, or any remote while a tool is equipped
    local function looksLikeShotRemote(remote)
        local name = tostring(remote.Name):lower()
        for _, word in ipairs(SHOT_NAMES) do
            if name:find(word, 1, true) then return true end
        end
        local char = LocalPlayer.Character
        return char ~= nil and char:FindFirstChildOfClass("Tool") ~= nil
    end

    local WATCHED = {
        FireServer = true, InvokeServer = true, Raycast = true,
        FindPartOnRay = true, FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true,
        ScreenPointToRay = true, ViewportPointToRay = true,
    }

    -- positions near the camera / character are ray origins, never retarget them
    local function nearOrigin(position)
        local cam = workspace.CurrentCamera
        if cam and (position - cam.CFrame.Position).Magnitude <= 12 then return true end
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        return root ~= nil and (position - root.Position).Magnitude <= 12
    end

    local function rewriteArgs(args, aimPoint)
        local origin = nil
        for i = 1, args.n do
            local value = args[i]
            local kind = typeof(value)
            if kind == "CFrame" then
                if nearOrigin(value.Position) then
                    args[i] = CFrame.new(value.Position, aimPoint)
                else
                    args[i] = CFrame.new(aimPoint)
                end
            elseif kind == "Vector3" then
                local magnitude = value.Magnitude
                if magnitude > 1.5 then
                    if not nearOrigin(value) then args[i] = aimPoint end
                elseif magnitude > 1e-3 then
                    origin = origin or SilentAim.aimOrigin()
                    args[i] = (aimPoint - origin).Unit
                end
            end
        end
    end

        -- remote args, workspace raycasts, legacy FindPartOnRay and camera ray helpers
    pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if not (state.SilentAim or state.NoSpread or state.BulletTracers or state.MuzzleFlash
                or state.ImpactSparks or state.ImpactRing or state.ShotSoundOverride) then return oldNamecall(self, ...) end
            local method = getnamecallmethod()
            -- almost every namecall in a game is irrelevant: bail before doing any real work
            if not WATCHED[method] then return oldNamecall(self, ...) end
            if isOurs() then return oldNamecall(self, ...) end

            -- inner namecalls below overwrite the namecall method, so restore it before passing through
            local function pass(...)
                setnamecallmethod(method)
                return oldNamecall(self, ...)
            end

            if method == "FireServer" or method == "InvokeServer" then
                if looksLikeShotRemote(self) then
                    local part, point = SilentAim.target()
                    if part then
                        local args = table.pack(...)
                        rewriteArgs(args, point)
                        return pass(table.unpack(args, 1, args.n))
                    end
                end
            elseif method == "Raycast" then
                local origin, direction = ...
                if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" and plausibleShot(origin, direction) then
                    local part, point = SilentAim.target()
                    if part then direction = (point - origin).Unit * direction.Magnitude end
                    local result = pass(origin, direction, select(3, ...))
                    SilentAim.bulletEffects.shot(origin, result and result.Position or origin + direction, result and result.Normal)
                    return result
                end
            elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList"
                or method == "FindPartOnRayWithWhitelist" then
                local ray = ...
                if typeof(ray) == "Ray" and plausibleShot(ray.Origin, ray.Direction) then
                    local part, point = SilentAim.target()
                    if part then ray = Ray.new(ray.Origin, (point - ray.Origin).Unit * ray.Direction.Magnitude) end
                    local results = table.pack(pass(ray, select(2, ...)))
                    SilentAim.bulletEffects.shot(ray.Origin, results[2] or ray.Origin + ray.Direction, results[1] and results[3])
                    return table.unpack(results, 1, results.n)
                end
            elseif method == "ScreenPointToRay" or method == "ViewportPointToRay" then
                if self == workspace.CurrentCamera then
                    local ray = pass(...)
                    local part, point = SilentAim.target()
                    if part and typeof(ray) == "Ray" then
                        return Ray.new(ray.Origin, (point - ray.Origin).Unit * ray.Direction.Magnitude)
                    end
                    return ray
                end
            end

            return pass(...)
        end))
    end)

    -- mutes the game's own fire sounds by volume while the override is on; hooking Sound.Play
    -- misses sound:Play() (namecall), server-played sounds and Playing = true
    pcall(function()
        local ROOTS = {
            workspace,
            game:GetService("SoundService"),
            game:GetService("ReplicatedStorage"),
            PlayerGui,
        }
        local FIRE_WORDS = {"shoot", "shot", "fire", "gun", "bang", "blast", "muzzle"}
        local STRONG_WORDS = {"gunshot", "shoot", "firesound", "shotsound"}
        local KEEP_WORDS = {"reload", "equip", "empty", "hit", "kill", "impact", "step"}
        local CHARACTER_SOUNDS = {
            Running = true, Jumping = true, Landing = true, FallingDown = true, GettingUp = true,
            Climbing = true, Died = true, FreeFalling = true, Splash = true, Swimming = true,
        }
        local FIRE_WINDOW = 0.25

        local watched = {}
        local rootConnections = {}
        local enabled = false
        local lastPress = 0

        trackConnection(UserInputService.InputBegan:Connect(function(input)
            if isPointerBegin(input) then lastPress = os.clock() end
        end))

        local function firing()
            return os.clock() - lastPress < FIRE_WINDOW
                or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end

        local function hasWord(name, words)
            for _, word in ipairs(words) do
                if name:find(word, 1, true) then return true end
            end
            return false
        end

        local function ownerOf(sound)
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                if character and sound:IsDescendantOf(character) then return player end
            end
            return nil
        end

        local function shouldMute(sound, playing)
            if SilentAim.bulletEffects.ownSounds[sound] or CHARACTER_SOUNDS[sound.Name] then return false end
            local name = sound.Name:lower()
            if hasWord(name, KEEP_WORDS) then return false end

            local owner = ownerOf(sound)
            if owner and owner ~= LocalPlayer then
                local teammate = LocalPlayer.Team ~= nil and owner.Team == LocalPlayer.Team
                return teammate and hasWord(name, FIRE_WORDS)
            end

            local camera = workspace.CurrentCamera
            local inViewmodel = camera ~= nil and sound:IsDescendantOf(camera)
                and sound:FindFirstAncestorOfClass("Model") ~= nil
            local held = inViewmodel
                or (owner == LocalPlayer and sound:FindFirstAncestorOfClass("Tool") ~= nil)

            if (held or owner == LocalPlayer) and hasWord(name, FIRE_WORDS) then return true end
            if hasWord(name, STRONG_WORDS) then return true end
            -- unnamed or oddly named fire sounds: judged only at the moment they play during a shot
            if playing and firing() then
                return held or owner == LocalPlayer or hasWord(name, FIRE_WORDS)
            end
            return false
        end

        local function mute(sound, entry)
            if entry.volume == nil then entry.volume = sound.Volume end
            if sound.Volume ~= 0 then sound.Volume = 0 end
        end

        local function check(sound, entry, playing)
            if entry.volume ~= nil or shouldMute(sound, playing) then mute(sound, entry) end
        end

        local function release(sound)
            local entry = watched[sound]
            if not entry then return end
            watched[sound] = nil
            for _, connection in ipairs(entry.connections) do connection:Disconnect() end
            if entry.volume ~= nil then pcall(function() sound.Volume = entry.volume end) end
        end

        local function watch(instance)
            if not instance:IsA("Sound") or watched[instance] or SilentAim.bulletEffects.ownSounds[instance] then return end
            local entry = {connections = {}}
            watched[instance] = entry
            local list = entry.connections
            list[#list + 1] = instance.Played:Connect(function() check(instance, entry, true) end)
            list[#list + 1] = instance:GetPropertyChangedSignal("Playing"):Connect(function()
                if instance.Playing then check(instance, entry, true) end
            end)
            list[#list + 1] = instance:GetPropertyChangedSignal("Volume"):Connect(function()
                if entry.volume ~= nil and instance.Volume ~= 0 then
                    entry.volume = instance.Volume
                    instance.Volume = 0
                end
            end)
            list[#list + 1] = instance.AncestryChanged:Connect(function(_, parent)
                if parent == nil then
                    release(instance)
                else
                    check(instance, entry, instance.Playing)
                end
            end)
            check(instance, entry, instance.Playing)
        end

        local function disable()
            enabled = false
            for _, connection in ipairs(rootConnections) do connection:Disconnect() end
            table.clear(rootConnections)
            for sound in pairs(watched) do release(sound) end
        end

        local function enable()
            enabled = true
            for _, root in ipairs(ROOTS) do
                rootConnections[#rootConnections + 1] = root.DescendantAdded:Connect(function(instance)
                    pcall(watch, instance)
                end)
                for _, instance in ipairs(root:GetDescendants()) do pcall(watch, instance) end
            end
        end

        trackConnection(RunService.Heartbeat:Connect(function()
            if state.ShotSoundOverride ~= enabled then
                if state.ShotSoundOverride then enable() else disable() end
            end
        end))

        Config.cleanups[#Config.cleanups + 1] = disable
    end)

    -- games that read Mouse.Hit / Mouse.Target / Mouse.UnitRay to aim.
    -- __index is hot, so this hook is only installed the first time silent aim / no spread is switched on.
    local mouseHookInstalled = false
    local function installMouseHook()
        if mouseHookInstalled or not mouse then return end
        mouseHookInstalled = true
        pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if rawequal(self, mouse) and (state.SilentAim or (state.NoSpread and state.NoSpreadMouse)) and not isOurs() then
                if key == "Hit" or key == "Target" or key == "UnitRay" then
                    local part, point = SilentAim.target()
                    if part then
                        if key == "Hit" then return CFrame.new(point) end
                        if key == "Target" then return part end
                        local cam = workspace.CurrentCamera
                        local from = cam and cam.CFrame.Position or SilentAim.aimOrigin()
                        return Ray.new(from, (point - from).Unit)
                    end
                end
            end
            return oldIndex(self, key)
        end))
        end)
    end
    SilentAim.installMouseHook = installMouseHook
    if state.SilentAim or (state.NoSpread and state.NoSpreadMouse) then installMouseHook() end
end

--// Trigger Bot
local TriggerBot = (function()
    local conn = nil
    local firing = false

    local function targetUnderCrosshair()
        Camera = workspace.CurrentCamera
        if not Camera then return nil end
        local center = aimCenter()
        local fov = 36 * maxn(state.TriggerBotHitboxMul, 0.05)
        local best, bestDist = nil, huge

        for _, player in ipairs(Players:GetPlayers()) do
            local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
            if player ~= LocalPlayer and not (state.TriggerBotTeamCheck and isTeammate) then
                local character = getAlive(player)
                if character then
                    local part = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
                    if part then
                        local screenPoint, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen and screenPoint.Z > 0 then
                            local d = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
                            if d <= fov and d < bestDist
                                and (not state.TriggerBotWallCheck or hasLineOfSight(part, character)) then
                                best, bestDist = player, d
                            end
                        end
                    end
                end
            end
        end
        return best
    end

    local function fire()
        if firing then return end
        firing = true
        task.delay(maxn(state.TriggerBotDelay, 0) / 1000, function()
            if not state.TriggerBot then firing = false; return end
            pcall(function()
                if type(mouse1press) == "function" then mouse1press() end
            end)
            task.delay(maxn(state.TriggerBotRelease, 0) / 1000, function()
                pcall(function()
                    if type(mouse1release) == "function" then mouse1release() end
                end)
                firing = false
            end)
        end)
    end

    local function step()
        if not state.TriggerBot then return end
        if targetUnderCrosshair() then fire() end
    end

    local function stop()
        if conn then conn:Disconnect(); conn = nil end
        firing = false
        pcall(function()
            if type(mouse1release) == "function" then mouse1release() end
        end)
    end

    local function start()
        stop()
        conn = RunService.Heartbeat:Connect(step)
    end

    return { start = start, stop = stop }
end)()

--// Spectate
local spectateTarget = nil
local spectateStatus = nil
local setLockEnabled = nil
local playerRows = {}
local rowBase

local spectateYaw, spectatePitch = 0, -0.15
local spectateLooking = false
local spectateLosParams = RaycastParams.new()
spectateLosParams.FilterType = Enum.RaycastFilterType.Exclude
spectateLosParams.IgnoreWater = true

local function updateSpectateStatus()
    local name = spectateTarget and spectateTarget.DisplayName
    if spectateStatus then
        spectateStatus.Text = name and ("Spectating: " .. name) or ""
    end
    if rowBase then
        for player, row in pairs(playerRows) do
            tween(row, {BackgroundColor3 = rowBase(player)}, 0.15)
            local sb = row:FindFirstChild("SpectateBtn", true)
            if sb then sb.Text = (spectateTarget == player) and "STOP" or "SPECTATE" end
        end
    end
end

local function resetCamera()
    local camera = workspace.CurrentCamera
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if camera then camera.CameraType = Enum.CameraType.Custom end
    if camera and humanoid then camera.CameraSubject = humanoid end
    if spectateLooking then
        spectateLooking = false
        pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
    end
end

local function spectateCameraStep()
    if not spectateTarget then return end
    local character = spectateTarget.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    if not humanoid or not root or not camera then return end
    if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end

    local focus = root.Position + Vector3.new(0, 2, 0)
    local rotation = CFrame.Angles(0, spectateYaw, 0) * CFrame.Angles(spectatePitch, 0, 0)
    local camPos = focus + rotation * Vector3.new(0, 0, CFG.SPECTATE_DISTANCE)

    local localCharacter = LocalPlayer.Character
    spectateLosParams.FilterDescendantsInstances = localCharacter and {character, localCharacter} or {character}
    local hit = workspace:Raycast(focus, camPos - focus, spectateLosParams)
    if hit then camPos = hit.Position + hit.Normal * 0.3 end

    camera.CFrame = CFrame.lookAt(camPos, focus)
end

local function stopSpectating()
    if not spectateTarget then return end
    spectateTarget = nil
    updateSpectateStatus()
    resetCamera()
end

local function spectate(player)
    if player == LocalPlayer or player.Parent ~= Players then return end
    local _, humanoid = getAlive(player)
    if not humanoid then return end
    if state.Lock and setLockEnabled then setLockEnabled(false) end
    spectateTarget = player
    local camera = workspace.CurrentCamera
    camera.CameraType = Enum.CameraType.Scriptable
    spectateCameraStep()
    updateSpectateStatus()
end

local function cycleSpectate(direction)
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and getAlive(player) then list[#list + 1] = player end
    end
    if #list == 0 then return end
    table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
    local index = table.find(list, spectateTarget) or 0
    index = (index - 1 + direction) % #list + 1
    spectate(list[index])
end

--// FPS unlocker
local setCap = nil
do
    local ok, fn = pcall(function() return setfpscap end)
    if ok and type(fn) == "function" then setCap = fn end
end

local function applyFPS()
    if not setCap then return end
    pcall(setCap, state.FPSUnlock and state.FPSCap or CFG.FPS_DEFAULT)
end

--// GUI root
local function getGuiParent()
    local ok, holder = pcall(function() return type(gethui) == "function" and gethui() or nil end)
    if ok and typeof(holder) == "Instance" then return holder end
    return PlayerGui
end

Config.getGuiParent = getGuiParent

-- loads a gear/model asset into an ImageLabel, falling back to pulling the texture out of its
-- object graph when the id doesn't resolve as a plain image; shared by the title icon and the HUD logo
function Config.loadLogoInto(imageLabel, assetId)
    imageLabel.Image = "rbxassetid://" .. assetId
    task.spawn(function()
        local contentProvider = game:GetService("ContentProvider")
        pcall(function() contentProvider:PreloadAsync({imageLabel}) end)
        local okStatus, status = pcall(function() return contentProvider:GetAssetFetchStatus(imageLabel.Image) end)
        if okStatus and status == Enum.AssetFetchStatus.Success then return end

        local okObjects, objects = pcall(function() return game:GetObjects("rbxassetid://" .. assetId) end)
        if (not okObjects or type(objects) ~= "table") and type(getobjects) == "function" then
            okObjects, objects = pcall(getobjects, "rbxassetid://" .. assetId)
        end
        if not okObjects or type(objects) ~= "table" then return end

        local function textureOf(inst)
            local ok, value = pcall(function()
                if inst:IsA("Decal") or inst:IsA("Texture") then return inst.Texture end
                if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then return inst.Image end
                if inst:IsA("SpecialMesh") then return inst.TextureId end
                if inst:IsA("MeshPart") then return inst.TextureID end
                if inst:IsA("ShirtGraphic") then return inst.Graphic end
                return nil
            end)
            if ok and type(value) == "string" and value ~= "" then return value end
            return nil
        end

        for _, root in ipairs(objects) do
            local found = textureOf(root)
            if not found then
                for _, child in ipairs(root:GetDescendants()) do
                    found = textureOf(child)
                    if found then break end
                end
            end
            if found and imageLabel.Parent then
                imageLabel.Image = found
                break
            end
        end
        for _, root in ipairs(objects) do pcall(function() root:Destroy() end) end
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = CFG.GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getGuiParent()

local function newStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = parent
    return s
end

-- Friend / enemy face drawn from shapes (two eyes + a mouth arc) so it is always dead-centre in its circle.
-- parent: the circle it sits inside. Returns {set = fn(happy), setColor = fn(color)}.
function Config.drawFace(parent, size, color, z)
    local eyeSize = maxn(2, floor(size * 0.16 + 0.5))
    local mouthW = floor(size * 0.5 + 0.5)
    local clipH = floor(size * 0.22 + 0.5)
    local stroke = size >= 18 and 1.5 or 1.2
    local pad = 2

    local function dot(xScale)
        local d = Instance.new("Frame")
        d.AnchorPoint = Vector2.new(0.5, 0.5)
        d.Position = UDim2.new(xScale, 0, 0.3, 0)
        d.Size = UDim2.fromOffset(eyeSize, eyeSize)
        d.BackgroundColor3 = color
        d.BorderSizePixel = 0
        d.ZIndex = z
        d.Parent = parent
        round(d, eyeSize)
        return d
    end
    local eyeL, eyeR = dot(0.33), dot(0.67)

    local clip = Instance.new("Frame")
    clip.AnchorPoint = Vector2.new(0.5, 0.5)
    clip.Size = UDim2.fromOffset(mouthW + pad * 2, clipH + pad)
    clip.BackgroundTransparency = 1
    clip.BorderSizePixel = 0
    clip.ClipsDescendants = true
    clip.ZIndex = z
    clip.Parent = parent

    local arc = Instance.new("Frame")
    arc.Size = UDim2.fromOffset(mouthW, mouthW)
    arc.BackgroundTransparency = 1
    arc.BorderSizePixel = 0
    arc.ZIndex = z
    arc.Parent = clip
    round(arc, mouthW).CornerRadius = UDim.new(0.5, 0)
    local arcStroke = newStroke(arc, color, stroke)
    arcStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local face = {}

    function face.set(happy)
        if happy then
            clip.Position = UDim2.new(0.5, 0, 0.62, 0)
            arc.Position = UDim2.fromOffset(pad, -(mouthW - clipH))
        else
            clip.Position = UDim2.new(0.5, 0, 0.7, 0)
            arc.Position = UDim2.fromOffset(pad, pad)
        end
    end

    function face.setColor(c)
        eyeL.BackgroundColor3 = c
        eyeR.BackgroundColor3 = c
        arcStroke.Color = c
    end

    face.set(true)
    return face
end

local playerList, lodBias, clearAllESP, removeESP, safeEspStep, Rel
do
--// ESP engine
local espLayer = Instance.new("Frame")
espLayer.Name = "ESPLayer"
espLayer.BackgroundTransparency = 1
espLayer.BorderSizePixel = 0
espLayer.Size = UDim2.fromScale(1, 1)
espLayer.ZIndex = 1
espLayer.Parent = gui

local espObjects = {}
playerList = Players:GetPlayers()
lodBias = 0
local lastEspError = nil

Rel = {map = genv.__ESP_LOCK_REL}
do
    local HttpService = game:GetService("HttpService")
    local FILE = "BunHub_Relations.json"
    if type(Rel.map) ~= "table" then
        Rel.map = {}
        pcall(function()
            if type(isfile) == "function" and type(readfile) == "function" and isfile(FILE) then
                local data = HttpService:JSONDecode(readfile(FILE))
                for _, id in ipairs(data.friends or {}) do Rel.map[id] = "friend" end
                for _, id in ipairs(data.enemies or {}) do Rel.map[id] = "enemy" end
            end
        end)
        genv.__ESP_LOCK_REL = Rel.map
    end
    function Rel.save()
        pcall(function()
            if type(writefile) ~= "function" then return end
            local friends, enemies = {}, {}
            for id, kind in pairs(Rel.map) do
                if kind == "friend" then friends[#friends + 1] = id else enemies[#enemies + 1] = id end
            end
            writefile(FILE, HttpService:JSONEncode({friends = friends, enemies = enemies}))
        end)
    end
end

local TOP_OFFSET = Vector3.new(0, 2.7, 0)
local BOT_OFFSET = Vector3.new(0, 3.1, 0)
local HP_GREEN = Color3.fromRGB(90, 255, 120)
local HP_RED = Color3.fromRGB(255, 70, 70)
local SUB_TEXT = Color3.fromRGB(215, 215, 215)

local function newFrame(parent, z)
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ZIndex = z or 1
    f.Parent = parent
    return f
end


local function newText(parent, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    l.TextColor3 = WHITE
    l.ZIndex = 3
    l.TextWrapped = false
    l.Parent = parent
    local s = newStroke(l, BLACK, 1.5)
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    return l, s
end

local function setRect(frame, x, y, w, h)
    frame.Position = UDim2.fromOffset(x, y)
    frame.Size = UDim2.fromOffset(w, h)
end

function removeESP(player)
    local obj = espObjects[player]
    if not obj then return end
    espObjects[player] = nil
    if obj.highlight then pcall(function() obj.highlight:Destroy() end) end
    pcall(function() obj.container:Destroy() end)
end

function clearAllESP()
    for player in pairs(espObjects) do removeESP(player) end
end

local function buildESP(player)
    local container = newFrame(espLayer, 1)
    container.Name = player.Name
    container.Visible = false

    local tracer = newFrame(container, 1)
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundTransparency = 0
    tracer.BackgroundColor3 = WHITE
    tracer.Visible = false
    local tracerStroke = newStroke(tracer, BLACK, 1)
    tracerStroke.Transparency = 0.35

    local group = newFrame(container, 1)

    local boxFull = newFrame(group, 1)
    local boxOut = newFrame(boxFull, 1)
    newStroke(boxOut, BLACK, 1)
    local box = newFrame(boxFull, 2)
    local boxStroke = newStroke(box, WHITE, 1)
    local boxIn = newFrame(boxFull, 1)
    newStroke(boxIn, BLACK, 1)

    local boxCorners = newFrame(group, 1)
    local corners = {}
    for i = 1, 8 do
        local c = newFrame(boxCorners, 2)
        c.BackgroundTransparency = 0
        c.BackgroundColor3 = WHITE
        newStroke(c, BLACK, 1)
        corners[i] = c
    end

    local nameLabel, nameStroke = newText(group, true)
    nameLabel.AnchorPoint = Vector2.new(0.5, 1)
    nameLabel.Text = player.DisplayName

    local distLabel, distStroke = newText(group, false)
    distLabel.AnchorPoint = Vector2.new(0.5, 0)
    distLabel.TextColor3 = SUB_TEXT

    local toolLabel, toolStroke = newText(group, false)
    toolLabel.AnchorPoint = Vector2.new(0.5, 0)
    toolLabel.TextColor3 = SUB_TEXT

    local hpBack = newFrame(group, 2)
    hpBack.BackgroundTransparency = 0.35
    hpBack.BackgroundColor3 = BLACK
    newStroke(hpBack, BLACK, 1)
    local hpFill = newFrame(hpBack, 3)
    hpFill.AnchorPoint = Vector2.new(0, 1)
    hpFill.Position = UDim2.fromScale(0, 1)
    hpFill.Size = UDim2.fromScale(1, 1)
    hpFill.BackgroundTransparency = 0
    hpFill.BackgroundColor3 = HP_GREEN

    -- friend / enemy face icon shown beside the name (shape-drawn so it is centred in the circle)
    local icon = newFrame(group, 3)
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Size = UDim2.fromOffset(16, 16)
    icon.Visible = false
    round(icon, 8).CornerRadius = UDim.new(0.5, 0)
    local iconStroke = newStroke(icon, WHITE, 1.5)
    local iconFace = Config.drawFace(icon, 16, WHITE, 4)

    local obj = {
        container = container, group = group, tracer = tracer,
        boxFull = boxFull, boxOut = boxOut, box = box, boxStroke = boxStroke, boxIn = boxIn,
        boxCorners = boxCorners, corners = corners,
        nameLabel = nameLabel, distLabel = distLabel, toolLabel = toolLabel,
        texts = {{nameLabel, nameStroke}, {distLabel, distStroke}, {toolLabel, toolStroke}},
        hpBack = hpBack, hpFill = hpFill,
        icon = icon, iconStroke = iconStroke, iconFace = iconFace, iconKind = nil,

        character = nil, humanoid = nil, root = nil, highlight = nil,
        shown = false, onScreen = true, tracerVis = false,
        skip = 0, ver = -1, fade = -1, hpQ = -1, mark = nil,
        toolName = "", toolAt = 0,
        distInt = -1, nameText = player.DisplayName,
        color = nil,
        lx = nil, ly = nil, lw = nil, lh = nil,
    }
    espObjects[player] = obj
    return obj
end

local function hideESP(obj)
    if obj.shown then
        obj.shown = false
        obj.container.Visible = false
    end
    if obj.highlight then
        obj.highlight:Destroy()
        obj.highlight = nil
    end
end

local function refreshTextVisibility(obj)
    obj.nameLabel.Visible = state.ShowName
    obj.distLabel.Visible = state.ShowDistance
    obj.toolLabel.Visible = state.ShowTool and obj.toolName ~= ""
end

local function applySettings(obj)
    obj.ver = stateVersion
    local ts = state.TextSize

    obj.nameLabel.TextSize = ts
    obj.nameLabel.Size = UDim2.fromOffset(220, ts + 2)
    obj.distLabel.TextSize = ts - 2
    obj.distLabel.Size = UDim2.fromOffset(220, ts)
    obj.toolLabel.TextSize = ts - 2
    obj.toolLabel.Size = UDim2.fromOffset(220, ts)

    refreshTextVisibility(obj)
    obj.hpBack.Visible = state.ShowHealth
    obj.boxFull.Visible = state.ShowBox and state.BoxStyle == "Full"
    obj.boxCorners.Visible = state.ShowBox and state.BoxStyle == "Corners"
    obj.box.BackgroundTransparency = state.BoxFill and 0.85 or 1

    obj.tracerVis = false
    obj.tracer.Visible = false

    obj.color = nil
    obj.fade = -1
    obj.hpQ = -1
    obj.toolAt = 0
    obj.distInt = -1
    obj.lx = nil
end

local function applyColor(obj, color)
    obj.color = color
    obj.nameLabel.TextColor3 = color
    obj.boxStroke.Color = color
    obj.box.BackgroundColor3 = color
    for i = 1, 8 do obj.corners[i].BackgroundColor3 = color end
    obj.tracer.BackgroundColor3 = color
    obj.iconStroke.Color = color
    obj.iconFace.setColor(color)
    if obj.highlight then
        obj.highlight.OutlineColor = state.OutlineGlobal and color or state.OutlineColor
        obj.highlight.FillColor = state.ChamsGlobal and color or state.ChamsColor
    end
    if obj.lines then
        for i = 1, #obj.lines do obj.lines[i].BackgroundColor3 = color end
    end
end

local function applyFade(obj, fade)
    obj.fade = fade
    for i = 1, 3 do
        local t = obj.texts[i]
        t[1].TextTransparency = fade
        t[2].Transparency = fade
    end
    obj.boxStroke.Transparency = fade
    for i = 1, 8 do obj.corners[i].BackgroundTransparency = fade end
    obj.tracer.BackgroundTransparency = fade
    obj.hpFill.BackgroundTransparency = fade
    obj.hpBack.BackgroundTransparency = 0.35 + fade * 0.65
    if obj.lines then
        for i = 1, #obj.lines do
            obj.lines[i].BackgroundTransparency = fade
            obj.lineStrokes[i].Transparency = 0.5 + fade * 0.5
        end
    end
end

local function layoutESP(obj, x, y, bw, bh)
    local ts = state.TextSize
    local cx = x + floor(bw / 2)

    if state.ShowBox then
        if state.BoxStyle == "Full" then
            setRect(obj.boxOut, x - 1, y - 1, bw + 2, bh + 2)
            setRect(obj.box, x, y, bw, bh)
            setRect(obj.boxIn, x + 1, y + 1, maxn(bw - 2, 0), maxn(bh - 2, 0))
        else
            local len = clamp(floor(minn(bw, bh) * 0.28), 3, 40)
            local t = 2
            local c = obj.corners
            setRect(c[1], x, y, len, t)
            setRect(c[2], x, y, t, len)
            setRect(c[3], x + bw - len, y, len, t)
            setRect(c[4], x + bw - t, y, t, len)
            setRect(c[5], x, y + bh - t, len, t)
            setRect(c[6], x, y + bh - len, t, len)
            setRect(c[7], x + bw - len, y + bh - t, len, t)
            setRect(c[8], x + bw - t, y + bh - len, t, len)
        end
    end

    obj.nameLabel.Position = UDim2.fromOffset(cx, y - 3)
    local yy = y + bh + 2
    obj.distLabel.Position = UDim2.fromOffset(cx, yy)
    if state.ShowDistance then yy += ts - 1 end
    obj.toolLabel.Position = UDim2.fromOffset(cx, yy)
    setRect(obj.hpBack, x - 7, y, 3, bh)
end

local function clipToViewport(cx, cy, tx, ty, vw, vh)
    local m = 3
    if tx >= m and tx <= vw - m and ty >= m and ty <= vh - m then return tx, ty end
    local dx, dy = tx - cx, ty - cy
    local s = 1
    if tx < m then s = minn(s, (m - cx) / dx)
    elseif tx > vw - m then s = minn(s, (vw - m - cx) / dx) end
    if ty < m then s = minn(s, (m - cy) / dy)
    elseif ty > vh - m then s = minn(s, (vh - m - cy) / dy) end
    return cx + dx * s, cy + dy * s
end

--// Skeleton
local Skeleton = {
    R15 = {
        {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
        {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
        {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
    },
    R6 = {
        {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
        {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
    },
    cache = {},
}

function Skeleton.build(obj, character, humanoid)
    local map = humanoid.RigType == Enum.HumanoidRigType.R15 and Skeleton.R15 or Skeleton.R6
    obj.skelChar = character
    obj.skelMap = map
    obj.joints = {}
    for i = 1, #map do obj.joints[i] = {false, false} end

    while #obj.lines < #map do
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BorderSizePixel = 0
        line.BackgroundColor3 = obj.color or WHITE
        line.BackgroundTransparency = maxn(obj.fade, 0)
        line.Size = UDim2.fromOffset(0, 1)
        line.ZIndex = 2
        line.Visible = false
        line.Parent = obj.skel
        local stroke = newStroke(line, BLACK, 1)
        stroke.Transparency = 0.5 + maxn(obj.fade, 0) * 0.5
        obj.lines[#obj.lines + 1] = line
        obj.lineStrokes[#obj.lineStrokes + 1] = stroke
    end
    for i = #map + 1, #obj.lines do obj.lines[i].Visible = false end
end

function Skeleton.project(camera, part)
    local point = Skeleton.cache[part]
    if point == nil then
        local v = camera:WorldToViewportPoint(part.Position)
        point = v.Z > 0 and v or false
        Skeleton.cache[part] = point
    end
    return point
end

function Skeleton.update(obj, camera, character, humanoid)
    if not obj.skel then
        obj.skel = newFrame(obj.container, 1)
        obj.skel.Name = "Skeleton"
        obj.lines, obj.lineStrokes = {}, {}
    end
    if obj.skelChar ~= character then Skeleton.build(obj, character, humanoid) end
    if not obj.skel.Visible then obj.skel.Visible = true end

    local map, joints, lines = obj.skelMap, obj.joints, obj.lines
    table.clear(Skeleton.cache)

    for i = 1, #map do
        local pair, slot, line = map[i], joints[i], lines[i]
        local a, b = slot[1], slot[2]
        if not a or not a.Parent then
            local found = character:FindFirstChild(pair[1])
            a = (found and found:IsA("BasePart")) and found or false
            slot[1] = a
        end
        if not b or not b.Parent then
            local found = character:FindFirstChild(pair[2])
            b = (found and found:IsA("BasePart")) and found or false
            slot[2] = b
        end

        local pa = a and Skeleton.project(camera, a)
        local pb = b and Skeleton.project(camera, b)
        if pa and pb then
            local dx, dy = pb.X - pa.X, pb.Y - pa.Y
            line.Position = UDim2.fromOffset((pa.X + pb.X) * 0.5, (pa.Y + pb.Y) * 0.5)
            line.Size = UDim2.fromOffset(sqrt(dx * dx + dy * dy), 1)
            line.Rotation = deg(atan2(dy, dx))
            if not line.Visible then line.Visible = true end
        elseif line.Visible then
            line.Visible = false
        end
    end
end

local function updateESP(player, camera, viewport, mouse, origin, now)
    local obj = espObjects[player]
    local character = player.Character
    if not character then
        if obj then hideESP(obj) end
        return
    end

    if obj and obj.skip > 0 then
        obj.skip -= 1
        return
    end

    local mark = Rel.map[player.UserId]
    if not mark and state.HideTeammates and player.Team ~= nil and player.Team == LocalPlayer.Team then
        if obj then hideESP(obj); obj.skip = 5 end
        return
    end

    local humanoid, root
    if obj and obj.character == character
        and obj.humanoid and obj.humanoid.Parent
        and obj.root and obj.root.Parent then
        humanoid, root = obj.humanoid, obj.root
    else
        humanoid = character:FindFirstChildOfClass("Humanoid")
        root = character:FindFirstChild("HumanoidRootPart")
        if obj then
            if obj.character ~= character and obj.highlight then
                obj.highlight:Destroy()
                obj.highlight = nil
            end
            obj.character, obj.humanoid, obj.root = character, humanoid, root
        end
    end

    if not humanoid or not root or humanoid.Health <= 0 then
        if obj then hideESP(obj); obj.skip = 4 end
        return
    end

    local rp = root.Position
    local distance = (origin - rp).Magnitude
    local maxDist = state.MaxESPDistance

    if distance > maxDist and not mark then
        if obj then hideESP(obj); obj.skip = 5 end
        return
    end

    if not obj then
        obj = buildESP(player)
        obj.character, obj.humanoid, obj.root = character, humanoid, root
    end

    if obj.ver ~= stateVersion then applySettings(obj) end

    local top = camera:WorldToViewportPoint(rp + TOP_OFFSET)
    local bot = camera:WorldToViewportPoint(rp - BOT_OFFSET)
    local vw, vh = viewport.X, viewport.Y

    local x, y, bw, bh = 0, 0, 0, 0
    local onScreen = false
    if top.Z > 0 and bot.Z > 0 then
        local h = absn(bot.Y - top.Y)
        if h < 6 then h = 6 end
        local w = h * 0.55
        bw, bh = floor(w + 0.5), floor(h + 0.5)
        x = floor((top.X + bot.X) * 0.5 - w * 0.5 + 0.5)
        y = floor(minn(top.Y, bot.Y) + 0.5)
        onScreen = x + bw > 0 and x < vw and y + bh > 0 and y < vh
    end

    local interval = 1
    if distance / maxDist > 0.75 then interval = 2 end
    if not onScreen and not state.ShowTracer then interval = 2 end
    if mark then interval = 1 else interval += lodBias end
    obj.skip = interval - 1

    if not obj.shown then
        obj.shown = true
        obj.container.Visible = true
    end
    if onScreen ~= obj.onScreen then
        obj.onScreen = onScreen
        obj.group.Visible = onScreen
    end

    local color = state.ESPColor
    if state.TeamColor and player.Team then color = player.TeamColor.Color end
    if mark == "friend" then color = state.FriendColor
    elseif mark == "enemy" then color = state.EnemyColor end
    if color ~= obj.color then applyColor(obj, color) end

    if mark ~= obj.mark then
        obj.mark = mark
        obj.container.ZIndex = mark and 3 or 1
        obj.nameText = nil
    end

    if state.ShowHighlight or state.ShowChams then
        local hl = obj.highlight
        if not hl or not hl.Parent then
            hl = Instance.new("Highlight")
            hl.Name = CFG.HL_NAME
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.OutlineColor = state.OutlineGlobal and color or state.OutlineColor
            hl.FillColor = state.ChamsGlobal and color or state.ChamsColor
            hl.Adornee = character
            hl.Parent = gui
            obj.highlight = hl
            obj.hlVer = nil
        end
        if obj.hlVer ~= stateVersion then
            obj.hlVer = stateVersion
            hl.OutlineColor = state.OutlineGlobal and color or state.OutlineColor
            hl.FillColor = state.ChamsGlobal and color or state.ChamsColor
            hl.OutlineTransparency = state.ShowHighlight and 0 or 1
            hl.FillTransparency = state.ShowChams and (1 - state.ChamsOpacity / 100) or 1
        end
    elseif obj.highlight then
        obj.highlight:Destroy()
        obj.highlight = nil
    end

    local fade = 0
    if state.FadeWithDistance and not mark then
        fade = clamp((distance - maxDist * 0.4) / (maxDist * 0.6), 0, 1) * 0.6
    end
    fade = floor(fade * 20 + 0.5) / 20
    if fade ~= obj.fade then applyFade(obj, fade) end

    if onScreen then
        if x ~= obj.lx or y ~= obj.ly or bw ~= obj.lw or bh ~= obj.lh then
            obj.lx, obj.ly, obj.lw, obj.lh = x, y, bw, bh
            layoutESP(obj, x, y, bw, bh)
        end

        local displayName = player.DisplayName
        if displayName ~= obj.nameText then
            obj.nameText = displayName
            obj.nameLabel.Text = displayName
        end

        if mark then
            if obj.iconKind ~= mark then
                obj.iconKind = mark
                obj.iconFace.set(mark == "friend")
            end
            local nameWidth = state.ShowName and obj.nameLabel.TextBounds.X or 0
            obj.icon.Position = UDim2.fromOffset(
                x + floor(bw / 2) - floor(nameWidth / 2) - 12,
                y - 3 - floor((state.TextSize + 2) / 2)
            )
            if not obj.icon.Visible then obj.icon.Visible = true end
        elseif obj.icon.Visible then
            obj.icon.Visible = false
            obj.iconKind = nil
        end

        if state.ShowDistance then
            local d = floor(distance + 0.5)
            if d ~= obj.distInt then
                obj.distInt = d
                obj.distLabel.Text = string.format("%dm", d)
            end
        end

        if state.ShowTool and now >= obj.toolAt then
            obj.toolAt = now + 0.4
            local tool = character:FindFirstChildOfClass("Tool")
            local toolName = tool and tool.Name or ""
            if toolName ~= obj.toolName then
                obj.toolName = toolName
                obj.toolLabel.Text = toolName
            end
            obj.toolLabel.Visible = toolName ~= ""
        end

        if state.ShowHealth then
            local frac = clamp(humanoid.Health / maxn(humanoid.MaxHealth, 1), 0, 1)
            local q = floor(frac * 40 + 0.5)
            if q ~= obj.hpQ then
                obj.hpQ = q
                obj.hpFill.Size = UDim2.fromScale(1, frac)
                obj.hpFill.BackgroundColor3 = HP_RED:Lerp(HP_GREEN, frac)
            end
        end
    end

    if state.ShowSkeleton and onScreen then
        Skeleton.update(obj, camera, character, humanoid)
    elseif obj.skel and obj.skel.Visible then
        obj.skel.Visible = false
    end

    local drawTracer = false
    if state.ShowTracer then
        local fx, fy
        if bot.Z > 0 then
            fx, fy = bot.X, bot.Y
        else
            local rel = camera.CFrame:PointToObjectSpace(rp)
            local dx, dy = rel.X, -rel.Y
            local m = sqrt(dx * dx + dy * dy)
            if m < 1e-3 then dx, dy, m = 0, 1, 1 end
            local far = vw + vh
            fx, fy = vw * 0.5 + dx / m * far, vh * 0.5 + dy / m * far
        end
        fx, fy = clipToViewport(vw * 0.5, vh * 0.5, fx, fy, vw, vh)

        local ox, oy
        local originMode = state.TracerOrigin
        if originMode == "Center" then ox, oy = vw * 0.5, vh * 0.5
        elseif originMode == "Mouse" and mouse then ox, oy = mouse.X, mouse.Y
        else ox, oy = vw * 0.5, vh - 2 end

        local dx, dy = fx - ox, fy - oy
        local len = sqrt(dx * dx + dy * dy)
        if len >= 2 then
            drawTracer = true
            local tracer = obj.tracer
            tracer.Position = UDim2.fromOffset((ox + fx) * 0.5, (oy + fy) * 0.5)
            tracer.Size = UDim2.fromOffset(len, state.TracerThickness)
            tracer.Rotation = deg(atan2(dy, dx))
        end
    end
    if drawTracer ~= obj.tracerVis then
        obj.tracerVis = drawTracer
        obj.tracer.Visible = drawTracer
    end
end

local function espStep()
    if not state.ESP then
        if next(espObjects) then clearAllESP() end
        return
    end

    local camera = workspace.CurrentCamera
    if not camera then return end
    Camera = camera

    local viewport = camera.ViewportSize
    local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local origin = localRoot and localRoot.Position or camera.CFrame.Position
    local mouse = (state.ShowTracer and state.TracerOrigin == "Mouse")
        and UserInputService:GetMouseLocation() or nil
    local now = os.clock()

    for i = 1, #playerList do
        local player = playerList[i]
        if player ~= LocalPlayer then
            local ok, err = pcall(updateESP, player, camera, viewport, mouse, origin, now)
            if not ok then
                if err ~= lastEspError then
                    lastEspError = err
                    warn("[HUD] ESP error:", err)
                end
                pcall(removeESP, player)
            end
        end
    end
end

function safeEspStep()
    local ok, err = pcall(espStep)
    if not ok and err ~= lastEspError then
        lastEspError = err
        warn("[HUD] ESP step error:", err)
    end
end

end

--// Shape drawing: glyph icons render as empty boxes in the menu font, so icons are built from frames
function Config.drawLine(parent, x1, y1, x2, y2, color, thickness)
    local dx, dy = x2 - x1, y2 - y1
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    line.Size = UDim2.fromOffset(sqrt(dx * dx + dy * dy) + 1, thickness or 2)
    line.Rotation = deg(atan2(dy, dx))
    line.BackgroundColor3 = color
    line.BorderSizePixel = 0
    line.ZIndex = 2
    line.Parent = parent
    round(line, 1)
    return line
end

-- Lucide icons as uploaded Roblox images (ids from dawid-scripts/Fluent, src/Icons.lua)
Config.navIcons = {
    home = "rbxassetid://10723407389", -- house, id recalled from the Lucide set and not checked
    aimbot = "rbxassetid://10709818534", -- crosshair
    rage = "rbxassetid://10709818534", -- crosshair again, no separate icon id verified for this tab
    preview = "rbxassetid://10723346959", -- eye, shared with ESP
    esp = "rbxassetid://10723346959", -- eye
    visual = "rbxassetid://10734910430", -- palette
    spectate = "rbxassetid://10747373426", -- users
    movement = "rbxassetid://10734920149", -- person-standing
    misc = "rbxassetid://10723424838", -- layout-grid
    settings = "rbxassetid://10734950309", -- settings
}

--// Main window
local main = Instance.new("CanvasGroup")
main.Name = "Main"
main.Size = UDim2.fromOffset(820, 580)
main.Position = UDim2.new(0.5, -410, 0.5, -290)
main.BackgroundColor3 = THEME.Shell
main.BorderSizePixel = 0
main.ZIndex = 5
main.Parent = gui
round(main, 10)

local restPosition = main.Position
newStroke(main, THEME.Line, 1)

-- true while the cursor is over the open menu; a click there is never a shot
function Config.overMenu()
    if not main.Visible then return false end
    local mouse = UserInputService:GetMouseLocation()
    local pos, size = main.AbsolutePosition, main.AbsoluteSize
    return mouse.X >= pos.X and mouse.X <= pos.X + size.X
        and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
end

do
    local bg = Instance.new("Frame")
    bg.Name = "Bg"
    bg.ZIndex = 0
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = THEME.Shell
    bg.BorderSizePixel = 0
    bg.Parent = main

    local topo = Instance.new("ImageLabel")
    topo.Name = "Topography"
    topo.Size = UDim2.fromScale(1, 1)
    topo.BackgroundTransparency = 1
    topo.ImageColor3 = Color3.fromRGB(170, 170, 170)
    topo.ScaleType = Enum.ScaleType.Crop
    topo.Parent = bg
    Config.topo = topo

    -- the store id is a decal, so pull the texture out of it; the thumbnail is the fallback
    local assetId = "7032472201"
    topo.Image = "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420"
    task.spawn(function()
        local ok, objects = pcall(function() return game:GetObjects("rbxassetid://" .. assetId) end)
        if not ok or type(objects) ~= "table" then return end
        for _, object in ipairs(objects) do
            if object:IsA("Decal") and object.Texture ~= "" and topo.Parent then
                topo.Image = object.Texture
            end
            object:Destroy()
        end
    end)
end

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.Active = true
titleBar.ZIndex = 6 -- sidebar is a later sibling of equal ZIndex and was painting over the top-left corner, hiding the dots
titleBar.Parent = main

local trafficLights = {}
do
    -- macOS-style traffic lights: flat circular dots, top-right of the window, minimize + close
    -- only (no maximize). A faint glyph appears on hover, same as the real thing.
    local holder = Instance.new("Frame")
    holder.Name = "TrafficLights"
    holder.BackgroundTransparency = 1
    holder.Position = UDim2.new(1, -46, 0, 0)
    holder.Size = UDim2.new(0, 32, 1, 0)
    holder.Parent = titleBar

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder -- both dots share the default TextButton name, so without this it silently sorted by Name/creation order instead of LayoutOrder, putting minimize (orange) past close (red)
    layout.Padding = UDim.new(0, 8)
    layout.Parent = holder

    local function dot(order, color, glyph)
        local button = Instance.new("TextButton")
        button.LayoutOrder = order
        button.Size = UDim2.fromOffset(12, 12)
        button.BackgroundColor3 = color
        button.AutoButtonColor = false
        button.Text = ""
        button.BorderSizePixel = 0
        button.Parent = holder
        round(button, 6)

        local symbol = Instance.new("TextLabel")
        symbol.BackgroundTransparency = 1
        symbol.Size = UDim2.fromScale(1, 1)
        symbol.Font = Enum.Font.GothamBold
        symbol.TextSize = 9
        symbol.TextColor3 = Color3.fromRGB(60, 20, 10)
        symbol.TextTransparency = 1
        symbol.Text = glyph
        symbol.Parent = button

        button.MouseEnter:Connect(function() tween(symbol, {TextTransparency = 0.3}, 0.1) end)
        button.MouseLeave:Connect(function() tween(symbol, {TextTransparency = 1}, 0.15) end)
        return button
    end

    -- click handlers are wired further down, once unload()/setMenuVisible() exist --
    -- same pattern the old close button already used
    trafficLights.close = dot(2, Color3.fromRGB(255, 95, 86), "x")
    trafficLights.minimize = dot(1, Color3.fromRGB(255, 149, 2), "-")
end

--// Sidebar -- SEAL TEAM 6-style nav: logo lockup, grouped categories, a row per feature
-- page, and a bottom-pinned Settings row. Mirrors the old tabs table/showTab contract
-- exactly so nothing below this block has to change.
local SIDEBAR_WIDTH = 170

local tabs = {}
local activeTab = nil
local TabBar = {
    section = nil,
    moduleBase = nil,
}
local showTab -- assigned once the pages exist, forward-declared so nav rows can close over it

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Position = UDim2.fromOffset(8, 8)
sidebar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, -16)
sidebar.BackgroundColor3 = THEME.Side
sidebar.BorderSizePixel = 0
sidebar.Parent = main
round(sidebar, 8)
do
    -- thin rim separates the sidebar from the textured background
    local edge = newStroke(sidebar, THEME.ShellLine, 1)
    edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
end

do
    local logoBlock = Instance.new("Frame")
    logoBlock.BackgroundTransparency = 1
    logoBlock.Position = UDim2.fromOffset(0, 14)
    logoBlock.Size = UDim2.new(1, 0, 0, 72)
    logoBlock.Parent = sidebar

    local logoIcon = Instance.new("ImageLabel")
    logoIcon.AnchorPoint = Vector2.new(0.5, 0)
    logoIcon.Position = UDim2.fromScale(0.5, 0)
    logoIcon.Size = UDim2.fromOffset(34, 34)
    logoIcon.BackgroundTransparency = 1
    logoIcon.ScaleType = Enum.ScaleType.Fit
    logoIcon.Parent = logoBlock
    Config.loadLogoInto(logoIcon, CFG.TITLE_ICON_ID)
    Config.logo = logoIcon

    local logoTitle = Instance.new("TextLabel")
    logoTitle.AnchorPoint = Vector2.new(0.5, 0)
    logoTitle.Position = UDim2.new(0.5, 0, 0, 38)
    logoTitle.Size = UDim2.new(1, -8, 0, 18)
    logoTitle.BackgroundTransparency = 1
    logoTitle.Font = Enum.Font.GothamBlack
    logoTitle.TextSize = 15
    logoTitle.TextColor3 = THEME.On
    logoTitle.Text = "PIZZASPLOIT"
    logoTitle.Parent = logoBlock

    local logoSub = Instance.new("TextLabel")
    logoSub.AnchorPoint = Vector2.new(0.5, 0)
    logoSub.Position = UDim2.new(0.5, 0, 0, 56)
    logoSub.Size = UDim2.new(1, -8, 0, 14)
    logoSub.BackgroundTransparency = 1
    logoSub.Font = Enum.Font.GothamMedium
    logoSub.TextSize = 11
    logoSub.TextColor3 = THEME.Dim
    logoSub.Text = "by bununxd"
    logoSub.Parent = logoBlock

    local divider = Instance.new("Frame")
    divider.BackgroundColor3 = THEME.Line
    divider.BorderSizePixel = 0
    divider.Position = UDim2.fromOffset(12, 90)
    divider.Size = UDim2.new(1, -24, 0, 1)
    divider.Parent = sidebar
end

local navScroll = Instance.new("ScrollingFrame")
navScroll.Name = "Nav"
navScroll.Position = UDim2.fromOffset(0, 98)
navScroll.Size = UDim2.new(1, 0, 1, -138)
navScroll.BackgroundTransparency = 1
navScroll.BorderSizePixel = 0
navScroll.ScrollBarThickness = 0
navScroll.CanvasSize = UDim2.new()
navScroll.Parent = sidebar

local navLayout = Instance.new("UIListLayout")
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Padding = UDim.new(0, 2)
navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
navLayout.Parent = navScroll

navLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    navScroll.CanvasSize = UDim2.fromOffset(0, navLayout.AbsoluteContentSize.Y + 8)
end)

local navOrder = 0

-- small-caps group label ("COMBAT", "VISUALS", ...); Roblox has no letter-spacing
-- property, so spaces are interleaved between characters to fake the tracked-out look
local function createNavCategory(text)
    navOrder += 1
    local label = Instance.new("TextLabel")
    label.LayoutOrder = navOrder
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(14, 0)
    label.Size = UDim2.new(1, -24, 0, 24)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 10
    label.TextColor3 = THEME.Dim
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = text:upper():gsub("%f[%a]", ""):gsub(".", "%0 "):sub(1, -2)
    label.Parent = navScroll

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.Parent = label
end

-- one sidebar row per feature page: icon-less label, a full-width grey highlight frame
-- and a thin right-edge accent bar that both fade in on selection. Registers into the
-- same tabs[name] shape the old pill tabs used, so showTab below needs no changes.
local function createNavRow(name, text, page, host)
    navOrder += 1
    local row = Instance.new("Frame")
    row.LayoutOrder = navOrder
    row.BackgroundTransparency = 1
    row.Position = UDim2.fromOffset(8, 0)
    row.Size = UDim2.new(1, -16, 0, 34)
    row.Parent = host or navScroll

    local highlight = Instance.new("Frame")
    highlight.BackgroundColor3 = THEME.RowActive
    highlight.BackgroundTransparency = 1
    highlight.BorderSizePixel = 0
    highlight.Size = UDim2.fromScale(1, 1)
    highlight.Parent = row
    round(highlight, 6)

    local accent = Instance.new("Frame")
    accent.AnchorPoint = Vector2.new(1, 0.5)
    accent.Position = UDim2.new(1, -4, 0.5, 0)
    accent.Size = UDim2.fromOffset(3, 16)
    accent.BackgroundColor3 = THEME.On
    accent.BackgroundTransparency = 1
    accent.BorderSizePixel = 0
    accent.Parent = row
    round(accent, 2)

    local iconImage = Instance.new("ImageLabel")
    iconImage.BackgroundTransparency = 1
    iconImage.AnchorPoint = Vector2.new(0, 0.5)
    iconImage.Position = UDim2.new(0, 12, 0.5, 0)
    iconImage.Size = UDim2.fromOffset(16, 16)
    iconImage.Image = Config.navIcons[name]
    iconImage.ImageColor3 = THEME.Dim
    iconImage.ZIndex = 2
    iconImage.Parent = row
    local function paintIcon(color)
        tween(iconImage, {ImageColor3 = color}, 0.15)
    end

    local button = Instance.new("TextButton")
    button.BackgroundTransparency = 1
    button.Position = UDim2.fromOffset(38, 0)
    button.Size = UDim2.new(1, -48, 1, 0)
    button.AutoButtonColor = false
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 12
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.TextColor3 = THEME.Dim
    button.Text = text
    button.ZIndex = 2
    button.Parent = row

    button.MouseEnter:Connect(function()
        if activeTab ~= name then
            tween(button, {TextColor3 = THEME.Text}, 0.1)
            paintIcon(THEME.Text)
        end
    end)
    button.MouseLeave:Connect(function()
        if activeTab ~= name then
            tween(button, {TextColor3 = THEME.Dim}, 0.15)
            paintIcon(THEME.Dim)
        end
    end)
    button.MouseButton1Click:Connect(function() showTab(name) end)

    tabs[name] = {button = button, pill = highlight, page = page, stroke = accent, icon = paintIcon}
end

local function createPage()
    local page = Instance.new("ScrollingFrame")
    page.Position = UDim2.fromOffset(SIDEBAR_WIDTH + 20, 36)
    page.Size = UDim2.new(1, -(SIDEBAR_WIDTH + 28), 1, -46)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = THEME.Accent
    page.ScrollBarImageTransparency = 0.5
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = main

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    -- card outlines are drawn outside the card and the scrolling frame clips them without this inset.
    -- PaddingBottom was 2px, so the last card sat flush against the window's bottom edge/corner
    -- with nowhere to scroll to -- bumped up along with the canvas buffer below so it has room to breathe.
    local inset = Instance.new("UIPadding")
    inset.PaddingLeft = UDim.new(0, 2)
    inset.PaddingTop = UDim.new(0, 2)
    inset.PaddingRight = UDim.new(0, 6)
    inset.PaddingBottom = UDim.new(0, 16)
    inset.Parent = page

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 24)
    end)
    return page
end

Config.homePage = createPage()
local aimbotPage = createPage()
local espPage = createPage()
local visualPage = createPage()
local spectatePage = createPage()
local movementPage = createPage()
local settingsPage = createPage()
local miscPage = createPage()
local ragePage = createPage()
Config.previewPage = createPage()

showTab = function(name)
    activeTab = name
    for tabName, tab in pairs(tabs) do
        local on = tabName == name
        tab.page.Visible = on
        tween(tab.pill, {BackgroundTransparency = on and 0 or 1}, 0.18)
        tween(tab.stroke, {BackgroundTransparency = on and 0 or 1}, 0.18)
        tween(tab.button, {TextColor3 = on and THEME.On or THEME.Dim}, 0.18)
        if tab.icon then tab.icon(on and THEME.On or THEME.Dim) end
    end
end

createNavRow("home", "Home", Config.homePage)

createNavCategory("Targeting")
createNavRow("aimbot", "Aimbot", aimbotPage)
createNavRow("rage", "Rage", ragePage)

createNavCategory("Visuals")
createNavRow("esp", "ESP", espPage)
createNavRow("visual", "Style", visualPage)
createNavRow("preview", "Preview", Config.previewPage)

createNavCategory("Character")
createNavRow("movement", "Movement", movementPage)

createNavCategory("Lobby")
createNavRow("spectate", "Players", spectatePage)
createNavRow("misc", "Extras", miscPage)

do
    local bottomRow = Instance.new("Frame")
    bottomRow.Name = "SettingsRow"
    bottomRow.AnchorPoint = Vector2.new(0, 1)
    bottomRow.Position = UDim2.new(0, 0, 1, 0)
    bottomRow.Size = UDim2.new(1, 0, 0, 40)
    bottomRow.BackgroundTransparency = 1
    bottomRow.Parent = sidebar

    local divider = Instance.new("Frame")
    divider.BackgroundColor3 = THEME.Line
    divider.BorderSizePixel = 0
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Parent = bottomRow

    createNavRow("settings", "Settings", settingsPage, bottomRow)
end

--// Smooth scrolling
local function enableSmoothScroll(page)
    page.ScrollingEnabled = false
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not page.Visible then return end
        local mouse = UserInputService:GetMouseLocation()
        local pos, size = page.AbsolutePosition, page.AbsoluteSize
        if mouse.X < pos.X or mouse.X > pos.X + size.X
            or mouse.Y < pos.Y or mouse.Y > pos.Y + size.Y then return end
        local maxY = maxn(page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y, 0)
        local target = clamp(page.CanvasPosition.Y - input.Position.Z * 60, 0, maxY)
        tween(page, {CanvasPosition = Vector2.new(0, target)}, 0.18)
    end))
end

for _, page in ipairs({Config.homePage, aimbotPage, ragePage, Config.previewPage, espPage, visualPage, spectatePage, movementPage, settingsPage, miscPage}) do
    enableSmoothScroll(page)
end

--// Row builders
local currentPage = aimbotPage

-- declared before any hotkey builder so every closure captures the same local
local pendingBind = nil

local function createRow(text, height)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -6, 0, height or 28)
    frame.BackgroundColor3 = WHITE
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Parent = TabBar.section or currentPage
    round(frame, 5)

    frame.MouseEnter:Connect(function() tween(frame, {BackgroundTransparency = 0.95}, 0.12) end)
    frame.MouseLeave:Connect(function() tween(frame, {BackgroundTransparency = 1}, 0.15) end)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(2, 0)
    label.Size = UDim2.new(1, -140, 1, 0)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = THEME.Text
    label.Text = text
    label.Parent = frame
    return frame, label
end

-- cards alternate between two columns; the player list page stays full width
local function createSection(text)
    local parent = currentPage
    if currentPage ~= spectatePage then
        Config.columns = Config.columns or {}
        local columns = Config.columns[currentPage]
        if not columns then
            local holder = Instance.new("Frame")
            holder.BackgroundTransparency = 1
            holder.Size = UDim2.new(1, -6, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.Parent = currentPage
            local row = Instance.new("UIListLayout")
            row.FillDirection = Enum.FillDirection.Horizontal
            row.Padding = UDim.new(0, 8)
            row.SortOrder = Enum.SortOrder.LayoutOrder
            row.Parent = holder

            columns = {next = 1}
            for i = 1, 2 do
                local column = Instance.new("Frame")
                column.LayoutOrder = i
                column.BackgroundTransparency = 1
                column.Size = UDim2.new(0.5, -4, 0, 0)
                column.AutomaticSize = Enum.AutomaticSize.Y
                column.Parent = holder
                local stack = Instance.new("UIListLayout")
                stack.Padding = UDim.new(0, 8)
                stack.SortOrder = Enum.SortOrder.LayoutOrder
                stack.Parent = column
                columns[i] = column
            end
            Config.columns[currentPage] = columns
        end
        parent = columns[columns.next]
        columns.next = 3 - columns.next
    end

    local container = Instance.new("Frame")
    container.Name = "Section"
    container.BackgroundColor3 = THEME.Row
    container.BackgroundTransparency = THEME.PanelT
    container.BorderSizePixel = 0
    container.Size = UDim2.new(1, parent == currentPage and -6 or -2, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.Parent = parent
    round(container, 8)
    local cardStroke = newStroke(container, THEME.CardLine, 1)
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 4)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = container

    local outerLayout = Instance.new("UIListLayout")
    outerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    outerLayout.Parent = container

    local header = Instance.new("TextButton")
    header.Size = UDim2.new(1, 0, 0, 30)
    header.BackgroundTransparency = 1
    header.AutoButtonColor = false
    header.Text = ""
    header.LayoutOrder = 1
    header.Parent = container

    local label = Instance.new("TextLabel")
    local icons = {
        [aimbotPage] = "aimbot", [ragePage] = "rage", [Config.previewPage] = "preview", [espPage] = "esp", [visualPage] = "visual", [spectatePage] = "spectate",
        [movementPage] = "movement", [miscPage] = "misc", [settingsPage] = "settings",
    }
    local icon = Instance.new("ImageLabel")
    icon.BackgroundTransparency = 1
    icon.Position = UDim2.new(0, 0, 0.5, -8)
    icon.Size = UDim2.fromOffset(14, 14)
    icon.Image = Config.navIcons[icons[currentPage]]
    icon.ImageColor3 = THEME.Text
    icon.Parent = header

    local chevron = Instance.new("ImageLabel")
    chevron.BackgroundTransparency = 1
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    chevron.Position = UDim2.new(1, -14, 0.5, -1)
    chevron.Size = UDim2.fromOffset(14, 14)
    chevron.Image = "rbxassetid://10709790948"
    chevron.ImageColor3 = THEME.Dim
    chevron.Rotation = 180
    chevron.Parent = header

    label.Position = UDim2.fromOffset(22, 0)
    label.Size = UDim2.new(1, -48, 1, -2)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Text = text
    label.TextColor3 = THEME.On
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = header

    local line = Instance.new("Frame")
    line.Position = UDim2.new(0, 0, 1, -1)
    line.Size = UDim2.new(1, -6, 0, 1)
    line.BackgroundColor3 = THEME.Line
    line.BorderSizePixel = 0
    line.Parent = header

    local body = Instance.new("Frame")
    body.Name = "Body"
    body.BackgroundTransparency = 1
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.ClipsDescendants = true
    body.LayoutOrder = 2
    body.Parent = container

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.Padding = UDim.new(0, 6) -- was 4px, cards felt cramped
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Parent = body

    local bodyPad = Instance.new("UIPadding")
    bodyPad.PaddingLeft = UDim.new(0, 2) -- room for the card outlines, body clips them otherwise
    bodyPad.PaddingTop = UDim.new(0, 6)
    bodyPad.PaddingBottom = UDim.new(0, 2)
    bodyPad.Parent = body

    local collapsed = false
    header.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        body.Visible = not collapsed
        tween(label, {TextColor3 = collapsed and THEME.Dim or THEME.On}, 0.15)
        tween(chevron, {Rotation = collapsed and 0 or 180}, 0.15)
    end)

    TabBar.moduleBase = nil
    TabBar.section = body
    return body
end

local function createRowButton(parent, text, width)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(width, 22)
    button.Position = UDim2.new(1, -(width + 6), 0.5, -11)
    button.BackgroundColor3 = THEME.Button
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 10
    button.TextColor3 = THEME.Text
    button.Text = text
    button.Parent = parent
    round(button, 11)
    local outline = newStroke(button, THEME.ButtonLine, 1)
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return button
end

local function addHover(button, baseColor, hoverColor)
    button.AutoButtonColor = false
    button.MouseEnter:Connect(function()
        local target = hoverColor and hoverColor() or baseColor():Lerp(WHITE, 0.12)
        tween(button, {BackgroundColor3 = target}, 0.12)
    end)
    button.MouseLeave:Connect(function()
        tween(button, {BackgroundColor3 = baseColor()}, 0.15)
    end)
end

-- small keybind pill attached to a row; clicking it starts a rebind capture
local function attachHotkeyPill(frame, field)
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(44, 18)
    pill.Position = UDim2.new(1, -76, 0.5, -9)
    pill.ZIndex = 2
    pill.BackgroundColor3 = THEME.Button
    pill.Font = Enum.Font.GothamMedium
    pill.TextSize = 10
    pill.TextColor3 = THEME.Dim
    pill.Text = shortKeyName(state[field])
    pill.AutoButtonColor = false
    pill.Parent = frame
    round(pill, 9)
    local outline = newStroke(pill, THEME.ButtonLine, 1)
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    pill.MouseButton1Click:Connect(function()
        pendingBind = {field = field, button = pill, format = shortKeyName}
        pill.Text = "..."
        tween(pill, {BackgroundColor3 = THEME.ButtonActive}, 0.15)
    end)
    Config.refresh[field] = function() pill.Text = shortKeyName(state[field]) end
    return pill
end

local function lockKeyDisplay(key)
    if key == Enum.KeyCode.Unknown then return "NONE" end
    if key == Enum.UserInputType.MouseButton1 then return "mouse1" end
    if key == Enum.UserInputType.MouseButton2 then return "mouse2" end
    if key == Enum.UserInputType.MouseButton3 then return "mouse3" end
    return key.Name:lower()
end

local function createHotkeyRow(text, field)
    local button = createRowButton(createRow(text), lockKeyDisplay(state[field]), 90)
    addHover(button, function()
        return (pendingBind and pendingBind.field == field) and THEME.ButtonActive or THEME.Button
    end)
    button.MouseButton1Click:Connect(function()
        pendingBind = {field = field, button = button, format = lockKeyDisplay}
        button.Text = "..."
        tween(button, {BackgroundColor3 = THEME.ButtonActive}, 0.15)
    end)
    Config.refresh[field] = function() button.Text = lockKeyDisplay(state[field]) end
    return button
end

local function createToggle(text, key, callback, host, inset)
    inset = inset or 24
    local frame, label
    if host then
        frame = host
        label = host:FindFirstChildWhichIsA("TextLabel")
    else
        frame, label = createRow(text)
    end
    if label then
        label.Position = UDim2.fromOffset(2, 0)
        label.Size = UDim2.new(1, -(inset + 8), 1, 0)
    end

    local box = Instance.new("TextButton")
    box.Size = UDim2.fromOffset(16, 16)
    box.Position = UDim2.new(1, -inset, 0.5, -8)
    box.Text = ""
    box.AutoButtonColor = false
    box.BackgroundColor3 = THEME.Off
    box.Parent = frame
    round(box, 4)
    local outline = newStroke(box, THEME.ButtonLine, 1)
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local marks = {
        Config.drawLine(box, 4, 8, 7, 11, THEME.Ink),
        Config.drawLine(box, 7, 11, 12, 5, THEME.Ink),
    }

    local hit = Instance.new("TextButton")
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.Position = UDim2.fromOffset(0, 0)
    hit.Size = UDim2.new(1, -(inset + 4), 1, 0)
    hit.Parent = frame

    local function draw()
        local on = state[key] and true or false
        tween(box, {BackgroundColor3 = on and THEME.Accent or THEME.Off}, 0.15)
        tween(outline, {Color = on and THEME.Accent or THEME.ButtonLine}, 0.15)
        for _, mark in ipairs(marks) do tween(mark, {BackgroundTransparency = on and 0 or 1}, 0.12) end
    end

    local function set(value)
        if state[key] == value then draw(); return end
        state[key] = value
        draw()
        if callback then
            local ok, err = pcall(callback, value)
            if not ok then warn("[HUD] toggle callback error:", err) end
            draw()
        end
        scheduleSave()
    end

    box.MouseButton1Click:Connect(function() set(not state[key]) end)
    hit.MouseButton1Click:Connect(function() set(not state[key]) end)

    box.BackgroundColor3 = state[key] and THEME.Accent or THEME.Off
    outline.Color = state[key] and THEME.Accent or THEME.ButtonLine
    for _, mark in ipairs(marks) do mark.BackgroundTransparency = state[key] and 0 or 1 end
    Config.toggles[key] = set
    Config.refresh[key] = draw
    return set
end

-- row with a checkbox plus a keybind pill on the right (used for the "Enabled" rows)
local function createToggleWithHotkey(text, key, hotkeyField, callback)
    local frame = createRow(text)
    local set = createToggle(text, key, callback, frame)
    attachHotkeyPill(frame, hotkeyField)
    return set
end

--// Module header
local Module = {}

function Module.finish()
    if TabBar.moduleBase then
        TabBar.section = TabBar.moduleBase
        TabBar.moduleBase = nil
    end
end

function Module.begin(text, key, callback)
    local base = TabBar.moduleBase or TabBar.section or currentPage
    TabBar.moduleBase = base

    local container = Instance.new("Frame")
    container.Name = "Module"
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(1, -6, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.Parent = base

    local containerLayout = Instance.new("UIListLayout")
    containerLayout.Padding = UDim.new(0, 7) -- was 4px, modules were touching edge-to-edge
    containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    containerLayout.Parent = container

    local header = Instance.new("Frame")
    header.LayoutOrder = 1
    header.Size = UDim2.new(1, 0, 0, 28)
    header.BackgroundTransparency = 1
    header.Parent = container

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(28, 0)
    label.Size = UDim2.new(1, -110, 1, 0)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = THEME.Text
    label.Text = text
    label.Parent = header

    local set = createToggle(text, key, callback, header)
    label.Size = UDim2.new(1, -56, 1, 0)

    local body = Instance.new("Frame")
    body.Name = "Settings"
    body.LayoutOrder = 2
    body.Size = UDim2.new(1, 6, 0, 0) -- keeps nested checkboxes in the same column as the headers
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Visible = false
    body.Parent = container

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.Padding = UDim.new(0, 6) -- was 4px, nested settings looked glued together
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Parent = body

    local bodyPad = Instance.new("UIPadding")
    bodyPad.PaddingLeft = UDim.new(0, 10)
    bodyPad.PaddingTop = UDim.new(0, 2)
    bodyPad.PaddingBottom = UDim.new(0, 4)
    bodyPad.Parent = body

    local expand = Instance.new("TextButton")
    expand.Name = "Expand"
    -- the whole header opens the foldout; only the checkbox on the right toggles the feature
    expand.Size = UDim2.new(1, -32, 1, 0)
    expand.BackgroundTransparency = 1
    expand.AutoButtonColor = false
    expand.Text = ""
    expand.ZIndex = 2
    expand.Parent = header

    -- Lucide chevron-down
    local chevron = Instance.new("ImageLabel")
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    chevron.Position = UDim2.new(1, -10, 0.5, 0)
    chevron.Rotation = -90
    chevron.Size = UDim2.fromOffset(14, 14)
    chevron.BackgroundTransparency = 1
    chevron.Image = "rbxassetid://10709790948"
    chevron.ImageColor3 = THEME.Dim
    chevron.ZIndex = 2
    chevron.Parent = expand

    local open, hovering = false, false
    local function tint()
        tween(chevron, {ImageColor3 = (open or hovering) and WHITE or THEME.Dim, Rotation = open and 0 or -90}, 0.18)
        tween(label, {TextColor3 = (open or hovering) and WHITE or THEME.Text}, 0.15)
    end
    expand.MouseEnter:Connect(function() hovering = true; tint() end)
    expand.MouseLeave:Connect(function() hovering = false; tint() end)
    expand.MouseButton1Click:Connect(function()
        open = not open
        body.Visible = open
        tint()
    end)

    TabBar.section = body
    return set
end

-- a toggle with no settings: a plain row, level with the module rows
function Module.solo(text, key, callback)
    Module.finish()
    return createToggle(text, key, callback)
end

--// Fly module
local setFlyEnabled = nil
local fly = (function()
    local CFG = {
        verticalFactor = 0.55,
        accelTau = 0.13,
        decelTau = 0.20,
        jitterAmp = 0.01,
        jitterHz = 7.5,
        spawnGrace = 0.35,
    }

    local held = { w = false, a = false, s = false, d = false, up = false, down = false }
    local wanted = false
    local rig = nil
    local spawnC, removeC = nil, nil
    local gen = 0

    local function randn() return (math.random() + math.random() - 1) * 0.5 end

    -- Swim mode keeps the humanoid in the Swimming state, Velocity mode keeps it in Freefall
    local function holdState(hum)
        local want = state.FlyMode == "Swim" and Enum.HumanoidStateType.Swimming
            or Enum.HumanoidStateType.Freefall
        if hum:GetState() ~= want then
            pcall(function() hum:ChangeState(want) end)
        end
    end

    local function teardownRig()
        local r = rig
        rig = nil
        if not r then return end
        if r.step then r.step:Disconnect() end
        if r.died then r.died:Disconnect() end
        local hum = r.hum
        if hum and hum.Parent and hum.Health > 0 then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end

    local function build()
        teardownRig()

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return false end

        local r = { root = root, hum = hum, curVel = root.AssemblyLinearVelocity, jitterV = Vector3.zero, jitterT = 0 }
        rig = r

        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true) end)
        holdState(hum)

        held.w = UserInputService:IsKeyDown(Enum.KeyCode.W)
        held.a = UserInputService:IsKeyDown(Enum.KeyCode.A)
        held.s = UserInputService:IsKeyDown(Enum.KeyCode.S)
        held.d = UserInputService:IsKeyDown(Enum.KeyCode.D)
        held.up = UserInputService:IsKeyDown(Enum.KeyCode.Space)
        held.down = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

        r.died = hum.Died:Connect(function()
            if rig == r then teardownRig() end
        end)

        r.step = RunService.Stepped:Connect(function(_, dt)
            if rig ~= r then return end
            if not hum.Parent or hum.Health <= 0 or not root.Parent then
                teardownRig()
                return
            end
            local cam = workspace.CurrentCamera
            if not cam then return end
            dt = minn(dt, 0.1)

            local speed = maxn(state.FlySpeed, 1)

            if state.FlyMode == "Swim" then
                holdState(hum)
            else
                local st = hum:GetState()
                if st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.Climbing then
                    holdState(hum)
                end
            end

            local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
            local move = Vector3.zero
            if held.w then move += look end
            if held.s then move -= look end
            if held.d then move += right end
            if held.a then move -= right end
            if held.up then move += Vector3.yAxis * CFG.verticalFactor end
            if held.down then move -= Vector3.yAxis * CFG.verticalFactor end

            local target = move.Magnitude > 1e-4 and move.Unit * speed or Vector3.zero
            local tau = target.Magnitude > r.curVel.Magnitude and CFG.accelTau or CFG.decelTau
            r.curVel = r.curVel:Lerp(target, 1 - exp(-dt / tau))

            r.jitterT += dt
            if r.jitterT >= 1 / CFG.jitterHz then
                r.jitterT = 0
                r.jitterV = Vector3.new(randn(), randn(), randn()) * speed * CFG.jitterAmp
            end

            local v = r.curVel + r.jitterV
            if v.Magnitude > speed then v = v.Unit * speed end

            root.AssemblyLinearVelocity = v + Vector3.new(0, workspace.Gravity * dt, 0)
            root.AssemblyAngularVelocity = Vector3.zero
        end)

        return true
    end

    local function stop()
        wanted = false
        gen += 1
        if spawnC then spawnC:Disconnect(); spawnC = nil end
        if removeC then removeC:Disconnect(); removeC = nil end
        teardownRig()
        for k in pairs(held) do held[k] = false end
        state.Fly = false
    end

    local function start()
        stop()
        wanted = true
        state.Fly = true

        if not build() then
            stop()
            return false
        end

        removeC = LocalPlayer.CharacterRemoving:Connect(teardownRig)

        spawnC = LocalPlayer.CharacterAdded:Connect(function(newChar)
            gen += 1
            local myGen = gen
            teardownRig()
            pcall(function()
                newChar:WaitForChild("Humanoid", 5)
                newChar:WaitForChild("HumanoidRootPart", 5)
            end)
            task.wait(CFG.spawnGrace)
            if not wanted or myGen ~= gen then return end
            if not build() then
                if setFlyEnabled then setFlyEnabled(false) else stop() end
            end
        end)

        return true
    end

    local function keyToSlot(kc)
        if kc == Enum.KeyCode.W then return "w" end
        if kc == Enum.KeyCode.A then return "a" end
        if kc == Enum.KeyCode.S then return "s" end
        if kc == Enum.KeyCode.D then return "d" end
        if kc == Enum.KeyCode.Space then return "up" end
        if kc == Enum.KeyCode.LeftControl or kc == Enum.KeyCode.RightControl then return "down" end
        return nil
    end

    trackConnection(UserInputService.InputBegan:Connect(function(input)
        if not rig then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if UserInputService:GetFocusedTextBox() then return end
        local k = keyToSlot(input.KeyCode)
        if k then held[k] = true end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local k = keyToSlot(input.KeyCode)
        if k then held[k] = false end
    end))

    trackConnection(UserInputService.WindowFocusReleased:Connect(function()
        for k in pairs(held) do held[k] = false end
    end))

    return { start = start, stop = stop, isRunning = function() return rig ~= nil end }
end)()

--// Sprint module (speed walk)
-- Drives horizontal velocity from the humanoid's MoveDirection every Heartbeat, so it works
-- with keyboard, thumbstick and touch input, and keeps the vertical velocity untouched.
Config.sprint = (function()
    local conn = nil

    local function stop()
        if conn then conn:Disconnect(); conn = nil end
        state.Sprint = false
    end

    local function start()
        if conn then conn:Disconnect(); conn = nil end
        state.Sprint = true
        conn = RunService.Heartbeat:Connect(function()
            if state.Fly then return end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 or hum.Sit then return end

            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Physics
                or st == Enum.HumanoidStateType.Climbing
                or st == Enum.HumanoidStateType.Dead then
                return
            end

            local dir = hum.MoveDirection
            if dir.Magnitude < 0.01 then return end

            local speed = maxn(state.SprintSpeed, 1)
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(dir.X * speed, v.Y, dir.Z * speed)
        end)
    end

    return { start = start, stop = stop, isRunning = function() return conn ~= nil end }
end)()

--// Noclip module
local noclip = (function()
    -- the Humanoid state machine and collision groups stay untouched: both also hold the floor up
    local WALL_REACH = 2.5 -- studs ahead at which the wall crossing takes over

    local flipped = setmetatable({}, {__mode = "k"})
    local stepConn, beatConn = nil, nil
    local heldRoot = nil -- the root we anchored for a wall crossing
    local states = {Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll}

    local function setTripping(enabled)
        local char = LocalPlayer.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        for _, value in ipairs(states) do humanoid:SetStateEnabled(value, enabled) end
    end

    local function release()
        local root = heldRoot
        heldRoot = nil
        if not root or not root.Parent then return end
        root.Anchored = false
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    local function isWall(part)
        local model = part:FindFirstAncestorOfClass("Model")
        return not (model and model:FindFirstChildOfClass("Humanoid"))
    end

    local function step()
        local char = LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                flipped[part] = true
                part.CanCollide = false
            end
        end
    end

    -- normal physics everywhere else; only a wall crossing is moved by hand, anchored so that
    -- nothing can push, tilt or drop the character while it is inside
    local function drive(dt)
        local char = LocalPlayer.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit or state.Fly
            or (root.Anchored and heldRoot ~= root) then
            release()
            return
        end
        setTripping(false)

        local move = humanoid.MoveDirection * Vector3.new(1, 0, 1)
        local position = root.Position

        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = {char}
        rayParams.RespectCanCollide = true

        local blocked = false
        if move.Magnitude > 0.1 then
            for _, height in ipairs({0, -0.5}) do
                local hit = workspace:Raycast(position + Vector3.new(0, height, 0), move.Unit * WALL_REACH, rayParams)
                if hit and math.abs(hit.Normal.Y) < 0.5 and isWall(hit.Instance) then
                    blocked = true
                    break
                end
            end
        end

        if not blocked then
            local overlap = OverlapParams.new()
            overlap.FilterType = Enum.RaycastFilterType.Exclude
            overlap.FilterDescendantsInstances = {char}
            overlap.RespectCanCollide = true
            for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(position), Vector3.new(2, 2, 2), overlap)) do
                if isWall(part) then
                    blocked = true
                    break
                end
            end
        end

        if not blocked then
            release()
            return
        end

        heldRoot = root
        root.Anchored = true
        local speed = state.Sprint and state.SprintSpeed or humanoid.WalkSpeed
        position += move * speed * math.min(dt, 1 / 15)
        local look = (move.Magnitude > 0.1 and move or root.CFrame.LookVector) * Vector3.new(1, 0, 1)
        if look.Magnitude < 0.1 then look = Vector3.new(0, 0, -1) end
        root.CFrame = CFrame.lookAt(position, position + look.Unit)
    end

    local function disconnect()
        if stepConn then stepConn:Disconnect(); stepConn = nil end
        if beatConn then beatConn:Disconnect(); beatConn = nil end
        release()
        setTripping(true)
    end

    local function stop()
        disconnect()
        for part in pairs(flipped) do
            if part.Parent then pcall(function() part.CanCollide = true end) end
        end
        table.clear(flipped)
        state.Noclip = false
    end

    local function start()
        disconnect()
        state.Noclip = true
        stepConn = RunService.Stepped:Connect(step)
        beatConn = RunService.Heartbeat:Connect(drive)
    end

    return { start = start, stop = stop, isRunning = function() return stepConn ~= nil end }
end)()

--// Anti-fling
local antiFling = (function()
    local flipped = setmetatable({}, {__mode = "k"})
    local cache, rebuildAt = {}, 0
    local history = {}
    local stepC, hbC
    local running = false

    local function rebuild()
        cache = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                for _, d in ipairs(p.Character:GetDescendants()) do
                    if d:IsA("BasePart") then cache[#cache + 1] = d end
                end
            end
        end
    end

    local function onStepped()
        local now = os.clock()
        if now >= rebuildAt then rebuildAt = now + 0.5; rebuild() end
        for i = 1, #cache do
            local part = cache[i]
            if part.Parent and part.CanCollide then
                flipped[part] = true
                part.CanCollide = false
            end
        end
    end

    local function onHeartbeat()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 or hum.Sit then
            table.clear(history)
            return
        end

        -- our own speed / jump features move the character faster than the check allows, so stand down while they are on
        if state.Fly or state.Sprint or state.Bhop or state.JumpBoost or state.LowGravity then
            table.clear(history)
            return
        end

        local now = os.clock()
        local v, av = root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
        local expected = hum.WalkSpeed
        local horiz = Vector3.new(v.X, 0, v.Z).Magnitude
        local bad = av.Magnitude > 60 or horiz > expected * 2 + 80 or v.Y > 200

        if bad then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            local safe = history[1]
            if safe and (root.Position - safe.cf.Position).Magnitude > 8 then
                root.CFrame = safe.cf
            end
        else
            history[#history + 1] = {t = now, cf = root.CFrame}
            while history[1] and now - history[1].t > 0.4 do table.remove(history, 1) end
        end
    end

    local function stop()
        running = false
        if stepC then stepC:Disconnect(); stepC = nil end
        if hbC then hbC:Disconnect(); hbC = nil end
        for part in pairs(flipped) do
            if part.Parent then pcall(function() part.CanCollide = true end) end
        end
        table.clear(flipped)
        table.clear(history)
        cache = {}
    end

    local function start()
        stop()
        running = true
        rebuildAt = 0
        stepC = RunService.Stepped:Connect(onStepped)
        hbC = RunService.Heartbeat:Connect(onHeartbeat)
    end

    return { start = start, stop = stop }
end)()

--// Player fling
local Fling = (function()
    local FLUNG_SPEED = 250
    local FLUNG_DIST = 50
    local GAP = 0.12

    local current = nil
    local busy = false
    local aborted = false
    local buttons = {}
    local extra = {}

    local function refresh()
        for player, button in pairs(buttons) do
            if button.Parent then
                button.Text = (player == current) and "STOP" or "FLING"
            end
        end
        for player, button in pairs(extra) do
            if button.Parent then
                button.Text = (player == current) and "STOP" or "FLING"
            end
        end
    end

    local function stop(abort)
        if abort then aborted = true end
        current = nil
        refresh()
    end

    local function isFlung(troot, ref)
        return troot.AssemblyLinearVelocity.Magnitude > FLUNG_SPEED
            or (troot.Position - ref).Magnitude > FLUNG_DIST
            or troot.Position.Y < workspace.FallenPartsDestroyHeight
    end

    local function toggle(target)
        if not target or target == LocalPlayer or target.Parent ~= Players then return end
        if current == target then stop() return end
        if busy then return end

        local lchar = LocalPlayer.Character
        local lhum = lchar and lchar:FindFirstChildOfClass("Humanoid")
        local lroot = lchar and lchar:FindFirstChild("HumanoidRootPart")
        if not lhum or not lroot or lhum.Health <= 0 then return end

        busy = true
        aborted = false
        current = target
        refresh()

        task.spawn(function()
            local wasAntiFling = state.AntiFling
            if wasAntiFling then antiFling.stop() end
            local wasFly = state.Fly
            if wasFly and setFlyEnabled then setFlyEnabled(false) end
            local wasNoclip = state.Noclip
            if wasNoclip then noclip.stop() end

            local savedCFrame = lroot.CFrame
            local savedVel = lroot.AssemblyLinearVelocity
            local savedAngVel = lroot.AssemblyAngularVelocity

            local function alive()
                return current == target and target.Parent == Players
                    and lroot.Parent ~= nil and lhum.Health > 0
            end

            local function targetRoot()
                local c = target.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local r = c and c:FindFirstChild("HumanoidRootPart")
                if h and h.Health <= 0 then return nil, true end
                return r, false
            end

            pcall(function() lhum:ChangeState(Enum.HumanoidStateType.Physics) end)

            local ok, err = pcall(function()
                local done = false
                while not done and alive() do
                    local troot, dead = targetRoot()
                    if dead then break end
                    if not troot then
                        task.wait(0.1)
                    else
                        local ref = troot.Position
                        local t0 = os.clock()

                        while alive() and os.clock() - t0 < CFG.FlingDuration do
                            troot = targetRoot()
                            if not troot then break end
                            lroot.CFrame = troot.CFrame * CFrame.new(0, 0.5, 0)
                            lroot.AssemblyLinearVelocity = Vector3.new(CFG.SpinPower * 20, CFG.FlingPower * 0.45, CFG.SpinPower * 20)
                            lroot.AssemblyAngularVelocity = Vector3.new(CFG.SpinPower, CFG.SpinPower, CFG.SpinPower)
                            RunService.Heartbeat:Wait()
                            if troot.Parent and isFlung(troot, ref) then done = true; break end
                        end

                        if not done and troot and alive() then
                            lroot.AssemblyLinearVelocity = Vector3.zero
                            lroot.AssemblyAngularVelocity = Vector3.zero
                            local g0 = os.clock()
                            while alive() and os.clock() - g0 < GAP do
                                RunService.Heartbeat:Wait()
                                if troot.Parent and isFlung(troot, ref) then done = true; break end
                            end
                        end
                    end
                end
            end)
            if not ok then warn("[HUD] fling error:", err) end

            current = nil
            refresh()

            if lroot.Parent then
                lroot.AssemblyLinearVelocity = Vector3.zero
                lroot.AssemblyAngularVelocity = Vector3.zero
                lroot.CFrame = savedCFrame
                task.wait(0.05)
                if lroot.Parent then
                    lroot.AssemblyLinearVelocity = savedVel
                    lroot.AssemblyAngularVelocity = savedAngVel
                    pcall(function() lhum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end
            end

            if not aborted then
                if wasNoclip then noclip.start() end
                if wasFly and setFlyEnabled then setFlyEnabled(true) end
                if wasAntiFling then antiFling.start() end
            end
            busy = false
        end)
    end

    return { toggle = toggle, stop = stop, buttons = buttons, extra = extra, refresh = refresh }
end)()

local function createCycle(text, key, options, onChange)
    local frame, label = createRow(text, 30)
    frame.ClipsDescendants = true
    label.Size = UDim2.new(1, -150, 0, 30)

    local field = Instance.new("TextButton")
    field.Size = UDim2.fromOffset(124, 22)
    field.Position = UDim2.new(1, -130, 0, 4)
    field.BackgroundColor3 = THEME.Button
    field.Text = ""
    field.AutoButtonColor = false
    field.Parent = frame
    round(field, 6)
    local fieldStroke = newStroke(field, THEME.ButtonLine, 1)
    fieldStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    addHover(field, function() return THEME.Button end)

    local valueLabel = Instance.new("TextLabel")
    valueLabel.BackgroundTransparency = 1
    valueLabel.Position = UDim2.fromOffset(9, 0)
    valueLabel.Size = UDim2.new(1, -28, 1, 0)
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.TextSize = 11
    valueLabel.TextColor3 = THEME.Text
    valueLabel.TextXAlignment = Enum.TextXAlignment.Left
    valueLabel.Parent = field

    local chevron = Instance.new("TextLabel")
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    chevron.Position = UDim2.new(1, -12, 0.5, 0)
    chevron.Size = UDim2.fromOffset(12, 12)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.TextSize = 9
    chevron.TextColor3 = THEME.Dim
    chevron.Text = "v"
    chevron.Parent = field

    local buttons = {}
    local open = false
    local openHeight = 36 + #options * 26

    local function refresh()
        valueLabel.Text = tostring(state[key])
        for option, button in pairs(buttons) do
            button.TextColor3 = state[key] == option and THEME.On or THEME.Text
        end
    end

    local function setOpen(value)
        open = value
        tween(frame, {Size = UDim2.new(1, -6, 0, open and openHeight or 30)}, 0.2)
        tween(chevron, {Rotation = open and 180 or 0}, 0.2)
    end

    for i, option in ipairs(options) do
        local button = Instance.new("TextButton")
        button.Position = UDim2.fromOffset(2, 36 + (i - 1) * 26)
        button.Size = UDim2.new(1, -4, 0, 24)
        button.BackgroundColor3 = THEME.Button
        button.AutoButtonColor = false
        button.Font = Enum.Font.GothamMedium
        button.TextSize = 11
        button.TextColor3 = THEME.Text
        button.Text = option
        button.Parent = frame
        round(button, 5)
        addHover(button, function() return THEME.Button end)
        button.MouseButton1Click:Connect(function()
            state[key] = option
            refresh()
            scheduleSave()
            if onChange then pcall(onChange) end
            setOpen(false)
        end)
        buttons[option] = button
    end

    field.MouseButton1Click:Connect(function() setOpen(not open) end)

    Config.refresh[key] = refresh
    refresh()
end

local function createSlider(text, key, minimum, maximum, step, onChange)
    local frame, label = createRow(text, 40)
    label.Size = UDim2.new(1, -100, 0, 24)

    local valueLabel = Instance.new("TextLabel")
    valueLabel.BackgroundTransparency = 1
    valueLabel.Position = UDim2.new(1, -82, 0, 0)
    valueLabel.Size = UDim2.fromOffset(70, 24)
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.TextColor3 = THEME.On
    valueLabel.Parent = frame

    local bar = Instance.new("Frame")
    bar.Position = UDim2.fromOffset(2, 29)
    bar.Size = UDim2.new(1, -12, 0, 3)
    bar.BackgroundColor3 = THEME.Track
    bar.BorderSizePixel = 0
    bar.Parent = frame
    round(bar, 2)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = THEME.Fill
    fill.BorderSizePixel = 0
    fill.Parent = bar
    round(fill, 2)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Size = UDim2.fromOffset(10, 10)
    knob.BackgroundColor3 = WHITE
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = bar
    round(knob, 5)

    local function fraction()
        return clamp((state[key] - minimum) / (maximum - minimum), 0, 1)
    end

    local dragging = false
    local function draw()
        local f = fraction()
        tween(fill, {Size = UDim2.fromScale(f, 1)}, 0.08)
        tween(knob, {Position = UDim2.fromScale(f, 0.5)}, 0.08)
        local value = state[key]
        valueLabel.Text = (step < 1) and string.format("%.2f", value) or tostring(value)
    end

    local function setFromX(x)
        if bar.AbsoluteSize.X <= 0 then return end
        local f = clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local value = minimum + (maximum - minimum) * f
        local n = floor(value / step + 0.5)
        value = step < 1 and n / floor(1 / step + 0.5) or n * step
        value = clamp(value, minimum, maximum)
        if state[key] ~= value then
            state[key] = value
            draw()
            scheduleSave()
            if onChange then pcall(onChange, value) end
        end
    end

    local hit = Instance.new("TextButton")
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Position = UDim2.fromOffset(0, 22)
    hit.Size = UDim2.new(1, 0, 0, 18)
    hit.Parent = frame
    hit.InputBegan:Connect(function(input)
        if isPointerBegin(input) then
            dragging = true
            tween(knob, {Size = UDim2.fromOffset(12, 12)}, 0.1)
            setFromX(input.Position.X)
        end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and isPointerMove(input) then setFromX(input.Position.X) end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if isPointerBegin(input) and dragging then
            dragging = false
            tween(knob, {Size = UDim2.fromOffset(10, 10)}, 0.12)
        end
    end))

    fill.Size = UDim2.fromScale(fraction(), 1)
    knob.Position = UDim2.fromScale(fraction(), 0.5)
    draw()
    Config.refresh[key] = draw
end

local function createColorPicker(text, key, onChange)
    local frame, rowLabel = createRow(text, 32)
    rowLabel.Size = UDim2.new(1, -140, 0, 32)
    frame.ClipsDescendants = true

    local swatch = Instance.new("TextButton")
    swatch.Size = UDim2.fromOffset(34, 14)
    swatch.Position = UDim2.new(1, -46, 0, 9)
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.BackgroundColor3 = state[key]
    swatch.Parent = frame
    round(swatch, 3)
    local swatchOutline = newStroke(swatch, THEME.Ink, 1.5)
    swatchOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local panel = Instance.new("Frame")
    panel.BackgroundTransparency = 1
    panel.Position = UDim2.fromOffset(12, 40)
    panel.Size = UDim2.new(1, -24, 0, 82)
    panel.Parent = frame

    local sv = Instance.new("Frame")
    sv.Size = UDim2.new(1, -28, 1, 0)
    sv.BorderSizePixel = 0
    sv.BackgroundColor3 = WHITE
    sv.Parent = panel
    round(sv, 3)

    local whiteLayer = Instance.new("Frame")
    whiteLayer.Size = UDim2.fromScale(1, 1)
    whiteLayer.BorderSizePixel = 0
    whiteLayer.BackgroundColor3 = WHITE
    whiteLayer.Parent = sv
    round(whiteLayer, 3)
    local whiteGradient = Instance.new("UIGradient")
    whiteGradient.Transparency = NumberSequence.new(0, 1)
    whiteGradient.Parent = whiteLayer

    local blackLayer = Instance.new("Frame")
    blackLayer.Size = UDim2.fromScale(1, 1)
    blackLayer.BorderSizePixel = 0
    blackLayer.BackgroundColor3 = BLACK
    blackLayer.Parent = sv
    round(blackLayer, 3)
    local blackGradient = Instance.new("UIGradient")
    blackGradient.Rotation = 90
    blackGradient.Transparency = NumberSequence.new(1, 0)
    blackGradient.Parent = blackLayer

    local svCursor = Instance.new("Frame")
    svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    svCursor.Size = UDim2.fromOffset(9, 9)
    svCursor.BackgroundTransparency = 1
    svCursor.ZIndex = 3
    svCursor.Parent = sv
    round(svCursor, 5)
    newStroke(svCursor, WHITE, 1.5)

    local svHit = Instance.new("TextButton")
    svHit.Size = UDim2.fromScale(1, 1)
    svHit.BackgroundTransparency = 1
    svHit.Text = ""
    svHit.AutoButtonColor = false
    svHit.ZIndex = 5
    svHit.Parent = sv

    local hueBar = Instance.new("Frame")
    hueBar.Position = UDim2.new(1, -18, 0, 0)
    hueBar.Size = UDim2.new(0, 18, 1, 0)
    hueBar.BorderSizePixel = 0
    hueBar.BackgroundColor3 = WHITE
    hueBar.Parent = panel
    round(hueBar, 3)

    local hueGradient = Instance.new("UIGradient")
    hueGradient.Rotation = 90
    local keypoints = {}
    for i = 0, 6 do
        keypoints[#keypoints + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))
    end
    keypoints[#keypoints] = ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1))
    hueGradient.Color = ColorSequence.new(keypoints)
    hueGradient.Parent = hueBar

    local hueCursor = Instance.new("Frame")
    hueCursor.AnchorPoint = Vector2.new(0, 0.5)
    hueCursor.Size = UDim2.new(1, 0, 0, 3)
    hueCursor.BackgroundColor3 = WHITE
    hueCursor.BorderSizePixel = 0
    hueCursor.ZIndex = 3
    hueCursor.Parent = hueBar
    newStroke(hueCursor, BLACK, 1)

    local hueHit = Instance.new("TextButton")
    hueHit.Size = UDim2.fromScale(1, 1)
    hueHit.BackgroundTransparency = 1
    hueHit.Text = ""
    hueHit.AutoButtonColor = false
    hueHit.ZIndex = 5
    hueHit.Parent = hueBar

    local h, s, v = state[key]:ToHSV()
    local mode = nil

    local function refresh(commit)
        local color = Color3.fromHSV(h, s, v)
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(s, 1 - v)
        hueCursor.Position = UDim2.fromScale(0, h)
        swatch.BackgroundColor3 = color
        if commit then
            state[key] = color
            scheduleSave()
            if onChange then onChange() end
        end
    end

    local function setSV(pos)
        local ap, as = sv.AbsolutePosition, sv.AbsoluteSize
        if as.X <= 0 or as.Y <= 0 then return end
        s = clamp((pos.X - ap.X) / as.X, 0, 1)
        v = 1 - clamp((pos.Y - ap.Y) / as.Y, 0, 1)
        refresh(true)
    end

    local function setHue(pos)
        local ap, as = hueBar.AbsolutePosition, hueBar.AbsoluteSize
        if as.Y <= 0 then return end
        h = clamp((pos.Y - ap.Y) / as.Y, 0, 0.999)
        refresh(true)
    end

    svHit.InputBegan:Connect(function(input)
        if isPointerBegin(input) then mode = "sv"; setSV(input.Position) end
    end)
    hueHit.InputBegan:Connect(function(input)
        if isPointerBegin(input) then mode = "hue"; setHue(input.Position) end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if mode and isPointerMove(input) then
            if mode == "sv" then setSV(input.Position)
            else setHue(input.Position) end
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if isPointerBegin(input) then mode = nil end
    end))

    local open = false
    swatch.MouseButton1Click:Connect(function()
        open = not open
        tween(frame, {Size = UDim2.new(1, -6, 0, open and 130 or 32)}, 0.18)
    end)

    Config.refresh[key] = function()
        h, s, v = state[key]:ToHSV()
        refresh(false)
    end
    refresh(false)
end

--// Texture picker: picture grid used everywhere a texture is chosen
Config.pickers = {}

function Config.texturePicker(title, key, options, onChange)
    local row, rowLabel = createRow(title, 32)
    local openButton = createRowButton(row, "OPEN", 84)
    addHover(openButton, function() return THEME.Button end)

    local function frame(parent, order, height)
        local f = Instance.new("Frame")
        f.LayoutOrder = order
        f.BackgroundTransparency = 1
        f.Size = UDim2.new(1, 0, 0, height)
        f.Parent = parent
        return f
    end

    local body = frame(row.Parent, 0, 0)
    body.Size = UDim2.new(1, -6, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.Visible = false
    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.Padding = UDim.new(0, 6)
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Parent = body

    local preview = Instance.new("ImageLabel")
    preview.LayoutOrder = 1
    preview.Size = UDim2.new(1, 0, 0, 130)
    preview.BackgroundColor3 = THEME.Row
    preview.BorderSizePixel = 0
    preview.ScaleType = Enum.ScaleType.Crop
    preview.Parent = body
    round(preview, 6)

    local grid = frame(body, 2, 0)
    grid.AutomaticSize = Enum.AutomaticSize.Y
    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.fromOffset(74, 90)
    gridLayout.CellPadding = UDim2.fromOffset(6, 6)
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = grid
    local gridPad = Instance.new("UIPadding")
    gridPad.PaddingLeft = UDim.new(0, 2)
    gridPad.PaddingTop = UDim.new(0, 2)
    gridPad.Parent = grid

    local function paint(image, name)
        image:SetAttribute("Shown", name)
        image.Image = name == "Default" and "rbxasset://textures/sky/sky512_ft.tex" or ""
        for _, entry in ipairs(Config.wraps) do
            if entry.name == name then
                -- store thumbnail first, swapped for the real texture once it resolves
                image.Image = "rbxthumb://type=Asset&id=" .. (entry.model or entry.id) .. "&w=150&h=150"
                task.spawn(function()
                    local started = os.clock()
                    while not Config.loadWrapTexture and os.clock() - started < 5 do task.wait() end
                    local texture = Config.loadWrapTexture and Config.loadWrapTexture(name)
                    if texture and image:GetAttribute("Shown") == name then image.Image = texture end
                end)
                return
            end
        end
    end

    local removeButton = createRowButton(frame(body, 4, 24), "REMOVE SELECTED", 140)
    addHover(removeButton, function() return THEME.Button end)

    local outlines = {}
    local rebuild

    local function refresh()
        rowLabel.Text = title .. ": " .. tostring(state[key])
        for name, stroke in pairs(outlines) do
            stroke.Color = state[key] == name and THEME.On or THEME.ButtonLine
        end
        local custom = false
        for _, entry in ipairs(Config.wraps) do
            if entry.name == state[key] and entry.custom then custom = true end
        end
        removeButton.Parent.Visible = custom
        if body.Visible then paint(preview, state[key]) end
    end

    local function choose(name)
        state[key] = name
        refresh()
        scheduleSave()
        if onChange then pcall(onChange) end
    end

    rebuild = function()
        for _, child in ipairs(grid:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        table.clear(outlines)
        if not body.Visible then return end

        for order, name in ipairs(options) do
            local tile = Instance.new("TextButton")
            tile.LayoutOrder = order
            tile.BackgroundColor3 = THEME.Button
            tile.AutoButtonColor = false
            tile.Text = ""
            tile.Parent = grid
            round(tile, 6)
            local stroke = newStroke(tile, THEME.ButtonLine, 1.5)
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            outlines[name] = stroke

            local image = Instance.new("ImageLabel")
            image.Position = UDim2.fromOffset(5, 5)
            image.Size = UDim2.fromOffset(64, 64)
            image.BackgroundColor3 = THEME.Row
            image.BorderSizePixel = 0
            image.ScaleType = Enum.ScaleType.Crop
            image.Parent = tile
            round(image, 4)
            paint(image, name)

            local caption = Instance.new("TextLabel")
            caption.BackgroundTransparency = 1
            caption.Position = UDim2.fromOffset(2, 71)
            caption.Size = UDim2.new(1, -4, 0, 16)
            caption.Font = Enum.Font.GothamMedium
            caption.TextSize = 10
            caption.TextColor3 = THEME.Text
            caption.TextTruncate = Enum.TextTruncate.AtEnd
            caption.Text = name
            caption.Parent = tile

            tile.MouseEnter:Connect(function() paint(preview, name) end)
            tile.MouseLeave:Connect(function() paint(preview, state[key]) end)
            tile.MouseButton1Click:Connect(function() choose(name) end)
        end
        refresh()
    end

    local addRow = frame(body, 3, 24)
    local function input(position, size, placeholder)
        local box = Instance.new("TextBox")
        box.Position = position
        box.Size = size
        box.BackgroundColor3 = THEME.Button
        box.BorderSizePixel = 0
        box.Font = Enum.Font.GothamMedium
        box.TextSize = 11
        box.TextColor3 = THEME.Text
        box.PlaceholderText = placeholder
        box.PlaceholderColor3 = THEME.Dim
        box.Text = ""
        box.ClearTextOnFocus = false
        box.Parent = addRow
        round(box, 4)
        return box
    end
    local nameBox = input(UDim2.fromOffset(0, 1), UDim2.new(0.35, -4, 0, 22), "Name")
    local idBox = input(UDim2.new(0.35, 2, 0, 1), UDim2.new(0.65, -84, 0, 22), "Asset ID or store link")
    local addButton = createRowButton(addRow, "ADD", 70)
    addHover(addButton, function() return THEME.Button end)

    addButton.MouseButton1Click:Connect(function()
        local name = Config.addTexture(nameBox.Text, idBox.Text)
        if not name then
            addButton.Text = "INVALID"
            task.delay(1.2, function() addButton.Text = "ADD" end)
            return
        end
        nameBox.Text, idBox.Text = "", ""
        for _, picker in ipairs(Config.pickers) do picker.rebuild() end
        choose(name)
    end)

    removeButton.MouseButton1Click:Connect(function()
        local name = state[key]
        if not Config.removeTexture(name) then return end
        for _, picker in ipairs(Config.pickers) do
            if state[picker.key] == name then picker.choose(picker.options[1]) end
            picker.rebuild()
        end
    end)

    openButton.MouseButton1Click:Connect(function()
        body.Visible = not body.Visible
        openButton.Text = body.Visible and "CLOSE" or "OPEN"
        rebuild()
    end)

    Config.pickers[#Config.pickers + 1] = {key = key, options = options, rebuild = rebuild, choose = choose}
    Config.refresh[key] = refresh
    refresh()
end

--// Combat cards
local function createCard(parent)
    local card = Instance.new("Frame")
    card.Name = "Card"
    card.BackgroundColor3 = THEME.Row
    card.BackgroundTransparency = THEME.PanelT
    card.BorderSizePixel = 0
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Parent = parent
    round(card, 10)
    local stroke = newStroke(card, THEME.CardLine, 1)
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.Parent = card

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = card
    return card
end

-- title + sub-tabs across the top of a card. The title itself returns to the first panel,
-- so the main panel is always reachable after switching to a sub-tab.
local function createCardTabs(card, title, names)
    local header = Instance.new("Frame")
    header.BackgroundTransparency = 1
    header.Size = UDim2.new(1, 0, 0, 22)
    header.LayoutOrder = -1
    header.Parent = card

    local hLayout = Instance.new("UIListLayout")
    hLayout.FillDirection = Enum.FillDirection.Horizontal
    hLayout.Padding = UDim.new(0, 14)
    hLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    hLayout.SortOrder = Enum.SortOrder.LayoutOrder
    hLayout.Parent = header

    local titleLabel = Instance.new("TextButton")
    titleLabel.LayoutOrder = 0
    titleLabel.AutoButtonColor = false
    titleLabel.BackgroundTransparency = 1
    titleLabel.AutomaticSize = Enum.AutomaticSize.X
    titleLabel.Size = UDim2.fromOffset(0, 22)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = THEME.On
    titleLabel.Text = title
    titleLabel.Parent = header

    local tabLabels = {}
    local panels = {}
    local firstName = nil

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.LayoutOrder = 1
    body.Parent = card

    local bLayout = Instance.new("UIListLayout")
    bLayout.Padding = UDim.new(0, 6)
    bLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bLayout.Parent = body

    local function select(name)
        for n, p in pairs(panels) do
            p.Visible = (n == name)
            if tabLabels[n] then
                tabLabels[n].TextColor3 = (n == name) and THEME.On or THEME.Dim
            end
        end
        titleLabel.TextColor3 = (name == firstName) and THEME.On or THEME.Text
    end

    titleLabel.MouseButton1Click:Connect(function()
        if firstName then select(firstName) end
    end)

    for order, name in ipairs(names or {}) do
        local btn = Instance.new("TextButton")
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.BackgroundTransparency = 1
        btn.AutomaticSize = Enum.AutomaticSize.X
        btn.Size = UDim2.fromOffset(0, 22)
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 11
        btn.TextColor3 = THEME.Dim
        btn.Text = name
        btn.Parent = header
        btn.MouseButton1Click:Connect(function() select(name) end)
        tabLabels[name] = btn
    end

    local api = {}
    function api.panel(name)
        local p = Instance.new("Frame")
        p.Name = name
        p.BackgroundTransparency = 1
        p.Size = UDim2.new(1, 0, 0, 0)
        p.AutomaticSize = Enum.AutomaticSize.Y
        p.Visible = false
        p.Parent = body
        local l = Instance.new("UIListLayout")
        l.Padding = UDim.new(0, 6)
        l.SortOrder = Enum.SortOrder.LayoutOrder
        l.Parent = p
        panels[name] = p
        if not firstName then
            firstName = name
            select(name)
        end
        return p
    end
    return api
end

do
--// Aimbot tab (Combat)
currentPage = aimbotPage

local function boneOptions()
    return {"Head", "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart"}
end

local function createCardTitle(card, text)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.AutomaticSize = Enum.AutomaticSize.X
    titleLabel.Size = UDim2.fromOffset(0, 22)
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = THEME.On
    titleLabel.Text = text
    titleLabel.LayoutOrder = -1
    titleLabel.Parent = card
    return titleLabel
end

-- Aimbot card
createSection("Aimbot")

do

    local function lockToggleCallback(enabled)
        unbindLock()
        releaseLock()
        lockErrorWarned = false
        if enabled then
            stopSpectating()
            bindLock()
        end
    end
    setLockEnabled = createToggleWithHotkey("Enabled", "Lock", "LockKey", lockToggleCallback)
    createToggle("Hold Mode", "HoldMode")
    createToggle("Team Check", "IgnoreTeammates")
    createToggle("Visible Check", "WallCheck")
    createToggle("Sticky Aim", "StickyAim")

    createSlider("Aim Speed", "Sensitivity", 0.05, 1, 0.05)

    local function refreshTargetPart()
        if targetPlayer and targetPlayer.Character then
            targetPart = resolveTargetPart(targetPlayer.Character) or targetPart
        end
    end
    createCycle("Hit Part", "TargetBone", boneOptions(), refreshTargetPart)
    local redraw = Config.refresh.TargetBone
    Config.refresh.TargetBone = function()
        redraw()
        refreshTargetPart()
    end
    createCycle("Aim Type", "AimType", {"Mouse", "Controller"})
    createSlider("FOV Radius", "FOVRadius", 30, 600, 5)
    createToggle("Show FOV", "ShowFOV")
end

-- Silent Aim card
createSection("Silent Aim")

do

    createToggleWithHotkey("Enabled", "SilentAim", "SilentAimToggleKey", function(enabled)
        if enabled and SilentAim.installMouseHook then SilentAim.installMouseHook() end
    end)
    createToggle("Team Check", "SilentAimIgnoreTeammates")
    createToggle("Visible Check", "SilentAimWallCheck")
    createCycle("Hit Part", "SilentAimBone", boneOptions())
    createSlider("FOV Radius", "SilentAimFOV", 10, 600, 5)
    createToggle("Show FOV", "SilentAimShowFOV")
end

-- Trigger Bot card (right column, under Silent Aim)
do
    createSection("Trigger Bot")

    local function triggerCallback(enabled)
        if enabled then TriggerBot.start() else TriggerBot.stop() end
    end
    createToggleWithHotkey("Enabled", "TriggerBot", "TriggerBotKey", triggerCallback)
    createToggle("Visible Check", "TriggerBotWallCheck")
    createToggle("Team Check", "TriggerBotTeamCheck")
    createSlider("Delay (ms)", "TriggerBotDelay", 0, 500, 1)
    Config.cleanups[#Config.cleanups + 1] = TriggerBot.stop
    if state.TriggerBot then TriggerBot.start() end

    -- Misc card: lands under Silent Aim in the second column
    createSection("Misc")
    createToggle("Resolver", "Resolver")
    createToggle("Anti Spread", "NoSpread", function(enabled)
        if Config.setNoSpread then Config.setNoSpread(enabled) end
        if enabled and state.NoSpreadMouse and SilentAim.installMouseHook then SilentAim.installMouseHook() end
    end)
    createToggle("Zero Spread Values", "NoSpreadScan", function()
        -- turning it off restores the values it changed, turning it on scans again
        if Config.setNoSpread then
            Config.setNoSpread(false)
            if state.NoSpread then Config.setNoSpread(true) end
        end
    end)
    createToggle("Redirect Mouse.Hit", "NoSpreadMouse", function(enabled)
        if enabled and state.NoSpread and SilentAim.installMouseHook then SilentAim.installMouseHook() end
    end)
end

end

--// Home tab: greeting, a rotating 3D copy of the local character, account and session info
-- a function, not a bare do-block: this chunk is close to Lua's 200 active locals
;safeModule("Home", function()
    local MarketplaceService = game:GetService("MarketplaceService")
    local StatsService = game:GetService("Stats")
    local page = Config.homePage
    local sessionStart = os.clock()
    local ACTIVE_KEYS = {
        "ESP", "Lock", "SilentAim", "TriggerBot", "Fly", "Sprint", "Noclip", "Spin", "FakeLag",
        "AntiFling", "AntiAFK", "TungMode", "InfJump", "JumpBoost", "LowGravity",
    }

    local function newLabel(parent, font, size, color, position, extent)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = font
        label.TextSize = size
        label.TextColor3 = color
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Position = position
        label.Size = extent
        label.Parent = parent
        return label
    end

    local function newPanel(parent, order, size)
        local panel = Instance.new("Frame")
        panel.LayoutOrder = order
        panel.Size = size
        panel.BackgroundColor3 = THEME.Row
        panel.BackgroundTransparency = THEME.PanelT
        panel.BorderSizePixel = 0
        panel.Parent = parent
        round(panel, 8)
        local stroke = newStroke(panel, THEME.CardLine, 1)
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return panel
    end

    local function greetingText()
        local hour = tonumber(os.date("%H")) or 12
        if hour >= 5 and hour < 12 then return "Good morning" end
        if hour >= 12 and hour < 18 then return "Good afternoon" end
        if hour >= 18 and hour < 22 then return "Good evening" end
        return "Good night"
    end

    local function clockText(seconds)
        seconds = floor(seconds)
        local hours, minutes, rest = floor(seconds / 3600), floor(seconds / 60) % 60, seconds % 60
        if hours > 0 then return string.format("%d:%02d:%02d", hours, minutes, rest) end
        return string.format("%d:%02d", minutes, rest)
    end

    local function readPing()
        local ok, value = pcall(function()
            return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(value) == "number" then return value end
        local okPing, seconds = pcall(function() return LocalPlayer:GetNetworkPing() end)
        if okPing and type(seconds) == "number" then return seconds * 1000 end
        return nil
    end

    --// Hero card
    local hero = newPanel(page, 1, UDim2.new(1, -6, 0, 220))

    local stage = Instance.new("Frame")
    stage.Position = UDim2.fromOffset(10, 10)
    stage.Size = UDim2.fromOffset(170, 200)
    stage.BackgroundColor3 = THEME.Side
    stage.BorderSizePixel = 0
    stage.ClipsDescendants = true
    stage.Parent = hero
    round(stage, 8)
    local stageStroke = newStroke(stage, THEME.ButtonLine, 1)
    stageStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    -- shown while no 3D copy exists (no character yet, or a game that hides it)
    local portrait = Instance.new("ImageLabel")
    portrait.AnchorPoint = Vector2.new(0.5, 0.5)
    portrait.Position = UDim2.fromScale(0.5, 0.5)
    portrait.Size = UDim2.fromOffset(110, 110)
    portrait.BackgroundTransparency = 1
    portrait.Parent = stage
    round(portrait, 8)
    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if ok and portrait.Parent then portrait.Image = image end
    end)

    local viewport = Instance.new("ViewportFrame")
    viewport.Size = UDim2.fromScale(1, 1)
    viewport.BackgroundTransparency = 1
    viewport.Active = true
    viewport.Ambient = Color3.fromRGB(165, 165, 165)
    viewport.LightColor = Color3.fromRGB(255, 255, 255)
    viewport.LightDirection = Vector3.new(0.4, -0.6, 1)
    viewport.Parent = stage

    local camera = Instance.new("Camera")
    camera.FieldOfView = 30
    camera.Parent = viewport
    viewport.CurrentCamera = camera

    local model, center, yaw, builtAt = nil, Vector3.zero, 35, 0
    local dragging, lastX = false, 0

    local function hasVisibleGeometry(root)
        for _, part in ipairs(root:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.95 then
                return true
            end
        end
        return false
    end

    local function buildModel()
        builtAt = os.clock()
        if model then pcall(function() model:Destroy() end) end
        model = nil
        portrait.Visible = true

        local character = LocalPlayer.Character
        if not character then return end

        local wasArchivable = character.Archivable
        character.Archivable = true
        local ok, clone = pcall(function() return character:Clone() end)
        character.Archivable = wasArchivable
        if not ok or not clone then return end

        -- display copy only: nothing the game runs, plays or draws over the head comes along.
        -- The equipped tool itself stays, so the model holds it in the pose it has in the game.
        for _, inst in ipairs(clone:GetDescendants()) do
            if inst:IsA("BaseScript") or inst:IsA("Sound") or inst:IsA("BillboardGui")
                or inst:IsA("ForceField") or inst:IsA("Highlight") then
                pcall(function() inst:Destroy() end)
            end
        end
        for _, inst in ipairs(clone:GetDescendants()) do
            if inst:IsA("BasePart") then
                inst.Anchored = true
                -- first person and Tung Mode hide the real parts through this modifier
                pcall(function() inst.LocalTransparencyModifier = 0 end)
            end
        end

        if not hasVisibleGeometry(clone) then
            clone:Destroy()
            return
        end

        clone.Parent = viewport
        clone:PivotTo(CFrame.new())

        -- bounds of what is actually drawn, so an invisible hitbox on a gun or the root part cannot shrink the framing
        local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 0.95 then
                local half = part.Size / 2
                for _, sx in ipairs({-1, 1}) do
                    for _, sy in ipairs({-1, 1}) do
                        for _, sz in ipairs({-1, 1}) do
                            local corner = part.CFrame * Vector3.new(sx * half.X, sy * half.Y, sz * half.Z)
                            low = low:Min(corner)
                            high = high:Max(corner)
                        end
                    end
                end
            end
        end
        local boxSize = high - low
        center = (low + high) / 2

        -- the character faces -Z, so the camera sits on the -Z side. The model turns about its centre, so the
        -- distance has to clear the widest swing (a gun held out to the side), not only the width it has now
        local halfTan = math.tan(rad(camera.FieldOfView) / 2)
        local aspect = stage.Size.X.Offset / stage.Size.Y.Offset
        local radius = math.sqrt(boxSize.X * boxSize.X + boxSize.Z * boxSize.Z) / 2
        local fitHeight = (boxSize.Y / 2) / halfTan
        local fitWidth = radius / (halfTan * aspect)
        local distance = (maxn(fitHeight, fitWidth) + radius) * 1.05
        camera.CFrame = CFrame.lookAt(center + Vector3.new(0, boxSize.Y * 0.04, -distance), center)

        model = clone
        portrait.Visible = false
    end

    viewport.InputBegan:Connect(function(input)
        if isPointerBegin(input) then
            dragging = true
            lastX = input.Position.X
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and isPointerMove(input) then
            yaw = (yaw + (input.Position.X - lastX) * 0.6) % 360
            lastX = input.Position.X
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if dragging and isPointerBegin(input) then dragging = false end
    end))

    trackConnection(LocalPlayer.CharacterAdded:Connect(function(character)
        character:WaitForChild("HumanoidRootPart", 10)
        -- accessories and clothing finish applying a moment after the spawn
        task.wait(1.5)
        if LocalPlayer.Character == character then buildModel() end
    end))
    -- appearance can change while the tab is closed, so reopening it refreshes the copy
    trackConnection(page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible and os.clock() - builtAt > 20 then task.spawn(buildModel) end
    end))
    -- equipping or putting away a tool changes what the model should be holding
    local rebuildToken = 0
    local function watchTools(character)
        local function onToolChange(child)
            if not child:IsA("Tool") then return end
            builtAt = 0
            if not page.Visible then return end
            rebuildToken += 1
            local token = rebuildToken
            -- the grip weld is made a moment after the tool is parented
            task.delay(0.4, function()
                if token == rebuildToken and LocalPlayer.Character == character then buildModel() end
            end)
        end
        trackConnection(character.ChildAdded:Connect(onToolChange))
        trackConnection(character.ChildRemoved:Connect(onToolChange))
    end
    if LocalPlayer.Character then watchTools(LocalPlayer.Character) end
    trackConnection(LocalPlayer.CharacterAdded:Connect(watchTools))
    task.spawn(buildModel)

    --// Text beside the model
    local greeting = newLabel(hero, Enum.Font.GothamMedium, 13, THEME.Dim, UDim2.fromOffset(196, 18), UDim2.new(1, -210, 0, 18))
    greeting.Text = greetingText() .. ","
    local displayName = newLabel(hero, Enum.Font.GothamBlack, 28, THEME.On, UDim2.fromOffset(196, 38), UDim2.new(1, -210, 0, 34))
    displayName.Text = LocalPlayer.DisplayName
    local handle = newLabel(hero, Enum.Font.GothamMedium, 12, THEME.Dim, UDim2.fromOffset(196, 74), UDim2.new(1, -210, 0, 16))
    handle.Text = "@" .. LocalPlayer.Name

    local divider = Instance.new("Frame")
    divider.Position = UDim2.fromOffset(196, 100)
    divider.Size = UDim2.new(1, -210, 0, 1)
    divider.BackgroundColor3 = THEME.CardLine
    divider.BorderSizePixel = 0
    divider.Parent = hero

    local function infoRow(y, name)
        local key = newLabel(hero, Enum.Font.GothamMedium, 11, THEME.Dim, UDim2.fromOffset(196, y), UDim2.fromOffset(90, 18))
        key.Text = name
        return newLabel(hero, Enum.Font.GothamBold, 11, THEME.Text, UDim2.fromOffset(290, y), UDim2.new(1, -304, 0, 18))
    end
    local gameValue = infoRow(112, "Game")
    local ageValue = infoRow(134, "Account age")
    local idValue = infoRow(156, "User ID")
    local keyValue = infoRow(178, "Menu key")
    gameValue.Text = "..."
    ageValue.Text = tostring(LocalPlayer.AccountAge) .. " days"
    idValue.Text = tostring(LocalPlayer.UserId)
    keyValue.Text = shortKeyName(state.MenuKey)
    local currentName = "Place " .. tostring(game.PlaceId)
    local onNameKnown = nil
    task.spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        local name = ok and type(info) == "table" and type(info.Name) == "string" and info.Name or nil
        gameValue.Text = name or "Unknown"
        if name then
            currentName = name
            if onNameKnown then onNameKnown() end
        end
    end)

    --// Stat tiles
    local tileRow = Instance.new("Frame")
    tileRow.LayoutOrder = 2
    tileRow.BackgroundTransparency = 1
    tileRow.Size = UDim2.new(1, -6, 0, 62)
    tileRow.Parent = page
    local tileLayout = Instance.new("UIListLayout")
    tileLayout.FillDirection = Enum.FillDirection.Horizontal
    tileLayout.Padding = UDim.new(0, 8)
    tileLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tileLayout.Parent = tileRow

    local function newTile(order, caption)
        local tile = newPanel(tileRow, order, UDim2.new(0.2, -7, 1, 0))
        local value = newLabel(tile, Enum.Font.GothamBold, 18, THEME.On, UDim2.fromOffset(0, 11), UDim2.new(1, 0, 0, 22))
        value.TextXAlignment = Enum.TextXAlignment.Center
        value.Text = "--"
        local name = newLabel(tile, Enum.Font.GothamMedium, 10, THEME.Dim, UDim2.fromOffset(0, 37), UDim2.new(1, 0, 0, 14))
        name.TextXAlignment = Enum.TextXAlignment.Center
        name.Text = caption
        return value
    end
    local statFps = newTile(1, "FPS")
    local statPing = newTile(2, "PING")
    local statPlayers = newTile(3, "PLAYERS")
    local statActive = newTile(4, "ACTIVE MODULES")
    local statSession = newTile(5, "SESSION")

    local function refreshStats(fps)
        greeting.Text = greetingText() .. ","
        keyValue.Text = shortKeyName(state.MenuKey)
        statFps.Text = tostring(floor(fps + 0.5))
        local ping = readPing()
        statPing.Text = ping and (tostring(floor(ping + 0.5)) .. "ms") or "--"
        statPlayers.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
        local active = 0
        for _, key in ipairs(ACTIVE_KEYS) do
            if state[key] then active += 1 end
        end
        statActive.Text = tostring(active)
        statSession.Text = clockText(os.clock() - sessionStart)
    end

    --// Recent servers: every server this script was loaded in, newest first, rejoinable by job id
    local TeleportService = game:GetService("TeleportService")
    local SERVERS_FILE = Config.folder .. "/servers.json"
    local MAX_SERVERS = 6
    local servers = {}
    for _, entry in ipairs(Config.readFile(SERVERS_FILE) or {}) do
        if #servers < MAX_SERVERS and type(entry) == "table"
            and type(entry.jobId) == "string" and #entry.jobId <= 64 and entry.jobId:match("^[%w%-]+$")
            and type(entry.placeId) == "number" and entry.placeId > 0
            and type(entry.name) == "string" and type(entry.seen) == "number" then
            local universeId = type(entry.universeId) == "number" and entry.universeId > 0 and floor(entry.universeId) or nil
            servers[#servers + 1] = {
                jobId = entry.jobId, placeId = floor(entry.placeId), universeId = universeId,
                name = entry.name:sub(1, 40), seen = entry.seen,
            }
        end
    end

    local function saveServers()
        local list = {}
        for _, entry in ipairs(servers) do
            list[#list + 1] = {
                jobId = entry.jobId, placeId = entry.placeId, universeId = entry.universeId,
                name = entry.name, seen = entry.seen,
            }
        end
        Config.writeFile(SERVERS_FILE, list)
    end

    -- Studio has no job id, and a reserved (private) server cannot be rejoined by job id
    local rejoinable = game.JobId ~= "" and game.PrivateServerId == ""

    local function touchCurrent()
        if not rejoinable then return end
        for index, entry in ipairs(servers) do
            if entry.jobId == game.JobId then
                table.remove(servers, index)
                break
            end
        end
        table.insert(servers, 1, {
            jobId = game.JobId, placeId = game.PlaceId, universeId = game.GameId > 0 and game.GameId or nil,
            name = currentName, seen = os.time(),
        })
        while #servers > MAX_SERVERS do table.remove(servers) end
        saveServers()
    end

    local serversPanel = newPanel(page, 3, UDim2.new(1, -6, 0, 0))
    serversPanel.AutomaticSize = Enum.AutomaticSize.Y
    local panelPad = Instance.new("UIPadding")
    panelPad.PaddingLeft = UDim.new(0, 12)
    panelPad.PaddingRight = UDim.new(0, 12)
    panelPad.PaddingTop = UDim.new(0, 8)
    panelPad.PaddingBottom = UDim.new(0, 12)
    panelPad.Parent = serversPanel
    local panelLayout = Instance.new("UIListLayout")
    panelLayout.Padding = UDim.new(0, 8)
    panelLayout.SortOrder = Enum.SortOrder.LayoutOrder
    panelLayout.Parent = serversPanel

    local serversHeader = Instance.new("Frame")
    serversHeader.LayoutOrder = 1
    serversHeader.BackgroundTransparency = 1
    serversHeader.Size = UDim2.new(1, 0, 0, 24)
    serversHeader.Parent = serversPanel
    local serversTitle = newLabel(serversHeader, Enum.Font.GothamBold, 12, THEME.On, UDim2.new(), UDim2.new(1, -80, 1, 0))
    serversTitle.Text = "Recent Servers"
    local clearButton = createRowButton(serversHeader, "CLEAR", 64)
    clearButton.Position = UDim2.new(1, -64, 0.5, -11)
    addHover(clearButton, function() return THEME.Button end)

    local rejoinStatus = newLabel(serversPanel, Enum.Font.Gotham, 10, THEME.Dim, UDim2.new(), UDim2.new(1, 0, 0, 14))
    rejoinStatus.LayoutOrder = 2

    local serverList = Instance.new("Frame")
    serverList.LayoutOrder = 3
    serverList.BackgroundTransparency = 1
    serverList.Size = UDim2.new(1, 0, 0, 0)
    serverList.AutomaticSize = Enum.AutomaticSize.Y
    serverList.Parent = serversPanel
    local serverLayout = Instance.new("UIListLayout")
    serverLayout.Padding = UDim.new(0, 6)
    serverLayout.SortOrder = Enum.SortOrder.LayoutOrder
    serverLayout.Parent = serverList

    local emptyNote = newLabel(serverList, Enum.Font.Gotham, 12, THEME.Dim, UDim2.new(), UDim2.new(1, 0, 0, 26))
    emptyNote.LayoutOrder = 9999
    emptyNote.TextXAlignment = Enum.TextXAlignment.Center
    emptyNote.Text = "Servers you join will show up here"

    local function agoText(seconds)
        if seconds < 60 then return "just now" end
        if seconds < 3600 then return tostring(floor(seconds / 60)) .. "m ago" end
        if seconds < 86400 then return tostring(floor(seconds / 3600)) .. "h ago" end
        return tostring(floor(seconds / 86400)) .. "d ago"
    end

    local pending = nil
    local rebuildServers

    local function flash(button, text)
        button.Text = text
        task.delay(1.5, function()
            if button.Parent then button.Text = "JOIN" end
        end)
    end

    local function join(entry, button)
        if pending then return end
        pending = button
        button.Text = "..."
        if Config.queueReload then Config.queueReload() end
        local ok = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, entry.placeId, entry.jobId, LocalPlayer)
        if not ok then
            pending = nil
            if type(clearteleportqueue) == "function" then pcall(clearteleportqueue) end
            flash(button, "ERROR")
            return
        end
        -- a teleport that fails without an event must not leave the button stuck or the reload queued
        task.delay(10, function()
            if pending ~= button then return end
            pending = nil
            if type(clearteleportqueue) == "function" then pcall(clearteleportqueue) end
            if button.Parent then button.Text = "JOIN" end
        end)
    end

    local FAIL_TEXT = {
        [Enum.TeleportResult.GameFull] = "FULL",
        [Enum.TeleportResult.GameEnded] = "ENDED",
        [Enum.TeleportResult.GameNotFound] = "ENDED",
        [Enum.TeleportResult.Unauthorized] = "DENIED",
    }
    trackConnection(TeleportService.TeleportInitFailed:Connect(function(player, result)
        if player ~= LocalPlayer or not pending then return end
        local button = pending
        pending = nil
        if type(clearteleportqueue) == "function" then pcall(clearteleportqueue) end
        if button.Parent then flash(button, FAIL_TEXT[result] or "FAILED") end
    end))

    rebuildServers = function()
        for _, child in ipairs(serverList:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end
        emptyNote.Visible = #servers == 0

        local okCopy, hasCopy = pcall(function() return Config.localCopy and isfile(Config.localCopy) end)
        rejoinStatus.Text = (okCopy and hasCopy) and "Joining reloads the copy of this script saved on this PC"
            or "Joining reloads the script from GitHub, which can be an older version"

        local now = os.time()
        for order, entry in ipairs(servers) do
            local isHere = entry.jobId == game.JobId

            local row = Instance.new("Frame")
            row.LayoutOrder = order
            row.Size = UDim2.new(1, 0, 0, 52)
            row.BackgroundColor3 = THEME.Button
            row.BorderSizePixel = 0
            row.Parent = serverList
            round(row, 6)
            local rowStroke = newStroke(row, THEME.ButtonLine, 1)
            rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

            -- the letter tile stays underneath, so a thumbnail that fails to load still leaves something readable
            local thumb = Instance.new("Frame")
            thumb.Position = UDim2.fromOffset(6, 6)
            thumb.Size = UDim2.fromOffset(40, 40)
            thumb.BackgroundColor3 = THEME.Row
            thumb.BorderSizePixel = 0
            thumb.Parent = row
            round(thumb, 6)
            local initial = newLabel(thumb, Enum.Font.GothamBlack, 16, THEME.Dim, UDim2.new(), UDim2.fromScale(1, 1))
            initial.TextXAlignment = Enum.TextXAlignment.Center
            initial.Text = (entry.name:match("%w") or "?"):upper()
            if entry.universeId then
                local icon = Instance.new("ImageLabel")
                icon.Size = UDim2.fromScale(1, 1)
                icon.BackgroundTransparency = 1
                icon.ScaleType = Enum.ScaleType.Crop
                icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(entry.universeId) .. "&w=150&h=150"
                icon.Parent = thumb
                round(icon, 6)
            end

            local name = newLabel(row, Enum.Font.GothamBold, 12, THEME.Text, UDim2.fromOffset(54, 9), UDim2.new(1, -134, 0, 16))
            name.Text = entry.name
            local detail = newLabel(row, Enum.Font.Gotham, 10, THEME.Dim, UDim2.fromOffset(54, 28), UDim2.new(1, -134, 0, 14))
            detail.Text = (isHere and "this server" or agoText(now - entry.seen)) .. "  ·  " .. entry.jobId:sub(1, 8)

            local button = createRowButton(row, isHere and "HERE" or "JOIN", 70)
            addHover(button, function() return THEME.Button end)
            if not isHere then
                button.MouseButton1Click:Connect(function() join(entry, button) end)
            end
        end
    end

    clearButton.MouseButton1Click:Connect(function()
        table.clear(servers)
        touchCurrent()
        if not rejoinable then saveServers() end
        rebuildServers()
    end)

    onNameKnown = function()
        touchCurrent()
        rebuildServers()
    end
    Config.refreshServers = rebuildServers
    touchCurrent()
    rebuildServers()

    trackConnection(page:GetPropertyChangedSignal("Visible"):Connect(function()
        if page.Visible then rebuildServers() end
    end))
    -- keeps this server's last-seen time fresh, so the list shows when you were really last in it
    local keepAlive = 0
    trackConnection(RunService.Heartbeat:Connect(function(dt)
        keepAlive += dt
        if keepAlive < 60 then return end
        keepAlive = 0
        local entry = servers[1]
        if rejoinable and entry and entry.jobId == game.JobId then
            entry.seen = os.time()
            saveServers()
        end
    end))

    -- only runs while the Home tab is on screen
    local frames, clock = 0, 0
    trackConnection(RunService.RenderStepped:Connect(function(dt)
        if not (page.Visible and main.Visible) then
            frames, clock = 0, 0
            return
        end
        if model then
            if not dragging then yaw = (yaw + dt * 28) % 360 end
            -- turns the copy about the middle of its bounding box, so the camera framing stays valid
            model:PivotTo(CFrame.new(center) * CFrame.Angles(0, rad(yaw), 0) * CFrame.new(-center))
        end
        frames += 1
        clock += dt
        if clock >= 0.5 then
            local fps = frames / clock
            frames, clock = 0, 0
            refreshStats(fps)
        end
    end))
end)

--// ESP tab
currentPage = espPage
createSection("ESP")
Module.begin("ESP", "ESP", function(enabled)
    if not enabled then clearAllESP() end
end)
createToggle("Hide Teammates", "HideTeammates")
createToggle("Use Team Colors", "TeamColor")
createToggle("Fade With Distance", "FadeWithDistance")
createToggle("Show Names", "ShowName")
createToggle("Show Distance", "ShowDistance")
createToggle("Show Health Bar", "ShowHealth")
createToggle("Show Held Tool", "ShowTool")
createSlider("Text Size", "TextSize", 10, 22, 1)
createColorPicker("ESP Color", "ESPColor")

Module.begin("Box ESP", "ShowBox")
createCycle("Box Style", "BoxStyle", {"Full", "Corners"})
createToggle("Box Fill", "BoxFill")

Module.begin("Tracers", "ShowTracer")
createCycle("Tracer Origin", "TracerOrigin", {"Bottom", "Center", "Mouse"})

Module.finish()
Module.solo("Skeleton ESP", "ShowSkeleton")

Module.begin("Outline Highlight", "ShowHighlight")
createToggle("Use Global ESP Color", "OutlineGlobal")
createColorPicker("Outline Color", "OutlineColor")

Module.begin("Chams", "ShowChams")
createSlider("Chams Opacity (%)", "ChamsOpacity", 10, 100, 5)
createToggle("Use Global ESP Color", "ChamsGlobal")
createColorPicker("Chams Color", "ChamsColor")

Module.finish()

createSection("Friends & Enemies")
createColorPicker("Friend Color", "FriendColor", function() if Rel.redraw then Rel.redraw() end end)
createColorPicker("Enemy Color", "EnemyColor", function() if Rel.redraw then Rel.redraw() end end)
do
    local header = createRow("Player List", 32)
    local toggleButton = createRowButton(header, "OPEN", 84)
    addHover(toggleButton, function() return THEME.Button end)

    local listBox = Instance.new("Frame")
    listBox.Name = "RelationList"
    listBox.Size = UDim2.new(1, -6, 0, 0)
    listBox.AutomaticSize = Enum.AutomaticSize.Y
    listBox.BackgroundTransparency = 1
    listBox.Visible = false
    listBox.Parent = TabBar.section

    local boxLayout = Instance.new("UIListLayout")
    boxLayout.Padding = UDim.new(0, 4)
    boxLayout.SortOrder = Enum.SortOrder.LayoutOrder
    boxLayout.Parent = listBox

    local searchFrame = Instance.new("Frame")
    searchFrame.LayoutOrder = 1
    searchFrame.Size = UDim2.new(1, 0, 0, 32)
    searchFrame.BackgroundColor3 = THEME.Row
    searchFrame.BackgroundTransparency = THEME.PanelT
    searchFrame.BorderSizePixel = 0
    searchFrame.Parent = listBox
    round(searchFrame, 4)

    local searchBox = Instance.new("TextBox")
    searchBox.Position = UDim2.fromOffset(8, 5)
    searchBox.Size = UDim2.new(1, -16, 0, 22)
    searchBox.BackgroundColor3 = THEME.Button
    searchBox.BorderSizePixel = 0
    searchBox.Font = Enum.Font.GothamMedium
    searchBox.TextSize = 12
    searchBox.TextColor3 = THEME.Text
    searchBox.PlaceholderText = "Search players..."
    searchBox.PlaceholderColor3 = THEME.Dim
    searchBox.Text = ""
    searchBox.ClearTextOnFocus = false
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.Parent = searchFrame
    round(searchBox, 3)
    local searchOutline = newStroke(searchBox, THEME.ButtonLine, 1.5)
    searchOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local searchPad = Instance.new("UIPadding")
    searchPad.PaddingLeft = UDim.new(0, 8)
    searchPad.Parent = searchBox

    local emptyNote = Instance.new("TextLabel")
    emptyNote.LayoutOrder = 9999
    emptyNote.Size = UDim2.new(1, 0, 0, 30)
    emptyNote.BackgroundTransparency = 1
    emptyNote.Font = Enum.Font.Gotham
    emptyNote.TextSize = 12
    emptyNote.TextColor3 = THEME.Dim
    emptyNote.Text = "No players found"
    emptyNote.Parent = listBox

    local rows = {}

    local function drawRow(player)
        local r = rows[player]
        if not r then return end
        local kind = Rel.map[player.UserId]
        r.friend.BackgroundColor3 = kind == "friend" and state.FriendColor or THEME.Button
        r.enemy.BackgroundColor3 = kind == "enemy" and state.EnemyColor or THEME.Button
    end

    local function drawAll()
        for player in pairs(rows) do drawRow(player) end
    end
    Rel.redraw = drawAll

    local function reorder()
        local list = {}
        for player in pairs(rows) do list[#list + 1] = player end
        local function rank(player)
            local kind = Rel.map[player.UserId]
            return kind == "enemy" and 1 or (kind == "friend" and 2 or 3)
        end
        table.sort(list, function(a, b)
            local ra, rb = rank(a), rank(b)
            if ra ~= rb then return ra < rb end
            return a.DisplayName:lower() < b.DisplayName:lower()
        end)
        for i, player in ipairs(list) do rows[player].frame.LayoutOrder = 10 + i end
    end

    local function applyFilter()
        local query = searchBox.Text:lower():match("^%s*(.-)%s*$")
        local shown = 0
        for player, r in pairs(rows) do
            local match = query == ""
                or player.DisplayName:lower():find(query, 1, true) ~= nil
                or player.Name:lower():find(query, 1, true) ~= nil
            r.frame.Visible = match
            if match then shown += 1 end
        end
        emptyNote.Visible = shown == 0
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)

    local function setKind(player, kind)
        if Rel.map[player.UserId] == kind then
            Rel.map[player.UserId] = nil
        else
            Rel.map[player.UserId] = kind
        end
        drawRow(player)
        reorder()
        Rel.save()
    end

    -- round face icon: shape-drawn (eyes + mouth arc) so it is exactly centred in the ring
    local function addFace(button, happy)
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromOffset(18, 18)
        ring.BackgroundTransparency = 1
        ring.ZIndex = button.ZIndex + 1
        ring.Parent = button
        round(ring, 9)
        newStroke(ring, WHITE, 1.5)

        local face = Config.drawFace(ring, 18, WHITE, button.ZIndex + 2)
        face.set(happy)
    end

    local function addRow(player)
        if player == LocalPlayer or rows[player] then return end

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 36)
        frame.BackgroundColor3 = THEME.Row
        frame.BackgroundTransparency = THEME.PanelT
        frame.BorderSizePixel = 0
        frame.Parent = listBox
        round(frame, 4)

        local display = Instance.new("TextLabel")
        display.Position = UDim2.fromOffset(10, 3)
        display.Size = UDim2.new(1, -140, 0, 16)
        display.BackgroundTransparency = 1
        display.Font = Enum.Font.GothamBold
        display.TextSize = 12
        display.TextColor3 = THEME.Text
        display.TextXAlignment = Enum.TextXAlignment.Left
        display.TextTruncate = Enum.TextTruncate.AtEnd
        display.Text = player.DisplayName
        display.Parent = frame

        local username = Instance.new("TextLabel")
        username.Position = UDim2.fromOffset(10, 19)
        username.Size = UDim2.new(1, -140, 0, 14)
        username.BackgroundTransparency = 1
        username.Font = Enum.Font.Gotham
        username.TextSize = 10
        username.TextColor3 = THEME.Dim
        username.TextXAlignment = Enum.TextXAlignment.Left
        username.TextTruncate = Enum.TextTruncate.AtEnd
        username.Text = "@" .. player.Name
        username.Parent = frame

        local function makeButton(happy, xOffset)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(54, 22)
            b.Position = UDim2.new(1, xOffset, 0.5, -11)
            b.BackgroundColor3 = THEME.Button
            b.Font = Enum.Font.GothamBold
            b.TextSize = 9
            b.TextColor3 = THEME.Text
            b.Text = ""
            b.AutoButtonColor = false
            b.Parent = frame
            round(b, 3)
            local outline = newStroke(b, THEME.ButtonLine, 1.5)
            outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            addFace(b, happy)
            return b
        end

        local friendButton = makeButton(true, -120)
        local enemyButton = makeButton(false, -62)
        friendButton.MouseButton1Click:Connect(function() setKind(player, "friend") end)
        enemyButton.MouseButton1Click:Connect(function() setKind(player, "enemy") end)

        rows[player] = {frame = frame, friend = friendButton, enemy = enemyButton}
        drawRow(player)
        reorder()
        applyFilter()
    end

    for _, player in ipairs(Players:GetPlayers()) do addRow(player) end
    applyFilter()

    trackConnection(Players.PlayerAdded:Connect(addRow))
    trackConnection(Players.PlayerRemoving:Connect(function(player)
        local r = rows[player]
        if r then
            rows[player] = nil
            r.frame:Destroy()
            applyFilter()
        end
    end))

    local open = false
    toggleButton.MouseButton1Click:Connect(function()
        open = not open
        listBox.Visible = open
        toggleButton.Text = open and "CLOSE" or "OPEN"
        if open then
            drawAll()
            reorder()
        end
    end)
end

--// Visual tab
currentPage = visualPage

Config.worldBody = createSection("World")
do
    local Lighting = game:GetService("Lighting")
    local ContentProvider = game:GetService("ContentProvider")
    local FACES = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}

    local sky, created, saved = nil, false, nil
    local token = 0
    local statusLabel = nil
    local modelCache = {}
    local listButtons = {}
    local headerLabel = nil
    local drawList

    local function setStatus(text)
        if statusLabel then statusLabel.Text = text end
    end

    local function toContent(id)
        id = tostring(id)
        if id:find("^rbx") or id:find("^http") then return id end
        return "rbxassetid://" .. id
    end

    local function fetchObjects(assetId)
        local url = "rbxassetid://" .. assetId
        local ok, result = pcall(function() return game:GetObjects(url) end)
        if ok and type(result) == "table" and #result > 0 then return result end
        if type(getobjects) == "function" then
            ok, result = pcall(getobjects, url)
            if ok and type(result) == "table" and #result > 0 then return result end
        end
        return nil
    end

    local function loadModelFaces(assetId)
        local cached = modelCache[assetId]
        if cached then return cached end

        local objects = fetchObjects(assetId)
        if not objects then return nil end

        local faces = nil
        for _, root in ipairs(objects) do
            local found = nil
            if root:IsA("Sky") then
                found = root
            else
                found = root:FindFirstChildWhichIsA("Sky", true)
            end
            if found then
                local list, filled = {}, 0
                for i, face in ipairs(FACES) do
                    local value = found[face]
                    list[i] = value
                    if value ~= "" then filled += 1 end
                end
                if filled > 0 then
                    faces = list
                    break
                end
            end
        end
        for _, root in ipairs(objects) do pcall(function() root:Destroy() end) end

        if faces then modelCache[assetId] = faces end
        return faces
    end

    local function expandIds(ids)
        if type(ids) == "string" then ids = {ids} end
        local faces = {}
        for i = 1, 6 do faces[i] = toContent(ids[#ids == 1 and 1 or i]) end
        return faces
    end

    local function restore()
        token += 1
        if sky and sky.Parent then
            if created then
                sky:Destroy()
            elseif saved then
                for property, value in pairs(saved) do
                    pcall(function() sky[property] = value end)
                end
            end
        end
        sky, created, saved = nil, false, nil
        Config.currentSky = nil
        if Config.onSkyChanged then pcall(Config.onSkyChanged) end
    end

    local function ensureSky()
        if sky and sky.Parent then return sky end
        sky, created, saved = nil, false, nil
        local existing = Lighting:FindFirstChildOfClass("Sky")
        if existing then
            sky = existing
            saved = {CelestialBodiesShown = existing.CelestialBodiesShown}
            for _, face in ipairs(FACES) do saved[face] = existing[face] end
        else
            sky = Instance.new("Sky")
            sky.Name = randomName()
            sky.Parent = Lighting
            created = true
        end
        return sky
    end

    local function resolveFaces(choice)
        for _, entry in ipairs(Config.skies) do
            if entry.name == choice then return expandIds(entry.ids) end
        end
        for _, entry in ipairs(Config.wraps) do
            if entry.name == choice then
                -- a real skybox keeps its six faces, anything else repeats one texture on all of them
                local faces = loadModelFaces(entry.model or entry.id)
                if faces then return faces end
                -- the texture loader is defined further down, a saved sky can get here first
                local started = os.clock()
                while not Config.loadWrapTexture and os.clock() - started < 5 do task.wait() end
                local texture = Config.loadWrapTexture and Config.loadWrapTexture(choice)
                if not texture then return nil, "Could not load " .. choice end
                return expandIds(texture)
            end
        end
        return nil, "Unknown skybox"
    end

    local function apply()
        local choice = state.SkyPreset
        if choice == "Off" then
            restore()
            setStatus("Skybox off")
            return
        end

        token += 1
        local mine = token
        setStatus("Loading " .. choice .. "...")
        task.spawn(function()
            local faces, message = resolveFaces(choice)
            if mine ~= token then return end
            if not faces then
                setStatus(message or "Failed to load skybox")
                return
            end

            local target = ensureSky()
            for i, face in ipairs(FACES) do
                target[face] = faces[i]
            end
            target.CelestialBodiesShown = false
            Config.currentSky = target
            if Config.onSkyChanged then pcall(Config.onSkyChanged) end

            pcall(function() ContentProvider:PreloadAsync({target}) end)
            if mine ~= token then return end
            local failed = false
            for _, face in ipairs(FACES) do
                local ok, bad = pcall(function()
                    local status = ContentProvider:GetAssetFetchStatus(target[face])
                    return status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut
                end)
                if ok and bad then failed = true end
            end
            setStatus(failed and "Loaded, but a texture failed to download" or choice)
        end)
    end

    Config.texturePicker("Skybox", "SkyPreset", Config.skyOptions, apply)
    Config.visualApplies[#Config.visualApplies + 1] = apply
    Config.cleanups[#Config.cleanups + 1] = restore
    apply()
end

;
(function()
    local Lighting = game:GetService("Lighting")

    -- ClockTime alone only repaints the skybox; fog/ambient/atmosphere are separate
    -- properties the game's own lighting scripts drive, so Day mode still looked like
    -- night. Snapshot and override the whole environment instead of just the clock.
    local PRESET = {
        Day = {
            ClockTime = 14,
            Ambient = Color3.fromRGB(140, 140, 140),
            OutdoorAmbient = Color3.fromRGB(140, 140, 140),
            Brightness = 2,
            FogColor = Color3.fromRGB(192, 192, 192),
            FogStart = 0,
            FogEnd = 100000,
            Atmosphere = {
                Density = 0.3, Offset = 0.25, Glare = 0, Haze = 0,
                Color = Color3.fromRGB(199, 199, 199),
                Decay = Color3.fromRGB(106, 112, 125),
            },
        },
        Night = {
            ClockTime = 0,
            Ambient = Color3.fromRGB(35, 35, 45),
            OutdoorAmbient = Color3.fromRGB(35, 35, 45),
            Brightness = 1,
            FogColor = Color3.fromRGB(8, 8, 15),
            FogStart = 0,
            FogEnd = 100000,
            Atmosphere = {
                Density = 0.35, Offset = 0.25, Glare = 0, Haze = 0.5,
                Color = Color3.fromRGB(70, 70, 90),
                Decay = Color3.fromRGB(40, 40, 60),
            },
        },
    }

    local LIGHT_PROPS = {"ClockTime", "Ambient", "OutdoorAmbient", "Brightness", "FogColor", "FogStart", "FogEnd"}
    local ATMO_PROPS = {"Density", "Offset", "Color", "Decay", "Glare", "Haze"}

    local saved, savedAtmo = nil, nil

    local function getAtmosphere()
        return Lighting:FindFirstChildOfClass("Atmosphere")
    end

    local function snapshot()
        saved = {}
        for _, prop in ipairs(LIGHT_PROPS) do saved[prop] = Lighting[prop] end
        local atmo = getAtmosphere()
        if atmo then
            savedAtmo = {}
            for _, prop in ipairs(ATMO_PROPS) do savedAtmo[prop] = atmo[prop] end
        end
    end

    local function push(preset)
        for _, prop in ipairs(LIGHT_PROPS) do
            Lighting[prop] = preset[prop]
        end
        local atmo = getAtmosphere()
        if atmo then
            for prop, value in pairs(preset.Atmosphere) do atmo[prop] = value end
        end
    end

    local function restore()
        if not saved then return end
        for _, prop in ipairs(LIGHT_PROPS) do Lighting[prop] = saved[prop] end
        local atmo = getAtmosphere()
        if atmo and savedAtmo then
            for prop, value in pairs(savedAtmo) do atmo[prop] = value end
        end
        saved, savedAtmo = nil, nil
    end

    local function apply()
        local preset = PRESET[state.TimeMode]
        if preset then
            if not saved then snapshot() end
            push(preset)
        elseif saved then
            restore()
        end
    end

    createCycle("Always", "TimeMode", {"Off", "Day", "Night"}, apply)

    -- games with their own day/night cycle keep rewriting Lighting (fog included) every
    -- frame; re-assert the preset the same way the old ClockTime-only watchdog did
    trackConnection(RunService.RenderStepped:Connect(function()
        local preset = PRESET[state.TimeMode]
        if not preset then return end
        if not saved then snapshot() end
        if math.abs(Lighting.ClockTime - preset.ClockTime) > 0.01
            or Lighting.FogColor ~= preset.FogColor
            or math.abs(Lighting.FogEnd - preset.FogEnd) > 1 then
            push(preset)
        end
    end))

    Config.visualApplies[#Config.visualApplies + 1] = apply
    Config.cleanups[#Config.cleanups + 1] = restore
    apply()
end)()

createSection("Jump")

do
    local conns = {}
    local lastEffect = 0
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local function colorAt(i)
        if state.JumpRainbow then
            return Color3.fromHSV((os.clock() * 0.35 + i * 0.07) % 1, 0.75, 1)
        end
        return state.JumpColor
    end

    local function newPart(holder)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Parent = holder
        return part
    end

    local function ring(holder, origin, color, diameter, duration, thickness)
        local part = newPart(holder)
        part.Transparency = 1
        part.Size = Vector3.new(1, 0.05, 1)
        part.CFrame = CFrame.new(origin)

        local surface = Instance.new("SurfaceGui")
        surface.Face = Enum.NormalId.Top
        surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
        surface.CanvasSize = Vector2.new(256, 256)
        surface.LightInfluence = 0
        surface.Brightness = 2
        surface.Parent = part

        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromScale(1, 1)
        frame.BackgroundTransparency = 1
        frame.Parent = surface
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0.5, 0)
        corner.Parent = frame
        local stroke = Instance.new("UIStroke")
        stroke.Color = color
        stroke.Thickness = thickness
        stroke.Parent = frame

        local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(part, info, {Size = Vector3.new(diameter, 0.05, diameter)}):Play()
        TweenService:Create(stroke, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {Transparency = 1, Thickness = 2}):Play()
        task.delay(duration + 0.1, function() part:Destroy() end)
    end

    local function flash(holder, origin, color, radius)
        local ball = newPart(holder)
        ball.Shape = Enum.PartType.Ball
        ball.Color = color
        ball.Transparency = 0.2
        ball.Size = Vector3.new(0.6, 0.6, 0.6)
        ball.CFrame = CFrame.new(origin + Vector3.new(0, 0.3, 0))
        local size = radius * 0.45
        local tw = TweenService:Create(ball, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Size = Vector3.new(size, size, size), Transparency = 1})
        tw:Play()
        task.delay(0.45, function() ball:Destroy() end)
    end

    local function sparks(holder, origin, color, count)
        local part = newPart(holder)
        part.Transparency = 1
        part.Size = Vector3.one
        part.CFrame = CFrame.new(origin + Vector3.new(0, 0.3, 0))

        local emitter = Instance.new("ParticleEmitter")
        emitter.Color = ColorSequence.new(color, colorAt(5))
        emitter.LightEmission = 1
        emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
        emitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1),
        })
        emitter.Lifetime = NumberRange.new(0.45, 0.9)
        emitter.Speed = NumberRange.new(9, 20)
        emitter.SpreadAngle = Vector2.new(70, 70)
        emitter.Acceleration = Vector3.new(0, -26, 0)
        emitter.Drag = 1.5
        emitter.Rotation = NumberRange.new(0, 360)
        emitter.Rate = 0
        emitter.Parent = part
        emitter:Emit(count)
        task.delay(1.6, function() part:Destroy() end)
    end

    local function effect(origin, scale)
        local holder = workspace.CurrentCamera or workspace
        local radius = state.JumpSize * scale
        local rings = scale >= 1 and 3 or 2

        flash(holder, origin, colorAt(0), radius)
        for i = 1, rings do
            task.delay((i - 1) * 0.06, function()
                ring(holder, origin, colorAt(i), radius * (0.55 + i * 0.3), 0.5 + i * 0.12, 16 - i * 3)
            end)
        end
        sparks(holder, origin, colorAt(0), scale >= 1 and 30 or 14)
    end

    local function groundPoint(char, root)
        rayParams.FilterDescendantsInstances = {char}
        local hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), rayParams)
        if hit then return hit.Position + Vector3.new(0, 0.08, 0) end
        return root.Position - Vector3.new(0, 3, 0)
    end

    local function hook(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if not hum then return end
        local airStart = nil
        conns[#conns + 1] = hum.StateChanged:Connect(function(_, new)
            if not state.JumpVisuals then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local now = os.clock()

            if new == Enum.HumanoidStateType.Jumping then
                airStart = airStart or now
                if now - lastEffect < 0.15 then return end
                lastEffect = now
                effect(groundPoint(char, root), 1)
            elseif new == Enum.HumanoidStateType.Freefall then
                airStart = airStart or now
            elseif new == Enum.HumanoidStateType.Landed then
                local air = airStart and (now - airStart) or 0
                airStart = nil
                if air > 0.35 and now - lastEffect > 0.15 then
                    lastEffect = now
                    effect(groundPoint(char, root), 0.55)
                end
            else
                airStart = nil
            end
        end)
    end

    local function disable()
        for _, connection in ipairs(conns) do connection:Disconnect() end
        table.clear(conns)
    end

    local function enable()
        disable()
        local char = LocalPlayer.Character
        if char then task.spawn(hook, char) end
        conns[#conns + 1] = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.spawn(hook, newChar)
        end)
    end

    Module.begin("Jump Visuals", "JumpVisuals", function(enabled)
        if enabled then enable() else disable() end
    end)
    createToggle("Rainbow", "JumpRainbow")
    createColorPicker("Effect Color", "JumpColor")
    createSlider("Effect Size", "JumpSize", 6, 40, 1)

    if state.JumpVisuals then enable() end
    Config.cleanups[#Config.cleanups + 1] = disable
end

Module.finish()
createSection("Screen")

do
    local Lighting = game:GetService("Lighting")
    local effect = nil

    local function apply()
        if state.ColorOn then
            if not effect or not effect.Parent then
                effect = Instance.new("ColorCorrectionEffect")
                effect.Name = randomName()
                effect.Parent = Lighting
            end
            effect.Brightness = state.ColorBrightness
            effect.Contrast = state.ColorContrast
            effect.Saturation = state.ColorSaturation
            effect.TintColor = state.ColorTint
        elseif effect then
            effect:Destroy()
            effect = nil
        end
    end

    Module.begin("Color Correction", "ColorOn", apply)
    createSlider("Brightness", "ColorBrightness", -0.5, 0.5, 0.05, apply)
    createSlider("Contrast", "ColorContrast", -0.5, 1, 0.05, apply)
    createSlider("Saturation", "ColorSaturation", -1, 2, 0.05, apply)
    createColorPicker("Tint Color", "ColorTint", apply)

    Config.visualApplies[#Config.visualApplies + 1] = apply
    Config.cleanups[#Config.cleanups + 1] = function()
        if effect then effect:Destroy() end
        effect = nil
    end
    apply()
end

do
    local Lighting = game:GetService("Lighting")
    local effect = nil

    local function apply()
        if state.BloomOn then
            if not effect or not effect.Parent then
                effect = Instance.new("BloomEffect")
                effect.Name = randomName()
                effect.Parent = Lighting
            end
            effect.Enabled = true
            effect.Intensity = state.BloomIntensity
            effect.Size = state.BloomSize
            effect.Threshold = state.BloomThreshold
        elseif effect then
            effect:Destroy()
            effect = nil
        end
    end

    Module.begin("Bloom", "BloomOn", apply)
    createSlider("Intensity", "BloomIntensity", 0, 3, 0.1, apply)
    createSlider("Size", "BloomSize", 0, 56, 1, apply)
    createSlider("Threshold", "BloomThreshold", 0, 2, 0.05, apply)

    -- some games strip post effects from Lighting, so put it back if it disappears
    local lastCheck = 0
    trackConnection(RunService.Heartbeat:Connect(function()
        if not state.BloomOn then return end
        local now = os.clock()
        if now - lastCheck < 1 then return end
        lastCheck = now
        if not effect or not effect.Parent then apply() end
    end))

    Config.visualApplies[#Config.visualApplies + 1] = apply
    Config.cleanups[#Config.cleanups + 1] = function()
        if effect then effect:Destroy() end
        effect = nil
    end
    apply()
end

do
    local name = randomName()
    local bound = false
    local lastCFrame = nil

    local function step()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local cframe = camera.CFrame
        if cframe == lastCFrame then return end
        camera.CFrame = cframe * CFrame.new(0, 0, 0, 1, 0, 0, 0, state.StretchAmount / 100, 0, 0, 0, 1)
        lastCFrame = camera.CFrame
    end

    local function stop()
        if bound then
            pcall(function() RunService:UnbindFromRenderStep(name) end)
            bound = false
        end
        lastCFrame = nil
    end

    local function start()
        stop()
        bound = pcall(function()
            RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value + 1, step)
        end)
    end

    Module.begin("Stretched Resolution", "StretchOn", function(enabled)
        if enabled then start() else stop() end
    end)
    createSlider("Stretch (% height)", "StretchAmount", 40, 100, 1)

    if state.StretchOn then start() end
    Config.cleanups[#Config.cleanups + 1] = stop
end


createSection("Trail")
do
    local root, trail, att0, att1 = nil, nil, nil, nil

    local function rainbowSequence()
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 0.85, 1)),
            ColorSequenceKeypoint.new(0.25, Color3.fromHSV(0.25, 0.85, 1)),
            ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 0.85, 1)),
            ColorSequenceKeypoint.new(0.75, Color3.fromHSV(0.75, 0.85, 1)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 0.85, 1)),
        })
    end

    local function apply()
        if not (trail and att0 and att1) then return end
        att0.Position = Vector3.new(0, state.TrailWidth / 2, 0)
        att1.Position = Vector3.new(0, -state.TrailWidth / 2, 0)
        trail.Lifetime = state.TrailLength
        trail.Color = state.TrailRainbow and rainbowSequence() or ColorSequence.new(state.TrailColor)
    end

    local function destroyTrail()
        if trail then trail:Destroy() end
        trail, att0, att1, root = nil, nil, nil, nil
    end

    local function buildTrail(char)
        destroyTrail()
        root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
        if not root or not state.TrailOn then return end

        att0 = Instance.new("Attachment")
        att0.Name = randomName()
        att0.Parent = root

        att1 = Instance.new("Attachment")
        att1.Name = randomName()
        att1.Parent = root

        trail = Instance.new("Trail")
        trail.Name = randomName()
        trail.MinLength = 0
        trail.FaceCamera = true
        trail.Attachment0 = att0
        trail.Attachment1 = att1
        trail.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        trail.Parent = root
        apply()
    end

    local conn

    local function disable()
        if conn then conn:Disconnect(); conn = nil end
        destroyTrail()
    end

    local function enable()
        disable()
        local char = LocalPlayer.Character
        if char then task.spawn(buildTrail, char) end
        conn = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.spawn(buildTrail, newChar)
        end)
    end

    Module.begin("Trail", "TrailOn", function(enabled)
        if enabled then enable() else disable() end
    end)
    createToggle("Rainbow", "TrailRainbow", apply)
    createColorPicker("Color", "TrailColor", apply)
    createSlider("Width", "TrailWidth", 0.2, 3, 0.1, apply)
    createSlider("Length", "TrailLength", 0.1, 2, 0.05, apply)

    if state.TrailOn then enable() end
    Config.cleanups[#Config.cleanups + 1] = disable
end

createSection("Crosshair")
do
    local layer = Instance.new("Frame")
    layer.Name = randomName()
    layer.AnchorPoint = Vector2.new(0.5, 0.5)
    layer.Position = UDim2.fromScale(0.5, 0.5)
    layer.Size = UDim2.fromOffset(0, 0)
    layer.BackgroundTransparency = 1
    layer.ZIndex = 2
    layer.Visible = state.CrosshairOn
    layer.Parent = gui

    local function bar()
        local b = Instance.new("Frame")
        b.AnchorPoint = Vector2.new(0.5, 0.5)
        b.BorderSizePixel = 0
        b.ZIndex = 2
        b.Parent = layer
        local outline = newStroke(b, BLACK, 1)
        outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        return b, outline
    end

    local top, topOutline = bar()
    local bottom, bottomOutline = bar()
    local left, leftOutline = bar()
    local right, rightOutline = bar()
    local bars = {top, bottom, left, right}

    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromScale(0.5, 0.5)
    dot.BorderSizePixel = 0
    dot.ZIndex = 2
    dot.Parent = layer
    round(dot, 6)
    local dotOutline = newStroke(dot, BLACK, 1)
    dotOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual

    -- Big Yahu: star-of-david crosshair style, drawn as two overlapping triangles
    local starLines, starOutlines = {}, {}
    for i = 1, 6 do
        local b, bOutline = bar()
        starLines[i] = b
        starOutlines[i] = bOutline
    end

    local function trianglePoints(radius, pointDown)
        local base = pointDown and 90 or -90
        local pts = {}
        for i = 0, 2 do
            local a = rad(base + i * 120)
            pts[i + 1] = Vector2.new(math.cos(a) * radius, math.sin(a) * radius)
        end
        return pts
    end

    local function layoutStar(radius, thickness)
        local up = trianglePoints(radius, false)
        local down = trianglePoints(radius, true)
        local idx = 1
        for _, tri in ipairs({up, down}) do
            for e = 1, 3 do
                local p1, p2 = tri[e], tri[(e % 3) + 1]
                local dx, dy = p2.X - p1.X, p2.Y - p1.Y
                local line = starLines[idx]
                line.Size = UDim2.fromOffset(sqrt(dx * dx + dy * dy), thickness)
                line.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
                line.Rotation = deg(atan2(dy, dx))
                idx += 1
            end
        end
    end

    local outlines = {topOutline, bottomOutline, leftOutline, rightOutline, dotOutline}
    for i = 1, 6 do outlines[#outlines + 1] = starOutlines[i] end

    local function apply()
        local size, thickness, gap = state.CrosshairSize, state.CrosshairThickness, state.CrosshairGap
        local offset = gap + size / 2

        top.Size = UDim2.fromOffset(thickness, size)
        top.Position = UDim2.fromOffset(0, -offset)
        bottom.Size = UDim2.fromOffset(thickness, size)
        bottom.Position = UDim2.fromOffset(0, offset)
        left.Size = UDim2.fromOffset(size, thickness)
        left.Position = UDim2.fromOffset(-offset, 0)
        right.Size = UDim2.fromOffset(size, thickness)
        right.Position = UDim2.fromOffset(offset, 0)
        dot.Size = UDim2.fromOffset(thickness + 2, thickness + 2)

        local showCross = state.CrosshairStyle == "Cross" or state.CrosshairStyle == "Cross + Dot"
        local showDot = state.CrosshairStyle == "Dot" or state.CrosshairStyle == "Cross + Dot"
        local showStar = state.CrosshairStyle == "Big Yahu"

        if showStar then layoutStar(size * 1.1, maxn(thickness - 1, 1)) end

        for _, b in ipairs(bars) do b.BackgroundColor3 = state.CrosshairColor end
        dot.BackgroundColor3 = state.CrosshairColor
        for i = 1, 6 do starLines[i].BackgroundColor3 = state.CrosshairColor end
        for _, o in ipairs(outlines) do o.Enabled = state.CrosshairOutline end

        for _, b in ipairs(bars) do b.Visible = showCross end
        dot.Visible = showDot
        for i = 1, 6 do starLines[i].Visible = showStar end
    end

    -- crosshair spin: rotates the whole crosshair layer continuously while enabled
    local spinConn = nil
    local function setSpin(enabled)
        if enabled then
            if spinConn then return end
            spinConn = RunService.RenderStepped:Connect(function(dt)
                layer.Rotation = (layer.Rotation + state.CrosshairSpinSpeed * dt) % 360
            end)
        else
            if spinConn then spinConn:Disconnect(); spinConn = nil end
            layer.Rotation = 0
        end
    end

    Module.begin("Crosshair", "CrosshairOn", function(enabled)
        layer.Visible = enabled
    end)
    createCycle("Style", "CrosshairStyle", {"Cross", "Dot", "Cross + Dot", "Big Yahu"}, apply)
    createColorPicker("Color", "CrosshairColor", apply)
    createSlider("Size", "CrosshairSize", 2, 30, 1, apply)
    createSlider("Thickness", "CrosshairThickness", 1, 6, 1, apply)
    createSlider("Gap", "CrosshairGap", 0, 20, 1, apply)
    createToggle("Outline", "CrosshairOutline", apply)
    createToggle("Spin", "CrosshairSpin", setSpin)
    createSlider("Spin Speed", "CrosshairSpinSpeed", 10, 1080, 10)

    apply()
    if state.CrosshairSpin then setSpin(true) end
    Config.cleanups[#Config.cleanups + 1] = function()
        setSpin(false)
        layer:Destroy()
    end
end

createSection("Viewmodel");
(function()
    local bindName = randomName()
    local bound = false
    local savedFov = nil
    local FIRST_PERSON_RANGE = 4

    local function restoreFov()
        local camera = workspace.CurrentCamera
        if savedFov and camera then camera.FieldOfView = savedFov end
        savedFov = nil
    end

    local function step()
        local camera = workspace.CurrentCamera
        if not camera then return end

        if state.ViewFOVOn then
            if not savedFov then savedFov = camera.FieldOfView end
            if camera.FieldOfView ~= state.ViewFOV then camera.FieldOfView = state.ViewFOV end
        elseif savedFov then
            restoreFov()
        end

        if not state.ViewmodelOn then return end
        local character = LocalPlayer.Character
        local head = character and character:FindFirstChild("Head")
        if not head or (camera.CFrame.Position - head.Position).Magnitude >= FIRST_PERSON_RANGE then return end

        -- shifted in camera space, so the offset follows where you look
        local offset = CFrame.new(state.ViewX, state.ViewY, state.ViewZ)
        local cameraCFrame = camera.CFrame
        for _, child in ipairs(camera:GetChildren()) do
            if child:IsA("Model") and not child:FindFirstChildOfClass("Humanoid") then
                child:PivotTo(cameraCFrame * offset * cameraCFrame:ToObjectSpace(child:GetPivot()))
            end
        end
    end

    local function stop()
        if bound then
            pcall(function() RunService:UnbindFromRenderStep(bindName) end)
            bound = false
        end
        restoreFov()
    end

    local function start()
        if bound then return end
        bound = pcall(function()
            RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value + 3, step)
        end)
    end

    Module.begin("Custom FOV", "ViewFOVOn", function(enabled)
        if not enabled then restoreFov() end
    end)
    createSlider("Field of View", "ViewFOV", 30, 120, 1)

    Module.begin("Viewmodel Offset", "ViewmodelOn")
    createSlider("Horizontal", "ViewX", -3, 3, 0.05)
    createSlider("Vertical", "ViewY", -3, 3, 0.05)
    createSlider("Depth", "ViewZ", -3, 3, 0.05)
    Module.finish()

    start()
    Config.cleanups[#Config.cleanups + 1] = stop
end)()

createSection("Bullet Effects")
Module.begin("Bullet Tracers", "BulletTracers")
createColorPicker("Tracer Color", "BulletTracerColor")
createSlider("Lifetime (seconds)", "BulletTracerLifetime", 0.2, 5, 0.1)
createSlider("Opacity (%)", "BulletTracerOpacity", 10, 100, 5)
createToggle("Textured", "BulletTracerTexture")
Config.texturePicker("Texture", "BulletTracerTexturePreset", Config.textureOptions)
createSlider("Beam Width", "BulletTracerWidth", 0.1, 2, 0.05)
createToggle("Scroll Texture", "BulletTracerTextureScroll")

Module.begin("Muzzle Flash", "MuzzleFlash")
createColorPicker("Flash Color", "MuzzleFlashColor")
createSlider("Flash Size", "MuzzleFlashSize", 0.5, 6, 0.5)

Module.begin("Shot Sound", "ShotSoundOverride")
createCycle("Sound", "ShotSoundPreset", Config.shotSoundOptions)
createSlider("Volume", "ShotSoundVolume", 0, 2, 0.1)

Module.finish()

createSection("Hit Effects")
do
    local FIRE_WINDOW = 0.6 -- seconds after a click during which health loss on another player counts as our hit, uncalibrated
    local MAX_RANGE = 1000
    local AIM_TOLERANCE = 160 -- pixels from the reticle; rules out a teammate's hit landing on someone off to the side
    local MAX_PARTICLES = 160

    local watchers, playerConns, spawned, flashes = {}, {}, {}, {}
    local hudGui, marker, inputConn = nil, nil, nil
    local lastFire = 0

    -- private screen layer for the marker, sounds and flashes, kept apart from the menu
    local function ensureHud()
        if hudGui and hudGui.Parent then return hudGui end
        hudGui = Instance.new("ScreenGui")
        hudGui.Name = randomName()
        hudGui.ResetOnSpawn = false
        hudGui.IgnoreGuiInset = true
        hudGui.DisplayOrder = 2
        hudGui.Parent = getGuiParent()
        return hudGui
    end

    local function expire(inst, seconds)
        spawned[inst] = true
        task.delay(seconds, function()
            spawned[inst] = nil
            pcall(function() inst:Destroy() end)
        end)
    end

    -- hit effects are plain GUI objects in the private overlay, positioned by projecting world points,
    -- so nothing is ever parented into the workspace, the camera or a character
    local particles, loopConn = {}, nil

    local function project(position)
        local camera = workspace.CurrentCamera
        if not camera then return nil end
        local point = camera:WorldToViewportPoint(position)
        if point.Z <= 0 then return nil end
        return Vector2.new(point.X, point.Y), point.Z
    end

    local function pixelsPerStud(depth)
        local camera = workspace.CurrentCamera
        return camera.ViewportSize.Y / (2 * depth * math.tan(rad(camera.FieldOfView) / 2))
    end

    local function stepFx(dt)
        local now = os.clock()
        for i = #particles, 1, -1 do
            local particle = particles[i]
            local age = now - particle.born
            if age >= particle.life or not particle.gui.Parent then
                pcall(function() particle.gui:Destroy() end)
                table.remove(particles, i)
            else
                particle.update(particle, age / particle.life, dt)
            end
        end
        if #particles == 0 and loopConn then
            loopConn:Disconnect()
            loopConn = nil
        end
    end

    local function addParticle(particle)
        particle.born = os.clock()
        if #particles >= MAX_PARTICLES then
            local oldest = table.remove(particles, 1)
            pcall(function() oldest.gui:Destroy() end)
        end
        particles[#particles + 1] = particle
        if not loopConn then loopConn = RunService.RenderStepped:Connect(stepFx) end
    end

    local function showMarker(killed)
        if marker then pcall(function() marker:Destroy() end) end
        local size = state.HitMarkerSize
        local duration = state.HitMarkerTime
        local color = killed and state.HitMarkerKillColor or state.HitMarkerColor

        local holder = Instance.new("Frame")
        holder.Name = randomName()
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromOffset(size * 3, size * 3)
        holder.BackgroundTransparency = 1
        holder.Parent = ensureHud()
        marker = holder

        if state.HitMarkerStyle == "Dot" then
            local dot = Instance.new("Frame")
            dot.AnchorPoint = Vector2.new(0.5, 0.5)
            dot.Position = UDim2.fromScale(0.5, 0.5)
            dot.Size = UDim2.fromOffset(size * 0.6, size * 0.6)
            dot.BackgroundColor3 = color
            dot.BorderSizePixel = 0
            dot.Parent = holder
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = dot
            tween(dot, {BackgroundTransparency = 1, Size = UDim2.fromOffset(size * 1.4, size * 1.4)}, duration)
        else
            local angles = state.HitMarkerStyle == "X" and {45, 135, 225, 315} or {0, 90, 180, 270}
            for _, angle in ipairs(angles) do
                local direction = Vector2.new(math.cos(rad(angle)), math.sin(rad(angle)))
                local tick = Instance.new("Frame")
                tick.AnchorPoint = Vector2.new(0.5, 0.5)
                tick.Size = UDim2.fromOffset(size * 0.5, 2)
                tick.Rotation = angle
                tick.BackgroundColor3 = color
                tick.BorderSizePixel = 0
                tick.Position = UDim2.new(0.5, direction.X * size * 0.55, 0.5, direction.Y * size * 0.55)
                tick.Parent = holder
                tween(tick, {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, direction.X * size * 0.9, 0.5, direction.Y * size * 0.9),
                }, duration)
            end
        end

        task.delay(duration + 0.05, function()
            if marker == holder then marker = nil end
            pcall(function() holder:Destroy() end)
        end)
    end

    local function showDamage(position, damage, killed)
        local origin = position + Vector3.new(math.random(-15, 15) / 10, 1, math.random(-15, 15) / 10)

        local label = Instance.new("TextLabel")
        label.Name = randomName()
        label.AnchorPoint = Vector2.new(0.5, 0.5)
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromOffset(140, 44)
        label.Font = Enum.Font.GothamBold
        label.TextSize = state.DamageNumberSize
        label.TextColor3 = killed and state.HitMarkerKillColor or state.DamageNumberColor
        label.TextStrokeTransparency = 0.2
        label.Text = tostring(floor(damage + 0.5))
        label.Visible = false
        label.Parent = ensureHud()

        addParticle({
            gui = label,
            life = 0.9,
            update = function(_, t)
                local screen = project(origin + Vector3.new(0, 3 * t, 0))
                label.Visible = screen ~= nil
                if not screen then return end
                label.Position = UDim2.fromOffset(screen.X, screen.Y)
                label.TextTransparency = t * t
                label.TextStrokeTransparency = 0.2 + 0.8 * t
            end,
        })
    end

    local function soundIdOf(name)
        for _, entry in ipairs(Config.shotSounds) do
            if entry.name == name then return entry.id end
        end
        return nil
    end

    local function playSound(name)
        local id = soundIdOf(name)
        if not id then return end
        local sound = Instance.new("Sound")
        sound.Name = randomName()
        sound.SoundId = id
        sound.Volume = state.HitSoundVolume
        sound.Parent = ensureHud()
        sound:Play()
        expire(sound, 3)
    end

    -- particle burst textured with one of the wrap textures, so the pizza decal can explode out of a hit
    local function randomDirection()
        local z = math.random() * 2 - 1
        local angle = math.random() * math.pi * 2
        local radius = math.sqrt(1 - z * z)
        return Vector3.new(radius * math.cos(angle), z, radius * math.sin(angle))
    end

    local function burst(position, textureName, color, amount, size)
        local texture = Config.wrapTexture and Config.wrapTexture(textureName)
        local camera = workspace.CurrentCamera
        if not camera then return end

        for _ = 1, amount do
            -- a paper-thin wedge is a real triangle, and its textures are clipped to that shape
            local width = size * (0.12 + math.random() * 0.28)
            local height = size * (0.12 + math.random() * 0.28)

            local piece = Instance.new("WedgePart")
            piece.Name = randomName()
            piece.Anchored = true
            piece.CanCollide = false
            piece.CanQuery = false
            piece.CanTouch = false
            piece.CastShadow = false
            piece.Material = Enum.Material.Neon
            piece.Color = color
            piece.Size = Vector3.new(0.05, height, width)

            local layers = {}
            if texture then
                piece.Transparency = 1
                -- the tile is several times the shard, so each one shows a different patch
                local tile = maxn(width, height) * (3.5 + math.random() * 2)
                local offsetU, offsetV = math.random() * tile, math.random() * tile
                for _, face in ipairs({Enum.NormalId.Left, Enum.NormalId.Right}) do
                    local layer = Instance.new("Texture")
                    layer.Name = randomName()
                    layer.Face = face
                    layer.Texture = texture
                    layer.Color3 = color
                    layer.StudsPerTileU = tile
                    layer.StudsPerTileV = tile
                    layer.OffsetStudsU = offsetU
                    layer.OffsetStudsV = offsetV
                    layer.Parent = piece
                    layers[#layers + 1] = layer
                end
            end

            local velocity = randomDirection() * (8 + math.random() * 10)
            local current = position
            local rotation = CFrame.Angles(math.random() * 6.28, math.random() * 6.28, math.random() * 6.28)
            local spin = randomDirection() * (6 + math.random() * 8)
            piece.CFrame = CFrame.new(current) * rotation
            piece.Parent = camera
            expire(piece, 1.5)

            addParticle({
                gui = piece,
                life = 0.7 + math.random() * 0.5,
                update = function(_, t, dt)
                    velocity *= math.max(0, 1 - 3 * dt)
                    velocity -= Vector3.new(0, 14 * dt, 0)
                    current += velocity * dt
                    rotation *= CFrame.Angles(spin.X * dt, spin.Y * dt, spin.Z * dt)
                    piece.CFrame = CFrame.new(current) * rotation
                    if texture then
                        for _, layer in ipairs(layers) do layer.Transparency = t * t end
                    else
                        piece.Transparency = t * t
                    end
                end,
            })
        end
    end

    local function flash(character)
        local old = flashes[character]
        if old then pcall(function() old:Destroy() end) end

        local duration = state.HitFlashTime
        local hl = Instance.new("Highlight")
        hl.Name = randomName()
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor = state.HitFlashColor
        hl.OutlineColor = state.HitFlashColor
        hl.FillTransparency = 0.3
        hl.OutlineTransparency = 0
        hl.Adornee = character
        hl.Parent = ensureHud()
        flashes[character] = hl

        tween(hl, {FillTransparency = 1, OutlineTransparency = 1}, duration)
        task.delay(duration + 0.05, function()
            if flashes[character] == hl then flashes[character] = nil end
            pcall(function() hl:Destroy() end)
        end)
    end

    -- every enabled effect for one hit; character is nil for the preview button
    local function play(position, killed)
        if killed and state.KillSound then
            playSound(state.KillSoundPreset)
        elseif state.HitSound then
            playSound(state.HitSoundPreset)
        end
        if killed and state.KillEffect then
            burst(position, state.KillEffectTexture, state.KillBurstColor, state.KillBurstAmount, state.KillBurstSize)
        elseif state.HitBurst then
            burst(position, state.HitBurstTexture, state.HitBurstColor, state.HitBurstAmount, state.HitBurstSize)
        end
    end

    local function pressed()
        local ok, down = pcall(function()
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end)
        return ok and down
    end

    -- health loss on another player right after we fired is treated as our hit; it is a client-side
    -- guess, so it also checks the target was actually near our reticle, not just damaged while we
    -- happened to be clicking -- otherwise a teammate's hit on someone off-screen gets credited to us
    local function onDamage(character, damage, killed)
        if not (state.HitSound or state.KillSound or state.HitBurst or state.KillEffect) then return end
        if not (os.clock() - lastFire < FIRE_WINDOW or pressed()) then return end

        local part = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
        if not part then return end
        local camera = workspace.CurrentCamera
        if camera and (camera.CFrame.Position - part.Position).Magnitude > MAX_RANGE then return end

        local screen = project(part.Position)
        if not screen then return end
        if (screen - aimCenter()).Magnitude > AIM_TOLERANCE then return end

        play(part.Position, killed)
    end

    local function watch(character)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid or watchers[humanoid] then return end

        local last = humanoid.Health
        watchers[humanoid] = humanoid.HealthChanged:Connect(function(health)
            local damage = last - health
            local wasAlive = last > 0
            last = health
            if damage < 0.5 or not wasAlive then return end
            pcall(onDamage, character, damage, health <= 0)
        end)
        humanoid.Destroying:Connect(function() watchers[humanoid] = nil end)
    end

    local function hookPlayer(player)
        if player == LocalPlayer then return end
        if player.Character then task.spawn(watch, player.Character) end
        playerConns[#playerConns + 1] = player.CharacterAdded:Connect(function(character)
            task.spawn(watch, character)
        end)
    end

    inputConn = UserInputService.InputBegan:Connect(function(input)
        if isPointerBegin(input) then lastFire = os.clock() end
    end)
    for _, player in ipairs(Players:GetPlayers()) do hookPlayer(player) end
    playerConns[#playerConns + 1] = Players.PlayerAdded:Connect(hookPlayer)

    -- plays every enabled effect in front of the camera so each setting can be tuned without a target
    local function preview()
        for i = #particles, 1, -1 do
            local particle = table.remove(particles, i)
            pcall(function() particle.gui:Destroy() end)
        end

        local killed = state.KillEffect
        -- first use of a texture has to download it, so wait instead of showing solid shards
        if Config.loadWrapTexture then
            Config.loadWrapTexture(killed and state.KillEffectTexture or state.HitBurstTexture)
        end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local position = camera.CFrame.Position + camera.CFrame.LookVector * 14
        play(position, killed)
    end

    Module.begin("Hit Sound", "HitSound")
    createCycle("Sound", "HitSoundPreset", Config.shotSoundOptions)
    createSlider("Volume", "HitSoundVolume", 0, 2, 0.1)

    Module.begin("Kill Sound", "KillSound")
    createCycle("Sound", "KillSoundPreset", Config.shotSoundOptions)

    Module.begin("Hit Pop", "HitBurst")
    Config.texturePicker("Texture", "HitBurstTexture", Config.particleOptions)
    createColorPicker("Color", "HitBurstColor")
    createSlider("Particles", "HitBurstAmount", 3, 40, 1)
    createSlider("Particle Size", "HitBurstSize", 0.3, 4, 0.1)

    Module.begin("Kill Explosion", "KillEffect")
    Config.texturePicker("Texture", "KillEffectTexture", Config.particleOptions)
    createColorPicker("Color", "KillBurstColor")
    createSlider("Particles", "KillBurstAmount", 5, 100, 5)
    createSlider("Particle Size", "KillBurstSize", 0.3, 6, 0.1)
    Module.finish()

    do
        local row = createRow("Preview effects", 32)
        local button = createRowButton(row, "TEST", 84)
        addHover(button, function() return THEME.Button end)
        button.MouseButton1Click:Connect(preview)
    end

    Config.cleanups[#Config.cleanups + 1] = function()
        if inputConn then inputConn:Disconnect() end
        inputConn = nil
        for _, conn in ipairs(playerConns) do conn:Disconnect() end
        table.clear(playerConns)
        for humanoid, conn in pairs(watchers) do
            conn:Disconnect()
            watchers[humanoid] = nil
        end
        for inst in pairs(spawned) do pcall(function() inst:Destroy() end) end
        table.clear(spawned)
        for _, hl in pairs(flashes) do pcall(function() hl:Destroy() end) end
        table.clear(flashes)
        if hudGui then pcall(function() hudGui:Destroy() end) end
        if loopConn then loopConn:Disconnect() end
        loopConn = nil
        table.clear(particles)
        hudGui, marker = nil, nil
    end
end

createSection("Weapon");
-- wrapped as its own closure (not a bare do/end) so its locals get an independent 200-local
-- budget instead of counting against the main chunk's -- this module alone has dozens of them
(function()
    local MAX_PARTS = 16
    local MAX_HIGHLIGHTS = 24
    local SYNC_INTERVAL = 0.35
    -- a real first-person viewmodel always sits right in front of the camera; a holstered second
    -- weapon or a stale leftover model left parented under the camera does not track this closely
    local VIEWMODEL_RANGE = 8
    local FIRST_PERSON_RANGE = 4
    -- tiny safety margin over the real part's size so there's no z-fighting with the real
    -- material it's welded directly on top of and hiding
    local SHELL_PAD = Vector3.new(0.06, 0.06, 0.06)

    -- the game keeps its camera-attached viewmodel object alive even in third person (for ADS
    -- math, a held-weapon preview, etc.), so only trust camera-proximity as "this is the held gun"
    -- while actually in first person; in third person the real gun is the Tool on the character
    local function isFirstPerson(character, camera)
        local head = character and character:FindFirstChild("Head")
        return camera ~= nil and head ~= nil and (camera.CFrame.Position - head.Position).Magnitude < FIRST_PERSON_RANGE
    end
    local SKY_FACES = {"SkyboxBk", "SkyboxFt", "SkyboxUp", "SkyboxLf", "SkyboxRt", "SkyboxDn"}
    local NORMAL_IDS = {
        Enum.NormalId.Top, Enum.NormalId.Bottom, Enum.NormalId.Front,
        Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right,
    }
    -- viewmodel rigs ship arms and sleeves next to the gun, only the gun should be skinned
    local BODY_WORDS = {"arm", "hand", "sleeve", "glove", "torso", "head", "leg", "humanoidrootpart"}

    local highlights, wraps, textureCache = {}, {}, {}
    local pending, warming = {}, true
    local heartbeat, statusLabel = nil, nil
    local content, contentKey, wrapSig = nil, nil, nil
    local loadToken, syncClock, scroll = 0, 0, 0

    local function setStatus(text)
        if statusLabel then statusLabel.Text = text end
    end

    local function fetchObjects(assetId)
        local url = "rbxassetid://" .. assetId
        local ok, result = pcall(function() return game:GetObjects(url) end)
        if ok and type(result) == "table" and #result > 0 then return result end
        if type(getobjects) == "function" then
            ok, result = pcall(getobjects, url)
            if ok and type(result) == "table" and #result > 0 then return result end
        end
        return nil
    end

    local function textureOf(inst)
        local ok, value = pcall(function()
            if inst:IsA("Decal") or inst:IsA("Texture") then return inst.Texture end
            if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then return inst.Image end
            if inst:IsA("SpecialMesh") then return inst.TextureId end
            if inst:IsA("MeshPart") then return inst.TextureID end
            if inst:IsA("SurfaceAppearance") or inst:IsA("MaterialVariant") then return inst.ColorMap end
            return nil
        end)
        if ok and type(value) == "string" and value ~= "" then return value end
        return nil
    end

    local CACHE_FILE = Config.folder .. "/wrapcache.json"
    local contentService = game:GetService("ContentProvider")

    -- resolved texture ids survive between sessions, so GetObjects only ever runs once per wrap
    local function loadDiskCache()
        if not Config.hasFS() then return end
        pcall(function()
            if not isfile(CACHE_FILE) then return end
            local data = Config.http:JSONDecode(readfile(CACHE_FILE))
            if type(data) ~= "table" then return end
            for key, value in pairs(data) do
                if type(key) == "string" and type(value) == "string" and value ~= "" then
                    textureCache[key] = value
                end
            end
        end)
    end

    local function saveDiskCache()
        if not Config.hasFS() then return end
        pcall(function()
            Config.ensureFolders()
            writefile(CACHE_FILE, Config.http:JSONEncode(textureCache))
        end)
    end

    local function preloadContent(value)
        pcall(function() contentService:PreloadAsync({value}) end)
    end

    local function resolveContent(entry)
        local key = entry.model or entry.id
        if textureCache[key] then return textureCache[key] end
        while pending[key] do task.wait() end
        if textureCache[key] then return textureCache[key] end
        pending[key] = true

        local found = nil
        local objects = fetchObjects(key)
        if objects then
            for _, root in ipairs(objects) do
                local sky = root:IsA("Sky") and root or root:FindFirstChildWhichIsA("Sky", true)
                if sky then
                    for _, face in ipairs(SKY_FACES) do
                        if sky[face] ~= "" then
                            found = sky[face]
                            break
                        end
                    end
                end
                if not found then
                    found = textureOf(root)
                    if not found then
                        for _, descendant in ipairs(root:GetDescendants()) do
                            found = textureOf(descendant)
                            if found then break end
                        end
                    end
                end
                if found then break end
            end
            for _, root in ipairs(objects) do pcall(function() root:Destroy() end) end
        end

        local fromAsset = found ~= nil
        if not found and entry.id then found = "rbxassetid://" .. entry.id end
        if found then
            textureCache[key] = found
            -- the raw-id fallback stays in memory only, a transient failure must not be saved
            if fromAsset then saveDiskCache() end
        end
        pending[key] = nil
        return found
    end

    -- shared with the tracers and hit effects, which pick their textures from the same wrap list
    function Config.wrapTexture(name)
        for _, entry in ipairs(Config.wraps) do
            if entry.name == name then
                local cached = textureCache[entry.model or entry.id]
                if not cached then task.spawn(resolveContent, entry) end
                return cached
            end
        end
        return nil
    end

    -- yields until the texture id is resolved
    function Config.loadWrapTexture(name)
        for _, entry in ipairs(Config.wraps) do
            if entry.name == name then
                local texture = resolveContent(entry)
                if texture then preloadContent(texture) end
                return texture
            end
        end
        return nil
    end

    local function currentEntry()
        if state.WeaponWrapPreset == "Custom" then
            if state.WrapCustomId == "" then return nil end
            return {id = state.WrapCustomId}
        end
        for _, entry in ipairs(Config.wraps) do
            if entry.name == state.WeaponWrapPreset then return entry end
        end
        return nil
    end

    local function skipPart(part, viewmodel)
        if part.Transparency >= 0.95 then return true end
        local lowered = part.Name:lower()
        if lowered:find("hitbox", 1, true) then return true end
        if viewmodel then
            for _, word in ipairs(BODY_WORDS) do
                if lowered:find(word, 1, true) then return true end
            end
        end
        return false
    end

    local function collectParts()
        local parts = {}
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool then
            for _, descendant in ipairs(tool:GetDescendants()) do
                if descendant:IsA("BasePart") and not skipPart(descendant, false) then
                    parts[#parts + 1] = descendant
                    if #parts >= MAX_PARTS then return parts end
                end
            end
        end

        local camera = workspace.CurrentCamera
        if state.WeaponViewmodel and camera and isFirstPerson(character, camera) then
            -- go by proximity to the camera rather than requiring a Model wrapper: a muzzle
            -- device/sight/etc. may be a loose part not nested in the gun's Model, and this also
            -- keeps a holstered second weapon or a stale leftover parented under the camera out
            local camPos = camera.CFrame.Position
            for _, descendant in ipairs(camera:GetDescendants()) do
                if descendant:IsA("BasePart") and not skipPart(descendant, true)
                    and (descendant.Position - camPos).Magnitude < VIEWMODEL_RANGE then
                    parts[#parts + 1] = descendant
                    if #parts >= MAX_PARTS then return parts end
                end
            end
        end
        return parts
    end

    local function styleHighlight(hl)
        hl.OutlineColor = state.WeaponOutlineColor
        hl.OutlineTransparency = state.WeaponOutline and 0 or 1
        hl.FillColor = state.WeaponFillColor
        hl.FillTransparency = state.WeaponFill and (1 - state.WeaponFillOpacity / 100) or 1
    end

    local function syncHighlights(parts)
        local want, count = {}, 0
        if state.WeaponChams then
            for _, part in ipairs(parts) do
                if count >= MAX_HIGHLIGHTS then break end
                want[part] = true
                count += 1
            end
        end

        for part, hl in pairs(highlights) do
            if not want[part] or not part.Parent or not hl.Parent then
                hl:Destroy()
                highlights[part] = nil
            end
        end

        for part in pairs(want) do
            local hl = highlights[part]
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = randomName()
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = part
                hl.Parent = gui
                highlights[part] = hl
            end
            styleHighlight(hl)
        end
    end

    local function makeShell(part)
        local ok, shell = pcall(function() return part:Clone() end)
        if not ok or not shell then return nil end
        shell:ClearAllChildren()
        -- without its SpecialMesh a mesh-based gun part would be skinned as a plain block
        local mesh = part:FindFirstChildWhichIsA("DataModelMesh")
        if mesh then
            local copy = mesh:Clone()
            copy:ClearAllChildren()
            copy.Parent = shell
        end
        shell.Name = randomName()
        shell.Anchored = false
        shell.Massless = true
        shell.CanCollide = false
        shell.CanQuery = false
        shell.CanTouch = false
        shell.CastShadow = false
        shell.CFrame = part.CFrame
        shell.Parent = workspace

        -- rigidly welded to the real part: the engine keeps it perfectly aligned every physics
        -- step with zero script involvement, so it cannot drift, lag or jitter behind it, ever -
        -- this is the exact same mechanism Roblox uses to attach hats/accessories to a rig
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = shell
        weld.Part1 = part
        weld.Parent = shell

        return shell
    end

    local function styleTexture(texture)
        texture.Texture = content
        texture.Transparency = 1 - state.WeaponWrapOpacity / 100
        texture.Color3 = state.WeaponWrapTint
        texture.StudsPerTileU = state.WeaponWrapScale
        texture.StudsPerTileV = state.WeaponWrapScale
    end

    -- pure styling changes (color/opacity/scale) only need to repaint what already exists;
    -- re-running collectParts()/refresh() on every slider-drag tick is the expensive path, so
    -- only the controls that change WHICH parts are included go through apply() below
    local function restyle()
        for _, hl in pairs(highlights) do styleHighlight(hl) end
        for _, entry in pairs(wraps) do
            for _, texture in ipairs(entry.textures) do styleTexture(texture) end
            entry.hidden = false
        end
    end

    local function clearWrap(part)
        local entry = wraps[part]
        if entry then
            pcall(function() entry.shell:Destroy() end)
            if part.Parent then pcall(function() part.LocalTransparencyModifier = 0 end) end
        end
        wraps[part] = nil
    end

    local function syncWraps(parts)
        local want, any = {}, false
        if state.WeaponWrap and content then
            for _, part in ipairs(parts) do
                want[part] = true
                any = true
            end
        end

        for part in pairs(wraps) do
            if not want[part] or not part.Parent then clearWrap(part) end
        end
        if not any then
            wrapSig = nil
            return
        end

        local sig = table.concat({content, state.WeaponWrapOpacity, state.WeaponWrapScale, tostring(state.WeaponWrapTint)}, "|")
        local restyle = sig ~= wrapSig
        wrapSig = sig

        for part in pairs(want) do
            local entry = wraps[part]
            if not entry then
                local shell = makeShell(part)
                if shell then
                    local textures = {}
                    for _, face in ipairs(NORMAL_IDS) do
                        local texture = Instance.new("Texture")
                        texture.Name = randomName()
                        texture.Face = face
                        styleTexture(texture)
                        texture.Parent = shell
                        textures[#textures + 1] = texture
                    end
                    wraps[part] = {shell = shell, textures = textures}
                end
            elseif restyle then
                for _, texture in ipairs(entry.textures) do styleTexture(texture) end
                entry.hidden = false
            end
        end
    end

    local function refresh()
        local parts = (state.WeaponChams or state.WeaponWrap) and collectParts() or {}
        syncHighlights(parts)
        syncWraps(parts)
    end

    -- one table instead of several locals: this script is close to the local register limit
    local Follow = {name = randomName(), tool = nil, parts = 0, fastUntil = 0}

    -- true when a tool or viewmodel was added, removed or gained parts since the last frame
    function Follow.changed()
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        local parts = tool and #tool:GetDescendants() or 0
        local camera = workspace.CurrentCamera
        if state.WeaponViewmodel and camera and isFirstPerson(character, camera) then
            local camPos = camera.CFrame.Position
            for _, descendant in ipairs(camera:GetDescendants()) do
                if descendant:IsA("BasePart") and (descendant.Position - camPos).Magnitude < VIEWMODEL_RANGE then
                    parts += 1
                end
            end
        end
        if tool == Follow.tool and parts == Follow.parts then return false end
        Follow.tool, Follow.parts = tool, parts
        return true
    end

    local function step(dt)
        if state.WeaponChams and state.WeaponRainbow then
            local color = Color3.fromHSV((os.clock() * 0.3) % 1, 0.8, 1)
            for _, hl in pairs(highlights) do hl.OutlineColor = color end
        end

        if state.WeaponWrap and state.WeaponWrapAnimate and content then
            scroll = (scroll + dt * state.WeaponWrapSpeed * 0.2) % state.WeaponWrapScale
            for _, entry in pairs(wraps) do
                for _, texture in ipairs(entry.textures) do
                    texture.OffsetStudsU = scroll
                    texture.OffsetStudsV = scroll * 0.6
                end
            end
        end

        -- the shell is rigidly welded to the real part (WeldConstraint), so position/rotation
        -- need no script involvement at all, ever; only size and visibility bookkeeping happens
        -- here, for guns that change size/transparency on reload or similar animations
        for part, entry in pairs(wraps) do
            if part.Parent then
                local shell = entry.shell
                local wantSize = part.Size + SHELL_PAD
                if shell.Size ~= wantSize then shell.Size = wantSize end
                local hidden = part.Transparency >= 0.95
                local transparency = hidden and 1 or part.Transparency
                if shell.Transparency ~= transparency then shell.Transparency = transparency end
                if hidden ~= (entry.hidden or false) then
                    entry.hidden = hidden
                    for _, texture in ipairs(entry.textures) do
                        texture.Transparency = hidden and 1 or 1 - state.WeaponWrapOpacity / 100
                    end
                end
                -- hide the real part: the shell is the only thing meant to be seen now
                if part.LocalTransparencyModifier < 1 then
                    part.LocalTransparencyModifier = 1
                end
            end
        end

        -- equip animations reveal parts over several frames, so keep rescanning briefly after a change
        if Follow.changed() then Follow.fastUntil = os.clock() + 0.75 end
        syncClock += dt
        if syncClock >= SYNC_INTERVAL or os.clock() < Follow.fastUntil then
            syncClock = 0
            refresh()
        end
    end

    local function loadContent()
        local entry = currentEntry()
        if not entry then
            loadToken += 1
            content, contentKey = nil, nil
            setStatus("Wrap: enter an asset ID")
            return
        end

        local key = entry.model or entry.id
        if contentKey == key and content then
            setStatus("Wrap: " .. state.WeaponWrapPreset)
            return
        end

        loadToken += 1
        local mine = loadToken
        setStatus("Loading " .. state.WeaponWrapPreset .. "...")
        task.spawn(function()
            local resolved = resolveContent(entry)
            if resolved then preloadContent(resolved) end
            if mine ~= loadToken then return end
            if not resolved then
                setStatus("Could not load wrap " .. key)
                return
            end
            content, contentKey = resolved, key
            setStatus("Wrap: " .. state.WeaponWrapPreset)
            refresh()
        end)
    end

    local function apply()
        if state.WeaponWrap then loadContent() end
        if state.WeaponChams or state.WeaponWrap then
            if not heartbeat then
                heartbeat = RunService.RenderStepped:Connect(step)
            end
        elseif heartbeat then
            heartbeat:Disconnect()
            heartbeat = nil
        end
        refresh()
    end

    loadDiskCache()
    -- warm every wrap in the background, selected one first, so switching never waits on the network
    task.spawn(function()
        local current = currentEntry()
        local currentKey = current and (current.model or current.id)
        local queue = {}
        if current then queue[1] = current end
        for _, entry in ipairs(Config.wraps) do
            if (entry.model or entry.id) ~= currentKey then queue[#queue + 1] = entry end
        end
        for index, entry in ipairs(queue) do
            if not warming then return end
            local value = resolveContent(entry)
            if value then preloadContent(value) end
            task.wait(index == 1 and 2 or 0.4)
        end
    end)

    Module.begin("Weapon Chams", "WeaponChams", apply)
    createToggle("Outline", "WeaponOutline", restyle)
    createColorPicker("Outline Color", "WeaponOutlineColor", restyle)
    createToggle("Rainbow Outline", "WeaponRainbow", restyle)
    createToggle("Fill", "WeaponFill", restyle)
    createColorPicker("Fill Color", "WeaponFillColor", restyle)
    createSlider("Fill Opacity (%)", "WeaponFillOpacity", 5, 100, 5, restyle)
    createToggle("Include Viewmodel", "WeaponViewmodel", apply)

    Module.begin("Weapon Wrap", "WeaponWrap", apply)
    Config.texturePicker("Texture", "WeaponWrapPreset", Config.textureOptions, apply)
    do
        local _, label = createRow("Wrap: " .. state.WeaponWrapPreset, 26)
        statusLabel = label
    end
    createSlider("Opacity (%)", "WeaponWrapOpacity", 5, 100, 5, restyle)
    createSlider("Tile Size (studs)", "WeaponWrapScale", 1, 20, 1, restyle)
    createColorPicker("Tint", "WeaponWrapTint", restyle)
    createToggle("Animate", "WeaponWrapAnimate", restyle)
    createSlider("Scroll Speed", "WeaponWrapSpeed", 1, 30, 1)
    Module.finish()

    Config.visualApplies[#Config.visualApplies + 1] = apply
    Config.cleanups[#Config.cleanups + 1] = function()
        warming = false
        loadToken += 1
        if heartbeat then heartbeat:Disconnect() end
        heartbeat = nil
        for part, hl in pairs(highlights) do
            hl:Destroy()
            highlights[part] = nil
        end
        for part in pairs(wraps) do clearWrap(part) end
        wrapSig = nil
    end
    apply()
end)()

--// Spectate tab
currentPage = spectatePage

local addPlayerRow, removePlayerRow
local thumbCache = {}
do
createSection("Players")

local searchBox = Instance.new("TextBox")
searchBox.Position = UDim2.fromOffset(8, 5)
searchBox.Size = UDim2.new(1, -16, 0, 22)
searchBox.BackgroundColor3 = THEME.Button
searchBox.BorderSizePixel = 0
searchBox.Font = Enum.Font.GothamMedium
searchBox.TextSize = 12
searchBox.TextColor3 = THEME.Text
searchBox.PlaceholderText = "Search players..."
searchBox.PlaceholderColor3 = THEME.Dim
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.TextXAlignment = Enum.TextXAlignment.Left
round(searchBox, 3)
do
    local searchRow, searchHint = createRow("", 32)
    searchRow.LayoutOrder = 1
    searchHint.Visible = false
    searchBox.Parent = searchRow
    local outline = newStroke(searchBox, THEME.ButtonLine, 1.5)
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.Parent = searchBox
end

local emptyLabel = Instance.new("TextLabel")
emptyLabel.Name = "EmptyMessage"
emptyLabel.Size = UDim2.new(1, -6, 0, 36)
emptyLabel.BackgroundTransparency = 1
emptyLabel.Text = "No other players found"
emptyLabel.TextColor3 = THEME.Dim
emptyLabel.TextSize = 12
emptyLabel.Font = Enum.Font.Gotham
emptyLabel.LayoutOrder = 9999
emptyLabel.Parent = spectatePage

rowBase = function(player)
    return spectateTarget == player and THEME.RowActive or THEME.Row
end

local favorites = genv.__ESP_LOCK_FAVS
local saveFavorites
do
    local HttpService = game:GetService("HttpService")
    local FAV_FILE = "BunHub_Favorites.json"

    if type(favorites) ~= "table" then
        favorites = {}
        pcall(function()
            if type(isfile) == "function" and type(readfile) == "function" and isfile(FAV_FILE) then
                for _, id in ipairs(HttpService:JSONDecode(readfile(FAV_FILE))) do favorites[id] = true end
            end
        end)
        genv.__ESP_LOCK_FAVS = favorites
    end

    saveFavorites = function()
        pcall(function()
            if type(writefile) ~= "function" then return end
            local ids = {}
            for id in pairs(favorites) do ids[#ids + 1] = id end
            writefile(FAV_FILE, HttpService:JSONEncode(ids))
        end)
    end
end

local function reorderRows()
    local list = {}
    for player in pairs(playerRows) do list[#list + 1] = player end
    table.sort(list, function(a, b)
        local fa, fb = favorites[a.UserId] == true, favorites[b.UserId] == true
        if fa ~= fb then return fa end
        return a.DisplayName:lower() < b.DisplayName:lower()
    end)
    for i, player in ipairs(list) do
        playerRows[player].LayoutOrder = (favorites[player.UserId] and 10 or 200) + i
    end
end

local function applySearch()
    local query = searchBox.Text:lower():match("^%s*(.-)%s*$")
    local shown = 0
    for player, row in pairs(playerRows) do
        local match = query == ""
            or player.DisplayName:lower():find(query, 1, true) ~= nil
            or player.Name:lower():find(query, 1, true) ~= nil
        row.Visible = match
        if match then shown += 1 end
    end
    emptyLabel.Visible = shown == 0
    emptyLabel.Text = next(playerRows) == nil and "No other players found" or "No players match your search"
end

searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)

local expandedPlayer = nil
local function setExpanded(player, on)
    local row = playerRows[player]
    if not row then return end
    if on then
        expandedPlayer = player
    elseif expandedPlayer == player then
        expandedPlayer = nil
    end
    tween(row, {Size = UDim2.new(1, -6, 0, on and 82 or 46)}, 0.18)
end

local function teleportToPlayer(player)
    local lchar = getAlive(LocalPlayer)
    local lroot = lchar and lchar:FindFirstChild("HumanoidRootPart")
    local troot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not lroot or not troot then return false end
    lroot.AssemblyLinearVelocity = Vector3.zero
    lchar:PivotTo(troot.CFrame * CFrame.new(0, 0, 3))
    return true
end

function addPlayerRow(player)
    if player == LocalPlayer or playerRows[player] then return end

    local row = Instance.new("TextButton")
    row.Name = "PlayerRow"
    row.Size = UDim2.new(1, -6, 0, 46)
    row.BackgroundColor3 = rowBase(player)
    row.BackgroundTransparency = THEME.PanelT
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = 200
    row.Parent = spectatePage
    round(row, 8)
    local rowStroke = newStroke(row, THEME.CardLine, 1)
    rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    playerRows[player] = row
    row.ClipsDescendants = true

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.fromOffset(32, 32)
    avatar.Position = UDim2.fromOffset(8, 7)
    avatar.BackgroundColor3 = THEME.Track
    avatar.BorderSizePixel = 0
    avatar.Parent = row
    round(avatar, 4)

    local display = Instance.new("TextLabel")
    display.Size = UDim2.new(1, -100, 0, 20)
    display.Position = UDim2.fromOffset(48, 6)
    display.BackgroundTransparency = 1
    display.Text = player.DisplayName
    display.TextColor3 = THEME.Text
    display.Font = Enum.Font.GothamBold
    display.TextSize = 12
    display.TextXAlignment = Enum.TextXAlignment.Left
    display.TextTruncate = Enum.TextTruncate.AtEnd
    display.Parent = row

    local username = Instance.new("TextLabel")
    username.Size = UDim2.new(1, -100, 0, 16)
    username.Position = UDim2.fromOffset(48, 24)
    username.BackgroundTransparency = 1
    username.Text = "@" .. player.Name
    username.TextColor3 = THEME.Dim
    username.Font = Enum.Font.Gotham
    username.TextSize = 10
    username.TextXAlignment = Enum.TextXAlignment.Left
    username.TextTruncate = Enum.TextTruncate.AtEnd
    username.Parent = row

    -- star: outline when idle, filled yellow when favorited
    local star = Instance.new("TextButton")
    star.Name = "Favorite"
    star.Size = UDim2.fromOffset(28, 28)
    star.Position = UDim2.new(1, -38, 0, 9)
    star.BackgroundTransparency = 1
    star.AutoButtonColor = false
    star.Font = Enum.Font.SourceSansBold
    star.TextSize = 26
    star.Text = "☆"
    star.TextXAlignment = Enum.TextXAlignment.Center
    star.TextYAlignment = Enum.TextYAlignment.Center
    star.Parent = row

    local function drawStar()
        local fav = favorites[player.UserId] == true
        star.Text = fav and "★" or "☆"
        star.TextColor3 = fav and STAR_ON or STAR_OFF
    end
    drawStar()

    star.MouseEnter:Connect(function()
        if favorites[player.UserId] ~= true then tween(star, {TextColor3 = THEME.Text}, 0.1) end
    end)
    star.MouseLeave:Connect(function()
        if favorites[player.UserId] ~= true then tween(star, {TextColor3 = STAR_OFF}, 0.12) end
    end)

    star.MouseButton1Click:Connect(function()
        if favorites[player.UserId] then
            favorites[player.UserId] = nil
        else
            favorites[player.UserId] = true
        end
        drawStar()
        reorderRows()
        saveFavorites()
    end)

    local cached = thumbCache[player.UserId]
    if cached then
        avatar.Image = cached
    else
        task.spawn(function()
            local ok, image = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok then
                thumbCache[player.UserId] = image
                if avatar.Parent then avatar.Image = image end
            end
        end)
    end

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = rowBase(player):Lerp(WHITE, 0.08)}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = rowBase(player)}, 0.15)
    end)

    local actions = Instance.new("Frame")
    actions.Name = "Actions"
    actions.BackgroundTransparency = 1
    actions.Position = UDim2.fromOffset(8, 50)
    actions.Size = UDim2.new(1, -16, 0, 24)
    actions.Parent = row

    local actionsLayout = Instance.new("UIListLayout")
    actionsLayout.FillDirection = Enum.FillDirection.Horizontal
    actionsLayout.Padding = UDim.new(0, 6)
    actionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    actionsLayout.Parent = actions

    local function makeAction(order, name, text)
        local b = Instance.new("TextButton")
        b.Name = name
        b.LayoutOrder = order
        b.Size = UDim2.new(1 / 3, -4, 1, 0)
        b.BackgroundColor3 = THEME.Button
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.TextColor3 = THEME.Text
        b.Text = text
        b.AutoButtonColor = false
        b.Parent = actions
        round(b, 11)
        local outline = newStroke(b, THEME.ButtonLine, 1)
        outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        addHover(b, function() return THEME.Button end)
        return b
    end

    local teleportButton = makeAction(1, "TeleportBtn", "TELEPORT")
    local flingButton = makeAction(2, "FlingBtn", "FLING")
    local spectateButton = makeAction(3, "SpectateBtn", spectateTarget == player and "STOP" or "SPECTATE")

    teleportButton.MouseButton1Click:Connect(function()
        teleportToPlayer(player)
    end)
    flingButton.MouseButton1Click:Connect(function()
        Fling.toggle(player)
    end)
    spectateButton.MouseButton1Click:Connect(function()
        if spectateTarget == player then stopSpectating() else spectate(player) end
    end)
    Fling.extra[player] = flingButton
    Fling.refresh()

    row.Activated:Connect(function()
        if expandedPlayer == player then
            setExpanded(player, false)
        else
            if expandedPlayer then setExpanded(expandedPlayer, false) end
            setExpanded(player, true)
        end
    end)

    reorderRows()
    applySearch()
end

function removePlayerRow(player)
    local row = playerRows[player]
    if row then
        playerRows[player] = nil
        row:Destroy()
    end
    if expandedPlayer == player then expandedPlayer = nil end
    Fling.extra[player] = nil
    reorderRows()
    applySearch()
end

for _, player in ipairs(Players:GetPlayers()) do addPlayerRow(player) end
applySearch()

end

--// Rage tab: teleport to the nearest enemy, shoot in bursts while jittering around them, then return to a saved spot
-- wrapped as its own closure (not a bare do/end) so its locals get an independent 200-local
-- budget instead of counting against the main chunk
currentPage = ragePage
;safeModule("Rage", function()
    local conn = nil
    local safeSpot = nil
    local target = nil
    local phase, phaseEnd = "idle", 0
    local lastShot = 0
    local equippedByUs = false
    local spotButton = nil

    local function getRoot()
        local character, humanoid = getAlive(LocalPlayer)
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return character, humanoid, root
    end

    -- tools sorted by name so a slot number keeps pointing at the same tool whether it is held or in the backpack
    local function findWeapon(character)
        local tools = {}
        for _, container in ipairs({character, LocalPlayer:FindFirstChildOfClass("Backpack")}) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    if child:IsA("Tool") then tools[#tools + 1] = child end
                end
            end
        end
        if state.RageWeapon == "Held" then
            return character:FindFirstChildOfClass("Tool") or tools[1]
        end
        table.sort(tools, function(a, b) return a.Name < b.Name end)
        return tools[tonumber(state.RageWeapon:match("%d+"))]
    end

    local function pickTarget(root)
        local best, bestDistance = nil, state.RageMaxDistance
        for _, player in ipairs(Players:GetPlayers()) do
            local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
            if player ~= LocalPlayer and not (state.RageTeamCheck and isTeammate) then
                local character = getAlive(player)
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                if targetRoot then
                    local distance = (targetRoot.Position - root.Position).Magnitude
                    if distance < bestDistance then best, bestDistance = player, distance end
                end
            end
        end
        return best
    end

    local function goToSpot(root)
        if safeSpot then
            root.CFrame = safeSpot
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local function step()
        local character, humanoid, root = getRoot()
        if not root then phase = "idle" return end
        local now = os.clock()

        if phase == "return" then
            goToSpot(root)
            phase, phaseEnd = "idle", now + state.RageCooldown
            return
        end

        if phase == "idle" then
            if now < phaseEnd then return end
            if not safeSpot then safeSpot = root.CFrame end
            target = pickTarget(root)
            if not target then phaseEnd = now + 0.4 return end
            phase, phaseEnd = "attack", now + state.RageBurst
        end

        local targetCharacter = getAlive(target)
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local health = humanoid.Health / maxn(humanoid.MaxHealth, 1) * 100
        if not targetRoot or now >= phaseEnd or health <= state.RageRetreatHealth then
            phase = "return"
            return
        end

        local tool = findWeapon(character)
        if tool and tool.Parent ~= character then
            humanoid:EquipTool(tool)
            equippedByUs = true
        end

        local aimPart = resolveTargetPart(targetCharacter) or targetRoot
        local angle = math.random() * math.pi * 2
        local height = (math.random() - 0.5) * 3
        local position
        if state.RageSide == "Behind" then
            local spread = (math.random() - 0.5) * state.RageRadius
            position = (targetRoot.CFrame * CFrame.new(spread, height, state.RageRadius)).Position
        else
            position = targetRoot.Position + Vector3.new(math.cos(angle) * state.RageRadius, height, math.sin(angle) * state.RageRadius)
        end
        root.CFrame = CFrame.lookAt(position, aimPart.Position)
        root.AssemblyLinearVelocity = Vector3.zero

        local camera = workspace.CurrentCamera
        if camera then camera.CFrame = CFrame.lookAt(camera.CFrame.Position, aimPart.Position) end

        if tool and tool.Parent == character and now - lastShot >= state.RageFireDelay / 1000 then
            lastShot = now
            if state.RageFire == "Mouse Click" and type(mouse1click) == "function" then
                mouse1click()
            else
                tool:Activate()
            end
        end
    end

    local function stop()
        if conn then conn:Disconnect(); conn = nil end
        local _, humanoid, root = getRoot()
        if root and phase == "attack" then goToSpot(root) end
        if humanoid and equippedByUs then humanoid:UnequipTools() end
        equippedByUs = false
        phase, target = "idle", nil
    end

    local function start()
        if conn then conn:Disconnect(); conn = nil end
        local _, _, root = getRoot()
        if root and not safeSpot then safeSpot = root.CFrame end
        phase, phaseEnd = "idle", 0
        conn = RunService.Heartbeat:Connect(step)
    end

    createSection("Teleport Strafe")
    createToggleWithHotkey("Enabled", "RageTP", "RageTPKey", function(enabled)
        if enabled then start() else stop() end
    end)
    createCycle("Weapon", "RageWeapon", {"Held", "Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5"})
    createCycle("Fire Method", "RageFire", {"Tool Activate", "Mouse Click"})
    createCycle("Position", "RageSide", {"Around", "Behind"})
    createSlider("Jitter Radius", "RageRadius", 2, 20, 0.5)
    createSlider("Fire Delay (ms)", "RageFireDelay", 30, 500, 5)
    createSlider("Max Distance", "RageMaxDistance", 50, 2000, 50)
    createToggle("Team Check", "RageTeamCheck")

    createSection("Safe Spot")
    do
        spotButton = createRowButton(createRow("Return Spot"), "SET HERE", 90)
        spotButton.MouseButton1Click:Connect(function()
            local _, _, root = getRoot()
            if not root then return end
            safeSpot = root.CFrame
            spotButton.Text = "SAVED"
            task.delay(1, function()
                if spotButton and spotButton.Parent then spotButton.Text = "SET HERE" end
            end)
        end)
    end
    createSlider("Burst Time (s)", "RageBurst", 1, 15, 0.5)
    createSlider("Cooldown (s)", "RageCooldown", 0.5, 10, 0.5)
    createSlider("Retreat Below HP %", "RageRetreatHealth", 0, 90, 5)

    do
        local panicButton = createRowButton(createRow("All Rage Features"), "DISABLE", 90)
        panicButton.MouseButton1Click:Connect(function()
            for _, key in ipairs({"RageTP", "AntiAim", "HitboxOn", "AutoFire", "RapidFire"}) do
                local set = Config.toggles[key]
                if set then set(false) end
            end
        end)
    end

    Config.cleanups[#Config.cleanups + 1] = stop
end)

--// Rage tab, part 2: anti-aim, hitbox expander, auto fire, rapid fire
-- same reason: its own closure, not a bare do/end
currentPage = ragePage
;safeModule("Rage part 2", function()
    local function heldTool()
        local character = LocalPlayer.Character
        return character, character and character:FindFirstChildOfClass("Tool")
    end

    local function activate(tool)
        if state.RageFire == "Mouse Click" and type(mouse1click) == "function" then
            mouse1click()
        else
            tool:Activate()
        end
    end

    -- Anti-aim: turns the character away from the camera so the model faces somewhere other than where you aim
    local aaConn, aaHumanoid, aaAutoRotate = nil, nil, nil

    local function stopAntiAim()
        if aaConn then aaConn:Disconnect(); aaConn = nil end
        if aaHumanoid and aaHumanoid.Parent and aaAutoRotate ~= nil then aaHumanoid.AutoRotate = aaAutoRotate end
        aaHumanoid, aaAutoRotate = nil, nil
    end

    local function startAntiAim()
        stopAntiAim()
        aaConn = RunService.Heartbeat:Connect(function()
            local character, humanoid = getAlive(LocalPlayer)
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local camera = workspace.CurrentCamera
            if not root or not camera or humanoid.Sit then return end
            -- Teleport Strafe aims the character itself, so leave rotation alone while it runs
            if state.RageTP then return end
            if humanoid ~= aaHumanoid then
                aaHumanoid, aaAutoRotate = humanoid, humanoid.AutoRotate
            end
            humanoid.AutoRotate = false

            local look = camera.CFrame.LookVector
            local yaw = math.atan2(-look.X, -look.Z) + math.pi
            if state.AntiAimMode == "Jitter" then
                yaw += rad((math.random() - 0.5) * 2 * state.AntiAimAngle)
            elseif state.AntiAimMode == "Random" then
                yaw = math.random() * math.pi * 2
            end
            root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
        end)
    end

    -- Hitbox expander: only changes how enemy parts look and collide on your client
    local resized = {}
    local hitboxConn, hitboxClock = nil, 0

    local function restoreHitboxes()
        for part, original in pairs(resized) do
            if part.Parent then
                part.Size = original.size
                part.Transparency = original.transparency
                part.CanCollide = original.canCollide
            end
        end
        table.clear(resized)
    end

    local function stopHitbox()
        if hitboxConn then hitboxConn:Disconnect(); hitboxConn = nil end
        restoreHitboxes()
    end

    local function startHitbox()
        stopHitbox()
        hitboxConn = RunService.Heartbeat:Connect(function(dt)
            hitboxClock += dt
            if hitboxClock < 0.2 then return end
            hitboxClock = 0
            for part in pairs(resized) do
                if not part.Parent then resized[part] = nil end
            end
            for _, player in ipairs(Players:GetPlayers()) do
                local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
                if player ~= LocalPlayer and not (state.HitboxTeamCheck and isTeammate) then
                    local character = getAlive(player)
                    local part = character and character:FindFirstChild(state.HitboxPart)
                    if part and part:IsA("BasePart") then
                        if not resized[part] then
                            resized[part] = {size = part.Size, transparency = part.Transparency, canCollide = part.CanCollide}
                        end
                        part.Size = Vector3.one * state.HitboxSize
                        part.Transparency = state.HitboxTransparency / 100
                        part.CanCollide = false
                    end
                end
            end
        end)
    end

    -- Auto fire: aims at the enemy closest to the crosshair and shoots with no key held
    local autoConn, lastAutoShot = nil, 0

    local function stopAutoFire()
        if autoConn then autoConn:Disconnect(); autoConn = nil end
    end

    local function startAutoFire()
        stopAutoFire()
        autoConn = RunService.Heartbeat:Connect(function()
            local character, tool = heldTool()
            local camera = workspace.CurrentCamera
            if not tool or not camera or not getAlive(LocalPlayer) then return end

            local center = aimCenter()
            local bestPart, bestScore = nil, state.AutoFireFOV
            for _, player in ipairs(Players:GetPlayers()) do
                local isTeammate = player.Team ~= nil and player.Team == LocalPlayer.Team
                if player ~= LocalPlayer and not (state.AutoFireTeam and isTeammate) then
                    local targetCharacter = getAlive(player)
                    local aimPart = targetCharacter and resolveTargetPart(targetCharacter)
                    if aimPart then
                        local point, onScreen = camera:WorldToViewportPoint(aimPart.Position)
                        local score = (Vector2.new(point.X, point.Y) - center).Magnitude
                        if onScreen and score < bestScore
                            and (not state.AutoFireWall or hasLineOfSight(aimPart, targetCharacter)) then
                            bestPart, bestScore = aimPart, score
                        end
                    end
                end
            end
            if not bestPart then return end

            if state.AutoFireSnap then
                camera.CFrame = CFrame.lookAt(camera.CFrame.Position, bestPart.Position)
            end
            local now = os.clock()
            if now - lastAutoShot >= state.AutoFireDelay / 1000 then
                lastAutoShot = now
                activate(tool)
            end
        end)
    end

    -- Rapid fire: re-activates the held tool while the mouse button is down
    local rapidConn, lastRapidShot = nil, 0

    local function stopRapidFire()
        if rapidConn then rapidConn:Disconnect(); rapidConn = nil end
    end

    local function startRapidFire()
        stopRapidFire()
        rapidConn = RunService.Heartbeat:Connect(function()
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return end
            local _, tool = heldTool()
            local now = os.clock()
            if tool and now - lastRapidShot >= state.RapidFireDelay / 1000 then
                lastRapidShot = now
                tool:Activate()
            end
        end)
    end

    createSection("Anti-Aim")
    createToggle("Enabled", "AntiAim", function(enabled)
        if enabled then startAntiAim() else stopAntiAim() end
    end)
    createCycle("Mode", "AntiAimMode", {"Jitter", "Backwards", "Random"})
    createSlider("Jitter Angle", "AntiAimAngle", 10, 180, 5)

    createSection("Hitbox Expander")
    createToggle("Enabled", "HitboxOn", function(enabled)
        if enabled then startHitbox() else stopHitbox() end
    end)
    createCycle("Part", "HitboxPart", {"HumanoidRootPart", "Head"}, restoreHitboxes)
    createSlider("Size", "HitboxSize", 2, 30, 1)
    createSlider("Transparency", "HitboxTransparency", 0, 100, 5)
    createToggle("Team Check", "HitboxTeamCheck")

    createSection("Auto Fire")
    createToggle("Auto Fire", "AutoFire", function(enabled)
        if enabled then startAutoFire() else stopAutoFire() end
    end)
    createSlider("FOV", "AutoFireFOV", 20, 600, 10)
    createSlider("Fire Delay (ms)", "AutoFireDelay", 20, 500, 5)
    createToggle("Snap Camera", "AutoFireSnap")
    createToggle("Wall Check", "AutoFireWall")
    createToggle("Team Check", "AutoFireTeam")
    createToggle("Rapid Fire", "RapidFire", function(enabled)
        if enabled then startRapidFire() else stopRapidFire() end
    end)
    createSlider("Rapid Delay (ms)", "RapidFireDelay", 20, 300, 5)

    Config.cleanups[#Config.cleanups + 1] = function()
        stopAntiAim()
        stopHitbox()
        stopAutoFire()
        stopRapidFire()
    end
end)

--// Preview tab: your avatar with the current ESP, skybox, weapon wrap and sounds applied
-- wrapped as its own closure (not a bare do/end) so its locals get an independent 200-local
-- budget instead of counting against the main chunk -- this tab alone has dozens of them
currentPage = Config.previewPage
;safeModule("Preview", function()
    local FACES = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}
    local FOV = 35
    local HEIGHT = 320
    local GUN_OFFSET = CFrame.new(1.7, 0.2, -1.1) -- only used while the real gun model has not loaded
    local GUN_ASSET_ID = "10778203360"
    local GUN_LENGTH = 4.2 -- studs, the gun model is scaled to this
    local GUN_FLIP = false -- set to true if the gun points backwards in the hand
    local GUN_UPSIDE_DOWN = true -- the automatic up direction came out upside down for this model, flips it; set to false if it ever hangs wrong way up
    local SKY_HALF = 150
    local SKELETON_R15 = {
        {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
        {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
        {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
    }
    local SKELETON_R6 = {
        {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
    }

    local holder = Instance.new("Frame")
    holder.Name = randomName()
    holder.LayoutOrder = -1
    holder.Size = UDim2.new(1, -6, 0, HEIGHT)
    holder.BackgroundColor3 = THEME.Row
    holder.BorderSizePixel = 0
    holder.ClipsDescendants = true
    holder.Parent = Config.previewPage
    round(holder, 10)
    newStroke(holder, THEME.CardLine, 1).ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local viewport = Instance.new("ViewportFrame")
    viewport.Size = UDim2.fromScale(1, 1)
    viewport.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    viewport.BorderSizePixel = 0
    viewport.Ambient = Color3.fromRGB(150, 150, 150)
    viewport.LightColor = Color3.fromRGB(255, 255, 255)
    viewport.LightDirection = Vector3.new(0.3, -0.5, 1)
    viewport.Parent = holder

    local camera = Instance.new("Camera")
    camera.FieldOfView = FOV
    camera.Parent = viewport
    viewport.CurrentCamera = camera

    local overlay = Instance.new("Frame")
    overlay.BackgroundTransparency = 1
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.ZIndex = 2
    overlay.Parent = holder

    local statusLabel = Instance.new("TextLabel")
    statusLabel.BackgroundTransparency = 1
    statusLabel.Size = UDim2.fromScale(1, 1)
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 12
    statusLabel.TextColor3 = THEME.Dim
    statusLabel.Text = "Open this tab to load your avatar"
    statusLabel.ZIndex = 3
    statusLabel.Parent = holder

    local noteLabel = Instance.new("TextLabel")
    noteLabel.BackgroundTransparency = 1
    noteLabel.AnchorPoint = Vector2.new(0, 1)
    noteLabel.Position = UDim2.new(0, 10, 1, -8)
    noteLabel.Size = UDim2.new(1, -20, 0, 14)
    noteLabel.Font = Enum.Font.Gotham
    noteLabel.TextSize = 11
    noteLabel.TextXAlignment = Enum.TextXAlignment.Left
    noteLabel.TextColor3 = THEME.Dim
    noteLabel.Text = ""
    noteLabel.ZIndex = 3
    noteLabel.Parent = holder

    local skyLabel = Instance.new("TextLabel")
    skyLabel.BackgroundTransparency = 1
    skyLabel.AnchorPoint = Vector2.new(1, 1)
    skyLabel.Position = UDim2.new(1, -10, 1, -8)
    skyLabel.Size = UDim2.new(0, 160, 0, 14)
    skyLabel.Font = Enum.Font.Gotham
    skyLabel.TextSize = 11
    skyLabel.TextXAlignment = Enum.TextXAlignment.Right
    skyLabel.TextColor3 = THEME.Dim
    skyLabel.Text = ""
    skyLabel.ZIndex = 3
    skyLabel.Parent = holder

    -- ESP overlay pieces, created once and restyled every frame
    local function newLine()
        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.BorderSizePixel = 0
        line.Visible = false
        line.ZIndex = 2
        line.Parent = overlay
        return line
    end

    local function setLine(line, a, b, color, thickness)
        local delta = b - a
        line.Visible = true
        line.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
        line.Size = UDim2.fromOffset(delta.Magnitude, thickness)
        line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        line.BackgroundColor3 = color
    end

    local function newLabel(alignment)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextStrokeTransparency = 0.4
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = alignment or Enum.TextYAlignment.Center
        label.Visible = false
        label.ZIndex = 3
        label.Parent = overlay
        return label
    end

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 2
    box.Parent = overlay
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Thickness = 1.5
    boxStroke.Parent = box

    local corners, skeletonLines = {}, {}
    for i = 1, 8 do corners[i] = newLine() end
    for i = 1, #SKELETON_R15 do skeletonLines[i] = newLine() end
    local tracerLine = newLine()

    local healthBack = Instance.new("Frame")
    healthBack.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    healthBack.BorderSizePixel = 0
    healthBack.Visible = false
    healthBack.ZIndex = 2
    healthBack.Parent = overlay
    local healthFill = Instance.new("Frame")
    healthFill.AnchorPoint = Vector2.new(0, 1)
    healthFill.Position = UDim2.fromScale(0, 1)
    healthFill.BorderSizePixel = 0
    healthFill.ZIndex = 3
    healthFill.Parent = healthBack

    local nameLabel = newLabel()
    local infoLabel = newLabel(Enum.TextYAlignment.Top)

    -- own projection, so it does not depend on how a ViewportFrame camera reports its viewport size
    local function project(position, width, height)
        local relative = camera.CFrame:PointToObjectSpace(position)
        local depth = -relative.Z
        if depth < 0.1 then return nil end
        local scale = 1 / (depth * math.tan(rad(FOV) / 2))
        local aspect = width / height
        return Vector2.new((relative.X * scale / aspect * 0.5 + 0.5) * width, (0.5 - relative.Y * scale * 0.5) * height)
    end

    -- the avatar
    local model, basePivot, boxCenter, boxSize = nil, nil, Vector3.zero, Vector3.one
    local building = false
    local armRest, gunOffset, gunLength, gunHeight = {}, nil, GUN_LENGTH, 0.8 -- rest pose of the R6 arms; where the gun sits in its hold frame; the gun's size after scaling
    local yaw = rad(30)
    local dragging, lastX = false, 0
    local chamsSaved, chamsSig = {}, nil
    local baseDistance, camDistance = 10, 10 -- scroll-to-zoom, reset on every avatar (re)load

    local function prepareItem(item)
        if item:IsA("BaseScript") or item:IsA("Sound") or item:IsA("Tool") or item:IsA("Highlight")
            or item:IsA("ForceField") or item:IsA("BillboardGui") then
            item:Destroy()
        elseif item:IsA("BasePart") then
            item.Anchored = true
            item.CanCollide = false
            item.CanQuery = false
            item.CanTouch = false
        end
    end

    -- a clean avatar from your description; if that fails, a copy of the live character
    local function fetchModel()
        local ok, result = pcall(function()
            local description = Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
            return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R6)
        end)
        if ok and result then return result end

        local character = LocalPlayer.Character
        if not character then return nil end
        local archivable = character.Archivable
        character.Archivable = true
        local copied, clone = pcall(function() return character:Clone() end)
        character.Archivable = archivable
        if not (copied and clone) then return nil end
        local rig = clone:FindFirstChildOfClass("Humanoid")
        if rig and rig.RigType ~= Enum.HumanoidRigType.R6 then
            clone:Destroy()
            return nil
        end
        return clone
    end

    local function restoreChams()
        for part, original in pairs(chamsSaved) do
            if part.Parent then
                part.Color, part.Material, part.Transparency = original.color, original.material, original.transparency
            end
        end
        table.clear(chamsSaved)
        chamsSig = nil
    end

    local function syncChams()
        local signature = state.ShowChams and table.concat({tostring(state.ChamsColor), state.ChamsOpacity}, "|") or "off"
        if signature == chamsSig or not model then return end
        chamsSig = signature
        if signature == "off" then
            restoreChams()
            chamsSig = signature
            return
        end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                if not chamsSaved[part] then
                    chamsSaved[part] = {color = part.Color, material = part.Material, transparency = part.Transparency}
                end
                part.Color = state.ChamsColor
                part.Material = Enum.Material.Neon
                part.Transparency = math.max(chamsSaved[part].transparency, 1 - state.ChamsOpacity / 100)
            end
        end
    end

    -- the test weapon: plain blocks, so every wrap and effect has the same surfaces to show on
    local gun, muzzle, gunParts = Instance.new("Model"), nil, {}
    do
        local function block(name, size, offset, color)
            local part = Instance.new("Part")
            part.Name = name
            part.Size = size
            part.Color = color
            part.Material = Enum.Material.SmoothPlastic
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.CanTouch = false
            part.CFrame = offset
            part.Parent = gun
            return part
        end
        local body = block("Body", Vector3.new(0.35, 0.5, 2.2), CFrame.new(0, 0, 0), Color3.fromRGB(70, 70, 74))
        gunParts = {
            body,
            block("Barrel", Vector3.new(0.18, 0.18, 1.2), CFrame.new(0, 0.08, -1.6), Color3.fromRGB(45, 45, 48)),
            block("Grip", Vector3.new(0.3, 0.8, 0.4), CFrame.new(0, -0.6, 0.6) * CFrame.Angles(rad(12), 0, 0), Color3.fromRGB(55, 55, 58)),
            block("Sight", Vector3.new(0.12, 0.2, 0.3), CFrame.new(0, 0.35, -0.5), Color3.fromRGB(45, 45, 48)),
            block("Stock", Vector3.new(0.3, 0.45, 0.9), CFrame.new(0, -0.05, 1.55), Color3.fromRGB(60, 60, 64)),
        }
        muzzle = block("Muzzle", Vector3.new(0.1, 0.1, 0.1), CFrame.new(0, 0.08, -2.25), Color3.new(1, 1, 1))
        muzzle.Transparency = 1
        gun.PrimaryPart = body
    end

    -- weapon wrap, applied the same way the real weapon wrap does it: a Texture on every face
    local wrapContent, wrapToken, wrapLoadSig, wrapStyleSig = nil, 0, nil, nil
    local wrapTextures, wrapScroll = {}, 0

    local function applyWrap()
        for _, part in ipairs(gunParts) do
            for _, child in ipairs(part:GetChildren()) do
                if child:IsA("Texture") then child:Destroy() end
            end
        end
        table.clear(wrapTextures)
        if not (state.WeaponWrap and wrapContent) then return end
        for _, part in ipairs(gunParts) do
            for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
                local texture = Instance.new("Texture")
                texture.Face = face
                texture.Texture = wrapContent
                texture.Transparency = 1 - state.WeaponWrapOpacity / 100
                texture.Color3 = state.WeaponWrapTint
                texture.StudsPerTileU = state.WeaponWrapScale
                texture.StudsPerTileV = state.WeaponWrapScale
                texture.Parent = part
                wrapTextures[#wrapTextures + 1] = texture
            end
        end
    end

    local function loadWrap()
        wrapToken += 1
        local mine = wrapToken
        wrapContent = nil
        if not state.WeaponWrap then applyWrap() return end
        task.spawn(function()
            local content = nil
            if state.WeaponWrapPreset == "Custom" then
                if state.WrapCustomId ~= "" then content = "rbxassetid://" .. state.WrapCustomId end
            elseif Config.loadWrapTexture then
                local ok, result = pcall(Config.loadWrapTexture, state.WeaponWrapPreset)
                if ok then content = result end
            end
            if mine ~= wrapToken then return end
            wrapContent = content
            applyWrap()
        end)
    end

    local function syncWrap()
        local loadSig = table.concat({tostring(state.WeaponWrap), state.WeaponWrapPreset, state.WrapCustomId}, "|")
        local styleSig = table.concat({state.WeaponWrapOpacity, state.WeaponWrapScale, tostring(state.WeaponWrapTint)}, "|")
        if loadSig ~= wrapLoadSig then
            wrapLoadSig, wrapStyleSig = loadSig, styleSig
            loadWrap()
        elseif styleSig ~= wrapStyleSig then
            wrapStyleSig = styleSig
            applyWrap()
        end
    end

    -- skybox behind the avatar: a Sky copy inside the viewport, following the one the Skybox setting applies
    -- a Sky object does not render inside a ViewportFrame, so the six faces are drawn as the inside of a big cube instead
    local skyModel = Instance.new("Model")
    local skySignature = nil
    local SKY_WALLS = {
        SkyboxFt = {Vector3.new(0, 0, -1), Enum.NormalId.Back},
        SkyboxBk = {Vector3.new(0, 0, 1), Enum.NormalId.Front},
        SkyboxLf = {Vector3.new(-1, 0, 0), Enum.NormalId.Right},
        SkyboxRt = {Vector3.new(1, 0, 0), Enum.NormalId.Left},
        SkyboxUp = {Vector3.new(0, 1, 0), Enum.NormalId.Bottom},
        SkyboxDn = {Vector3.new(0, -1, 0), Enum.NormalId.Top},
    }

    local function syncSky()
        local source = Config.currentSky
        if not (source and source.Parent) then
            skyModel.Parent = nil
            skySignature = nil
            skyLabel.Text = ""
            return
        end

        local faces = {}
        for _, face in ipairs(FACES) do faces[#faces + 1] = source[face] end
        local signature = table.concat(faces, "|")
        if signature ~= skySignature then
            skySignature = signature
            skyModel:ClearAllChildren()
            for face, info in pairs(SKY_WALLS) do
                local direction = info[1]
                local wall = Instance.new("Part")
                wall.Anchored = true
                wall.CanCollide = false
                wall.CanQuery = false
                wall.CanTouch = false
                wall.CastShadow = false
                wall.Material = Enum.Material.Neon
                wall.Color = Color3.new(1, 1, 1)
                wall.Size = Vector3.new(
                    direction.X ~= 0 and 1 or SKY_HALF * 2,
                    direction.Y ~= 0 and 1 or SKY_HALF * 2,
                    direction.Z ~= 0 and 1 or SKY_HALF * 2
                )
                wall.Position = direction * SKY_HALF
                local decal = Instance.new("Decal")
                decal.Face = info[2]
                decal.Texture = source[face]
                decal.Parent = wall
                wall.Parent = skyModel
            end
        end
        if skyModel.Parent ~= viewport then skyModel.Parent = viewport end
        skyLabel.Text = "Sky: " .. tostring(state.SkyPreset)
    end

    -- the real gun: loaded once as plain geometry, every script, sound and joint stripped, then skinned by the wrap
    local function loadGun()
        local ok, objects = pcall(function() return game:GetObjects("rbxassetid://" .. GUN_ASSET_ID) end)
        if (not ok or type(objects) ~= "table") and type(getobjects) == "function" then
            ok, objects = pcall(getobjects, "rbxassetid://" .. GUN_ASSET_ID)
        end
        if not ok or type(objects) ~= "table" then return end

        local built = Instance.new("Model")
        for _, root in ipairs(objects) do
            if root:IsA("BasePart") then
                root.Parent = built
            else
                for _, child in ipairs(root:GetChildren()) do child.Parent = built end
                root:Destroy()
            end
        end

        local parts = {}
        for _, item in ipairs(built:GetDescendants()) do
            if item:IsA("BasePart") then
                item.Anchored = true
                item.CanCollide = false
                item.CanQuery = false
                item.CanTouch = false
                parts[#parts + 1] = item
            elseif not (item:IsA("DataModelMesh") or item:IsA("Decal") or item:IsA("Texture")
                or item:IsA("SurfaceAppearance") or item:IsA("Attachment") or item:IsA("Model") or item:IsA("Folder")) then
                pcall(function() item:Destroy() end)
            end
        end
        if #parts == 0 then
            built:Destroy()
            return
        end

        -- only parts that are drawn count: an invisible hitbox in the asset would skew both the size and the direction
        local visible = {}
        for _, part in ipairs(parts) do
            if part.Transparency < 0.95 then visible[#visible + 1] = part end
        end
        if #visible == 0 then visible = parts end

        -- frame of the biggest part, the extents of every visible part in that frame, and the volume weighted centroid
        local function measure()
            local biggest, biggestVolume = visible[1], 0
            for _, part in ipairs(visible) do
                local volume = part.Size.X * part.Size.Y * part.Size.Z
                if volume > biggestVolume then biggest, biggestVolume = part, volume end
            end
            local basis = biggest.CFrame.Rotation
            local low, high = Vector3.one * huge, Vector3.one * -huge
            local weighted, total = Vector3.zero, 0
            for _, part in ipairs(visible) do
                local half = part.Size / 2
                for sx = -1, 1, 2 do
                    for sy = -1, 1, 2 do
                        for sz = -1, 1, 2 do
                            local corner = basis:PointToObjectSpace(part.CFrame:PointToWorldSpace(half * Vector3.new(sx, sy, sz)))
                            low, high = low:Min(corner), high:Max(corner)
                        end
                    end
                end
                local volume = part.Size.X * part.Size.Y * part.Size.Z
                weighted += basis:PointToObjectSpace(part.Position) * volume
                total += volume
            end
            return basis, (low + high) / 2, high - low, weighted / maxn(total, 1e-6)
        end

        local _, _, firstSize = measure()
        local firstLongest = maxn(firstSize.X, firstSize.Y, firstSize.Z)
        if firstLongest > 0 then
            pcall(function() built:ScaleTo(built:GetScale() * GUN_LENGTH / firstLongest) end)
        end

        -- the longest side is the barrel, the larger of the other two is up
        local basis, centerLocal, size, centroid = measure()
        local center = basis:PointToWorldSpace(centerLocal)
        local axes = {basis.RightVector, basis.UpVector, basis.LookVector}
        local sizes = {size.X, size.Y, size.Z}
        local offsets = {centroid.X - centerLocal.X, centroid.Y - centerLocal.Y, centroid.Z - centerLocal.Z}
        local barrelAxis = 1
        for i = 2, 3 do
            if sizes[i] > sizes[barrelAxis] then barrelAxis = i end
        end
        local upAxis = nil
        for i = 1, 3 do
            if i ~= barrelAxis and (not upAxis or sizes[i] > sizes[upAxis]) then upAxis = i end
        end
        local length = sizes[barrelAxis]

        local sign = nil
        for _, item in ipairs(built:GetDescendants()) do
            if item:IsA("BasePart") or item:IsA("Attachment") then
                local lowered = item.Name:lower()
                if lowered:find("muzzle", 1, true) or lowered:find("barrel", 1, true) or lowered:find("firepoint", 1, true) then
                    local position = item:IsA("Attachment") and item.WorldPosition or item.Position
                    sign = (position - center):Dot(axes[barrelAxis]) >= 0 and 1 or -1
                    break
                end
            end
        end
        -- no named muzzle: the heavy end (stock, receiver) is the back, so the barrel points away from the centroid
        if not sign then sign = offsets[barrelAxis] <= 0 and 1 or -1 end
        if GUN_FLIP then sign = -sign end
        -- grip and magazine hang below, so the centroid sits under the middle of the box
        local upSign = offsets[upAxis] <= 0 and 1 or -1
        if GUN_UPSIDE_DOWN then upSign = -upSign end

        local look = axes[barrelAxis] * sign
        local upRef = axes[upAxis] * upSign
        local right = look:Cross(upRef).Unit
        local up = right:Cross(look).Unit
        local frame = CFrame.fromMatrix(center, right, up, -look)

        local tip = center + look * (length / 2)
        local newMuzzle = Instance.new("Part")
        newMuzzle.Name = "Muzzle"
        newMuzzle.Size = Vector3.new(0.1, 0.1, 0.1)
        newMuzzle.Transparency = 1
        newMuzzle.Anchored = true
        newMuzzle.CanCollide = false
        newMuzzle.CanQuery = false
        newMuzzle.CanTouch = false
        newMuzzle.CFrame = CFrame.lookAt(tip, tip + look)
        newMuzzle.Parent = built

        gunOffset = frame:ToObjectSpace(built:GetPivot())
        gunLength, gunHeight = length, sizes[upAxis]
        local previous = gun
        gun, muzzle, gunParts = built, newMuzzle, parts
        previous:Destroy()
        applyWrap()
    end
    task.spawn(loadGun) -- this never actually got called, so Hold Weapon was stuck on the tiny placeholder blocks forever

    -- an R6 arm that points along direction from the shoulder
    local function armFrame(shoulder, direction, rightRef)
        local up = -direction
        local right = (rightRef - up * rightRef:Dot(up)).Unit
        return CFrame.fromMatrix(shoulder + direction, right, up)
    end
    Config.onSkyChanged = syncSky

    -- accessories and the body part each one rides on; the handles are re-seated every frame after the arms are posed
    local accessoryLinks = {}

    -- seats every accessory on the body part it belongs to, the same attachment match the engine's accessory weld uses.
    -- a ViewportFrame copy has no live welds, so hair and hats were left floating where they were built
    local function seatAccessories(built)
        table.clear(accessoryLinks)
        local head = built:FindFirstChild("Head")
        for _, item in ipairs(built:GetChildren()) do
            if item:IsA("Accessory") then
                local handle = item:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    local bodyPart, offset = nil, nil
                    for _, attachment in ipairs(handle:GetChildren()) do
                        if attachment:IsA("Attachment") then
                            for _, part in ipairs(built:GetChildren()) do
                                local socket = part:IsA("BasePart") and part:FindFirstChild(attachment.Name)
                                if socket and socket:IsA("Attachment") then
                                    bodyPart = part
                                    offset = socket.CFrame * attachment.CFrame:Inverse()
                                    break
                                end
                            end
                        end
                        if bodyPart then break end
                    end
                    -- old style accessory with no attachments: sits on top of the head
                    if not bodyPart and head then
                        bodyPart = head
                        offset = CFrame.new(0, head.Size.Y / 2, 0) * item.AttachmentPoint:Inverse()
                    end
                    if bodyPart then
                        handle.CFrame = bodyPart.CFrame * offset
                        accessoryLinks[#accessoryLinks + 1] = {handle = handle, part = bodyPart, offset = offset}
                    else
                        item:Destroy()
                    end
                end
            end
        end
    end

    local function installModel(built)
        if model then model:Destroy() end
        restoreChams()
        for _, item in ipairs(built:GetDescendants()) do pcall(prepareItem, item) end
        local humanoid = built:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        end
        built:PivotTo(CFrame.new(0, 0, 0))
        built.Parent = viewport
        model = built
        -- framing comes from the R6 body, not the whole model: one stray accessory made the box huge and the avatar tiny
        local bodyTorso = built:FindFirstChild("Torso") or built:FindFirstChild("HumanoidRootPart")
        seatAccessories(built)
        local size = Vector3.new(4, 5, 2)
        boxCenter, boxSize = (bodyTorso and bodyTorso.Position or Vector3.zero) - Vector3.new(0, 0.5, 0), size
        basePivot = built:GetPivot()
        armRest = {}
        local torso = built:FindFirstChild("Torso")
        for _, name in ipairs({"Left Arm", "Right Arm"}) do
            local arm = built:FindFirstChild(name)
            if torso and arm then armRest[arm] = torso.CFrame:ToObjectSpace(arm.CFrame) end
        end
        local distance = size.Y / 0.72 / (2 * math.tan(rad(FOV) / 2))
        baseDistance, camDistance = distance, distance
        camera.CFrame = CFrame.lookAt(boxCenter + Vector3.new(0, 0.4, -distance), boxCenter)
        statusLabel.Visible = false
    end

    local function ensureModel(force)
        if building or (model and not force) then return end
        building = true
        statusLabel.Visible = true
        statusLabel.Text = "Loading your avatar..."
        task.spawn(function()
            local built = fetchModel()
            building = false
            if built then
                installModel(built)
            else
                statusLabel.Text = "Could not load your avatar"
            end
        end)
    end

    -- shot, hit and kill tests
    local function playPreset(name, volume)
        for _, entry in ipairs(Config.shotSounds or {}) do
            if entry.name == name then
                local sound = Instance.new("Sound")
                sound.Name = "PreviewSound"
                sound.SoundId = entry.id
                sound.Volume = volume
                pcall(function() SilentAim.bulletEffects.ownSounds[sound] = true end)
                sound.Parent = holder
                sound:Play()
                task.delay(4, function() sound:Destroy() end)
                return
            end
        end
    end

    local function spawnFx(part, lifetime)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Parent = viewport
        task.delay(lifetime, function() part:Destroy() end)
    end

    local function fire()
        if state.PreviewWeapon and muzzle.Parent then
            local origin = muzzle.CFrame
            if state.MuzzleFlash then
                local flash = Instance.new("Part")
                flash.Shape = Enum.PartType.Ball
                flash.Size = Vector3.one * 0.5 * state.MuzzleFlashSize
                flash.Color = state.MuzzleFlashColor
                flash.CFrame = origin
                spawnFx(flash, 0.07)
            end
            if state.BulletTracers then
                local tracer = Instance.new("Part")
                local width = math.max(state.BulletTracerWidth * 0.4, 0.03)
                tracer.Size = Vector3.new(width, width, 40)
                tracer.Color = state.BulletTracerColor
                tracer.Transparency = 1 - state.BulletTracerOpacity / 100
                tracer.CFrame = origin * CFrame.new(0, 0, -20)
                spawnFx(tracer, math.min(state.BulletTracerLifetime, 0.4))
            end
        end
        -- the sound always plays, so a preset can be auditioned with the override still off
        playPreset(state.ShotSoundPreset, state.ShotSoundVolume)
    end

    local function updateEsp(width, height)
        local half = boxSize / 2
        local minX, minY, maxX, maxY = huge, huge, -huge, -huge
        for sx = -1, 1, 2 do
            for sy = -1, 1, 2 do
                for sz = -1, 1, 2 do
                    local point = project(boxCenter + Vector3.new(half.X * sx, half.Y * sy, half.Z * sz), width, height)
                    if point then
                        minX, maxX = minn(minX, point.X), maxn(maxX, point.X)
                        minY, maxY = minn(minY, point.Y), maxn(maxY, point.Y)
                    end
                end
            end
        end
        if minX == huge then return end
        local boxWidth, boxHeight = maxX - minX, maxY - minY
        local color = state.ESPColor

        local full = state.ShowBox and state.BoxStyle == "Full"
        box.Visible = full
        if full then
            box.Position = UDim2.fromOffset(minX, minY)
            box.Size = UDim2.fromOffset(boxWidth, boxHeight)
            box.BackgroundColor3 = color
            box.BackgroundTransparency = state.BoxFill and 0.85 or 1
            boxStroke.Color = color
        end

        local bracket = state.ShowBox and state.BoxStyle == "Corners"
        local length = minn(boxWidth, boxHeight) * 0.25
        local segments = {
            {Vector2.new(minX, minY), Vector2.new(minX + length, minY)}, {Vector2.new(minX, minY), Vector2.new(minX, minY + length)},
            {Vector2.new(maxX, minY), Vector2.new(maxX - length, minY)}, {Vector2.new(maxX, minY), Vector2.new(maxX, minY + length)},
            {Vector2.new(minX, maxY), Vector2.new(minX + length, maxY)}, {Vector2.new(minX, maxY), Vector2.new(minX, maxY - length)},
            {Vector2.new(maxX, maxY), Vector2.new(maxX - length, maxY)}, {Vector2.new(maxX, maxY), Vector2.new(maxX, maxY - length)},
        }
        for i, line in ipairs(corners) do
            if bracket then setLine(line, segments[i][1], segments[i][2], color, 1.5) else line.Visible = false end
        end

        local liveHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local ratio = liveHumanoid and math.clamp(liveHumanoid.Health / maxn(liveHumanoid.MaxHealth, 1), 0, 1) or 1
        healthBack.Visible = state.ShowHealth
        if state.ShowHealth then
            healthBack.Position = UDim2.fromOffset(minX - 8, minY)
            healthBack.Size = UDim2.fromOffset(4, boxHeight)
            healthFill.Size = UDim2.fromScale(1, ratio)
            healthFill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 1, 1)
        end

        local textSize = state.TextSize
        nameLabel.Visible = state.ShowName
        if state.ShowName then
            nameLabel.TextSize = textSize
            nameLabel.TextColor3 = color
            nameLabel.Text = LocalPlayer.DisplayName
            nameLabel.Size = UDim2.fromOffset(200, textSize + 2)
            nameLabel.Position = UDim2.fromOffset((minX + maxX) / 2 - 100, minY - textSize - 4)
        end

        local lines = {}
        if state.ShowDistance then lines[#lines + 1] = "[24m]" end
        if state.ShowTool and state.PreviewWeapon then lines[#lines + 1] = "Blaster" end
        infoLabel.Visible = #lines > 0
        if #lines > 0 then
            infoLabel.TextSize = textSize
            infoLabel.TextColor3 = color
            infoLabel.Text = table.concat(lines, "\n")
            infoLabel.Size = UDim2.fromOffset(200, (textSize + 2) * #lines)
            infoLabel.Position = UDim2.fromOffset((minX + maxX) / 2 - 100, maxY + 2)
        end

        if state.ShowTracer then
            local origin = state.TracerOrigin == "Center" and Vector2.new(width / 2, height / 2) or Vector2.new(width / 2, height)
            setLine(tracerLine, origin, Vector2.new((minX + maxX) / 2, maxY), color, state.TracerThickness)
        else
            tracerLine.Visible = false
        end

        local pairsList = model:FindFirstChild("UpperTorso") and SKELETON_R15 or SKELETON_R6
        for i, line in ipairs(skeletonLines) do
            local pair = state.ShowSkeleton and pairsList[i]
            local a = pair and model:FindFirstChild(pair[1])
            local b = pair and model:FindFirstChild(pair[2])
            local pa = a and project(a.Position, width, height)
            local pb = b and project(b.Position, width, height)
            if pa and pb then setLine(line, pa, pb, color, 1.5) else line.Visible = false end
        end

        noteLabel.Text = state.ESP and "" or "ESP is switched off in game, this shows your ESP settings"
    end

    local gunShown = false
    local lastSkyCheck = 0
    local function update(dt)
        if not model then return end
        local size = holder.AbsoluteSize
        if size.X < 10 or size.Y < 10 then return end

        if state.PreviewSpin and not dragging then yaw += dt * 0.7 end
        model:PivotTo(basePivot * CFrame.Angles(0, yaw, 0))
        camera.CFrame = CFrame.lookAt(boxCenter + Vector3.new(0, 0.4, -camDistance), boxCenter)

        local wantGun = state.PreviewWeapon
        local wantParent = wantGun and viewport or nil
        if gun.Parent ~= wantParent then gun.Parent = wantParent end

        -- arms return to their rest pose every frame, then take the gun pose when it is held
        local torso = model:FindFirstChild("Torso")
        if torso then
            for arm, rest in pairs(armRest) do
                if arm.Parent then arm.CFrame = torso.CFrame * rest end
            end
        end
        if wantGun then
            local rightArm, leftArm = model:FindFirstChild("Right Arm"), model:FindFirstChild("Left Arm")
            if gunOffset and torso and rightArm and leftArm then
                local tcf = torso.CFrame
                local sway = math.sin(os.clock() * 1.6) * 0.03
                local rShoulder = tcf:PointToWorldSpace(Vector3.new(1.5, 0.5, 0))
                local lShoulder = tcf:PointToWorldSpace(Vector3.new(-1.5, 0.5, 0))

                -- the gun sits close in front of the chest with the barrel level, then both arms reach for its grips
                local look = tcf:VectorToWorldSpace(Vector3.new(-0.04, 0.03 + sway, -1)).Unit
                local gunRight = look:Cross(tcf.UpVector).Unit
                local gunUp = gunRight:Cross(look).Unit
                local center = tcf:PointToWorldSpace(Vector3.new(0.3, 0.5, -0.9 - gunLength * 0.2))
                gun:PivotTo(CFrame.fromMatrix(center, gunRight, gunUp, -look) * gunOffset)

                local rearGrip = center - look * (gunLength * 0.12) - gunUp * (gunHeight * 0.3)
                local foreGrip = center + look * (gunLength * 0.08) - gunUp * (gunHeight * 0.15)
                rightArm.CFrame = armFrame(rShoulder, (rearGrip - rShoulder).Unit, tcf.RightVector)
                leftArm.CFrame = armFrame(lShoulder, (foreGrip - lShoulder).Unit, tcf.RightVector)
            else
                gun:PivotTo(model:GetPivot() * GUN_OFFSET)
            end
        end

        -- accessories follow their body part after the arms and gun have been posed
        for _, link in ipairs(accessoryLinks) do
            if link.handle.Parent and link.part.Parent then
                link.handle.CFrame = link.part.CFrame * link.offset
            end
        end

        syncChams()
        syncWrap()
        if #wrapTextures > 0 and state.WeaponWrapAnimate then
            wrapScroll = (wrapScroll + dt * state.WeaponWrapSpeed * 0.2) % state.WeaponWrapScale
            for _, texture in ipairs(wrapTextures) do
                texture.OffsetStudsU = wrapScroll
                texture.OffsetStudsV = wrapScroll * 0.6
            end
        end

        local now = os.clock()
        if now - lastSkyCheck > 0.15 then -- was 0.5s, switching the skybox felt laggy in here
            lastSkyCheck = now
            syncSky()
        end

        updateEsp(size.X, size.Y)
    end

    -- drag to turn the avatar, scroll to zoom
    local catcher = Instance.new("TextButton")
    catcher.BackgroundTransparency = 1
    catcher.Text = ""
    catcher.AutoButtonColor = false
    catcher.Size = UDim2.fromScale(1, 1)
    catcher.ZIndex = 5
    catcher.Parent = holder
    catcher.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, lastX = true, input.Position.X
            local connection
            connection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    connection:Disconnect()
                end
            end)
        end
    end)
    catcher.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            yaw += (input.Position.X - lastX) * 0.01
            lastX = input.Position.X
        end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not Config.previewPage.Visible then return end
        local mouse = UserInputService:GetMouseLocation()
        local pos, size = holder.AbsolutePosition, holder.AbsoluteSize
        if mouse.X < pos.X or mouse.X > pos.X + size.X or mouse.Y < pos.Y or mouse.Y > pos.Y + size.Y then return end
        camDistance = clamp(camDistance - input.Position.Z * baseDistance * 0.12, baseDistance * 0.35, baseDistance * 2.5)
    end))

    Config.previewPage:GetPropertyChangedSignal("Visible"):Connect(function()
        if Config.previewPage.Visible then
            ensureModel(false)
            syncSky() -- don't wait up to 0.15s for the first frame to pick up the current skybox
        end
    end)
    trackConnection(RunService.RenderStepped:Connect(function(dt)
        if Config.previewPage.Visible then pcall(update, dt) end
    end))

    createSection("Preview")
    createToggle("Hold Weapon", "PreviewWeapon")
    createToggle("Spin Avatar", "PreviewSpin")
    do
        local reload = createRowButton(createRow("Avatar"), "RELOAD", 90)
        reload.MouseButton1Click:Connect(function() ensureModel(true) end)
    end
    do
        local resetBtn = createRowButton(createRow("Camera"), "RESET VIEW", 90)
        resetBtn.MouseButton1Click:Connect(function()
            yaw = rad(30)
            camDistance = baseDistance
        end)
    end

    createSection("Test")
    do
        local function testRow(label, text, callback)
            createRowButton(createRow(label), text, 90).MouseButton1Click:Connect(callback)
        end
        testRow("Shot Sound", "FIRE", fire)
        testRow("Hit Sound", "HIT", function() playPreset(state.HitSoundPreset, state.HitSoundVolume) end)
        testRow("Kill Sound", "KILL", function() playPreset(state.KillSoundPreset, 1) end)

        -- Muzzle Flash/Bullet Tracers live on the Visual page; this just shows whether FIRE will draw them,
        -- rather than duplicating those toggles here under a second checkbox for the same state key
        local _, fxLabel = createRow("", 18)
        fxLabel.Size = UDim2.new(1, -4, 1, 0) -- this row has no checkbox, give the status text the full width
        fxLabel.Font = Enum.Font.Gotham
        fxLabel.TextSize = 11
        fxLabel.TextColor3 = THEME.Dim
        trackConnection(RunService.RenderStepped:Connect(function()
            if not Config.previewPage.Visible then return end
            fxLabel.Text = string.format("Muzzle Flash: %s  \xc2\xb7  Bullet Tracers: %s",
                state.MuzzleFlash and "ON" or "off", state.BulletTracers and "ON" or "off")
        end))
    end

    Config.cleanups[#Config.cleanups + 1] = function()
        Config.onSkyChanged = nil
        restoreChams()
        pcall(function() holder:Destroy() end)
        pcall(function() gun:Destroy() end)
    end

    syncSky()
end)

--// Movement tab
currentPage = movementPage
Config.movementBody = createSection("Movement")

setFlyEnabled = Module.begin("Flight", "Fly", function(enabled)
    if enabled then
        if not fly.start() then state.Fly = false end
    else
        fly.stop()
    end
end)

createSlider("Flight Speed", "FlySpeed", 10, 300, 5)
createCycle("Flight Mode", "FlyMode", {"Velocity", "Swim"}, function()
    if state.Fly then fly.start() end
end)
createHotkeyRow("Flight Hotkey", "FlyKey")

local setSprintEnabled = Module.begin("Sprint Boost", "Sprint", function(enabled)
    if enabled then Config.sprint.start() else Config.sprint.stop() end
end)
createSlider("Sprint Speed", "SprintSpeed", 16, 300, 1)
createHotkeyRow("Sprint Hotkey", "SprintKey")

Module.finish()
Module.solo("Noclip", "Noclip", function(enabled)
    if enabled then noclip.start() else noclip.stop() end
end)

do
    local conn = nil
    local hum = nil
    local lastRoot = nil
    local savedAutoRotate = nil

    local function restore()
        if hum and hum.Parent and savedAutoRotate ~= nil then
            pcall(function() hum.AutoRotate = savedAutoRotate end)
        end
        if lastRoot and lastRoot.Parent then
            local cam = workspace.CurrentCamera
            local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 1e-3 then
                pcall(function()
                    lastRoot.CFrame = CFrame.new(lastRoot.Position, lastRoot.Position + flat.Unit)
                end)
            end
        end
        hum = nil
        lastRoot = nil
        savedAutoRotate = nil
    end

    local function stop()
        if conn then
            conn:Disconnect()
            conn = nil
        end
        restore()
        state.Spin = false
    end

    local function start()
        stop()
        state.Spin = true
        conn = RunService.Stepped:Connect(function(_, dt)
            local char = LocalPlayer.Character
            local h = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not h or not root or h.Health <= 0 or h.Sit then return end
            if h:GetState() == Enum.HumanoidStateType.Physics then return end

            if h ~= hum then
                restore()
                hum = h
                savedAutoRotate = h.AutoRotate
            end
            if h.AutoRotate then h.AutoRotate = false end
            lastRoot = root

            root.CFrame = root.CFrame * CFrame.Angles(0, rad(state.SpinSpeed) * minn(dt, 0.1), 0)
        end)
    end

    createSection("Jump & Spin")
    Module.begin("Spin Bot", "Spin", function(enabled)
        if enabled then start() else stop() end
    end)
    createSlider("Spin Speed (deg/sec)", "SpinSpeed", 30, 20000, 50)
    Config.stopSpin = stop
end
Module.finish()

;(function()
    local jumpHumanoid, savedUseJumpPower, savedJumpPower = nil, nil, nil
    local savedGravity = nil

    local function restoreJump()
        if jumpHumanoid and jumpHumanoid.Parent then
            jumpHumanoid.JumpPower = savedJumpPower
            jumpHumanoid.UseJumpPower = savedUseJumpPower
        end
        jumpHumanoid = nil
    end

    local function restoreGravity()
        if savedGravity then workspace.Gravity = savedGravity end
        savedGravity = nil
    end

    -- hold space: jumps again the moment you land, and steers the air speed towards BhopSpeed
    trackConnection(RunService.Heartbeat:Connect(function()
        if not state.Bhop then return end
        if UserInputService:GetFocusedTextBox() or not UserInputService:IsKeyDown(Enum.KeyCode.Space) then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit then return end

        if humanoid.FloorMaterial ~= Enum.Material.Air then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            return
        end

        local direction = humanoid.MoveDirection
        if direction.Magnitude < 0.1 then return end
        local velocity = root.AssemblyLinearVelocity
        local horizontal = Vector3.new(velocity.X, 0, velocity.Z):Lerp(direction.Unit * state.BhopSpeed, 0.12)
        root.AssemblyLinearVelocity = Vector3.new(horizontal.X, velocity.Y, horizontal.Z)
    end))

    Module.begin("Bunny Hop", "Bhop")
    createSlider("Air Speed", "BhopSpeed", 16, 150, 1)
    Module.finish()

    Module.solo("Infinite Jump", "InfJump")
    Module.begin("Jump Boost", "JumpBoost")
    createSlider("Jump Power", "JumpPowerValue", 50, 300, 5)
    Module.begin("Low Gravity", "LowGravity")
    createSlider("Gravity", "GravityValue", 10, 196, 1)
    Module.finish()

    trackConnection(UserInputService.JumpRequest:Connect(function()
        if not state.InfJump then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end))

    -- reapplied every frame: respawns and game scripts reset both values
    trackConnection(RunService.Heartbeat:Connect(function()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if state.JumpBoost and humanoid then
            if humanoid ~= jumpHumanoid then
                restoreJump()
                jumpHumanoid = humanoid
                savedUseJumpPower, savedJumpPower = humanoid.UseJumpPower, humanoid.JumpPower
            end
            humanoid.UseJumpPower = true
            humanoid.JumpPower = state.JumpPowerValue
        else
            restoreJump()
        end

        if state.LowGravity then
            savedGravity = savedGravity or workspace.Gravity
            workspace.Gravity = state.GravityValue
        else
            restoreGravity()
        end
    end))

    Config.cleanups[#Config.cleanups + 1] = function()
        restoreJump()
        restoreGravity()
    end
end)()

--// Pizzasploit HUD module -- a small floating overlay, independent of the menu. Elements: logo, title,
-- name, avatar, FPS, ping, lock status, clock, session timer, player count, speed, position, a
-- frame-time graph and a list of active modules. Everything is configured from the
-- "Pizzasploit HUD" section of the Settings tab (presets, element chips, look, anchor).
Config.hud = (function()
    local hudGui, container, rows = nil, nil, nil
    local conn, pingAt, fpsClock, fpsFrames = nil, 0, 0, 0
    local avatarLoaded = false

    local WIDTH = 260
    local MARGIN = 12
    local GRAPH_BARS, GRAPH_H = 47, 22
    local GOOD, WARN, BAD = Color3.fromRGB(90, 220, 120), Color3.fromRGB(240, 200, 70), Color3.fromRGB(240, 85, 85)
    local root, outline, badge = nil, nil, nil
    local isEditing = false
    local graphBars, graphSamples, graphAcc, graphN = {}, {}, 0, 0
    local motionAt, modulesAt, lastModules = 0, 0, nil
    local dragging, dragStart, dragOrigin = false, nil, nil

    local function outlineColor()
        return isEditing and THEME.On or THEME.CardLine
    end

    local function newLabel(parent, font, size, color)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = font
        label.TextSize = size
        label.TextColor3 = color
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = parent
        return label
    end

    local function newRow(order, height)
        local row = Instance.new("Frame")
        row.LayoutOrder = order
        row.BackgroundTransparency = 1
        row.Size = UDim2.new(1, 0, 0, height)
        row.Parent = container
        return row
    end

    local LABEL = Color3.fromRGB(170, 170, 170)

    -- returns the value label; its parent is the whole tile
    local function statTile(parent, order, name)
        local tile = Instance.new("Frame")
        tile.LayoutOrder = order
        tile.BackgroundColor3 = THEME.Window
        tile.BackgroundTransparency = 0.1
        tile.BorderSizePixel = 0
        tile.Size = UDim2.new(1 / 3, -4, 1, 0)
        tile.Parent = parent
        round(tile, 7)
        newStroke(tile, THEME.CardLine, 1)

        local value = newLabel(tile, Enum.Font.GothamBold, 15, THEME.On)
        value.Position = UDim2.fromOffset(0, 5)
        value.Size = UDim2.new(1, 0, 0, 18)
        value.TextXAlignment = Enum.TextXAlignment.Center
        value.Text = "--"
        local key = newLabel(tile, Enum.Font.GothamMedium, 10, LABEL)
        key.Position = UDim2.fromOffset(0, 23)
        key.Size = UDim2.new(1, 0, 0, 12)
        key.TextXAlignment = Enum.TextXAlignment.Center
        key.Text = name
        return value
    end

    -- the saved position is clamped for display only, so a smaller window does not overwrite it
    local function clampToScreen(x, y)
        local screen, size = hudGui.AbsoluteSize, root.AbsoluteSize
        if screen.X <= 0 or screen.Y <= 0 then return x, y end
        return clamp(x, 0, maxn(screen.X - size.X, 0)), clamp(y, 0, maxn(screen.Y - size.Y, 0))
    end

    local function place()
        if not root then return end
        local x, y
        if state.HUDMoved then
            x, y = clampToScreen(state.HUDX, state.HUDY)
        else
            -- until it is dragged it sits in the bottom left corner
            x, y = MARGIN, maxn(hudGui.AbsoluteSize.Y - root.AbsoluteSize.Y - MARGIN, 0)
        end
        root.Position = UDim2.fromOffset(x, y)
    end

    local function setEditing(editing)
        isEditing = editing
        if not editing then dragging = false end
        badge.Visible = editing
        outline.Color = outlineColor()
    end

    local function ensureGui()
        if hudGui and hudGui.Parent then return end
        hudGui = Instance.new("ScreenGui")
        hudGui.Name = randomName()
        hudGui.ResetOnSpawn = false
        hudGui.IgnoreGuiInset = true
        hudGui.DisplayOrder = 11 -- above the menu, so it can always be grabbed
        hudGui.Parent = getGuiParent()

        root = Instance.new("Frame")
        root.Name = randomName()
        root.BackgroundColor3 = THEME.Shell
        root.BackgroundTransparency = 0.25
        root.BorderSizePixel = 0
        root.Size = UDim2.fromOffset(WIDTH, 0)
        root.Parent = hudGui
        round(root, 10)
        outline = newStroke(root, THEME.CardLine, 1)

        local topo = Instance.new("ImageLabel")
        topo.BackgroundTransparency = 1
        topo.Size = UDim2.fromScale(1, 1)
        topo.ImageColor3 = Color3.new(1, 1, 1)
        topo.ImageTransparency = 0.45 -- kept faint so it never competes with the text
        topo.ScaleType = Enum.ScaleType.Tile -- keeps the pattern near menu scale instead of shrinking it
        topo.TileSize = UDim2.fromOffset(500, 500)
        topo.Image = Config.topo.Image
        topo.Parent = root
        round(topo, 10)
        trackConnection(Config.topo:GetPropertyChangedSignal("Image"):Connect(function()
            topo.Image = Config.topo.Image
        end))

        container = Instance.new("Frame")
        container.Name = randomName()
        container.BackgroundTransparency = 1
        container.AutomaticSize = Enum.AutomaticSize.Y
        container.Size = UDim2.fromOffset(WIDTH, 0)
        container.ZIndex = 2
        container.Parent = root

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 10)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.Parent = container

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 8)
        layout.Parent = container

        local header = newRow(0, 26)
        local headerLayout = Instance.new("UIListLayout")
        headerLayout.FillDirection = Enum.FillDirection.Horizontal
        headerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        headerLayout.SortOrder = Enum.SortOrder.LayoutOrder
        headerLayout.Padding = UDim.new(0, 8)
        -- logo + title sit in their own frame so the clock can pin to the right edge
        local left = Instance.new("Frame")
        left.BackgroundTransparency = 1
        left.Size = UDim2.fromScale(1, 1)
        left.Parent = header
        headerLayout.Parent = left

        local logo = Instance.new("ImageLabel")
        logo.LayoutOrder = 0
        logo.BackgroundTransparency = 1
        logo.Size = UDim2.fromOffset(26, 26)
        logo.ScaleType = Enum.ScaleType.Fit
        logo.Parent = left
        -- mirror the sidebar logo: loading the same id twice reports success without resolving the texture
        logo.Image = Config.logo.Image
        trackConnection(Config.logo:GetPropertyChangedSignal("Image"):Connect(function()
            logo.Image = Config.logo.Image
        end))

        local title = newLabel(left, Enum.Font.GothamBlack, 13, THEME.On)
        title.LayoutOrder = 1
        title.Size = UDim2.fromOffset(110, 26)
        title.Text = CFG.TITLE_TEXT

        local divider = newRow(1, 1)
        divider.BackgroundTransparency = 0
        divider.BackgroundColor3 = THEME.CardLine
        divider.BorderSizePixel = 0

        local user = newRow(2, 20)
        local userLayout = Instance.new("UIListLayout")
        userLayout.FillDirection = Enum.FillDirection.Horizontal
        userLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        userLayout.SortOrder = Enum.SortOrder.LayoutOrder
        userLayout.Padding = UDim.new(0, 6)
        userLayout.Parent = user

        local avatar = Instance.new("ImageLabel")
        avatar.LayoutOrder = 0
        avatar.BackgroundColor3 = THEME.Row
        avatar.BorderSizePixel = 0
        avatar.Size = UDim2.fromOffset(20, 20)
        avatar.Parent = user
        round(avatar, 10)

        local nameLabel = newLabel(user, Enum.Font.GothamBold, 13, THEME.On)
        nameLabel.LayoutOrder = 1
        nameLabel.Size = UDim2.fromOffset(180, 20)
        nameLabel.Text = LocalPlayer.DisplayName

        -- frame-time graph: one thin bar per sample, filled in by updateStats
        local graph = newRow(11, GRAPH_H)
        table.clear(graphBars)
        for i = 1, GRAPH_BARS do
            local bar = Instance.new("Frame")
            bar.AnchorPoint = Vector2.new(0, 1)
            bar.Position = UDim2.fromOffset((i - 1) * 5, GRAPH_H)
            bar.Size = UDim2.fromOffset(4, 2)
            bar.BackgroundColor3 = THEME.On
            bar.BorderSizePixel = 0
            bar.Visible = false
            bar.Parent = graph
            graphBars[i] = bar
        end

        local activeLabel = newLabel(container, Enum.Font.GothamMedium, 10, THEME.Text)
        activeLabel.LayoutOrder = 12
        activeLabel.AutomaticSize = Enum.AutomaticSize.Y
        activeLabel.Size = UDim2.new(1, 0, 0, 0)
        activeLabel.TextWrapped = true
        activeLabel.TextTruncate = Enum.TextTruncate.None
        activeLabel.TextYAlignment = Enum.TextYAlignment.Top
        activeLabel.RichText = true
        activeLabel.Text = ""

        -- flip clock: a regular stat row with one small split card per digit on the value side
        local CARD_W, CARD_H, HALF, FOLD_TIME = 18, 26, 13, 0.14

        local timeRow = newRow(6, CARD_H)
        local timeKey = newLabel(timeRow, Enum.Font.GothamBlack, 11, THEME.On)
        timeKey.Size = UDim2.new(0.5, 0, 1, 0)
        timeKey.Text = "Time"

        local clockBox = Instance.new("Frame")
        clockBox.AnchorPoint = Vector2.new(1, 0)
        clockBox.Position = UDim2.fromScale(1, 0)
        clockBox.Size = UDim2.fromOffset(88, CARD_H)
        clockBox.BackgroundTransparency = 1
        clockBox.Parent = timeRow

        local function flipHalf(card, z, labelPosition)
            local half = Instance.new("Frame")
            half.Size = UDim2.fromOffset(CARD_W, HALF)
            half.BackgroundColor3 = THEME.Button
            half.BorderSizePixel = 0
            half.ClipsDescendants = true
            half.ZIndex = z
            half.Parent = card
            round(half, 3)

            local label = newLabel(half, Enum.Font.GothamBold, 17, THEME.On)
            label.Size = UDim2.fromOffset(CARD_W, CARD_H)
            label.Position = labelPosition
            label.TextXAlignment = Enum.TextXAlignment.Center
            label.TextTruncate = Enum.TextTruncate.None
            label.Text = ""
            return half, label
        end

        local function flipCard(x)
            local card = Instance.new("Frame")
            card.Position = UDim2.fromOffset(x, 0)
            card.Size = UDim2.fromOffset(CARD_W, CARD_H)
            card.BackgroundTransparency = 1
            card.Parent = clockBox

            local _, topText = flipHalf(card, 1, UDim2.fromOffset(0, 0))
            local bottom, bottomText = flipHalf(card, 1, UDim2.fromOffset(0, -HALF))
            bottom.Position = UDim2.fromOffset(0, HALF)

            -- the flaps keep their digit glued to the moving edge, which reads as a falling card
            local topFlap, topFlapText = flipHalf(card, 2, UDim2.new(0, 0, 1, -HALF))
            topFlap.AnchorPoint = Vector2.new(0, 1)
            topFlap.Position = UDim2.fromOffset(0, HALF)
            local bottomFlap, bottomFlapText = flipHalf(card, 3, UDim2.new(0, 0, 1, -CARD_H))
            bottomFlap.Position = UDim2.fromOffset(0, HALF)
            topFlap.Visible, bottomFlap.Visible = false, false

            local hinge = Instance.new("Frame")
            hinge.Position = UDim2.fromOffset(0, HALF)
            hinge.Size = UDim2.fromOffset(CARD_W, 1)
            hinge.BackgroundColor3 = THEME.Ink
            hinge.BackgroundTransparency = 0.6 -- faint, so it does not cut the digit in half
            hinge.BorderSizePixel = 0
            hinge.ZIndex = 4
            hinge.Parent = card

            local current, turn = nil, 0
            return function(digit)
                if digit == current then return end
                local old = current
                current = digit
                turn += 1
                local mine = turn
                if not old then
                    topText.Text, bottomText.Text = digit, digit
                    return
                end

                topText.Text, bottomText.Text = digit, old
                topFlapText.Text, bottomFlapText.Text = old, digit
                topFlap.Size = UDim2.fromOffset(CARD_W, HALF)
                topFlap.BackgroundColor3 = THEME.Button
                topFlap.Visible, bottomFlap.Visible = true, false

                local fall = tween(topFlap, {Size = UDim2.fromOffset(CARD_W, 0), BackgroundColor3 = THEME.Ink},
                    FOLD_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                fall.Completed:Once(function()
                    if mine ~= turn then return end
                    topFlap.Visible = false
                    bottomFlap.Size = UDim2.fromOffset(CARD_W, 0)
                    bottomFlap.BackgroundColor3 = THEME.Ink
                    bottomFlap.Visible = true
                    local land = tween(bottomFlap, {Size = UDim2.fromOffset(CARD_W, HALF), BackgroundColor3 = THEME.Button},
                        FOLD_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    land.Completed:Once(function()
                        if mine ~= turn then return end
                        bottomText.Text = digit
                        bottomFlap.Visible = false
                    end)
                end)
            end
        end

        -- x offsets: HH : MM
        local digits = {}
        for i, x in ipairs({0, 20, 50, 70}) do digits[i] = flipCard(x) end
        local colon = newLabel(clockBox, Enum.Font.GothamBold, 17, LABEL)
        colon.Position = UDim2.fromOffset(40, -1)
        colon.Size = UDim2.fromOffset(8, CARD_H)
        colon.TextXAlignment = Enum.TextXAlignment.Center
        colon.TextTruncate = Enum.TextTruncate.None
        colon.Text = ":"

        local function setClock(text)
            for i = 1, 4 do digits[i](text:sub(i, i)) end
        end

        local tiles = newRow(3, 40)
        local tileLayout = Instance.new("UIListLayout")
        tileLayout.FillDirection = Enum.FillDirection.Horizontal
        tileLayout.SortOrder = Enum.SortOrder.LayoutOrder
        tileLayout.Padding = UDim.new(0, 6)
        tileLayout.Parent = tiles

        rows = {
            tiles = tiles,
            user = user, logo = logo, avatar = avatar, name = nameLabel,
            header = header, left = left, title = title, divider = divider, graph = graph, modules = activeLabel,
            clockRow = timeRow,
            fps = statTile(tiles, 1, "FPS"), ping = statTile(tiles, 2, "PING"), lock = statTile(tiles, 3, "LOCK"),
            setClock = setClock,
        }

        -- drag handle indicator, only shown while the menu is open
        badge = Instance.new("Frame")
        badge.AnchorPoint = Vector2.new(0.5, 0.5)
        badge.Position = UDim2.fromScale(1, 0)
        badge.Size = UDim2.fromOffset(24, 24)
        badge.Active = true
        badge.BackgroundColor3 = THEME.RowActive
        badge.BorderSizePixel = 0
        badge.ZIndex = 3
        badge.Parent = root
        round(badge, 11)
        newStroke(badge, THEME.On, 1)

        local moveIcon = Instance.new("ImageLabel")
        moveIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        moveIcon.Position = UDim2.fromScale(0.5, 0.5)
        moveIcon.Size = UDim2.fromOffset(14, 14)
        moveIcon.BackgroundTransparency = 1
        moveIcon.Image = "rbxassetid://10734900011" -- Lucide move
        moveIcon.ImageColor3 = THEME.On
        moveIcon.ZIndex = 3
        moveIcon.Parent = badge

        local function resize()
            root.Size = UDim2.fromOffset(WIDTH, container.AbsoluteSize.Y)
            place()
        end
        container:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        hudGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
        root:GetPropertyChangedSignal("AbsoluteSize"):Connect(place) -- keeps bottom / right anchors exact after a resize

        -- only the move icon is a drag handle
        badge.InputBegan:Connect(function(input)
            if main.Visible and isPointerBegin(input) then
                dragging = true
                dragStart = input.Position
                dragOrigin = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
            end
        end)
        trackConnection(UserInputService.InputChanged:Connect(function(input)
            if not (dragging and main.Visible and isPointerMove(input)) then return end
            local delta = input.Position - dragStart
            state.HUDX, state.HUDY = clampToScreen(dragOrigin.X + delta.X, dragOrigin.Y + delta.Y)
            state.HUDMoved = true
            place()
        end))
        trackConnection(UserInputService.InputEnded:Connect(function(input)
            if dragging and isPointerBegin(input) then
                dragging = false
                scheduleSave()
            end
        end))
        trackConnection(main:GetPropertyChangedSignal("Visible"):Connect(function()
            setEditing(main.Visible)
        end))

        resize()
        setEditing(main.Visible)
    end

    -- background opacity and position; called whenever one of the look settings changes
    local function applyLook()
        if not root then return end
        root.BackgroundTransparency = clamp(1 - state.HUDOpacity / 100, 0, 1)
        setEditing(isEditing)
        place()
    end

    -- "Title" is logo + name of the script, "Player" is avatar + display name
    local function refreshVisibility()
        if not hudGui then return end
        local headerOn = state.HUDShowTitle
        rows.header.Visible = headerOn
        rows.divider.Visible = headerOn
        rows.left.Visible = state.HUDShowTitle
        rows.user.Visible = state.HUDShowPlayer
        rows.fps.Parent.Visible = state.HUDShowFPS
        rows.ping.Parent.Visible = state.HUDShowPing
        rows.lock.Parent.Visible = state.HUDShowLock
        -- the visible tiles share the full width
        local shown = {}
        for _, value in ipairs({rows.fps, rows.ping, rows.lock}) do
            if value.Parent.Visible then shown[#shown + 1] = value.Parent end
        end
        for _, tile in ipairs(shown) do
            tile.Size = UDim2.new(1 / #shown, -math.ceil(6 * (#shown - 1) / #shown), 1, 0)
        end
        rows.tiles.Visible = #shown > 0
        rows.clockRow.Visible = state.HUDShowClock
        rows.graph.Visible = state.HUDShowGraph
        rows.modules.Visible = state.HUDShowModules
        hudGui.Enabled = state.HUDEnabled
        modulesAt, lastModules = 0, nil
        applyLook()

        if state.HUDShowPlayer and not avatarLoaded then
            avatarLoaded = true
            task.spawn(function()
                local ok, content = pcall(function()
                    return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                end)
                if ok and rows and rows.avatar then rows.avatar.Image = content end
            end)
        end
    end

    -- tries the same source the native stats pane uses, then the ping API (client access to it
    -- has varied across Roblox versions); shows "--" rather than guess if neither is available
    local function getPing()
        local ok, stats = pcall(function() return game:GetService("Stats") end)
        if ok and stats then
            local ok2, value = pcall(function() return stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            if ok2 and type(value) == "number" then return value end
        end
        local ok3, ms = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end)
        if ok3 and type(ms) == "number" then return ms end
        return nil
    end

    -- green / yellow / red for a stat; higherIsBetter flips the direction (fps) versus (ping, frame time)
    local function tone(value, good, warn, higherIsBetter)
        if higherIsBetter then
            return value >= good and GOOD or (value >= warn and WARN or BAD)
        end
        return value <= good and GOOD or (value <= warn and WARN or BAD)
    end

    -- state key, label shown in the Active list
    local MODULE_LIST = {
        {"ESP", "ESP"}, {"Lock", "Aimbot"}, {"SilentAim", "Silent Aim"}, {"TriggerBot", "Trigger Bot"},
        {"Fly", "Fly"}, {"Sprint", "Sprint"}, {"Noclip", "Noclip"}, {"Spin", "Spin Bot"},
        {"FakeLag", "Fake Lag"}, {"AntiFling", "Anti Fling"}, {"AntiAFK", "Anti AFK"}, {"TungMode", "Tung Mode"},
        {"RageTP", "Teleport Strafe"}, {"AntiAim", "Anti-Aim"}, {"HitboxOn", "Hitbox Expander"},
        {"AutoFire", "Auto Fire"}, {"RapidFire", "Rapid Fire"},
    }

    -- everything that does not need to refresh every frame; runs ten times a second
    local function updateStats(now)
        if state.HUDShowClock then
            rows.setClock(os.date("%H%M"))
        end

        if state.HUDShowGraph then
            if graphN > 0 then
                table.insert(graphSamples, graphAcc / graphN * 1000)
                while #graphSamples > GRAPH_BARS do table.remove(graphSamples, 1) end
            end
            local offset = GRAPH_BARS - #graphSamples
            for i = 1, GRAPH_BARS do
                local sample = graphSamples[i - offset]
                local bar = graphBars[i]
                if sample and i > offset then
                    bar.Size = UDim2.fromOffset(4, maxn(2, floor(clamp(sample / 33.3, 0, 1) * GRAPH_H + 0.5)))
                    bar.BackgroundColor3 = tone(sample, 18, 33, false)
                    bar.Visible = true
                else
                    bar.Visible = false
                end
            end
        end
        graphAcc, graphN = 0, 0

        if state.HUDShowModules and now >= modulesAt then
            modulesAt = now + 0.25
            local names = {}
            for _, entry in ipairs(MODULE_LIST) do
                if state[entry[1]] then names[#names + 1] = entry[2] end
            end
            local text
            if #names == 0 then
                text = '<font color="rgb(170,170,170)">No active modules</font>'
            else
                text = '<font face="GothamBlack" color="rgb(255,255,255)">ACTIVE</font>\n' .. table.concat(names, "  ·  ")
            end
            if text ~= lastModules then
                lastModules = text
                rows.modules.Text = text
            end
        end
    end

    local function step(dt)
        if not (state.HUDEnabled and rows) then return end
        fpsClock = fpsClock + dt
        fpsFrames = fpsFrames + 1
        graphAcc += dt
        graphN += 1
        local now = os.clock()
        if fpsClock >= 0.5 then
            local fps = fpsFrames / fpsClock
            if state.HUDShowFPS then
                rows.fps.Text = tostring(floor(fps + 0.5))
                rows.fps.TextColor3 = tone(fps, 55, 30, true)
            end
            fpsClock, fpsFrames = 0, 0
        end
        if now >= pingAt then
            pingAt = now + 1
            if state.HUDShowPing then
                local ping = getPing()
                rows.ping.Text = ping and (tostring(floor(ping + 0.5)) .. "ms") or "--"
                rows.ping.TextColor3 = ping and tone(ping, 80, 160, false) or THEME.On
            end
        end
        if state.HUDShowLock then
            rows.lock.Text = state.Lock and "ON" or "OFF"
            rows.lock.TextColor3 = state.Lock and GOOD or THEME.Text
        end
        if now >= motionAt then
            motionAt = now + 0.1
            updateStats(now)
        end
    end

    local function apply()
        if state.HUDEnabled then
            ensureGui()
            refreshVisibility()
            if not conn then conn = RunService.Heartbeat:Connect(step) end
        else
            if conn then conn:Disconnect(); conn = nil end
            if hudGui then hudGui.Enabled = false end
        end
    end

    Config.refresh.HUDX = place
    Config.refresh.HUDY = place
    Config.cleanups[#Config.cleanups + 1] = function()
        if conn then conn:Disconnect() end
        if hudGui then pcall(function() hudGui:Destroy() end) end
    end

    local function resetPosition()
        state.HUDMoved = false
        place()
        scheduleSave()
    end

    return {
        apply = apply, refreshVisibility = refreshVisibility, refreshLook = applyLook,
        place = place, reset = resetPosition,
    }
end)()

--// Settings tab
currentPage = settingsPage
Config.generalBody = createSection("General")
createHotkeyRow("Menu Hotkey", "MenuKey")
createToggle("Keep Local Copy For Rejoin", "KeepLocalCopy", function(enabled)
    if enabled and Config.captureLocalCopy then task.spawn(Config.captureLocalCopy) end
end)

createSection("Pizzasploit HUD")
do
    local hud = Config.hud

    -- id (the HUDShow<id> state key), text on the chip
    -- Title = logo + script name, Player = avatar + display name
    local ELEMENTS = {
        {"Title", "Title"}, {"Player", "Player"}, {"FPS", "FPS"}, {"Ping", "Ping"},
        {"Lock", "Lock"}, {"Clock", "Time"}, {"Graph", "Graph"}, {"Modules", "Active"},
    }
    local function onChip()
        hud.refreshVisibility()
    end

    local function heading(text)
        local _, label = createRow(text:upper(), 22)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 10
        label.TextColor3 = THEME.Dim
        label.Size = UDim2.new(1, -10, 1, 0)
    end

    -- wrapping row of pill toggles; replaces a column of checkboxes
    local function createChips(items)
        local holder = Instance.new("Frame")
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.new(1, -6, 0, 0)
        holder.AutomaticSize = Enum.AutomaticSize.Y
        holder.Parent = TabBar.section or currentPage

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Wraps = true
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = holder

        for order, item in ipairs(items) do
            local key = "HUDShow" .. item[1]
            local chip = Instance.new("TextButton")
            chip.LayoutOrder = order
            chip.AutoButtonColor = false
            chip.AutomaticSize = Enum.AutomaticSize.X
            chip.Size = UDim2.fromOffset(0, 24)
            chip.Font = Enum.Font.GothamMedium
            chip.TextSize = 11
            chip.Text = item[2]
            chip.BackgroundColor3 = state[key] and THEME.Accent or THEME.Button
            chip.TextColor3 = state[key] and THEME.Ink or THEME.Text
            chip.Parent = holder
            round(chip, 12)
            local stroke = newStroke(chip, state[key] and THEME.Accent or THEME.ButtonLine, 1)
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 12)
            pad.PaddingRight = UDim.new(0, 12)
            pad.Parent = chip

            local function draw()
                local on = state[key] and true or false
                tween(chip, {BackgroundColor3 = on and THEME.Accent or THEME.Button, TextColor3 = on and THEME.Ink or THEME.Text}, 0.12)
                tween(stroke, {Color = on and THEME.Accent or THEME.ButtonLine}, 0.12)
            end

            local function set(value)
                if state[key] == value then draw() return end
                state[key] = value
                draw()
                pcall(onChip)
                scheduleSave()
            end

            chip.MouseButton1Click:Connect(function() set(not state[key]) end)
            Config.toggles[key] = set
            Config.refresh[key] = draw
        end
    end

    createToggle("Enabled", "HUDEnabled", function() hud.apply() end)

    heading("Elements")
    createChips(ELEMENTS)

    createSlider("Opacity (%)", "HUDOpacity", 20, 100, 5, function() hud.refreshLook() end)
    do
        local row = createRow("", 32)
        local resetButton = createRowButton(row, "RESET POSITION", 130)
        resetButton.Position = UDim2.new(0.5, -65, 0.5, -10)
        addHover(resetButton, function() return THEME.Button end)
        resetButton.MouseButton1Click:Connect(function() hud.reset() end)
    end

    -- config loads go through Config.after, which runs these
    Config.visualApplies[#Config.visualApplies + 1] = function()
        hud.refreshVisibility()
    end
end

createSection("Configs")
do
    local nameRow = createRow("", 32)
    local nameBox = Instance.new("TextBox")
    nameBox.Position = UDim2.fromOffset(8, 5)
    nameBox.Size = UDim2.new(1, -96, 0, 22)
    nameBox.BackgroundColor3 = THEME.Button
    nameBox.BorderSizePixel = 0
    nameBox.Font = Enum.Font.GothamMedium
    nameBox.TextSize = 12
    nameBox.TextColor3 = THEME.Text
    nameBox.PlaceholderText = "Config name..."
    nameBox.PlaceholderColor3 = THEME.Dim
    nameBox.Text = ""
    nameBox.ClearTextOnFocus = false
    nameBox.TextXAlignment = Enum.TextXAlignment.Left
    nameBox.Parent = nameRow
    round(nameBox, 3)
    local nameOutline = newStroke(nameBox, THEME.ButtonLine, 1.5)
    nameOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local namePad = Instance.new("UIPadding")
    namePad.PaddingLeft = UDim.new(0, 8)
    namePad.Parent = nameBox

    local saveButton = createRowButton(nameRow, "SAVE", 70)
    addHover(saveButton, function() return THEME.Button end)

    local listFrame = Instance.new("Frame")
    listFrame.Name = "ConfigList"
    listFrame.Size = UDim2.new(1, 0, 0, 0)
    listFrame.AutomaticSize = Enum.AutomaticSize.Y
    listFrame.BackgroundTransparency = 1
    listFrame.Parent = TabBar.section

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    local emptyNote = Instance.new("TextLabel")
    emptyNote.LayoutOrder = 9999
    emptyNote.Size = UDim2.new(1, 0, 0, 26)
    emptyNote.BackgroundTransparency = 1
    emptyNote.Font = Enum.Font.Gotham
    emptyNote.TextSize = 12
    emptyNote.TextColor3 = THEME.Dim
    emptyNote.Text = ""
    emptyNote.Parent = listFrame

    local function flash(button, text, restore)
        button.Text = text
        task.delay(1.2, function()
            if button.Parent then button.Text = restore end
        end)
    end

    local rebuild
    rebuild = function()
        for _, child in ipairs(listFrame:GetChildren()) do
            if child.Name == "ConfigRow" then child:Destroy() end
        end
        if not Config.hasFS() then
            emptyNote.Text = "File access not supported by this executor"
            emptyNote.Visible = true
            return
        end
        local names = Config.list()
        emptyNote.Text = "No saved configs yet"
        emptyNote.Visible = #names == 0

        for i, name in ipairs(names) do
            local previous = TabBar.section
            TabBar.section = listFrame
            local row, label = createRow(name, 30)
            TabBar.section = previous
            row.Name = "ConfigRow"
            row.LayoutOrder = i
            label.Size = UDim2.new(1, -130, 1, 0)
            label.TextTruncate = Enum.TextTruncate.AtEnd

            local loadButton = createRowButton(row, "LOAD", 46)
            loadButton.Position = UDim2.new(1, -112, 0.5, -10)
            addHover(loadButton, function() return THEME.Button end)
            local deleteButton = createRowButton(row, "DEL", 46)
            deleteButton.Position = UDim2.new(1, -60, 0.5, -10)
            addHover(deleteButton, function() return THEME.Button end)

            loadButton.MouseButton1Click:Connect(function()
                flash(loadButton, Config.load(name) and "LOADED" or "ERROR", "LOAD")
            end)
            deleteButton.MouseButton1Click:Connect(function()
                Config.delete(name)
                rebuild()
            end)
        end
    end

    saveButton.MouseButton1Click:Connect(function()
        local name = Config.cleanName(nameBox.Text)
        if name == "" then
            flash(saveButton, "NAME?", "SAVE")
            return
        end
        local ok = Config.save(name)
        flash(saveButton, ok and "SAVED" or "ERROR", "SAVE")
        if ok then rebuild() end
    end)

    rebuild()
end

currentPage = miscPage
createSection("Protection")
Module.solo("Anti Fling", "AntiFling", function(enabled)
    if enabled then antiFling.start() else antiFling.stop() end
end)
do
    local VirtualUser = game:GetService("VirtualUser")
    local conn = nil

    local function start()
        if conn then return end
        conn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end

    local function stop()
        if conn then
            conn:Disconnect()
            conn = nil
        end
    end

    Module.solo("Anti AFK", "AntiAFK", function(enabled)
        if enabled then start() else stop() end
    end)

    if state.AntiAFK then start() end
    Config.stopAfk = stop
end

currentPage = settingsPage
TabBar.section, TabBar.moduleBase = Config.generalBody, nil
Module.begin("FPS Unlocker", "FPSUnlock", function() applyFPS() end)
createSlider("FPS Cap", "FPSCap", 30, 9999, 10, function()
    if state.FPSUnlock then applyFPS() end
end)

local fpsValue = Instance.new("TextLabel")
fpsValue.BackgroundTransparency = 1
fpsValue.Position = UDim2.new(1, -82, 0, 0)
fpsValue.Size = UDim2.fromOffset(70, 32)
fpsValue.Font = Enum.Font.GothamMedium
fpsValue.TextSize = 12
fpsValue.TextXAlignment = Enum.TextXAlignment.Right
fpsValue.TextColor3 = THEME.Text
fpsValue.Text = "--"
fpsValue.Parent = (createRow("Current FPS", 32))
Module.finish()

do
    local NAMES = {"spread", "bloom", "deviation", "inaccura", "scatter"}
    local MAX_DEPTH = 3
    local saved = {}
    local conns = {}
    local running = false

    local function matches(key)
        if type(key) ~= "string" then return false end
        local lowered = key:lower()
        for _, name in ipairs(NAMES) do
            if lowered:find(name, 1, true) then return true end
        end
        return false
    end

    local function zeroOf(value)
        local kind = typeof(value)
        if kind == "number" then return value ~= 0 and 0 or nil end
        if kind == "Vector2" then return value ~= Vector2.zero and Vector2.zero or nil end
        if kind == "Vector3" then return value ~= Vector3.zero and Vector3.zero or nil end
        if kind == "NumberRange" then
            return (value.Min ~= 0 or value.Max ~= 0) and NumberRange.new(0) or nil
        end
        return nil
    end

    local function write(t, key, value)
        return (pcall(function()
            if table.isfrozen(t) and type(setreadonly) == "function" then setreadonly(t, false) end
            rawset(t, key, value)
        end))
    end

    local function zeroInside(t, depth)
        local count = 0
        for key, value in next, t do
            local zero = zeroOf(value)
            if zero ~= nil then
                if write(t, key, zero) then
                    saved[#saved + 1] = {t, key, value, "table"}
                    count += 1
                end
            elseif type(value) == "table" and depth < MAX_DEPTH then
                count += zeroInside(value, depth + 1)
            end
        end
        return count
    end

    local function zeroTable(t)
        local count = 0
        for key, value in next, t do
            if matches(key) then
                local zero = zeroOf(value)
                if zero ~= nil then
                    if write(t, key, zero) then
                        saved[#saved + 1] = {t, key, value, "table"}
                        count += 1
                    end
                elseif type(value) == "table" then
                    count += zeroInside(value, 1)
                end
            end
        end
        return count
    end

    local function safeRequire(module)
        local identity = type(getthreadidentity) == "function" and getthreadidentity() or nil
        if identity and type(setthreadidentity) == "function" then pcall(setthreadidentity, 2) end
        local ok, result = pcall(require, module)
        if identity and type(setthreadidentity) == "function" then pcall(setthreadidentity, identity) end
        return ok and result or nil
    end

    local function scanInstance(root)
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("NumberValue") or inst:IsA("IntValue") then
                if matches(inst.Name) and inst.Value ~= 0 then
                    saved[#saved + 1] = {inst, "Value", inst.Value, "value"}
                    inst.Value = 0
                end
            elseif inst:IsA("ModuleScript") then
                local result = safeRequire(inst)
                if type(result) == "table" then pcall(zeroTable, result) end
            end
        end
        for name, value in pairs(root:GetAttributes()) do
            if matches(name) and type(value) == "number" and value ~= 0 then
                saved[#saved + 1] = {root, name, value, "attr"}
                root:SetAttribute(name, 0)
            end
        end
    end

    local function scanTools()
        local holders = {LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")}
        for _, holder in ipairs(holders) do
            if holder then
                for _, child in ipairs(holder:GetChildren()) do
                    if child:IsA("Tool") then scanInstance(child) end
                end
            end
        end
    end

    local function scanMemory()
        if type(getgc) ~= "function" then return end
        local seen = 0
        for _, obj in ipairs(getgc(true)) do
            if type(obj) == "table" then pcall(zeroTable, obj) end
            seen += 1
            if seen % 3000 == 0 then task.wait() end
        end
    end

    local function restore()
        for i = #saved, 1, -1 do
            local entry = saved[i]
            local container, key, old, kind = entry[1], entry[2], entry[3], entry[4]
            pcall(function()
                if kind == "table" then
                    rawset(container, key, old)
                elseif kind == "attr" then
                    container:SetAttribute(key, old)
                else
                    container.Value = old
                end
            end)
        end
        table.clear(saved)
    end

    local function run()
        if running or not state.NoSpreadScan then return end
        running = true
        task.spawn(function()
            local ok, err = pcall(function()
                scanTools()
                scanMemory()
            end)
            running = false
            if not ok then warn("[HUD] no spread error:", err) end
            if not state.NoSpread then restore() end
        end)
    end

    local function disconnectAll()
        for _, connection in ipairs(conns) do connection:Disconnect() end
        table.clear(conns)
    end

    local function hookCharacter(char)
        conns[#conns + 1] = char.ChildAdded:Connect(function(child)
            if state.NoSpread and child:IsA("Tool") then task.delay(0.4, run) end
        end)
    end

    local function enable()
        disconnectAll()
        if LocalPlayer.Character then hookCharacter(LocalPlayer.Character) end
        conns[#conns + 1] = LocalPlayer.CharacterAdded:Connect(hookCharacter)
        run()
    end

    local function disable()
        disconnectAll()
        restore()
    end

    if state.NoSpread then enable() end
    Config.setNoSpread = function(on)
        if on then enable() else disable() end
    end
    Config.cleanups[#Config.cleanups + 1] = disable
end

--// Misc tab
currentPage = miscPage
createSection("Text Spammer")
do
    local running = false
    local gen = 0

    local sendChat
    do
        local TextChatService = game:GetService("TextChatService")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")

        sendChat = function(message)
            return (pcall(function()
                if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                    local channels = TextChatService:FindFirstChild("TextChannels")
                    local channel = channels and channels:FindFirstChild("RBXGeneral")
                    if not channel and channels then
                        for _, child in ipairs(channels:GetChildren()) do
                            if child:IsA("TextChannel") and child.Name ~= "RBXSystem" and child.Name ~= "RBXTeam" then
                                channel = child
                                break
                            end
                        end
                    end
                    if not channel then error("no text channel") end
                    channel:SendAsync(message)
                else
                    local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                    local say = events and events:FindFirstChild("SayMessageRequest")
                    if not say then error("no chat remote") end
                    say:FireServer(message, "All")
                end
            end))
        end
    end

    local row = createRow("", 32)
    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(8, 5)
    box.Size = UDim2.new(1, -96, 0, 22)
    box.BackgroundColor3 = THEME.Button
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 12
    box.TextColor3 = THEME.Text
    box.PlaceholderText = "Message to spam..."
    box.PlaceholderColor3 = THEME.Dim
    box.Text = state.SpamText
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Parent = row
    round(box, 3)
    do
        local boxOutline = newStroke(box, THEME.ButtonLine, 1.5)
        boxOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        local boxPad = Instance.new("UIPadding")
        boxPad.PaddingLeft = UDim.new(0, 8)
        boxPad.Parent = box
    end

    local button = createRowButton(row, "SPAM", 70)
    addHover(button, function() return running and THEME.ButtonActive or THEME.Button end)

    local function render()
        button.Text = running and "STOP" or "SPAM"
        tween(button, {BackgroundColor3 = running and THEME.ButtonActive or THEME.Button}, 0.15)
    end

    local function stop()
        running = false
        gen += 1
        render()
    end

    local function commitText()
        local text = box.Text:match("^%s*(.-)%s*$")
        if text == "" then return false end
        state.SpamText = text:sub(1, 200)
        scheduleSave()
        return true
    end

    local function start()
        if not commitText() then
            button.Text = "EMPTY"
            task.delay(1.2, function() if button.Parent and not running then button.Text = "SPAM" end end)
            return
        end
        running = true
        gen += 1
        local myGen = gen
        render()

        task.spawn(function()
            local failures = 0
            while running and gen == myGen do
                if sendChat(state.SpamText) then failures = 0 else failures += 1 end
                if failures >= 3 then
                    if gen == myGen then stop() end
                    break
                end
                local delay = state.SpamDelay * (1 + math.random() * 0.1)
                local t0 = os.clock()
                while running and gen == myGen and os.clock() - t0 < delay do
                    task.wait(minn(0.1, maxn(delay - (os.clock() - t0), 0.01)))
                end
            end
        end)
    end

    button.MouseButton1Click:Connect(function()
        if running then stop() else start() end
    end)

    box.FocusLost:Connect(function()
        if not commitText() then box.Text = state.SpamText end
    end)

    Config.refresh.SpamText = function() box.Text = state.SpamText end
    Config.stopSpam = stop
end
createSlider("Spam Delay (seconds)", "SpamDelay", 0.1, 5.5, 0.1)

currentPage = visualPage
TabBar.section, TabBar.moduleBase = Config.worldBody, nil
do
    local TUNG_ASSET_ID = "138151705692565"
    local cachedModel = nil
    local rigs = {}
    local hiddenParts = {}
    local heartbeatConn = nil
    local tungConns = {}

    local function loadModel()
        if cachedModel then return cachedModel end
        local ok, objects = pcall(function() return game:GetObjects("rbxassetid://" .. TUNG_ASSET_ID) end)
        if (not ok or type(objects) ~= "table") and type(getobjects) == "function" then
            ok, objects = pcall(getobjects, "rbxassetid://" .. TUNG_ASSET_ID)
        end
        if not ok or type(objects) ~= "table" then return nil end
        for _, root in ipairs(objects) do
            if root:IsA("Model") or root:IsA("BasePart") then
                cachedModel = root
            else
                local found = root:FindFirstChildWhichIsA("Model", true) or root:FindFirstChildWhichIsA("BasePart", true)
                if found then cachedModel = found end
            end
            if cachedModel then break end
        end
        return cachedModel
    end

    -- one fetch at a time: the prefetch at startup and the first spawnRig must not both hit GetObjects
    local fetching = false
    local function fetchModel()
        if cachedModel then return cachedModel end
        if fetching then
            while fetching do task.wait() end
            return cachedModel
        end

        fetching = true
        pcall(loadModel)
        fetching = false

        if cachedModel then
            -- pull the meshes and textures now so the rig does not pop in piece by piece
            task.spawn(function()
                pcall(function() game:GetService("ContentProvider"):PreloadAsync(cachedModel:GetDescendants()) end)
            end)
        end
        return cachedModel
    end

    local function hideCharacter(character)
        if hiddenParts[character] then return end
        local saved = {}
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                saved[part] = part.LocalTransparencyModifier
                part.LocalTransparencyModifier = 1
            elseif part:IsA("Decal") then
                saved[part] = part.Transparency
                part.Transparency = 1
            end
        end
        hiddenParts[character] = saved
    end

    local function restoreCharacter(character)
        local saved = hiddenParts[character]
        if not saved then return end
        for inst, value in pairs(saved) do
            if inst.Parent then
                if inst:IsA("BasePart") then
                    inst.LocalTransparencyModifier = value
                elseif inst:IsA("Decal") then
                    inst.Transparency = value
                end
            end
        end
        hiddenParts[character] = nil
    end

    local function spawnRig(player, character)
        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local template = fetchModel()
        if not template then return end

        local clone = template:Clone()
        clone.Name = randomName()
        local halfHeight = 3
        if clone:IsA("Model") then
            if not clone.PrimaryPart then
                clone.PrimaryPart = clone:FindFirstChildWhichIsA("BasePart", true)
            end
            for _, d in ipairs(clone:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.Anchored = true
                    d.CanCollide = false
                    d.CanQuery = false
                    d.CanTouch = false
                end
            end
            local ok, size = pcall(function() return clone:GetExtentsSize() end)
            if ok and size then halfHeight = size.Y / 2 end
        else
            clone.Anchored = true
            clone.CanCollide = false
            clone.CanQuery = false
            clone.CanTouch = false
            halfHeight = clone.Size.Y / 2
        end
        clone.Parent = workspace

        hideCharacter(character)
        rigs[player] = {model = clone, root = root, character = character, halfHeight = halfHeight}
    end

    local function removeRig(player)
        local info = rigs[player]
        if not info then return end
        if info.character and info.character.Parent then restoreCharacter(info.character) end
        if info.model then info.model:Destroy() end
        rigs[player] = nil
    end

    local function clearAll()
        for player in pairs(rigs) do removeRig(player) end
        table.clear(rigs)
        table.clear(hiddenParts)
    end

    local function hookPlayer(player)
        local function onCharacter(character)
            removeRig(player)
            if not state.TungMode then return end
            character:WaitForChild("HumanoidRootPart", 5)
            -- the wait can resolve after this character has already been replaced by a
            -- newer respawn; building a rig for it here would strand the player with no model
            if character.Parent and state.TungMode and player.Character == character then
                spawnRig(player, character)
            end
        end
        if player.Character then onCharacter(player.Character) end
        tungConns[#tungConns + 1] = player.CharacterAdded:Connect(onCharacter)
        tungConns[#tungConns + 1] = player.CharacterRemoving:Connect(function()
            removeRig(player)
        end)
    end

    local function disable()
        if heartbeatConn then heartbeatConn:Disconnect(); heartbeatConn = nil end
        for _, c in ipairs(tungConns) do c:Disconnect() end
        table.clear(tungConns)
        clearAll()
    end

    local function enable()
        disable()
        for _, player in ipairs(Players:GetPlayers()) do task.spawn(hookPlayer, player) end
        tungConns[#tungConns + 1] = Players.PlayerAdded:Connect(function(p) task.spawn(hookPlayer, p) end)
        tungConns[#tungConns + 1] = Players.PlayerRemoving:Connect(removeRig)

        heartbeatConn = RunService.Heartbeat:Connect(function()
            for player, info in pairs(rigs) do
                if not (info.root and info.root.Parent and info.model and info.model.Parent
                    and player.Character == info.character) then
                    removeRig(player)
                else
                    local cframe = info.root.CFrame * CFrame.new(0, -3 + info.halfHeight, 0)
                    if info.model:IsA("Model") and info.model.PrimaryPart then
                        info.model:PivotTo(cframe)
                    elseif info.model:IsA("BasePart") then
                        info.model.CFrame = cframe
                    end
                end
            end
        end)
    end

    Module.solo("Tung Mode", "TungMode", function(enabled)
        if enabled then enable() else disable() end
    end)

    -- warm the model in the background so turning Tung Mode on is instant
    task.spawn(fetchModel)
    if state.TungMode then enable() end
    Config.cleanups[#Config.cleanups + 1] = disable
end

TabBar.section = Config.movementBody
TabBar.moduleBase = nil
do
    -- periodically freezes the HumanoidRootPart in place and then lets it go, producing the
    -- classic choppy, rubber-banding look of a laggy connection. No network flags or hidden
    -- fflags involved, so unlike the old bandwidth/sender-rate approach this looks the same
    -- in every game and needs nothing to be "found" first.
    local conn = nil

    local function clearFreeze()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and root.Anchored then root.Anchored = false end
    end

    local function stop()
        if conn then conn:Disconnect(); conn = nil end
        clearFreeze()
    end

    local function start()
        stop()
        conn = RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local period = maxn(state.FakeLagMs, 50) / 1000
            local phase = (os.clock() % period) / period
            -- frozen for the first ~45% of each cycle, free to snap forward for the rest
            local shouldFreeze = phase < 0.45
            if shouldFreeze ~= root.Anchored then
                root.Anchored = shouldFreeze
            end
        end)
    end

    Module.begin("Fake Lag", "FakeLag", function(enabled)
        if enabled then start() else stop() end
    end)
    createSlider("Stutter Interval (ms)", "FakeLagMs", 100, 1000, 50)
    createHotkeyRow("Fake Lag Hotkey", "FakeLagKey")
    Module.finish()

    Config.cleanups[#Config.cleanups + 1] = stop
end

currentPage = miscPage
createSection("Server")
do
    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local SCRIPT_URL = "https://raw.githubusercontent.com/bununxd/Pizzasploit/refs/heads/main/Pizzasploit.lua"
    Config.localCopy = Config.folder .. "/Pizzasploit.lua"
    local LOADER = [[
        if not game:IsLoaded() then game.Loaded:Wait() end
        local players = game:GetService("Players")
        while not players.LocalPlayer do task.wait() end
        task.wait(1)
        -- the copy saved next to the configs is the version that was running; GitHub is only the fallback
        local run = nil
        if type(isfile) == "function" and type(readfile) == "function" and isfile("%s") then
            local ok, text = pcall(readfile, "%s")
            if ok and type(text) == "string" then run = loadstring(text) end
        end
        if not run then run = loadstring(game:HttpGet("%s")) end
        run()
    ]]
    local busy = false

    -- shared with the Home tab's recent servers, so a rejoin reloads the script the same way a hop does
    Config.queueReload = function()
        if type(queue_on_teleport) == "function" then
            pcall(queue_on_teleport, LOADER:format(Config.localCopy, Config.localCopy, SCRIPT_URL))
        end
    end

    -- keeps a copy of the running script in the workspace, so a rejoin reloads it instead of the GitHub version.
    -- The clipboard is only read here, checked locally, and kept only when it holds the whole script.
    Config.captureLocalCopy = function()
        if type(getclipboard) ~= "function" or type(writefile) ~= "function" then return false end
        local ok, text = pcall(getclipboard)
        if not ok or type(text) ~= "string" or #text < 100000 then return false end
        if not text:find("TITLE_TEXT" .. ' = "PIZZASPLOIT"', 1, true)
            or not text:find("setMenuVisible(true) else main.Visible = false " .. "end", 1, true) then
            return false
        end
        Config.ensureFolders()
        local saved = pcall(writefile, Config.localCopy, text)
        if saved and Config.refreshServers then Config.refreshServers() end
        return saved
    end
    if state.KeepLocalCopy then task.spawn(Config.captureLocalCopy) end
    if Config.refreshServers then Config.refreshServers() end

    local row = createRow("Server Hop", 32)
    local button = createRowButton(row, "HOP", 84)
    addHover(button, function() return THEME.Button end)

    local function flash(text)
        button.Text = text
        task.delay(1.2, function()
            if button.Parent and not busy then button.Text = "HOP" end
        end)
    end

    local function fetchPage(cursor)
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
        if cursor then url ..= "&cursor=" .. cursor end
        local ok, res = pcall(request, {Url = url, Method = "GET"})
        if not ok or type(res) ~= "table" or not res.Success then return nil end
        local decoded, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
        return decoded and data or nil
    end

    local function findServer()
        local pool, cursor = {}, nil
        for _ = 1, 3 do
            local data = fetchPage(cursor)
            if not data then break end
            for _, server in ipairs(data.data or {}) do
                if server.id ~= game.JobId and server.playing < server.maxPlayers - 1 then
                    pool[#pool + 1] = server
                end
            end
            cursor = data.nextPageCursor
            if not cursor then break end
        end
        if #pool == 0 then return nil end
        return pool[math.random(1, #pool)]
    end

    button.MouseButton1Click:Connect(function()
        if busy then return end
        if type(request) ~= "function" then flash("NO HTTP") return end
        busy = true
        button.Text = "..."

        task.spawn(function()
            local server = findServer()
            if not server then
                busy = false
                flash("NONE")
                return
            end

            if type(queue_on_teleport) == "function" then
                Config.queueReload()
            end

            local ok = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, server.id, LocalPlayer)
            if not ok then
                if type(clearteleportqueue) == "function" then pcall(clearteleportqueue) end
                busy = false
                flash("ERROR")
                return
            end

            -- if the teleport silently fails, unlock the button and drop the queued script
            task.delay(10, function()
                if type(clearteleportqueue) == "function" then pcall(clearteleportqueue) end
                busy = false
                if button.Parent then button.Text = "HOP" end
            end)
        end)
    end)
end

showTab("home")

--// FOV circle
local updateFOVCircle
do
    local function makeCircle(name)
        local circle = Instance.new("Frame")
        circle.Name = name
        circle.AnchorPoint = Vector2.new(0.5, 0.5)
        circle.Position = UDim2.fromScale(0.5, 0.5)
        circle.BackgroundTransparency = 1
        circle.Visible = false
        circle.ZIndex = 2
        circle.Parent = gui
        round(circle, 1000)
        local stroke = Instance.new("UIStroke")
        stroke.Color = state.CircleColor
        stroke.Transparency = 0.18
        stroke.Thickness = 1.5
        stroke.Parent = circle
        return circle, stroke
    end

    local fovCircle, fovStroke = makeCircle("LockFOVCircle")
    local silentCircle, silentStroke = makeCircle("SilentFOVCircle")
    fovCircle.Size = UDim2.fromOffset(state.FOVRadius * 2, state.FOVRadius * 2)
    silentCircle.Size = UDim2.fromOffset(state.SilentAimFOV * 2, state.SilentAimFOV * 2)

    local lastFovRadius, lastSilentRadius, lastFovCenter, lastFovColor = nil, nil, nil, nil
    local lastFovVisible, lastSilentVisible = nil, nil
    updateFOVCircle = function()
        Camera = workspace.CurrentCamera
        local visible = state.UseFOV and state.ShowFOV
        local silentVisible = state.SilentAim and state.SilentAimShowFOV

        if lastFovRadius ~= state.FOVRadius then
            lastFovRadius = state.FOVRadius
            fovCircle.Size = UDim2.fromOffset(state.FOVRadius * 2, state.FOVRadius * 2)
        end
        if lastSilentRadius ~= state.SilentAimFOV then
            lastSilentRadius = state.SilentAimFOV
            silentCircle.Size = UDim2.fromOffset(state.SilentAimFOV * 2, state.SilentAimFOV * 2)
        end
        local c = aimCenter()
        if lastFovCenter ~= c then
            lastFovCenter = c
            local center = UDim2.fromOffset(c.X, c.Y)
            fovCircle.Position = center
            silentCircle.Position = center
        end
        if lastFovColor ~= state.CircleColor then
            lastFovColor = state.CircleColor
            fovStroke.Color = state.CircleColor
            silentStroke.Color = state.CircleColor
        end
        if lastFovVisible ~= visible then
            lastFovVisible = visible
            fovCircle.Visible = visible
        end
        if lastSilentVisible ~= silentVisible then
            lastSilentVisible = silentVisible
            silentCircle.Visible = silentVisible
        end
    end
end

--// Menu open / close
local menuOpen = false
local menuToken = 0
local SLIDE = UDim2.fromOffset(0, 14)

local function setMenuVisible(visible)
    menuOpen = visible
    menuToken += 1
    local token = menuToken

    if visible then
        main.Visible = true
        main.GroupTransparency = 1
        main.Position = restPosition + SLIDE
        tween(main, {GroupTransparency = 0, Position = restPosition}, 0.3)
    else
        stopSpectating()
        tween(main, {GroupTransparency = 1, Position = restPosition + SLIDE}, 0.22)
        task.delay(0.28, function()
            if token == menuToken and not menuOpen then main.Visible = false end
        end)
    end
end

--// Per-frame updates
do
    local fpsClock, fpsFrames = 0, 0
    trackConnection(RunService.RenderStepped:Connect(function(dt)
        fpsClock += dt
        fpsFrames += 1
        if fpsClock >= 0.5 then
            local fps = fpsFrames / fpsClock
            if menuOpen then
                fpsValue.Text = tostring(floor(fps + 0.5))
            end

            local target = 60
            if setCap and state.FPSUnlock then target = state.FPSCap end
            if state.ESP and fps < target * 0.65 and lodBias < 2 then lodBias += 1
            elseif (not state.ESP or fps > target * 0.9) and lodBias > 0 then lodBias -= 1 end
            fpsClock, fpsFrames = 0, 0
        end

        if state.Lock and not lockBound then bindLock() end
        pcall(updateFOVCircle)

        local hovering = false
        if menuOpen and main.Visible then
            local mouse = UserInputService:GetMouseLocation()
            local pos, size = main.AbsolutePosition, main.AbsoluteSize
            hovering = mouse.X >= pos.X and mouse.X <= pos.X + size.X
                and mouse.Y >= pos.Y and mouse.Y <= pos.Y + size.Y
        end
        Wheel.set(hovering)

        if spectateTarget then
            if not getAlive(spectateTarget) then
                stopSpectating()
            else
                pcall(spectateCameraStep)
            end
        end
    end))
end

if not pcall(function()
    RunService:BindToRenderStep(CFG.ESP_BIND_NAME, Enum.RenderPriority.Last.Value + 2, safeEspStep)
end) then
    trackConnection(RunService.RenderStepped:Connect(safeEspStep))
end

trackConnection(Players.PlayerAdded:Connect(function(player)
    addPlayerRow(player)
    playerList = Players:GetPlayers()
end))

trackConnection(Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
    removePlayerRow(player)
    if targetPlayer == player then releaseLock() end
    if spectateTarget == player then stopSpectating() end
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then list[#list + 1] = p end
    end
    playerList = list
end))

trackConnection(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    stopSpectating()
end))

--// Input
local function inputMatchesKey(key, input)
    if not key or key == Enum.KeyCode.Unknown then return false end
    if key.EnumType == Enum.KeyCode then
        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == key
    end
    return input.UserInputType == key
end

trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if pendingBind then
        local picked = nil
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local kc = input.KeyCode
            if kc == Enum.KeyCode.Escape or kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
                -- clears the bind to "none"; the menu key is never cleared or the menu could not be reopened
                if pendingBind.field ~= "MenuKey" then
                    state[pendingBind.field] = Enum.KeyCode.Unknown
                    scheduleSave()
                end
                pendingBind.button.Text = (pendingBind.format or tostring)(state[pendingBind.field])
                tween(pendingBind.button, {BackgroundColor3 = THEME.Button}, 0.15)
                pendingBind = nil
                return
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                picked = input.KeyCode
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3 then
            picked = input.UserInputType
        end
        if picked then
            state[pendingBind.field] = picked
            pendingBind.button.Text = (pendingBind.format or tostring)(picked)
            tween(pendingBind.button, {BackgroundColor3 = THEME.Button}, 0.15)
            scheduleSave()
            pendingBind = nil
        end
        return
    end

    if inputMatchesKey(state.MenuKey, input) then
        if spectateTarget and not menuOpen then stopSpectating()
        else setMenuVisible(not menuOpen) end
        return
    end

    if gameProcessed then return end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        local keyCode = input.KeyCode
        if spectateTarget then
            if keyCode == Enum.KeyCode.Right or keyCode == Enum.KeyCode.Down then cycleSpectate(1); return
            elseif keyCode == Enum.KeyCode.Left or keyCode == Enum.KeyCode.Up then cycleSpectate(-1); return end
        end
    end

    if spectateTarget and input.UserInputType == Enum.UserInputType.MouseButton2 then
        spectateLooking = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        return
    end

    if inputMatchesKey(state.LockKey, input) then
        if state.HoldMode then
            if not state.Lock then setLockEnabled(true) end
        else
            setLockEnabled(not state.Lock)
        end
    end
    if inputMatchesKey(state.SilentAimToggleKey, input) then
        if Config.toggles.SilentAim then Config.toggles.SilentAim(not state.SilentAim) end
    end
    if inputMatchesKey(state.TriggerBotKey, input) then
        if Config.toggles.TriggerBot then Config.toggles.TriggerBot(not state.TriggerBot) end
    end
    if inputMatchesKey(state.FlyKey, input) then
        setFlyEnabled(not state.Fly)
    end
    if inputMatchesKey(state.SprintKey, input) then
        setSprintEnabled(not state.Sprint)
    end
    if inputMatchesKey(state.FakeLagKey, input) then
        if Config.toggles.FakeLag then Config.toggles.FakeLag(not state.FakeLag) end
    end
    if inputMatchesKey(state.RageTPKey, input) then
        if Config.toggles.RageTP then Config.toggles.RageTP(not state.RageTP) end
    end
end))

trackConnection(UserInputService.InputChanged:Connect(function(input)
    if spectateLooking and input.UserInputType == Enum.UserInputType.MouseMovement then
        local sensitivity = 0.0035
        spectateYaw -= input.Delta.X * sensitivity
        spectatePitch = clamp(spectatePitch - input.Delta.Y * sensitivity, -1.4, 1.4)
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if spectateLooking and input.UserInputType == Enum.UserInputType.MouseButton2 then
        spectateLooking = false
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if state.HoldMode and state.Lock and inputMatchesKey(state.LockKey, input) then
        setLockEnabled(false)
    end
end))

--// Draggable title bar
do
    local dragging = false
    local dragStart, dragStartPosition = nil, nil

    titleBar.InputBegan:Connect(function(input)
        if isPointerBegin(input) then
            dragging = true
            dragStart = input.Position
            dragStartPosition = main.Position
        end
    end)

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and dragStart and dragStartPosition and isPointerMove(input) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                dragStartPosition.X.Scale, dragStartPosition.X.Offset + delta.X,
                dragStartPosition.Y.Scale, dragStartPosition.Y.Offset + delta.Y
            )
            restPosition = main.Position
        end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if isPointerBegin(input) then dragging = false end
    end))
end

--// Unload
local unloaded = false
local function unload()
    if unloaded then return end
    unloaded = true

    pcall(Fling.stop, true)

    pcall(savePreferences)
    state.ESP = false
    state.Lock = false
    state.SilentAim = false
    state.NoSpread = false
    state.TriggerBot = false
    state.BulletTracers = false
    state.MuzzleFlash = false
    state.ImpactSparks = false
    state.ImpactRing = false
    state.ShotSoundOverride = false
    state.Fly = false
    state.Sprint = false
    state.Noclip = false
    state.FPSUnlock = false

    pcall(function() RunService:UnbindFromRenderStep(CFG.ESP_BIND_NAME) end)
    pcall(function() RunService:UnbindFromRenderStep(CFG.RENDER_BIND_NAME) end)
    pcall(function() ContextActionService:UnbindAction(CFG.CAMERA_BLOCK_ACTION) end)

    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)

    pcall(function() fly.stop() end)
    pcall(function() Config.sprint.stop() end)
    pcall(function() noclip.stop() end)
    pcall(function() antiFling.stop() end)
    pcall(function() TriggerBot.stop() end)
    pcall(releaseLock)
    pcall(unbindLock)
    pcall(Wheel.set, false)
    if Config.stopSpam then pcall(Config.stopSpam) end
    if Config.stopAfk then pcall(Config.stopAfk) end
    if Config.stopSpin then pcall(Config.stopSpin) end
    for _, fn in ipairs(Config.cleanups) do pcall(fn) end
    pcall(stopSpectating)
    pcall(clearAllESP)
    pcall(applyFPS)

    if genv.__ESP_LOCK_UNLOAD == unload then genv.__ESP_LOCK_UNLOAD = nil end

    pcall(function() gui:Destroy() end)
end

trafficLights.close.MouseButton1Click:Connect(unload)
trafficLights.minimize.MouseButton1Click:Connect(function() setMenuVisible(not menuOpen) end)
gui.Destroying:Connect(function() if not unloaded then unload() end end)
genv.__ESP_LOCK_UNLOAD = unload

--// Start
Config.after = function()
    applyFPS()
    if Rel.redraw then Rel.redraw() end
    for _, fn in ipairs(Config.visualApplies) do pcall(fn) end
    scheduleSave()
end

updateFOVCircle()
applyFPS()
savePreferences()

if state.AntiFling then antiFling.start() end
if state.Sprint then Config.sprint.start() end
if state.HUDEnabled then Config.hud.apply() end

if CFG.START_OPEN then setMenuVisible(true) else main.Visible = false end
