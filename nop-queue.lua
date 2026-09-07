-- Optional multi-button openable queue
local _
local assert = _G.assert
local CreateFrame = _G.CreateFrame; assert(CreateFrame ~= nil,'CreateFrame')
local GetContainerItemInfo = _G.GetContainerItemInfo or _G.C_Container.GetContainerItemInfo; assert(GetContainerItemInfo ~= nil,'GetContainerItemInfo')
local GetItemCount = _G.GetItemCount or _G.C_Item.GetItemCount; assert(GetItemCount ~= nil,'GetItemCount')
local IsControlKeyDown = _G.IsControlKeyDown; assert(IsControlKeyDown ~= nil,'IsControlKeyDown')
local LibStub = _G.LibStub; assert(LibStub ~= nil,'LibStub')
local pairs = _G.pairs; assert(pairs ~= nil,'pairs')
local type = _G.type; assert(type ~= nil,'type')

local ADDON, P = ...
local NOP = LibStub("AceAddon-3.0"):GetAddon(ADDON)
local T_BAGS = P.T_BAGS
local TIMER_IDLE = P.TIMER_IDLE

local function ClearSecureAttributes(button)
  button:SetAttribute("type1", nil)
  button:SetAttribute("macrotext1", nil)
  button:SetAttribute("type", nil)
  button:SetAttribute("spell", nil)
  button:SetAttribute("target-item", nil)
  button:SetAttribute("item", nil)
  button:SetAttribute("target-bag", nil)
  button:SetAttribute("target-slot", nil)
end

local function HideTemplateFrame(button)
  if button.normal then
    button.normal:SetTexture(nil)
    button.normal:Hide()
    button.normal:SetAlpha(0)
  end
end

function NOP:QueueCreateButton(index)
  self.queueButtons = self.queueButtons or {}
  if self.queueButtons[index] then return self.queueButtons[index] end

  local name = ADDON .. "_QUEUE_" .. index
  local button = CreateFrame("Button", name, self.frameHiderB, "ActionButtonTemplate,SecureActionButtonTemplate")
  button:SetMovable(false)
  button:RegisterForClicks("AnyUp", "AnyDown")
  button:SetScript("OnEnter", function(bt)
    NOP:QueueSetExpanded(true)
    NOP:ButtonOnEnter(bt)
  end)
  button:SetScript("OnLeave", function(bt)
    NOP:ButtonOnLeave(bt)
    NOP:TimerFire("QueueCollapse", 0.2)
  end)
  button:SetScript("PreClick", function(bt, mouseButton)
    NOP:ButtonPreClick(bt, mouseButton)
    NOP.preClick = true
  end)
  button:SetScript("PostClick", function(bt, mouseButton)
    if mouseButton == "RightButton" then NOP:BlacklistItem(IsControlKeyDown(), bt.itemID) end
    NOP:TimerFire("ItemShowNew", TIMER_IDLE / 3)
  end)
  button:EnableMouse(true)
  button.icon:SetTexture(P.DEFAULT_ICON)
  self:ButtonStore(button)
  self:ButtonBackdrop(button)
  if not (self.masque and self.AceDB.profile.masque) then
    HideTemplateFrame(button)
    button.icon:ClearAllPoints()
    button.icon:SetAllPoints(button)
  end
  button:Hide()
  self.queueButtons[index] = button
  return button
end

function NOP:QueueLayout()
  if not (self.BF and self.AceDB and self.frameHiderB) then return end
  if self:inCombat() then return end
  self.queueButtons = self.queueButtons or {}
  local size = self.BF:GetWidth()
  local spacing = self.AceDB.profile.queueSpacing or 4
  local direction = self.AceDB.profile.queueDirection or "RIGHT"
  local previous = self.BF

  for index = 2, 8 do
    local button = self:QueueCreateButton(index)
    button:SetSize(size, size)
    button:ClearAllPoints()
    if direction == "LEFT" then
      button:SetPoint("RIGHT", previous, "LEFT", -spacing, 0)
    elseif direction == "UP" then
      button:SetPoint("BOTTOM", previous, "TOP", 0, spacing)
    elseif direction == "DOWN" then
      button:SetPoint("TOP", previous, "BOTTOM", 0, -spacing)
    else
      button:SetPoint("LEFT", previous, "RIGHT", spacing, 0)
    end
    previous = button
    if index > (self.AceDB.profile.queueSize or 1) then button:Hide() end
  end
end

function NOP:QueueSetExpanded(expanded)
  if self:inCombat() then return end
  self.queueExpanded = expanded
  if not self.queueButtons then return end
  local maximum = self.AceDB.profile.queueSize or 1
  for index, button in pairs(self.queueButtons) do
    local hasItem = button.itemID ~= nil
    local visible = index <= maximum and hasItem and (expanded or not self.AceDB.profile.queueMouseover)
    button:SetShown(visible)
  end
end

function NOP:QueueCollapse()
  if self:inCombat() then return end
  if not (self.AceDB and self.AceDB.profile.queueMouseover) then return end
  if self.BF and self.BF:IsMouseOver() then return end
  if self.queueButtons then
    for _, button in pairs(self.queueButtons) do
      if button:IsShown() and button:IsMouseOver() then return end
    end
  end
  self:QueueSetExpanded(false)
end

function NOP:QueueShowCandidate(button, candidate)
  ClearSecureAttributes(button)
  local bagData = candidate and T_BAGS[candidate.itemID]
  if not bagData then
    button.itemID = nil
    button:Hide()
    return
  end

  local bagID, slotID = bagData[1], bagData[2]
  local itemInfo = GetContainerItemInfo(bagID, slotID)
  local texture = type(itemInfo) == "table" and itemInfo.iconFileID or itemInfo
  if not texture then
    button.itemID = nil
    button:Hide()
    return
  end

  button.itemID = candidate.itemID
  button.bagID = bagID
  button.slotID = slotID
  button.itemTexture = texture
  button.itemCount = GetItemCount(candidate.itemID)
  button.icon:SetTexture(texture)
  button.count:SetText(button.itemCount > 1 and button.itemCount or "")
  button:SetAttribute("type1", "macro")
  button:SetAttribute("macrotext1", (P.MACRO_ACTIVE):format(candidate.itemID))
  button:SetAttribute("type2", nil)
end

function NOP:QueueUpdate(candidates)
  if not (self.BF and self.AceDB) then return end
  self.queueCandidates = candidates or {}
  self:QueueLayout()
  local maximum = self.AceDB.profile.queueSize or 1
  local candidateIndex = 2
  for index = 2, 8 do
    local button = self.queueButtons[index]
    local candidate
    while index <= maximum and self.queueCandidates[candidateIndex] do
      local possible = self.queueCandidates[candidateIndex]
      candidateIndex = candidateIndex + 1
      -- Lockpicking and disenchanting need spell-target attributes managed by
      -- the primary button. Keep secondary queue buttons to direct-use items.
      if not (P.T_PICK[possible.itemID] or self.T_DISENCHANT_ITEMS[possible.itemID]) then
        candidate = possible
        break
      end
    end
    self:QueueShowCandidate(button, candidate)
  end
  self:QueueSetExpanded(not self.AceDB.profile.queueMouseover)
end

function NOP:QueueRestyle()
  if not self.queueButtons then return end
  for _, button in pairs(self.queueButtons) do
    if self.masque and self.AceDB.profile.masque then
      self:ButtonSkin(button, true)
    elseif self.AceDB.profile.skinButton then
      HideTemplateFrame(button)
      self:ButtonSkin(button, true)
    else
      HideTemplateFrame(button)
      self:ButtonSkin(button, false)
      button.icon:ClearAllPoints()
      button.icon:SetAllPoints(button)
    end
  end
  self:QueueLayout()
end
