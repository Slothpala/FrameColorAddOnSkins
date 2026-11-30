local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _PlayerFrame skin).
local options = {
  name = "_PlayerFrame",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Player Frame",
  order = 1,
  category = "UnitFrames",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
    ["class_power_bar"] = {
      name = "",
      order = 2,
      rgbaValues = API.GetDefaultColor("main"),
    },
    ["cast_bar"] = {
      name = "",
      order = 3,
      rgbaValues = API.GetDefaultColor("main"),
    },
  },
}

-- Register the skin for the EllesmereUI player frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "player",
  frameNames = {"EllesmereUIUnitFrames_Player"},
  isPlayer = true,
  -- Blizzard's player cast bar is colored for the player in any case (EllesmereUISkinUtil.lua).
  getBlizzardTextures = function()
    local container = PlayerFrame.PlayerFrameContainer
    return {
      container.FrameTexture,
      container.AlternatePowerFrameTexture,
      container.VehicleFrameTexture,
      _G.PlayerFrameGroupIndicatorLeft,
      _G.PlayerFrameGroupIndicatorMiddle,
      _G.PlayerFrameGroupIndicatorRight,
    }
  end,
})
