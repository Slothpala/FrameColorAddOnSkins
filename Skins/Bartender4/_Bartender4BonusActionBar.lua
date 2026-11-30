local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.IsAddOnLoaded("Bartender4") then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_Bartender4BonusActionBar",
  displayedName = "Bartender 4 Bonus ActionBar",
  order = 11,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin.
local skin, success = API.RegisterSkin(options)
if not success then
  return
end

function skin:OnEnable()
  self:Apply(self:GetColor("main"), 1)
end

function skin:OnDisable()
  self:Apply({1,1,1,1}, 0)
end

function skin:Apply(color, desaturation)
  local textures = {}

  for i = 13, 24 do
    local texture = _G["BT4Button" .. i .. "NormalTexture"]
    if texture then
      table.insert(textures, texture)
    end
  end

  for _, texture in pairs(textures) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(color))
  end
end
