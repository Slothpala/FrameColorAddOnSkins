local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _TargetFrame skin).
local options = {
  name = "_TargetFrame",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Target Frame",
  order = 2,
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

-- Register the skin for the EllesmereUI target frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "target",
  frameNames = {"EllesmereUIUnitFrames_Target"},
  followUnit = "target",
  followEvents = {"PLAYER_TARGET_CHANGED"},
  getBlizzardTextures = function()
    return {
      TargetFrame.TargetFrameContainer.FrameTexture,
    }, {
      TargetFrameSpellBar.Border,
      TargetFrameSpellBar.Background,
    }
  end,
})
