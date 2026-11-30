local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereActionBarSkin then
  return
end

-- Specify the options.
local options = {
  name = "_ActionBar6",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Action Bar 6",
  order = 6,
  category = "ActionBars",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      -- Same default as FrameColor's action bar skins.
      rgbaValues = {0.22, 0.22, 0.22, 1},
    }
  },
}

-- Register the skin for the EllesmereUI Action Bar 6.
private.RegisterEllesmereActionBarSkin(options, true, "Bar6")
