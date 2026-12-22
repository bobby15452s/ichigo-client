-- ═══════════════════════════════════════════════════════════════════════════════
--  ⚔  ICHIGO CLIENT v18.1 — HOLLOW FARM + BOAT FLY EDITION
--  Bleach temalı • Mor / Violet arayüz • 1./2./3. Deniz otomatik algılama
--  Auto Farm • Auto Boss • Auto Chest • Auto Fruit • Sea Events • Mirage / Prehistoric
--  Boat Fly: gemiyi havaya kaldır, hız ve yüksekliği slider'dan ayarla
--  REDZ Hub referans verileriyle yeniden yazıldı (v18 — ENI rebuild)
-- ═══════════════════════════════════════════════════════════════════════════════

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Lighting          = game:GetService("Lighting")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local VirtualUser       = game:GetService("VirtualUser")
local TeleportService   = game:GetService("TeleportService")
local HttpService       = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer

local function waitFor(parent, name, timeout)
    if not parent then return nil end
    local ok, inst = pcall(function() return parent:WaitForChild(name, timeout or 10) end)
    if ok and inst then return inst end
    return parent:FindFirstChild(name)
end

local Remotes       = waitFor(ReplicatedStorage, "Remotes", 10)
local CommF         = Remotes and waitFor(Remotes, "CommF_", 10)
local EnemiesFolder = waitFor(workspace, "Enemies", 6)

local GUIParent
if gethui then
    local ok, h = pcall(gethui)
    if ok and h then GUIParent = h end
end
if not GUIParent then GUIParent = LP:WaitForChild("PlayerGui") end

-- ═══════════════ DENİZ ALGILAMA ═══════════════
local SEA = 0
if game.PlaceId == 2753915549 then SEA = 1
elseif game.PlaceId == 4442272183 then SEA = 2
elseif game.PlaceId == 7449423635 then SEA = 3 end
local SEA_NAME = ({[1] = "1. Deniz", [2] = "2. Deniz", [3] = "3. Deniz"})[SEA] or "Bilinmeyen Deniz"

-- ═══════════════ DURUM ═══════════════
local S = {
    Theme = "Violet", ToggleKey = Enum.KeyCode.RightAlt,
    FarmTool = "Melee", AutoHaki = true, FastAttack = false, ClickDelay = 0.1, FarmOffset = 8,
    AutoFarm = false, AutoBoss = false, BossPick = nil, AutoChest = false, AutoFruit = false, FruitNotify = true,
    AutoSea = false, AutoMirage = false, AutoPrehistoric = false, AutoLeviathan = false,
    DangerLevel = "6", BoatSpeed = 350, BoatHeight = 60, BoatFly = false,
    ESPPlayers = false, ESPNpc = false, ESPChest = false, ESPFruit = false,
    FullBright = false, NoFog = false, FPSBoost = false,
    Fly = false, FlySpeed = 80, Noclip = false, InfJump = false, AntiAFK = true, Speed = 16, Jump = 50,
    KillAura = false, AuraRange = 80, IslandPick = nil,
}

local toggleWidgets = {}
local function forceToggle(flag, val)
    local w = toggleWidgets[flag]
    if w then w.set(val) else S[flag] = val end
end

-- ═══════════════ GENEL YARDIMCILAR ═══════════════
local function getChar()
    local c = LP.Character
    if not c then return nil end
    return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end
local function getHRP()
    local _, hrp = getChar()
    return hrp
end
local function fireRemote(...)
    if not CommF then return nil end
    local args = {...}
    local ok, res = pcall(function() return CommF:InvokeServer(table.unpack(args)) end)
    if ok then return res end
    return nil
end
local function getLevel()
    local ok, lv = pcall(function() return LP.Data.Level.Value end)
    return ok and tonumber(lv) or 1
end
local function getQuestState()
    local ok, visible, text = pcall(function()
        local main = LP.PlayerGui:FindFirstChild("Main")
        local q = main and main:FindFirstChild("Quest")
        if not q then return false, "" end
        local title = q:FindFirstChild("Container") and q.Container:FindFirstChild("QuestTitle")
        local t = title and title:FindFirstChild("Title")
        return q.Visible == true, (t and t.Text) or ""
    end)
    if ok then return visible == true, text or "" end
    return false, ""
end
local function hasTool(name)
    local c = LP.Character
    if c and c:FindFirstChild(name) then return true end
    local bp = LP.Backpack
    return bp ~= nil and bp:FindFirstChild(name) ~= nil
end
local function playClick()
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://9074980445"
        s.Volume = 0.12
        s.Parent = GUIParent
        s:Play()
        task.delay(0.25, function() s:Destroy() end)
    end)
end

-- ═══════════════ GÖREV TABLOSU (SEVİYE ARALIĞINA GÖRE) ═══════════════
local function q(minLv, maxLv, mob, questName, num, gx, gy, gz)
    return {min = minLv, max = maxLv, mob = mob, quest = questName, num = num, giver = Vector3.new(gx, gy, gz)}
end

local QUESTS = {
    [1] = {
        q(10, 15, "Monkey", "JungleQuest", 1, -1598, 37, 153),
        q(15, 30, "Gorilla", "JungleQuest", 2, -1598, 37, 153),
        q(30, 40, "Pirate", "BuggyQuest1", 1, -1140, 4, 3829),
        q(40, 60, "Brute", "BuggyQuest1", 2, -1140, 4, 3829),
        q(60, 75, "Desert Bandit", "DesertQuest", 1, 897, 6, 4389),
        q(75, 90, "Desert Officer", "DesertQuest", 2, 897, 6, 4389),
        q(90, 100, "Snow Bandit", "SnowQuest", 1, 1385, 87, -1298),
        q(100, 120, "Snowman", "SnowQuest", 2, 1385, 87, -1298),
        q(120, 150, "Chief Petty Officer", "MarineQuest2", 1, -5035, 29, 4326),
        q(150, 175, "Sky Bandit", "SkyQuest", 1, -4844, 718, -2621),
        q(175, 190, "Dark Master", "SkyQuest", 2, -4844, 718, -2621),
        q(190, 210, "Prisoner", "PrisonerQuest", 1, 5306, 2, 477),
        q(210, 250, "Dangerous Prisoner", "PrisonerQuest", 2, 5306, 2, 477),
        q(250, 275, "Toga Warrior", "ColosseumQuest", 1, -1581, 7, -2982),
        q(275, 300, "Gladiator", "ColosseumQuest", 2, -1581, 7, -2982),
        q(300, 325, "Military Soldier", "MagmaQuest", 1, -5319, 12, 8515),
        q(325, 375, "Military Spy", "MagmaQuest", 2, -5319, 12, 8515),
        q(375, 400, "Fishman Warrior", "FishmanQuest", 1, 61122, 18, 1567),
        q(400, 450, "Fishman Commando", "FishmanQuest", 2, 61122, 18, 1567),
        q(450, 475, "God's Guard", "SkyExp1Quest", 1, -4720, 846, -1951),
        q(475, 525, "Shanda", "SkyExp1Quest", 2, -7861, 5545, -381),
        q(525, 550, "Royal Squad", "SkyExp2Quest", 1, -7903, 5636, -1412),
        q(550, 625, "Royal Soldier", "SkyExp2Quest", 2, -7903, 5636, -1412),
        q(625, 650, "Galley Pirate", "FountainQuest", 1, 5258, 39, 4052),
        q(650, -1, "Galley Captain", "FountainQuest", 2, 5258, 39, 4052),
    },
    [2] = {
        q(700, 725, "Raider", "Area1Quest", 1, -427, 73, 1835),
        q(725, 775, "Mercenary", "Area1Quest", 2, -427, 73, 1835),
        q(775, 800, "Swan Pirate", "Area2Quest", 1, 635, 73, 919),
        q(800, 875, "Factory Staff", "Area2Quest", 2, 635, 73, 919),
        q(875, 900, "Marine Lieutenant", "MarineQuest3", 1, -2441, 73, -3219),
        q(900, 950, "Marine Captain", "MarineQuest3", 2, -2441, 73, -3219),
        q(950, 975, "Zombie", "ZombieQuest", 1, -5495, 48, -794),
        q(975, 1000, "Vampire", "ZombieQuest", 2, -5495, 48, -794),
        q(1000, 1050, "Snow Trooper", "SnowMountainQuest", 1, 607, 401, -5371),
        q(1050, 1100, "Winter Warrior", "SnowMountainQuest", 2, 607, 401, -5371),
        q(1100, 1125, "Lab Subordinate", "IceSideQuest", 1, -6061, 16, -4904),
        q(1125, 1175, "Horned Warrior", "IceSideQuest", 2, -6061, 16, -4904),
        q(1175, 1200, "Magma Ninja", "FireSideQuest", 1, -5430, 16, -5298),
        q(1200, 1250, "Lava Pirate", "FireSideQuest", 2, -5430, 16, -5298),
        q(1250, 1275, "Ship Deckhand", "ShipQuest1", 1, 1033, 125, 32909),
        q(1275, 1300, "Ship Engineer", "ShipQuest1", 2, 1033, 125, 32909),
        q(1300, 1325, "Ship Steward", "ShipQuest2", 1, 973, 125, 33245),
        q(1325, 1350, "Ship Officer", "ShipQuest2", 2, 973, 125, 33245),
        q(1350, 1375, "Arctic Warrior", "FrostQuest", 1, 5668, 28, -6484),
        q(1375, 1425, "Snow Lurker", "FrostQuest", 2, 5668, 28, -6484),
        q(1425, 1450, "Sea Soldier", "ForgottenQuest", 1, -3056, 240, -10145),
        q(1450, -1, "Water Fighter", "ForgottenQuest", 2, -3056, 240, -10145),
    },
    [3] = {
        q(1500, 1525, "Pirate Millionaire", "PiratePortQuest", 1, -291, 44, 5580),
        q(1525, 1575, "Pistol Billionaire", "PiratePortQuest", 2, -291, 44, 5580),
        q(1575, 1600, "Dragon Crew Warrior", "AmazonQuest", 1, 5834, 51, -1103),
        q(1600, 1625, "Dragon Crew Archer", "AmazonQuest", 2, 5834, 51, -1103),
        q(1625, 1650, "Female Islander", "AmazonQuest2", 1, 5448, 602, 748),
        q(1650, 1700, "Giant Islander", "AmazonQuest2", 2, 5448, 602, 748),
        q(1700, 1725, "Marine Commodore", "MarineTreeIsland", 1, 2180, 29, -6738),
        q(1725, 1775, "Marine Rear Admiral", "MarineTreeIsland", 2, 2180, 29, -6738),
        q(1775, 1800, "Fishman Raider", "DeepForestIsland3", 1, -10581, 332, -8758),
        q(1800, 1825, "Fishman Captain", "DeepForestIsland3", 2, -10581, 332, -8758),
        q(1825, 1850, "Forest Pirate", "DeepForestIsland", 1, -13233, 332, -7626),
        q(1850, 1900, "Mythological Pirate", "DeepForestIsland", 2, -13233, 332, -7626),
        q(1900, 1925, "Jungle Pirate", "DeepForestIsland2", 1, -12682, 391, -9901),
        q(1925, 1975, "Musketeer Pirate", "DeepForestIsland2", 2, -12682, 391, -9901),
        q(1975, 2000, "Reborn Skeleton", "HauntedQuest1", 1, -9481, 142, 5565),
        q(2000, 2025, "Living Zombie", "HauntedQuest1", 2, -9481, 142, 5565),
        q(2025, 2050, "Demonic Soul", "HauntedQuest2", 1, -9515, 172, 6078),
        q(2050, 2075, "Posessed Mummy", "HauntedQuest2", 2, -9515, 172, 6078),
        q(2075, 2100, "Peanut Scout", "NutsIslandQuest", 1, -2104, 38, -10194),
        q(2100, 2125, "Peanut President", "NutsIslandQuest", 2, -2104, 38, -10194),
        q(2125, 2150, "Ice Cream Chef", "IceCreamIslandQuest", 1, -818, 66, -10964),
        q(2150, 2200, "Ice Cream Commander", "IceCreamIslandQuest", 2, -818, 66, -10964),
        q(2200, 2225, "Cookie Crafter", "CakeQuest1", 1, -2023, 38, -12028),
        q(2225, 2250, "Cake Guard", "CakeQuest1", 2, -2023, 38, -12028),
        q(2250, 2275, "Baking Staff", "CakeQuest2", 1, -1931, 38, -12840),
        q(2275, 2300, "Head Baker", "CakeQuest2", 2, -1931, 38, -12840),
        q(2300, 2325, "Cocoa Warrior", "ChocQuest1", 1, 235, 25, -12199),
        q(2325, 2350, "Chocolate Bar Battler", "ChocQuest1", 2, 235, 25, -12199),
        q(2350, 2375, "Sweet Thief", "ChocQuest2", 1, 150, 25, -12777),
        q(2375, 2400, "Candy Rebel", "ChocQuest2", 2, 150, 25, -12777),
        q(2400, 2425, "Candy Pirate", "CandyQuest1", 1, -1148, 14, -14446),
        q(2425, 2450, "Snow Demon", "CandyQuest1", 2, -1148, 14, -14446),
        q(2450, 2475, "Isle Outlaw", "TikiQuest1", 1, -16547, 56, -172),
        q(2475, 2500, "Island Boy", "TikiQuest1", 2, -16547, 56, -172),
        q(2500, 2525, "Sun-kissed Warrior", "TikiQuest2", 1, -16540, 56, 1051),
        q(2525, -1, "Isle Champion", "TikiQuest2", 2, -16540, 56, 1051),
    },
}

local function questFor(sea, lv)
    if sea == 1 and lv < 10 then
        if string.find(tostring(LP.Team), "Pirate", 1, true) then
            return {min = 0, max = 10, mob = "Bandit", quest = "BanditQuest1", num = 1, giver = Vector3.new(1059, 17, 1546)}
        end
        return {min = 0, max = 10, mob = "Trainee", quest = "MarineQuest", num = 1, giver = Vector3.new(-2708, 25, 2103)}
    end
    local list = QUESTS[sea]
    if not list then return nil end
    for _, e in ipairs(list) do
        if lv >= e.min and (e.max < 0 or lv < e.max) then return e end
    end
    return list[#list]
end

-- ═══════════════ BOSS TABLOSU ═══════════════
local function b(name, sea, bx, by, bz, quest, qnum, gx, gy, gz, qtext)
    return {name = name, sea = sea, spawn = Vector3.new(bx, by, bz), quest = quest, qnum = qnum or 1,
            giver = (gx and Vector3.new(gx, gy, gz) or nil), qtext = qtext or name}
end

local BOSSES = {
    -- 1. Deniz (15)
    b("The Gorilla King", 1, -1128, 6, -451, "JungleQuest", 3, -1598, 37, 153, "Gorilla King"),
    b("Bobby", 1, -1131, 14, 4080, "BuggyQuest1", 3, -1140, 4, 3829),
    b("Yeti", 1, 1185, 106, -1518, "SnowQuest", 3, 1385, 87, -1298),
    b("Vice Admiral", 1, -4807, 21, 4360, "MarineQuest2", 2, -5035, 29, 4326),
    b("Warden", 1, 5230, 4, 749, "ImpelQuest", 1, 5191, 4, 692),
    b("Chief Warden", 1, 5230, 4, 749, "ImpelQuest", 2, 5191, 4, 692),
    b("Swan", 1, 5230, 4, 749, "ImpelQuest", 3, 5191, 4, 692),
    b("Magma Admiral", 1, -5694, 18, 8735, "MagmaQuest", 3, -5319, 12, 8515),
    b("Fishman Lord", 1, 61350, 31, 1095, "FishmanQuest", 3, 61122, 18, 1567),
    b("Wysper", 1, -7927, 5551, -637, "SkyExp1Quest", 3, -7861, 5545, -381),
    b("Thunder God", 1, -7751, 5607, -2315, "SkyExp2Quest", 3, -7903, 5636, -1412),
    b("Cyborg", 1, 6138, 10, 3939, "FountainQuest", 3, 5258, 39, 4052),
    b("Saber Expert", 1, -1461, 30, -51),
    b("The Saw", 1, -690, 15, 1583),
    b("Greybeard", 1, -4807, 21, 4360),
    -- 2. Deniz (9)
    b("Diamond", 2, -1569, 199, -31, "Area1Quest", 3, -427, 73, 1835),
    b("Jeremy", 2, 2316, 449, 787, "Area2Quest", 3, 635, 73, 919),
    b("Fajita", 2, -2086, 73, -4208, "MarineQuest3", 3, -2441, 73, -3219),
    b("Smoke Admiral", 2, -5078, 24, -5352, "IceSideQuest", 3, -6061, 16, -4904),
    b("Awakened Ice Admiral", 2, 6473, 297, -6944, "FrostQuest", 3, 5668, 28, -6484),
    b("Tide Keeper", 2, -3711, 77, -11469, "ForgottenQuest", 3, -3056, 240, -10145),
    b("Don Swan", 2, 2289, 15, 808),
    b("Cursed Captain", 2, 912, 186, 33591),
    b("Darkbeard", 2, 3695, 13, -3599),
    -- 3. Deniz (10)
    b("Stone", 3, -1049, 40, 6791, "PiratePortQuest", 3, -291, 44, 5580),
    b("Beautiful Pirate", 3, 5241, 23, 129, "DeepForestIsland2", 3, -12682, 391, -9901, "Musketeer Pirate"),
    b("Island Empress", 3, 5730, 602, 199, "AmazonQuest2", 3, 5448, 602, 748),
    b("Kilo Admiral", 3, 2889, 424, -7233, "MarineTreeIsland", 3, 2180, 29, -6738),
    b("Captain Elephant", 3, -13393, 319, -8423, "DeepForestIsland", 3, -13233, 332, -7626),
    b("Cake Queen", 3, -710, 382, -11150, "IceCreamIslandQuest", 3, -818, 66, -10964),
    b("Cake Prince", 3, -2103, 70, -12165),
    b("Dough King", 3, -2103, 70, -12165),
    b("rip_indra True Form", 3, -5333, 424, -2673),
    b("Longma", 3, -10218, 333, -9444),
}

local function bossesFor(sea)
    local out = {}
    for _, e in ipairs(BOSSES) do
        if e.sea == sea then out[#out + 1] = e end
    end
    return out
end

-- ═══════════════ ADA TABLOSU ═══════════════
local function isl(name, x, y, z) return {name = name, pos = Vector3.new(x, y, z)} end
local ISLANDS = {
    [1] = {
        isl("Windmill Village", 889, 17, 1434), isl("Marine Starter", -2728, 25, 2056),
        isl("Middle Town", -688, 15, 1585), isl("Jungle", -1614, 37, 146),
        isl("Pirate Village", -1173, 45, 3837), isl("Desert", 897, 25, 4389),
        isl("Snow Island", 1298, 87, -1344), isl("Marine Fortress", -4810, 21, 4359),
        isl("Skylands", -4844, 718, -2621), isl("Prison", 4870, 6, 736),
        isl("Colosseum", -1535, 7, -3014), isl("Magma Village", -5290, 9, 8349),
        isl("Underwater City", 61164, 5, 1820), isl("Upper Skylands", -7861, 5545, -381),
        isl("Fountain City", 5258, 39, 4052),
    },
    [2] = {
        isl("Kingdom of Rose (Cafe)", -382, 73, 290), isl("First Spot", -11, 29, 2771),
        isl("Dark Area", 3494, 13, -3259), isl("Flamingo Mansion", -317, 331, 597),
        isl("Flamingo Room", 2285, 15, 905), isl("Green Zone", -2258, 73, -2696),
        isl("Graveyard", -5495, 48, -794), isl("Snow Mountain", 752, 408, -5277),
        isl("Hot and Cold (Punk Hazard)", -5897, 18, -5096), isl("Cursed Ship", 919, 125, 32869),
        isl("Ice Castle", 5505, 40, -6178), isl("Forgotten Island", -3050, 240, -10178),
        isl("Usopp Island", 4816, 8, 2863),
    },
    [3] = {
        isl("Port Town", -334, 7, 5300), isl("Hydra Island", 5756, 610, -282),
        isl("Great Tree", 2681, 1682, -7190), isl("Floating Turtle", -12528, 332, -8658),
        isl("Mansion", -12471, 374, -7551), isl("Castle on the Sea", -5073, 315, -3153),
        isl("Haunted Castle", -9517, 142, 5528), isl("Peanut Island", -2062, 50, -10232),
        isl("Ice Cream Island", -902, 79, -10988), isl("Cake Island", -1897, 14, -11576),
        isl("Chocolate Island", -2023, 60, -12028), isl("Candy Cane Island", -1038, 10, -14076),
        isl("Tiki Outpost", -16224, 9, 439),
    },
}
local function islandsFor(sea) return ISLANDS[sea] or {} end
-- ═══════════════ BİLDİRİM / DURUM KÖPRÜSÜ (UI sonra bağlar) ═══════════════
local H = {notify = function() end}

-- ═══════════════ HEDEF BULMA ═══════════════
local function getTargetPart(obj)
    if not obj then return nil end
    return obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or (obj:IsA("BasePart") and obj or nil)
end

local function isAliveEnemy(v)
    local hum = v:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health > 0 end
    return true
end

local function findEnemy(name)
    if not name then return nil end
    local hrp = getHRP()
    local best, bestD, bestLoose, bestLooseD = nil, math.huge, nil, math.huge
    local roots = {}
    if EnemiesFolder then roots[#roots + 1] = EnemiesFolder end
    roots[#roots + 1] = ReplicatedStorage
    local lower = string.lower(name)
    for _, root in ipairs(roots) do
        for _, v in ipairs(root:GetChildren()) do
            if v ~= LP.Character and (v:IsA("Model") or v:IsA("BasePart")) and isAliveEnemy(v) then
                local part = getTargetPart(v)
                if part then
                    local vn = string.lower(v.Name)
                    local d = hrp and (part.Position - hrp.Position).Magnitude or 0
                    if v.Name == name then
                        if d < bestD then bestD = d; best = v end
                    elseif string.find(vn, lower, 1, true) then
                        if d < bestLooseD then bestLooseD = d; bestLoose = v end
                    end
                end
            end
        end
    end
    return best or bestLoose
end

local function nearestEnemyInRange(range)
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestD = nil, range or 80
    local roots = {}
    if EnemiesFolder then roots[#roots + 1] = EnemiesFolder end
    roots[#roots + 1] = ReplicatedStorage
    for _, root in ipairs(roots) do
        for _, v in ipairs(root:GetChildren()) do
            if v:IsA("Model") and isAliveEnemy(v)
                and (v:FindFirstChildOfClass("Humanoid") or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Health")) then
                local part = getTargetPart(v)
                if part then
                    local d = (part.Position - hrp.Position).Magnitude
                    if d <= bestD then bestD = d; best = v end
                end
            end
        end
    end
    return best
end

local function questMatches(text)
    local visible, title = getQuestState()
    if not visible then return false end
    local t = string.lower(title)
    local n = string.lower(text or ""):gsub("^the%s+", "")
    if string.find(t, n, 1, true) then return true end
    local key = n:match("^[%w_]+")
    return key ~= nil and string.find(t, key, 1, true) ~= nil
end

-- ═══════════════ SAVAŞ ═══════════════
local lastHaki, lastClick = 0, 0

local function equipFarmTool()
    local char, _, hum = getChar()
    if not (char and hum) then return nil end
    local want = S.FarmTool
    local function matches(t)
        if not t or not t:IsA("Tool") then return false end
        local ok, tip = pcall(function() return t.ToolTip end)
        return ok and tip == want
    end
    local current = char:FindFirstChildOfClass("Tool")
    if matches(current) then return current end
    local found
    for _, t in ipairs(LP.Backpack:GetChildren()) do
        if matches(t) then found = t; break end
    end
    if not found then
        for _, t in ipairs(char:GetChildren()) do
            if matches(t) then found = t; break end
        end
    end
    if found and found.Parent ~= char then
        pcall(function() hum:EquipTool(found) end)
    end
    return found or current
end

local function attackTarget(obj)
    local char, hrp, hum = getChar()
    if not (char and hrp and hum and hum.Health > 0) then return end
    local target = getTargetPart(obj)
    if not target then return end
    local off = math.max(4, S.FarmOffset or 8)
    hrp.CFrame = target.CFrame * CFrame.new(0, 4, off)
    hrp.AssemblyLinearVelocity = Vector3.zero
    if S.AutoHaki and not char:FindFirstChild("HasBuso") and tick() - lastHaki > 3 then
        lastHaki = tick()
        fireRemote("Buso")
    end
    if tick() - lastClick >= math.max(0.03, S.ClickDelay or 0.1) then
        lastClick = tick()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(math.huge, math.huge))
        end)
        local tool = equipFarmTool()
        if tool then pcall(function() tool:Activate() end) end
    end
end

local function fastAttackCore()
    while S.FastAttack do
        task.wait(0.05)
        pcall(function()
            local cf = debug.getupvalues(require(LP.PlayerScripts.CombatFramework))[2]
            local ac = cf and cf.activeController
            if ac then
                ac.increment = 3
                ac.timeToNextAttack = 0
                ac.timeToNextBlock = 0
                ac.focusStart = 0
                ac.attacking = false
                ac.blocking = false
                ac.currentAttackTrack = 0
                if ac.hitboxMagnitude and ac.hitboxMagnitude ~= 60 then ac.hitboxMagnitude = 60 end
            end
        end)
        if sethiddenproperty then pcall(function() sethiddenproperty(LP, "SimulationRadius", math.huge) end) end
    end
end

-- ═══════════════ LOOP BAŞLATICI ═══════════════
local running = {}
local function ensureLoop(key, fn)
    if running[key] then return end
    running[key] = true
    task.spawn(function()
        local ok, err = pcall(fn)
        running[key] = false
        if not ok and err then warn("[Ichigo] " .. key .. ": " .. tostring(err)) end
    end)
end

-- ═══════════════ AUTO FARM LEVEL ═══════════════
local function autoFarmCore()
    local status = "Hazırlanıyor..."
    local lastUi = 0
    while S.AutoFarm do
        local lv = getLevel()
        local qq = questFor(SEA, lv)
        if not qq then
            status = "Bu deniz için görev tablosu yok (Sea=" .. tostring(SEA) .. ")"
            task.wait(1)
        else
            local _, hrp = getChar()
            if not hrp then
                status = "Karakter bekleniyor..."
                task.wait(0.5)
            elseif not questMatches(qq.mob) then
                local d = (hrp.Position - qq.giver).Magnitude
                if d > 15 then
                    status = "Görev alınıyor: " .. qq.quest .. " [" .. qq.mob .. "]"
                    hrp.CFrame = CFrame.new(qq.giver + Vector3.new(0, 3, 0))
                    task.wait(0.15)
                else
                    status = "Görev alındı: " .. qq.mob .. " (Sv." .. lv .. ")"
                    fireRemote("StartQuest", qq.quest, qq.num)
                    task.wait(0.7)
                end
            else
                local mob = findEnemy(qq.mob)
                if mob then
                    status = "Avlanıyor: " .. qq.mob .. " (Sv." .. lv .. ")"
                    attackTarget(mob)
                    task.wait(0.06)
                else
                    status = "Mob bekleniyor: " .. qq.mob .. " — görev noktasına gidiliyor"
                    hrp.CFrame = CFrame.new(qq.giver + Vector3.new(0, 5, 0))
                    task.wait(0.5)
                end
            end
        end
        if tick() - lastUi > 0.6 then
            lastUi = tick()
            S.Status = status
        end
    end
end

-- ═══════════════ AUTO BOSS FARM ═══════════════
local function autoBossCore()
    local warned = {}
    while S.AutoBoss do
        local pool = bossesFor(SEA)
        local boss = pool[1]
        if S.BossPick then
            for _, e in ipairs(pool) do
                if e.name == S.BossPick then boss = e; break end
            end
        end
        local _, hrp = getChar()
        if not boss then
            S.Status = "Bu denizde boss yok"
            task.wait(0.8)
        elseif not hrp then
            task.wait(0.5)
        elseif boss.quest and not questMatches(boss.qtext) then
            local giver = boss.giver or boss.spawn
            if (hrp.Position - giver).Magnitude > 15 then
                S.Status = "Boss görevi alınıyor: " .. boss.name
                hrp.CFrame = CFrame.new(giver + Vector3.new(0, 3, 0))
                task.wait(0.15)
            else
                fireRemote("StartQuest", boss.quest, boss.qnum)
                task.wait(0.7)
            end
        else
            local enemy = findEnemy(boss.name)
            if enemy then
                S.Status = "Boss avlanıyor: " .. boss.name
                attackTarget(enemy)
                task.wait(0.06)
            else
                S.Status = "Boss bekleniyor: " .. boss.name .. " — spawn noktasındayız"
                hrp.CFrame = CFrame.new(boss.spawn + Vector3.new(0, 4, 0))
                if not warned[boss.name] then
                    warned[boss.name] = true
                    if not boss.quest then
                        H.notify("Boss yok: " .. boss.name, "Raid/summon gerekiyor olabilir (ör. Cake Prince, Greybeard). Spawn noktasında bekleniyor.", 5)
                    end
                end
                task.wait(0.6)
            end
        end
    end
end

-- ═══════════════ AUTO CHEST FARM ═══════════════
local function findChest()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestD = nil, math.huge
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("BasePart") and (v.Name == "Chest1" or v.Name == "Chest2" or v.Name == "Chest3") and v.Transparency < 1 then
            local d = (v.Position - hrp.Position).Magnitude
            if d < bestD then bestD = d; best = v end
        end
    end
    return best
end

local function autoChestCore()
    while S.AutoChest do
        if hasTool("God's Chalice") or hasTool("Fist of Darkness") then
            forceToggle("AutoChest", false)
            H.notify("Nadir drop düştü!", "God's Chalice / Fist of Darkness envanterde — Auto Chest güvenlik için durduruldu.", 6)
            break
        end
        local chest = findChest()
        local _, hrp = getChar()
        if chest and hrp then
            hrp.CFrame = chest.CFrame + Vector3.new(0, 2.5, 0)
            S.Status = "Sandık toplanıyor: " .. chest.Name
            task.wait(0.18)
        else
            S.Status = "Sandık bekleniyor..."
            task.wait(0.45)
        end
    end
end

-- ═══════════════ AUTO FRUIT COLLECT ═══════════════
local function findFruitPart()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestD, part = nil, math.huge, nil
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") then
            local d = (v.Handle.Position - hrp.Position).Magnitude
            if d < bestD then bestD = d; best = v; part = v.Handle end
        elseif (v:IsA("BasePart") or v:IsA("Model")) and string.find(string.lower(v.Name), "fruit", 1, true) then
            local p = getTargetPart(v)
            if p then
                local d = (p.Position - hrp.Position).Magnitude
                if d < bestD then bestD = d; best = v; part = p end
            end
        end
    end
    return part, best
end

local function autoFruitCore()
    while S.AutoFruit do
        local part = findFruitPart()
        local _, hrp = getChar()
        if part and hrp then
            hrp.CFrame = part.CFrame + Vector3.new(0, 3, 0)
            S.Status = "Meyve toplanıyor..."
            task.wait(0.2)
        else
            S.Status = "Yerde meyve bekleniyor..."
            task.wait(0.5)
        end
    end
end
-- ═══════════════ ESP ═══════════════
local espTargets = {
    ESPPlayers = {color = Color3.fromRGB(80, 200, 255), get = function()
        local t = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then t[#t + 1] = plr.Character end
        end
        return t
    end},
    ESPNpc = {color = Color3.fromRGB(255, 70, 90), get = function()
        local t = {}
        if EnemiesFolder then
            for _, v in ipairs(EnemiesFolder:GetChildren()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and isAliveEnemy(v) then t[#t + 1] = v end
            end
        end
        return t
    end},
    ESPChest = {color = Color3.fromRGB(190, 120, 255), get = function()
        local t = {}
        for _, v in ipairs(workspace:GetChildren()) do
            if v:IsA("BasePart") and (v.Name == "Chest1" or v.Name == "Chest2" or v.Name == "Chest3") and v.Transparency < 1 then t[#t + 1] = v end
        end
        return t
    end},
    ESPFruit = {color = Color3.fromRGB(90, 240, 140), get = function()
        local t = {}
        for _, v in ipairs(workspace:GetChildren()) do
            if v:IsA("Tool") and v:FindFirstChild("Handle") then t[#t + 1] = v.Handle
            elseif (v:IsA("BasePart") or v:IsA("Model")) and string.find(string.lower(v.Name), "fruit", 1, true) then
                local p = getTargetPart(v); if p then t[#t + 1] = p end
            end
        end
        return t
    end},
}

local function startESPLoop(flag)
    local cfg = espTargets[flag]
    if not cfg then return end
    ensureLoop("ESP_" .. flag, function()
        local map = {}
        while S[flag] do
            local ok, list = pcall(cfg.get)
            local seen = {}
            if ok and list then
                for _, obj in ipairs(list) do
                    if obj and obj.Parent then
                        seen[obj] = true
                        if not map[obj] then
                            local hl = Instance.new("Highlight")
                            hl.Name = "IchigoESP_" .. flag
                            hl.Adornee = obj
                            hl.FillColor = cfg.color
                            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                            hl.FillTransparency = 0.55
                            hl.OutlineTransparency = 0
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Parent = obj
                            map[obj] = hl
                        end
                    end
                end
            end
            for obj, hl in pairs(map) do
                if not seen[obj] or not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    map[obj] = nil
                end
            end
            task.wait(0.45)
        end
        for _, hl in pairs(map) do pcall(function() hl:Destroy() end) end
    end)
end

-- ═══════════════ LIGHTING / FPS ═══════════════
local lightingSaved = nil
local function refreshLighting()
    if not lightingSaved then
        lightingSaved = {
            Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
            Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
            FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd,
        }
    end
    local sv = lightingSaved
    Lighting.Brightness = sv.Brightness
    Lighting.ClockTime = sv.ClockTime
    Lighting.Ambient = sv.Ambient
    Lighting.OutdoorAmbient = sv.OutdoorAmbient
    Lighting.FogStart = sv.FogStart
    Lighting.FogEnd = sv.FogEnd
    if S.FullBright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(140, 140, 140)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
    end
    if S.NoFog then
        Lighting.FogStart = 0
        Lighting.FogEnd = 1e6
    end
    if not S.FullBright and not S.NoFog then lightingSaved = nil end
end

local function applyFpsBoost(on)
    pcall(function()
        settings().Rendering.QualityLevel = on and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
    end)
    pcall(function()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                v.Enabled = not on
            end
        end
    end)
end

-- ═══════════════ HAREKET ═══════════════
local SEA_X = {["1"] = -22000, ["2"] = -26000, ["3"] = -30000, ["4"] = -34000, ["5"] = -38000, ["6"] = -42700}

local function instPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local pp = inst.PrimaryPart or inst:FindFirstChild("HumanoidRootPart")
        if pp then return pp.Position end
        local ok, p = pcall(function() return inst:GetPivot().Position end)
        if ok then return p end
    end
    local d = inst:FindFirstChildWhichIsA("BasePart", true)
    if d then return d.Position end
    return nil
end

local function shallowFind(needles)
    local roots = {workspace, workspace:FindFirstChild("Map"), workspace:FindFirstChild("_WorldOrigin")}
    local function match(name)
        local n = string.lower(name)
        for _, needle in ipairs(needles) do
            if string.find(n, needle, 1, true) then return true end
        end
        return false
    end
    for _, root in ipairs(roots) do
        if root then
            for _, v in ipairs(root:GetChildren()) do
                if v.Name ~= "IchigoClientV18" and match(v.Name) then return v end
                if v:IsA("Model") or v:IsA("Folder") or v:IsA("Workspace") then
                    for _, c in ipairs(v:GetChildren()) do
                        if match(c.Name) then return c end
                    end
                end
            end
        end
    end
    return nil
end

-- ═══════════════ DENİZ EVENTLERİ / BOT / BOAT FLY ═══════════════
local lastBuyBoat = 0
local seaWp = {i = 1, target = nil, boat = nil, dir = Vector3.zero}
local dealerCache, dealerCheck = nil, 0
local preppedBoats = {}

local function getBoat()
    local boats = workspace:FindFirstChild("Boats")
    if not boats then return nil end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    for _, b in ipairs(boats:GetChildren()) do
        if b:IsA("Model") and b:FindFirstChild("VehicleSeat") then
            local healthy = true
            local hp = b:FindFirstChild("Humanoid")
            if hp and hp:IsA("ValueBase") then
                local n = tonumber(hp.Value)
                if n and n <= 0 then healthy = false end
            end
            if healthy then
                local owner = b:FindFirstChild("Owner")
                local val = owner and owner.Value
                local mine = (val == LP) or (val ~= nil and tostring(val) == LP.Name)
                if not mine and string.find(b.Name, LP.Name, 1, true) then mine = true end
                if not mine and hum and hum.SeatPart == b:FindFirstChild("VehicleSeat") then mine = true end
                if mine then return b end
            end
        end
    end
    return nil
end

local function isBoatModeActive()
    return S.BoatFly or S.AutoSea or S.AutoMirage or S.AutoPrehistoric or S.AutoLeviathan
end

local function prepBoat(boat)
    local pp = boat.PrimaryPart or boat:FindFirstChild("VehicleSeat")
    if not pp then return nil end
    local info = preppedBoats[boat]
    if not info then
        info = {collide = {}, bv = nil}
        for _, part in ipairs(boat:GetDescendants()) do
            if part:IsA("BasePart") then
                info.collide[part] = part.CanCollide
                part.CanCollide = false
            end
        end
        local ok, bv = pcall(function()
            local v = Instance.new("BodyVelocity")
            v.Name = "IchigoBoatVel"
            v.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            v.Velocity = Vector3.zero
            v.Parent = pp
            return v
        end)
        info.bv = ok and bv or nil
        preppedBoats[boat] = info
    end
    if info.bv then
        if info.bv.Parent ~= pp then pcall(function() info.bv.Parent = pp end) end
        info.bv.Velocity = Vector3.zero
    end
    return pp
end

local function restoreAllBoats()
    for boat, info in pairs(preppedBoats) do
        if info.bv then pcall(function() info.bv:Destroy() end) end
        for part, canCol in pairs(info.collide) do
            pcall(function() if part.Parent then part.CanCollide = canCol end end)
        end
    end
    preppedBoats = {}
    seaWp.target = nil
    seaWp.dir = Vector3.zero
    seaWp.boat = nil
    seaWp.i = 1
end

local function findBoatDealer()
    if dealerCache and dealerCache.Parent then return dealerCache end
    if tick() - dealerCheck < 6 then return nil end
    dealerCheck = tick()
    local ok, desc = pcall(function() return workspace:GetDescendants() end)
    if not ok then return nil end
    for _, v in ipairs(desc) do
        if v:IsA("Model") or v:IsA("BasePart") then
            local n = string.lower(v.Name)
            if string.find(n, "boat dealer", 1, true) or string.find(n, "boatdealer", 1, true) then
                local p = getTargetPart(v) or v:FindFirstChildWhichIsA("BasePart", true)
                if p then dealerCache = p; return p end
            end
        end
    end
    return nil
end

local function findSeaTarget()
    local hrp = getHRP()
    local boat = getBoat()
    local pp = boat and (boat.PrimaryPart or boat:FindFirstChild("VehicleSeat"))
    local ref = pp and pp.Position or (hrp and hrp.Position)
    if not ref then return nil end
    local names = {Terrorshark = true, Piranha = true, Shark = true, ["Fish Crew Member"] = true,
                   PirateGrandBrigade = true, PirateBrigade = true, FishBoat = true}
    local best, bestD = nil, 3500
    local roots = {}
    if EnemiesFolder then roots[#roots + 1] = EnemiesFolder end
    roots[#roots + 1] = ReplicatedStorage
    for _, root in ipairs(roots) do
        for _, v in ipairs(root:GetChildren()) do
            if (v:IsA("Model") or v:IsA("BasePart")) and names[v.Name] then
                local part = getTargetPart(v)
                local hp = v:FindFirstChild("Health")
                local dead = (hp and hp:IsA("ValueBase") and tonumber(hp.Value) and hp.Value <= 0) or (v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health <= 0)
                if part and not dead then
                    local d = (part.Position - ref).Magnitude
                    if d < bestD then bestD = d; best = v end
                end
            end
        end
    end
    return best
end

local function sailStep()
    local boat = getBoat()
    local h = S.BoatHeight or 60
    local sp = S.BoatSpeed or 350
    if not boat then
        seaWp.dir = Vector3.zero
        local dealer = findBoatDealer()
        local fallback = (SEA == 3) and Vector3.new(-6123, 16, -2247) or nil
        local pos = (dealer and dealer.Position) or fallback
        local _, hrp = getChar()
        if not (hrp and pos) then
            if tick() - lastBuyBoat > 6 then
                lastBuyBoat = tick()
                H.notify("Tekne bulunamadı", "Boat Dealer bulunamadı. Limana git, tekneyi elle al; tekne bulununca otomatik binip uçuracağım.", 4)
            end
            return
        end
        S.Status = "Tekne alınıyor..."
        if (hrp.Position - pos).Magnitude > 14 then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
            return
        end
        if tick() - lastBuyBoat > 2.5 then
            lastBuyBoat = tick()
            fireRemote("BuyBoat", "Guardian")
        end
        return
    end
    if seaWp.boat ~= boat then seaWp.boat = boat; seaWp.target = nil; seaWp.i = 1; seaWp.dir = Vector3.zero end
    local seat = boat:FindFirstChild("VehicleSeat")
    local char, hrp, hum = getChar()
    if seat and hum and hrp and hum.SeatPart ~= seat then
        hrp.CFrame = seat.CFrame
        hum.Sit = true
        seaWp.dir = Vector3.zero
        S.Status = "Tekneye biniliyor..."
        return
    end
    local autoMode = S.AutoSea or S.AutoMirage or S.AutoPrehistoric or S.AutoLeviathan
    if autoMode then
        local danger = S.DangerLevel
        if S.AutoPrehistoric or S.AutoLeviathan then danger = "6" end
        local x = SEA_X[tostring(danger)] or -42700
        local targetY = 21 + h
        local wps = {
            Vector3.new(x, targetY, 500),
            Vector3.new(x - 3000, targetY, 500),
            Vector3.new(x - 3000, targetY, 2000),
            Vector3.new(x, targetY, -1000),
        }
        local pp = boat.PrimaryPart or seat
        local pos = pp and pp.Position or Vector3.zero
        local function reached(wp)
            local dx, dz = pos.X - wp.X, pos.Z - wp.Z
            return math.sqrt(dx * dx + dz * dz) < 220
        end
        if not seaWp.target or reached(seaWp.target) then
            seaWp.i = (seaWp.i % #wps) + 1
            seaWp.target = wps[seaWp.i]
        end
        local wp = seaWp.target
        local flat = Vector3.new(wp.X - pos.X, 0, wp.Z - pos.Z)
        if flat.Magnitude > 1 then seaWp.dir = flat.Unit else seaWp.dir = Vector3.zero end
        S.Status = "Deniz seyri: Danger " .. tostring(danger) .. " • Hız " .. tostring(math.floor(sp)) .. " • Yükseklik " .. tostring(math.floor(h))
    else
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if cam then
            local cf = cam.CFrame
            local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
            if look.Magnitude > 0.0001 then look = look.Unit end
            if right.Magnitude > 0.0001 then right = right.Unit end
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += look end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= look end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += right end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= right end
        end
        if dir.Magnitude > 0 then dir = dir.Unit end
        seaWp.dir = dir
        S.Status = "Boat Fly: " .. (dir.Magnitude > 0 and "uçuyor" or "havada bekliyor (W/A/S/D)") .. " • Hız " .. tostring(math.floor(sp)) .. " • Yükseklik " .. tostring(math.floor(h))
    end
end

local function startBoatDriver()
    task.spawn(function()
        while true do
            local dt = RunService.Heartbeat:Wait()
            if not isBoatModeActive() then
                if next(preppedBoats) ~= nil then restoreAllBoats() end
            else
                local boat = getBoat()
                if boat then
                    local pp = prepBoat(boat)
                    if pp then
                        local seat = boat:FindFirstChild("VehicleSeat")
                        local _, _, hum = getChar()
                        local seated = seat ~= nil and hum ~= nil and hum.SeatPart == seat
                        local targetY = 21 + (S.BoatHeight or 60)
                        local pos = pp.Position
                        local dir = seaWp.dir or Vector3.zero
                        if not seated then dir = Vector3.zero end
                        local speed = S.BoatSpeed or 350
                        local newX = pos.X + dir.X * speed * dt
                        local newZ = pos.Z + dir.Z * speed * dt
                        local newY
                        if pos.Y < targetY - 120 then
                            newY = targetY
                        else
                            local diff = targetY - pos.Y
                            newY = pos.Y + diff * math.clamp(dt * 8, 0, 1)
                            if math.abs(targetY - newY) < 0.25 then newY = targetY end
                        end
                        local okSet = pcall(function()
                            local rot = pp.CFrame - pos
                            pp.CFrame = CFrame.new(newX, newY, newZ) * rot
                            pp.AssemblyLinearVelocity = Vector3.zero
                        end)
                        if not okSet then
                            pcall(function()
                                local rot = pp.CFrame - pos
                                pp.CFrame = CFrame.new(newX, newY, newZ) * rot
                            end)
                        end
                    end
                end
            end
        end
    end)
end

local function seaEventsCore()
    local lastPrompt = 0
    local frozenNotified = false
    while S.AutoSea or S.AutoMirage or S.AutoPrehistoric or S.AutoLeviathan or S.BoatFly do
        local char, hrp, hum = getChar()
        if not hrp then
            task.wait(0.4)
        else
            if hum and hum.Sit and not getBoat() then pcall(function() hum.Sit = false end) end
            local handled = false

            if S.AutoMirage then
                if SEA ~= 3 then
                    forceToggle("AutoMirage", false)
                    H.notify("Mirage Island", "Sadece 3. Deniz'de bulunur.", 4)
                else
                    local obj = shallowFind({"mirage"})
                    local pos = instPos(obj)
                    if pos then
                        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 35, 0))
                        forceToggle("AutoMirage", false)
                        H.notify("Mirage Island bulundu!", "Mirage Island'a ışınlandın. 15 dakika içinde işini bitir, çok uzaklaşma.", 7)
                        handled = true
                    end
                end
            end

            if not handled and S.AutoPrehistoric then
                if SEA ~= 3 then
                    forceToggle("AutoPrehistoric", false)
                    H.notify("Prehistoric Island", "Sadece 3. Deniz'de bulunur.", 4)
                else
                    local obj = shallowFind({"prehistoric"})
                    local pos = instPos(obj)
                    if pos then
                        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 45, 0))
                        forceToggle("AutoPrehistoric", false)
                        H.notify("Prehistoric Island bulundu!", "Prehistoric Island'a ışınlandın. Volkan eventi için fosiyle etkileşime geç.", 7)
                        handled = true
                    end
                end
            end

            if not handled and S.AutoLeviathan then
                if SEA ~= 3 then
                    forceToggle("AutoLeviathan", false)
                    H.notify("Leviathan", "Sadece 3. Deniz'de bulunur.", 4)
                else
                    local lev = findEnemy("Leviathan")
                    if lev then
                        attackTarget(lev)
                        S.Status = "Leviathan'a saldırılıyor!"
                        handled = true
                    else
                        local obj = shallowFind({"frozendimension", "frozen dimension", "frozenwatcher", "frozen watcher", "frozen"})
                        local pos = instPos(obj)
                        if obj and pos then
                            if (hrp.Position - pos).Magnitude > 25 then
                                hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
                            end
                            local prompt = obj:IsA("ProximityPrompt") and obj or obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt and tick() - lastPrompt > 2.5 then
                                lastPrompt = tick()
                                if fireproximityprompt then pcall(fireproximityprompt, prompt) end
                            end
                            if not frozenNotified then
                                frozenNotified = true
                                H.notify("Frozen Dimension bulundu!", "Frozen Watcher tetikleniyor. Leviathan'ı açmak için en az 5 kişilik grup gerekir.", 7)
                            end
                            S.Status = "Frozen Dimension / Leviathan aranıyor..."
                            handled = true
                        end
                    end
                end
            end

            if not handled and S.AutoSea then
                local target = findSeaTarget()
                if target then
                    pcall(function() if hum then hum.Sit = false end end)
                    S.Status = "Deniz hedefi avlanıyor: " .. target.Name
                    attackTarget(target)
                    handled = true
                end
            end

            if not handled and S.AutoSea and SEA == 1 then
                forceToggle("AutoSea", false)
                H.notify("Sea Events", "1. Deniz'de deniz eventi yok (2./3. Deniz gerekli). Boat Fly açıksa yine de uçabilirsin.", 4)
            end
            if not handled and (S.AutoSea or S.AutoMirage or S.AutoPrehistoric or S.AutoLeviathan or S.BoatFly) then
                sailStep()
            end
        end
        task.wait(0.12)
    end
end

-- ═══════════════ KILL AURA / HAREKET LOOPLARI ═══════════════
local function startPassiveLoops()
    -- Fly
    task.spawn(function()
        local wasOn = false
        while true do
            if S.Fly then
                wasOn = true
                local _, hrp, hum = getChar()
                if hrp and hum then
                    hum.PlatformStand = true
                    local cam = workspace.CurrentCamera
                    local dir = Vector3.zero
                    if cam then
                        local cf = cam.CFrame
                        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
                        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
                        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
                    if dir.Magnitude > 0 then
                        hrp.CFrame = hrp.CFrame + dir.Unit * (S.FlySpeed or 80) * RunService.Heartbeat:Wait()
                    else
                        RunService.Heartbeat:Wait()
                    end
                    hrp.AssemblyLinearVelocity = Vector3.zero
                else
                    task.wait(0.2)
                end
            else
                if wasOn then
                    wasOn = false
                    local _, hrp, hum = getChar()
                    if hum then pcall(function() hum.PlatformStand = false end) end
                    if hrp then pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end) end
                end
                task.wait(0.15)
            end
        end
    end)

    -- Noclip
    task.spawn(function()
        local saved = {}
        while true do
            if S.Noclip then
                local char = LP.Character
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then
                            if saved[p] == nil then saved[p] = p.CanCollide end
                            p.CanCollide = false
                        end
                    end
                end
                task.wait(0.1)
            else
                if next(saved) ~= nil then
                    for p, v in pairs(saved) do
                        pcall(function() if p.Parent then p.CanCollide = v end end)
                    end
                    saved = {}
                end
                task.wait(0.25)
            end
        end
    end)

    -- Speed / Jump / Infinite Jump
    task.spawn(function()
        while true do
            local char, _, hum = getChar()
            if hum then
                pcall(function() hum.WalkSpeed = S.Speed end)
                pcall(function() hum.UseJumpPower = true; hum.JumpPower = S.Jump end)
            end
            task.wait(0.4)
        end
    end)
    local function bindJump(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        hum.Jumping:Connect(function()
            if S.InfJump then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
        end)
    end
    if LP.Character then bindJump(LP.Character) end
    LP.CharacterAdded:Connect(function(c) task.wait(0.2); bindJump(c) end)

    -- Anti AFK
    task.spawn(function()
        while true do
            task.wait(45)
            if S.AntiAFK then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(math.huge, math.huge))
                end)
            end
        end
    end)

    -- Kill Aura
    task.spawn(function()
        while true do
            task.wait(0.1)
            if S.KillAura then
                local char, hrp, hum = getChar()
                if char and hrp and hum and hum.Health > 0 then
                    local e = nearestEnemyInRange(S.AuraRange or 80)
                    local part = e and getTargetPart(e)
                    if part then
                        pcall(function()
                            hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(part.Position.X, hrp.Position.Y, part.Position.Z))
                        end)
                        if S.AutoHaki and not char:FindFirstChild("HasBuso") and tick() - lastHaki > 3 then
                            lastHaki = tick(); fireRemote("Buso")
                        end
                        if tick() - lastClick >= 0.12 then
                            lastClick = tick()
                            pcall(function()
                                VirtualUser:CaptureController()
                                VirtualUser:ClickButton1(Vector2.new(math.huge, math.huge))
                            end)
                            local tool = equipFarmTool()
                            if tool then pcall(function() tool:Activate() end) end
                        end
                    end
                end
            end
        end
    end)
end

-- ═══════════════ YARDIMCI İŞLEMLER ═══════════════
local function teleportTo(pos, yOff)
    local hrp = getHRP()
    if hrp and pos then
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, yOff or 3, 0))
        return true
    end
    return false
end

local function serverHop()
    H.notify("Sunucu değiştiriliyor", "Uygun sunucu aranıyor...", 4)
    local ok, err = pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
        local data = HttpService:JSONDecode(game:HttpGet(url))
        local list = {}
        for _, srv in ipairs(data.data or {}) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then list[#list + 1] = srv.id end
        end
        if #list == 0 then
            H.notify("Sunucu bulunamadı", "Uygun sunucu yok, biraz sonra tekrar dene.", 4)
            return
        end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(1, #list)], LP)
    end)
    if not ok then H.notify("Server Hop hatası", tostring(err), 4) end
end

local function rejoinGame()
    H.notify("Yeniden katılınıyor", "Aynı sunucuya dönülüyor...", 3)
    pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
end

local function copyJobId()
    if setclipboard then
        setclipboard(game.JobId)
        H.notify("Job ID kopyalandı", game.JobId, 4)
    else
        H.notify("Job ID", game.JobId, 5)
    end
end

local function redeemCodes()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local redeem = remotes and remotes:FindFirstChild("Redeem")
    if not redeem then H.notify("Redeem bulunamadı", "Redeem remote'u yok.", 4); return end
    local codes = {"NEWTROLL", "KITT_RESET", "Sub2Fer999", "Magicbus", "kittgaming", "SECRET_ADMIN", "EXP_5B",
        "CONTROL", "UPDATE11", "XMASEXP", "1BILLION", "ShutDownFix2", "UPD14", "STRAWHATMAINE", "TantaiGaming",
        "Colosseum", "Axiore", "Sub2Daigrock", "Sky Island 3", "Sub2OfficialNoobie", "SUB2NOOBMASTER123",
        "THEGREATACE", "Fountain City", "BIGNEWS", "FUDD10", "UPD15", "2BILLION", "UPD16", "3BVISITS",
        "Starcodeheo", "Bluxxy", "DRAGONABUSE", "Sub2CaptainMaui", "DEVSCOOKING", "Enyu_is_Pro", "JCWK", "fudd10_v2"}
    for _, code in ipairs(codes) do
        task.spawn(function() pcall(function() redeem:InvokeServer(code) end) end)
        task.wait(0.15)
    end
    H.notify("Kodlar gönderildi", #codes .. " kod denendi (süresi dolmuş olanlar geçersiz olabilir).", 4)
end

local function seaTravel(targetSea)
    local lv = getLevel()
    if targetSea == 1 then
        if SEA == 1 then H.notify("Zaten 1. Deniz'desin", "", 3); return end
        fireRemote("TravelMain")
    elseif targetSea == 2 then
        if lv < 700 then H.notify("Seviye yetersiz", "2. Deniz için en az 700 seviye gerekli.", 4); return end
        fireRemote("TravelDressrosa")
    elseif targetSea == 3 then
        if lv < 1500 then H.notify("Seviye yetersiz", "3. Deniz için en az 1500 seviye gerekli.", 4); return end
        fireRemote("TravelZou")
    end
end
-- ═══════════════ TEMA ═══════════════
local THEMES = {
    Violet = {Accent = Color3.fromRGB(168, 85, 247), Accent2 = Color3.fromRGB(124, 58, 237), Glow = Color3.fromRGB(216, 180, 254)},
    Orange = {Accent = Color3.fromRGB(255, 120, 40), Accent2 = Color3.fromRGB(200, 75, 15), Glow = Color3.fromRGB(255, 200, 150)},
    Red    = {Accent = Color3.fromRGB(255, 72, 72), Accent2 = Color3.fromRGB(190, 40, 40), Glow = Color3.fromRGB(255, 175, 175)},
    Blue   = {Accent = Color3.fromRGB(72, 150, 255), Accent2 = Color3.fromRGB(40, 100, 210), Glow = Color3.fromRGB(170, 210, 255)},
    Green  = {Accent = Color3.fromRGB(64, 225, 125), Accent2 = Color3.fromRGB(35, 165, 85), Glow = Color3.fromRGB(175, 255, 205)},
    Pink   = {Accent = Color3.fromRGB(255, 95, 190), Accent2 = Color3.fromRGB(195, 50, 140), Glow = Color3.fromRGB(255, 185, 225)},
    Cyan   = {Accent = Color3.fromRGB(45, 215, 235), Accent2 = Color3.fromRGB(20, 155, 175), Glow = Color3.fromRGB(175, 245, 255)},
    Gold   = {Accent = Color3.fromRGB(255, 200, 60), Accent2 = Color3.fromRGB(195, 145, 25), Glow = Color3.fromRGB(255, 235, 165)},
}
local T = {
    Accent = THEMES.Violet.Accent, Accent2 = THEMES.Violet.Accent2, Glow = THEMES.Violet.Glow,
    Bg = Color3.fromRGB(11, 8, 18), Panel = Color3.fromRGB(19, 14, 30), Row = Color3.fromRGB(27, 21, 42),
    RowHover = Color3.fromRGB(36, 28, 56), Text = Color3.fromRGB(240, 234, 250), Sub = Color3.fromRGB(158, 148, 180),
    Good = Color3.fromRGB(90, 230, 150), Danger = Color3.fromRGB(255, 100, 110), Line = Color3.fromRGB(52, 40, 78),
}
local hooks = {}
local function hook(fn) hooks[#hooks + 1] = fn end
local function applyTheme(name)
    local th = THEMES[name] or THEMES.Violet
    T.Accent, T.Accent2, T.Glow = th.Accent, th.Accent2, th.Glow
    for _, fn in ipairs(hooks) do pcall(fn) end
end

local function new(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then inst[k] = v end
    end
    if props.Parent then inst.Parent = props.Parent end
    return inst
end
local function corner(inst, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = inst; return c
end
local function stroke(inst, color, thick, trans)
    local s = Instance.new("UIStroke"); s.Color = color or T.Line; s.Thickness = thick or 1; s.Transparency = trans or 0; s.Parent = inst; return s
end

-- ═══════════════ BİLDİRİMLER ═══════════════
local notifyGui = Instance.new("ScreenGui")
notifyGui.Name = "IchigoNotify"
notifyGui.DisplayOrder = 2147483000
notifyGui.IgnoreGuiInset = true
notifyGui.ResetOnSpawn = false
notifyGui.Parent = GUIParent

local notifyHolder = new("Frame", {
    Parent = notifyGui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, 310, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
})
new("UIListLayout", {
    Parent = notifyHolder, SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right,
})

local function notify(title, body, duration)
    local card = new("Frame", {
        Parent = notifyHolder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = T.Panel, BackgroundTransparency = 0.04, BorderSizePixel = 0,
    })
    corner(card, 10)
    local st = stroke(card, T.Accent, 1.4, 0.25)
    local bar = new("Frame", {Parent = card, Size = UDim2.new(0, 3, 1, -14), Position = UDim2.new(0, 6, 0.5, -0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = T.Accent, BorderSizePixel = 0})
    corner(bar, 2)
    local pad = new("Frame", {Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 8), Size = UDim2.new(1, -24, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
    new("UIListLayout", {Parent = pad, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)})
    local t1 = new("TextLabel", {
        Parent = pad, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = title or "",
    })
    local lbl = t1
    local bodyLbl
    if body and body ~= "" then
        bodyLbl = new("TextLabel", {
            Parent = pad, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, Text = body,
        })
    end
    task.delay(0.4, function()
        st.Color = T.Accent; bar.BackgroundColor3 = T.Accent; lbl.TextColor3 = T.Text
    end)
    local hold = duration or 4
    task.delay(hold, function()
        pcall(function()
            TweenService:Create(card, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
            for _, d in ipairs(card:GetDescendants()) do
                if d:IsA("TextLabel") then TweenService:Create(d, TweenInfo.new(0.25), {TextTransparency = 1}):Play() end
                if d:IsA("Frame") and d ~= card then TweenService:Create(d, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play() end
            end
            task.wait(0.3)
            card:Destroy()
        end)
    end)
    return card
end
H.notify = notify

-- ═══════════════ UI BİLEŞENLERİ ═══════════════
local function baseRow(page, className, height, search)
    local row = Instance.new(className)
    row.Size = UDim2.new(1, -14, 0, height)
    row.BackgroundColor3 = T.Row
    row.BackgroundTransparency = 0.2
    row.BorderSizePixel = 0
    if className == "TextButton" then row.Text = ""; row.AutoButtonColor = false end
    row.Parent = page
    corner(row, 8)
    if search then row:SetAttribute("Search", string.lower(search)) end
    return row
end

local function makeSection(page, title)
    local row = new("Frame", {Parent = page, Size = UDim2.new(1, -14, 0, 28), BackgroundTransparency = 1})
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 4, 0, 8), Size = UDim2.new(1, -8, 0, 20),
        Font = Enum.Font.GothamBold, TextSize = 11, Text = string.upper(title), TextColor3 = T.Accent,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    hook(function() lbl.TextColor3 = T.Accent end)
    local line = new("Frame", {Parent = row, BackgroundColor3 = T.Accent, BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 4, 1, -2), BackgroundTransparency = 0.55})
    hook(function() line.BackgroundColor3 = T.Accent end)
    return row
end

local function makeToggle(page, text, default, flag, onChange)
    local row = baseRow(page, "TextButton", 42, text)
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    })
    local sw = new("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 42, 0, 22), BackgroundColor3 = Color3.fromRGB(48, 40, 66), BorderSizePixel = 0,
    })
    corner(sw, 11)
    local swStroke = stroke(sw, T.Line, 1, 0.2)
    local knob = new("Frame", {
        Parent = sw, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.new(0, 16, 0, 16), BackgroundColor3 = Color3.fromRGB(235, 228, 248), BorderSizePixel = 0,
    })
    corner(knob, 8)
    local state = default and true or false
    local function refresh(anim)
        local info = TweenInfo.new(anim and 0.14 or 0, Enum.EasingStyle.Quad)
        TweenService:Create(sw, info, {BackgroundColor3 = state and T.Accent or Color3.fromRGB(48, 40, 66)}):Play()
        TweenService:Create(knob, info, {Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 192, 215)}):Play()
    end
    local function set(val, fire)
        state = val and true or false
        S[flag] = state
        refresh(true)
        if fire and onChange then task.spawn(onChange, state) end
    end
    S[flag] = state
    refresh(false)
    row.MouseButton1Click:Connect(function() playClick(); set(not state, true) end)
    row.MouseEnter:Connect(function() TweenService:Create(row, TweenInfo.new(0.12), {BackgroundColor3 = T.RowHover, BackgroundTransparency = 0.05}):Play() end)
    row.MouseLeave:Connect(function() TweenService:Create(row, TweenInfo.new(0.12), {BackgroundColor3 = T.Row, BackgroundTransparency = 0.2}):Play() end)
    hook(function()
        swStroke.Color = state and T.Accent or T.Line
        sw.BackgroundColor3 = state and T.Accent or Color3.fromRGB(48, 40, 66)
        lbl.TextColor3 = T.Text
    end)
    toggleWidgets[flag] = {set = function(v) set(v, true) end}
    return row
end

local function makeSlider(page, text, min, max, default, step, flag, onChange)
    local row = baseRow(page, "Frame", 56, text)
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.7, -14, 0, 18),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    })
    local valLbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0.7, -10, 0, 6), Size = UDim2.new(0.3, -4, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Glow, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    })
    local track = new("Frame", {
        Parent = row, Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 6),
        BackgroundColor3 = Color3.fromRGB(48, 40, 66), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
    })
    corner(track, 3)
    local fill = new("Frame", {Parent = track, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0})
    corner(fill, 3)
    local knob = new("Frame", {
        Parent = track, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = T.Glow, BorderSizePixel = 0, ZIndex = 3,
    })
    corner(knob, 7)
    local hit = new("TextButton", {
        Parent = row, BackgroundTransparency = 1, Text = "", Position = UDim2.new(0, 0, 0, 22),
        Size = UDim2.new(1, 0, 0, 30), AutoButtonColor = false, ZIndex = 2,
    })
    local state = default
    local function fmt(v)
        if step and step >= 1 then return tostring(math.floor(v + 0.5)) end
        return string.format("%.2f", v)
    end
    local function apply(v, fire)
        v = math.clamp(v, min, max)
        if step and step > 0 then
            v = math.floor((v / step) + 0.5) * step
            v = math.clamp(v, min, max)
        end
        state = v
        S[flag] = v
        local f = (v - min) / math.max(max - min, 0.0001)
        fill.Size = UDim2.new(f, 0, 1, 0)
        knob.Position = UDim2.new(f, 0, 0.5, 0)
        valLbl.Text = fmt(v)
        if fire and onChange then task.spawn(onChange, v) end
    end
    local dragging = false
    local function fromX(x)
        local f = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        apply(min + math.clamp(f, 0, 1) * (max - min), true)
    end
    hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(inp.Position.X)
            playClick()
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            fromX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    hook(function()
        fill.BackgroundColor3 = T.Accent
        knob.BackgroundColor3 = T.Glow
        valLbl.TextColor3 = T.Glow
        lbl.TextColor3 = T.Text
    end)
    apply(default, false)
    return row, function(v) apply(v, false) end
end

local function makeDropdown(page, text, options, defaultIndex, flag, onChange)
    if not options or #options == 0 then options = {"-"} end
    local row = baseRow(page, "Frame", 44, text)
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -236, 1, 0),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    })
    local box = new("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 214, 0, 30), BackgroundColor3 = Color3.fromRGB(34, 26, 52), BorderSizePixel = 0,
    })
    corner(box, 7)
    local boxStroke = stroke(box, T.Line, 1, 0.25)
    local function arrow(txt, ax, cb)
        local btn = new("TextButton", {
            Parent = box, BackgroundTransparency = 1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 15,
            TextColor3 = T.Glow, Size = UDim2.new(0, 26, 1, 0), Position = ax, AutoButtonColor = false,
        })
        btn.MouseButton1Click:Connect(function() playClick(); cb() end)
        hook(function() btn.TextColor3 = T.Glow end)
        return btn
    end
    local valLbl = new("TextLabel", {
        Parent = box, BackgroundTransparency = 1, Position = UDim2.new(0, 26, 0, 0), Size = UDim2.new(1, -52, 1, 0),
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, Text = options[defaultIndex or 1],
    })
    local idx = defaultIndex or 1
    if idx > #options then idx = 1 end
    local function setIdx(i, fire)
        idx = ((i - 1) % #options) + 1
        valLbl.Text = options[idx]
        S[flag] = options[idx]
        if fire and onChange then task.spawn(onChange, options[idx]) end
    end
    arrow("‹", UDim2.new(0, 0, 0, 0), function() setIdx(idx - 1, true) end)
    arrow("›", UDim2.new(1, -26, 0, 0), function() setIdx(idx + 1, true) end)
    local mid = new("TextButton", {
        Parent = box, BackgroundTransparency = 1, Text = "", Position = UDim2.new(0, 26, 0, 0),
        Size = UDim2.new(1, -52, 1, 0), AutoButtonColor = false,
    })
    mid.MouseButton1Click:Connect(function() setIdx(idx + 1, true) end)
    hook(function()
        valLbl.TextColor3 = T.Text
        boxStroke.Color = T.Line
    end)
    setIdx(idx, false)
    return row
end

local function makeButton(page, text, callback, primary)
    local row = baseRow(page, "TextButton", 38, text)
    row.BackgroundColor3 = primary and T.Accent2 or T.Row
    row.BackgroundTransparency = primary and 0.05 or 0.2
    local st = stroke(row, primary and T.Accent or T.Line, 1, primary and 0.1 or 0.35)
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -24, 1, 0),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text,
    })
    row.MouseButton1Click:Connect(function()
        playClick()
        if callback then task.spawn(callback) end
    end)
    row.MouseEnter:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.12), {BackgroundTransparency = 0, BackgroundColor3 = primary and T.Accent or T.RowHover}):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.12), {BackgroundTransparency = primary and 0.05 or 0.2, BackgroundColor3 = primary and T.Accent2 or T.Row}):Play()
    end)
    hook(function()
        if primary then
            row.BackgroundColor3 = T.Accent2
            st.Color = T.Accent
        end
        lbl.TextColor3 = T.Text
    end)
    return row, lbl
end

local function makeInfo(page, text)
    local row = baseRow(page, "Frame", 34, text)
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.BackgroundTransparency = 0.45
    new("UIPadding", {Parent = row, PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})
    local lbl = new("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Sub,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = text or "",
    })
    hook(function() lbl.TextColor3 = T.Sub end)
    return {row = row, set = function(t) lbl.Text = tostring(t or "") end, label = lbl}
end

applyTheme("Violet")
-- ═══════════════ ANA PENCERE ═══════════════
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "IchigoClientV18"
mainGui.DisplayOrder = 2147482000
mainGui.IgnoreGuiInset = true
mainGui.ResetOnSpawn = false
mainGui.Parent = GUIParent

local viewport = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
local main = new("Frame", {
    Parent = mainGui, Size = UDim2.new(0, 820, 0, 540),
    Position = UDim2.fromOffset(math.max(0, (viewport.X - 820) / 2), math.max(0, (viewport.Y - 540) / 2)),
    BackgroundColor3 = T.Bg, BackgroundTransparency = 0.03, BorderSizePixel = 0, Visible = false, ClipsDescendants = false,
})
corner(main, 16)
local mainStroke = stroke(main, T.Accent, 1.3, 0.35)
local mainGrad = new("UIGradient", {
    Parent = main, Rotation = 90,
    Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 16, 38)), ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 7, 15))}),
})
hook(function() mainStroke.Color = T.Accent end)

-- Top bar
local topbar = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true})
new("Frame", {Parent = topbar, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 0})
local logo = new("TextLabel", {
    Parent = topbar, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0, 200, 1, 0),
    Font = Enum.Font.GothamBlack, TextSize = 16, Text = "⚔ ICHIGO CLIENT", TextColor3 = T.Glow,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
})
hook(function() logo.TextColor3 = T.Glow end)
local verLbl = new("TextLabel", {
    Parent = topbar, BackgroundTransparency = 1, Position = UDim2.new(0, 186, 0, 0), Size = UDim2.new(0, 70, 1, 0),
    Font = Enum.Font.Gotham, TextSize = 11, Text = "v18.1", TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
})
local seaPill = new("Frame", {
    Parent = topbar, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 250, 0.5, 0),
    Size = UDim2.new(0, 178, 0, 26), BackgroundColor3 = T.Accent2, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 2,
})
corner(seaPill, 13)
local seaPillLbl = new("TextLabel", {
    Parent = seaPill, BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0),
    Font = Enum.Font.GothamBold, TextSize = 11, Text = SEA_NAME .. " • Sv. ?", TextColor3 = T.Text, ZIndex = 3,
})
local function topBtn(txt, x, cb)
    local b = new("TextButton", {
        Parent = topbar, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0),
        Size = UDim2.new(0, 30, 0, 28), BackgroundColor3 = T.Row, BackgroundTransparency = 0.2, Text = txt,
        Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = T.Text, AutoButtonColor = false, ZIndex = 3,
    })
    corner(b, 7)
    b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = T.Accent2, BackgroundTransparency = 0}):Play() end)
    b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = T.Row, BackgroundTransparency = 0.2}):Play() end)
    b.MouseButton1Click:Connect(function() playClick(); cb() end)
    return b
end

-- Sidebar
local sidebar = new("Frame", {
    Parent = main, Position = UDim2.new(0, 0, 0, 46), Size = UDim2.new(0, 168, 1, -72),
    BackgroundColor3 = T.Panel, BackgroundTransparency = 0.2, BorderSizePixel = 0,
})
local sideScroll = new("ScrollingFrame", {
    Parent = sidebar, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2,
    ScrollBarImageColor3 = T.Accent, ScrollBarImageTransparency = 0.3, Padding = 0,
})
new("UIListLayout", {Parent = sideScroll, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center})
new("UIPadding", {Parent = sideScroll, PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)})
hook(function() sideScroll.ScrollBarImageColor3 = T.Accent end)

-- Content area
local content = new("Frame", {
    Parent = main, Position = UDim2.new(0, 168, 0, 46), Size = UDim2.new(1, -168, 1, -72),
    BackgroundColor3 = T.Bg, BackgroundTransparency = 0.35, BorderSizePixel = 0,
})
local searchBox = new("TextBox", {
    Parent = content, Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(1, -24, 0, 30),
    BackgroundColor3 = T.Row, BackgroundTransparency = 0.15, BorderSizePixel = 0, ClearTextOnFocus = false,
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, PlaceholderColor3 = T.Sub,
    PlaceholderText = "Ara... (özellik filtresi)", Text = "",
})
corner(searchBox, 8)
stroke(searchBox, T.Line, 1, 0.4)

local pagesHolder = new("Frame", {
    Parent = content, Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 1, -48),
    BackgroundTransparency = 1, BorderSizePixel = 0,
})

local uiRefs = {}

-- Footer
local footer = new("Frame", {
    Parent = main, Position = UDim2.new(0, 0, 1, -26), Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = T.Panel, BackgroundTransparency = 0.1, BorderSizePixel = 0,
})
local footerKey = new("TextLabel", {
    Parent = footer, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0, 150, 1, 0),
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "Toggle: RightAlt",
})
local footerStatus = new("TextLabel", {
    Parent = footer, BackgroundTransparency = 1, Position = UDim2.new(0, 160, 0, 0), Size = UDim2.new(1, -310, 1, 0),
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Center,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = "Boşta",
})
uiRefs.footerKey = footerKey

local footerFps = new("TextLabel", {
    Parent = footer, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
    Size = UDim2.new(0, 140, 1, 0), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.Good,
    TextXAlignment = Enum.TextXAlignment.Right, Text = "FPS 60",
})

-- Resize grip
local grip = new("TextButton", {
    Parent = main, Text = "◢", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Sub,
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -2),
    Size = UDim2.new(0, 18, 0, 16), AutoButtonColor = false, ZIndex = 5,
})

-- Floating icon (minimize)
local floatIcon = new("TextButton", {
    Parent = mainGui, Size = UDim2.fromOffset(54, 54),
    Position = UDim2.fromOffset(math.max(0, viewport.X - 86), math.max(0, viewport.Y - 180)),
    BackgroundColor3 = T.Accent2, Text = "⚔", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.fromRGB(255, 255, 255),
    AutoButtonColor = false, Visible = false, BorderSizePixel = 0,
})
corner(floatIcon, 27)
stroke(floatIcon, T.Glow, 1.5, 0.2)
hook(function() floatIcon.BackgroundColor3 = T.Accent2 end)

-- ═══════════════ SEKME OLUŞTURMA ═══════════════
local pages, tabBtns, tabNames = {}, {}, {}
local currentTab = 1

local function makePage(title, icon)
    local idx = #tabNames + 1
    tabNames[idx] = icon .. "  " .. title
    local page = new("ScrollingFrame", {
        Parent = pagesHolder, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Accent, ScrollBarImageTransparency = 0.2, Visible = false, ClipsDescendants = true,
    })
    new("UIListLayout", {Parent = page, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center})
    new("UIPadding", {Parent = page, PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 14)})
    hook(function() page.ScrollBarImageColor3 = T.Accent end)
    pages[idx] = page

    local btn = new("TextButton", {
        Parent = sideScroll, Size = UDim2.new(0, 156, 0, 36), BackgroundColor3 = T.Row, BackgroundTransparency = 0.4,
        Text = tabNames[idx], Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Sub,
        AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = idx, TextXAlignment = Enum.TextXAlignment.Left,
    })
    corner(btn, 9)
    local pad = new("UIPadding", {Parent = btn, PaddingLeft = UDim.new(0, 12)})
    btn.MouseButton1Click:Connect(function()
        playClick()
        currentTab = idx
        for i, p in ipairs(pages) do p.Visible = (i == idx) end
        for i, b2 in ipairs(tabBtns) do
            local on = i == idx
            TweenService:Create(b2, TweenInfo.new(0.12), {
                BackgroundColor3 = on and T.Accent2 or T.Row,
                BackgroundTransparency = on and 0.25 or 0.4,
                TextColor3 = on and Color3.fromRGB(255, 255, 255) or T.Sub,
            }):Play()
        end
        local q = string.lower(searchBox.Text or "")
        for _, child in ipairs(pages[idx]:GetChildren()) do
            local at = child:GetAttribute("Search")
            if at ~= nil then child.Visible = (q == "" or string.find(at, q, 1, true) ~= nil) end
        end
    end)
    tabBtns[idx] = btn
    return page
end

local tabDefs = {}
local minimize, restoreFromIcon, unloadClient
local function addTab(title, icon, builder) tabDefs[#tabDefs + 1] = {title = title, icon = icon, builder = builder} end

local function getSelectedBoss()
    local pool = bossesFor(SEA)
    for _, e in ipairs(pool) do if e.name == S.BossPick then return e end end
    return pool[1]
end
local function getSelectedIsland()
    local list = islandsFor(SEA)
    for _, e in ipairs(list) do if e.name == S.IslandPick then return e end end
    return list[1]
end

-- 1) ANA SAYFA
addTab("Ana Sayfa", "⌂", function(page)
    makeSection(page, "DURUM")
    uiRefs.homeSea = makeInfo(page, SEA_NAME .. " algılandı")
    uiRefs.homeStats = makeInfo(page, "Seviye: ?  •  Beli: ?  •  Fragment: ?  •  Job ID: ?")
    makeSection(page, "HIZLI İŞLEMLER")
    makeButton(page, "Sunucu Değiştir (Server Hop)", serverHop, true)
    makeButton(page, "Oyuna Yeniden Katıl (Rejoin)", rejoinGame)
    makeButton(page, "Job ID Kopyala", copyJobId)
    makeButton(page, "Tüm Kodları Dene (Redeem Codes)", redeemCodes)
    makeSection(page, "AKTİF MODÜLLER")
    uiRefs.active = makeInfo(page, "Pasif")
    makeInfo(page, "v18.1 • 80+ görev, 34 boss, 41 ada, otomatik deniz algılama, deniz eventleri, Mirage/Prehistoric/Frozen takibi, Boat Fly (hız + yükseklik ayarlı).")
end)

-- 2) AUTO FARM
addTab("Auto Farm", "⚔", function(page)
    makeSection(page, "LEVEL FARM")
    makeToggle(page, "Auto Farm Level (Görev + Otomatik Kesme)", false, "AutoFarm", function(v)
        if v then
            if SEA == 0 then H.notify("Deniz algılanamadı", "Görev tablosu için 1./2./3. Deniz'de olmalısın.", 4); forceToggle("AutoFarm", false); return end
            H.notify("Auto Farm açıldı", "Uygun görev alınıp mob kesilecek, seviye atlayınca otomatik ilerleyecek.", 4)
            ensureLoop("AutoFarm", autoFarmCore)
        else
            S.Status = "Auto Farm durduruldu"
        end
    end)
    makeDropdown(page, "Kullanılacak Silah", {"Melee", "Sword", "Blox Fruit", "Gun"}, 1, "FarmTool")
    makeToggle(page, "Auto Buso Haki", true, "AutoHaki")
    makeToggle(page, "Fast Attack (Hızlı Vuruş + Hitbox 60)", false, "FastAttack", function(v)
        if v then
            if not S.AutoFarm then H.notify("Fast Attack açık", "Auto Farm ile birlikte kullanınca en hızlı kesimi yapar.", 3) end
            ensureLoop("FastAttack", fastAttackCore)
        end
    end)
    makeSlider(page, "Saldırı Gecikmesi (sn)", 0.03, 0.50, 0.10, 0.01, "ClickDelay")
    makeSlider(page, "Mob Mesafesi (offset)", 4, 20, 8, 1, "FarmOffset")
    makeSection(page, "DURUM")
    uiRefs.farmStatus = makeInfo(page, "Auto Farm pasif.")
    makeInfo(page, "Seviyene göre sıradaki görevi otomatik alır, mobu bulup yanına ışınlanır, seçili silahla keser ve seviye atlayınca sonraki göreve geçer. 1./2./3. Deniz için ayrı görev tablosu kullanır.")
end)

-- 3) BOSS FARM
addTab("Boss Farm", "☠", function(page)
    makeSection(page, "BOSS SEÇİMİ")
    local pool = bossesFor(SEA)
    local names = {}
    for _, e in ipairs(pool) do names[#names + 1] = e.name end
    makeDropdown(page, "Boss (" .. SEA_NAME .. ")", names, 1, "BossPick", function(v)
        H.notify("Boss seçildi", v or "-", 2)
    end)
    makeButton(page, "Seçili Boss'a Işınlan", function()
        local boss = getSelectedBoss()
        if not boss then H.notify("Boss yok", "Bu deniz için boss listesi boş.", 3); return end
        local pos = (boss.quest and boss.giver) or boss.spawn
        if teleportTo(pos, 4) then
            H.notify("Işınlanıldı", boss.name .. (boss.quest and " — görev veren NPC'ye" or " — spawn noktasına"), 3)
        end
    end)
    makeSection(page, "AUTO BOSS")
    makeToggle(page, "Auto Boss Farm (Görevli bossları otomatik kes)", false, "AutoBoss", function(v)
        if v then
            if #pool == 0 then H.notify("Boss yok", "Bu denizde tanımlı boss yok.", 4); forceToggle("AutoBoss", false); return end
            H.notify("Auto Boss açıldı", "Seçili boss: " .. tostring(S.BossPick or names[1]) .. ". Görev gerekiyorsa alınır, boss kesilir.", 4)
            ensureLoop("AutoBoss", autoBossCore)
        else
            S.Status = "Auto Boss durduruldu"
        end
    end)
    uiRefs.bossStatus = makeInfo(page, "Auto Boss pasif. Bu denizde " .. #pool .. " boss var.")
    makeInfo(page, "Görevli bosslar (Gorilla King, Diamond, Stone, Cake Queen vb.) için görev otomatik alınır. Raid/summon isteyen bosslar (Greybeard, Darkbeard, Cake Prince, Dough King, rip_indra vb.) spawn noktasında beklenir; summon otomatik yapılmaz.")
end)

-- 4) CHEST & FRUIT
addTab("Chest & Fruit", "✦", function(page)
    makeSection(page, "CHEST FARM")
    makeToggle(page, "Auto Chest Farm (en yakın sandık)", false, "AutoChest", function(v)
        if v then H.notify("Auto Chest açıldı", "Chest1/2/3 taranıyor; God's Chalice / Fist of Darkness düşerse durur.", 4); ensureLoop("AutoChest", autoChestCore) end
    end)
    makeInfo(page, "Sandıklar workspace içinde Chest1 / Chest2 / Chest3 olarak taranır ve en yakınına ışınlanılır. Nadir drop (God's Chalice / Fist of Darkness) gelirse güvenlik için otomatik durur.")
    makeSection(page, "FRUIT")
    makeToggle(page, "Auto Fruit Collect (yere düşen meyveyi topla)", false, "AutoFruit", function(v)
        if v then H.notify("Auto Fruit açıldı", "Yerdeki meyvelere otomatik ışınlanıp toplanacak.", 4); ensureLoop("AutoFruit", autoFruitCore) end
    end)
    makeToggle(page, "Meyve Bildirimi (sohbete değil, ekrana)", true, "FruitNotify")
    uiRefs.fruitStatus = makeInfo(page, "Auto Fruit pasif.")
    makeInfo(page, "Meyve ESP ve Sandık ESP için 'Görsel / ESP' sekmesine bak. Auto Fruit, workspace'e düşen Tool tabanlı meyveleri ve adında 'Fruit' geçen parçaları toplar.")
end)

-- 5) DENİZ & EVENT
addTab("Deniz & Event", "≈", function(page)
    makeSection(page, "OTOMATİK DENİZ")
    uiRefs.seaTabInfo = makeInfo(page, "Bulunduğun deniz: " .. SEA_NAME .. " — bosslar, görevler ve adalar buna göre ayarlandı.")
    makeToggle(page, "Auto Sea Events (Terrorshark, Piranha, Shark, Korsan Bot)", false, "AutoSea", function(v)
        if v then
            if SEA == 1 then H.notify("Sea Events", "1. Deniz'de deniz eventi yok.", 4); forceToggle("AutoSea", false); return end
            H.notify("Auto Sea Events açıldı", "Guardian bot ile denize açılıp hedefleri otomatik kesecek. Tekne hızı ve yüksekliği aşağıdaki slider'lardan ayarlanır.", 5)
            ensureLoop("AutoSea", seaEventsCore)
        end
    end)
    makeToggle(page, "Auto Mirage Island Bul (3. Deniz)", false, "AutoMirage", function(v)
        if v then H.notify("Auto Mirage açıldı", "Mirage objesi aranıyor; bulunursa ışınlanır. Bulunamazsa seyir moduna geçer.", 4); ensureLoop("AutoSea", seaEventsCore) end
    end)
    makeToggle(page, "Auto Prehistoric Island Bul (3. Deniz • Danger 6)", false, "AutoPrehistoric", function(v)
        if v then H.notify("Auto Prehistoric açıldı", "Danger 6'da seyredilir; Prehistoric adası bulununca ışınlanır.", 4); ensureLoop("AutoSea", seaEventsCore) end
    end)
    makeToggle(page, "Auto Frozen Dimension / Leviathan (3. Deniz)", false, "AutoLeviathan", function(v)
        if v then H.notify("Auto Leviathan açıldı", "Danger 6'da Frozen Dimension aranır, prompt tetiklenir ve Leviathan'a saldırılır. En az 5 kişilik grup gerekir!", 6); ensureLoop("AutoSea", seaEventsCore) end
    end)
    makeDropdown(page, "Sea Danger Level (3. Deniz)", {"1", "2", "3", "4", "5", "6"}, 6, "DangerLevel")
    makeSection(page, "TEKNE / BOAT FLY")
    makeToggle(page, "Boat Fly (Gemiyi havaya kaldır — W/A/S/D ile uçur)", false, "BoatFly", function(v)
        if v then
            H.notify("Boat Fly açıldı", "Tekneye binilip havaya kaldırılacak. W/A/S/D ile yönlendir; hız ve yüksekliği slider'dan ayarla.", 5)
            ensureLoop("AutoSea", seaEventsCore)
        else
            S.Status = "Boat Fly durduruldu"
        end
    end)
    makeSlider(page, "Boat Hızı (stud/sn)", 50, 1000, 350, 10, "BoatSpeed")
    makeSlider(page, "Boat Yüksekliği (sudan yukarı)", 0, 300, 60, 5, "BoatHeight")
    uiRefs.seaStatus = makeInfo(page, "Deniz eventi / Boat Fly pasif.")
    makeInfo(page, "Boat Fly açıkken tekne seni otomatik koltuğa oturtur, ayarlanan yükseklikte havada tutar ve W/A/S/D ile kamera yönüne uçurur. Auto Sea Events / Mirage / Prehistoric / Leviathan açıkken tekne aynı hız ve yükseklikle waypoint'lere otomatik uçar. Kapatınca teknenin çarpışması geri açılır ve denize düşer.")
    makeInfo(page, "Mirage / Prehistoric / Frozen objeleri oyun içi isimlerden taranır (mirage, prehistoric, frozen/leviathan). Roblox güncellemesi obje adını değiştirirse güncellenmesi gerekebilir. Leviathan için 5 kişilik grup ve Frozen Watcher şarttır.")
    if SEA == 3 then
        makeSection(page, "TIKI OUTPOST NPC")
        makeButton(page, "Spy'a Işınlan (Leviathan ipucu / rüşvet)", function() teleportTo(Vector3.new(-16471, 528, 539), 3) end)
        makeButton(page, "Beast Hunter'a Işınlan", function() teleportTo(Vector3.new(-16281, 73, 263), 3) end)
        makeButton(page, "Shark Hunter'a Işınlan", function() teleportTo(Vector3.new(-16526, 108, 752), 3) end)
    end
end)
-- 6) ADALAR
addTab("Adalar", "◈", function(page)
    makeSection(page, "ADA IŞINLANMA — " .. string.upper(SEA_NAME))
    local names = {}
    for _, e in ipairs(islandsFor(SEA)) do names[#names + 1] = e.name end
    makeDropdown(page, "Ada Seç", names, 1, "IslandPick")
    makeButton(page, "Seçili Adaya Işınlan", function()
        local island = getSelectedIsland()
        if not island then H.notify("Ada yok", "Bu deniz için ada listesi boş.", 3); return end
        if teleportTo(island.pos, 4) then H.notify("Işınlandın", island.name, 2) end
    end, true)
    makeSection(page, "DENİZ DEĞİŞTİR")
    makeButton(page, "1. Deniz'e Geç (TravelMain)", function() seaTravel(1) end)
    makeButton(page, "2. Deniz'e Geç — Sv. 700+ (TravelDressrosa)", function() seaTravel(2) end)
    makeButton(page, "3. Deniz'e Geç — Sv. 1500+ (TravelZou)", function() seaTravel(3) end)
    makeInfo(page, "Ada koordinatları sabittir; okyanus ortasındaki Mirage / Prehistoric / Frozen gibi geçici adalar 'Deniz & Event' sekmesindeki otomatik bulucularla taranır. Deniz değiştirme remote'ları görev/anahtar şartı isteyebilir; seviye yetersizse script seni uyarır.")
end)

-- 7) GÖRSEL / ESP
addTab("Görsel / ESP", "◉", function(page)
    makeSection(page, "ESP")
    makeToggle(page, "Oyuncu ESP (mavi)", false, "ESPPlayers", function(v) if v then startESPLoop("ESPPlayers") end end)
    makeToggle(page, "NPC / Boss ESP (kırmızı)", false, "ESPNpc", function(v) if v then startESPLoop("ESPNpc") end end)
    makeToggle(page, "Sandık ESP (mor)", false, "ESPChest", function(v) if v then startESPLoop("ESPChest") end end)
    makeToggle(page, "Meyve ESP (yeşil)", false, "ESPFruit", function(v) if v then startESPLoop("ESPFruit") end end)
    makeSection(page, "IŞIK / FPS")
    makeToggle(page, "FullBright (geceyi aydınlat)", false, "FullBright", function() refreshLighting() end)
    makeToggle(page, "NoFog (sis kaldır)", false, "NoFog", function() refreshLighting() end)
    makeToggle(page, "FPS Boost (düşük kalite + parçacıkları kapat)", false, "FPSBoost", function(v) applyFpsBoost(v) end)
    makeInfo(page, "ESP için Highlight kullanılır (Box değil), duvar arkasından da görünür. FullBright / NoFog kapatılınca orijinal ışık ayarları geri yüklenir. FPS Boost kapatılınca kalite otomatiğe ve parçacıklar tekrar açığa döner.")
end)

-- 8) HAREKET
addTab("Hareket", "➤", function(page)
    makeSection(page, "UÇUŞ & HAREKET")
    makeToggle(page, "Fly (Uçma) — Space yukarı / LeftShift aşağı", false, "Fly", function(v)
        if v then H.notify("Fly açıldı", "WASD + Space/Shift ile uçabilirsin. Kapatınca PlatformStand sıfırlanır.", 3) end
    end)
    makeToggle(page, "Noclip (Duvarlardan Geç)", false, "Noclip")
    makeToggle(page, "Infinite Jump", false, "InfJump")
    makeToggle(page, "Anti AFK", true, "AntiAFK")
    makeSlider(page, "Fly Hızı", 30, 300, 80, 5, "FlySpeed")
    makeSlider(page, "WalkSpeed", 16, 250, 16, 2, "Speed")
    makeSlider(page, "JumpPower", 50, 300, 50, 5, "Jump")
    makeInfo(page, "WalkSpeed / JumpPower sliders anlık uygulanır ve yeniden doğunca tekrar yazılır. Noclip kapatılınca parçaların orijinal CanCollide değerleri geri yüklenir.")
end)

-- 9) SAVAŞ
addTab("Savaş", "⚡", function(page)
    makeSection(page, "KILL AURA")
    makeToggle(page, "Kill Aura (menzildeki en yakın düşmana otomatik saldırı)", false, "KillAura", function(v)
        if v then H.notify("Kill Aura açıldı", "Işınlanmadan çevredeki en yakın düşmana seçili silahla saldırır. Fast Attack ile daha etkili.", 4) end
    end)
    makeSlider(page, "Kill Aura Menzili", 20, 300, 80, 5, "AuraRange")
    makeSection(page, "HAKI / FIGHTING STYLE")
    makeButton(page, "Buso Haki Al (BuyHaki Buso)", function() fireRemote("BuyHaki", "Buso"); H.notify("Buso istendi", "Beli yeterliyse alınır.", 3) end)
    makeButton(page, "Geppo Al (BuyHaki Geppo)", function() fireRemote("BuyHaki", "Geppo"); H.notify("Geppo istendi", "Beli yeterliyse alınır.", 3) end)
    makeButton(page, "Soru Al (BuyHaki Soru)", function() fireRemote("BuyHaki", "Soru"); H.notify("Soru istendi", "Beli yeterliyse alınır.", 3) end)
    makeSection(page, "TAKIM")
    makeButton(page, "Pirates Takımına Geç", function() fireRemote("SetTeam", "Pirates"); H.notify("Pirates", "Takım değiştirme istendi.", 3) end)
    makeButton(page, "Marines Takımına Geç", function() fireRemote("SetTeam", "Marines"); H.notify("Marines", "Takım değiştirme istendi.", 3) end)
    makeInfo(page, "Kill Aura, Auto Farm'dan farklı olarak düşmanın yanına ışınlanmaz; bulunduğun yerden yönelip tool/fruit yeteneğini tetikler. Büyük menzil için Fast Attack + Hitbox 60 aç.")
end)

-- 10) AYARLAR
local capturingKey = false
local function refreshKeyLabels()
    local n = (S.ToggleKey and S.ToggleKey.Name) or "?"
    if uiRefs.keyLbl then uiRefs.keyLbl.Text = "Toggle Tuşu: " .. n .. "  (değiştirmek için tıkla)" end
    if uiRefs.footerKey then uiRefs.footerKey.Text = "Toggle: " .. n end
end

addTab("Ayarlar", "⚙", function(page)
    makeSection(page, "MENÜ")
    local keyLbl
    keyLbl = (makeButton(page, "Toggle Tuşu: RightAlt  (değiştirmek için tıkla)", function()
        capturingKey = true
        if keyLbl then keyLbl.Text = "Toggle Tuşu: bir tuşa bas..." end
        H.notify("Tuş bekleniyor", "Klavyeden yeni toggle tuşuna bas.", 4)
    end))
    uiRefs.keyLbl = keyLbl
    local themeNames = {}
    for name in pairs(THEMES) do themeNames[#themeNames + 1] = name end
    table.sort(themeNames)
    local defaultTheme = 1
    for i, name in ipairs(themeNames) do if name == S.Theme then defaultTheme = i end end
    makeDropdown(page, "Tema (renk)", themeNames, defaultTheme, "Theme", function(v)
        applyTheme(v)
        H.notify("Tema değişti", v .. " teması uygulandı.", 2)
    end)
    makeButton(page, "Menüyü Küçült (sağ altta yüzer ikon)", function() minimize() end)
    makeButton(page, "Scripti Kapat / Unload", function() unloadClient() end, true)
    makeSection(page, "BİLGİ")
    makeInfo(page, "Ichigo Client v18.1 • Blox Fruits • 1./2./3. Deniz otomatik algılama • 80+ görev, 34 boss, 41 ada • Boat Fly (ayarlanabilir hız + yükseklik). REDZ Hub görev/boss verileri referans alınarak hazırlanmıştır; Quantum Hub tarzı ek özellikler (sea events, Mirage/Prehistoric/Leviathan, server hop, kill aura, redeem, fly/noclip/ESP) eklendi.")
    makeInfo(page, "Not: Hiçbir kod obfuscate değildir, dışarıdan dosya indirmez, HTTP isteği sadece Server Hop için games.roblox.com API'sine yapılır. Yine de scripti alt hesapta test etmen önerilir.")
end)
-- ═══════════════ SEKMELERİ OLUŞTUR ═══════════════
local connections = {}
for _, def in ipairs(tabDefs) do
    local page = makePage(def.title, def.icon)
    local ok, err = pcall(def.builder, page)
    if not ok then warn("[Ichigo] sekme hatası (" .. tostring(def.title) .. "): " .. tostring(err)) end
end
if pages[1] then pages[1].Visible = true end
if tabBtns[1] then
    tabBtns[1].BackgroundColor3 = T.Accent2
    tabBtns[1].BackgroundTransparency = 0.25
    tabBtns[1].TextColor3 = Color3.fromRGB(255, 255, 255)
end
hook(function()
    for i, b in ipairs(tabBtns) do
        if i == currentTab then
            b.BackgroundColor3 = T.Accent2; b.BackgroundTransparency = 0.25; b.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            b.BackgroundColor3 = T.Row; b.BackgroundTransparency = 0.4; b.TextColor3 = T.Sub
        end
    end
    mainStroke.Color = T.Accent
    seaPill.BackgroundColor3 = T.Accent2
end)

local function applySearchFilter()
    local q = string.lower(searchBox.Text or "")
    local page = pages[currentTab]
    if not page then return end
    for _, child in ipairs(page:GetChildren()) do
        local at = child:GetAttribute("Search")
        if at ~= nil then child.Visible = (q == "" or string.find(at, q, 1, true) ~= nil) end
    end
end
connections[#connections + 1] = searchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)

-- ═══════════════ PENCERE SÜRÜKLEME / BOYUTLANDIRMA ═══════════════
local dragMain, dragOffset = false, Vector2.new(0, 0)
topbar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragMain = true
        dragOffset = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset) - Vector2.new(inp.Position.X, inp.Position.Y)
    end
end)
connections[#connections + 1] = UserInputService.InputChanged:Connect(function(inp)
    if dragMain and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or viewport
        local nx = math.clamp(inp.Position.X + dragOffset.X, -main.AbsoluteSize.X + 120, vp.X - 120)
        local ny = math.clamp(inp.Position.Y + dragOffset.Y, 0, math.max(0, vp.Y - 60))
        main.Position = UDim2.fromOffset(nx, ny)
    end
end)

local resizing, resizeStart, resizeStartSize = false, Vector2.new(), Vector2.new(820, 540)
grip.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeStart = Vector2.new(inp.Position.X, inp.Position.Y)
        resizeStartSize = Vector2.new(main.Size.X.Offset, main.Size.Y.Offset)
    end
end)
connections[#connections + 1] = UserInputService.InputChanged:Connect(function(inp)
    if resizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = Vector2.new(inp.Position.X, inp.Position.Y) - resizeStart
        main.Size = UDim2.fromOffset(math.clamp(resizeStartSize.X + d.X, 700, 1250), math.clamp(resizeStartSize.Y + d.Y, 460, 800))
    end
end)
connections[#connections + 1] = UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragMain = false
        resizing = false
    end
end)

-- ═══════════════ KÜÇÜLTME / YÜZER İKON ═══════════════
function minimize()
    main.Visible = false
    floatIcon.Visible = true
end
function restoreFromIcon()
    floatIcon.Visible = false
    main.Visible = true
end

local iconDrag, iconMoved = false, 0
local iconStart, iconStartPos = Vector2.new(), Vector2.new(0, 0)
floatIcon.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        iconDrag = true
        iconMoved = 0
        iconStart = Vector2.new(inp.Position.X, inp.Position.Y)
        iconStartPos = Vector2.new(floatIcon.Position.X.Offset, floatIcon.Position.Y.Offset)
    end
end)
connections[#connections + 1] = UserInputService.InputChanged:Connect(function(inp)
    if iconDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local dx = inp.Position.X - iconStart.X
        local dy = inp.Position.Y - iconStart.Y
        iconMoved = math.max(iconMoved, Vector2.new(dx, dy).Magnitude)
        floatIcon.Position = UDim2.fromOffset(iconStartPos.X + dx, iconStartPos.Y + dy)
    end
end)
connections[#connections + 1] = UserInputService.InputEnded:Connect(function(inp)
    if iconDrag and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
        iconDrag = false
        if iconMoved < 6 then restoreFromIcon() end
    end
end)

-- ═══════════════ SPLASH SCREEN ═══════════════
local splashGui = Instance.new("ScreenGui")
splashGui.Name = "IchigoSplash"
splashGui.DisplayOrder = 2147482500
splashGui.IgnoreGuiInset = true
splashGui.ResetOnSpawn = false
splashGui.Parent = GUIParent

local backdrop = new("Frame", {Parent = splashGui, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(6, 4, 12), BorderSizePixel = 0})
local card = new("Frame", {
    Parent = backdrop, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, 620, 0, 340), BackgroundColor3 = T.Panel, BorderSizePixel = 0,
})
corner(card, 18)
stroke(card, T.Accent, 1.5, 0.2)
new("UIGradient", {
    Parent = card, Rotation = 90,
    Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 19, 45)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 7, 17))}),
})
local sLogo = new("TextLabel", {
    Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 34), Size = UDim2.new(1, 0, 0, 52),
    Font = Enum.Font.GothamBlack, TextSize = 40, Text = "⚔ ICHIGO CLIENT", TextColor3 = T.Glow,
})
new("UIStroke", {Parent = sLogo, Color = T.Accent, Thickness = 1.2, Transparency = 0.35})
new("TextLabel", {
    Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 88), Size = UDim2.new(1, 0, 0, 20),
    Font = Enum.Font.GothamBold, TextSize = 12, Text = "HOLLOW FARM EDITION  •  v18.1  •  BOAT FLY", TextColor3 = T.Sub,
})
local sLine = new("Frame", {Parent = card, BackgroundColor3 = T.Accent, BorderSizePixel = 0, Position = UDim2.new(0.5, -220, 0, 122), Size = UDim2.new(0, 440, 0, 1), BackgroundTransparency = 0.45})
local sSea = new("TextLabel", {
    Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 140), Size = UDim2.new(1, 0, 0, 24),
    Font = Enum.Font.GothamBold, TextSize = 15,
    Text = (SEA > 0 and ("✦ " .. SEA_NAME .. " algılandı  •  Karakter Sv. " .. tostring(getLevel())) or "✦ Deniz algılanamadı (1./2./3. Deniz dışı)"),
    TextColor3 = T.Accent,
})
new("TextLabel", {
    Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 168), Size = UDim2.new(1, 0, 0, 20),
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Sub,
    Text = tostring(#bossesFor(SEA)) .. " boss  •  " .. tostring(#(QUESTS[SEA] or {})) .. " görev  •  " .. tostring(#islandsFor(SEA)) .. " ada  •  Auto Farm / Boss / Chest / Fruit / Sea Events",
})
local progTrack = new("Frame", {
    Parent = card, Position = UDim2.new(0.5, -240, 0, 224), Size = UDim2.new(0, 480, 0, 8),
    BackgroundColor3 = Color3.fromRGB(44, 34, 66), BorderSizePixel = 0,
})
corner(progTrack, 4)
local progFill = new("Frame", {Parent = progTrack, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0})
corner(progFill, 4)
local statusLbl = new("TextLabel", {
    Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 244), Size = UDim2.new(1, 0, 0, 18),
    Font = Enum.Font.Gotham, TextSize = 12, Text = "Sunucuya bağlanılıyor...", TextColor3 = T.Sub,
})
local skipBtn = new("TextButton", {
    Parent = card, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 12), Size = UDim2.new(0, 66, 0, 26),
    BackgroundColor3 = T.Row, BackgroundTransparency = 0.25, Text = "Atla →", Font = Enum.Font.GothamBold,
    TextSize = 11, TextColor3 = T.Text, AutoButtonColor = false, BorderSizePixel = 0,
})
corner(skipBtn, 8)

local splashSteps = {
    {0.0, "Sunucuya bağlanılıyor..."},
    {0.18, "Deniz algılanıyor: " .. SEA_NAME},
    {0.42, "Görev ve boss tabloları yükleniyor..."},
    {0.68, "Arayüz bileşenleri hazırlanıyor..."},
    {0.88, "Son kontroller yapılıyor..."},
}
for _, st in ipairs(splashSteps) do
    task.delay(st[1] * 2.8, function()
        if statusLbl and statusLbl.Parent then statusLbl.Text = st[2] end
    end)
end
pcall(function()
    TweenService:Create(progFill, TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
end)

local splashDone = false
local function finishSplash()
    if splashDone then return end
    splashDone = true
    pcall(function() if splashGui then splashGui:Destroy() end end)
    main.Visible = true
    floatIcon.Visible = false
    task.delay(0.5, function()
        H.notify("Ichigo Client v18 hazır", SEA_NAME .. " algılandı • " .. tostring(#bossesFor(SEA)) .. " boss, " .. tostring(#islandsFor(SEA)) .. " ada yüklendi. Toggle: " .. ((S.ToggleKey and S.ToggleKey.Name) or "?"), 6)
    end)
end
skipBtn.MouseButton1Click:Connect(function() playClick(); finishSplash() end)
task.delay(3.1, finishSplash)

-- ═══════════════ TUŞ DİNLEYİCİ ═══════════════
local function toggleMenu()
    if not (mainGui and mainGui.Parent) then return end
    if main.Visible then minimize() else restoreFromIcon() end
end
connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input)
    if capturingKey and input.UserInputType == Enum.UserInputType.Keyboard then
        S.ToggleKey = input.KeyCode
        capturingKey = false
        refreshKeyLabels()
        H.notify("Toggle tuşu değişti", "Yeni tuş: " .. tostring(input.KeyCode.Name), 3)
        return
    end
    if input.KeyCode == S.ToggleKey then toggleMenu() end
end)

-- ═══════════════ MEYVE DÜŞÜŞ BİLDİRİMİ ═══════════════
connections[#connections + 1] = workspace.ChildAdded:Connect(function(child)
    if not S.FruitNotify then return end
    local ok, isFruit = pcall(function()
        return child:IsA("Tool") or string.find(string.lower(child.Name), "fruit", 1, true) ~= nil
    end)
    if ok and isFruit then H.notify("Meyve düştü!", child.Name, 5) end
end)

-- ═══════════════ UNLOAD ═══════════════
function unloadClient()
    for k, v in pairs(S) do
        if type(v) == "boolean" then S[k] = false end
    end
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() refreshLighting() end)
    pcall(function() applyFpsBoost(false) end)
    pcall(function()
        local _, _, hum = getChar()
        if hum then hum.PlatformStand = false end
    end)
    pcall(function() if mainGui then mainGui:Destroy() end end)
    pcall(function() if notifyGui then notifyGui:Destroy() end end)
    pcall(function() if splashGui then splashGui:Destroy() end end)
    if getgenv then pcall(function() getgenv().IchigoClientLoaded = false end) end
end

-- ═══════════════ İSTATİSTİK / DURUM DÖNGÜSÜ ═══════════════
local frames = 0
connections[#connections + 1] = RunService.RenderStepped:Connect(function() frames = frames + 1 end)
refreshKeyLabels()

local activeFlags = {
    {"AutoFarm", "Auto Farm"}, {"AutoBoss", "Auto Boss"}, {"AutoChest", "Chest"}, {"AutoFruit", "Fruit"},
    {"AutoSea", "Sea Events"}, {"AutoMirage", "Mirage"}, {"AutoPrehistoric", "Prehistoric"}, {"AutoLeviathan", "Leviathan"},
    {"BoatFly", "Boat Fly"},
    {"FastAttack", "Fast Attack"}, {"KillAura", "Kill Aura"}, {"Fly", "Fly"}, {"Noclip", "Noclip"},
    {"FullBright", "FullBright"}, {"ESPPlayers", "ESP Oyuncu"}, {"ESPNpc", "ESP NPC"}, {"ESPChest", "ESP Chest"}, {"ESPFruit", "ESP Meyve"},
}

task.spawn(function()
    while mainGui and mainGui.Parent do
        task.wait(1)
        if not (mainGui and mainGui.Parent) then break end
        local fps = frames
        frames = 0
        local lv = getLevel()
        local beli, frag = "?", "?"
        pcall(function() beli = tostring(LP.Data.Beli.Value) end)
        pcall(function() frag = tostring(LP.Data.Fragments.Value) end)
        local active = {}
        for _, pair in ipairs(activeFlags) do
            if S[pair[1]] then active[#active + 1] = pair[2] end
        end
        local activeText = #active > 0 and table.concat(active, " • ") or "Pasif"
        local status = S.Status or "Boşta"
        pcall(function()
            seaPillLbl.Text = SEA_NAME .. " • Sv. " .. tostring(lv)
            if uiRefs.homeSea then uiRefs.homeSea.set("Deniz: " .. SEA_NAME .. " (PlaceId: " .. tostring(game.PlaceId) .. ") • Karakter Sv. " .. tostring(lv)) end
            if uiRefs.homeStats then uiRefs.homeStats.set("Beli: " .. beli .. " • Fragment: " .. frag .. " • Oyuncu: " .. tostring(#Players:GetPlayers()) .. " • Job: " .. string.sub(tostring(game.JobId), 1, 8)) end
            if uiRefs.active then uiRefs.active.set(activeText) end
            if uiRefs.farmStatus then uiRefs.farmStatus.set(S.AutoFarm and status or "Auto Farm pasif.") end
            if uiRefs.bossStatus then uiRefs.bossStatus.set(S.AutoBoss and status or ("Auto Boss pasif. Bu denizde " .. tostring(#bossesFor(SEA)) .. " boss var.")) end
            if uiRefs.seaStatus then uiRefs.seaStatus.set((S.AutoSea or S.AutoMirage or S.AutoPrehistoric or S.AutoLeviathan) and status or "Deniz eventi pasif.") end
            if uiRefs.fruitStatus then uiRefs.fruitStatus.set((S.AutoFruit or S.AutoChest) and status or "Auto Fruit / Chest pasif.") end
            footerFps.Text = "FPS " .. tostring(fps) .. " • " .. tostring(#Players:GetPlayers()) .. " oyuncu"
            footerStatus.Text = status
        end)
    end
end)

startPassiveLoops()
startBoatDriver()
if getgenv then
    pcall(function()
        getgenv().IchigoClientLoaded = true
        getgenv().IchigoClientVersion = "18.1"
    end)
end
