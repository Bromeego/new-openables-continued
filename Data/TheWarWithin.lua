-- The War Within seasonal item rules
local ADDON, P = ...
local rules = P.T_RULES

local function Openable(itemID, minimumCount, name)
  rules[itemID] = {
    name = name,
    expansion = "The War Within",
    category = "container",
    minimumCount = minimumCount or 1,
    priority = P.PRI_OPEN,
  }
end

Openable(240931, 1, "Triumphant Satchel of Carved Ethereal Crests")
Openable(240930, 1, "Celebratory Pack of Runed Ethereal Crests")
Openable(240929, 1, "Glorious Cluster of Gilded Ethereal Crests")
Openable(240926, 1, "Pack of Runed Ethereal Crests")
Openable(240928, 1, "Pouch of Weathered Ethereal Crests")
Openable(240927, 1, "Satchel of Carved Ethereal Crests")
Openable(231757, 2, "Fractured Spark of Starlight")
Openable(245653, 100, "Coffer Key Shard")
Openable(248142, 1, "Delver's Bounty")
