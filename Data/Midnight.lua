-- Midnight item rules
local LibStub = _G.LibStub
local ADDON, P = ...
local NOP = LibStub("AceAddon-3.0"):GetAddon(ADDON)
local rules = P.T_RULES

local function Treatise(itemID, questID, name)
  rules[itemID] = {
    name = name,
    expansion = "Midnight",
    category = "profession",
    minimumCount = 1,
    priority = P.PRI_OPEN,
    completedQuestID = questID,
  }
end

Treatise(245755, 95127, "Thalassian Treatise on Alchemy")
Treatise(245761, 95130, "Thalassian Treatise on Herbalism")
Treatise(245762, 95135, "Thalassian Treatise on Mining")
Treatise(245763, 95128, "Thalassian Treatise on Blacksmithing")
Treatise(245828, 95136, "Thalassian Treatise on Skinning")
Treatise(245759, 95129, "Thalassian Treatise on Enchanting")
Treatise(245756, 95137, "Thalassian Treatise on Tailoring")
Treatise(245758, 95134, "Thalassian Treatise on Leatherworking")
Treatise(245760, 95133, "Thalassian Treatise on Jewelcrafting")
Treatise(245809, 95138, "Thalassian Treatise on Engineering")
Treatise(245757, 95131, "Thalassian Treatise on Inscription")

rules[268297] = {
  name = "Rattling Bag o' Gold",
  expansion = "Midnight",
  category = "container",
  minimumCount = 1,
  priority = P.PRI_OPEN,
}

local function Dawncrest(itemID, name)
  rules[itemID] = {
    name = name,
    expansion = "Midnight",
    category = "container",
    minimumCount = 1,
    priority = P.PRI_OPEN,
  }
end

Dawncrest(246751, "Triumphant Satchel of Champion Dawncrests")
Dawncrest(246752, "Celebratory Pack of Hero Dawncrests")
Dawncrest(246753, "Glorious Cluster of Myth Dawncrests")
Dawncrest(246756, "Pack of Hero Dawncrests")
Dawncrest(263976, "Bundle of Adventurer Dawncrests")
Dawncrest(263977, "Venerable Satchel of Veteran Dawncrests")

local function Mistcrest(itemID, name)
  rules[itemID] = {
    name = name,
    expansion = "Midnight",
    patch = "12.1",
    category = "container",
    minimumCount = 1,
    priority = P.PRI_OPEN,
  }
end

-- Mistcrest downgrades
Mistcrest(269856, "Bundle of Adventurer Mistcrests")
Mistcrest(269859, "Pouch of Veteran Mistcrests")
Mistcrest(269857, "Satchel of Champion Mistcrests")
Mistcrest(269858, "Pack of Hero Mistcrests")

-- Mistcrest upgrades
Mistcrest(269867, "Venerable Satchel of Veteran Mistcrests")
Mistcrest(269864, "Triumphant Satchel of Champion Mistcrests")
Mistcrest(269865, "Celebratory Pack of Hero Mistcrests")
Mistcrest(269866, "Glorious Cluster of Myth Mistcrests")

-- Warband rewards
Mistcrest(280737, "Warbound Pack of Veteran Mistcrests")
Mistcrest(280734, "Warbound Pack of Champion Mistcrests")
Mistcrest(280732, "Warbound Pack of Hero Mistcrests")
