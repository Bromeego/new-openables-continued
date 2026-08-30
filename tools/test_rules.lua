local itemCounts = {}
local cooldowns = {}
local completedQuests = {}
local addon = {
  AceDB = {
    profile = {
      categories = {container = true, other = true},
      hideOnCooldown = true,
      customItems = {},
      T_TRACKLIST = {},
    },
  },
  mapID = 1,
  T_ITEMS = {},
  T_DISENCHANT_ITEMS = {},
  T_ITEM_REQUIRE_QUEST_NOT_COMPLETED = {},
}

_G.GetItemCooldown = function(itemID)
  local cooldown = cooldowns[itemID]
  if not cooldown then return 0, 0, 1 end
  return cooldown.startTime, cooldown.duration, 1
end
_G.GetItemCount = function(itemID) return itemCounts[itemID] or 0 end
_G.GetItemInfo = function(itemID) return "Test Item " .. itemID end
_G.GetTime = function() return 100 end
_G.C_Item = {}
_G.C_QuestLog = {
  IsQuestFlaggedCompleted = function(questID) return completedQuests[questID] or false end,
}
_G.LibStub = function()
  return {GetAddon = function() return addon end}
end

local private = {
  T_RULES = {
    [1001] = {minimumCount = 100, priority = 2, category = "container"},
    [1002] = {minimumCount = 1, priority = 2, category = "container", completedQuestID = 9001},
    [1003] = {minimumCount = 1, priority = 2, category = "container", requirements = {[3001] = 30}},
  },
  PRI_OPEN = 2,
  T_CHECK = {},
  print = function() end,
}

assert(loadfile("nop-rules.lua"))("NOP", private)

itemCounts[1001] = 12
assert(addon:EvaluateItemRule(1001), "minimum count must not evict a rule from the scan cache")
assert(not addon:EvaluateItemRule(1001, nil, true), "minimum count must apply when selecting a visible item")

addon.AceDB.profile.categories.container = false
assert(not addon:EvaluateItemRule(1001), "disabled categories must reject rules")
addon.AceDB.profile.categories.container = true

completedQuests[9001] = true
assert(not addon:EvaluateItemRule(1002), "completed quest conditions must reject rules")
completedQuests[9001] = false

cooldowns[1001] = {startTime = 90, duration = 30}
itemCounts[1001] = 100
assert(not addon:EvaluateItemRule(1001, nil, true), "active cooldowns must reject rules")
addon.AceDB.profile.hideOnCooldown = false
assert(addon:EvaluateItemRule(1001, nil, true), "cooldown filtering must be configurable")

itemCounts[1003] = 1
itemCounts[3001] = 29
assert(not addon:EvaluateItemRule(1003, nil, true), "dependent item counts must be enforced")
itemCounts[3001] = 30
assert(addon:EvaluateItemRule(1003, nil, true), "satisfied dependencies must allow the rule")

addon:SetCustomItem(2001, 25, "other")
local custom = addon:GetItemRule(2001)
assert(custom.minimumCount == 25 and custom.category == "other", "custom rules must round-trip")
addon:RemoveCustomItem(2001)
assert(addon:GetItemRule(2001) == nil, "custom rule removal must clear compatibility data")

addon.AceDB.profile.T_TRACKLIST[2002] = {{50, 2}, nil, nil}
addon:MigrateCustomItems()
assert(addon.AceDB.profile.customItems[2002].minimumCount == 50, "legacy custom rules must migrate")

print("Rule engine tests passed")
