-- Legion Remix item rules, based on the community data contribution in PR #47
local ADDON, P = ...
local rules = P.T_RULES

local function EventItem(itemID, minimumCount, name, category)
  rules[itemID] = {
    name = name,
    event = "Legion Remix",
    category = category or "other",
    minimumCount = minimumCount or 1,
    priority = category == "reputation" and P.PRI_REP or P.PRI_OPEN,
  }
end

EventItem(245925, 1, "Artifactium Sand")
EventItem(246936, 1, "Resonant Epoch Memento")
EventItem(246937, 1, "Perfected Epoch Memento")
EventItem(248141, 1, "Curious Simulacrum")
EventItem(249891, 1, "Mound of Artifactium Sand")
EventItem(252364, 10, "Gem of Gul'dan")
EventItem(253222, 10, "Corrupted Thorn of the Dream")
EventItem(253223, 10, "Fractal Felshard")
EventItem(253224, 10, "Mote of a Broken Time")
EventItem(253227, 10, "Flawless Thread of Time")
EventItem(254267, 100, "Fragmented Memento of Epoch Challenges")
EventItem(254579, 1, "Epoch Resonance")
EventItem(242617, 1, "Curious Simulacrum")

EventItem(249780, 1, "Army of the Light Champions Insignia", "reputation")
EventItem(249781, 1, "Wardens Champions Insignia", "reputation")
EventItem(249782, 1, "Valarjar Champions Insignia", "reputation")
EventItem(249783, 1, "Nightfallen Champions Insignia", "reputation")
EventItem(249784, 1, "Legionfall Champions Insignia", "reputation")
EventItem(249785, 1, "Highmountain Tribe Champions Insignia", "reputation")
EventItem(249786, 1, "Dreamweaver Champions Insignia", "reputation")
EventItem(249787, 1, "Court of Farondis Champions Insignia", "reputation")
EventItem(249788, 1, "Argussian Reach Champions Insignia", "reputation")
EventItem(253756, 1, "Insignia of the Broken Isles", "reputation")
