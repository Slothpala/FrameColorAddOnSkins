local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereActionBarSkin then
  return
end

-- Specify the options.
local options = {
  name = "_ActionBar1",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Action Bar 1",
  order = 1,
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

-- Register the skin for the EllesmereUI Action Bar 1.
private.RegisterEllesmereActionBarSkin(options, true, "MainBar")
