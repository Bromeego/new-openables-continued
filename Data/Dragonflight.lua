-- Dragonflight rules that depend on multiple bag items
local ADDON, P = ...
local rules = P.T_RULES

rules[193201] = {
  name = "Key Framing",
  expansion = "Dragonflight",
  category = "container",
  minimumCount = 1,
  priority = P.PRI_OPEN,
  requirements = {
    [191251] = 30, -- Key Fragments
  },
}
