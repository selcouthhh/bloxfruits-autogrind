--[[
    AutoGrind Hub  |  Blox Fruits
    -----------------------------
    Original autogrind with a Redz Hub-style tabbed panel.
    Not a copy of Redz Hub, Banana Hub or any third-party script.

    Tabs:
      Main      Auto Farm Level, Bring Mob, Auto Haki, Auto Skills, Auto Attack,
                status readout, Stop, Server Hop
      Farm      Auto Farm Nearest, Auto Farm Chest, Auto Equip, Bring Mob Range,
                Teleport Speed, Weapon picker
      Sea       Auto Leviathan (multi-part / multi-body kill), Auto Open
                Leviathan Gate, Auto Collect Heart, Check Spy Status,
                Bribe Spy (6,000 fragments)
      Teleport  First / Second / Third Sea, Teleport to Quest Giver
      Settings  Toggle keybind, Unload

    Requires an executor exposing VirtualUser, VirtualInputManager,
    sethiddenproperty, gethui and HttpGet (any mainstream PC/mobile executor).
    Quest data covers Lv 1-2800 across all three seas.
    Re-executing cleanly unloads the previous instance.
]]

--==============================================================
-- Version and services
--==============================================================
local SCRIPT_VERSION = "2.2.0"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")
local CommE = Remotes:WaitForChild("CommE")
local Enemies = workspace:WaitForChild("Enemies")

local PLACE_WORLD = {
    [2753915549] = 1, -- First Sea
    [4442272183] = 2, -- Second Sea
    [7449423635] = 3, -- Third Sea
}
local WORLD = PLACE_WORLD[game.PlaceId] or 1

local SEA_NAMES = { [1] = "First Sea", [2] = "Second Sea", [3] = "Third Sea" }
local TRAVEL_COMMANDS = { [1] = "TravelMain", [2] = "TravelDressrosa", [3] = "TravelZou" }
local CHEST_TAG = "_ChestTagged"

--==============================================================
-- Quest data
-- Each entry: lo/hi = level bracket, team = "Pirates"/"Marines"/nil,
-- mon = enemy base name, name = text shown in the quest title,
-- quest/idx = arguments for CommF_ "StartQuest", npc/mob = CFrame args.
--==============================================================
local QUESTS = {
	[1] = {
		{ lo = 1, hi = 9, team = "Marines", mon = "Trainee", name = "Trainee", quest = "MarineQuest", idx = 1, npc = {-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929}, mob = {-2709.67944, 24.5206585, 2104.24585, -0.744724929, -3.97967455e-08, -0.667371571, 4.32403588e-08, 1, -1.07884304e-07, 0.667371571, -1.09201515e-07, -0.744724929} },
		{ lo = 1, hi = 9, team = "Pirates", mon = "Bandit", name = "Bandit", quest = "BanditQuest1", idx = 1, npc = {1045.9626464844, 27.002508163452, 1560.8203125}, mob = {1045.9626464844, 27.002508163452, 1560.8203125} },
		{ lo = 10, hi = 14, team = nil, mon = "Monkey", name = "Monkey", quest = "JungleQuest", idx = 1, npc = {-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, 0, -1, 0, 0}, mob = {-1448.5180664062, 67.853012084961, 11.465796470642} },
		{ lo = 15, hi = 29, team = nil, mon = "Gorilla", name = "Gorilla", quest = "JungleQuest", idx = 2, npc = {-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, 0, -1, 0, 0}, mob = {-1129.8836669922, 40.46354675293, -525.42370605469} },
		{ lo = 30, hi = 39, team = nil, mon = "Pirate", name = "Pirate", quest = "BuggyQuest1", idx = 1, npc = {-1141.07483, 4.10001802, 3831.5498, 0.965929627, 0, -0.258804798, 0, 1, 0, 0.258804798, 0, 0.965929627}, mob = {-1103.5134277344, 13.752052307129, 3896.0910644531} },
		{ lo = 40, hi = 59, team = nil, mon = "Brute", name = "Brute", quest = "BuggyQuest1", idx = 2, npc = {-1141.07483, 4.10001802, 3831.5498, 0.965929627, 0, -0.258804798, 0, 1, 0, 0.258804798, 0, 0.965929627}, mob = {-1140.0837402344, 14.809885025024, 4322.9213867188} },
		{ lo = 60, hi = 74, team = nil, mon = "Desert Bandit", name = "Desert Bandit", quest = "DesertQuest", idx = 1, npc = {894.488647, 5.14000702, 4392.43359, 0.819155693, 0, -0.573571265, 0, 1, 0, 0.573571265, 0, 0.819155693}, mob = {924.7998046875, 6.4486746788025, 4481.5859375} },
		{ lo = 75, hi = 89, team = nil, mon = "Desert Officer", name = "Desert Officer", quest = "DesertQuest", idx = 2, npc = {894.488647, 5.14000702, 4392.43359, 0.819155693, 0, -0.573571265, 0, 1, 0, 0.573571265, 0, 0.819155693}, mob = {1608.2822265625, 8.6142244338989, 4371.0073242188} },
		{ lo = 90, hi = 99, team = nil, mon = "Snow Bandit", name = "Snow Bandit", quest = "SnowQuest", idx = 1, npc = {1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685}, mob = {1354.3479003906, 87.272773742676, -1393.9465332031} },
		{ lo = 100, hi = 119, team = nil, mon = "Snowman", name = "Snowman", quest = "SnowQuest", idx = 2, npc = {1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685}, mob = {6241.9951171875, 51.522083282471, -1243.9771728516} },
		{ lo = 120, hi = 149, team = nil, mon = "Chief Petty Officer", name = "Chief Petty Officer", quest = "MarineQuest2", idx = 1, npc = {-5039.58643, 27.3500385, 4324.68018, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-4881.2309570312, 22.652044296265, 4273.7524414062} },
		{ lo = 150, hi = 174, team = nil, mon = "Sky Bandit", name = "Sky Bandit", quest = "SkyQuest", idx = 1, npc = {-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268}, mob = {-4953.20703125, 295.74420166016, -2899.2290039062} },
		{ lo = 175, hi = 189, team = nil, mon = "Dark Master", name = "Dark Master", quest = "SkyQuest", idx = 2, npc = {-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268}, mob = {-5259.8447265625, 391.39767456055, -2229.0354003906} },
		{ lo = 190, hi = 209, team = nil, mon = "Prisoner", name = "Prisoner", quest = "PrisonerQuest", idx = 1, npc = {5308.93115, 1.65517521, 475.120514, -0.0894274712, -5.00292918e-09, -0.995993316, 1.60817859e-09, 1, -5.16744869e-09, 0.995993316, -2.06384709e-09, -0.0894274712}, mob = {5098.9736328125, -0.3204058110714, 474.23733520508} },
		{ lo = 210, hi = 249, team = nil, mon = "Dangerous Prisoner", name = "Dangerous Prisoner", quest = "PrisonerQuest", idx = 2, npc = {5308.93115, 1.65517521, 475.120514, -0.0894274712, -5.00292918e-09, -0.995993316, 1.60817859e-09, 1, -5.16744869e-09, 0.995993316, -2.06384709e-09, -0.0894274712}, mob = {5654.5634765625, 15.633401870728, 866.29919433594} },
		{ lo = 250, hi = 274, team = nil, mon = "Toga Warrior", name = "Toga Warrior", quest = "ColosseumQuest", idx = 1, npc = {-1580.04663, 6.35000277, -2986.47534, -0.515037298, 0, -0.857167721, 0, 1, 0, 0.857167721, 0, -0.515037298}, mob = {-1820.21484375, 51.683856964111, -2740.6650390625} },
		{ lo = 275, hi = 299, team = nil, mon = "Gladiator", name = "Gladiator", quest = "ColosseumQuest", idx = 2, npc = {-1580.04663, 6.35000277, -2986.47534, -0.515037298, 0, -0.857167721, 0, 1, 0, 0.857167721, 0, -0.515037298}, mob = {-1292.8381347656, 56.380882263184, -3339.0314941406} },
		{ lo = 300, hi = 324, team = nil, mon = "Military Soldier", name = "Military Soldier", quest = "MagmaQuest", idx = 1, npc = {-5313.37012, 10.9500084, 8515.29395, -0.499959469, 0, 0.866048813, 0, 1, 0, -0.866048813, 0, -0.499959469}, mob = {-5411.1645507812, 11.081554412842, 8454.29296875} },
		{ lo = 325, hi = 374, team = nil, mon = "Military Spy", name = "Military Spy", quest = "MagmaQuest", idx = 2, npc = {-5313.37012, 10.9500084, 8515.29395, -0.499959469, 0, 0.866048813, 0, 1, 0, -0.866048813, 0, -0.499959469}, mob = {-5802.8681640625, 86.262413024902, 8828.859375} },
		{ lo = 375, hi = 399, team = nil, mon = "Fishman Warrior", name = "Fishman Warrior", quest = "FishmanQuest", idx = 1, npc = {61122.65234375, 18.497442245483, 1569.3997802734}, mob = {60878.30078125, 18.482830047607, 1543.7574462891} },
		{ lo = 400, hi = 449, team = nil, mon = "Fishman Commando", name = "Fishman Commando", quest = "FishmanQuest", idx = 2, npc = {61122.65234375, 18.497442245483, 1569.3997802734}, mob = {61922.6328125, 18.482830047607, 1493.9343261719} },
		{ lo = 450, hi = 474, team = nil, mon = "God's Guard", name = "God's Guard", quest = "SkyExp1Quest", idx = 1, npc = {-4721.88867, 843.874695, -1949.96643, 0.996191859, 0, -0.0871884301, 0, 1, 0, 0.0871884301, 0, 0.996191859}, mob = {-4710.04296875, 845.27697753906, -1927.3079833984} },
		{ lo = 475, hi = 524, team = nil, mon = "Shanda", name = "Shanda", quest = "SkyExp1Quest", idx = 2, npc = {-7859.09814, 5544.19043, -381.476196, -0.422592998, 0, 0.906319618, 0, 1, 0, -0.906319618, 0, -0.422592998}, mob = {-7678.4897460938, 5566.4038085938, -497.21560668945} },
		{ lo = 525, hi = 549, team = nil, mon = "Royal Squad", name = "Royal Squad", quest = "SkyExp2Quest", idx = 1, npc = {-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-7624.2524414062, 5658.1333007812, -1467.3542480469} },
		{ lo = 550, hi = 624, team = nil, mon = "Royal Soldier", name = "Royal Soldier", quest = "SkyExp2Quest", idx = 2, npc = {-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-7836.7534179688, 5645.6640625, -1790.6236572266} },
		{ lo = 625, hi = 649, team = nil, mon = "Galley Pirate", name = "Galley Pirate", quest = "FountainQuest", idx = 1, npc = {5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381}, mob = {5551.0219726562, 78.901351928711, 3930.4128417969} },
		{ lo = 650, hi = nil, team = nil, mon = "Galley Captain", name = "Galley Captain", quest = "FountainQuest", idx = 2, npc = {5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381}, mob = {5441.9516601562, 42.502059936523, 4950.09375} },
	},
	[2] = {
		{ lo = 700, hi = 724, team = nil, mon = "Raider", name = "Raider", quest = "Area1Quest", idx = 1, npc = {-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985}, mob = {-728.32672119141, 52.779319763184, 2345.7705078125} },
		{ lo = 725, hi = 774, team = nil, mon = "Mercenary", name = "Mercenary", quest = "Area1Quest", idx = 2, npc = {-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985}, mob = {-1004.3244018555, 80.158866882324, 1424.6193847656} },
		{ lo = 775, hi = 799, team = nil, mon = "Swan Pirate", name = "Swan Pirate", quest = "Area2Quest", idx = 1, npc = {638.43811, 71.769989, 918.282898, 0.139203906, 0, 0.99026376, 0, 1, 0, -0.99026376, 0, 0.139203906}, mob = {1068.6643066406, 137.61428833008, 1322.1060791016} },
		{ lo = 800, hi = 874, team = nil, mon = "Factory Staff", name = "Factory Staff", quest = "Area2Quest", idx = 2, npc = {632.698608, 73.1055908, 918.666321, -0.0319722369, 8.96074881e-10, -0.999488771, 1.36326533e-10, 1, 8.92172336e-10, 0.999488771, -1.07732087e-10, -0.0319722369}, mob = {73.078674316406, 81.863441467285, -27.470672607422} },
		{ lo = 875, hi = 899, team = nil, mon = "Marine Lieutenant", name = "Marine Lieutenant", quest = "MarineQuest3", idx = 1, npc = {-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268}, mob = {-2821.3723144531, 75.897277832031, -3070.0891113281} },
		{ lo = 900, hi = 949, team = nil, mon = "Marine Captain", name = "Marine Captain", quest = "MarineQuest3", idx = 2, npc = {-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268}, mob = {-1861.2310791016, 80.176582336426, -3254.6975097656} },
		{ lo = 950, hi = 974, team = nil, mon = "Zombie", name = "Zombie", quest = "ZombieQuest", idx = 1, npc = {-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146}, mob = {-5657.7768554688, 78.969734191895, -928.68701171875} },
		{ lo = 975, hi = 999, team = nil, mon = "Vampire", name = "Vampire", quest = "ZombieQuest", idx = 2, npc = {-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146}, mob = {-6037.66796875, 32.184638977051, -1340.6597900391} },
		{ lo = 1000, hi = 1049, team = nil, mon = "Snow Trooper", name = "Snow Trooper", quest = "SnowMountainQuest", idx = 1, npc = {609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106}, mob = {549.14733886719, 427.38705444336, -5563.6987304688} },
		{ lo = 1050, hi = 1099, team = nil, mon = "Winter Warrior", name = "Winter Warrior", quest = "SnowMountainQuest", idx = 2, npc = {609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106}, mob = {1142.7451171875, 475.63980102539, -5199.4165039062} },
		{ lo = 1100, hi = 1124, team = nil, mon = "Lab Subordinate", name = "Lab Subordinate", quest = "IceSideQuest", idx = 1, npc = {-6064.06885, 15.2422857, -4902.97852, 0.453972578, 0, -0.891015649, 0, 1, 0, 0.891015649, 0, 0.453972578}, mob = {-5707.4716796875, 15.951709747314, -4513.3920898438} },
		{ lo = 1125, hi = 1174, team = nil, mon = "Horned Warrior", name = "Horned Warrior", quest = "IceSideQuest", idx = 2, npc = {-6064.06885, 15.2422857, -4902.97852, 0.453972578, 0, -0.891015649, 0, 1, 0, 0.891015649, 0, 0.453972578}, mob = {-6341.3666992188, 15.951770782471, -5723.162109375} },
		{ lo = 1175, hi = 1199, team = nil, mon = "Magma Ninja", name = "Magma Ninja", quest = "FireSideQuest", idx = 1, npc = {-5428.03174, 15.0622921, -5299.43457, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213}, mob = {-5449.6728515625, 76.658744812012, -5808.2006835938} },
		{ lo = 1200, hi = 1249, team = nil, mon = "Lava Pirate", name = "Lava Pirate", quest = "FireSideQuest", idx = 2, npc = {-5428.03174, 15.0622921, -5299.43457, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213}, mob = {-5213.3315429688, 49.737880706787, -4701.451171875} },
		{ lo = 1250, hi = 1274, team = nil, mon = "Ship Deckhand", name = "Ship Deckhand", quest = "ShipQuest1", idx = 1, npc = {1037.80127, 125.092171, 32911.6016}, mob = {1212.0111083984, 150.79205322266, 33059.24609375} },
		{ lo = 1275, hi = 1299, team = nil, mon = "Ship Engineer", name = "Ship Engineer", quest = "ShipQuest1", idx = 2, npc = {1037.80127, 125.092171, 32911.6016}, mob = {919.47863769531, 43.544013977051, 32779.96875} },
		{ lo = 1300, hi = 1324, team = nil, mon = "Ship Steward", name = "Ship Steward", quest = "ShipQuest2", idx = 1, npc = {968.80957, 125.092171, 33244.125}, mob = {919.43853759766, 129.55599975586, 33436.03515625} },
		{ lo = 1325, hi = 1349, team = nil, mon = "Ship Officer", name = "Ship Officer", quest = "ShipQuest2", idx = 2, npc = {968.80957, 125.092171, 33244.125}, mob = {1036.0179443359, 181.4390411377, 33315.7265625} },
		{ lo = 1350, hi = 1374, team = nil, mon = "Arctic Warrior", name = "Arctic Warrior", quest = "FrostQuest", idx = 1, npc = {5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909}, mob = {5966.24609375, 62.970020294189, -6179.3828125} },
		{ lo = 1375, hi = 1424, team = nil, mon = "Snow Lurker", name = "Snow Lurker", quest = "FrostQuest", idx = 2, npc = {5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909}, mob = {5407.0737304688, 69.194374084473, -6880.8803710938} },
		{ lo = 1425, hi = 1449, team = nil, mon = "Sea Soldier", name = "Sea Soldier", quest = "ForgottenQuest", idx = 1, npc = {-3054.44458, 235.544281, -10142.8193, 0.990270376, 0, -0.13915664, 0, 1, 0, 0.13915664, 0, 0.990270376}, mob = {-3028.2236328125, 64.674514770508, -9775.4267578125} },
		{ lo = 1450, hi = nil, team = nil, mon = "Water Fighter", name = "Water Fighter", quest = "ForgottenQuest", idx = 2, npc = {-3054.44458, 235.544281, -10142.8193, 0.990270376, 0, -0.13915664, 0, 1, 0, 0.13915664, 0, 0.990270376}, mob = {-3352.9013671875, 285.01556396484, -10534.841796875} },
	},
	[3] = {
		{ lo = 1500, hi = 1524, team = nil, mon = "Pirate Millionaire", name = "Pirate Millionaire", quest = "PiratePortQuest", idx = 1, npc = {-712.82727050781, 98.577049255371, 5711.9541015625}, mob = {-712.82727050781, 98.577049255371, 5711.9541015625} },
		{ lo = 1525, hi = 1574, team = nil, mon = "Pistol Billionaire", name = "Pistol Billionaire", quest = "PiratePortQuest", idx = 2, npc = {-723.43316650391, 147.42906188965, 5931.9931640625}, mob = {-723.43316650391, 147.42906188965, 5931.9931640625} },
		{ lo = 1575, hi = 1599, team = nil, mon = "Dragon Crew Warrior", name = "Dragon Crew Warrior", quest = "DragonCrewQuest", idx = 1, npc = {6735.12061, 127.107239, -711.085754, -0.474887252, 0.0169004519, -0.879884422, -0.00234961393, 0.999787629, 0.020471612, 0.880043507, 0.0117890798, -0.474746734}, mob = {6735.12061, 127.107239, -711.085754, -0.474887252, 0.0169004519, -0.879884422, -0.00234961393, 0.999787629, 0.020471612, 0.880043507, 0.0117890798, -0.474746734} },
		{ lo = 1600, hi = 1624, team = nil, mon = "Dragon Crew Archer", name = "Dragon Crew Archer", quest = "DragonCrewQuest", idx = 2, npc = {6955.8974609375, 546.66589355469, 309.04013061523}, mob = {6955.8974609375, 546.66589355469, 309.04013061523} },
		{ lo = 1625, hi = 1649, team = nil, mon = "Hydra Enforcer", name = "Hydra Enforcer", quest = "VenomCrewQuest", idx = 1, npc = {4620.6157226562, 1002.2954711914, 399.08688354492}, mob = {4620.6157226562, 1002.2954711914, 399.08688354492} },
		{ lo = 1650, hi = 1699, team = nil, mon = "Venomous Assailant", name = "Venomous Assailant", quest = "VenomCrewQuest", idx = 2, npc = {4697.5918, 1100.65137, 946.401978, 0.579397917, -4.19689783e-10, 0.81504482, -1.49287818e-10, 1, 6.21053986e-10, -0.81504482, -4.81513662e-10, 0.579397917}, mob = {4697.5918, 1100.65137, 946.401978, 0.579397917, -4.19689783e-10, 0.81504482, -1.49287818e-10, 1, 6.21053986e-10, -0.81504482, -4.81513662e-10, 0.579397917} },
		{ lo = 1700, hi = 1724, team = nil, mon = "Marine Commodore", name = "Marine Commodore", quest = "MarineTreeIsland", idx = 1, npc = {2180.54126, 27.8156815, -6741.5498, -0.965929747, 0, 0.258804798, 0, 1, 0, -0.258804798, 0, -0.965929747}, mob = {2286.0078125, 73.133918762207, -7159.8090820312} },
		{ lo = 1725, hi = 1774, team = nil, mon = "Marine Rear Admiral", name = "Marine Rear Admiral", quest = "MarineTreeIsland", idx = 2, npc = {2179.98828125, 28.731239318848, -6740.0551757813}, mob = {3656.7736816406, 160.52406311035, -7001.5986328125} },
		{ lo = 1775, hi = 1799, team = nil, mon = "Fishman Raider", name = "Fishman Raider", quest = "DeepForestIsland3", idx = 1, npc = {-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213}, mob = {-10407.526367188, 331.76263427734, -8368.5166015625} },
		{ lo = 1800, hi = 1824, team = nil, mon = "Fishman Captain", name = "Fishman Captain", quest = "DeepForestIsland3", idx = 2, npc = {-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213}, mob = {-10994.701171875, 352.38140869141, -9002.1103515625} },
		{ lo = 1825, hi = 1849, team = nil, mon = "Forest Pirate", name = "Forest Pirate", quest = "DeepForestIsland", idx = 1, npc = {-13234.04, 331.488495, -7625.40137, 0.707134247, 0, -0.707079291, 0, 1, 0, 0.707079291, 0, 0.707134247}, mob = {-13274.478515625, 332.37814331055, -7769.5805664062} },
		{ lo = 1850, hi = 1899, team = nil, mon = "Mythological Pirate", name = "Mythological Pirate", quest = "DeepForestIsland", idx = 2, npc = {-13234.04, 331.488495, -7625.40137, 0.707134247, 0, -0.707079291, 0, 1, 0, 0.707079291, 0, 0.707134247}, mob = {-13680.607421875, 501.08154296875, -6991.189453125} },
		{ lo = 1900, hi = 1924, team = nil, mon = "Jungle Pirate", name = "Jungle Pirate", quest = "DeepForestIsland2", idx = 1, npc = {-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002}, mob = {-12256.16015625, 331.73828125, -10485.836914062} },
		{ lo = 1925, hi = 1974, team = nil, mon = "Musketeer Pirate", name = "Musketeer Pirate", quest = "DeepForestIsland2", idx = 2, npc = {-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002}, mob = {-13457.904296875, 391.54565429688, -9859.177734375} },
		{ lo = 1975, hi = 1999, team = nil, mon = "Reborn Skeleton", name = "Reborn Skeleton", quest = "HauntedQuest1", idx = 1, npc = {-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, 0, -1, 0, 0}, mob = {-8763.7236328125, 165.72299194336, 6159.8618164062} },
		{ lo = 2000, hi = 2024, team = nil, mon = "Living Zombie", name = "Living Zombie", quest = "HauntedQuest1", idx = 2, npc = {-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, 0, -1, 0, 0}, mob = {-10144.131835938, 138.6266784668, 5838.0888671875} },
		{ lo = 2025, hi = 2049, team = nil, mon = "Demonic Soul", name = "Demonic Soul", quest = "HauntedQuest2", idx = 1, npc = {-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-9505.8720703125, 172.10482788086, 6158.9931640625} },
		{ lo = 2050, hi = 2074, team = nil, mon = "Posessed Mummy", name = "Posessed Mummy", quest = "HauntedQuest2", idx = 2, npc = {-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-9582.0224609375, 6.2515273094177, 6205.478515625} },
		{ lo = 2075, hi = 2099, team = nil, mon = "Peanut Scout", name = "Peanut Scout", quest = "NutsIslandQuest", idx = 1, npc = {-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-2143.2419433594, 47.721984863281, -10029.995117188} },
		{ lo = 2100, hi = 2124, team = nil, mon = "Peanut President", name = "Peanut President", quest = "NutsIslandQuest", idx = 2, npc = {-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-1859.3540039062, 38.103168487549, -10422.4296875} },
		{ lo = 2125, hi = 2149, team = nil, mon = "Ice Cream Chef", name = "Ice Cream Chef", quest = "IceCreamIslandQuest", idx = 1, npc = {-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-872.24658203125, 65.81957244873, -10919.95703125} },
		{ lo = 2150, hi = 2199, team = nil, mon = "Ice Cream Commander", name = "Ice Cream Commander", quest = "IceCreamIslandQuest", idx = 2, npc = {-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0}, mob = {-558.06103515625, 112.04895782471, -11290.774414062} },
		{ lo = 2200, hi = 2224, team = nil, mon = "Cookie Crafter", name = "Cookie Crafter", quest = "CakeQuest1", idx = 1, npc = {-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931}, mob = {-2374.13671875, 37.798263549805, -12125.30859375} },
		{ lo = 2225, hi = 2249, team = nil, mon = "Cake Guard", name = "Cake Guard", quest = "CakeQuest1", idx = 2, npc = {-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931}, mob = {-1598.3070068359, 43.773197174072, -12244.581054688} },
		{ lo = 2250, hi = 2274, team = nil, mon = "Baking Staff", name = "Baking Staff", quest = "CakeQuest2", idx = 1, npc = {-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446}, mob = {-1887.8099365234, 77.618507385254, -12998.350585938} },
		{ lo = 2275, hi = 2299, team = nil, mon = "Head Baker", name = "Head Baker", quest = "CakeQuest2", idx = 2, npc = {-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446}, mob = {-2216.1882324219, 82.884521484375, -12869.293945312} },
		{ lo = 2300, hi = 2324, team = nil, mon = "Cocoa Warrior", name = "Cocoa Warrior", quest = "ChocQuest1", idx = 1, npc = {233.22836303711, 29.876001358032, -12201.233398438}, mob = {-21.553283691406, 80.574996948242, -12352.387695313} },
		{ lo = 2325, hi = 2349, team = nil, mon = "Chocolate Bar Battler", name = "Chocolate Bar Battler", quest = "ChocQuest1", idx = 2, npc = {233.22836303711, 29.876001358032, -12201.233398438}, mob = {582.59057617188, 77.188095092773, -12463.162109375} },
		{ lo = 2350, hi = 2374, team = nil, mon = "Sweet Thief", name = "Sweet Thief", quest = "ChocQuest2", idx = 1, npc = {150.50663757324, 30.693693161011, -12774.502929688}, mob = {165.1884765625, 76.058853149414, -12600.836914062} },
		{ lo = 2375, hi = 2399, team = nil, mon = "Candy Rebel", name = "Candy Rebel", quest = "ChocQuest2", idx = 2, npc = {150.50663757324, 30.693693161011, -12774.502929688}, mob = {134.86563110352, 77.247680664062, -12876.547851562} },
		{ lo = 2400, hi = 2449, team = nil, mon = "Candy Pirate", name = "Candy Pirate", quest = "CandyQuest1", idx = 1, npc = {-1150.0400390625, 20.378934860229, -14446.334960938}, mob = {-1310.5003662109, 26.016523361206, -14562.404296875} },
		{ lo = 2450, hi = 2474, team = nil, mon = "Isle Outlaw", name = "Isle Outlaw", quest = "TikiQuest1", idx = 1, npc = {-16548.8164, 55.6059914, -172.8125, 0.213092566, 0, -0.977032006, 0, 1, 0, 0.977032006, 0, 0.213092566}, mob = {-16479.900390625, 226.6117401123, -300.31143188477} },
		{ lo = 2475, hi = 2499, team = nil, mon = "Island Boy", name = "Island Boy", quest = "TikiQuest1", idx = 2, npc = {-16548.8164, 55.6059914, -172.8125, 0.213092566, 0, -0.977032006, 0, 1, 0, 0.977032006, 0, 0.213092566}, mob = {-16849.396484375, 192.86505126953, -150.78532409668} },
		{ lo = 2500, hi = 2524, team = nil, mon = "Sun-kissed Warrior", name = "kissed Warrior", quest = "TikiQuest2", idx = 1, npc = {-16538, 55, 1049}, mob = {-16347, 64, 984} },
		{ lo = 2525, hi = 2550, team = nil, mon = "Isle Champion", name = "Isle Champion", quest = "TikiQuest2", idx = 2, npc = {-16541.0215, 57.3082275, 1051.46118, 0.0410757065, 0, -0.999156058, 0, 1, 0, 0.999156058, 0, 0.0410757065}, mob = {-16602.1015625, 130.38734436035, 1087.2456054688} },
		{ lo = 2551, hi = 2574, team = nil, mon = "Serpent Hunter", name = "Serpent Hunter", quest = "TikiQuest3", idx = 1, npc = {-16679.4785, 176.7473, 1474.3995}, mob = {-16679.4785, 176.7473, 1474.3995} },
		{ lo = 2575, hi = 2599, team = nil, mon = "Skull Slayer", name = "Skull Slayer", quest = "TikiQuest3", idx = 2, npc = {-16759.5898, 71.2837, 1595.3399}, mob = {-16759.5898, 71.2837, 1595.3399} },
		{ lo = 2600, hi = 2624, team = nil, mon = "Reef Bandit", name = "Reef Bandit", quest = "SubmergedQuest1", idx = 1, npc = {10882.264, -2086.322, 10034.226}, mob = {10736.6191, -2087.8439, 9338.4882} },
		{ lo = 2625, hi = 2649, team = nil, mon = "Coral Pirate", name = "Coral Pirate", quest = "SubmergedQuest1", idx = 2, npc = {10882.264, -2086.322, 10034.226}, mob = {10965.1025, -2158.8842, 9177.2597} },
		{ lo = 2650, hi = 2674, team = nil, mon = "Sea Chanter", name = "Sea Chanter", quest = "SubmergedQuest2", idx = 1, npc = {10882.264, -2086.322, 10034.226}, mob = {10621.0342, -2087.844, 10102.0332} },
		{ lo = 2675, hi = 2699, team = nil, mon = "Ocean Prophet", name = "Ocean Prophet", quest = "SubmergedQuest2", idx = 2, npc = {10882.264, -2086.322, 10034.226}, mob = {11056.1445, -2001.6717, 10117.4493} },
		{ lo = 2700, hi = 2724, team = nil, mon = "High Disciple", name = "High Disciple", quest = "SubmergedQuest3", idx = 1, npc = {9636.52441, -1992.19507, 9609.52832}, mob = {9828.087890625, -1940.9089355469, 9693.0634765625} },
		{ lo = 2725, hi = 2800, team = nil, mon = "Grand Devotee", name = "Grand Devotee", quest = "SubmergedQuest3", idx = 2, npc = {9636.52441, -1992.19507, 9609.52832}, mob = {9557.5849609375, -1928.0404052734, 9859.1826171875} },
	},
}
--==============================================================
-- State
--==============================================================
local State = {
    Running = true,
    AutoFarm = false,       -- Auto Farm Level: quest -> teleport -> kill -> repeat
    AutoNearest = false,    -- Auto Farm Nearest: kill the closest alive enemy
    AutoChest = false,      -- Auto Farm Chest: collect _ChestTagged chests
    AutoLevi = false,       -- Auto Leviathan: attack Leviathan segments when spawned
    AutoOpenGate = false,   -- Auto Leviathan helper: open the Frozen Dimension gate when found
    AutoCollectHeart = false, -- Auto Leviathan helper: move to a dropped Leviathan Heart
    SpyLabel = "-",         -- last InfoLeviathan result shown on the Sea tab
    BringMob = true,        -- magnet: pull same-name mobs to the anchor
    AutoHaki = true,        -- Buso + Ken
    AutoSkills = true,      -- fruit Z/X/C/V or basic Z/X
    AutoAttack = true,      -- left-click swings
    AutoEquip = true,       -- keep a tool equipped (named Weapon, else first in backpack)
    Weapon = "",            -- blank = first tool in the backpack
    BringRange = 260,       -- studs; mobs inside this radius get pulled to the anchor
    TeleportSpeed = 600,    -- studs per second for tween travel
    ToggleKey = "F",        -- keyboard key that toggles Auto Farm Level; "" = off
    Tick = 0.08,            -- seconds between movement/farm steps
    Anchor = nil,           -- Vector3 where mobs are being gathered
    TargetMon = nil,
    Status = "Idle",
    QuestLabel = "-",
    TargetLabel = "-",
}

local GENV = (getgenv and getgenv()) or _G
if type(GENV.BF_AutoGrind_Unload) == "function" then
    pcall(GENV.BF_AutoGrind_Unload)
end

local activeTween = nil
local antiIdleConn = nil
local inputConn = nil
local lastHaki = 0
local lastSkill = 0
local lastGateOpen = 0
local lastHeartScan = 0
local cachedHeart = nil
local LEVI_OFFSET = Vector3.new(0, 18, 0)
local skillIndex = 0
local SKILL_KEYS_FRUIT = { "Z", "X", "C", "V" }
local SKILL_KEYS_BASIC = { "Z", "X" }
local refreshers = {}       -- key -> function that repaints the widget bound to State[key]
local toggleHandlers = {}   -- key -> function that flips State[key] and applies side effects

--==============================================================
-- Character and movement helpers
--==============================================================
local function cframeFrom(args)
    return CFrame.new(table.unpack(args))
end

local function getRoot()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and root and hum.Health > 0 then
        return root, hum
    end
    return nil
end

local function cancelTween()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function moveCFrame(target)
    local root, hum = getRoot()
    if not root then return end
    if hum.Sit then hum.Sit = false end
    local dist = (target.Position - root.Position).Magnitude
    if dist <= 45 then
        cancelTween()
        root.CFrame = target
        return
    end
    cancelTween()
    local speed = math.max(State.TeleportSpeed, 1)
    activeTween = TweenService:Create(root, TweenInfo.new(dist / speed, Enum.EasingStyle.Linear), { CFrame = target })
    activeTween:Play()
end

local function currentLevel()
    local data = LocalPlayer:FindFirstChild("Data")
    return data and tonumber(data.Level.Value) or 0
end

local function currentTeam()
    -- Only the Lv 1-9 bracket depends on team; an unchosen team farms Bandits.
    return LocalPlayer.Team and LocalPlayer.Team.Name or "Pirates"
end

local function formatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    while true do
        local out
        s, out = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if out == 0 then break end
    end
    return s
end

--==============================================================
-- Game helpers
--==============================================================
local function baseName(name)
    return (string.gsub(name, "%s*%[Lv%.%s*%d+%]$", ""))
end

local function isAliveEnemy(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChild("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hrp ~= nil and hum.Health > 0
end

local function questFor(level, team)
    local list = QUESTS[WORLD]
    if not list then return nil end
    for _, cfg in ipairs(list) do
        if level >= cfg.lo and (cfg.hi == nil or level <= cfg.hi) then
            if cfg.team == nil or cfg.team == team then
                return cfg
            end
        end
    end
    return nil
end

local function questGui()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local main = playerGui and playerGui:FindFirstChild("Main")
    return main and main:FindFirstChild("Quest") or nil
end

local function isQuestActive()
    local q = questGui()
    return q ~= nil and q.Visible == true
end

local function questTitle()
    local q = questGui()
    if not q or not q.Visible then return "" end
    local ok, text = pcall(function()
        return q.Container.QuestTitle.Title.Text
    end)
    if ok and type(text) == "string" then
        return text
    end
    return ""
end

local function findTarget(mon, fromPos)
    local best, bestDist = nil, math.huge
    for _, model in ipairs(Enemies:GetChildren()) do
        if isAliveEnemy(model) and baseName(model.Name) == mon then
            local pos = model.HumanoidRootPart.Position
            local d = (pos - fromPos).Magnitude
            if d < bestDist then
                best, bestDist = model, d
            end
        end
    end
    return best
end

local function nearestEnemy(fromPos)
    local best, bestDist = nil, math.huge
    for _, model in ipairs(Enemies:GetChildren()) do
        if isAliveEnemy(model) then
            local d = (model.HumanoidRootPart.Position - fromPos).Magnitude
            if d < bestDist then
                best, bestDist = model, d
            end
        end
    end
    return best
end

local function chestPivot(chest)
    local pos = nil
    pcall(function()
        local pivot = chest:GetPivot()
        pos = pivot and pivot.Position
    end)
    if pos == nil then
        pcall(function() pos = chest.Position end)
    end
    return pos
end

local function chestUsable(chest)
    if not chest or not chest.Parent then return false end
    local disabled = false
    pcall(function() disabled = chest:GetAttribute("IsDisabled") == true end)
    if disabled then return false end
    return chestPivot(chest) ~= nil
end

local function findChest(fromPos)
    local best, bestDist = nil, math.huge
    local ok, tagged = pcall(function() return CollectionService:GetTagged(CHEST_TAG) end)
    if ok and type(tagged) == "table" then
        for _, chest in ipairs(tagged) do
            if chestUsable(chest) then
                local d = (chestPivot(chest) - fromPos).Magnitude
                if d < bestDist then
                    best, bestDist = chest, d
                end
            end
        end
    end
    return best
end

local function equipSelected()
    if not State.AutoEquip then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local wanted = State.Weapon
    if wanted ~= "" then
        if char:FindFirstChild(wanted) then return end
        local tool = LocalPlayer.Backpack:FindFirstChild(wanted)
        if tool and tool:IsA("Tool") then
            hum:EquipTool(tool)
            return
        end
        -- Named tool not in the backpack: fall through to auto-equip.
    end
    if not char:FindFirstChildOfClass("Tool") then
        local tool = LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
        if tool then
            hum:EquipTool(tool)
        end
    end
end

local function ensureHaki()
    if not State.AutoHaki or tick() - lastHaki < 1.5 then return end
    lastHaki = tick()
    local char = LocalPlayer.Character
    if not char then return end
    if not char:FindFirstChild("HasBuso") then
        pcall(function() CommF:InvokeServer("Buso") end)
    end
    pcall(function() CommE:FireServer("Ken", true) end)
end

local function attackClick()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(960, 540))
    end)
end

local function useSkills()
    if tick() - lastSkill < 0.35 then return end
    lastSkill = tick()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local keys = SKILL_KEYS_BASIC
    if tool.ToolTip == "Blox Fruit" then
        keys = SKILL_KEYS_FRUIT
    end
    skillIndex = (skillIndex % #keys) + 1
    local key = keys[skillIndex]
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

-- Leviathan is large and multi-part: fire every skill key of the held tool in
-- one step instead of cycling one key per tick. Same 0.35 s global cooldown.
local function useSkillBurst()
    if tick() - lastSkill < 0.35 then return end
    lastSkill = tick()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end
    local keys = SKILL_KEYS_BASIC
    if tool.ToolTip == "Blox Fruit" then
        keys = SKILL_KEYS_FRUIT
    end
    pcall(function()
        for _, key in ipairs(keys) do
            VirtualInputManager:SendKeyEvent(true, key, false, game)
            VirtualInputManager:SendKeyEvent(false, key, false, game)
        end
    end)
end

local function engage(target, mon, anchorPos, statusPrefix)
    local hrp = target.HumanoidRootPart
    local dest = hrp.CFrame * CFrame.new(0, 14, 0) * CFrame.Angles(0, math.rad(180), 0)
    State.Anchor = anchorPos
    State.TargetMon = mon
    State.TargetLabel = mon
    State.Status = ("%s %s"):format(statusPrefix, mon)
    equipSelected()
    ensureHaki()
    moveCFrame(dest)
    if State.AutoAttack then attackClick() end
    if State.AutoSkills then useSkills() end
end

--==============================================================
-- Farm engines
--==============================================================
local function farmStep()
    local root = getRoot()
    if not root then
        State.Status = "Waiting for character..."
        return
    end
    local cfg = questFor(currentLevel(), currentTeam())
    if not cfg then
        State.Anchor = nil
        State.TargetMon = nil
        State.QuestLabel = "-"
        State.TargetLabel = "-"
        State.Status = ("No quest data for level %d in this sea"):format(currentLevel())
        task.wait(1)
        return
    end

    local visible = isQuestActive()
    local title = questTitle()
    local onQuest = visible and string.find(title, cfg.name, 1, true) ~= nil

    if not onQuest then
        State.Anchor = nil
        State.TargetMon = nil
        State.QuestLabel = ("%s #%d"):format(cfg.quest, cfg.idx)
        State.TargetLabel = cfg.mon
        if visible then
            State.Status = "Abandoning wrong quest"
            pcall(function() CommF:InvokeServer("AbandonQuest") end)
            task.wait(0.25)
            return
        end
        local npc = cframeFrom(cfg.npc)
        local dist = (npc.Position - root.Position).Magnitude
        if dist <= 14 then
            cancelTween()
            State.Status = "Starting quest"
            pcall(function() CommF:InvokeServer("StartQuest", cfg.quest, cfg.idx) end)
            task.wait(0.6)
        else
            State.Status = ("Going to quest giver (%d studs)"):format(math.floor(dist))
            moveCFrame(npc)
        end
        return
    end

    State.QuestLabel = ("%s #%d"):format(cfg.quest, cfg.idx)
    State.TargetLabel = cfg.mon

    local target = findTarget(cfg.mon, root.Position)
    if not target then
        State.Anchor = nil
        State.TargetMon = nil
        State.Status = "No mobs nearby - going to spawn"
        local mobCF = cframeFrom(cfg.mob)
        if (mobCF.Position - root.Position).Magnitude > 25 then
            moveCFrame(mobCF)
        end
        task.wait(0.4)
        return
    end

    engage(target, cfg.mon, State.Anchor or root.Position, "Fighting")
end

local function nearestStep()
    local root = getRoot()
    if not root then
        State.Status = "Waiting for character..."
        return
    end
    local target = nearestEnemy(root.Position)
    if not target then
        State.Anchor = nil
        State.TargetMon = nil
        State.QuestLabel = "-"
        State.TargetLabel = "-"
        State.Status = "Nearest: no enemies found"
        task.wait(0.5)
        return
    end
    State.QuestLabel = "-"
    -- Anchor on the target's own position so the same-name pull converges
    -- instead of drifting upward over the target every tick.
    engage(target, baseName(target.Name), target.HumanoidRootPart.Position, "Nearest: fighting")
end

local function chestStep()
    local root = getRoot()
    if not root then
        State.Status = "Waiting for character..."
        return
    end
    State.Anchor = nil
    State.TargetMon = nil
    State.QuestLabel = "-"
    local chest = findChest(root.Position)
    if not chest then
        State.TargetLabel = "-"
        State.Status = "Chest: none available"
        task.wait(0.6)
        return
    end
    local pos = chestPivot(chest)
    State.TargetLabel = "Chest"
    State.Status = ("Chest: collecting (%d studs)"):format(math.floor((pos - root.Position).Magnitude))
    moveCFrame(CFrame.new(pos))
end

local LEVI_EXCLUDE_WORDS = { "Heart", "Scale", "Gate", "Boat" }

local function isLeviathanName(name)
    if type(name) ~= "string" then return false end
    if string.find(string.lower(name), "leviathan", 1, true) == nil then return false end
    local lower = string.lower(name)
    for _, word in ipairs(LEVI_EXCLUDE_WORDS) do
        if string.find(lower, string.lower(word), 1, true) then return false end
    end
    return true
end

local function leviathanHealth(model)
    local health = model:FindFirstChild("Health")
    if health and tonumber(health.Value) then
        return tonumber(health.Value)
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health end
    return 1 -- no health object exposed: treat as alive while the model exists
end

-- Every hittable part of one body: all *Segment* parts, then HumanoidRootPart,
-- then the first BasePart. A standalone Leviathan part is its own hitbox.
local function leviathanParts(model)
    local parts = {}
    if model:IsA("BasePart") then
        table.insert(parts, model)
        return parts
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and string.find(string.lower(d.Name), "segment", 1, true) then
            table.insert(parts, d)
        end
    end
    if #parts == 0 then
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then table.insert(parts, hrp) end
    end
    if #parts == 0 then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                table.insert(parts, d)
                break
            end
        end
    end
    return parts
end

-- Collect every hittable part of every alive Leviathan body in SeaBeasts,
-- Enemies and direct workspace models (head, tail, segments). Sorted nearest-first
-- so the closest part is hit and the next tick moves on as parts die or the body moves.
local function collectLeviathanTargets(fromPos)
    local targets = {}
    local seen = {}
    local function consider(inst)
        if not inst or seen[inst] then return end
        seen[inst] = true
        if not inst.Parent or not isLeviathanName(inst.Name) then return end
        local health, parts
        if inst:IsA("BasePart") then
            health = 1
            parts = { inst }
        else
            health = leviathanHealth(inst)
            parts = leviathanParts(inst)
        end
        if health <= 0 then return end
        for _, part in ipairs(parts) do
            table.insert(targets, {
                model = inst,
                part = part,
                health = health,
                dist = (part.Position - fromPos).Magnitude,
            })
        end
    end

    local function scanContainer(container, depth)
        if not container or depth > 4 then return end
        local ok, children = pcall(function() return container:GetChildren() end)
        if not ok or not children then return end
        for _, child in ipairs(children) do
            if child:IsA("Folder") then
                scanContainer(child, depth + 1)
            else
                consider(child)
            end
        end
    end

    for _, containerName in ipairs({ "SeaBeasts", "Enemies" }) do
        scanContainer(workspace:FindFirstChild(containerName), 0)
    end

    local okWs, wsChildren = pcall(function() return workspace:GetChildren() end)
    if okWs and wsChildren then
        for _, child in ipairs(wsChildren) do
            if child:IsA("Model") or child:IsA("BasePart") then consider(child) end
        end
    end

    table.sort(targets, function(a, b)
        if a.dist == b.dist then
            return a.health < b.health
        end
        return a.dist < b.dist
    end)
    return targets
end

local function findLeviathanHeart()
    local ok, descendants = pcall(function() return workspace:GetDescendants() end)
    if not ok or not descendants then return nil end
    for _, d in ipairs(descendants) do
        if d.Parent and d:IsA("BasePart") then
            local name = string.lower(d.Name)
            if string.find(name, "leviathan", 1, true) and string.find(name, "heart", 1, true) then
                return d
            end
        end
    end
    return nil
end

local function leviathanStep()
    local root = getRoot()
    if not root then
        State.Status = "Waiting for character..."
        return
    end
    State.QuestLabel = "-"
    State.Anchor = nil
    State.TargetMon = nil
    local strikes = collectLeviathanTargets(root.Position)
    local best = strikes[1]
    if best then
        local bodies = {}
        local totalHp = 0
        for _, strike in ipairs(strikes) do
            if not bodies[strike.model] then
                bodies[strike.model] = true
                totalHp += strike.health
            end
        end
        local bodyCount = 0
        for _ in pairs(bodies) do bodyCount += 1 end
        State.TargetLabel = "Leviathan"
        State.Status = ("Leviathan: attacking %d part(s) / %d body(ies) (HP %s)"):format(#strikes, bodyCount, formatNumber(totalHp))
        equipSelected()
        ensureHaki()
        moveCFrame(CFrame.new(best.part.Position + LEVI_OFFSET))
        if State.AutoAttack then attackClick() end
        if State.AutoSkills then useSkillBurst() end
        return
    end
    State.TargetLabel = "-"
    if State.AutoCollectHeart then
        if tick() - lastHeartScan >= 1 then
            lastHeartScan = tick()
            cachedHeart = findLeviathanHeart()
        end
        local heart = cachedHeart
        if heart and heart.Parent then
            State.TargetLabel = "Leviathan Heart"
            State.Status = "Leviathan: moving to the Leviathan Heart"
            moveCFrame(CFrame.new(heart.Position))
            return
        end
    end
    if State.AutoOpenGate then
        local map = workspace:FindFirstChild("Map")
        local gate = map and map:FindFirstChild("LeviathanGate")
        if gate and gate.CFrame then
            State.Status = "Leviathan: opening Frozen Dimension gate"
            local gateCF = gate.CFrame
            if (gateCF.Position - root.Position).Magnitude <= 20 then
                cancelTween()
                if tick() - lastGateOpen >= 2 then
                    lastGateOpen = tick()
                    pcall(function() CommF:InvokeServer("OpenLeviathanGate") end)
                end
            else
                moveCFrame(gateCF)
            end
            return
        end
    end
    State.Status = "Leviathan: waiting for spawn"
    task.wait(0.4)
end

local function magnetStep()
    local anchor = State.Anchor
    if not anchor or not State.BringMob then return end
    if not (State.AutoFarm or State.AutoNearest) then return end
    local root = getRoot()
    if not root then return end
    local mon = State.TargetMon
    if not mon then return end
    local anchorCF = CFrame.new(anchor)
    local pulled = 0
    for _, enemy in ipairs(Enemies:GetChildren()) do
        if pulled >= 40 then break end
        if isAliveEnemy(enemy) and baseName(enemy.Name) == mon then
            local hrp = enemy.HumanoidRootPart
            if (hrp.Position - root.Position).Magnitude <= State.BringRange then
                pulled += 1
                if hrp.Size.X < 40 then
                    pcall(function() hrp.Size = Vector3.new(45, 45, 45) end)
                end
                hrp.CanCollide = false
                if (anchor - hrp.Position).Magnitude > 3 then
                    hrp.CFrame = anchorCF
                end
                pcall(function() enemy.Humanoid:ChangeState(14) end)
            end
        end
    end
    if pulled > 0 then
        pcall(function() sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge) end)
    end
end

--==============================================================
-- Controls: stop, toggles, travel, server hop
--==============================================================
local function refreshToggles()
    for _, refresh in pairs(refreshers) do refresh() end
end

local function fireToggle(key)
    local handler = toggleHandlers[key]
    if handler then handler() end
end

local function stopFarm()
    State.AutoFarm = false
    State.Anchor = nil
    State.TargetMon = nil
    State.Status = "Stopped"
    cancelTween()
end

local function stopAll()
    State.AutoFarm = false
    State.AutoNearest = false
    State.AutoChest = false
    State.AutoLevi = false
    State.Anchor = nil
    State.TargetMon = nil
    State.Status = "Stopped"
    cancelTween()
    refreshToggles()
end

local function normalizeKey(text)
    local trimmed = (string.gsub(string.gsub(text or "", "^%s+", ""), "%s+$", ""))
    if trimmed == "" then return "" end
    local upper = string.upper(trimmed)
    local ok, keyCode = pcall(function() return Enum.KeyCode[upper] end)
    if ok and keyCode ~= nil then return upper end
    return nil
end

local function travelToSea(sea)
    local command = TRAVEL_COMMANDS[sea]
    if not command then return end
    stopAll()
    State.Status = "Travelling to " .. SEA_NAMES[sea] .. "..."
    task.spawn(function()
        local ok, err = pcall(function()
            CommF:InvokeServer(command)
        end)
        if not ok then
            State.Status = "Travel failed: " .. tostring(err)
        end
    end)
end

local function teleportToQuestGiver()
    local root = getRoot()
    if not root then return end
    local cfg = questFor(currentLevel(), currentTeam())
    if not cfg then
        State.Status = ("No quest giver for level %d in this sea"):format(currentLevel())
        return
    end
    cancelTween()
    root.CFrame = cframeFrom(cfg.npc)
    State.Status = "Teleported to quest giver"
end

local function serverHop()
    State.Status = "Hopping servers..."
    task.spawn(function()
        local ok, err = pcall(function()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
            local decoded = HttpService:JSONDecode(game:HttpGet(url))
            local currentJob = game.JobId
            for _, srv in ipairs(decoded.data or {}) do
                if srv.id ~= currentJob and tonumber(srv.playing) < tonumber(srv.maxPlayers) then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                    return
                end
            end
            State.Status = "Server hop: no open server found"
        end)
        if not ok then
            State.Status = "Server hop failed: " .. tostring(err)
        end
    end)
end

local function queryLeviathanSpy(mode)
    local pending = (mode == "2") and "Bribing Leviathan spy (6,000 fragments)..." or "Checking Leviathan spy..."
    State.Status = pending
    task.spawn(function()
        local ok, res = pcall(function()
            return CommF:InvokeServer("InfoLeviathan", mode)
        end)
        if ok then
            local text = tostring(res or "")
            if text == "" then
                text = (mode == "2") and "bribe sent" or "no data"
            end
            State.SpyLabel = text
            State.Status = "Leviathan spy status: " .. text
        else
            State.Status = "Leviathan spy request failed: " .. tostring(res)
        end
    end)
end

--==============================================================
-- GUI
--==============================================================
local THEME = {
    bg = Color3.fromRGB(15, 16, 22),
    panel = Color3.fromRGB(23, 25, 35),
    row = Color3.fromRGB(27, 29, 41),
    stroke = Color3.fromRGB(48, 51, 70),
    accent = Color3.fromRGB(228, 62, 68),
    track = Color3.fromRGB(52, 55, 74),
    text = Color3.fromRGB(234, 236, 244),
    muted = Color3.fromRGB(122, 128, 158),
    green = Color3.fromRGB(62, 196, 118),
    blue = Color3.fromRGB(56, 96, 170),
    red = Color3.fromRGB(158, 48, 60),
}

local uiRefs = {}

local function buildGui()
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local previous = parent:FindFirstChild("BF_AutoGrind")
    if previous then previous:Destroy() end

    local WIDTH, HEADER_H, TABS_H, BODY_H = 424, 40, 36, 376

    local gui = Instance.new("ScreenGui")
    gui.Name = "BF_AutoGrind"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.BackgroundColor3 = THEME.bg
    main.BorderSizePixel = 0
    main.Position = UDim2.fromOffset(24, 24)
    main.Size = UDim2.fromOffset(WIDTH, HEADER_H + TABS_H + BODY_H)
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", main)
    stroke.Color = THEME.stroke
    stroke.Thickness = 1

    -- Header
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.BackgroundTransparency = 1
    header.Size = UDim2.new(1, 0, 0, HEADER_H)
    header.Parent = main

    local accentBar = Instance.new("Frame")
    accentBar.Name = "Accent"
    accentBar.BackgroundColor3 = THEME.accent
    accentBar.BorderSizePixel = 0
    accentBar.Position = UDim2.fromOffset(14, 12)
    accentBar.Size = UDim2.fromOffset(4, 16)
    accentBar.Parent = header
    Instance.new("UICorner", accentBar).CornerRadius = UDim.new(1, 0)

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(26, 0)
    title.Size = UDim2.new(1, -120, 1, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = THEME.text
    title.Text = "AutoGrind Hub"
    title.Parent = header

    local version = Instance.new("TextLabel")
    version.Name = "Version"
    version.BackgroundTransparency = 1
    version.AnchorPoint = Vector2.new(1, 0.5)
    version.Position = UDim2.new(1, -66, 0.5, 0)
    version.Size = UDim2.fromOffset(64, 16)
    version.Font = Enum.Font.GothamMedium
    version.TextSize = 11
    version.TextXAlignment = Enum.TextXAlignment.Right
    version.TextColor3 = THEME.muted
    version.Text = "v" .. SCRIPT_VERSION
    version.Parent = header

    local function headerButton(text, xOffset, onClick)
        local btn = Instance.new("TextButton")
        btn.BackgroundColor3 = Color3.fromRGB(34, 36, 50)
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = true
        btn.Position = UDim2.new(1, xOffset, 0.5, -11)
        btn.Size = UDim2.fromOffset(24, 22)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.TextColor3 = THEME.text
        btn.Text = text
        btn.Parent = header
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        btn.Activated:Connect(onClick)
        return btn
    end

    local minimizeBtn = headerButton("-", -60, function() end)
    headerButton("X", -32, function()
        if type(GENV.BF_AutoGrind_Unload) == "function" then
            GENV.BF_AutoGrind_Unload()
        end
    end)

    -- Tab bar
    local tabBar = Instance.new("Frame")
    tabBar.Name = "Tabs"
    tabBar.BackgroundTransparency = 1
    tabBar.Position = UDim2.fromOffset(0, HEADER_H)
    tabBar.Size = UDim2.new(1, 0, 0, TABS_H)
    tabBar.Parent = main

    local divider = Instance.new("Frame")
    divider.Name = "Divider"
    divider.BackgroundColor3 = THEME.stroke
    divider.BorderSizePixel = 0
    divider.Position = UDim2.new(0, 12, 1, -1)
    divider.Size = UDim2.new(1, -24, 0, 1)
    divider.Parent = tabBar

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.BackgroundTransparency = 1
    content.Position = UDim2.fromOffset(0, HEADER_H + TABS_H)
    content.Size = UDim2.new(1, 0, 0, BODY_H)
    content.Parent = main

    local TABS = { "Main", "Farm", "Sea", "Teleport", "Settings" }
    local pages = {}
    local tabButtons = {}

    local function selectTab(name)
        for tabName, page in pairs(pages) do
            page.Visible = (tabName == name)
        end
        for tabName, btn in pairs(tabButtons) do
            local active = (tabName == name)
            btn.BackgroundColor3 = active and THEME.accent or THEME.panel
            btn.TextColor3 = active and Color3.fromRGB(250, 250, 252) or THEME.muted
        end
    end

    for index, name in ipairs(TABS) do
        local btn = Instance.new("TextButton")
        btn.Name = "Tab_" .. name
        btn.BackgroundColor3 = THEME.panel
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Position = UDim2.fromOffset(12 + (index - 1) * 80, 4)
        btn.Size = UDim2.fromOffset(76, 28)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.TextColor3 = THEME.muted
        btn.Text = name
        btn.Parent = tabBar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        btn.Activated:Connect(function() selectTab(name) end)
        tabButtons[name] = btn

        local page = Instance.new("Frame")
        page.Name = "Page_" .. name
        page.BackgroundTransparency = 1
        page.Size = UDim2.new(1, 0, 1, 0)
        page.Visible = false
        page.Parent = content
        pages[name] = page
    end

    -- Widget builders
    local function addSection(page, y, text)
        local lbl = Instance.new("TextLabel")
        lbl.Name = "Section_" .. text
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.fromOffset(14, y + 4)
        lbl.Size = UDim2.new(1, -28, 0, 18)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = THEME.muted
        lbl.Text = string.upper(text)
        lbl.Parent = page
        return y + 24
    end

    local function addStatLine(page, y, initial)
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.fromOffset(14, y)
        lbl.Size = UDim2.new(1, -28, 0, 18)
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.TextColor3 = Color3.fromRGB(190, 194, 214)
        lbl.Text = initial
        lbl.Parent = page
        return lbl
    end

    local function addToggle(page, y, labelText, key)
        local row = Instance.new("TextButton")
        row.Name = "Toggle_" .. key
        row.BackgroundColor3 = THEME.row
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Position = UDim2.fromOffset(12, y)
        row.Size = UDim2.new(1, -24, 0, 30)
        row.Text = ""
        row.Parent = page
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Position = UDim2.fromOffset(10, 0)
        label.Size = UDim2.new(1, -60, 1, 0)
        label.Font = Enum.Font.GothamMedium
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextColor3 = THEME.text
        label.Text = labelText
        label.Parent = row

        local track = Instance.new("Frame")
        track.Name = "Track"
        track.AnchorPoint = Vector2.new(1, 0.5)
        track.Position = UDim2.new(1, -8, 0.5, 0)
        track.Size = UDim2.fromOffset(38, 20)
        track.BorderSizePixel = 0
        track.Parent = row
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Name = "Knob"
        knob.AnchorPoint = Vector2.new(0, 0.5)
        knob.Position = UDim2.new(0, 2, 0.5, 0)
        knob.Size = UDim2.fromOffset(16, 16)
        knob.BorderSizePixel = 0
        knob.Parent = track
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local function refresh()
            local on = State[key] == true
            track.BackgroundColor3 = on and THEME.green or THEME.track
            knob.BackgroundColor3 = Color3.fromRGB(244, 245, 250)
            knob.Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
        end
        refreshers[key] = refresh

        toggleHandlers[key] = function()
            local newValue = not State[key]
            if key == "AutoFarm" then
                if newValue then
                    State.AutoFarm = true
                    State.AutoNearest = false
                    State.AutoChest = false
                    State.AutoLevi = false
                    State.Status = "Starting..."
                else
                    stopFarm()
                end
            elseif key == "AutoNearest" then
                if newValue then
                    State.AutoNearest = true
                    State.AutoFarm = false
                    State.AutoChest = false
                    State.AutoLevi = false
                    State.Anchor = nil
                    State.Status = "Nearest: starting..."
                else
                    State.AutoNearest = false
                    State.Anchor = nil
                    State.TargetMon = nil
                    State.Status = "Stopped"
                end
            elseif key == "AutoChest" then
                if newValue then
                    State.AutoChest = true
                    State.AutoFarm = false
                    State.AutoNearest = false
                    State.AutoLevi = false
                    State.Status = "Chest: starting..."
                else
                    State.AutoChest = false
                    State.Status = "Stopped"
                end
            elseif key == "AutoLevi" then
                if newValue then
                    State.AutoLevi = true
                    State.AutoFarm = false
                    State.AutoNearest = false
                    State.AutoChest = false
                    State.Anchor = nil
                    State.TargetMon = nil
                    State.Status = "Leviathan: starting..."
                else
                    State.AutoLevi = false
                    State.Status = "Stopped"
                end
            else
                State[key] = newValue
            end
            refreshToggles()
        end

        row.Activated:Connect(function() fireToggle(key) end)
        refresh()
        return y + 34
    end

    local function addTextbox(page, y, name, placeholder, initial, onSubmit)
        local box = Instance.new("TextBox")
        box.Name = name
        box.BackgroundColor3 = THEME.row
        box.BorderSizePixel = 0
        box.Position = UDim2.fromOffset(12, y)
        box.Size = UDim2.new(1, -24, 0, 32)
        box.Font = Enum.Font.GothamMedium
        box.TextSize = 12
        box.TextColor3 = THEME.text
        box.PlaceholderColor3 = Color3.fromRGB(104, 108, 136)
        box.PlaceholderText = placeholder
        box.Text = initial
        box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.Parent = page
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
        local padding = Instance.new("UIPadding", box)
        padding.PaddingLeft = UDim.new(0, 10)
        box.FocusLost:Connect(function()
            local applied = onSubmit(box.Text)
            if type(applied) == "string" then
                box.Text = applied
            end
        end)
        return y + 38
    end

    local function addButton(page, x, y, width, text, color, onClick)
        local btn = Instance.new("TextButton")
        btn.Name = "Button_" .. text
        btn.BackgroundColor3 = color
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = true
        btn.Position = UDim2.fromOffset(x, y)
        btn.Size = UDim2.fromOffset(width, 32)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.TextColor3 = Color3.fromRGB(250, 250, 252)
        btn.Text = text
        btn.Parent = page
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        btn.Activated:Connect(onClick)
        return btn
    end

    local function addSlider(page, y, labelText, key, minValue, maxValue, stepSize, unit)
        local row = Instance.new("Frame")
        row.Name = "Slider_" .. key
        row.BackgroundColor3 = THEME.row
        row.BorderSizePixel = 0
        row.Position = UDim2.fromOffset(12, y)
        row.Size = UDim2.new(1, -24, 0, 46)
        row.Parent = page
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.fromOffset(10, 4)
        lbl.Size = UDim2.new(1, -110, 0, 16)
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextColor3 = THEME.text
        lbl.Text = labelText
        lbl.Parent = row

        local valueLbl = Instance.new("TextLabel")
        valueLbl.Name = "Value"
        valueLbl.BackgroundTransparency = 1
        valueLbl.AnchorPoint = Vector2.new(1, 0)
        valueLbl.Position = UDim2.new(1, -10, 0, 4)
        valueLbl.Size = UDim2.fromOffset(96, 16)
        valueLbl.Font = Enum.Font.GothamBold
        valueLbl.TextSize = 12
        valueLbl.TextXAlignment = Enum.TextXAlignment.Right
        valueLbl.TextColor3 = THEME.accent
        valueLbl.Parent = row

        local track = Instance.new("Frame")
        track.Name = "Track"
        track.BackgroundColor3 = THEME.track
        track.BorderSizePixel = 0
        track.Position = UDim2.fromOffset(10, 28)
        track.Size = UDim2.new(1, -20, 0, 8)
        track.Parent = row
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.BackgroundColor3 = THEME.accent
        fill.BorderSizePixel = 0
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.Parent = track
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Name = "Knob"
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Size = UDim2.fromOffset(14, 14)
        knob.BorderSizePixel = 0
        knob.BackgroundColor3 = Color3.fromRGB(244, 245, 250)
        knob.Parent = track
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local function quantize(raw)
            local clamped = math.clamp(raw, minValue, maxValue)
            local steps = math.floor((clamped - minValue) / stepSize + 0.5)
            return minValue + steps * stepSize
        end

        local function setValue(value)
            local v = quantize(value)
            State[key] = v
            local frac = (v - minValue) / (maxValue - minValue)
            valueLbl.Text = ("%d%s"):format(math.floor(v + 0.5), unit)
            fill.Size = UDim2.new(frac, 0, 1, 0)
            knob.Position = UDim2.new(frac, 0, 0.5, 0)
        end

        local function valueFromInput(input)
            local absX = track.AbsolutePosition and track.AbsolutePosition.X or 0
            local sizeX = track.AbsoluteSize and track.AbsoluteSize.X or 0
            if sizeX <= 0 then return nil end
            local frac = math.clamp((input.Position.X - absX) / sizeX, 0, 1)
            return minValue + (maxValue - minValue) * frac
        end

        local dragging = false
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                local raw = valueFromInput(input)
                if raw then
                    setValue(raw)
                    dragging = true
                end
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local raw = valueFromInput(input)
                if raw then setValue(raw) end
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        refreshers["slider:" .. key] = function() setValue(State[key]) end
        setValue(State[key])
        return y + 50
    end

    -- Page: Main
    local mainPage = pages["Main"]
    local y = 6
    y = addSection(mainPage, y, "Status")
    uiRefs.stats = addStatLine(mainPage, y, "Level -   Beli -   Fragments -")
    y += 19
    uiRefs.quest = addStatLine(mainPage, y, "Quest -   Target -")
    y += 19
    uiRefs.status = addStatLine(mainPage, y, "Status: Idle")
    y += 27
    y = addSection(mainPage, y, "Farm")
    y = addToggle(mainPage, y, "Auto Farm Level", "AutoFarm")
    y = addToggle(mainPage, y, "Bring Mob", "BringMob")
    y = addToggle(mainPage, y, "Auto Haki", "AutoHaki")
    y = addToggle(mainPage, y, "Auto Skills", "AutoSkills")
    y = addToggle(mainPage, y, "Auto Attack", "AutoAttack")
    y += 8
    addButton(mainPage, 12, y, 194, "Stop", THEME.red, stopAll)
    addButton(mainPage, 218, y, 194, "Server Hop", THEME.blue, serverHop)

    -- Page: Farm
    local farmPage = pages["Farm"]
    y = 6
    y = addSection(farmPage, y, "Farming")
    y = addToggle(farmPage, y, "Auto Farm Nearest", "AutoNearest")
    y = addToggle(farmPage, y, "Auto Farm Chest", "AutoChest")
    y = addToggle(farmPage, y, "Auto Equip", "AutoEquip")
    y = addSection(farmPage, y, "Tuning")
    y = addSlider(farmPage, y, "Bring Mob Range", "BringRange", 100, 600, 10, " studs")
    y = addSlider(farmPage, y, "Teleport Speed", "TeleportSpeed", 200, 1500, 50, " studs/s")
    y = addSection(farmPage, y, "Weapon")
    addTextbox(farmPage, y, "WeaponBox", "Exact tool name (blank = first in backpack)", State.Weapon, function(text)
        local trimmed = (string.gsub(string.gsub(text, "^%s+", ""), "%s+$", ""))
        State.Weapon = trimmed
        return trimmed
    end)

    -- Page: Sea
    local seaPage = pages["Sea"]
    y = 6
    y = addSection(seaPage, y, "Leviathan")
    y = addToggle(seaPage, y, "Auto Leviathan", "AutoLevi")
    y = addToggle(seaPage, y, "Auto Open Leviathan Gate", "AutoOpenGate")
    y = addToggle(seaPage, y, "Auto Collect Heart", "AutoCollectHeart")
    uiRefs.spy = addStatLine(seaPage, y, "Spy status: -")
    y += 26
    addButton(seaPage, 12, y, 194, "Check Spy Status", THEME.blue, function() queryLeviathanSpy("1") end)
    addButton(seaPage, 218, y, 194, "Bribe Spy (6,000)", THEME.row, function() queryLeviathanSpy("2") end)
    y += 44
    local leviHint = addStatLine(seaPage, y, "Third Sea / Frozen Dimension. Heart drop needs the Beast Hunter boat.")
    leviHint.TextColor3 = THEME.muted

    -- Page: Teleport
    local teleportPage = pages["Teleport"]
    y = 6
    y = addSection(teleportPage, y, "Seas")
    addButton(teleportPage, 12, y, 400, "First Sea  (Lv 1+)", THEME.blue, function() travelToSea(1) end)
    y += 38
    addButton(teleportPage, 12, y, 400, "Second Sea  (Lv 700+)", THEME.blue, function() travelToSea(2) end)
    y += 38
    addButton(teleportPage, 12, y, 400, "Third Sea  (Lv 1500+)", THEME.blue, function() travelToSea(3) end)
    y += 44
    y = addSection(teleportPage, y, "Utility")
    addButton(teleportPage, 12, y, 400, "Teleport to Quest Giver", THEME.row, teleportToQuestGiver)
    y += 38
    local travelHint = addStatLine(teleportPage, y, "Sea travel uses the in-game unlock rules.")
    travelHint.TextColor3 = THEME.muted

    -- Page: Settings
    local settingsPage = pages["Settings"]
    y = 6
    y = addSection(settingsPage, y, "Keybinds")
    y = addTextbox(settingsPage, y, "ToggleKeyBox", "Toggle key (blank = off), e.g. F", State.ToggleKey, function(text)
        local normalized = normalizeKey(text)
        if normalized == nil then
            return State.ToggleKey
        end
        State.ToggleKey = normalized
        return normalized
    end)
    local keyHint = addStatLine(settingsPage, y, "Press the key to toggle Auto Farm Level.")
    keyHint.TextColor3 = THEME.muted
    y += 26
    y = addSection(settingsPage, y, "Script")
    addStatLine(settingsPage, y, ("AutoGrind Hub v%s  |  original build"):format(SCRIPT_VERSION))
    y += 26
    addButton(settingsPage, 12, y, 400, "Unload Script", THEME.red, function()
        if type(GENV.BF_AutoGrind_Unload) == "function" then
            GENV.BF_AutoGrind_Unload()
        end
    end)

    selectTab("Main")

    local totalHeight = HEADER_H + TABS_H + BODY_H
    local minimized = false
    minimizeBtn.Activated:Connect(function()
        minimized = not minimized
        content.Visible = not minimized
        tabBar.Visible = not minimized
        main.Size = UDim2.fromOffset(WIDTH, minimized and HEADER_H or totalHeight)
        minimizeBtn.Text = minimized and "+" or "-"
    end)

    local dragging, dragStart, startPos = false, nil, nil
    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end
    header.InputBegan:Connect(beginDrag)
    title.InputBegan:Connect(beginDrag)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    return gui
end

--==============================================================
-- Init
--==============================================================
buildGui()

inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local key = State.ToggleKey
    if key == "" then return end
    local ok, keyCode = pcall(function() return Enum.KeyCode[key] end)
    if ok and keyCode ~= nil and input.KeyCode == keyCode then
        fireToggle("AutoFarm")
    end
end)

antiIdleConn = LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(960, 540))
    end)
end)

GENV.BF_AutoGrind_Unload = function()
    State.Running = false
    State.AutoFarm = false
    State.AutoNearest = false
    State.AutoChest = false
    State.AutoLevi = false
    State.Anchor = nil
    cancelTween()
    if antiIdleConn then
        pcall(function() antiIdleConn:Disconnect() end)
        antiIdleConn = nil
    end
    if inputConn then
        pcall(function() inputConn:Disconnect() end)
        inputConn = nil
    end
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local gui = parent:FindFirstChild("BF_AutoGrind")
    if gui then gui:Destroy() end
end

task.spawn(function()
    while State.Running do
        if State.AutoFarm then
            local ok, err = pcall(farmStep)
            if not ok then State.Status = "Error: " .. tostring(err) end
        elseif State.AutoNearest then
            local ok, err = pcall(nearestStep)
            if not ok then State.Status = "Error: " .. tostring(err) end
        elseif State.AutoChest then
            local ok, err = pcall(chestStep)
            if not ok then State.Status = "Error: " .. tostring(err) end
        elseif State.AutoLevi then
            local ok, err = pcall(leviathanStep)
            if not ok then State.Status = "Error: " .. tostring(err) end
        end
        task.wait(State.Tick)
    end
end)

task.spawn(function()
    while State.Running do
        if State.AutoFarm or State.AutoNearest then
            pcall(magnetStep)
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while State.Running do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            local level = data and data:FindFirstChild("Level") and data.Level.Value or 0
            local beli = data and data:FindFirstChild("Beli") and data.Beli.Value or 0
            local frags = data and data:FindFirstChild("Fragments") and data.Fragments.Value or 0
            if uiRefs.stats then
                uiRefs.stats.Text = ("Level %s   Beli %s   Fragments %s"):format(formatNumber(level), formatNumber(beli), formatNumber(frags))
            end
            if uiRefs.quest then
                uiRefs.quest.Text = ("Quest %s   Target %s"):format(State.QuestLabel, State.TargetLabel)
            end
            if uiRefs.status then
                uiRefs.status.Text = "Status: " .. State.Status
            end
            if uiRefs.spy then
                uiRefs.spy.Text = "Spy status: " .. State.SpyLabel
            end
        end)
        if State.AutoFarm and State.AutoHaki then
            pcall(ensureHaki)
        end
        task.wait(0.35)
    end
end)
