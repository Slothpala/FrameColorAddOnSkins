local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _FocusFrameToT skin).
local options = {
  name = "_FocusFrameToT",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Target of Focus Frame",
  order = 5,
  category = "UnitFrames",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
  },
  toggles = {
    ["follow_unit_class_or_reaction_color"] = {
      name = "",
      isChecked = false,
    },
  },
}

-- Register the skin for the EllesmereUI target of focus frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "focustarget",
  frameNames = {"EllesmereUIUnitFrames_FocusTarget"},
  followUnit = "focustarget",
  followEvents = {"PLAYER_FOCUS_CHANGED"},
  followUnitEvent = {"UNIT_TARGET", "focus"},
  getBlizzardTextures = function()
    return {
      FocusFrameToT.FrameTexture,
    }
  end,
})
