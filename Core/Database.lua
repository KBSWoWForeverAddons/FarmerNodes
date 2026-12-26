local AddonName, FarmerNodes = ...
local Database = FarmerNodes:NewModule("Database", "AceEvent-3.0")

-- Category definitions
FarmerNodes.Categories = {
	["Herb Gathering"] = "Herb Gathering",
	["Mining"] = "Mining",
	["Fishing"] = "Fishing",
	["Extract Gas"] = "Extract Gas",
	["Treasure"] = "Treasure",
}

-- Node names -> IDs mapping
FarmerNodes.NodeIDs = {
	["Fishing"] = {
		["Floating Wreckage"] = 101,
		["Floating Debris"] = 103,
		["Firefin Snapper School"] = 105,
		["Greater Sagefish School"] = 106,
		["Oily Blackmouth School"] = 107,
		["Sagefish School"] = 108,
		["School of Deviate Fish"] = 109,
		["Stonescale Eel Swarm"] = 110,
		["Highland Mixed School"] = 112,
		["Pure Water"] = 113,
		["Bluefish School"] = 114,
		["Feltail School"] = 115,
		["Brackish Mixed School"] = 115,
		["Mudfish School"] = 116,
		["School of Darter"] = 117,
		["Sporefish School"] = 118,
		["Steam Pump Flotsam"] = 119,
		["School of Tastyfish"] = 120,
		["Schooner Wreckage"] = 133,
		["Waterlogged Wreckage Pool"] = 134,
		["Bloodsail Wreckage Pool"] = 135,
		["Mixed Ocean School"] = 136,
	},
	["Mining"] = {
		["Copper Vein"] = 201,
		["Tin Vein"] = 202,
		["Iron Deposit"] = 203,
		["Silver Vein"] = 204,
		["Gold Vein"] = 205,
		["Mithril Deposit"] = 206,
		["Ooze Covered Mithril Deposit"] = 207,
		["Truesilver Deposit"] = 208,
		["Ooze Covered Silver Vein"] = 209,
		["Ooze Covered Gold Vein"] = 210,
		["Ooze Covered Truesilver Deposit"] = 211,
		["Ooze Covered Rich Thorium Vein"] = 212,
		["Ooze Covered Thorium Vein"] = 213,
		["Small Thorium Vein"] = 214,
		["Rich Thorium Vein"] = 215,
		["Dark Iron Deposit"] = 217,
		["Lesser Bloodstone Deposit"] = 218,
		["Incendicite Mineral Vein"] = 219,
		["Indurium Mineral Vein"] = 220,
		["Fel Iron Deposit"] = 221,
		["Adamantite Deposit"] = 222,
		["Rich Adamantite Deposit"] = 223,
		["Khorium Vein"] = 224,
		["Large Obsidian Chunk"] = 225,
		["Small Obsidian Chunk"] = 226,
		["Nethercite Deposit"] = 227,
		["Heavy Thorium Vein"] = 4201,
		["Chunk of Amber"] = 4210,
		["Large Chunk of Amber"] = 4211,
		["Cold Iron Deposit"] = 4212,
		["Fool's Gold Vein"] = 4213,
		["Starsilver Vein"] = 4214,
		["Greater Moonstone Formation"] = 4215,
	},
	["Extract Gas"] = {
		["Windy Cloud"] = 301,
		["Swamp Gas"] = 302,
		["Arcane Vortex"] = 303,
		["Felmist"] = 304,
		["Steam Cloud"] = 305,
		["Cinder Cloud"] = 306,
		["Arctic Cloud"] = 307,
	},
	["Herb Gathering"] = {
		["Peacebloom"] = 401,
		["Silverleaf"] = 402,
		["Earthroot"] = 403,
		["Mageroyal"] = 404,
		["Briarthorn"] = 405,
		["Stranglekelp"] = 407,
		["Bruiseweed"] = 408,
		["Wild Steelbloom"] = 409,
		["Grave Moss"] = 410,
		["Kingsblood"] = 411,
		["Liferoot"] = 412,
		["Fadeleaf"] = 413,
		["Goldthorn"] = 414,
		["Khadgar's Whisker"] = 415,
		["Wintersbite"] = 416,
		["Firebloom"] = 417,
		["Purple Lotus"] = 418,
		["Arthas' Tears"] = 420,
		["Sungrass"] = 421,
		["Blindweed"] = 422,
		["Ghost Mushroom"] = 423,
		["Gromsblood"] = 424,
		["Golden Sansam"] = 425,
		["Dreamfoil"] = 426,
		["Mountain Silversage"] = 427,
		["Plaguebloom"] = 428,
		["Icecap"] = 429,
		["Black Lotus"] = 431,
		["Felweed"] = 432,
		["Dreaming Glory"] = 433,
		["Terocone"] = 434,
		["Ancient Lichen"] = 435,
		["Bloodthistle"] = 436,
		["Mana Thistle"] = 437,
		["Netherbloom"] = 438,
		["Nightmare Vine"] = 439,
		["Ragveil"] = 440,
		["Flame Cap"] = 441,
		["Netherdust Bush"] = 442,
		["Demonsage"] = 4401,
		["Marefoil"] = 4402,
		["Tomb Weed"] = 4410,
		["Nightmare Moss"] = 4411,
		["Dreamroot"] = 4412,
		["Moonroot"] = 4413,
		["Star Lotus"] = 4414,
	},
	["Treasure"] = {
		["Giant Clam"] = 501,
		["Battered Chest"] = 502,
		["Tattered Chest"] = 503,
		["Solid Chest"] = 504,
		["Large Iron Bound Chest"] = 505,
		["Large Solid Chest"] = 506,
		["Large Battered Chest"] = 507,
		["Buccaneer's Strongbox"] = 508,
		["Large Mithril Bound Chest"] = 509,
		["Large Darkwood Chest"] = 510,
		["Un'Goro Dirt Pile"] = 511,
		["Bloodpetal Sprout"] = 512,
		["Practice Lockbox"] = 514,
		["Battered Footlocker"] = 515,
		["Waterlogged Footlocker"] = 516,
		["Dented Footlocker"] = 517,
		["Mossy Footlocker"] = 518,
		["Scarlet Footlocker"] = 519,
		["Burial Chest"] = 520,
		["Fel Iron Chest"] = 521,
		["Heavy Fel Iron Chest"] = 522,
		["Adamantite Bound Chest"] = 523,
		["Felsteel Chest"] = 524,
		["Glowcap"] = 525,
		["Wicker Chest"] = 526,
		["Primitive Chest"] = 527,
		["Solid Fel Iron Chest"] = 528,
		["Bound Fel Iron Chest"] = 529,
		["Bound Adamantite Chest"] = 530,
		["Netherwing Egg"] = 531,
	},
}

-- Build reverse IDs
FarmerNodes.ReverseNodeIDs = {}
for category, list in pairs(FarmerNodes.NodeIDs) do
	FarmerNodes.ReverseNodeIDs[category] = {}
	for name, id in pairs(list) do
		FarmerNodes.ReverseNodeIDs[category][id] = name
	end
end

-- Variant / alias node names that map to an existing canonical node ID
-- Merged into NodeIDs after ReverseNodeIDs so canonical display names are preserved
FarmerNodes.NodeAliases = {
	["Mining"] = {
		["Poor Copper Vein"] = 201, -- Copper Vein (WoW Forever)
	},
	["Herb Gathering"] = {
		["Wilted Peacebloom"] = 401,  -- Peacebloom (WoW Forever)
		["Stunted Silverleaf"] = 402, -- Silverleaf (WoW Forever)
	},
}

for category, aliases in pairs(FarmerNodes.NodeAliases) do
	FarmerNodes.NodeIDs[category] = FarmerNodes.NodeIDs[category] or {}
	for aliasName, id in pairs(aliases) do
		FarmerNodes.NodeIDs[category][aliasName] = id
	end
end

-- Known WoW object IDs by filter ID, matched by node name (including
-- aliases) against QuestieDB Forever 1.1.16 and Guidelime ObjectsDB.
-- Saved pins still use filter IDs.
FarmerNodes.NodeObjectIDs = {
	[101] = { 180685 }, -- Floating Wreckage
	[103] = { 180655 }, -- Floating Debris
	[105] = { 180683 }, -- Firefin Snapper School
	[106] = { 180684 }, -- Greater Sagefish School
	[107] = { 180582, 180682 }, -- Oily Blackmouth School
	[108] = { 180663 }, -- Sagefish School
	[109] = { 180658 }, -- School of Deviate Fish
	[110] = { 180712 }, -- Stonescale Eel Swarm
	[120] = { 180248 }, -- School of Tastyfish
	[201] = { 1731, 2055, 3763, 103713, 562111 }, -- Copper Vein
	[202] = { 1732, 2054, 3764, 103711 }, -- Tin Vein
	[203] = { 1735 }, -- Iron Deposit
	[204] = { 1733, 105569 }, -- Silver Vein
	[205] = { 1734, 150080 }, -- Gold Vein
	[206] = { 2040, 150079, 176645 }, -- Mithril Deposit
	[207] = { 123310 }, -- Ooze Covered Mithril Deposit
	[208] = { 2047, 150081 }, -- Truesilver Deposit
	[209] = { 73940 }, -- Ooze Covered Silver Vein
	[210] = { 73941 }, -- Ooze Covered Gold Vein
	[211] = { 123309 }, -- Ooze Covered Truesilver Deposit
	[212] = { 177388 }, -- Ooze Covered Rich Thorium Vein
	[213] = { 123848 }, -- Ooze Covered Thorium Vein
	[214] = { 324, 150082, 176643 }, -- Small Thorium Vein
	[215] = { 175404 }, -- Rich Thorium Vein
	[217] = { 165658 }, -- Dark Iron Deposit
	[218] = { 2653 }, -- Lesser Bloodstone Deposit
	[219] = { 1610, 1667 }, -- Incendicite Mineral Vein
	[220] = { 19903 }, -- Indurium Mineral Vein
	[4201] = { 566779 }, -- Heavy Thorium Vein
	[4210] = { 656332 }, -- Chunk of Amber
	[4211] = { 656333 }, -- Large Chunk of Amber
	[4212] = { 439558 }, -- Cold Iron Deposit
	[4213] = { 439628 }, -- Fool's Gold Vein
	[4214] = { 439778 }, -- Starsilver Vein
	[4215] = { 439815 }, -- Greater Moonstone Formation
	[401] = { 1618, 3724, 656160, 657382, 657454, 657456 }, -- Peacebloom
	[402] = { 1617, 3725, 656161, 657380, 657455, 657457 }, -- Silverleaf
	[403] = { 1619, 3726, 657383, 657458 }, -- Earthroot
	[404] = { 1620, 3727, 657384, 657459 }, -- Mageroyal
	[405] = { 1621, 3729, 657385, 657460 }, -- Briarthorn
	[407] = { 2045, 618987, 657394 }, -- Stranglekelp
	[408] = { 1622, 3730, 657386, 657461 }, -- Bruiseweed
	[409] = { 1623, 657387 }, -- Wild Steelbloom
	[410] = { 1628, 657389 }, -- Grave Moss
	[411] = { 1624 }, -- Kingsblood
	[412] = { 2041, 657390 }, -- Liferoot
	[413] = { 2042 }, -- Fadeleaf
	[414] = { 2046 }, -- Goldthorn
	[415] = { 2043 }, -- Khadgar's Whisker
	[416] = { 2044, 657393 }, -- Wintersbite
	[417] = { 2866, 657395 }, -- Firebloom
	[418] = { 142140, 180165 }, -- Purple Lotus
	[420] = { 142141, 176642, 657398, 657468 }, -- Arthas' Tears
	[421] = { 142142, 176636, 180164, 657399, 657462 }, -- Sungrass
	[422] = { 142143, 657400 }, -- Blindweed
	[423] = { 142144, 657401 }, -- Ghost Mushroom
	[424] = { 142145, 176637, 657402, 657463 }, -- Gromsblood
	[425] = { 176583, 176638, 180167, 657403, 657464 }, -- Golden Sansam
	[426] = { 176584, 176639, 180168, 657404, 657465 }, -- Dreamfoil
	[427] = { 176586, 176640, 180166, 657405 }, -- Mountain Silversage
	[428] = { 176587, 176641, 657408, 657467 }, -- Plaguebloom
	[429] = { 176588, 619105, 657406 }, -- Icecap
	[431] = { 176589, 657409 }, -- Black Lotus
	[4401] = { 566786, 657410 }, -- Demonsage
	[4402] = { 566788, 657411 }, -- Marefoil
	[4410] = { 694732 }, -- Tomb Weed
	[4411] = { 439557 }, -- Nightmare Moss
	[4412] = { 439627 }, -- Dreamroot
	[4413] = { 439810 }, -- Moonroot
	[4414] = { 439762 }, -- Star Lotus
	[501] = { 2744, 19017, 19018 }, -- Giant Clam
	[502] = { 2843, 2849, 106318, 106319 }, -- Battered Chest
	[503] = { 3715, 4096, 105578, 105579, 105581, 111095 }, -- Tattered Chest
	[504] = { 2850, 2852, 2855, 2857, 4149, 153451, 153453, 153454 }, -- Solid Chest
	[505] = { 74447, 75295, 75296, 75297 }, -- Large Iron Bound Chest
	[506] = { 74448, 75298, 75299, 75300, 153463, 153464 }, -- Large Solid Chest
	[507] = { 75293 }, -- Large Battered Chest
	[508] = { 123330, 123331, 123333 }, -- Buccaneer's Strongbox
	[509] = { 131978, 153468, 153469 }, -- Large Mithril Bound Chest
	[511] = { 157936 }, -- Un'Goro Dirt Pile
	[512] = { 164958 }, -- Bloodpetal Sprout
	[514] = { 178244, 178246 }, -- Practice Lockbox
	[515] = { 179486, 179488, 179490 }, -- Battered Footlocker
	[516] = { 179487, 179489, 179491 }, -- Waterlogged Footlocker
	[517] = { 179492, 179494, 179496 }, -- Dented Footlocker
	[518] = { 179493, 179497 }, -- Mossy Footlocker
	[519] = { 179498 }, -- Scarlet Footlocker
}

-- Dented Footlocker has two variants in Searing Gorge. Coordinates
-- alone don't identify which level of the Slag Pit the pin is on.
local dentedFootlockerIDs = {
	[1418] = { 179492 }, -- Badlands
	[1427] = { 179494, 179496 }, -- Searing Gorge
	[1446] = { 179496 }, -- Tanaris
}

function FarmerNodes:GetNodeObjectIDs(nodeID, zoneID)
	if nodeID == 517 and zoneID then
		return dentedFootlockerIDs[zoneID]
	end
	return self.NodeObjectIDs[nodeID]
end

-- Rare spawn mapping (rareID -> replaced baseIDs)
FarmerNodes.RareNodes = {
	[204] = { [202] = true, [203] = true }, -- Silver replaces Tin, Iron
	[205] = { [203] = true, [206] = true }, -- Gold replaces Iron, Mithril
	[208] = { [206] = true, [214] = true, [215] = true }, -- Truesilver replaces Mithril, Thorium
	[209] = { [212] = true, [213] = true, [207] = true }, -- Ooze Silver
	[210] = { [212] = true, [213] = true, [207] = true }, -- Ooze Gold
	[211] = { [212] = true, [213] = true, [207] = true }, -- Ooze Truesilver
	[217] = { [206] = true, [214] = true, [215] = true }, -- Dark Iron
	[224] = { [221] = true, [222] = true, [223] = true }, -- Khorium replaces Fel Iron, Adamantite
	[223] = { [222] = true }, -- Rich Adamantite replaces Normal Adamantite
	[441] = { [440] = true }, -- Flame Cap replaces Ragveil
}

-- Default colors for track circles
FarmerNodes.CategoryColors = {
	["Herb Gathering"] = { Red = 1, Green = 0, Blue = 0, Alpha = 1 },
	["Mining"] = { Red = 1, Green = 0, Blue = 0, Alpha = 1 },
	["Fishing"] = { Red = 1, Green = 0, Blue = 0, Alpha = 1 },
	["Extract Gas"] = { Red = 1, Green = 0, Blue = 0, Alpha = 1 },
	["Treasure"] = { Red = 1, Green = 0, Blue = 0, Alpha = 1 },
}

-- Built-in Blizzard UI textures for Map/Minimap pins
FarmerNodes.DefaultCategoryIcons = {
	["Herb Gathering"] = "Interface\\MINIMAP\\TRACKING\\Herbalism",
	["Mining"] = "Interface\\MINIMAP\\TRACKING\\Ore",
	["Fishing"] = "Interface\\MINIMAP\\TRACKING\\Fish",
	["Extract Gas"] = "Interface\\MINIMAP\\TRACKING\\Ammonia",
	["Treasure"] = "Interface\\MINIMAP\\TRACKING\\Treasure",
}

-- Premium specific textures mapping node ID -> game icon
FarmerNodes.NodeIcons = {
	-- Mining
	[201] = "Interface\\Icons\\INV_Ore_Copper_01",
	[202] = "Interface\\Icons\\INV_Ore_Tin_01",
	[203] = "Interface\\Icons\\INV_Ore_Iron_01",
	[204] = "Interface\\Icons\\INV_Ore_Silver_01",
	[205] = "Interface\\Icons\\INV_Ore_Gold_01",
	[206] = "Interface\\Icons\\INV_Ore_Mithril_02",
	[207] = "Interface\\Icons\\INV_Ore_Mithril_02",
	[208] = "Interface\\Icons\\INV_Ore_Truesilver_01",
	[209] = "Interface\\Icons\\INV_Ore_Silver_01",
	[210] = "Interface\\Icons\\INV_Ore_Gold_01",
	[211] = "Interface\\Icons\\INV_Ore_Truesilver_01",
	[212] = "Interface\\Icons\\INV_Ore_Thorium_02",
	[213] = "Interface\\Icons\\INV_Ore_Thorium_01",
	[214] = "Interface\\Icons\\INV_Ore_Thorium_01",
	[215] = "Interface\\Icons\\INV_Ore_Thorium_02",
	[221] = "Interface\\Icons\\INV_Ore_Feliron",
	[222] = "Interface\\Icons\\INV_Ore_Adamantium",
	[223] = "Interface\\Icons\\INV_Ore_Adamantium",
	[224] = "Interface\\Icons\\INV_Ore_Khorium_01",
	[227] = "Interface\\Icons\\INV_Ore_Nethercite",
	[4201] = "Interface\\Icons\\INV_Ore_Thorium_02",
	[4210] = "Interface\\Icons\\INV_Ore_Copper_01",
	[4211] = "Interface\\Icons\\INV_Ore_Copper_01",
	[4212] = "Interface\\Icons\\INV_Ore_Iron_01",
	[4213] = "Interface\\Icons\\INV_Ore_Gold_01",
	[4214] = "Interface\\Icons\\INV_Ore_Truesilver_01",
	[4215] = "Interface\\Icons\\INV_Ore_Silver_01",

	-- Herbs
	[401] = "Interface\\Icons\\INV_Misc_Flower_02", -- Peacebloom
	[402] = "Interface\\Icons\\INV_Misc_Herb_10", -- Silverleaf
	[403] = "Interface\\Icons\\INV_Misc_Herb_07",
	[404] = "Interface\\Icons\\INV_Misc_Herb_05",
	[405] = "Interface\\Icons\\INV_Misc_Herb_04",
	[407] = "Interface\\Icons\\INV_Misc_Herb_08",
	[408] = "Interface\\Icons\\INV_Misc_Herb_03",
	[409] = "Interface\\Icons\\INV_Misc_Herb_12",
	[410] = "Interface\\Icons\\INV_Misc_Herb_09",
	[411] = "Interface\\Icons\\INV_Misc_Herb_11",
	[412] = "Interface\\Icons\\INV_Misc_Herb_15",
	[413] = "Interface\\Icons\\INV_Misc_Herb_16",
	[414] = "Interface\\Icons\\INV_Misc_Herb_14",
	[415] = "Interface\\Icons\\INV_Misc_Herb_10",
	[416] = "Interface\\Icons\\INV_Misc_Herb_13",
	[417] = "Interface\\Icons\\INV_Misc_Herb_19",
	[418] = "Interface\\Icons\\INV_Misc_Herb_17",
	[420] = "Interface\\Icons\\INV_Misc_Herb_18",
	[421] = "Interface\\Icons\\INV_Misc_Herb_20",
	[422] = "Interface\\Icons\\INV_Misc_Herb_21",
	[423] = "Interface\\Icons\\INV_Misc_Herb_GoldenSansam",
	[424] = "Interface\\Icons\\INV_Misc_Herb_Gromsblood",
	[425] = "Interface\\Icons\\INV_Misc_Herb_GoldenSansam",
	[426] = "Interface\\Icons\\INV_Misc_Herb_Dreamfoil",
	[427] = "Interface\\Icons\\INV_Misc_Herb_MountainSilversage",
	[428] = "Interface\\Icons\\INV_Misc_Herb_Plaguebloom",
	[429] = "Interface\\Icons\\INV_Misc_Herb_Icecap",
	[431] = "Interface\\Icons\\INV_Misc_Herb_BlackLotus",
	[432] = "Interface\\Icons\\INV_Misc_Herb_Felweed",
	[433] = "Interface\\Icons\\INV_Misc_Herb_DreamingGlory",
	[434] = "Interface\\Icons\\INV_Misc_Herb_Terrocone",
	[435] = "Interface\\Icons\\INV_Misc_Herb_AncientLichen",
	[436] = "Interface\\Icons\\INV_Misc_Herb_Bloodthistle",
	[437] = "Interface\\Icons\\INV_Misc_Herb_ManaThistle",
	[438] = "Interface\\Icons\\INV_Misc_Herb_Netherbloom",
	[439] = "Interface\\Icons\\INV_Misc_Herb_NightmareVine",
	[440] = "Interface\\Icons\\INV_Misc_Herb_Ragveil",
	[441] = "Interface\\Icons\\INV_Misc_Herb_Flamecap",
	[442] = "Interface\\Icons\\INV_Misc_Herb_Netherdust",
	[4401] = "Interface\\Icons\\INV_Misc_Herb_MountainSilversage",
	[4402] = "Interface\\Icons\\INV_Misc_Herb_Dreamfoil",
	[4410] = "Interface\\Icons\\INV_Misc_Herb_09",
	[4411] = "Interface\\Icons\\INV_Misc_Herb_09",
	[4412] = "Interface\\Icons\\INV_Misc_Herb_07",
	[4413] = "Interface\\Icons\\INV_Misc_Herb_Dreamfoil",
	[4414] = "Interface\\Icons\\INV_Misc_Herb_BlackLotus",

	-- Fishing
	[101] = "Interface\\Icons\\INV_Misc_Flotsam_01",
	[103] = "Interface\\Icons\\INV_Misc_Flotsam_02",
	[105] = "Interface\\Icons\\INV_Misc_Fish_17",
	[106] = "Interface\\Icons\\INV_Misc_Fish_17",
	[107] = "Interface\\Icons\\INV_Misc_Fish_04",
	[108] = "Interface\\Icons\\INV_Misc_Fish_17",
	[109] = "Interface\\Icons\\INV_Misc_Fish_08",
	[110] = "Interface\\Icons\\INV_Misc_Fish_10",
	[112] = "Interface\\Icons\\INV_Misc_Fish_17",
	[113] = "Interface\\Icons\\Spell_Nature_SlowingTotem",
	[114] = "Interface\\Icons\\INV_Misc_Fish_17",
	[115] = "Interface\\Icons\\INV_Misc_Fish_17",
	[116] = "Interface\\Icons\\INV_Misc_Fish_17",
	[117] = "Interface\\Icons\\INV_Misc_Fish_17",
	[118] = "Interface\\Icons\\INV_Misc_Fish_17",
	[119] = "Interface\\Icons\\INV_Misc_Flotsam_02",
	[120] = "Interface\\Icons\\INV_Misc_Fish_17",

	-- Gas
	[301] = "Interface\\Icons\\INV_Elemental_Mote_Air01",
	[302] = "Interface\\Icons\\INV_Elemental_Mote_Water01",
	[303] = "Interface\\Icons\\INV_Elemental_Mote_Mana",
	[304] = "Interface\\Icons\\INV_Elemental_Mote_Shadow01",
	[305] = "Interface\\Icons\\INV_Elemental_Mote_Fire01",
	[306] = "Interface\\Icons\\INV_Elemental_Mote_Fire01",
	[307] = "Interface\\Icons\\INV_Elemental_Mote_Water01",

	-- Treasure
	[501] = "Interface\\Icons\\INV_Misc_Clam_01",
	[502] = "Interface\\Icons\\INV_Box_01",
	[503] = "Interface\\Icons\\INV_Box_01",
	[504] = "Interface\\Icons\\INV_Box_01",
	[505] = "Interface\\Icons\\INV_Box_02",
	[506] = "Interface\\Icons\\INV_Box_02",
	[507] = "Interface\\Icons\\INV_Box_02",
	[508] = "Interface\\Icons\\INV_Box_03",
	[512] = "Interface\\Icons\\INV_Misc_Flower_02",
	[514] = "Interface\\Icons\\INV_Box_01",
	[521] = "Interface\\Icons\\INV_Box_03",
	[524] = "Interface\\Icons\\INV_Box_04",
	[531] = "Interface\\Icons\\INV_Misc_Egg_03",
}

-- Aliases share the artwork of their canonical node.
local bundledIcons = {}
local artworkFolders = {
	["Herb Gathering"] = "Herbs",
	["Mining"] = "Ores",
}
for category, folder in pairs(artworkFolders) do
	local path = "Interface\\AddOns\\" .. AddonName .. "\\Artwork\\" .. folder .. "\\"
	for nodeID in pairs(FarmerNodes.ReverseNodeIDs[category]) do
		bundledIcons[nodeID] = path .. nodeID .. ".tga"
	end
end

-- Representative loot for nodes that can use the client's item icons.
local nodeIconItems = {
	-- Fishing
	[105] = 6359,   -- Firefin Snapper
	[106] = 21153,  -- Raw Greater Sagefish
	[107] = 6358,   -- Oily Blackmouth
	[108] = 21071,  -- Raw Sagefish
	[109] = 6522,   -- Deviate Fish
	[110] = 13422,  -- Stonescale Eel
	[113] = 22578,  -- Mote of Water
	[114] = 27437,  -- Icefin Bluefish
	[116] = 27435,  -- Figluster's Mudfish
	[117] = 27438,  -- Golden Darter
	[118] = 27429,  -- Zangarian Sporefish
	[120] = 19807,  -- Speckled Tastyfish

	-- Mining
	[201] = 2770,   -- Copper Ore
	[202] = 2771,   -- Tin Ore
	[203] = 2772,   -- Iron Ore
	[204] = 2775,   -- Silver Ore
	[205] = 2776,   -- Gold Ore
	[206] = 3858,   -- Mithril Ore
	[207] = 3858,   -- Mithril Ore
	[208] = 7911,   -- Truesilver Ore
	[209] = 2775,   -- Silver Ore
	[210] = 2776,   -- Gold Ore
	[211] = 7911,   -- Truesilver Ore
	[217] = 11370,  -- Dark Iron Ore
	[218] = 4278,   -- Lesser Bloodstone Ore
	[219] = 3340,   -- Incendicite Ore
	[220] = 5833,   -- Indurium Ore
	[221] = 23424,  -- Fel Iron Ore
	[222] = 23425,  -- Adamantite Ore
	[223] = 23425,  -- Adamantite Ore
	[224] = 23426,  -- Khorium Ore
	[225] = 22203,  -- Large Obsidian Shard
	[226] = 22202,  -- Small Obsidian Shard
	[227] = 32464,  -- Nethercite Ore
	[4201] = 248815, -- Heavy Thorium Ore
	[4212] = 219401, -- Cold Iron Ore
	[4214] = 219486, -- Starsilver Ore

	-- Extract Gas
	[301] = 22572,  -- Mote of Air
	[302] = 22578,  -- Mote of Water
	[303] = 22576,  -- Mote of Mana
	[304] = 22577,  -- Mote of Shadow
	[305] = 37702,  -- Crystallized Fire (Steam Cloud also yields water)
	[306] = 37702,  -- Crystallized Fire
	[307] = 37705,  -- Crystallized Water

	-- Herbs
	[401] = 2447,   -- Peacebloom
	[402] = 765,    -- Silverleaf
	[403] = 2449,   -- Earthroot
	[404] = 785,    -- Mageroyal
	[405] = 2450,   -- Briarthorn
	[407] = 3820,   -- Stranglekelp
	[408] = 2453,   -- Bruiseweed
	[409] = 3355,   -- Wild Steelbloom
	[410] = 3369,   -- Grave Moss
	[411] = 3356,   -- Kingsblood
	[412] = 3357,   -- Liferoot
	[413] = 3818,   -- Fadeleaf
	[414] = 3821,   -- Goldthorn
	[415] = 3358,   -- Khadgar's Whisker
	[416] = 3819,   -- Wintersbite
	[417] = 4625,   -- Firebloom
	[418] = 8831,   -- Purple Lotus
	[420] = 8836,   -- Arthas' Tears
	[421] = 8838,   -- Sungrass
	[422] = 8839,   -- Blindweed
	[423] = 8845,   -- Ghost Mushroom
	[424] = 8846,   -- Gromsblood
	[425] = 13464,  -- Golden Sansam
	[426] = 13463,  -- Dreamfoil
	[427] = 13465,  -- Mountain Silversage
	[428] = 13466,  -- Plaguebloom
	[429] = 13467,  -- Icecap
	[431] = 13468,  -- Black Lotus
	[432] = 22785,  -- Felweed
	[433] = 22786,  -- Dreaming Glory
	[434] = 22789,  -- Terocone
	[435] = 22790,  -- Ancient Lichen
	[436] = 22710,  -- Bloodthistle
	[437] = 22793,  -- Mana Thistle
	[438] = 22791,  -- Netherbloom
	[439] = 22792,  -- Nightmare Vine
	[440] = 22787,  -- Ragveil
	[441] = 22788,  -- Flame Cap
	[442] = 32468,  -- Netherdust Pollen
	[4401] = 248821, -- Demonsage
	[4402] = 248823, -- Marefoil
	[4410] = 286204, -- Tomb Weed
	[4411] = 219399, -- Nightmare Moss
	[4412] = 219444, -- Dreamroot
	[4413] = 219514, -- Moonroot
	[4414] = 219454, -- Star Lotus

	-- Treasure
	[512] = 11315,  -- Bloodpetal Sprout
	[525] = 24245,  -- Glowcap
	[531] = 32506,  -- Netherwing Egg
}

local getItemIcon = C_Item and C_Item.GetItemIconByID or GetItemIcon

-- Table mapping node ID to skill level required for gathering
FarmerNodes.NodeSkillLevels = {
	-- Mining
	[201] = 1,     -- Copper Vein
	[202] = 65,    -- Tin Vein
	[203] = 125,   -- Iron Deposit
	[204] = 75,    -- Silver Vein
	[205] = 155,   -- Gold Vein
	[206] = 175,   -- Mithril Deposit
	[207] = 175,   -- Ooze Covered Mithril Deposit
	[208] = 230,   -- Truesilver Deposit
	[209] = 230,   -- Ooze Covered Silver Vein
	[210] = 230,   -- Ooze Covered Gold Vein
	[211] = 230,   -- Ooze Covered Truesilver Deposit
	[212] = 275,   -- Ooze Covered Rich Thorium Vein
	[213] = 250,   -- Ooze Covered Thorium Vein
	[214] = 250,   -- Small Thorium Vein
	[215] = 275,   -- Rich Thorium Vein
	[217] = 230,   -- Dark Iron Deposit
	[218] = 75,    -- Lesser Bloodstone Deposit
	[219] = 65,    -- Incendicite Mineral Vein
	[220] = 150,   -- Indurium Mineral Vein
	[221] = 300,   -- Fel Iron Deposit
	[222] = 325,   -- Adamantite Deposit
	[223] = 350,   -- Rich Adamantite Deposit
	[224] = 375,   -- Khorium Vein
	[225] = 305,   -- Large Obsidian Chunk
	[226] = 305,   -- Small Obsidian Chunk
	[227] = 350,   -- Nethercite Deposit
	[4201] = 285,  -- Heavy Thorium Vein
	[4210] = 1,    -- Chunk of Amber
	[4211] = 1,    -- Large Chunk of Amber
	[4212] = 125,  -- Cold Iron Deposit
	[4213] = 175,  -- Fool's Gold Vein
	[4214] = 245,  -- Starsilver Vein
	[4215] = 245,  -- Greater Moonstone Formation

	-- Herb Gathering
	[401] = 1,     -- Peacebloom
	[402] = 1,     -- Silverleaf
	[403] = 15,    -- Earthroot
	[404] = 50,    -- Mageroyal
	[405] = 70,    -- Briarthorn
	[407] = 85,    -- Stranglekelp
	[408] = 85,    -- Bruiseweed
	[409] = 115,   -- Wild Steelbloom
	[410] = 120,   -- Grave Moss
	[411] = 125,   -- Kingsblood
	[412] = 150,   -- Liferoot
	[413] = 160,   -- Fadeleaf
	[414] = 170,   -- Goldthorn
	[415] = 185,   -- Khadgar's Whisker
	[416] = 195,   -- Wintersbite
	[417] = 205,   -- Firebloom
	[418] = 210,   -- Purple Lotus
	[420] = 220,   -- Arthas' Tears
	[421] = 230,   -- Sungrass
	[422] = 235,   -- Blindweed
	[423] = 245,   -- Ghost Mushroom
	[424] = 250,   -- Gromsblood
	[425] = 260,   -- Golden Sansam
	[426] = 270,   -- Dreamfoil
	[427] = 280,   -- Mountain Silversage
	[428] = 285,   -- Plaguebloom
	[429] = 290,   -- Icecap
	[431] = 300,   -- Black Lotus
	[432] = 300,   -- Felweed
	[433] = 315,   -- Dreaming Glory
	[434] = 325,   -- Terocone
	[435] = 340,   -- Ancient Lichen
	[436] = 1,     -- Bloodthistle
	[437] = 375,   -- Mana Thistle
	[438] = 350,   -- Netherbloom
	[439] = 365,   -- Nightmare Vine
	[440] = 325,   -- Ragveil
	[441] = 335,   -- Flame Cap
	[442] = 350,   -- Netherdust Bush
	[4401] = 300,  -- Demonsage
	[4402] = 300,  -- Marefoil
	[4410] = 1,    -- Tomb Weed
	[4411] = 125,  -- Nightmare Moss
	[4412] = 205,  -- Dreamroot
	[4413] = 250,  -- Moonroot
	[4414] = 250,  -- Star Lotus
}

FarmerNodes.HighestLevelResourceMap = {}

-- Returns the highest level resource node ID that can spawn at the given node's location
function FarmerNodes:GetHighestLevelResource(category, nodeID)
	if not self.HighestLevelResourceMap[category] then
		return nodeID
	end
	return self.HighestLevelResourceMap[category][nodeID] or nodeID
end

-- Initialize the highest level resource map dynamically based on RareNodes
function FarmerNodes:InitHighestLevelResourceMap()
	for category, nodes in pairs(self.NodeIDs) do
		self.HighestLevelResourceMap[category] = {}
		for _, nodeID in pairs(nodes) do
			local pool = { [nodeID] = true }

			if self.RareNodes[nodeID] then
				-- If it's a rare node, it can spawn at any of its base nodes' positions
				for baseID in pairs(self.RareNodes[nodeID]) do
					pool[baseID] = true
					-- And those base nodes can also spawn any other rare nodes that replace them
					for rareID, bases in pairs(self.RareNodes) do
						if bases[baseID] then
							pool[rareID] = true
						end
					end
				end
			else
				-- If it's a base node, it can spawn any rare nodes that replace it
				for rareID, bases in pairs(self.RareNodes) do
					if bases[nodeID] then
						pool[rareID] = true
					end
				end
			end

			-- Find the node with the highest skill level in the pool
			local highestID = nodeID
			local highestSkill = self.NodeSkillLevels[nodeID] or 0
			for id in pairs(pool) do
				local skill = self.NodeSkillLevels[id] or 0
				if skill > highestSkill then
					highestSkill = skill
					highestID = id
				elseif skill == highestSkill then
					-- Tie-breaker: prioritize nodes that actually have specific icons over generic ones
					local currentHasIcon = bundledIcons[highestID] ~= nil or self.NodeIcons[highestID] ~= nil
					local newHasIcon = bundledIcons[id] ~= nil or self.NodeIcons[id] ~= nil
					if newHasIcon and not currentHasIcon then
						highestID = id
					elseif newHasIcon == currentHasIcon and id > highestID then
						highestID = id
					end
				end
			end

			self.HighestLevelResourceMap[category][nodeID] = highestID
		end
	end
end

-- Initialize the map statically after setup
FarmerNodes:InitHighestLevelResourceMap()

-- Returns the most likely resource node ID that can spawn at the given node's location
function FarmerNodes:GetMostLikelyResource(category, nodeID, zoneID)
	if not self.RareNodes[nodeID] then
		return nodeID
	end

	local bases = self.RareNodes[nodeID]
	local bestBaseID = nil
	local bestCount = -1
	local lowestSkill = 999
	local fallbackBaseID = nil

	local zoneNodes = zoneID and FarmerNodesDB.nodes[category] and FarmerNodesDB.nodes[category][zoneID]

	for baseID in pairs(bases) do
		-- Keep track of the fallback (lowest skill level base node)
		local skill = self.NodeSkillLevels[baseID] or 0
		if skill < lowestSkill then
			lowestSkill = skill
			fallbackBaseID = baseID
		end

		if zoneNodes then
			local count = 0
			for _, id in pairs(zoneNodes) do
				if id == baseID then
					count = count + 1
				end
			end
			if count > bestCount then
				bestCount = count
				bestBaseID = baseID
			end
		end
	end

	-- If we found a base node with a positive count, use it
	if bestBaseID and bestCount > 0 then
		-- Recursive check: if the best base ID is itself a rare node (like 223 Rich Adamantite), resolve it further
		if self.RareNodes[bestBaseID] then
			return self:GetMostLikelyResource(category, bestBaseID, zoneID)
		end
		return bestBaseID
	end

	-- Otherwise, fallback to the base node with the lowest skill level requirement
	if fallbackBaseID then
		if self.RareNodes[fallbackBaseID] then
			return self:GetMostLikelyResource(category, fallbackBaseID, zoneID)
		end
		return fallbackBaseID
	end

	return nodeID
end

-- Returns the resolved node ID based on the display mode configuration
function FarmerNodes:GetDisplayNode(category, nodeID, zoneID)
	local mode = self.db and self.db.profile and self.db.profile.nodeDisplayMode or "likely"

	if mode == "highest" then
		return self:GetHighestLevelResource(category, nodeID)
	elseif mode == "likely" then
		return self:GetMostLikelyResource(category, nodeID, zoneID)
	else -- "exact"
		return nodeID
	end
end

function FarmerNodes:UsesBundledIcons(category)
	local settings = self.db and self.db.profile.newIcons
	return artworkFolders[category] ~= nil and (not settings or settings[category] ~= false)
end

-- Returns the texture file ID or path for the exact node.
function FarmerNodes:GetExactNodeIcon(category, nodeID)
	if bundledIcons[nodeID] and self:UsesBundledIcons(category) then
		return bundledIcons[nodeID]
	end
	local itemID = nodeIconItems[nodeID]
	local icon = itemID and getItemIcon and getItemIcon(itemID)
	return icon or self.NodeIcons[nodeID] or self.DefaultCategoryIcons[category] or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- Returns the icon for the configured display node.
function FarmerNodes:GetNodeIcon(category, nodeID, zoneID)
	local displayID = self:GetDisplayNode(category, nodeID, zoneID)
	return self:GetExactNodeIcon(category, displayID)
end

function FarmerNodes:SetNodePinTexture(pin, category, nodeID, zoneID)
	local texture = pin.texture
	texture:SetTexture(self:GetNodeIcon(category, nodeID, zoneID))
	local useFullTexture = self:UsesBundledIcons(category)
	if useFullTexture then
		texture:SetTexCoord(0, 1, 0, 1)
	else
		texture:SetTexCoord(0.15, 0.85, 0.15, 0.85)
	end
	self:SetNodePinMask(pin, not useFullTexture)
	texture:SetVertexColor(1, 1, 1, 1)
end

function FarmerNodes:SetNodePinMask(pin, masked)
	local wasMasked = not pin.iconMaskRemoved
	if masked ~= wasMasked then
		if masked then
			pin.texture:AddMaskTexture(pin.mask)
		else
			pin.texture:RemoveMaskTexture(pin.mask)
		end
	end
	pin.iconMaskRemoved = not masked
end

local function MergeNodeLoot(category, zoneID, fromEncoded, toEncoded)
	if not category or not zoneID or not fromEncoded or not toEncoded or fromEncoded == toEncoded then return end
	local catLoot = FarmerNodesDB.lootHistory and FarmerNodesDB.lootHistory[category]
	local zoneLoot = catLoot and catLoot[zoneID]
	if not zoneLoot or not zoneLoot[fromEncoded] then return end

	zoneLoot[toEncoded] = zoneLoot[toEncoded] or {}
	for itemID, count in pairs(zoneLoot[fromEncoded]) do
		zoneLoot[toEncoded][itemID] = (zoneLoot[toEncoded][itemID] or 0) + count
	end
	zoneLoot[fromEncoded] = nil
end

-- Direct database add (unconditional)
function Database:AddNode(zoneID, x, y, category, nodeName)
	if not zoneID or not x or not y or not category or not nodeName then return end
	if FarmerNodes.db.profile.dbLocks[category] then return end

	local nodeID = FarmerNodes.NodeIDs[category][nodeName]
	if not nodeID then return end

	local encoded = FarmerNodes:EncodeLoc(x, y)
	FarmerNodesDB.nodes[category][zoneID] = FarmerNodesDB.nodes[category][zoneID] or {}
	FarmerNodesDB.nodes[category][zoneID][encoded] = nodeID

	-- Hook recalculation
	self:RecalculateClusters(category, zoneID)

	-- Dispatch hook event
	FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, encoded, nodeID, "ADD")
	local canonicalName = FarmerNodes.ReverseNodeIDs[category][nodeID] or nodeName
	FarmerNodes:SendMessage("FarmerNodes_NodeAdded", zoneID, category, encoded, canonicalName)
	return encoded
end

local DEFAULT_DEDUP_RANGE = 15
local CATEGORY_DEDUP_RANGE = {
	["Mining"] = 15,
	["Herb Gathering"] = 15,
	["Treasure"] = 15,
	["Fishing"] = 25,
	["Extract Gas"] = 25,
}

local function GetDedupRange(category)
	return CATEGORY_DEDUP_RANGE[category] or DEFAULT_DEDUP_RANGE
end

-- Checked database add (checks for duplicates and rare node replacements)
function Database:AddNodeChecked(zoneID, x, y, category, nodeName)
	if not zoneID or not x or not y or not category or not nodeName then return false, "invalid_args", nil end
	if FarmerNodes.db.profile.dbLocks[category] then return false, "locked", nil end

	local categoryNodes = FarmerNodes.NodeIDs[category]
	local nodeID = categoryNodes and categoryNodes[nodeName]
	if not nodeID then return false, "unknown_node", nil end

	local range = GetDedupRange(category)
	local skipAdd = false
	local skipReason
	local existingEncoded
	local replacedCoords = {}

	-- Search for nearby nodes
	local db = FarmerNodesDB.nodes[category][zoneID]
	if db then
		local yw, yh = FarmerNodes.HBD:GetZoneSize(zoneID)
		if yw and yw > 0 and yh and yh > 0 then
			for encoded, existingID in pairs(db) do
				local ex, ey = FarmerNodes:DecodeLoc(encoded)
				local dx = (ex - x) * yw
				local dy = (ey - y) * yh
				local distSq = dx*dx + dy*dy

				if distSq <= range * range then
					-- If it's the exact same node type, skip adding
					if existingID == nodeID then
						skipAdd = true
						skipReason = string.format("duplicate(%.1fyd)", math.sqrt(distSq))
						existingEncoded = encoded
						break
					end

					-- If we are adding a rare node that replaces the existing base node
					if FarmerNodes.RareNodes[nodeID] and FarmerNodes.RareNodes[nodeID][existingID] then
						db[encoded] = nil -- remove base node
						table.insert(replacedCoords, encoded)
						FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, encoded, existingID, "DELETE")
						FarmerNodes:SendMessage("FarmerNodes_NodeDeleted", zoneID, category, encoded)
					-- If the existing node is a rare spawn that replaces the one we are trying to add, skip adding
					elseif FarmerNodes.RareNodes[existingID] and FarmerNodes.RareNodes[existingID][nodeID] then
						skipAdd = true
						skipReason = "rare_exists"
						existingEncoded = encoded
						break
					end
				end
			end
		end
	end

	if not skipAdd then
		local newEncoded = self:AddNode(zoneID, x, y, category, nodeName)
		if newEncoded then
			for _, oldEncoded in ipairs(replacedCoords) do
				MergeNodeLoot(category, zoneID, oldEncoded, newEncoded)
			end
		end
		return true, "added", newEncoded
	end

	return false, skipReason or "skipped", existingEncoded
end

-- Records looted item counts for a node coordinate
function Database:RecordNodeLoot(zoneID, category, encoded, itemID, quantity)
	if not zoneID or not category or not encoded or not itemID then return end
	quantity = (type(quantity) == "number" and quantity > 0) and quantity or 1

	FarmerNodesDB.lootHistory = FarmerNodesDB.lootHistory or {}
	FarmerNodesDB.lootHistory[category] = FarmerNodesDB.lootHistory[category] or {}
	FarmerNodesDB.lootHistory[category][zoneID] = FarmerNodesDB.lootHistory[category][zoneID] or {}
	FarmerNodesDB.lootHistory[category][zoneID][encoded] = FarmerNodesDB.lootHistory[category][zoneID][encoded] or {}

	local nodeLoot = FarmerNodesDB.lootHistory[category][zoneID][encoded]
	nodeLoot[itemID] = (nodeLoot[itemID] or 0) + quantity
end

-- Returns looted item counts table ([itemID] = count) for a node coordinate
function Database:GetNodeLoot(zoneID, category, encoded)
	if not zoneID or not category or not encoded then return nil end
	local catLoot = FarmerNodesDB.lootHistory and FarmerNodesDB.lootHistory[category]
	local zoneLoot = catLoot and catLoot[zoneID]
	return zoneLoot and zoneLoot[encoded] or nil
end

-- Clears all recorded node loot history
function Database:ClearLootHistory()
	FarmerNodesDB.lootHistory = {}
	for category in pairs(FarmerNodes.Categories) do
		FarmerNodesDB.lootHistory[category] = {}
	end
end

-- Deletes a node by ID and coordinate
function Database:DeleteNode(zoneID, category, encoded)
	if not zoneID or not category or not encoded then return end
	if FarmerNodes.db.profile.dbLocks[category] then return end

	local db = FarmerNodesDB.nodes[category][zoneID]
	if db and db[encoded] then
		local nodeID = db[encoded]
		db[encoded] = nil
		if FarmerNodesDB.lootHistory and FarmerNodesDB.lootHistory[category] and FarmerNodesDB.lootHistory[category][zoneID] then
			FarmerNodesDB.lootHistory[category][zoneID][encoded] = nil
		end
		-- Hook recalculation
		self:RecalculateClusters(category, zoneID)
		FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, encoded, nodeID, "DELETE")
		FarmerNodes:SendMessage("FarmerNodes_NodeDeleted", zoneID, category, encoded)
		FarmerNodes:SendMessage("FarmerNodes_DataChanged")
	end
end

-- Sweeps nodes in all zones to clean up duplicates
function Database:SweepDatabase()
	for category in pairs(FarmerNodes.Categories) do
		if not FarmerNodes.db.profile.dbLocks[category] then
			local range = GetDedupRange(category)
			for zoneID, coords in pairs(FarmerNodesDB.nodes[category]) do
				local yw, yh = FarmerNodes.HBD:GetZoneSize(zoneID)
				if yw and yw > 0 and yh and yh > 0 then
					local toRemove = {}
					for c1, id1 in pairs(coords) do
						local x1, y1 = FarmerNodes:DecodeLoc(c1)
						for c2, id2 in pairs(coords) do
							if c1 ~= c2 and not toRemove[c1] and not toRemove[c2] then
								local x2, y2 = FarmerNodes:DecodeLoc(c2)
								local dx = (x2 - x1) * yw
								local dy = (y2 - y1) * yh
								local distSq = dx*dx + dy*dy

								if distSq <= range * range then
									if id1 == id2 then
										toRemove[c2] = c1
									elseif FarmerNodes.RareNodes[id1] and FarmerNodes.RareNodes[id1][id2] then
										toRemove[c2] = c1 -- Remove standard node in favor of rare node
									end
								end
							end
						end
					end
					for c, targetCoord in pairs(toRemove) do
						local oldID = coords[c]
						coords[c] = nil
						MergeNodeLoot(category, zoneID, c, targetCoord)
						if FarmerNodesDB.lootHistory and FarmerNodesDB.lootHistory[category] and FarmerNodesDB.lootHistory[category][zoneID] then
							FarmerNodesDB.lootHistory[category][zoneID][c] = nil
						end
						FarmerNodes:DispatchEvent("OnDatabaseUpdated", zoneID, category, c, oldID, "DELETE")
					end
					if next(toRemove) then
						self:RecalculateClusters(category, zoneID)
					end
				end
			end
		end
	end
	FarmerNodes:SendMessage("FarmerNodes_DataChanged")
end

-- Recalculates clusters for a specific category and zone ID
function Database:RecalculateClusters(category, zoneID)
	if not FarmerNodes.db.profile.enableGrouping then return end
	self:ClusterZoneCategory(category, zoneID)
end

-- Rebuilds clusters for a specific category across all zones
function Database:RebuildCategoryClusters(category)
	FarmerNodesDB.clustered = FarmerNodesDB.clustered or {}
	FarmerNodesDB.clustered[category] = {}
	FarmerNodesDB.clusterCounts = FarmerNodesDB.clusterCounts or {}
	FarmerNodesDB.clusterCounts[category] = {}
	FarmerNodesDB.clusterRadii = FarmerNodesDB.clusterRadii or {}
	FarmerNodesDB.clusterRadii[category] = {}
	FarmerNodesDB.clusterSubNodes = FarmerNodesDB.clusterSubNodes or {}
	FarmerNodesDB.clusterSubNodes[category] = {}
	if FarmerNodesDB.nodes[category] then
		for zoneID in pairs(FarmerNodesDB.nodes[category]) do
			self:ClusterZoneCategory(category, zoneID)
		end
	end
end

-- Rebuilds all clusters across all categories and zones
function Database:RebuildAllClusters()
	FarmerNodesDB.clustered = {}
	FarmerNodesDB.clusterCounts = {}
	FarmerNodesDB.clusterRadii = {}
	FarmerNodesDB.clusterSubNodes = {}
	
	for category in pairs(FarmerNodes.Categories) do
		self:RebuildCategoryClusters(category)
	end
end

-- Perform single-linkage agglomerative clustering in a specific zone and category
function Database:ClusterZoneCategory(category, zoneID)
	local zoneNodes = FarmerNodesDB.nodes[category] and FarmerNodesDB.nodes[category][zoneID]
	if not zoneNodes or not next(zoneNodes) then
		if FarmerNodesDB.clustered and FarmerNodesDB.clustered[category] then
			FarmerNodesDB.clustered[category][zoneID] = nil
		end
		if FarmerNodesDB.clusterCounts and FarmerNodesDB.clusterCounts[category] then
			FarmerNodesDB.clusterCounts[category][zoneID] = nil
		end
		if FarmerNodesDB.clusterRadii and FarmerNodesDB.clusterRadii[category] then
			FarmerNodesDB.clusterRadii[category][zoneID] = nil
		end
		if FarmerNodesDB.clusterSubNodes and FarmerNodesDB.clusterSubNodes[category] then
			FarmerNodesDB.clusterSubNodes[category][zoneID] = nil
		end
		return
	end

	local yw, yh = FarmerNodes.HBD:GetZoneSize(zoneID)
	if not yw or yw <= 0 or not yh or yh <= 0 then
		-- Fallback: If HBD doesn't return zone sizes, we can't calculate distance in yards.
		-- Just copy raw nodes over directly.
		FarmerNodesDB.clustered[category] = FarmerNodesDB.clustered[category] or {}
		FarmerNodesDB.clustered[category][zoneID] = {}
		FarmerNodesDB.clusterCounts[category] = FarmerNodesDB.clusterCounts[category] or {}
		FarmerNodesDB.clusterCounts[category][zoneID] = {}
		FarmerNodesDB.clusterRadii[category] = FarmerNodesDB.clusterRadii[category] or {}
		FarmerNodesDB.clusterRadii[category][zoneID] = {}
		FarmerNodesDB.clusterSubNodes[category] = FarmerNodesDB.clusterSubNodes[category] or {}
		FarmerNodesDB.clusterSubNodes[category][zoneID] = {}
		
		for encoded, nodeID in pairs(zoneNodes) do
			FarmerNodesDB.clustered[category][zoneID][encoded] = nodeID
			FarmerNodesDB.clusterCounts[category][zoneID][encoded] = 1
			FarmerNodesDB.clusterRadii[category][zoneID][encoded] = 0
			FarmerNodesDB.clusterSubNodes[category][zoneID][encoded] = { { encoded, nodeID } }
		end
		return
	end

	-- Build points list
	local points = {}
	for encoded, nodeID in pairs(zoneNodes) do
		local x, y = FarmerNodes:DecodeLoc(encoded)
		local wx, wy = FarmerNodes.HBD:GetWorldCoordinatesFromZone(x, y, zoneID)
		if wx and wy then
			table.insert(points, {
				encoded = encoded,
				nodeID = nodeID,
				x = x,
				y = y,
				wx = wx,
				wy = wy,
			})
		end
	end

	if #points == 0 then return end

	local groupingRange = FarmerNodes.db.profile.groupingRange or 30
	local clusterSeparation = FarmerNodes.db.profile.clusterSeparation or 50
	local clusterSameTypeOnly = FarmerNodes.db.profile.clusterSameTypeOnly or false

	-- Step 1 & 2: Single Linkage Clustering (union-find)
	local parent = {}
	for i = 1, #points do parent[i] = i end

	local function find(i)
		local path = {}
		while parent[i] ~= i do
			table.insert(path, i)
			i = parent[i]
		end
		for _, node in ipairs(path) do
			parent[node] = i
		end
		return i
	end

	local function union(i, j)
		local rootI = find(i)
		local rootJ = find(j)
		if rootI ~= rootJ then
			parent[rootI] = rootJ
		end
	end

	-- Union points within groupingRange
	for i = 1, #points do
		local p1 = points[i]
		for j = i + 1, #points do
			local p2 = points[j]
			if not clusterSameTypeOnly or p1.nodeID == p2.nodeID then
				local dx = p1.wx - p2.wx
				local dy = p1.wy - p2.wy
				local distSq = dx*dx + dy*dy
				if distSq <= groupingRange * groupingRange then
					union(i, j)
				end
			end
		end
	end

	-- Construct clusters
	local tempClusters = {}
	for i = 1, #points do
		local root = find(i)
		tempClusters[root] = tempClusters[root] or { nodes = {} }
		table.insert(tempClusters[root].nodes, points[i])
	end

	local clusters = {}
	for _, c in pairs(tempClusters) do
		local sumWX, sumWY = 0, 0
		for _, node in ipairs(c.nodes) do
			sumWX = sumWX + node.wx
			sumWY = sumWY + node.wy
		end
		c.wx = sumWX / #c.nodes
		c.wy = sumWY / #c.nodes
		table.insert(clusters, c)
	end

	-- Step 3: Merge clusters closer than clusterSeparation
	local merged = true
	while merged do
		merged = false
		local bestI, bestJ
		local minDistSq = clusterSeparation * clusterSeparation
		for i = 1, #clusters do
			local c1 = clusters[i]
			for j = i + 1, #clusters do
				local c2 = clusters[j]
				if not clusterSameTypeOnly or c1.nodes[1].nodeID == c2.nodes[1].nodeID then
					local dx = c1.wx - c2.wx
					local dy = c1.wy - c2.wy
					local distSq = dx*dx + dy*dy
					if distSq < minDistSq then
						minDistSq = distSq
						bestI = i
						bestJ = j
						merged = true
					end
				end
			end
		end

		if merged then
			local c1 = clusters[bestI]
			local c2 = clusters[bestJ]
			for _, node in ipairs(c2.nodes) do
				table.insert(c1.nodes, node)
			end
			local sumWX, sumWY = 0, 0
			for _, node in ipairs(c1.nodes) do
				sumWX = sumWX + node.wx
				sumWY = sumWY + node.wy
			end
			c1.wx = sumWX / #c1.nodes
			c1.wy = sumWY / #c1.nodes
			table.remove(clusters, bestJ)
		end
	end

	-- Step 4: Write final cluster centers and count
	local zoneClusters = {}
	local zoneCounts = {}
	local zoneRadii = {}
	local zoneSubNodes = {}
	for _, c in ipairs(clusters) do
		local sumX, sumY = 0, 0
		for _, node in ipairs(c.nodes) do
			sumX = sumX + node.x
			sumY = sumY + node.y
		end
		local cx = sumX / #c.nodes
		local cy = sumY / #c.nodes

		-- Find medoid
		local bestNode = c.nodes[1]
		local bestDistSq = 99999999
		for _, node in ipairs(c.nodes) do
			local dx = node.wx - c.wx
			local dy = node.wy - c.wy
			local distSq = dx*dx + dy*dy
			if distSq < bestDistSq then
				bestDistSq = distSq
				bestNode = node
			end
		end

		local encoded = FarmerNodes:EncodeLoc(cx, cy)
		zoneClusters[encoded] = bestNode.nodeID
		zoneCounts[encoded] = #c.nodes

		-- Calculate max radius in yards
		local maxRadius = 0
		for _, node in ipairs(c.nodes) do
			local dx = node.wx - c.wx
			local dy = node.wy - c.wy
			local dist = math.sqrt(dx*dx + dy*dy)
			if dist > maxRadius then
				maxRadius = dist
			end
		end
		zoneRadii[encoded] = maxRadius

		-- Store sub-nodes compact list
		local subNodes = {}
		for _, node in ipairs(c.nodes) do
			table.insert(subNodes, { node.encoded, node.nodeID })
		end
		zoneSubNodes[encoded] = subNodes
	end

	FarmerNodesDB.clustered[category] = FarmerNodesDB.clustered[category] or {}
	FarmerNodesDB.clustered[category][zoneID] = zoneClusters

	FarmerNodesDB.clusterCounts[category] = FarmerNodesDB.clusterCounts[category] or {}
	FarmerNodesDB.clusterCounts[category][zoneID] = zoneCounts

	FarmerNodesDB.clusterRadii[category] = FarmerNodesDB.clusterRadii[category] or {}
	FarmerNodesDB.clusterRadii[category][zoneID] = zoneRadii

	FarmerNodesDB.clusterSubNodes[category] = FarmerNodesDB.clusterSubNodes[category] or {}
	FarmerNodesDB.clusterSubNodes[category][zoneID] = zoneSubNodes
end

-- Expose core database operations on global namespace for modular imports
FarmerNodes.Database = Database
