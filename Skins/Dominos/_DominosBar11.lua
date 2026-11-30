local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.IsAddOnLoaded("Dominos") then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_DominosBar11",
  displayedName = "Dominos Bar 11",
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

  for i = 121, 132 do
    local texture = _G["DominosActionButton" .. i .. "NormalTexture"]
    if texture then
      table.insert(textures, texture)
    end
  end

  for _, texture in pairs(textures) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(color))
  end
end
