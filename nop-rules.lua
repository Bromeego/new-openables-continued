-- Named item rules, legacy data adapter, conditions, and diagnostics
local _
local assert = _G.assert
local GetItemCooldown = _G.GetItemCooldown or _G.C_Item.GetItemCooldown; assert(GetItemCooldown ~= nil,'GetItemCooldown')
local GetItemCount = _G.GetItemCount or _G.C_Item.GetItemCount; assert(GetItemCount ~= nil,'GetItemCount')
local GetItemInfo = _G.GetItemInfo or _G.C_Item.GetItemInfo; assert(GetItemInfo ~= nil,'GetItemInfo')
local LibStub = _G.LibStub; assert(LibStub ~= nil,'LibStub')
local pairs = _G.pairs; assert(pairs ~= nil,'pairs')
local type = _G.type; assert(type ~= nil,'type')
local unpack = _G.unpack; assert(unpack ~= nil,'unpack')

local ADDON, P = ...
local NOP = LibStub("AceAddon-3.0"):GetAddon(ADDON)
local RULES = P.T_RULES

local CATEGORY_NAMES = {
  container = "Containers",
  pet = "Battle pets",
  mount = "Mounts",
  toy = "Toys",
  decor = "Housing decor",
  transmog = "Transmog",
  recipe = "Recipes",
  profession = "Profession items",
  reputation = "Reputation",
  quest = "Quest starters",
  curio = "Curios",
  other = "Other learnables",
}
local CATEGORY_ORDER = {
  "container", "pet", "mount", "toy", "decor", "transmog", "recipe",
  "profession", "reputation", "quest", "curio", "other",
}
NOP.RULE_CATEGORY_NAMES = CATEGORY_NAMES
NOP.RULE_CATEGORY_ORDER = CATEGORY_ORDER
NOP.itemDiagnostics = NOP.itemDiagnostics or {}

local function LegacyCategory(priority, isDisenchant)
  if isDisenchant then return "profession" end
  if priority == P.PRI_REP then return "reputation" end
  return "container"
end

local function NormalizeLegacy(ref, category, source)
  if not ref then return end
  local countAndPriority, zones, maps, auraID = unpack(ref, 1, 4)
  if type(countAndPriority) ~= "table" then return end
  return {
    minimumCount = countAndPriority[1] or 1,
    priority = countAndPriority[2] or P.PRI_OPEN,
    zones = zones,
    maps = maps,
    auraID = auraID,
    category = category or LegacyCategory(countAndPriority[2], source == "DISENCHANT"),
    source = source or "LEGACY",
  }
end

function NOP:GetItemRule(itemID)
  local profile = self.AceDB and self.AceDB.profile
  local custom = profile and profile.customItems and profile.customItems[itemID]
  if custom then
    return {
      name = custom.name,
      minimumCount = custom.minimumCount or 1,
      priority = custom.priority or P.PRI_OPEN,
      category = custom.category or "other",
      enabled = custom.enabled,
      hideOnCooldown = custom.hideOnCooldown,
      source = "CUSTOM",
    }
  end

  local rule = RULES[itemID]
  if rule then
    rule.source = rule.source or "BUILTIN"
    return rule
  end

  local ref = self.T_ITEMS and self.T_ITEMS[itemID]
  if ref then return NormalizeLegacy(ref, nil, "LEGACY") end
  ref = self.T_DISENCHANT_ITEMS and self.T_DISENCHANT_ITEMS[itemID]
  if ref then return NormalizeLegacy(ref, "profession", "DISENCHANT") end
  ref = profile and profile.T_TRACKLIST and profile.T_TRACKLIST[itemID]
  if ref then return NormalizeLegacy(ref, "other", "CUSTOM_LEGACY") end
end

function NOP:GetItemCooldownRemaining(itemID)
  local startTime, duration, enabled = GetItemCooldown(itemID)
  if type(startTime) == "table" then
    duration = startTime.duration
    enabled = startTime.isEnabled
    startTime = startTime.startTime
  end
  if not startTime or not duration or startTime == 0 or duration <= 1.5 then return 0 end
  local remaining = startTime + duration - _G.GetTime()
  if enabled == 0 or enabled == false or remaining <= 0 then return 0 end
  return remaining
end

function NOP:SetItemDiagnostic(itemID, eligible, reason, rule)
  self.itemDiagnostics[itemID] = {
    eligible = eligible,
    reason = reason,
    source = rule and rule.source or "DETECTED",
    category = rule and rule.category or "other",
    minimumCount = rule and rule.minimumCount or 1,
    count = GetItemCount(itemID),
  }
end

function NOP:EvaluateItemRule(itemID, rule, includeTransient)
  rule = rule or self:GetItemRule(itemID)
  if not rule then return true end

  if rule.enabled == false then
    self:SetItemDiagnostic(itemID, false, "Disabled in the custom item list", rule)
    return false
  end

  local categories = self.AceDB and self.AceDB.profile.categories
  if categories and categories[rule.category or "other"] == false then
    self:SetItemDiagnostic(itemID, false, "Category disabled", rule)
    return false
  end

  local questID = rule.completedQuestID or (self.T_ITEM_REQUIRE_QUEST_NOT_COMPLETED and self.T_ITEM_REQUIRE_QUEST_NOT_COMPLETED[itemID])
  if questID and _G.C_QuestLog.IsQuestFlaggedCompleted(questID) then
    self:SetItemDiagnostic(itemID, false, "Associated daily or weekly quest is complete", rule)
    return false
  end

  if includeTransient then
    if GetItemCount(itemID) < (rule.minimumCount or 1) then
      self:SetItemDiagnostic(itemID, false, "Not enough items in bags", rule)
      return false
    end

    if rule.requirements then
      for requiredItemID, requiredCount in pairs(rule.requirements) do
        if GetItemCount(requiredItemID) < requiredCount then
          local requiredName = GetItemInfo(requiredItemID) or ("item " .. requiredItemID)
          self:SetItemDiagnostic(itemID, false, "Requires " .. requiredCount .. " × " .. requiredName, rule)
          return false
        end
      end
    end

    local hideOnCooldown = rule.hideOnCooldown
    if hideOnCooldown == nil and self.AceDB then hideOnCooldown = self.AceDB.profile.hideOnCooldown end
    if hideOnCooldown and self:GetItemCooldownRemaining(itemID) > 0 then
      self:SetItemDiagnostic(itemID, false, "Item is on cooldown", rule)
      return false
    end
  end

  if rule.maps and not rule.maps[self.mapID] then
    self:SetItemDiagnostic(itemID, false, "Not usable on the current map", rule)
    return false
  end

  self:SetItemDiagnostic(itemID, true, "Eligible", rule)
  return true
end

function NOP:MigrateCustomItems()
  local profile = self.AceDB.profile
  profile.customItems = profile.customItems or {}
  profile.T_TRACKLIST = profile.T_TRACKLIST or {}
  for itemID, legacy in pairs(profile.T_TRACKLIST) do
    if type(itemID) == "number" and itemID > 0 and not profile.customItems[itemID] then
      local rule = NormalizeLegacy(legacy, "other", "CUSTOM")
      if rule then
        profile.customItems[itemID] = {
          minimumCount = rule.minimumCount,
          priority = rule.priority,
          category = rule.category,
          enabled = true,
        }
      end
    end
  end
end

function NOP:SetCustomItem(itemID, minimumCount, category, enabled)
  if type(itemID) ~= "number" or itemID < 1 then return false end
  if type(minimumCount) ~= "number" or minimumCount < 1 then minimumCount = 1 end
  if not CATEGORY_NAMES[category or "other"] then category = "other" end
  local profile = self.AceDB.profile
  profile.customItems = profile.customItems or {}
  profile.T_TRACKLIST = profile.T_TRACKLIST or {}
  profile.customItems[itemID] = {
    name = GetItemInfo(itemID),
    minimumCount = minimumCount or 1,
    priority = P.PRI_OPEN,
    category = category or "other",
    enabled = enabled ~= false,
  }
  profile.T_TRACKLIST[itemID] = {{minimumCount or 1, P.PRI_OPEN}, nil, nil}
  if P.T_CHECK then P.T_CHECK[itemID] = nil end
  return true
end

function NOP:RemoveCustomItem(itemID)
  local profile = self.AceDB.profile
  if profile.customItems then profile.customItems[itemID] = nil end
  if profile.T_TRACKLIST then profile.T_TRACKLIST[itemID] = nil end
  self.itemDiagnostics[itemID] = nil
  if P.T_CHECK then P.T_CHECK[itemID] = nil end
end

function NOP:ExplainItem(itemID)
  local rule = self:GetItemRule(itemID)
  if rule then self:EvaluateItemRule(itemID, rule, true) end
  local diagnostic = self.itemDiagnostics[itemID]
  local name = GetItemInfo(itemID) or (rule and rule.name) or "Unknown item"
  P.print(name, "(" .. itemID .. ")")
  if not diagnostic then
    P.print("Result: no matching built-in, custom, spell, or tooltip rule has been recorded.")
    return
  end
  P.print("Source:", diagnostic.source, "Category:", CATEGORY_NAMES[diagnostic.category] or diagnostic.category)
  P.print("Count:", diagnostic.count, "Required:", diagnostic.minimumCount)
  P.print("Result:", diagnostic.eligible and "eligible" or "hidden", "Reason:", diagnostic.reason)
end

function NOP:ValidateRules()
  local errors = 0
  for itemID, rule in pairs(RULES) do
    if type(itemID) ~= "number" or type(rule) ~= "table" then
      errors = errors + 1
    elseif type(rule.minimumCount) ~= "number" or rule.minimumCount < 1 then
      P.print("Invalid minimumCount for item", itemID)
      errors = errors + 1
    elseif not CATEGORY_NAMES[rule.category or "other"] then
      P.print("Invalid category for item", itemID, rule.category)
      errors = errors + 1
    elseif rule.requirements then
      for requiredItemID, requiredCount in pairs(rule.requirements) do
        if type(requiredItemID) ~= "number" or requiredItemID < 1 or type(requiredCount) ~= "number" or requiredCount < 1 then
          P.print("Invalid requirement for item", itemID)
          errors = errors + 1
        end
      end
    end
  end
  return errors == 0, errors
end
