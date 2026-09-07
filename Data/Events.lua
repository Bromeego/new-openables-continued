-- Recurring event item rules
local LibStub = _G.LibStub
local ADDON, P = ...
local NOP = LibStub("AceAddon-3.0"):GetAddon(ADDON)
local rules = P.T_RULES

rules[45072] = {
  name = "Brightly Colored Egg",
  event = "Noblegarden",
  category = "container",
  minimumCount = 1,
  priority = P.PRI_OPEN,
}
