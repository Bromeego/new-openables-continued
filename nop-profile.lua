-- LUA variables in WTF
local _
-- global functions and variebles to locals to keep LINT happy
local assert = _G.assert
local GetItemInfo = _G.GetItemInfo or _G.C_Item.GetItemInfo; assert(GetItemInfo ~= nil,'GetItemInfo')
local ipairs = _G.ipairs; assert(ipairs ~= nil,'ipairs')
local LibStub = _G.LibStub; assert(LibStub ~= nil,'LibStub')
local next = _G.next; assert(next ~= nil,'next')
local pairs = _G.pairs; assert(pairs ~= nil,'pairs')
local RegisterStateDriver = _G.RegisterStateDriver; assert(RegisterStateDriver ~= nil,'RegisterStateDriver')
local string = _G.string; assert(string ~= nil,'string')
local tonumber = _G.tonumber; assert(tonumber ~= nil,'tonumber')
local tostring = _G.tostring; assert(tostring ~= nil,'tostring')
local wipe = _G.wipe; assert(wipe ~= nil,'wipe')
-- local AddOn
local ADDON, P = ...
local NOP = LibStub("AceAddon-3.0"):GetAddon(ADDON)
--
local T_CHECK = P.T_CHECK; assert(T_CHECK ~= nil,'T_CHECK')
local T_USE = P.T_USE; assert(T_USE ~= nil,'T_USE')
--
function NOP:ProfileChanged() -- LUA stored variables changed
  self:MigrateCustomItems()
  self:ButtonLoad()
  self:QBUpdate()
  self:QBSkin()
  wipe(T_CHECK)
  wipe(T_USE)
  self:BAG_UPDATE()
end
function NOP:ProfileLoad() -- LUA stored variables load and init
  local defaults = {
    global = {
      ["editMode"] = {}, -- Blizzard Edit Mode positions, separated by Edit Mode layout
      ["editModeMigration"] = 0, -- one-time migration from the legacy button anchor
    },
    profile = {
      ["iconSize"] = P.DEFAULT_ICON_SIZE, -- default size
      ["lockButton"] = false, -- unlock
      ["skinButton"] = false, -- buttons are skinned
      ["masque"] = true, -- if Masque addon is loaded then hand skinning to addon
      ["button"] = {"CENTER", nil, "CENTER", 0, 0}, -- Item Button anchor and location
      ["qb"] = {"CENTER", nil, "CENTER", 0, 0}, -- Quest Bar location if not qb_sticky
      ["qb_sticky"] = true, -- Quest Bar is anchored to Item Button
      ["T_BLACKLIST"] = {}, -- Permanent blacklist for items button
      ["T_BLACKLIST_Q"] = {}, -- Permanent blacklist for quest items
      ["T_TRACKLIST"] = {}, -- Permanent track-list for manually added items
      ["customItems"] = {}, -- named custom item rules (T_TRACKLIST remains as a compatibility mirror)
      ["Skip"] = false,
      ["zoneUnlock"] = true,
      ["glowButton"] = true,
      ["backdrop"] = true,
      ["profession"] = true,
      ["verbose"] = false,
      ["cofeeStacks"] = 1,
      ["quest"] = false,
      ["visible"] = false,
      ["hideOnCooldown"] = true,
      ["analytics"] = false,
      ["queueSize"] = 1,
      ["queueDirection"] = "RIGHT",
      ["queueSpacing"] = 4,
      ["queueMouseover"] = false,
      ["categories"] = {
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
      },
      ["swap"] = false,
      ["autoquest"] = false,
      ["slots"] = 10,
      ["direction"] = "RIGHT",
      ["keyBind"] = "ALT-Q",
      ["expand"] = 1,
      ["spacing"] = 1,
      ["hiSTRATA"] = false,
      ["herald"] = true,
      ["SkipOnError"] = true,
      ["HideInCombat"] = false,
      ["ShowReputation"] = true,
      ["SkipExalted"] = false,
      ["SkipMaxPower"] = true,
    },
  }
  self.AceDB = LibStub("AceDB-3.0"):New("NewOpenablesProfile",defaults,true)
  self.AceDB.RegisterCallback(self, "OnProfileChanged", "ProfileChanged")
  self.AceDB.RegisterCallback(self, "OnProfileCopied",  "ProfileChanged")
  self.AceDB.RegisterCallback(self, "OnProfileReset",   "ProfileChanged")
  self:MigrateCustomItems()
  self.profileOn = self.AceDB.profile.profiling
end
function NOP:OptionsLoad() -- load options for UI config
  local customItemID
  local customQuantity = 1
  local customCategory = "other"
  local selectedCustomItem
  local categoryArgs = {
    cooldown = {
      name = "Hide items while on cooldown",
      desc = "Ignore active item cooldowns longer than the global cooldown.",
      type = "toggle",
      order = 1,
      width = "full",
      set = function(info,val) NOP.AceDB.profile.hideOnCooldown = val; wipe(T_CHECK); wipe(T_USE); NOP:BAG_UPDATE() end,
      get = function(info) return NOP.AceDB.profile.hideOnCooldown end,
    },
    heading = {name = "Item categories", type = "header", order = 2},
  }
  local categoryOrder = 3
  for _, category in ipairs(NOP.RULE_CATEGORY_ORDER) do
    local categoryKey = category
    local name = NOP.RULE_CATEGORY_NAMES[category]
    categoryArgs[categoryKey] = {
      name = name,
      type = "toggle",
      order = categoryOrder,
      set = function(info,val)
        NOP.AceDB.profile.categories[categoryKey] = val
        wipe(T_CHECK)
        wipe(T_USE)
        NOP:BAG_UPDATE()
      end,
      get = function(info) return NOP.AceDB.profile.categories[categoryKey] end,
    }
    categoryOrder = categoryOrder + 1
  end

  local function CustomItemValues()
    local values = {}
    for itemID, rule in pairs(NOP.AceDB.profile.customItems) do
      local name = GetItemInfo(itemID) or rule.name or "Unknown item"
      values[itemID] = ("%s (%d) ×%d"):format(name, itemID, rule.minimumCount or 1)
    end
    if not next(values) then values[0] = "No custom items" end
    return values
  end

  local NewOpenablesOptions = {
    type = "group",
    args = {
      ver = {
        name = P.NOP_VERSION,
        type = "header",
        order = 0,
        width = "full",    
      },
      toggle = {
        order = 1,
        name = P.L["TOGGLE"],
        type = "group",
        args = {
          blacklist = {
            name = P.L["Clear Blacklist"],
            order = 1,
            desc = P.L["Reset Permanent blacklist."],
            type = "execute",
            width = "full",    
            func = function() NOP:BlacklistReset() end,
          },
          header1 = {
            type = "header",
            name = "",
            order = 2,
          },
          skin = {
            name = P.L["Skin Button"],
            order = 3,
            type = "toggle",
            -- width = "full",    
            set = function(info,val) NOP.AceDB.profile["skinButton"] = val; NOP:ButtonLoad(); NOP:QBSkin(); end,
            get = function(info) return NOP.AceDB.profile.skinButton end,
          },
          masque = {
            name = P.L["Masque Enable"],
            order = 4,
            desc = P.L["Need UI reload or relogin to activate."],
            type = "toggle",
            -- width = "full",    
            set = function(info,val) NOP.AceDB.profile["masque"] = val; end,
            get = function(info) return NOP.AceDB.profile.masque end,
          },
          backdrop = {
            name = P.L["Backdrop Button"],
            order = 5,
            desc = P.L["Create or remove backdrop around button, need reload UI."],
            type = "toggle",
            -- width = "full",    
            set = function(info,val) NOP.AceDB.profile["backdrop"] = val; end,
            get = function(info) return NOP.AceDB.profile.backdrop end,
          },
          lock = {
            name = P.L["Lock Button"],
            order = 6,
            desc = P.L["Lock button in place to disbale drag."],
            type = "toggle",
            -- width = "full",    
            set = function(info,val) NOP.AceDB.profile["lockButton"] = val; end,
            get = function(info) return NOP.AceDB.profile.lockButton end,
          },
          glow = {
            name = P.L["Glow Button"],
            order = 7,
            desc = P.L["When item is placed by zone change, button will have glow effect."],
            type = "toggle",
            -- width = "full",    
            set = function(info,val) NOP.AceDB.profile["glowButton"] = val; end,
            get = function(info) return NOP.AceDB.profile.glowButton end,
          },
          skip = {
            name = P.L["Session skip"],
            order = 8,
            desc = P.L["Skipping item last until relog."],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["Skip"] = val; if NOP:BlacklistClear() then NOP:BAG_UPDATE() end; end,
            get = function(info) return NOP.AceDB.profile.Skip end,
          },
          zoneUnlock = {
            name = P.L["Zone unlock"],
            order = 9,
            desc = P.L["Don't zone restrict openable items"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["zoneUnlock"] = val; NOP:BAG_UPDATE(); end,
            get = function(info) return NOP.AceDB.profile.zoneUnlock end,
          },
          profession = {
            name = P.L["Profession"],
            order = 10,
            desc = P.L["Place items usable by lockpicking"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["profession"] = val; NOP:BAG_UPDATE(); end,
            get = function(info) return NOP.AceDB.profile.profession end,
          },
          quest = {
            name = P.L["Quest bar"],
            order = 11,
            desc = P.L["Quest items placed on bar"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["quest"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.quest end,
          },
          visible = {
            name = P.L["Visible"],
            order = 12,
            desc = P.L["Make button visible by placing fake item on it"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["visible"] = val; NOP:BAG_UPDATE(); NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.visible end,
          },
          swap = {
            name = P.L["Swap"],
            order = 13,
            desc = P.L["Swap location of numbers for count and cooldown timer"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["swap"] = val; NOP:ButtonSwap(NOP.BF,NOP.AceDB.profile.swap) end,
            get = function(info) return NOP.AceDB.profile.swap end,
          },
          autoquest = {
            name = P.L["AutoQuest"],
            order = 14,
            desc = P.L["Auto accept or hand out quests from AutoQuestPopupTracker!"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["autoquest"] = val; end,
            get = function(info) return NOP.AceDB.profile.autoquest end,
          },
          strata = {
            name = P.L["Strata"],
            order = 15,
            desc = P.L["Set strata for items button to HIGH, place it over normal windows."],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["strata"] = val; NOP.BF:SetFrameStrata(NOP.AceDB.profile.strata and "HIGH" or "MEDIUM")  end,
            get = function(info) return NOP.AceDB.profile.strata end,
          },
          herald = {
            name = P.L["Herald"],
            order = 16,
            desc = P.L["Announce completed work orders, artifact points etc.."],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["herald"] = val; end,
            get = function(info) return NOP.AceDB.profile.herald end,
          },
          SkipOnError = {
            name = P.L["Skip on Error"],
            order = 17,
            desc = P.L["Temporary blacklist item when click produce error message"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["SkipOnError"] = val; end,
            get = function(info) return NOP.AceDB.profile.SkipOnError end,
          },
          HideInCombat = {
            name = P.L["HIDE_IN_COMBAT"],
            order = 18,
            desc = P.L["HIDE_IN_COMBAT_HELP"],
            type = "toggle",
            -- width = "full",
            set = function(info,val)
              NOP.AceDB.profile["HideInCombat"] = val; 
              RegisterStateDriver(self.frameHiderB, "visibility", string.format( "[petbattle] [vehicleui] %shide; show", NOP.AceDB.profile.HideInCombat and "[combat] " or ""))
            end,
            get = function(info) return NOP.AceDB.profile.HideInCombat end,
          },
          ShowReputation = {
            name = P.L["SHOW_REPUTATION"],
            order = 19,
            desc = P.L["SHOW_REPUTATION_HELP"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["ShowReputation"] = val; end,
            get = function(info) return NOP.AceDB.profile.ShowReputation end,
          },
          SkipExalted = {
            name = P.L["SKIP_EXALTED"],
            order = 20,
            desc = P.L["SKIP_EXALTED_HELP"],
            type = "toggle",
            -- width = "full",
            set = function(info,val) NOP.AceDB.profile["SkipExalted"] = val; wipe(T_CHECK); wipe(T_USE) end,
            get = function(info) return NOP.AceDB.profile.SkipExalted end,
          },
          analytics = {
            name = "Anonymous Wago analytics",
            order = 21,
            desc = "Allow anonymous feature counters when the WagoAnalytics addon is installed.",
            type = "toggle",
            set = function(info,val) NOP.AceDB.profile.analytics = val end,
            get = function(info) return NOP.AceDB.profile.analytics end,
          },
        },
      },
      pos = {
        name = P.L["Button"],
        type = "group",
        order = 2,
        args = {
          header1 = {
            name = P.L["Button location"],
            type = "header",
            order = 1,
          },
          GMFx = {
            name = "X",
            type = "range",
            -- width = "full",
            order = 2,
            min = -1000,
            max = 1000,
            step = 1,
            bigStep = 10,
            set = function(info,val) NOP.AceDB.profile.button[4] = val; NOP:ButtonMove(true); end,
            get = function(info) return NOP.AceDB.profile.button[4] end,
          },
          GMFy = {
            name = "Y",
            type = "range",
            -- width = "full",
            order = 3,
            min = -500,
            max = 500,
            step = 1,
            bigStep = 10,
            set = function(info,val) NOP.AceDB.profile.button[5] = val; NOP:ButtonMove(true); end,
            get = function(info) return NOP.AceDB.profile.button[5] end,
          },
          header2 = {
            name = P.L["Button size"],
            type = "header",
            order = 4,
          },
          iconSize = {
            name = P.L["Width and Height"],
            desc = P.L["Button size in pixels"],
            width = "full",
            type = "range",
            order = 5,
            min = 16,
            max = 64,
            step = 1,
            set = function(info,val) NOP.AceDB.profile["iconSize"] = val; NOP:ButtonSize(); NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.iconSize end,
          },
          header3 = {
            name = "",
            type = "header",
            order = 6,
          },
          cofeeStacks = {
            name = P.L["Miner's Coffee stacks"],
            desc = P.L["Allow buff up to this number of stacks"],
            type = "range",
            width = "full",
            order = 7,
            min = 1,
            max = 5,
            step = 1,
            set = function(info,val) NOP.AceDB.profile["cofeeStacks"] = val; end,
            get = function(info) return NOP.AceDB.profile.cofeeStacks end,
          },
          queueHeader = {
            name = "Openable queue",
            type = "header",
            order = 8,
          },
          queueSize = {
            name = "Visible buttons",
            desc = "One keeps the original single-button behaviour.",
            type = "range",
            order = 9,
            min = 1,
            max = 8,
            step = 1,
            set = function(info,val) NOP.AceDB.profile.queueSize = val; NOP:QueueLayout(); NOP:BAG_UPDATE() end,
            get = function(info) return NOP.AceDB.profile.queueSize end,
          },
          queueDirection = {
            name = "Queue direction",
            type = "select",
            order = 10,
            values = {UP = P.L["Up"], DOWN = P.L["Down"], LEFT = P.L["Left"], RIGHT = P.L["Right"]},
            set = function(info,val) NOP.AceDB.profile.queueDirection = val; NOP:QueueLayout() end,
            get = function(info) return NOP.AceDB.profile.queueDirection end,
          },
          queueSpacing = {
            name = "Queue spacing",
            type = "range",
            order = 11,
            min = 0,
            max = 20,
            step = 1,
            set = function(info,val) NOP.AceDB.profile.queueSpacing = val; NOP:QueueLayout() end,
            get = function(info) return NOP.AceDB.profile.queueSpacing end,
          },
          queueMouseover = {
            name = "Expand queue on mouseover",
            desc = "Hide secondary buttons until the pointer is over the queue.",
            type = "toggle",
            order = 12,
            set = function(info,val) NOP.AceDB.profile.queueMouseover = val; NOP:QueueSetExpanded(not val) end,
            get = function(info) return NOP.AceDB.profile.queueMouseover end,
          },
        },
      },
      quest = {
        order = 5,
        name = P.L["Quest bar"],
        type = "group",
        args = {
          sticky = {
            order = 1,
            name = P.L["Sticky"],
            desc = P.L["Anchor to Item button"],
            type = "toggle",
            width = "full",
            set = function(info,val) NOP.AceDB.profile["qb_sticky"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.qb_sticky end,
          },
          slots = {
            name = P.L["Buttons per row"],
            desc = P.L["Number of buttons placed in one row"],
            type = "range",
            order = 2,
            min = 5,
            max = 20,
            step = 1,
            set = function(info,val) NOP.AceDB.profile["slots"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.slots end,
          },
          spacing = {
            name = P.L["Spacing"],
            desc = P.L["Space between buttons"],
            type = "range",
            order = 3,
            min = -10,
            max = 10,
            step = 1,
            set = function(info,val) NOP.AceDB.profile["spacing"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.spacing end,
          },
          header1 = {
            name = "",
            type = "header",
            order = 4,
          },
          direction = {
            name = P.L["Direction"],
            desc = P.L["Expand bar to"],
            order = 5,
            type = "select",
            values = { UP = P.L["Up"], DOWN = P.L["Down"], LEFT = P.L["Left"], RIGHT = P.L["Right"] },
            set = function(info,val) NOP.AceDB.profile["direction"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.direction end,
          },
          expand = {
            order = 6,
            type = "select",
            name = P.L["Add new row"],
            desc = P.L["Above or below last one"],
            values = { [1] = P.L["Up"], [-1] = P.L["Down"] },
            set = function(info,val) NOP.AceDB.profile["expand"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.expand end,
          },
          header2 = {
            name = "",
            type = "header",
            order = 7,
          },
          keyBind = {
            order = 8,
            name = P.L["Hot-Key"],
            desc = P.L["Key to use for automatic key binding."],
            type = "keybinding",
            width = "full",
            set = function(info,val) NOP.AceDB.profile["keyBind"] = val; NOP:QBUpdate(); end,
            get = function(info) return NOP.AceDB.profile.keyBind end,
          }
        },
      },
      categories = {
        order = 3,
        name = "Item filters",
        type = "group",
        args = categoryArgs,
      },
      customItems = {
        order = 4,
        name = "Custom items",
        type = "group",
        args = {
          intro = {
            name = "Add items that NOP does not detect automatically. Custom entries survive addon updates.",
            type = "description",
            order = 1,
          },
          itemID = {
            name = "Item ID",
            type = "input",
            order = 2,
            set = function(info,val) customItemID = tonumber(val) end,
            get = function(info) return customItemID and tostring(customItemID) or "" end,
          },
          quantity = {
            name = "Required quantity",
            type = "range",
            order = 3,
            min = 1,
            max = 1000,
            step = 1,
            set = function(info,val) customQuantity = val end,
            get = function(info) return customQuantity end,
          },
          category = {
            name = "Category",
            type = "select",
            order = 4,
            values = NOP.RULE_CATEGORY_NAMES,
            set = function(info,val) customCategory = val end,
            get = function(info) return customCategory end,
          },
          add = {
            name = "Add or update item",
            type = "execute",
            order = 5,
            disabled = function() return not customItemID or customItemID < 1 end,
            func = function()
              NOP:SetCustomItem(customItemID, customQuantity, customCategory)
              selectedCustomItem = customItemID
              NOP:BAG_UPDATE()
            end,
          },
          listHeader = {name = "Tracked custom items", type = "header", order = 6},
          selected = {
            name = "Item",
            type = "select",
            order = 7,
            width = "full",
            values = CustomItemValues,
            set = function(info,val)
              selectedCustomItem = val ~= 0 and val or nil
              local rule = selectedCustomItem and NOP.AceDB.profile.customItems[selectedCustomItem]
              if rule then
                customItemID = selectedCustomItem
                customQuantity = rule.minimumCount or 1
                customCategory = rule.category or "other"
              end
            end,
            get = function(info) return selectedCustomItem end,
          },
          enabled = {
            name = "Enabled",
            type = "toggle",
            order = 8,
            disabled = function() return not selectedCustomItem end,
            set = function(info,val)
              local rule = NOP.AceDB.profile.customItems[selectedCustomItem]
              if rule then rule.enabled = val; wipe(T_CHECK); wipe(T_USE); NOP:BAG_UPDATE() end
            end,
            get = function(info)
              local rule = selectedCustomItem and NOP.AceDB.profile.customItems[selectedCustomItem]
              return rule and rule.enabled ~= false or false
            end,
          },
          remove = {
            name = "Remove selected item",
            type = "execute",
            order = 9,
            disabled = function() return not selectedCustomItem end,
            func = function()
              NOP:RemoveCustomItem(selectedCustomItem)
              selectedCustomItem = nil
              wipe(T_CHECK)
              wipe(T_USE)
              NOP:BAG_UPDATE()
            end,
          },
        },
      },
    },
  }
  NewOpenablesOptions.args.profiles = LibStub("AceDBOptions-3.0"):GetOptionsTable(self.AceDB)
  LibStub("AceConfig-3.0"):RegisterOptionsTable(P.NOP_TITLE, NewOpenablesOptions)
  LibStub("AceConfigDialog-3.0"):AddToBlizOptions(P.NOP_TITLE,ADDON,nil)
end
