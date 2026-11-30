local _, private = ...

-- Defined in BartenderSkinUtil.lua, nil if the FrameColor API is incompatible or Bartender4 is not loaded.
if not private.RegisterBartenderBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_ActionBar1",
  displayedName = "",
  order = 1,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Textures of Bartender4's "Blizzard Art" bar (modern and classic end caps, modern border,
-- button slots, dividers and the menu / bag art). The bar only exists while the module is enabled.
local function getBlizzardArtTextures(skin)
  local module = Bartender4:GetModule("BlizzardArt", true)
  local bar = module and module.bar
  if not bar then
    return {}
  end

  local textures = {bar.leftCap, bar.rightCap, bar.modernArtBorder}

  for _, parent in pairs({bar.modernArtParent, bar.nineSliceMenuBagParent}) do
    for _, texture in pairs(skin:GetAllChildRegionsOf(parent, {Texture = true})) do
      table.insert(textures, texture)
    end
  end

  return textures
end

-- Register the skin for the Bartender4 bar 1.
private.RegisterBartenderBarSkin(options, true, {
  buttonName = "BT4Button%d",
  first = 1,
  last = 12,
  hooks = {"actionBar", "blizzardArt"},
  getExtraTextures = getBlizzardArtTextures,
})
