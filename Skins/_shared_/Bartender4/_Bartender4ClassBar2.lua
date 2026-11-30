local _, private = ...

-- Defined in BartenderSkinUtil.lua, nil if the FrameColor API is incompatible or Bartender4 is not loaded.
if not private.RegisterBartenderBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_Bartender4ClassBar2",
  displayedName = "Bartender 4 Class Bar 2",
  order = 13,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for the Bartender4 bar 8.
private.RegisterBartenderBarSkin(options, false, {
  buttonName = "BT4Button%d",
  first = 85,
  last = 96,
  hooks = {"actionBar"},
})
