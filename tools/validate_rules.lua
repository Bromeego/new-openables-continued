local categories = {
  container = true,
  pet = true,
  mount = true,
  toy = true,
  decor = true,
  transmog = true,
  recipe = true,
  profession = true,
  reputation = true,
  quest = true,
  curio = true,
  other = true,
}

local stored = {}
local duplicates = {}
local rules = setmetatable({}, {
  __index = stored,
  __newindex = function(_, itemID, rule)
    if stored[itemID] then duplicates[#duplicates + 1] = itemID end
    stored[itemID] = rule
  end,
})

local addon = {}
local private = {T_RULES = rules, PRI_OPEN = 2, PRI_REP = 4}
_G.LibStub = function()
  return {GetAddon = function() return addon end}
end

for _, path in ipairs({"Data/Midnight.lua", "Data/TheWarWithin.lua", "Data/Dragonflight.lua", "Data/LegionRemix.lua", "Data/Events.lua"}) do
  local chunk, loadError = loadfile(path)
  assert(chunk, loadError)
  chunk("NOP", private)
end

assert(#duplicates == 0, "duplicate named item rule: " .. table.concat(duplicates, ", "))

local count = 0
for itemID, rule in pairs(stored) do
  count = count + 1
  assert(type(itemID) == "number" and itemID > 0, "invalid item ID")
  assert(type(rule) == "table", "rule must be a table for " .. itemID)
  assert(type(rule.minimumCount) == "number" and rule.minimumCount >= 1, "invalid minimumCount for " .. itemID)
  assert(type(rule.priority) == "number", "invalid priority for " .. itemID)
  assert(categories[rule.category], "invalid category for " .. itemID)
  if rule.completedQuestID then
    assert(type(rule.completedQuestID) == "number" and rule.completedQuestID > 0, "invalid completedQuestID for " .. itemID)
  end
  if rule.requirements then
    for requiredItemID, requiredCount in pairs(rule.requirements) do
      assert(type(requiredItemID) == "number" and requiredItemID > 0, "invalid required item ID for " .. itemID)
      assert(type(requiredCount) == "number" and requiredCount >= 1, "invalid required item count for " .. itemID)
    end
  end
end

assert(count > 0, "no named rules loaded")
print(("Validated %d named item rules"):format(count))
