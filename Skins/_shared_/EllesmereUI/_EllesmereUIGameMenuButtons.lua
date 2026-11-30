local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.IsAddOnLoaded("EllesmereUI") then
  return
end

local API = private.API

-- Specify the options. Follows FrameColor's game menu skin and takes its colors.
local options = {
  name = "_EllesmereUIGameMenuButtons",
  displayedName = "EllesmereUI Game Menu Buttons",
  order = 23.1,
  category = "Windows",
  followSkin = "_GameMenuFrame",
}

-- Register the skin.
local skin, success = API.RegisterSkin(options)
if not success then
  return
end

-- The buttons EllesmereUI adds to the game menu (pause menu), made from Blizzard's
-- MainMenuFrameButtonTemplate like the menu's own buttons. EllesmereUI creates them once at login.
local BUTTON_NAMES = {
  "EllesmereUI_GameMenuButton",
  "EllesmereUI_UnlockMenuButton",
}

-- Highlight textures as in FrameColor's _GameMenuFrame skin.
local HIGHLIGHT_SKINNED = "auctionhouse-nav-button-select"
local HIGHLIGHT_DEFAULT = "128-RedButton-Highlight"

-- EllesmereUI's Blizzard Skin draws these buttons itself ("Reskin Pause Menu", on by default)
-- and hides the template textures. Same check as EllesmereUI does when it creates the buttons.
local function isReskinnedByEllesmereUI()
  return C_AddOns.IsAddOnLoaded("EllesmereUIBlizzardSkin")
    and not (EllesmereUIDB and EllesmereUIDB.reskinGameMenu == false)
end

local function skinButton(button, color, highlightColor, highlightPath, desaturation)
  -- Retail and WoW Forever name the middle piece differently.
  for _, key in ipairs({"Left", "Center", "Middle", "Right"}) do
    local texture = button[key]
    if texture and texture.SetVertexColor then
      texture:SetDesaturation(desaturation)
      texture:SetVertexColor(unpack(color))
    end
  end

  button:SetHighlightTexture(highlightPath)
  local highlightTexture = button:GetHighlightTexture()
  if highlightTexture then
    highlightTexture:SetDesaturation(desaturation)
    highlightTexture:SetVertexColor(unpack(highlightColor))
  end
end

local function applyToButtons(color, highlightColor, highlightPath, desaturation)
  for _, name in ipairs(BUTTON_NAMES) do
    local button = _G[name]
    if button then
      skinButton(button, color, highlightColor, highlightPath, desaturation)
    end
  end
end

function skin:OnEnable()
  if isReskinnedByEllesmereUI() then
    return
  end

  local controlsColor = self:GetLeaderColor("controls")
  local highlightColor = self:GetLeaderColor("button_highlight")

  local function apply()
    applyToButtons(controlsColor, highlightColor, HIGHLIGHT_SKINNED, 1)
    self.isApplied = true
  end

  apply()

  -- The buttons may not exist yet when the skin is enabled at login.
  if GameMenuFrame then
    self:HookScript(GameMenuFrame, "OnShow", apply)
  end
end

function skin:OnDisable()
  -- FrameColor removes the hooks before OnDisable is called.
  if not self.isApplied then
    return
  end
  applyToButtons({1, 1, 1, 1}, {1, 1, 1, 1}, HIGHLIGHT_DEFAULT, 0)
  self.isApplied = nil
end
