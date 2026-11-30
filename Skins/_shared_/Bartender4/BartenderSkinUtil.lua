local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.IsAddOnLoaded("Bartender4") then
  return
end

local API = private.API

local function getModule(name)
  return Bartender4:GetModule(name, true)
end

-- Functions after which Bartender4 may have created new buttons or artwork, so the skins are applied again.
-- Bartender4 creates the buttons of a bar only when the bar is enabled or its button count is raised,
-- the pet and stance bar when their module is enabled, and new stance buttons when a new form is learned.
-- SetButtons is an alias of UpdateButtons that the options call directly, so it is hooked separately.
local HOOKS = {
  actionBar = {
    {Bartender4.ActionBar, "UpdateButtons"},
    {Bartender4.ActionBar, "SetButtons"},
  },
  petBar = {
    {getModule("PetBar"), "ApplyConfig"},
  },
  stanceBar = {
    {getModule("StanceBar"), "ApplyConfig"},
    {getModule("StanceBar"), "CreateStanceButton"},
  },
  blizzardArt = {
    {getModule("BlizzardArt"), "ApplyConfig"},
  },
}

local function colorTexture(texture, color, desaturation)
  if texture and texture.SetVertexColor then
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(color))
  end
end

-- Registers the skin for one Bartender4 bar.
-- bar.buttonName, bar.first, bar.last: global names of the buttons, e.g. "BT4Button%d", 61, 72.
-- bar.hooks: keys of HOOKS that apply the skin again.
-- bar.getExtraTextures: optional function(skin) that returns more textures to color.
function private.RegisterBartenderBarSkin(options, isReplacement, bar)
  local skin, success = API.RegisterSkin(options, isReplacement)
  if not success then
    return
  end

  function skin:Apply(color, desaturation)
    for i = bar.first, bar.last do
      local button = _G[bar.buttonName:format(i)]
      if button then
        colorTexture(button.NormalTexture or button:GetNormalTexture(), color, desaturation)
      end
    end

    if bar.getExtraTextures then
      for _, texture in pairs(bar.getExtraTextures(self)) do
        colorTexture(texture, color, desaturation)
      end
    end
  end

  local function apply()
    skin:Apply(skin:GetColor("main"), 1)
  end

  function skin:OnEnable()
    -- The bars may not exist yet when the skin is enabled at login, the hooks apply the skin then.
    apply()

    for _, key in ipairs(bar.hooks) do
      for _, hook in ipairs(HOOKS[key]) do
        local target, funcName = hook[1], hook[2]
        -- Skip hooks whose target doesn't exist in this Bartender4 version.
        if type(target) == "table" and type(target[funcName]) == "function" then
          self:HookFunc(target, funcName, apply)
        end
      end
    end
  end

  function skin:OnDisable()
    -- FrameColor removes the hooks before OnDisable is called.
    self:Apply({1, 1, 1, 1}, 0)
  end
end
