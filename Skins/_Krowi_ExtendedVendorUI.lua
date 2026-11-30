local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.DoesAddOnExist("Krowi_ExtendedVendorUI") then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_Krowi_ExtendedVendorUI",
  displayedName = "Krowi's Extended Vendor UI",
  order = 1,
  category = "AddonSkins",
  followSkin = "_MerchantFrame",
}

-- Register the skin.
local skin, success = API.RegisterSkin(options)
if not success then
  return
end

function skin:OnEnable()
  local bordersColor = self:GetLeaderColor("borders")
  local controlsColor = self:GetLeaderColor("controls")
  self:Apply(bordersColor, controlsColor, 1)
end

function skin:OnDisable()
  local color = {1,1,1,1}
  self:Apply(color, color, 0)
end

function skin:Apply(bordersColor, controlsColor, desaturation)
  -- Bottom border.
  for _, texture in pairs({
    KrowiEVU_BottomExtensionLeftBorder,
    KrowiEVU_BottomExtensionMidBorder,
    KrowiEVU_BottomExtensionRightBorder,
  }) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(bordersColor))
  end

  -- Controls.
  for _, texture in pairs({
    KrowiEVU_OptionsButtonTopMiddle,
    KrowiEVU_OptionsButtonTopRight,
    KrowiEVU_OptionsButtonMiddleRight,
    KrowiEVU_OptionsButtonBottomRight,
    KrowiEVU_OptionsButtonBottomMiddle,
    KrowiEVU_OptionsButtonBottomLeft,
    KrowiEVU_OptionsButtonMiddleLeft,
    KrowiEVU_OptionsButtonTopLeft,

    KrowiEVU_FilterButtonTopMiddle,
    KrowiEVU_FilterButtonTopRight,
    KrowiEVU_FilterButtonMiddleRight,
    KrowiEVU_FilterButtonBottomRight,
    KrowiEVU_FilterButtonBottomMiddle,
    KrowiEVU_FilterButtonBottomLeft,
    KrowiEVU_FilterButtonMiddleLeft,
    KrowiEVU_FilterButtonTopLeft,
  }) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(controlsColor))
  end

  for _, box in pairs({
    KrowiEVU_SearchBox,
  }) do
    self:SkinBox(box, controlsColor, desaturation)
  end
end
