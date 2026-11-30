local _, private = ...

-- Defined in BartenderSkinUtil.lua, nil if the FrameColor API is incompatible or Bartender4 is not loaded.
if not private.RegisterBartenderBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_Bartender4ClassBar3",
  displayedName = "Bartender 4 Class Bar 3",
  order = 14,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for the Bartender4 bar 9.
private.RegisterBartenderBarSkin(options, false, {
  buttonName = "BT4Button%d",
  first = 97,
  last = 108,
  hooks = {"actionBar"},
})
