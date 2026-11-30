local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _FocusFrame skin).
local options = {
  name = "_FocusFrame",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Focus Frame",
  order = 4,
  category = "UnitFrames",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
    ["cast_bar"] = {
      name = "",
      order = 2,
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

-- Register the skin for the EllesmereUI focus frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "focus",
  frameNames = {"EllesmereUIUnitFrames_Focus"},
  followUnit = "focus",
  followEvents = {"PLAYER_FOCUS_CHANGED"},
  getBlizzardTextures = function()
    return {
      FocusFrame.TargetFrameContainer.FrameTexture,
    }, {
      FocusFrameSpellBar.Border,
      FocusFrameSpellBar.Background,
    }
  end,
})
