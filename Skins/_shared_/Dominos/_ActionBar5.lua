local _, private = ...

-- Defined in DominosSkinUtil.lua, nil if the FrameColor API is incompatible or Dominos is not loaded.
if not private.RegisterDominosBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_ActionBar5",
  displayedName = "",
  order = 5,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for Dominos bar 5.
private.RegisterDominosBarSkin(options, true, 5)
