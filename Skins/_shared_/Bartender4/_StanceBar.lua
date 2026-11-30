local _, private = ...

-- Defined in BartenderSkinUtil.lua, nil if the FrameColor API is incompatible or Bartender4 is not loaded.
if not private.RegisterBartenderBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_StanceBar",
  displayedName = "",
  order = 10,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for the Bartender4 stance bar.
private.RegisterBartenderBarSkin(options, true, {
  buttonName = "BT4StanceButton%d",
  first = 1,
  last = 10,
  hooks = {"stanceBar"},
})
