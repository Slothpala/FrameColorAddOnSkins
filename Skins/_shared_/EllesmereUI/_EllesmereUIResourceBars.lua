local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereResourceBarsSkin then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_EllesmereUIResourceBars",
  displayedName = "EllesmereUI Resource Bars",
  category = "HUD",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
  },
}

-- Register the skin for the health, power and class resource bars of EllesmereUI's Resource Bars.
private.RegisterEllesmereResourceBarsSkin(options)
