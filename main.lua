--// ============================================================
--// Da Hood Ultra Script v24 — Pastel Ghost Edition
--// Silent Aim | CamLock | ESP | Hitbox | Movement | Fog | Headless | Config | Anti-Aim Viewer
--// + NEW: "Hood customs <3" tab (пасхалка silent aim / camlock для Hood Customs)
--// ============================================================

-- ===== ЗАЩИТА HWID =====
local HttpService = game:GetService("HttpService")
local WHITELIST_URL = "https://gist.githubusercontent.com/Sqwxt/6cd7ce60fbe2e4f9b7505be817cd2a95/raw/2453f1deaae7a8c241edc09a932af830f8f97151/list.txt" -- из Шага 2

local function getLocalHWID()
    local parts = {
        tostring(syn and syn.get_hwid and syn.get_hwid() or ""),
        tostring(gethwid and gethwid() or ""),
        tostring(os.getenv and os.getenv("USERNAME") or ""),
        tostring(os.getenv and os.getenv("COMPUTERNAME") or ""),
        tostring(os.getenv and os.getenv("PROCESSOR_IDENTIFIER") or ""),
    }
    local raw = table.concat(parts, "|")
    local hash = ""
    for i = 1, #raw do
        hash = hash .. string.format("%02x", raw:byte(i) * 31 % 256)
    end
    return hash:sub(1, 32)
end

local function fetchWhitelist()
    local ok, res = pcall(function()
        return game:HttpGet(WHITELIST_URL)
    end)
    if not ok or not res then return nil end
    local list = {}
    for line in res:gmatch("[^\r\n]+") do
        line = line:gsub("%s*%-%-.*$", ""):gsub("%s", "")
        if line ~= "" then list[line:lower()] = true end
    end
    return list
end

local myHWID = getLocalHWID()
local list = fetchWhitelist()

if not list or not list[myHWID:lower()] then
    pcall(function() setclipboard(myHWID) end)
    error("🔒 Нет доступа. Твой HWID: " .. myHWID .. " — отправь автору и перезапусти.")
end

print("[HWID] Доступ разрешён.")
-- ===== КОНЕЦ ЗАЩИТЫ =====
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local Lighting          = game:GetService("Lighting")
local UIS               = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP        = Players.LocalPlayer
local Camera    = Workspace.CurrentCamera
local PlayerGui = LP:WaitForChild("PlayerGui")

--// ============================================================
--// COLOR PALETTE
--// ============================================================
local PALETTE = {
    { name = "Нежно-розовый", color = Color3.fromRGB(255, 182, 193) },
    { name = "Красный",       color = Color3.fromRGB(220,  60,  70) },
    { name = "Зелёный",       color = Color3.fromRGB( 70, 190,  90) },
    { name = "Голубой",       color = Color3.fromRGB(120, 200, 240) },
    { name = "Синий",         color = Color3.fromRGB( 70, 110, 230) },
    { name = "Ярко-розовый",  color = Color3.fromRGB(255,  80, 180) },
    { name = "Белый",         color = Color3.fromRGB(245, 245, 250) },
    { name = "Жёлтый",        color = Color3.fromRGB(250, 220,  90) },
    { name = "Нежно-зелёный", color = Color3.fromRGB(170, 230, 170) },
}
local function paletteIndexToColor(i)
    local e = PALETTE[i] or PALETTE[1]
    return e.color
end

--// ============================================================
--// SETTINGS
--// ============================================================
local GRAVITY = Workspace.Gravity

local Settings = {
    UI = { ToggleKey = Enum.KeyCode.RightShift },

    Silent = {
        Enabled = false, Part = "Head", WallCheck = false,
        Chance = 100, RevolverBypass = false,
        CarriedCheck = false, KnockCheck = false, DeadCheck = true,
        FOV = 200, ShowFOV = true, FOVTransparency = 0.5,
    },
    Hitbox = {
        Enabled = false, Size = 15, Transparency = 0.5,
    },
    ESP = {
        Enabled = false, Box = true, Name = true, Health = true,
        Distance = true, Tracer = false,
        ColorIndex = 1,
    },
    Speed = {
        Enabled = false, WalkSpeed = 45, JumpPower = 60, Key = Enum.KeyCode.X,
    },
    Fly = {
        Enabled = false, Speed = 60, Key = Enum.KeyCode.F,
    },
    Jump = {
        Enabled = false, Power = 75, Key = Enum.KeyCode.Space,
    },
    CamLock = {
        Enabled = false, Activation = 1, Key = Enum.KeyCode.C,
        Hold = false, MaxDistance = 250, FOV = 200,
        Predict = true, PredictAmount = 0.15, PredictSmooth = 0.8,
        Part = "Head", Offset = Vector3.new(0, 0, 0),
        RevolverBypass = false, CarriedCheck = false,
        KnockCheck = true, DeadCheck = true, WallCheck = false,
        LookSmooth = 0.25,
    },
    Fog = {
        Enabled = false, Density = 0.46, Offset = 1.23, Haze = 4.33,
        ColorIndex = 1,
    },
    Headless = {
        Enabled = false,
    },

    --// === HOOD CUSTOMS (новая вкладка) ===
    HoodCustoms = {
        Silent = {
            Enabled = false,
            Part    = "Head",
            Chance  = 100,
            FOV     = 200,
            ShowFOV = true,
            FOVTransparency = 0.5,
        },
        CamLock = {
            Enabled     = false,
            Activation  = 1,          -- 1 = Key, 2 = Hold Tool, 3 = Always
            Key         = Enum.KeyCode.V,
            MaxDistance = 250,
            FOV         = 200,
            Predict     = true,
            PredictAmount = 0.15,
            PredictSmooth = 0.8,
            Part        = "Head",
            Offset      = Vector3.new(0, 0, 0),
            LookSmooth  = 0.25,
        },
    },

    --// ANTI-AIM VIEWER
    AntiAim = {
        Enabled = true,
        Lerp = 0.85,
        OnlyWhenAiming = false,
        Strength = 1.0,          -- новая настройка: сила маскировки (0..1)
        FakeYaw = 0.35,          -- имитация поворота головы
    },
}

--// ============================================================
--// UTILS
--// ============================================================
local function raycastSafe(origin, dir, ignoreList)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = ignoreList or {}
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ok, res = pcall(function() return Workspace:Raycast(origin, dir, params) end)
    return ok and res or nil
end

local function isVisible(part)
    if not part or not part.Parent then return false end
    local ignore = { Camera }
    if LP.Character then table.insert(ignore, LP.Character) end
    local origin = Camera.CFrame.Position
    local result = raycastSafe(origin, part.Position - origin, ignore)
    if not result then return true end
    return result.Instance:IsDescendantOf(part.Parent)
end

local function isCarried(char)
    if not char then return false end
    for _, obj in ipairs(char:GetChildren()) do
        local n = obj.Name:lower()
        if n:find("grab") or n:find("carry") or n:find("beingcarried")
           or n:find("flying") or n:find("thrown") then return true end
    end
    return false
end

local function isDead(char)
    if not char then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return true end
    if hum.Health <= 0 then return true end
    return hum:GetState() == Enum.HumanoidStateType.Dead
end

local function isLying(char)
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hum or not hrp then return false end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then return true end
    if hum.PlatformStand then return true end
    for _, n in ipairs({"KO","Knocked","Ragdoll","ragdoll","Knock"}) do
        if char:FindFirstChild(n) then return true end
    end
    if head and head.Position.Y < hrp.Position.Y - 1.5 then return true end
    return false
end

local function passesChecks(char, cfg)
    if not char then return false end
    if cfg.DeadCheck and isDead(char) then return false end
    if cfg.CarriedCheck and isCarried(char) then return false end
    if cfg.KnockCheck and isLying(char) then return false end
    return true
end

local GUNS = {
    "glock","revolver","ray","ak","ar","shotgun","smg","uzi","tec","pistol",
    "draco","sawed","double","famas","lmg","tactical","db","silencer","p90",
    "mp5","ump","vector","scar","m4","g36","deagle","magnum",
}
local function getHeldTool()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Tool") or nil
end
local function toolIsGun(tool)
    if not tool then return false end
    local n = tool.Name:lower()
    for _, g in ipairs(GUNS) do if n:find(g, 1, true) then return true end end
    return (n:find("gun") or n:find("pistol") or n:find("rifle")) and true or false
end
local function toolIsRevolver(tool)
    return tool and (tool.Name:lower():find("revolver") and true or false)
end
local function isHoldingGun()
    return toolIsGun(getHeldTool())
end

local function getClosestToCrosshair(char)
    if not char then return nil end
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestD = nil, math.huge
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            local sp, on = Camera:WorldToViewportPoint(p.Position)
            if on then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    return best
end

local function getNearestToCamera(char)
    if not char then return nil end
    local camPos = Camera.CFrame.Position
    local best, bestD = nil, math.huge
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            local d = (p.Position - camPos).Magnitude
            if d < bestD then best, bestD = p, d end
        end
    end
    return best
end

local function getPart(plr, name)
    local char = plr.Character
    if not char then return nil end
    name = name or "Head"
    if name == "Closest Part" then
        return getClosestToCrosshair(char) or char:FindFirstChild("Head")
    elseif name == "Nearest Part" then
        return getNearestToCamera(char) or char:FindFirstChild("Head")
    elseif name == "Torso" then
        return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    end
    return char:FindFirstChild(name) or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
end

local function isValid(plr, cfg)
    if plr == LP then return false end
    local char = plr.Character
    if not char or isDead(char) then return false end
    if cfg and not passesChecks(char, cfg) then return false end
    return true
end

local function findTarget(fov, partName, wall, cfg)
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local best, bestD = nil, fov
    for _, plr in ipairs(Players:GetPlayers()) do
        if isValid(plr, cfg) then
            local part = getPart(plr, partName)
            if part then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestD and ((not wall) or isVisible(part)) then
                        best, bestD = part, d
                    end
                end
            end
        end
    end
    return best
end

--// ============================================================
--// SILENT AIM (MAIN)
--// ============================================================
local aimPart = Settings.Silent.Part

local function syncAimPart()
    local p = Settings.Silent.Part
    if p == "Head" then aimPart = "Head"
    elseif p == "Torso" or p == "UpperTorso" or p == "LowerTorso" or p == "HumanoidRootPart" then aimPart = "Body"
    elseif p == "LeftLeg" or p == "LeftHand" or p == "LeftArm" then aimPart = "Left Leg"
    elseif p == "RightLeg" or p == "RightHand" or p == "RightArm" then aimPart = "Right Leg"
    elseif p == "Closest Part" or p == "Nearest Part" then aimPart = "Closest Part"
    else aimPart = "Head" end
end

local function getClosestPart(char)
    local closest = nil
    local shortestDist = math.huge
    local mouse = LP:GetMouse()
    local mousePos = Vector2.new(mouse.X, mouse.Y)
    local parts = {"Head","HumanoidRootPart","LeftUpperLeg","LeftLowerLeg","LeftFoot",
        "RightUpperLeg","RightLowerLeg","RightFoot","LeftUpperArm","LeftLowerArm","LeftHand",
        "RightUpperArm","RightLowerArm","RightHand"}
    for _, partName in ipairs(parts) do
        local p = char:FindFirstChild(partName)
        if p then
            local screenPos, onScreen = Camera:WorldToScreenPoint(p.Position)
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                if dist < shortestDist then shortestDist = dist; closest = p end
            end
        end
    end
    return closest or char:FindFirstChild("Head")
end

local function resolveSilentPart(char, aimName)
    if aimName == "Closest Part" then return getClosestPart(char)
    elseif aimName == "Body" then return char:FindFirstChild("HumanoidRootPart")
    elseif aimName == "Left Leg" then return char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("LeftLeg")
    elseif aimName == "Right Leg" then return char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("RightLeg")
    elseif aimName == "Left Arm" then return char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("LeftArm")
    elseif aimName == "Right Arm" then return char:FindFirstChild("RightUpperArm") or char:FindFirstChild("RightArm")
    else return char:FindFirstChild("Head") end
end

local function getClosestSilent()
    local mouse = LP:GetMouse()
    local mousePos = Vector2.new(mouse.X, mouse.Y)
    local best = nil
    local bestDist = math.huge
    local fovLimit = Settings.Silent.FOV
    syncAimPart()
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            if passesChecks(v.Character, Settings.Silent) then
                local part = resolveSilentPart(v.Character, aimPart)
                if part then
                    local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
                    if onScreen then
                        local screenVec = Vector2.new(screenPos.X, screenPos.Y)
                        local dist = (screenVec - mousePos).Magnitude
                        if dist <= fovLimit and dist < bestDist then
                            if Settings.Silent.WallCheck then
                                local origin = Camera.CFrame.Position
                                local result = raycastSafe(origin, part.Position - origin, {LP.Character, Camera})
                                if result and result.Instance:IsDescendantOf(v.Character) then
                                    bestDist = dist; best = part
                                end
                            else
                                bestDist = dist; best = part
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

--// ============================================================
--// SILENT AIM (HOOD CUSTOMS)
--// ============================================================
local hoodAimPart = "Head"

local function syncHoodAimPart()
    local p = Settings.HoodCustoms.Silent.Part
    if p == "Body" or p == "Torso" or p == "UpperTorso" or p == "LowerTorso"
       or p == "HumanoidRootPart" then hoodAimPart = "Body"
    elseif p == "Left Leg" or p == "LeftArm" or p == "LeftHand" then hoodAimPart = "Left Leg"
    elseif p == "Right Leg" or p == "RightArm" or p == "RightHand" then hoodAimPart = "Right Leg"
    elseif p == "Closest Part" or p == "Nearest Part" then hoodAimPart = "Closest Part"
    else hoodAimPart = "Head" end
end

local function getClosestHood()
    local mouse = LP:GetMouse()
    local mousePos = Vector2.new(mouse.X, mouse.Y)
    local best = nil
    local bestDist = math.huge
    local fovLimit = Settings.HoodCustoms.Silent.FOV
    syncHoodAimPart()
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local part = resolveSilentPart(v.Character, hoodAimPart)
            if part then
                local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
                if onScreen then
                    local screenVec = Vector2.new(screenPos.X, screenPos.Y)
                    local dist = (screenVec - mousePos).Magnitude
                    if dist <= fovLimit and dist < bestDist then
                        bestDist = dist; best = part
                    end
                end
            end
        end
    end
    return best
end

local function isRevolverHeld()
    local currentTool = LP.Character and LP:FindFirstChildOfClass("Tool")
    if currentTool == nil and LP.Character then
        currentTool = LP.Character:FindFirstChildOfClass("Tool")
    end
    return currentTool and (currentTool.Name == "[Revolver]" or currentTool.Name == "Revolver"
        or currentTool.Name:lower():find("revolver")) or false
end

--// ============================================================
--// GUN HANDLER HOOK
--// ============================================================
local gunHandlerHooked = false
do
    local ok, GunHandler = pcall(function()
        return require(game:GetService("ReplicatedStorage").Modules.GunHandler)
    end)
    if ok and GunHandler and GunHandler.getAim then
        local oldFunc = GunHandler.getAim
        GunHandler.getAim = function(origin, maxDist)
            -- Hood Customs имеет приоритет, если включён
            local useHood = Settings.HoodCustoms.Silent.Enabled
            local useMain = Settings.Silent.Enabled

            if useHood then
                if Settings.HoodCustoms.Silent.Chance < 100
                   and math.random(1, 100) > Settings.HoodCustoms.Silent.Chance then
                    return oldFunc(origin, maxDist)
                end
                local target = getClosestHood()
                if target then
                    local dir = (target.Position - origin).Unit
                    local dist = (target.Position - origin).Magnitude
                    return dir, math.min(dist, maxDist or 200)
                end
            end

            if useMain then
                if Settings.Silent.RevolverBypass and isRevolverHeld() then
                    return oldFunc(origin, maxDist)
                end
                if Settings.Silent.Chance < 100 and math.random(1, 100) > Settings.Silent.Chance then
                    return oldFunc(origin, maxDist)
                end
                local target = getClosestSilent()
                if target then
                    local dir = (target.Position - origin).Unit
                    local dist = (target.Position - origin).Magnitude
                    return dir, math.min(dist, maxDist or 200)
                end
            end

            return oldFunc(origin, maxDist)
        end
        gunHandlerHooked = true
    end
end

local silentTarget = nil
local silentNextUpdate = 0
local hoodTarget = nil
local hoodNextUpdate = 0

local function updateSilentTarget(now)
    if Settings.HoodCustoms.Silent.Enabled and isHoldingGun() then
        if now >= hoodNextUpdate then
            hoodNextUpdate = now + 0.05
            hoodTarget = getClosestHood()
        end
    else
        hoodTarget = nil
    end

    if not Settings.Silent.Enabled or not isHoldingGun() then
        silentTarget = nil
        return
    end
    if Settings.Silent.RevolverBypass and isRevolverHeld() then
        silentTarget = nil
        return
    end
    if now < silentNextUpdate then return end
    silentNextUpdate = now + 0.05
    silentTarget = getClosestSilent()
end

if not gunHandlerHooked and getrawmetatable and setreadonly and hookmetamethod and newcclosure then
    local mt = getrawmetatable(game)
    if mt then
        local oldNamecall = mt.__namecall
        local oldIndex    = mt.__index
        setreadonly(mt, false)

        local function pickTarget()
            if hoodTarget and hoodTarget.Parent then return hoodTarget end
            if silentTarget and silentTarget.Parent then return silentTarget end
            return nil
        end

        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local target = pickTarget()
            if (method == "Raycast"
                or method == "FindPartOnRay"
                or method == "FindPartOnRayWithIgnoreList"
                or method == "FindPartOnRayWithWhitelist")
                and target
            then
                local camOrigin = Camera.CFrame.Position
                local tpos      = target.Position
                local newDir    = tpos - camOrigin
                if newDir.Magnitude > 0.05 then
                    if method == "Raycast" and self == Workspace then
                        local args = table.pack(...)
                        if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                            args[1] = camOrigin
                            args[2] = newDir
                            return oldNamecall(self, table.unpack(args, 1, args.n))
                        end
                    else
                        local ray = select(1, ...)
                        if typeof(ray) == "Ray" then
                            local args = table.pack(...)
                            args[1] = Ray.new(camOrigin, newDir)
                            return oldNamecall(self, table.unpack(args, 1, args.n))
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)

        mt.__index = newcclosure(function(self, key)
            local target = pickTarget()
            if typeof(self) == "Instance" and self:IsA("Mouse") and target then
                local camOrigin = Camera.CFrame.Position
                local tpos = target.Position
                local dir = tpos - camOrigin
                if dir.Magnitude > 0.05 then
                    if key == "Hit" then
                        return CFrame.lookAt(camOrigin, tpos)
                    elseif key == "UnitRay" then
                        return Ray.new(camOrigin, dir.Unit)
                    elseif key == "Target" then
                        return target
                    end
                end
            end
            return oldIndex(self, key)
        end)

        setreadonly(mt, true)
    end
end

--// ============================================================
--// CAMLOCK (MAIN)
--// ============================================================
local camTarget     = nil
local camKeyActive  = false
local predictState  = nil

--// ============================================================
--// CAMLOCK (HOOD CUSTOMS)
--// ============================================================
local hoodCamTarget        = nil
local hoodCamKeyActive     = false
local hoodPredictState     = nil

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    -- Main camlock
    if Settings.CamLock.Activation == 1 and i.KeyCode == Settings.CamLock.Key then
        camKeyActive = not camKeyActive
    end
    -- Hood camlock
    if Settings.HoodCustoms.CamLock.Activation == 1 and i.KeyCode == Settings.HoodCustoms.CamLock.Key then
        hoodCamKeyActive = not hoodCamKeyActive
    end
end)

UIS.InputEnded:Connect(function(i)
    if Settings.CamLock.Activation == 1 and Settings.CamLock.Hold and i.KeyCode == Settings.CamLock.Key then
        camKeyActive = false
    end
    if Settings.HoodCustoms.CamLock.Activation == 1 and Settings.HoodCustoms.CamLock.Hold and i.KeyCode == Settings.HoodCustoms.CamLock.Key then
        hoodCamKeyActive = false
    end
end)

local function camLockActiveFn()
    if not Settings.CamLock.Enabled then return false end
    if Settings.CamLock.Activation == 1 then return camKeyActive end
    if Settings.CamLock.Activation == 2 then return isHoldingGun() end
    if Settings.CamLock.Activation == 3 then return true end
    return false
end

local function hoodCamLockActiveFn()
    if not Settings.HoodCustoms.CamLock.Enabled then return false end
    if Settings.HoodCustoms.CamLock.Activation == 1 then return hoodCamKeyActive end
    if Settings.HoodCustoms.CamLock.Activation == 2 then return isHoldingGun() end
    if Settings.HoodCustoms.CamLock.Activation == 3 then return true end
    return false
end

local function validCamTarget(part)
    if not part or not part.Parent then return false end
    local char = part.Parent
    if isDead(char) then return false end
    if (Camera.CFrame.Position - part.Position).Magnitude > Settings.CamLock.MaxDistance then return false end
    return passesChecks(char, Settings.CamLock)
end

local function expAlpha(s, dt)
    s = math.clamp(s, 0, 0.999)
    return 1 - math.pow(1 - (1 - s), dt * 60)
end

local function updateCamLock(dt)
    if not camLockActiveFn() then
        camTarget = nil; predictState = nil
        return
    end
    if camTarget and not validCamTarget(camTarget) then
        camTarget = nil; predictState = nil
    end
    if not camTarget then
        camTarget = findTarget(Settings.CamLock.FOV, Settings.CamLock.Part,
            Settings.CamLock.WallCheck, Settings.CamLock)
        if not camTarget then return end
        predictState = camTarget.Position
    end
    if (Camera.CFrame.Position - camTarget.Position).Magnitude > Settings.CamLock.MaxDistance * 1.5 then
        camTarget = nil; return
    end
    local targetPos = camTarget.Position
    if Settings.CamLock.Predict and Settings.CamLock.PredictAmount > 0 then
        local v = camTarget.AssemblyLinearVelocity or Vector3.zero
        targetPos = targetPos + v * Settings.CamLock.PredictAmount
    end
    if not predictState then predictState = targetPos
    else
        predictState = predictState:Lerp(targetPos, expAlpha(Settings.CamLock.PredictSmooth, dt))
    end
    local final = predictState + Settings.CamLock.Offset
    local camPos = Camera.CFrame.Position
    local desired = CFrame.lookAt(camPos, final)
    Camera.CFrame = Camera.CFrame:Lerp(desired, expAlpha(Settings.CamLock.LookSmooth, dt))
end

local function updateHoodCamLock(dt)
    if not hoodCamLockActiveFn() then
        hoodCamTarget = nil; hoodPredictState = nil
        return
    end
    local cfg = Settings.HoodCustoms.CamLock
    if hoodCamTarget and not hoodCamTarget.Parent then
        hoodCamTarget = nil; hoodPredictState = nil
    end
    if hoodCamTarget then
        local c = hoodCamTarget.Parent
        if isDead(c) or (Camera.CFrame.Position - hoodCamTarget.Position).Magnitude > cfg.MaxDistance then
            hoodCamTarget = nil; hoodPredictState = nil
        end
    end
    if not hoodCamTarget then
        local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        local best, bestD = nil, cfg.FOV
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local char = plr.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local part = resolveSilentPartForCam(char, cfg.Part)
                        if part then
                            local sp, on = Camera:WorldToViewportPoint(part.Position)
                            if on then
                                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                if d < bestD then best, bestD = part, d end
                            end
                        end
                    end
                end
            end
        end
        hoodCamTarget = best
        if not hoodCamTarget then return end
        hoodPredictState = hoodCamTarget.Position
    end
    if (Camera.CFrame.Position - hoodCamTarget.Position).Magnitude > cfg.MaxDistance * 1.5 then
        hoodCamTarget = nil; return
    end
    local targetPos = hoodCamTarget.Position
    if cfg.Predict and cfg.PredictAmount > 0 then
        local v = hoodCamTarget.AssemblyLinearVelocity or Vector3.zero
        targetPos = targetPos + v * cfg.PredictAmount
    end
    if not hoodPredictState then hoodPredictState = targetPos
    else
        hoodPredictState = hoodPredictState:Lerp(targetPos, expAlpha(cfg.PredictSmooth, dt))
    end
    local final = hoodPredictState + cfg.Offset
    local camPos = Camera.CFrame.Position
    local desired = CFrame.lookAt(camPos, final)
    Camera.CFrame = Camera.CFrame:Lerp(desired, expAlpha(cfg.LookSmooth, dt))
end

-- Хелпер для Hood CamLock (не дублируем resolveSilentPart с переменной)
function resolveSilentPartForCam(char, partName)
    partName = partName or "Head"
    if partName == "Torso" then
        return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    elseif partName == "Closest Part" then
        return getClosestToCrosshair(char) or char:FindFirstChild("Head")
    elseif partName == "Nearest Part" then
        return getNearestToCamera(char) or char:FindFirstChild("Head")
    end
    return char:FindFirstChild(partName)
        or char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Head")
end

--// ============================================================
--// ANTI-AIM VIEWER (УСИЛЕННЫЙ)
--// ============================================================
-- Логика: наблюдатель видит "легитный" сглаженный угол взгляда головы/шеи/пояса.
-- Рывки camlock / отклонения silent aim маскируются. При OnlyWhenAiming = false
-- маска работает всегда (голова смотрит "по-человечески"), при true — только
-- когда активен silent aim или camlock (любой из вкладок).

local antiAimData = {
    origNeck  = nil,
    origWaist = nil,
    lastLook  = Vector3.new(0, 0, -1),
    drift     = 0,
}

local function setupAntiAim(char)
    if not char then return end
    local neck  = char:FindFirstChild("Neck", true)
    local waist = char:FindFirstChild("Waist", true)
    if neck and neck:IsA("Motor6D") and not antiAimData.origNeck then
        antiAimData.origNeck = neck.C0
    end
    if waist and waist:IsA("Motor6D") and not antiAimData.origWaist then
        antiAimData.origWaist = waist.C0
    end
end

local function resetAntiAim(char)
    if not char then return end
    local neck  = char:FindFirstChild("Neck", true)
    local waist = char:FindFirstChild("Waist", true)
    if neck and antiAimData.origNeck then neck.C0 = antiAimData.origNeck end
    if waist and antiAimData.origWaist then waist.C0 = antiAimData.origWaist end
end

local function updateAntiAim(dt)
    if not Settings.AntiAim.Enabled then
        if LP.Character then resetAntiAim(LP.Character) end
        return
    end
    local char = LP.Character
    if not char then return end

    local neck  = char:FindFirstChild("Neck", true)
    local waist = char:FindFirstChild("Waist", true)
    if not neck and not waist then return end

    setupAntiAim(char)
    if not antiAimData.origNeck and not antiAimData.origWaist then return end

    -- Определяем "реально ли мы сейчас целимся" (любой aim)
    local aiming = (Settings.Silent.Enabled and isHoldingGun())
                    or camLockActiveFn()
                    or (Settings.HoodCustoms.Silent.Enabled and isHoldingGun())
                    or hoodCamLockActiveFn()

    if Settings.AntiAim.OnlyWhenAiming and not aiming then
        resetAntiAim(char)
        return
    end

    -- Куда мы "реально" смотрим
    local camDir = Camera.CFrame.LookVector

    -- Сглаживаем "фейковый" взгляд — он отстаёт от камеры, без рывков
    local lerpVal = math.clamp(1 - Settings.AntiAim.Lerp, 0.01, 1)
    antiAimData.lastLook = antiAimData.lastLook:Lerp(
        camDir,
        math.clamp(lerpVal * dt * 60, 0.02, 0.6)
    )

    -- Дрейф для "человечности"
    antiAimData.drift = antiAimData.drift + dt
    local s = Settings.AntiAim.Strength
    local driftY = math.sin(antiAimData.drift * 0.7) * 0.02 * s
    local driftP = math.cos(antiAimData.drift * 1.1) * 0.015 * s

    local strength = math.clamp(Settings.AntiAim.FakeYaw * s, 0, 1)

    if neck and neck:IsA("Motor6D") and antiAimData.origNeck then
        local look = antiAimData.lastLook
        if look.Magnitude < 1e-3 then look = Vector3.new(0, 0, -1) end
        local base = neck.Part0 and neck.Part0.CFrame or CFrame.new()
        local localDir = base:VectorToObjectSpace(look)
        local yaw = math.atan2(-localDir.X, -localDir.Z) * 0.5
        local pitch = math.asin(math.clamp(localDir.Y, -1, 1)) * 0.5
        neck.C0 = antiAimData.origNeck * CFrame.fromEulerAnglesXYZ(
            math.clamp(pitch * strength + driftP, -0.6, 0.6),
            math.clamp(yaw  * strength + driftY, -0.9, 0.9),
            0)
    end

    if waist and waist:IsA("Motor6D") and antiAimData.origWaist then
        local base = waist.Part0 and waist.Part0.CFrame or CFrame.new()
        local localDir = base:VectorToObjectSpace(antiAimData.lastLook)
        local yaw = math.atan2(-localDir.X, -localDir.Z) * 0.3
        waist.C0 = antiAimData.origWaist * CFrame.fromEulerAnglesXYZ(
            0,
            math.clamp(yaw * strength, -0.45, 0.45),
            0)
    end
end

--// ============================================================
--// HITBOX EXPANDER
--// ============================================================
local hitboxOriginal = {}

local function restoreHitbox(char)
    local data = hitboxOriginal[char]
    if not data then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        pcall(function()
            hrp.Size         = data.size
            hrp.Transparency = data.transparency
            hrp.CanCollide   = data.canCollide
        end)
    end
    hitboxOriginal[char] = nil
end

local function applyHitbox(char)
    if not char or char == LP.Character then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if not hitboxOriginal[char] then
        hitboxOriginal[char] = {
            size         = hrp.Size,
            transparency = hrp.Transparency,
            canCollide   = hrp.CanCollide,
        }
    end

    local size = Settings.Hitbox.Size
    pcall(function()
        hrp.Size         = Vector3.new(size, size, size)
        hrp.CanCollide   = false
        hrp.Transparency = Settings.Hitbox.Transparency
    end)
end

local function updateHitboxes()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            if Settings.Hitbox.Enabled then
                applyHitbox(plr.Character)
            else
                restoreHitbox(plr.Character)
            end
        end
    end
end

Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then restoreHitbox(plr.Character) end
end)

--// ============================================================
--// SPEED
--// ============================================================
local speedHeld = false
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Settings.Speed.Key then speedHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Settings.Speed.Key then speedHeld = false end
end)

local origSpeed = { walk = 16 }
local speedApplied = false
local function applySpeed()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local should = Settings.Speed.Enabled and speedHeld
    if should then
        if not speedApplied then
            origSpeed.walk = hum.WalkSpeed
        end
        hum.WalkSpeed = Settings.Speed.WalkSpeed
        speedApplied = true
    elseif speedApplied then
        hum.WalkSpeed = origSpeed.walk
        speedApplied = false
    end
end

--// ============================================================
--// JUMP
--// ============================================================
local jumpHeld = false
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Space then jumpHeld = true end
    if i.KeyCode == Settings.Jump.Key then jumpHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.Space then jumpHeld = false end
    if i.KeyCode == Settings.Jump.Key then jumpHeld = false end
end)

local function applyJump()
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if Settings.Jump.Enabled then
        hum.UseJumpPower = true
        hum.JumpPower = Settings.Jump.Power
    end
end

--// ============================================================
--// FLY
--// ============================================================
local flyHeld = false
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Settings.Fly.Key then flyHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Settings.Fly.Key then flyHeld = false end
end)

local flyBV = nil
local flyBG = nil

local function stopFly()
    local char = LP.Character
    if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    if char then
        local hum  = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = false end
        if root then
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
        end
    end
    Workspace.Gravity = GRAVITY
end

local function startFly()
    local char = LP.Character
    if not char then return end
    local hum  = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    hum.PlatformStand = true
    if not flyBV or not flyBV.Parent then
        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "FlyVel"
        flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = root
    end
    if not flyBG or not flyBG.Parent then
        flyBG = Instance.new("BodyGyro")
        flyBG.Name = "FlyGyro"
        flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        flyBG.P = 10000
        flyBG.D = 500
        flyBG.Parent = root
    end
end

local function updateFly()
    local should = Settings.Fly.Enabled and flyHeld
    if should then
        startFly()
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or not flyBV then return end
        local cam = Camera.CFrame
        local move = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then move = move.Unit end
        flyBV.Velocity = move * Settings.Fly.Speed
        flyBG.CFrame = cam
        root.AssemblyLinearVelocity = move * Settings.Fly.Speed
    elseif flyBV then
        stopFly()
    end
end

--// ============================================================
--// HEADLESS
--// ============================================================
local function applyHeadless(char)
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    if Settings.Headless.Enabled then
        head.Transparency = 1
    else
        if head:GetAttribute("HeadlessApplied") then
            head.Transparency = 0
        end
    end
    head:SetAttribute("HeadlessApplied", Settings.Headless.Enabled)
end

local function applyHeadlessToChar()
    if LP.Character then applyHeadless(LP.Character) end
end

LP.CharacterAdded:Connect(function(char)
    task.wait(0.25)
    applyHeadless(char)
    applyJump()
    setupAntiAim(char)
end)

--// ============================================================
--// SILENT FOV CIRCLES
--// ============================================================
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5
fovCircle.Color = Color3.fromRGB(178, 168, 226)
fovCircle.Filled = false
fovCircle.Visible = false

local hoodFovCircle = Drawing.new("Circle")
hoodFovCircle.Thickness = 1.5
hoodFovCircle.Color = Color3.fromRGB(255, 182, 193)
hoodFovCircle.Filled = false
hoodFovCircle.Visible = false

--// ============================================================
--// ESP
--// ============================================================
local espCache = {}
local function createESP(plr)
    if espCache[plr] or plr == LP then return end
    espCache[plr] = {
        box    = Drawing.new("Square"),
        name   = Drawing.new("Text"),
        health = Drawing.new("Square"),
        hpBg   = Drawing.new("Square"),
        dist   = Drawing.new("Text"),
        tracer = Drawing.new("Line"),
    }
    local c = espCache[plr]
    c.box.Thickness = 1.5
    c.name.Size = 14; c.name.Center = true; c.name.Outline = true; c.name.Font = Drawing.Fonts.UI
    c.dist.Size = 12; c.dist.Center = true; c.dist.Outline = true; c.dist.Font = Drawing.Fonts.UI
    c.dist.Color = Color3.fromRGB(150,145,172)
    c.tracer.Thickness = 1
    c.tracer.Color = Color3.fromRGB(178,168,226)
end

local function removeESP(plr)
    local c = espCache[plr]
    if c then
        for _, d in pairs(c) do pcall(function() d:Remove() end) end
        espCache[plr] = nil
    end
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)
for _, p in ipairs(Players:GetPlayers()) do createESP(p) end

local function updateESP()
    if not Drawing then return end
    local vs = Camera.ViewportSize
    local baseCol = paletteIndexToColor(Settings.ESP.ColorIndex)
    for plr, c in pairs(espCache) do
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not Settings.ESP.Enabled or not root or not head or not hum or hum.Health <= 0 then
            c.box.Visible=false; c.name.Visible=false; c.health.Visible=false
            c.hpBg.Visible=false; c.dist.Visible=false; c.tracer.Visible=false
        else
            local rp, on = Camera:WorldToViewportPoint(root.Position)
            if not on then
                c.box.Visible=false; c.name.Visible=false; c.health.Visible=false
                c.hpBg.Visible=false; c.dist.Visible=false; c.tracer.Visible=false
            else
                local hp = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                local lp = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
                local h = math.max(20, math.abs(hp.Y - lp.Y))
                local w = h / 2
                local col = baseCol

                c.box.Size = Vector2.new(w, h)
                c.box.Position = Vector2.new(rp.X - w/2, rp.Y - h/2)
                c.box.Color = col
                c.box.Visible = Settings.ESP.Box

                c.name.Text = plr.Name
                c.name.Position = Vector2.new(rp.X, rp.Y - h/2 - 16)
                c.name.Color = col
                c.name.Visible = Settings.ESP.Name

                local ratio = math.clamp(hum.Health/math.max(1,hum.MaxHealth), 0, 1)
                local bh = h * ratio
                local bx = rp.X - w/2 - 6
                c.hpBg.Size = Vector2.new(3, h)
                c.hpBg.Position = Vector2.new(bx, rp.Y - h/2)
                c.hpBg.Color = Color3.fromRGB(60,55,82)
                c.hpBg.Filled = true
                c.hpBg.Visible = Settings.ESP.Health

                c.health.Size = Vector2.new(3, bh)
                c.health.Position = Vector2.new(bx, rp.Y - h/2 + (h - bh))
                c.health.Color = col:Lerp(Color3.fromRGB(255,255,255), 1-ratio)
                c.health.Filled = true
                c.health.Visible = Settings.ESP.Health

                local dist = (Camera.CFrame.Position - root.Position).Magnitude
                c.dist.Text = string.format("[%d]", dist)
                c.dist.Position = Vector2.new(rp.X, rp.Y + h/2 + 3)
                c.dist.Color = baseCol
                c.dist.Visible = Settings.ESP.Distance

                c.tracer.From = Vector2.new(vs.X/2, vs.Y)
                c.tracer.To = Vector2.new(rp.X, rp.Y)
                c.tracer.Color = baseCol
                c.tracer.Visible = Settings.ESP.Tracer
            end
        end
    end
end

--// ============================================================
--// FOG (ATMOSPHERE)
--// ============================================================
local fogAtmosphere = nil

local function getFogAtmosphere()
    if fogAtmosphere and fogAtmosphere.Parent then return fogAtmosphere end
    local atm = Instance.new("Atmosphere")
    atm.Name = "PastelGhostFog"
    atm.Decay = Color3.fromRGB(106, 112, 125)
    atm.Glare = 0
    atm.Haze = 0
    atm.Density = 0.3
    atm.Offset = 0
    atm.Color = paletteIndexToColor(Settings.Fog.ColorIndex)
    atm.Parent = Lighting
    fogAtmosphere = atm
    return atm
end

local function applyFog()
    if not Settings.Fog.Enabled then
        if fogAtmosphere then
            pcall(function() fogAtmosphere:Destroy() end)
            fogAtmosphere = nil
        end
        local old = Lighting:FindFirstChild("PastelGhostFog")
        if old then pcall(function() old:Destroy() end) end
        return
    end
    local atm = getFogAtmosphere()
    if not atm then return end
    atm.Color   = paletteIndexToColor(Settings.Fog.ColorIndex)
    atm.Density = Settings.Fog.Density
    atm.Offset  = Settings.Fog.Offset
    atm.Haze    = Settings.Fog.Haze
    atm.Glare   = 0
    atm.Enabled = true
end

--// ============================================================
--// MAIN LOOP
--// ============================================================
RunService.RenderStepped:Connect(function(dt)
    pcall(function()
        -- FOV круги
        if Settings.Silent.ShowFOV and Settings.Silent.Enabled then
            fovCircle.Visible = true
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            fovCircle.Radius = Settings.Silent.FOV
            fovCircle.Transparency = Settings.Silent.FOVTransparency
        else
            fovCircle.Visible = false
        end

        if Settings.HoodCustoms.Silent.ShowFOV and Settings.HoodCustoms.Silent.Enabled then
            hoodFovCircle.Visible = true
            hoodFovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            hoodFovCircle.Radius = Settings.HoodCustoms.Silent.FOV
            hoodFovCircle.Transparency = Settings.HoodCustoms.Silent.FOVTransparency
        else
            hoodFovCircle.Visible = false
        end

        -- Порядок: сначала Hood camlock (он «храбрее»), если оба активны — Hood побеждает
        if hoodCamLockActiveFn() then
            updateHoodCamLock(dt)
        else
            updateCamLock(dt)
        end

        if not gunHandlerHooked then
            updateSilentTarget(tick())
        end

        updateAntiAim(dt)
        updateHitboxes()
        updateESP()
        applySpeed()
        applyJump()
        updateFly()
        applyFog()

        if Settings.Headless.Enabled and LP.Character then
            applyHeadless(LP.Character)
        end
    end)
end)

--// ============================================================
--// CONFIG
--// ============================================================
local CFG_FOLDER = "DaHoodUltra"
local function ensureFolder()
    if makefolder and not (isfolder and isfolder(CFG_FOLDER)) then
        pcall(makefolder, CFG_FOLDER)
    end
end
local function hasFS() return writefile and readfile and isfile and listfiles end

local function settingsToTable()
    return {
        UI = { ToggleKey = Settings.UI.ToggleKey.Name },
        Silent = Settings.Silent,
        Hitbox = Settings.Hitbox,
        ESP = Settings.ESP,
        Speed = { Enabled=Settings.Speed.Enabled, WalkSpeed=Settings.Speed.WalkSpeed,
                  JumpPower=Settings.Speed.JumpPower, Key=Settings.Speed.Key.Name },
        Fly = { Enabled=Settings.Fly.Enabled, Speed=Settings.Fly.Speed, Key=Settings.Fly.Key.Name },
        Jump = { Enabled=Settings.Jump.Enabled, Power=Settings.Jump.Power, Key=Settings.Jump.Key.Name },
        Headless = Settings.Headless,
        AntiAim = Settings.AntiAim,
        HoodCustoms = (function()
            local t = { Silent = {}, CamLock = {} }
            for k,v in pairs(Settings.HoodCustoms.Silent) do t.Silent[k] = v end
            for k,v in pairs(Settings.HoodCustoms.CamLock) do
                if k == "Key" then t.CamLock[k] = v.Name else t.CamLock[k] = v end
            end
            return t
        end)(),
        CamLock = (function()
            local t = {}
            for k,v in pairs(Settings.CamLock) do
                if k == "Key" then t[k] = v.Name else t[k] = v end
            end
            return t
        end)(),
        Fog = Settings.Fog,
    }
end

local function applyTable(t)
    if not t then return end
    local function keyFromName(n)
        for _, kk in ipairs(Enum.KeyCode:GetEnumItems()) do
            if kk.Name == n then return kk end
        end
        return nil
    end
    if t.UI and t.UI.ToggleKey then
        local k = keyFromName(t.UI.ToggleKey); if k then Settings.UI.ToggleKey = k end
    end
    if t.Silent then for k,v in pairs(t.Silent) do Settings.Silent[k] = v end end
    if t.Hitbox then for k,v in pairs(t.Hitbox) do Settings.Hitbox[k] = v end end
    if t.ESP then for k,v in pairs(t.ESP) do Settings.ESP[k] = v end end
    if t.AntiAim then for k,v in pairs(t.AntiAim) do Settings.AntiAim[k] = v end end
    if t.Fog then
        for k,v in pairs(t.Fog) do Settings.Fog[k] = v end
        Settings.Fog.Density = Settings.Fog.Density or 0.46
        Settings.Fog.Offset  = Settings.Fog.Offset  or 1.23
        Settings.Fog.Haze    = Settings.Fog.Haze    or 4.33
    end
    if t.Headless then for k,v in pairs(t.Headless) do Settings.Headless[k] = v end end
    if t.HoodCustoms then
        if t.HoodCustoms.Silent then
            for k,v in pairs(t.HoodCustoms.Silent) do Settings.HoodCustoms.Silent[k] = v end
        end
        if t.HoodCustoms.CamLock then
            for k,v in pairs(t.HoodCustoms.CamLock) do
                if k == "Key" then
                    local kk = keyFromName(v); if kk then Settings.HoodCustoms.CamLock.Key = kk end
                else Settings.HoodCustoms.CamLock[k] = v end
            end
        end
    end
    for _, name in ipairs({"Speed", "Fly", "Jump", "CamLock"}) do
        if t[name] then
            for k,v in pairs(t[name]) do
                if k == "Key" then
                    local kk = keyFromName(v); if kk then Settings[name].Key = kk end
                else Settings[name][k] = v end
            end
        end
    end
end

local function saveConfig(name)
    if not hasFS() then return false end
    ensureFolder()
    local data = HttpService:JSONEncode(settingsToTable())
    pcall(writefile, CFG_FOLDER.."/"..name..".json", data)
    return true
end
local function loadConfig(name)
    if not hasFS() then return false end
    local path = CFG_FOLDER.."/"..name..".json"
    if isfile and not isfile(path) then return false end
    local ok, data = pcall(readfile, path)
    if not ok then return false end
    local ok2, tbl = pcall(function() return HttpService:JSONDecode(data) end)
    if not ok2 then return false end
    applyTable(tbl); return true
end
local function listConfigs()
    local out = {}
    if not hasFS() then return out end
    ensureFolder()
    local ok, files = pcall(listfiles, CFG_FOLDER)
    if not ok or not files then return out end
    for _, f in ipairs(files) do
        local n = f:match("([^/\\]+)%.json$")
        if n then table.insert(out, n) end
    end
    return out
end
local function deleteConfig(name)
    if not hasFS() then return false end
    local path = CFG_FOLDER.."/"..name..".json"
    if isfile and isfile(path) then
        if delfile then pcall(delfile, path) else pcall(writefile, path, "{}") end
        return true
    end
    return false
end

--// ============================================================
--// UI — PASTEL GHOST
--// ============================================================
local old = PlayerGui:FindFirstChild("PastelGhostUI")
if old then old:Destroy() end

local COLORS = {
    Window     = Color3.fromRGB(239, 236, 245),
    Rail       = Color3.fromRGB(232, 228, 242),
    Panel      = Color3.fromRGB(225, 221, 238),
    Row        = Color3.fromRGB(247, 245, 252),
    Hover      = Color3.fromRGB(240, 236, 250),
    Accent     = Color3.fromRGB(178, 168, 226),
    AccentSoft = Color3.fromRGB(226, 220, 245),
    CtrlOff    = Color3.fromRGB(200, 199, 208),
    CtrlOn     = Color3.fromRGB(170, 166, 190),
    CtrlText   = Color3.fromRGB(255, 255, 255),
    Text       = Color3.fromRGB(72, 68, 92),
    Muted      = Color3.fromRGB(150, 145, 172),
    Line       = Color3.fromRGB(214, 205, 235),
    White      = Color3.fromRGB(255, 255, 255),
    HoodCloud  = Color3.fromRGB(255, 205, 220),
}

local R = 2

local function create(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) create("UICorner", {CornerRadius = UDim.new(0, r or R)}, o) end
local function stroke(o, c, t, tr)
    return create("UIStroke", {Color=c or COLORS.Line, Thickness=t or 1, Transparency=tr or 0,
        ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, o)
end
local function label(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1, Text = text,
        TextColor3 = color or COLORS.Text,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local gui = create("ScreenGui", {
    Name = "PastelGhostUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local main = create("Frame", {
    Name = "Window",
    Size = UDim2.fromOffset(720, 570),
    Position = UDim2.new(0.5, -360, 0.5, -285),
    BackgroundColor3 = COLORS.Window,
    BorderSizePixel = 0,
    Active = true,
    Draggable = false,
}, gui)
corner(main, 4); stroke(main, COLORS.Line, 1)

local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ZIndex = 2,
}, main)
corner(header, 4)

local LOGO_ID = "rbxassetid://106315210147305"
local PAW_ZOOM = 115
local logoFrame = create("Frame", {
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.fromOffset(5, 2),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 3,
}, header)
create("ImageLabel", {
    Size = UDim2.fromOffset(PAW_ZOOM, PAW_ZOOM),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1,
    Image = LOGO_ID,
    ScaleType = Enum.ScaleType.Fit,
    ZIndex = 3,
}, logoFrame)

local pageTitle = label(header, "Main <3", 26, COLORS.Text, true)
pageTitle.Font = Enum.Font.GothamBold
pageTitle.Position = UDim2.fromOffset(82, 0)
pageTitle.Size = UDim2.new(1, -150, 1, 0)
pageTitle.ZIndex = 3

local minimize = create("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -76, 0, 12),
    BackgroundTransparency = 1, Text = "−",
    TextColor3 = COLORS.Muted, Font = Enum.Font.Gotham, TextSize = 23,
    AutoButtonColor = false, ZIndex = 6,
}, header)
local close = create("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -40, 0, 12),
    BackgroundTransparency = 1, Text = "×",
    TextColor3 = COLORS.Muted, Font = Enum.Font.Gotham, TextSize = 22,
    AutoButtonColor = false, ZIndex = 6,
}, header)

local rail = create("Frame", {
    Name = "IconRail",
    Size = UDim2.new(0, 62, 1, -56),
    Position = UDim2.fromOffset(0, 56),
    BackgroundColor3 = COLORS.Rail,
    BorderSizePixel = 0,
    ZIndex = 2,
}, main)
create("UIPadding", {PaddingTop = UDim.new(0, 15), PaddingBottom = UDim.new(0, 12)}, rail)
create("UIListLayout", {
    Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, rail)

local content = create("Frame", {
    Name = "Content",
    Size = UDim2.new(1, -62, 1, -56),
    Position = UDim2.fromOffset(62, 56),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, main)

create("Frame", {Size=UDim2.new(1,0,0,2), Position=UDim2.fromOffset(0,55),
    BackgroundColor3=Color3.fromRGB(128,128,138), BorderSizePixel=0, ZIndex=8}, main)
create("Frame", {Size=UDim2.new(0,2,1,-57), Position=UDim2.fromOffset(61,57),
    BackgroundColor3=Color3.fromRGB(128,128,138), BorderSizePixel=0, ZIndex=8}, main)

local dropdownLayer = create("Frame", {
    Name = "DropdownOverlay",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, ZIndex = 100,
}, gui)

local pages, railButtons, iconParts = {}, {}, {}

local function setIconColor(name, color)
    local b = railButtons[name]
    if not b then return end
    b.TextColor3 = color
    for _, part in ipairs(iconParts[name] or {}) do part.obj[part.prop] = color end
    local st = b:FindFirstChild("IconStroke")
    if st then st.Color = color end
end

local function buildCrosshair(button, parts)
    local box = create("Frame", {Size=UDim2.fromOffset(30,30), AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.fromScale(0.5,0.5), BackgroundTransparency=1, ZIndex=5}, button)
    local ring = create("Frame", {Size=UDim2.fromOffset(18,18), AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.fromScale(0.5,0.5), BackgroundTransparency=1, ZIndex=5}, box)
    create("UICorner", {CornerRadius=UDim.new(1,0)}, ring)
    local rs = create("UIStroke", {Color=COLORS.Muted, Thickness=2.5}, ring)
    table.insert(parts, {obj=rs, prop="Color"})
    local function bar(w,h,ax,ay,px,py)
        local f = create("Frame", {Size=UDim2.fromOffset(w,h), AnchorPoint=Vector2.new(ax,ay),
            Position=UDim2.fromScale(px,py), BackgroundColor3=COLORS.Muted, BorderSizePixel=0, ZIndex=5}, box)
        table.insert(parts, {obj=f, prop="BackgroundColor3"})
    end
    bar(3,8,0.5,0,0.5,0); bar(3,8,0.5,1,0.5,1)
    bar(8,3,0,0.5,0,0.5); bar(8,3,1,0.5,1,0.5)
    bar(4,4,0.5,0.5,0.5,0.5)
end

local function buildSparkles(button, parts)
    local function star(size, px, py)
        local t = create("TextLabel", {
            Size=UDim2.fromOffset(size+8,size+8), AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.new(0,px,0,py), BackgroundTransparency=1,
            Text="★", TextColor3=COLORS.Muted, Font=Enum.Font.GothamBold,
            TextSize=size, ZIndex=5,
        }, button)
        table.insert(parts, {obj=t, prop="TextColor3"})
    end
    star(24,19,28); star(14,33,13); star(12,34,36)
end

local function buildMovement(button, parts)
    local box = create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, ZIndex = 5,
    }, button)
    local function bar(w, h, px, py, ax)
        local f = create("Frame", {
            Size = UDim2.fromOffset(w, h),
            AnchorPoint = Vector2.new(ax or 0, 0.5),
            Position = UDim2.fromOffset(px, py),
            BackgroundColor3 = COLORS.Muted,
            BorderSizePixel = 0, ZIndex = 5,
        }, box)
        create("UICorner", {CornerRadius = UDim.new(1, 0)}, f)
        table.insert(parts, {obj = f, prop = "BackgroundColor3"})
    end
    bar(18, 4, 6,  9, 0)
    bar(24, 4, 3, 15, 0)
    bar(13, 4, 6, 21, 0)
end

--// === Иконка-облачко для Hood customs <3 ===
local function buildCloud(button, parts)
    local cloud = create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, ZIndex = 5,
    }, button)
    -- 3 круга + базовая платформа = облачко
    local function puff(w, h, px, py)
        local f = create("Frame", {
            Size = UDim2.fromOffset(w, h),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, px, 0, py),
            BackgroundColor3 = COLORS.Muted,
            BorderSizePixel = 0, ZIndex = 5,
        }, cloud)
        create("UICorner", {CornerRadius = UDim.new(1, 0)}, f)
        table.insert(parts, {obj = f, prop = "BackgroundColor3"})
    end
    puff(13, 13, 10, 15)
    puff(16, 16, 15, 11)
    puff(12, 12, 21, 15)
    puff(24, 8, 15, 20)
end

local pageIcons = { Main="", Visuals="", Movement="", Misc="⚙", HoodCustoms="" }

local dropdowns = {}
local function closeAllDropdowns()
    for _, item in ipairs(dropdowns) do
        if item.popup then item.popup.Visible = false end
    end
end

local function createPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COLORS.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 3,
    }, content)
    create("UIPadding", {
        PaddingTop = UDim.new(0, 20), PaddingBottom = UDim.new(0, 22),
        PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20),
    }, page)
    create("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages[name] = page

    local button = create("TextButton", {
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = COLORS.AccentSoft,
        BackgroundTransparency = 1,
        Text = pageIcons[name],
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.GothamBold, TextSize = 28,
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5,
    }, rail)
    corner(button, 4)
    if name == "Misc" then
        create("UIStroke", {Name="IconStroke", Color=COLORS.Muted, Thickness=1.2,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual}, button)
    end
    iconParts[name] = {}
    if name == "Main" then buildCrosshair(button, iconParts[name]) end
    if name == "Visuals" then buildSparkles(button, iconParts[name]) end
    if name == "Movement" then buildMovement(button, iconParts[name]) end
    if name == "HoodCustoms" then buildCloud(button, iconParts[name]) end
    railButtons[name] = button

    button.MouseButton1Click:Connect(function()
        for otherName, otherPage in pairs(pages) do
            otherPage.Visible = otherName == name
            railButtons[otherName].BackgroundTransparency = otherName == name and 0 or 1
            setIconColor(otherName, otherName == name and COLORS.Text or COLORS.Muted)
        end
        pageTitle.Text = (name == "HoodCustoms" and "Hood customs <3" or name .. " <3")
        closeAllDropdowns()
    end)
    return page
end

local activeSection = {}
local function section(page, name)
    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1, ZIndex = 3,
    }, page)
    local txt = label(holder, string.upper(name), 10, COLORS.Muted, true)
    txt.Size = UDim2.new(0, 200, 0, 24)
    create("Frame", {Size=UDim2.new(1,-210,0,1), Position=UDim2.new(0,210,0,12),
        BackgroundColor3=COLORS.Line, BorderSizePixel=0}, holder)

    local columns = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, 27),
        BackgroundTransparency = 1,
    }, holder)
    local left = create("Frame", {Size=UDim2.new(0.5,-6,0,0), BackgroundTransparency=1}, columns)
    local right = create("Frame", {Size=UDim2.new(0.5,-6,0,0),
        Position=UDim2.new(0.5,12,0,0), BackgroundTransparency=1}, columns)
    local leftLayout  = create("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, left)
    local rightLayout = create("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, right)

    local info = {frame=holder, columns=columns, left=left, right=right,
        leftLayout=leftLayout, rightLayout=rightLayout, count=0}
    activeSection[page] = info

    local function resize()
        local h = math.max(leftLayout.AbsoluteContentSize.Y, rightLayout.AbsoluteContentSize.Y)
        columns.Size = UDim2.new(1, 0, 0, h)
        holder.Size = UDim2.new(1, 0, 0, 27 + h)
    end
    leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
    rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
    task.defer(resize)
    return holder
end

local rowCounter = 0
local function row(page, title, height)
    local info = activeSection[page]
    if not info then section(page, "Settings"); info = activeSection[page] end
    info.count += 1
    local col = info.count % 2 == 1 and info.left or info.right
    rowCounter += 1
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, height or 46),
        BackgroundColor3 = COLORS.Row,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        LayoutOrder = rowCounter,
        ZIndex = 4,
    }, col)
    corner(card, R); stroke(card, COLORS.Line, 1)
    local lbl = label(card, title, 12, COLORS.Text, false)
    lbl.Position = UDim2.fromOffset(13, 0)
    lbl.Size = UDim2.new(0.55, -13, 1, 0)
    lbl.ZIndex = 5
    card.MouseEnter:Connect(function() card.BackgroundColor3 = COLORS.Hover end)
    card.MouseLeave:Connect(function() card.BackgroundColor3 = COLORS.Row end)
    return card
end

local state = {}
local refreshables = {}
local function addRefresher(fn) table.insert(refreshables, fn) end
local function refreshAll() for _, fn in ipairs(refreshables) do pcall(fn) end end

local function toggle(page, title, defaultValue, getter, setter)
    local card = row(page, title)
    local get = getter or (function() return state[title] end)
    local set = setter or (function(v) state[title] = v end)
    if state[title] == nil then state[title] = defaultValue == true end

    local button = create("TextButton", {
        Size=UDim2.fromOffset(34,20), Position=UDim2.new(1,-43,0.5,-10),
        BackgroundColor3 = get() and COLORS.CtrlOn or COLORS.CtrlOff,
        Text="", AutoButtonColor=false, BorderSizePixel=0, ZIndex=5,
    }, card)
    corner(button, R); stroke(button, COLORS.Line, 1)
    local knob = create("Frame", {
        Size=UDim2.fromOffset(18,18),
        Position = get() and UDim2.new(1,-20,0.5,-9) or UDim2.fromOffset(1,1),
        BackgroundColor3=COLORS.White, BorderSizePixel=0, ZIndex=6,
    }, button)
    corner(knob, R)

    local function refresh()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = get() and COLORS.CtrlOn or COLORS.CtrlOff,
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = get() and UDim2.new(1,-20,0.5,-9) or UDim2.fromOffset(1,1),
        }):Play()
    end
    addRefresher(refresh)
    button.MouseButton1Click:Connect(function() set(not get()); refresh() end)
end

local function slider(page, title, minV, maxV, initial, isFloat, getter, setter)
    local card = row(page, title, 58)
    local get = getter or (function() return state[title] end)
    local set = setter or (function(v) state[title] = v end)
    if state[title] == nil then state[title] = initial or minV end

    local valueLabel = label(card, "", 10, COLORS.Muted, false)
    valueLabel.Size = UDim2.fromOffset(48,16)
    valueLabel.Position = UDim2.new(1,-57,0,4)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.ZIndex = 5

    local bar = create("Frame", {
        Size = UDim2.new(1, -26, 0, 4),
        Position = UDim2.fromOffset(13, 39),
        BackgroundColor3 = COLORS.AccentSoft,
        BorderSizePixel = 0, ZIndex = 5,
    }, card)
    corner(bar, R)
    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = COLORS.Accent,
        BorderSizePixel = 0, ZIndex = 6,
    }, bar)
    corner(fill, R)
    local knob = create("Frame", {
        Size = UDim2.fromOffset(10, 10),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.White,
        BorderSizePixel = 0, ZIndex = 7,
    }, bar)
    corner(knob, R); stroke(knob, COLORS.Accent, 1)

    local function fmt(v)
        if isFloat then return string.format("%.2f", v) end
        return tostring(math.floor(v + 0.5))
    end
    local function refresh()
        local v = math.clamp(get(), minV, maxV)
        local rel = (v - minV) / (maxV - minV)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valueLabel.Text = fmt(v)
    end
    refresh()
    addRefresher(refresh)

    local dragging = false
    local function update(absX)
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local rel = math.clamp((absX - bar.AbsolutePosition.X) / w, 0, 1)
        local raw = minV + (maxV - minV) * rel
        local step = isFloat and 0.01 or 1
        raw = math.floor(raw / step + 0.5) * step
        raw = math.clamp(raw, minV, maxV)
        set(raw); refresh()
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; update(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
           or i.UserInputType == Enum.UserInputType.Touch) then
            update(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function dropdown(page, title, getter, setter, getItems)
    local card = row(page, title, 46)
    card.ClipsDescendants = false
    card.ZIndex = 20

    local btn = create("TextButton", {
        Size = UDim2.fromOffset(120, 27),
        Position = UDim2.new(1, -130, 0.5, -13),
        BackgroundColor3 = COLORS.CtrlOff,
        Text = tostring(getter()) .. "  ▾",
        TextColor3 = COLORS.CtrlText, Font = Enum.Font.GothamBold, TextSize = 11,
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 21,
    }, card)
    corner(btn, R); stroke(btn, COLORS.Line, 1)

    local popup = create("Frame", {
        Size = UDim2.fromOffset(200, 220),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0, Visible = false, ZIndex = 110,
    }, dropdownLayer)
    corner(popup, R); stroke(popup, COLORS.Line, 1)

    local search = create("TextBox", {
        Size = UDim2.new(1, -12, 0, 27),
        Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = COLORS.Row,
        Text = "", PlaceholderText = "Search...",
        TextColor3 = COLORS.Text, PlaceholderColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham, TextSize = 11,
        ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 111,
    }, popup)
    corner(search, R); stroke(search, COLORS.Line, 1)

    local list = create("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -42),
        Position = UDim2.fromOffset(6, 36),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = COLORS.Accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 111,
    }, popup)
    create("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, list)

    local function rebuild()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
        end
        local q = string.lower(search.Text)
        local found = 0
        for _, opt in ipairs(getItems()) do
            if string.find(string.lower(tostring(opt)), q, 1, true) then
                found += 1
                local item = create("TextButton", {
                    Size = UDim2.new(1, -2, 0, 27),
                    BackgroundColor3 = COLORS.Row,
                    Text = tostring(opt), TextColor3 = COLORS.Text,
                    Font = Enum.Font.Gotham, TextSize = 11,
                    AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 112,
                }, list)
                corner(item, R)
                item.MouseEnter:Connect(function() item.BackgroundColor3 = COLORS.AccentSoft end)
                item.MouseLeave:Connect(function() item.BackgroundColor3 = COLORS.Row end)
                item.MouseButton1Click:Connect(function()
                    setter(opt)
                    btn.Text = tostring(opt) .. "  ▾"
                    popup.Visible = false
                end)
            end
        end
        if found == 0 then
            local e = label(list, "No matches", 11, COLORS.Muted, false)
            e.Size = UDim2.new(1, 0, 0, 27); e.ZIndex = 112
        end
    end

    local function place()
        local abs = btn.AbsolutePosition
        local size = btn.AbsoluteSize
        local screen = gui.AbsoluteSize
        local x = math.clamp(abs.X + size.X - 200, 6, math.max(6, screen.X - 206))
        local y = abs.Y + size.Y + 4
        if y + 220 > screen.Y - 6 then y = math.max(6, abs.Y - 224) end
        popup.Position = UDim2.fromOffset(x, y)
    end

    search:GetPropertyChangedSignal("Text"):Connect(rebuild)
    btn.MouseButton1Click:Connect(function()
        closeAllDropdowns()
        popup.Visible = true
        place(); search.Text = ""; rebuild(); search:CaptureFocus()
    end)
    addRefresher(function() btn.Text = tostring(getter()) .. "  ▾" end)
    table.insert(dropdowns, {popup = popup})
end

local function colorPalette(page, title, getIndex, setIndex)
    local card = row(page, title, 72)
    local grid = create("Frame", {
        Size = UDim2.new(1, -26, 0, 22),
        Position = UDim2.fromOffset(13, 30),
        BackgroundTransparency = 1, ZIndex = 5,
    }, card)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, grid)

    local swatches = {}
    local function refresh()
        local sel = getIndex()
        for i, s in ipairs(swatches) do
            local isSel = (i == sel)
            s.stroke.Color = isSel and COLORS.Accent or COLORS.Line
            s.stroke.Thickness = isSel and 2 or 1
            s.frame.Size = isSel and UDim2.fromOffset(22, 22) or UDim2.fromOffset(18, 18)
        end
    end

    for i, entry in ipairs(PALETTE) do
        local sw = create("Frame", {
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = entry.color,
            BorderSizePixel = 0, ZIndex = 6, LayoutOrder = i,
        }, grid)
        corner(sw, 3)
        local st = stroke(sw, COLORS.Line, 1)
        local btn = create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, Text = "",
            AutoButtonColor = false, ZIndex = 7,
        }, sw)
        btn.MouseButton1Click:Connect(function()
            setIndex(i); refresh()
        end)
        table.insert(swatches, {frame = sw, stroke = st})
    end
    refresh()
    addRefresher(refresh)
end

local function keybind(page, title, getKey, setKey)
    local card = row(page, title, 46)
    local btn = create("TextButton", {
        Size = UDim2.fromOffset(130, 27),
        Position = UDim2.new(1, -140, 0.5, -13),
        BackgroundColor3 = COLORS.CtrlOff,
        Text = getKey().Name .. "  ▾",
        TextColor3 = COLORS.CtrlText, Font = Enum.Font.GothamBold, TextSize = 11,
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    corner(btn, R); stroke(btn, COLORS.Line, 1)
    btn.MouseButton1Click:Connect(function()
        btn.Text = "Press a key..."
        local conn
        conn = UIS.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                setKey(input.KeyCode)
                btn.Text = input.KeyCode.Name .. "  ▾"
                conn:Disconnect()
            end
        end)
    end)
    return btn
end

--// ============================================================
--// PAGE BUILD
--// ============================================================
local mainPage = createPage("Main")

section(mainPage, "CamLock")
toggle(mainPage, "CamLock enabled", false,
    function() return Settings.CamLock.Enabled end,
    function(v) Settings.CamLock.Enabled = v end)
dropdown(mainPage, "Activation",
    function()
        return ({[1]="Key",[2]="Hold Tool",[3]="Always"})[Settings.CamLock.Activation]
    end,
    function(v)
        if v == "Key" then Settings.CamLock.Activation = 1
        elseif v == "Hold Tool" then Settings.CamLock.Activation = 2
        else Settings.CamLock.Activation = 3 end
    end,
    function() return {"Key","Hold Tool","Always"} end)
dropdown(mainPage, "Target part",
    function() return Settings.CamLock.Part end,
    function(v) Settings.CamLock.Part = v end,
    function() return {"Head","Torso","HumanoidRootPart","UpperTorso","LowerTorso",
        "LeftLeg","RightLeg","LeftArm","RightArm","LeftHand","RightHand",
        "Closest Part","Nearest Part"} end)
slider(mainPage, "CamLock FOV", 20, 800, 200, false,
    function() return Settings.CamLock.FOV end,
    function(v) Settings.CamLock.FOV = v end)
slider(mainPage, "Max distance", 20, 500, 250, false,
    function() return Settings.CamLock.MaxDistance end,
    function(v) Settings.CamLock.MaxDistance = v end)
slider(mainPage, "Look smooth", 0, 0.95, 0.25, true,
    function() return Settings.CamLock.LookSmooth end,
    function(v) Settings.CamLock.LookSmooth = v end)
toggle(mainPage, "Prediction", true,
    function() return Settings.CamLock.Predict end,
    function(v) Settings.CamLock.Predict = v end)
slider(mainPage, "Predict amount", 0, 1, 0.15, true,
    function() return Settings.CamLock.PredictAmount end,
    function(v) Settings.CamLock.PredictAmount = v end)
slider(mainPage, "Predict smooth", 0, 0.98, 0.8, true,
    function() return Settings.CamLock.PredictSmooth end,
    function(v) Settings.CamLock.PredictSmooth = v end)
toggle(mainPage, "Wall check", false,
    function() return Settings.CamLock.WallCheck end,
    function(v) Settings.CamLock.WallCheck = v end)
toggle(mainPage, "Knock check", true,
    function() return Settings.CamLock.KnockCheck end,
    function(v) Settings.CamLock.KnockCheck = v end)
toggle(mainPage, "Carried check", false,
    function() return Settings.CamLock.CarriedCheck end,
    function(v) Settings.CamLock.CarriedCheck = v end)
toggle(mainPage, "Dead check", true,
    function() return Settings.CamLock.DeadCheck end,
    function(v) Settings.CamLock.DeadCheck = v end)

keybind(mainPage, "CamLock key",
    function() return Settings.CamLock.Key end,
    function(k) Settings.CamLock.Key = k end)

section(mainPage, "Silent Aim")
toggle(mainPage, "Silent enabled", false,
    function() return Settings.Silent.Enabled end,
    function(v) Settings.Silent.Enabled = v end)
dropdown(mainPage, "Silent part",
    function() return Settings.Silent.Part end,
    function(v) Settings.Silent.Part = v; syncAimPart() end,
    function() return {"Head","Torso","HumanoidRootPart","UpperTorso","LowerTorso",
        "LeftLeg","RightLeg","LeftArm","RightArm","LeftHand","RightHand",
        "Closest Part","Nearest Part"} end)
slider(mainPage, "Hit chance", 0, 100, 100, false,
    function() return Settings.Silent.Chance end,
    function(v) Settings.Silent.Chance = v end)
toggle(mainPage, "Show FOV", true,
    function() return Settings.Silent.ShowFOV end,
    function(v) Settings.Silent.ShowFOV = v end)
slider(mainPage, "FOV radius", 20, 800, 200, false,
    function() return Settings.Silent.FOV end,
    function(v) Settings.Silent.FOV = v end)
slider(mainPage, "FOV transparency", 0, 1, 0.5, true,
    function() return Settings.Silent.FOVTransparency end,
    function(v) Settings.Silent.FOVTransparency = v end)
toggle(mainPage, "Wall check", false,
    function() return Settings.Silent.WallCheck end,
    function(v) Settings.Silent.WallCheck = v end)
toggle(mainPage, "Carried check", false,
    function() return Settings.Silent.CarriedCheck end,
    function(v) Settings.Silent.CarriedCheck = v end)
toggle(mainPage, "Knock check", false,
    function() return Settings.Silent.KnockCheck end,
    function(v) Settings.Silent.KnockCheck = v end)
toggle(mainPage, "Dead check", true,
    function() return Settings.Silent.DeadCheck end,
    function(v) Settings.Silent.DeadCheck = v end)
toggle(mainPage, "Revolver bypass", false,
    function() return Settings.Silent.RevolverBypass end,
    function(v) Settings.Silent.RevolverBypass = v end)

section(mainPage, "Hitbox Expander")
toggle(mainPage, "Hitbox enabled", false,
    function() return Settings.Hitbox.Enabled end,
    function(v)
        Settings.Hitbox.Enabled = v
        updateHitboxes()
        if not v then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then restoreHitbox(plr.Character) end
            end
        end
    end)
slider(mainPage, "Hitbox size", 1, 30, 15, false,
    function() return Settings.Hitbox.Size end,
    function(v) Settings.Hitbox.Size = v; updateHitboxes() end)
slider(mainPage, "Hitbox transparency", 0, 1, 0.5, true,
    function() return Settings.Hitbox.Transparency end,
    function(v) Settings.Hitbox.Transparency = v; updateHitboxes() end)

--// ==== HOOD CUSTOMS <3 ====
local hoodPage = createPage("HoodCustoms")

section(hoodPage, "Hood CamLock")
toggle(hoodPage, "CamLock enabled", false,
    function() return Settings.HoodCustoms.CamLock.Enabled end,
    function(v) Settings.HoodCustoms.CamLock.Enabled = v; if not v then hoodCamTarget=nil end end)
dropdown(hoodPage, "Activation",
    function()
        return ({[1]="Key",[2]="Hold Tool",[3]="Always"})[Settings.HoodCustoms.CamLock.Activation]
    end,
    function(v)
        if v == "Key" then Settings.HoodCustoms.CamLock.Activation = 1
        elseif v == "Hold Tool" then Settings.HoodCustoms.CamLock.Activation = 2
        else Settings.HoodCustoms.CamLock.Activation = 3 end
    end,
    function() return {"Key","Hold Tool","Always"} end)
dropdown(hoodPage, "Target part",
    function() return Settings.HoodCustoms.CamLock.Part end,
    function(v) Settings.HoodCustoms.CamLock.Part = v end,
    function() return {"Head","Torso","HumanoidRootPart","UpperTorso","LowerTorso",
        "LeftLeg","RightLeg","LeftArm","RightArm","LeftHand","RightHand",
        "Closest Part","Nearest Part"} end)
slider(hoodPage, "CamLock FOV", 20, 800, 200, false,
    function() return Settings.HoodCustoms.CamLock.FOV end,
    function(v) Settings.HoodCustoms.CamLock.FOV = v end)
slider(hoodPage, "Max distance", 20, 500, 250, false,
    function() return Settings.HoodCustoms.CamLock.MaxDistance end,
    function(v) Settings.HoodCustoms.CamLock.MaxDistance = v end)
slider(hoodPage, "Look smooth", 0, 0.95, 0.25, true,
    function() return Settings.HoodCustoms.CamLock.LookSmooth end,
    function(v) Settings.HoodCustoms.CamLock.LookSmooth = v end)
toggle(hoodPage, "Prediction", true,
    function() return Settings.HoodCustoms.CamLock.Predict end,
    function(v) Settings.HoodCustoms.CamLock.Predict = v end)
slider(hoodPage, "Predict amount", 0, 1, 0.15, true,
    function() return Settings.HoodCustoms.CamLock.PredictAmount end,
    function(v) Settings.HoodCustoms.CamLock.PredictAmount = v end)
slider(hoodPage, "Predict smooth", 0, 0.98, 0.8, true,
    function() return Settings.HoodCustoms.CamLock.PredictSmooth end,
    function(v) Settings.HoodCustoms.CamLock.PredictSmooth = v end)
keybind(hoodPage, "CamLock key",
    function() return Settings.HoodCustoms.CamLock.Key end,
    function(k) Settings.HoodCustoms.CamLock.Key = k end)

section(hoodPage, "Hood Silent Aim")
toggle(hoodPage, "Silent enabled", false,
    function() return Settings.HoodCustoms.Silent.Enabled end,
    function(v) Settings.HoodCustoms.Silent.Enabled = v end)
dropdown(hoodPage, "Silent part",
    function() return Settings.HoodCustoms.Silent.Part end,
    function(v) Settings.HoodCustoms.Silent.Part = v; syncHoodAimPart() end,
    function() return {"Head", "Torso", "HumanoidRootPart"} end)
toggle(hoodPage, "Silent enabled", false,
    function() return Settings.HoodCustoms.Silent.Enabled end,
    function(v) Settings.HoodCustoms.Silent.Enabled = v end)

dropdown(hoodPage, "Silent part",
    function() return Settings.HoodCustoms.Silent.Part end,
    function(v) Settings.HoodCustoms.Silent.Part = v; syncHoodAimPart() end,
    function() return {"Head","Torso","HumanoidRootPart","UpperTorso","LowerTorso",
        "LeftLeg","RightLeg","LeftArm","RightArm","LeftHand","RightHand",
        "Closest Part","Nearest Part"} end)

slider(hoodPage, "Hit chance", 0, 100, 100, false,
    function() return Settings.HoodCustoms.Silent.Chance end,
    function(v) Settings.HoodCustoms.Silent.Chance = v end)
toggle(hoodPage, "Show FOV", true,
    function() return Settings.HoodCustoms.Silent.ShowFOV end,
    function(v) Settings.HoodCustoms.Silent.ShowFOV = v end)
slider(hoodPage, "FOV radius", 20, 800, 200, false,
    function() return Settings.HoodCustoms.Silent.FOV end,
    function(v) Settings.HoodCustoms.Silent.FOV = v end)
slider(hoodPage, "FOV transparency", 0, 1, 0.5, true,
    function() return Settings.HoodCustoms.Silent.FOVTransparency end,
    function(v) Settings.HoodCustoms.Silent.FOVTransparency = v end)
slider(hoodPage, "FOV transparency", 0, 1, 0.5, true,
    function() return Settings.HoodCustoms.Silent.FOVTransparency end,
    function(v) Settings.HoodCustoms.Silent.FOVTransparency = v end)

--// ==== VISUALS ====
local visualsPage = createPage("Visuals")

section(visualsPage, "ESP")
toggle(visualsPage, "ESP enabled", false,
    function() return Settings.ESP.Enabled end,
    function(v) Settings.ESP.Enabled = v end)
toggle(visualsPage, "Box", true,
    function() return Settings.ESP.Box end,
    function(v) Settings.ESP.Box = v end)
toggle(visualsPage, "Name", true,
    function() return Settings.ESP.Name end,
    function(v) Settings.ESP.Name = v end)
toggle(visualsPage, "Health", true,
    function() return Settings.ESP.Health end,
    function(v) Settings.ESP.Health = v end)
toggle(visualsPage, "Distance", true,
    function() return Settings.ESP.Distance end,
    function(v) Settings.ESP.Distance = v end)
toggle(visualsPage, "Tracer", false,
    function() return Settings.ESP.Tracer end,
    function(v) Settings.ESP.Tracer = v end)
colorPalette(visualsPage, "ESP color",
    function() return Settings.ESP.ColorIndex end,
    function(i) Settings.ESP.ColorIndex = i end)

section(visualsPage, "Fog")
toggle(visualsPage, "Fog enabled", false,
    function() return Settings.Fog.Enabled end,
    function(v) Settings.Fog.Enabled = v end)
slider(visualsPage, "Density", 0, 1, 0.46, true,
    function() return Settings.Fog.Density end,
    function(v) Settings.Fog.Density = v end)
slider(visualsPage, "Offset", 0, 5, 1.23, true,
    function() return Settings.Fog.Offset end,
    function(v) Settings.Fog.Offset = v end)
slider(visualsPage, "Haze", 0, 10, 4.33, true,
    function() return Settings.Fog.Haze end,
    function(v) Settings.Fog.Haze = v end)
colorPalette(visualsPage, "Fog color",
    function() return Settings.Fog.ColorIndex end,
    function(i) Settings.Fog.ColorIndex = i end)

section(visualsPage, "Headless")
toggle(visualsPage, "Headless", false,
    function() return Settings.Headless.Enabled end,
    function(v)
        Settings.Headless.Enabled = v
        if LP.Character then applyHeadless(LP.Character) end
    end)

--// ==== MOVEMENT ====
local movementPage = createPage("Movement")

section(movementPage, "Speed")
toggle(movementPage, "Speed enabled", false,
    function() return Settings.Speed.Enabled end,
    function(v) Settings.Speed.Enabled = v end)
slider(movementPage, "Walk speed", 16, 200, 45, false,
    function() return Settings.Speed.WalkSpeed end,
    function(v) Settings.Speed.WalkSpeed = v end)
keybind(movementPage, "Speed key",
    function() return Settings.Speed.Key end,
    function(k) Settings.Speed.Key = k end)

section(movementPage, "Jump")
toggle(movementPage, "Jump enabled", false,
    function() return Settings.Jump.Enabled end,
    function(v) Settings.Jump.Enabled = v end)
slider(movementPage, "Jump power", 50, 300, 75, false,
    function() return Settings.Jump.Power end,
    function(v) Settings.Jump.Power = v end)

section(movementPage, "Fly")
toggle(movementPage, "Fly enabled", false,
    function() return Settings.Fly.Enabled end,
    function(v)
        Settings.Fly.Enabled = v
        if not v then stopFly() end
    end)
slider(movementPage, "Fly speed", 10, 300, 60, false,
    function() return Settings.Fly.Speed end,
    function(v) Settings.Fly.Speed = v end)
keybind(movementPage, "Fly key",
    function() return Settings.Fly.Key end,
    function(k) Settings.Fly.Key = k end)

--// ==== MISC ====
local miscPage = createPage("Misc")

section(miscPage, "Anti-Aim Viewer")
toggle(miscPage, "Anti-Aim enabled", true,
    function() return Settings.AntiAim.Enabled end,
    function(v)
        Settings.AntiAim.Enabled = v
        if not v and LP.Character then resetAntiAim(LP.Character) end
    end)
toggle(miscPage, "Only when aiming", false,
    function() return Settings.AntiAim.OnlyWhenAiming end,
    function(v) Settings.AntiAim.OnlyWhenAiming = v end)
slider(miscPage, "Lerp (less = smoother)", 0, 0.99, 0.85, true,
    function() return Settings.AntiAim.Lerp end,
    function(v) Settings.AntiAim.Lerp = v end)
slider(miscPage, "Strength", 0, 1, 1, true,
    function() return Settings.AntiAim.Strength end,
    function(v) Settings.AntiAim.Strength = v end)
slider(miscPage, "Fake yaw", 0, 1, 0.35, true,
    function() return Settings.AntiAim.FakeYaw end,
    function(v) Settings.AntiAim.FakeYaw = v end)

section(miscPage, "Config manager")

local cfgNameCard = row(miscPage, "Config name", 46)
local cfgNameBox = create("TextBox", {
    Size = UDim2.fromOffset(150, 27),
    Position = UDim2.new(1, -160, 0.5, -13),
    BackgroundColor3 = COLORS.Row,
    Text = "default", PlaceholderText = "Config name...",
    TextColor3 = COLORS.Text, PlaceholderColor3 = COLORS.Muted,
    Font = Enum.Font.Gotham, TextSize = 12,
    ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 5,
}, cfgNameCard)
corner(cfgNameBox, R); stroke(cfgNameBox, COLORS.Line, 1)

local selectedConfig = "default"
cfgNameBox:GetPropertyChangedSignal("Text"):Connect(function()
    selectedConfig = cfgNameBox.Text
end)

dropdown(miscPage, "Select config",
    function() return selectedConfig end,
    function(v) selectedConfig = v; cfgNameBox.Text = v end,
    function() return listConfigs() end)

local function actionBtn(title, onClick)
    local card = row(miscPage, title, 42)
    local b = create("TextButton", {
        Size = UDim2.new(1, -18, 1, -10),
        Position = UDim2.fromOffset(9, 5),
        BackgroundColor3 = COLORS.CtrlOff,
        Text = title, TextColor3 = COLORS.CtrlText,
        Font = Enum.Font.GothamMedium, TextSize = 12,
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    corner(b, R); stroke(b, COLORS.Line, 1)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = COLORS.CtrlOn end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = COLORS.CtrlOff end)
    b.MouseButton1Click:Connect(function() onClick(b) end)
end

actionBtn("Save config", function(b)
    local ok = saveConfig(selectedConfig)
    b.Text = ok and "Saved!" or "No file I/O"
    task.delay(1.2, function() if b.Parent then b.Text = "Save config" end end)
end)

actionBtn("Load config", function(b)
    local ok = loadConfig(selectedConfig)
    b.Text = ok and "Loaded!" or "Not found"
    task.delay(1.2, function() if b.Parent then b.Text = "Load config" end end)
    refreshAll()
end)

actionBtn("Delete config", function(b)
    local ok = deleteConfig(selectedConfig)
    b.Text = ok and "Deleted" or "Not found"
    task.delay(1.2, function() if b.Parent then b.Text = "Delete config" end end)
end)

actionBtn("List configs", function(b)
    local cfgs = listConfigs()
    b.Text = #cfgs > 0 and (#cfgs .. " configs") or "(empty)"
    print("Configs: " .. table.concat(cfgs, ", "))
    task.delay(1.2, function() if b.Parent then b.Text = "List configs" end end)
end)
section(miscPage, "UI")
keybind(miscPage, "Toggle UI key",
    function() return Settings.UI.ToggleKey end,
    function(k) Settings.UI.ToggleKey = k end)

--// ============================================================
--// СТАВИМ DEFAULT PAGE + ОБРАБОТЧИКИ UI
--// ============================================================
for name, page in pairs(pages) do
    page.Visible = (name == "Main")
    if railButtons[name] then
        railButtons[name].BackgroundTransparency = (name == "Main") and 0 or 1
        setIconColor(name, name == "Main" and COLORS.Text or COLORS.Muted)
    end
end
pageTitle.Text = "Main <3"

-- перетаскивание окна
do
    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = main.Position
        end
    end)
    header.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
           or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
           or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                      startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- minimize / close
local minimized = false
local savedSize = UDim2.new(0.5, -360, 0.5, -285)
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        savedSize = main.Position
        main.Size = UDim2.fromOffset(main.Size.X.Offset, 56)
    else
        main.Size = UDim2.fromOffset(720, 570)
    end
end)
close.MouseButton1Click:Connect(function()
    gui.Enabled = not gui.Enabled
end)

-- toggle UI по клавише
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Settings.UI.ToggleKey then
        gui.Enabled = not gui.Enabled
    end
end)

-- закрытие дропдаунов кликом по пустому месту
game:GetService("UserInputService").InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        closeAllDropdowns()
    end
end)

-- первичный refresh
refreshAll()

print("[DaHood Ultra v24 — Pastel Ghost Edition] loaded. UI toggle:", Settings.UI.ToggleKey.Name)
