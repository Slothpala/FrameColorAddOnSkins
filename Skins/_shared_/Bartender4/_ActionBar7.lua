local _, private = ...

-- Defined in BartenderSkinUtil.lua, nil if the FrameColor API is incompatible or Bartender4 is not loaded.
if not private.RegisterBartenderBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_ActionBar7",
  displayedName = "",
  order = 7,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for the Bartender4 bar 14.
private.RegisterBartenderBarSkin(options, true, {
  buttonName = "BT4Button%d",
  first = 157,
  last = 168,
  hooks = {"actionBar"},
})
