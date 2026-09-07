local addon = {
  AceDB = {
    profile = {
      masque = false,
    },
  },
}

_G.BROWSE_NO_RESULTS = "No results"
_G.CreateFrame = function() end
_G.GameTooltip = {}
_G.GameTooltip_SetDefaultAnchor = function() end
_G.GetCVar = function() return "0" end
_G.GetItemCooldown = function() return 0, 0, 1 end
_G.GetItemInfo = function() end
_G.GetScreenWidth = function() return 1920 end
_G.GetTime = function() return 0 end
_G.IsAltKeyDown = function() return false end
_G.IsControlKeyDown = function() return false end
_G.LibStub = function()
  return {GetAddon = function() return addon end}
end
_G.STRING_SCHOOL_UNKNOWN = "Unknown"
_G.tinsert = table.insert
_G.tremove = table.remove
_G.UIParent = {}

local private = {
  BUTTON_FRAME = "NOP_BUTTON",
  CLICK_BLACKLIST_MSG = "Blacklist",
  CLICK_DRAG_MSG = "Drag",
  CLICK_OPEN_MSG = "Open",
  CLICK_SKIP_MSG = "Skip",
  DEFAULT_ICON = "Interface\\Icons\\inv_crate_01",
  DEFAULT_ICON_SIZE = 40,
  L = {},
  MACRO_INACTIVE = "",
  MOUSE_LB = "Left",
  MOUSE_RB = "Right",
  TIMER_IDLE = 1,
  print = function() end,
}

assert(loadfile("nop-button.lua"))("NOP", private)

local function NewRegion(parent)
  return {
    ClearAllPoints = function(self) self.cleared = true end,
    GetParent = function() return parent end,
    GetPoint = function() return nil end,
    Hide = function(self) self.hidden = true end,
    SetAllPoints = function(self, anchor) self.allPoints = anchor or true end,
    SetAlpha = function(self, alpha) self.alpha = alpha end,
    SetColorTexture = function(self, ...) self.color = {...} end,
    SetPoint = function(self, ...) self.point = {...} end,
    SetTexCoord = function(self, ...) self.texCoord = {...} end,
    SetTexture = function(self, texture) self.texture = texture end,
  }
end

local function NewButton()
  local button = {}
  button.icon = NewRegion(button)
  button.normal = NewRegion(button)
  button.count = NewRegion(button)
  button.hotkey = NewRegion(button)
  button.highlightTexture = NewRegion(button)
  button.pushedTexture = NewRegion(button)
  button.checkedTexture = NewRegion(button)
  button.b_htexture = button.highlightTexture
  button.b_ptexture = button.pushedTexture

  function button:CreateTexture()
    return NewRegion(self)
  end
  function button:SetHighlightTexture(texture)
    self.highlightTexture = texture
  end
  function button:SetPushedTexture(texture)
    self.pushedTexture = texture
  end
  function button:SetCheckedTexture(texture)
    self.checkedTexture = texture
  end
  function button:GetHighlightTexture()
    return self.highlightTexture
  end
  function button:GetPushedTexture()
    return self.pushedTexture
  end
  function button:GetCheckedTexture()
    return self.checkedTexture
  end

  return button
end

local button = NewButton()
addon:ButtonSkin(button, false)
assert(button.icon.allPoints == button, "plain icon must fill the resized button")
assert(button.normal.hidden and button.normal.texture == nil and button.normal.alpha == 0, "template frame must be hidden")
assert(button.highlightTexture.allPoints == button, "template mouseover texture must fit the button on first load")
assert(button.pushedTexture.allPoints == button, "template pushed texture must fit the button on first load")
assert(button.checkedTexture.allPoints == button, "template checked texture must fit the button on first load")

addon:ButtonSkin(button, true)
assert(button.highlightTexture ~= nil and button.pushedTexture ~= nil, "NOP skin must install its own state textures")
addon:ButtonSkin(button, false)
assert(button.highlightTexture == button.b_htexture and button.highlightTexture.allPoints == button, "template mouseover texture must be restored and fitted after disabling the NOP skin")
assert(button.pushedTexture == button.b_ptexture and button.pushedTexture.allPoints == button, "template pushed texture must be restored and fitted after disabling the NOP skin")
assert(button.checkedTexture.allPoints == button, "template checked texture must stay fitted after disabling the NOP skin")

print("Validated plain button state textures")
