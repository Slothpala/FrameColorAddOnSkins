local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _TargetFrameToT skin).
local options = {
  name = "_TargetFrameToT",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Target of Target Frame",
  order = 3,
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

-- Register the skin for the EllesmereUI target of target frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "targettarget",
  frameNames = {"EllesmereUIUnitFrames_TargetTarget"},
  followUnit = "targettarget",
  followEvents = {"PLAYER_TARGET_CHANGED"},
  followUnitEvent = {"UNIT_TARGET", "target"},
  getBlizzardTextures = function()
    return {
      TargetFrameToT.FrameTexture,
    }
  end,
})
