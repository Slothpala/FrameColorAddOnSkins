local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _PetFrame skin).
local options = {
  name = "_PetFrame",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Pet Frame",
  order = 6,
  category = "UnitFrames",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
  },
}

-- Register the skin for the EllesmereUI pet frame
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "pet",
  frameNames = {"EllesmereUIUnitFrames_Pet"},
  getBlizzardTextures = function()
    return {
      _G.PetFrameTexture,
    }
  end,
})
