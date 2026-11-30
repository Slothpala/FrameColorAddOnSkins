local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.IsAddOnLoaded("Dominos") then
  return
end

local API = private.API

-- Dominos callbacks after which the bars and their buttons may have changed:
-- LAYOUT_LOADED fires once the bars are created (login) and after a profile change,
-- ACTIONBARS_UPDATED after the number or size of the action bars changed.
local REAPPLY_CALLBACKS = {"LAYOUT_LOADED", "ACTIONBARS_UPDATED"}

-- Colors the button borders (NormalTexture) of one Dominos bar.
-- Since Dominos 12 the buttons can't be found by fixed global names anymore:
-- bars 1-8 reuse Blizzard's action buttons, the pet bar reuses Blizzard's pet buttons
-- and which buttons a bar gets depends on the configured bar size (/dom abs).
-- So the buttons are taken from the bar itself.
local function applyToBar(barId, color, desaturation)
  local bar = Dominos.Frame and Dominos.Frame:Get(barId)
  if not (bar and bar.buttons) then
    return
  end

  for _, button in pairs(bar.buttons) do
    local texture = button.NormalTexture or button:GetNormalTexture()
    if texture then
      texture:SetDesaturation(desaturation)
      texture:SetVertexColor(unpack(color))
    end
  end
end

-- Registers the skin for one Dominos bar.
-- barId is the Dominos frame id: the bar number for action bars, "pet" for the pet bar
-- and "class" for the stance bar.
function private.RegisterDominosBarSkin(options, isReplacement, barId)
  local skin, success = API.RegisterSkin(options, isReplacement)
  if not success then
    return
  end

  local function apply()
    applyToBar(barId, skin:GetColor("main"), 1)
  end

  function skin:OnEnable()
    -- The bars may not exist yet when the skin is enabled at login,
    -- in that case LAYOUT_LOADED applies the skin.
    apply()

    -- FrameColor only cleans up its own events and hooks on Disable,
    -- these callbacks are removed in OnDisable.
    for _, callbackName in ipairs(REAPPLY_CALLBACKS) do
      Dominos.RegisterCallback(self, callbackName, apply)
    end
  end

  function skin:OnDisable()
    for _, callbackName in ipairs(REAPPLY_CALLBACKS) do
      Dominos.UnregisterCallback(self, callbackName)
    end

    applyToBar(barId, {1, 1, 1, 1}, 0)
  end
end
