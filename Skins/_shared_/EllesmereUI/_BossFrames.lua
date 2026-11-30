local _, private = ...

-- Defined in EllesmereUISkinUtil.lua, nil if the FrameColor API is incompatible.
if not private.RegisterEllesmereUnitFrameSkin then
  return
end

local API = private.API

-- Specify the options (replaces FrameColor's _BossFrames skin).
local options = {
  name = "_BossFrames",
  -- Shown with this name from FrameColor 4.11.1 on, older versions show the name of the replaced skin.
  displayedName = "EllesmereUI Boss Frames",
  order = 8,
  category = "UnitFrames",
  colors = {
    ["main"] = {
      name = "",
      order = 1,
      rgbaValues = API.GetDefaultColor("main"),
    },
  },
}

-- Register the skin for the EllesmereUI boss frames
-- (and Blizzard's frame while EllesmereUI shows that one for the unit).
private.RegisterEllesmereUnitFrameSkin(options, {
  unit = "boss",
  frameNames = {
    "EllesmereUIUnitFrames_Boss1",
    "EllesmereUIUnitFrames_Boss2",
    "EllesmereUIUnitFrames_Boss3",
    "EllesmereUIUnitFrames_Boss4",
    "EllesmereUIUnitFrames_Boss5",
  },
  getBlizzardTextures = function()
    local textures = {}
    for i = 1, 5 do
      local frame = _G["Boss" .. i .. "TargetFrame"]
      if frame then
        table.insert(textures, frame.TargetFrameContainer.FrameTexture)
      end
    end
    return textures
  end,
})
