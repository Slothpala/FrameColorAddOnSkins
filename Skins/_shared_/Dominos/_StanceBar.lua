local _, private = ...

-- Defined in DominosSkinUtil.lua, nil if the FrameColor API is incompatible or Dominos is not loaded.
if not private.RegisterDominosBarSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_StanceBar",
  displayedName = "",
  order = 16,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    }
  },
}

-- Register the skin for the Dominos stance bar (frame id "class").
private.RegisterDominosBarSkin(options, true, "class")
