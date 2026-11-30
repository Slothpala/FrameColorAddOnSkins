local _, private = ...

if not private.isAPICompatible then
  return
end

local API = private.API

-- EllesmereUI publishes the private namespace of every loaded module in EllesmereUI._ModuleNS.
-- A module that is not loaded, or that went dormant on an unsupported client, has no entry.
local function getModuleNS(folder)
  local registry = EllesmereUI and EllesmereUI._ModuleNS
  return registry and registry[folder]
end

local WHITE = {1, 1, 1, 1}

local function colorTexture(texture, color, desaturation)
  -- Only real textures: EllesmereUI keeps plain values next to its textures in some tables.
  if type(texture) == "table" and texture.SetVertexColor and texture.SetDesaturation then
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(color))
  end
end

local function colorTextures(textures, color, desaturation)
  for _, texture in ipairs(textures) do
    colorTexture(texture, color, desaturation)
  end
end

-- Adds the textures of a nine-slice piece table (1 - 9). EllesmereUI keeps its layout memo
-- (_rect, _k, _vert ...) in the same tables, so only the array part is read.
local function addPieces(pieces, textures)
  if type(pieces) == "table" then
    for _, piece in ipairs(pieces) do
      table.insert(textures, piece)
    end
  end
end

local UF_FOLDER = "EllesmereUIUnitFrames"
local RB_FOLDER = "EllesmereUIResourceBars"

-------------------------------------------------------------------------------
--  Unit frames
--
--  The skins replace FrameColor's unit frame skins of the same name
--  (_PlayerFrame, _TargetFrame ...) while EllesmereUI's unit frames are
--  loaded, so they keep their place and saved colors in /fc.
--
--  EllesmereUI frames: EllesmereUI draws its "Blizzard Style" (BLIZZARD ART)
--  and "Classic WoW UI" (VANILLA ART) unit frames as an art kit on top of its
--  own frames, these are only colored under one of these styles:
--    frame._blizzArtFrame._art      the frame art (atlas or file)
--    frame._blizzArtFrame._artCut   3 extra art pieces ("Hide Power Bar")
--    frame._blizzLevelBadge         the round level badge (WoW Forever variant)
--    castbar._blizzFrame            the cast bar frame (Blizzard Style), in
--                                   Classic WoW UI only a handle whose nine
--                                   pieces are in ._classicPieces
--    castbar._blizzTextBox          the text box under the cast bar
--    castbar:GetParent()._bgTex     the cast bar background (Blizzard Style)
--  The style is read once per session (ns._ufStyle, latched by ns.UF_Style).
--  The WoW Forever variant (FOREVER ART) reads as "blizzard" there.
--
--  Blizzard frames: a unit can be shown with Blizzard's own frame instead
--  (ns.GetUnitFrameSource(unit) == "blizzard"). That frame is colored like
--  FrameColor's own skin does, since that skin is replaced.
--
--  Player only:
--  * The player's cast bar on the player frame is off by default in
--    EllesmereUI ("Show Player Cast Bar"), the player's cast bar is then the
--    one of the Resource Bars module (ERB_CastBarFrame, own style under
--    Resource Bars, latched in ns._erbCastStyle) or Blizzard's
--    PlayerCastingBarFrame. All of them take the "cast_bar" color.
--      ERB_CastBarFrame._blizzFrame   frame (or handle with ._classicPieces)
--      ERB_CastBarFrame._blizzTextBox text box (Blizzard Style)
--      ERB_CastBarFrame._bg           background (Blizzard Style)
--  * Blizzard's class resource frames (Holy Power, Runes, Soul Shards), which
--    EllesmereUI can show on its player frame or in the Resource Bars, take
--    the "class_power_bar" color like in FrameColor's own skin.
-------------------------------------------------------------------------------

-- True if the unit frames render "Blizzard Style" (incl. the WoW Forever variant) or "Classic WoW UI".
-- ns.UF_Style() is not called here: it latches the style for the session and must be called
-- by EllesmereUI itself first (after its profile is final). Until then nothing is skinned,
-- the hooks apply the skin once EllesmereUI lays out its frames.
local function isUnitFrameStockStyle(ns)
  local style = ns._ufStyle
  return style == "blizzard" or style == "classic"
end

-- Same for the cast bar of the Resource Bars module (not latched by us for the same reason).
local function isResourceCastBarStockStyle(ns)
  local style = ns._erbCastStyle
  return style == "blizzard" or style == "classic"
end

local function getFrameArtTextures(frame, textures)
  local artFrame = frame._blizzArtFrame
  if artFrame then
    table.insert(textures, artFrame._art)
    if artFrame._artCut then
      for _, piece in ipairs(artFrame._artCut) do
        table.insert(textures, piece)
      end
    end
  end

  -- WoW Forever variant: the level sits in a round badge at the frame's bottom corner.
  table.insert(textures, frame._blizzLevelBadge)
end

-- Frame of a cast bar: the stock frame texture, or the nine pieces of the vanilla frame.
local function getCastFrameTextures(castFrame, textures)
  if not castFrame then
    return
  end
  if castFrame._classicPieces then
    addPieces(castFrame._classicPieces, textures)
  else
    table.insert(textures, castFrame)
  end
end

-- Cast bar of an EllesmereUI unit frame.
local function getCastbarTextures(castbar, textures)
  if not castbar then
    return
  end

  getCastFrameTextures(castbar._blizzFrame, textures)

  -- Background and text box only exist as stock art in Blizzard Style (_blizzCast),
  -- in Classic WoW UI the background keeps the user's EllesmereUI color.
  if castbar._blizzCast then
    table.insert(textures, castbar._blizzTextBox)
    local host = castbar:GetParent()
    if host then
      table.insert(textures, host._bgTex)
    end
  end
end

-- Cast bar of the Resource Bars module.
local function getResourceCastBarTextures(ns, textures)
  local castBarFrame = _G.ERB_CastBarFrame
  if not castBarFrame then
    return
  end

  getCastFrameTextures(castBarFrame._blizzFrame, textures)

  -- Background and text box only in Blizzard Style, in Classic WoW UI the background
  -- keeps the user's color and the text box is hidden.
  if ns._erbCastStyle == "blizzard" then
    table.insert(textures, castBarFrame._blizzTextBox)
    table.insert(textures, castBarFrame._bg)
  end
end

-- Blizzard's class resource frames, as in FrameColor's _PlayerFrame skin.
local function getClassPowerTextures(textures)
  local _, class = UnitClass("player")

  if class == "PALADIN" then
    local frame = _G.PaladinPowerBarFrame
    if frame then
      table.insert(textures, frame.Background)
      table.insert(textures, frame.ActiveTexture)
    end
  elseif class == "DEATHKNIGHT" then
    local runes = _G.RuneFrame
    if runes then
      for i = 1, 6 do
        local rune = runes["Rune" .. i]
        if rune then
          table.insert(textures, rune.BG_Active)
          table.insert(textures, rune.BG_Inactive)
        end
      end
    end
  elseif class == "WARLOCK" then
    local soulShards = _G.WarlockPowerFrame
    if soulShards then
      for _, shard in pairs({soulShards:GetChildren()}) do
        table.insert(textures, shard.Background)
      end
    end
  end
end

-- Registers the replacement skin for one or more EllesmereUI unit frames.
-- def.unit: the unit key of EllesmereUI's frame source setting ("player", "boss" ...).
-- def.frameNames: global names of EllesmereUI's frames, e.g. {"EllesmereUIUnitFrames_Player"}.
-- def.getBlizzardTextures: function() returning the main and cast bar textures of Blizzard's frame.
-- def.followUnit / def.followEvents / def.followUnitEvent: for the toggle
--   "follow_unit_class_or_reaction_color" (unit token, events, {event, unit} of a unit event).
-- def.isPlayer: also the Resource Bars cast bar, Blizzard's player cast bar and the class resources.
-- Colors: "main", optional "cast_bar" (else "main") and "class_power_bar" (player).
function private.RegisterEllesmereUnitFrameSkin(options, def)
  if not getModuleNS(UF_FOLDER) then
    return
  end

  -- Replaces FrameColor's skin of the same name.
  local skin, success = API.RegisterSkin(options, true)
  if not success then
    return
  end

  -- EllesmereUI's frames that exist (a unit shown with Blizzard's frame or hidden has none).
  local function getFrames()
    local frames = {}
    for _, name in ipairs(def.frameNames) do
      local frame = _G[name]
      if frame then
        frames[frame] = true
      end
    end
    return frames
  end

  local function applyToFrame(frame, mainColor, castBarColor, desaturation)
    local textures = {}
    getFrameArtTextures(frame, textures)
    colorTextures(textures, mainColor, desaturation)

    textures = {}
    getCastbarTextures(frame.Castbar, textures)
    colorTextures(textures, castBarColor, desaturation)
  end

  -- Blizzard's frame of the unit, only while EllesmereUI shows it.
  local function applyToBlizzardFrame(ns, mainColor, castBarColor, desaturation)
    if type(ns.GetUnitFrameSource) ~= "function" or ns.GetUnitFrameSource(def.unit) ~= "blizzard" then
      return
    end
    local mainTextures, castTextures = def.getBlizzardTextures()
    colorTextures(mainTextures or {}, mainColor, desaturation)
    colorTextures(castTextures or {}, castBarColor, desaturation)
  end

  local function applyToResourceCastBar(rbNS, color, desaturation)
    local textures = {}
    getResourceCastBarTextures(rbNS, textures)
    colorTextures(textures, color, desaturation)
  end

  -- Textures that are always Blizzard art (player only).
  local function applyToPlayerExtras(castBarColor, classPowerColor, desaturation)
    local castbar = _G.PlayerCastingBarFrame
    if castbar then
      colorTextures({castbar.Border, castbar.Background}, castBarColor, desaturation)
    end

    local textures = {}
    getClassPowerTextures(textures)
    colorTextures(textures, classPowerColor, desaturation)
  end

  local function getColor(self, key)
    return options.colors[key] and self:GetColor(key) or self:GetColor("main")
  end

  function skin:OnEnable()
    local ns = getModuleNS(UF_FOLDER)
    if not ns then
      return
    end

    local castBarColor = getColor(self, "cast_bar")
    local follow = def.followUnit and self:GetToggleState("follow_unit_class_or_reaction_color")
    local mainColor = self:GetColor("main")

    -- The class / reaction color of the unit is read again on every apply.
    local function getMainColor()
      if follow then
        return self:GetUnitColor(def.followUnit)
      end
      return mainColor
    end

    local function applyIfStock(frame)
      if isUnitFrameStockStyle(ns) then
        applyToFrame(frame, getMainColor(), castBarColor, 1)
        self.isApplied = true
      end
    end

    local function applyAll()
      for frame in pairs(getFrames()) do
        applyIfStock(frame)
      end
      applyToBlizzardFrame(ns, getMainColor(), castBarColor, 1)
    end

    applyAll()

    if follow then
      for _, event in ipairs(def.followEvents or {}) do
        self:RegisterForEvent(event, applyAll)
      end
      if def.followUnitEvent then
        self:RegisterForUnitEvent(def.followUnitEvent[1], def.followUnitEvent[2], applyAll)
      end
    end

    -- The frame art is painted again when the art changes (layout pass, rare / elite target,
    -- "Hide Power Bar"), new art pieces are created there.
    -- The options preview of EllesmereUI calls it too, only our own frames are colored.
    if type(ns.UF_PaintBlizzArt) == "function" then
      self:HookFunc(ns, "UF_PaintBlizzArt", function(frame)
        if frame and getFrames()[frame] then
          applyIfStock(frame)
        end
      end)
    end

    -- The level badge (WoW Forever variant) is created in the level pass of a layout pass.
    if type(ns.UF_BlizzLevelPass) == "function" then
      self:HookFunc(ns, "UF_BlizzLevelPass", function(frame)
        if frame and getFrames()[frame] then
          applyIfStock(frame)
        end
      end)
    end

    -- The cast bar art is created and seated here (layout pass, unlock mode).
    if type(ns.UF_ApplyBlizzCastbar) == "function" then
      self:HookFunc(ns, "UF_ApplyBlizzCastbar", function(castbar)
        if not castbar then
          return
        end
        for frame in pairs(getFrames()) do
          if frame.Castbar == castbar then
            applyIfStock(frame)
          end
        end
      end)
    end

    if not def.isPlayer then
      return
    end

    applyToPlayerExtras(castBarColor, getColor(self, "class_power_bar"), 1)

    -- The player cast bar of the Resource Bars module.
    local rbNS = getModuleNS(RB_FOLDER)
    if rbNS then
      local function applyResourceCastBarIfStock()
        if isResourceCastBarStockStyle(rbNS) then
          applyToResourceCastBar(rbNS, castBarColor, 1)
          self.isResourceCastBarApplied = true
        end
      end

      applyResourceCastBarIfStock()

      -- Frame, text box and background are (re)painted on every build of the cast bar,
      -- the frame and text box last, here.
      if type(rbNS.ERB_ApplyBlizzCastChrome) == "function" then
        self:HookFunc(rbNS, "ERB_ApplyBlizzCastChrome", applyResourceCastBarIfStock)
      end
    end
  end

  function skin:OnDisable()
    -- FrameColor removes the hooks and events before OnDisable is called.
    local ns = getModuleNS(UF_FOLDER)
    if not ns then
      return
    end

    if self.isApplied then
      for frame in pairs(getFrames()) do
        applyToFrame(frame, WHITE, WHITE, 0)
      end
      self.isApplied = nil
    end

    applyToBlizzardFrame(ns, WHITE, WHITE, 0)

    if not def.isPlayer then
      return
    end

    applyToPlayerExtras(WHITE, WHITE, 0)

    local rbNS = self.isResourceCastBarApplied and getModuleNS(RB_FOLDER)
    if rbNS then
      applyToResourceCastBar(rbNS, WHITE, 0)
    end
    self.isResourceCastBarApplied = nil
  end
end

-------------------------------------------------------------------------------
--  Resource Bars
--
--  The health, power and class resource bars of the Resource Bars module
--  (and WoW Forever's swing timer) wear a frame per bar under "Blizzard
--  Style" and "Classic WoW UI" (Resource Bars > bars style, latched in
--  ns._erbBarsStyle). All of it is painted onto the bar's host frame:
--    host._blizzBarBg               Blizzard Style: the panel (horizontal bar)
--    host._blizzBar9[1 - 9]         Blizzard Style: the turned panel (vertical bar)
--    host._blizzGrpPanel9[1 - 9]    Blizzard Style: "Border Around All" panel
--    host._classicArt._tex          Classic WoW UI: handle of the vanilla frame,
--                                   the pieces are in ._classicPieces
--  ns.ERB_ApplyBlizzBarChrome (every bar, Classic WoW UI goes on to
--  ns.ERB_ApplyClassicBarChrome), ns.ERB_ApplyClassicBarChrome ("Border
--  Around All" in Classic WoW UI) and ns.ERB_ApplyBlizzGroupPanel ("Border
--  Around All" in Blizzard Style) get the host, so the skin colors every host
--  passed in there. The fills, pips, separators and texts stay EllesmereUI's.
--  The player's cast bar is part of the _PlayerFrame skin.
-------------------------------------------------------------------------------

-- True if the resource bars render "Blizzard Style" or "Classic WoW UI" (not latched by us).
local function isResourceBarsStockStyle(ns)
  local style = ns._erbBarsStyle
  return style == "blizzard" or style == "classic"
end

local function getResourceBarHostTextures(host, textures)
  table.insert(textures, host._blizzBarBg)
  addPieces(host._blizzBar9, textures)
  addPieces(host._blizzGrpPanel9, textures)

  local classicArt = host._classicArt
  if classicArt and classicArt._tex then
    addPieces(classicArt._tex._classicPieces, textures)
  end
end

-- Registers the skin for the bars of the Resource Bars module.
function private.RegisterEllesmereResourceBarsSkin(options)
  if not getModuleNS(RB_FOLDER) then
    return
  end

  local skin, success = API.RegisterSkin(options)
  if not success then
    return
  end

  -- Hosts colored by this skin (weak keys: options preview hosts may go away).
  local coloredHosts = setmetatable({}, {__mode = "k"})

  local function applyToHost(host, color, desaturation)
    local textures = {}
    getResourceBarHostTextures(host, textures)
    colorTextures(textures, color, desaturation)
  end

  function skin:OnEnable()
    local ns = getModuleNS(RB_FOLDER)
    if not ns then
      return
    end

    local color = self:GetColor("main")

    local function onChrome(host)
      if type(host) == "table" and isResourceBarsStockStyle(ns) then
        applyToHost(host, color, 1)
        coloredHosts[host] = true
      end
    end

    -- Bars that are already built (and hosts of an earlier enable, e.g. after a color change).
    for _, host in pairs({_G.ERB_HealthBar, _G.ERB_PrimaryBar, _G.ERB_SecondaryFrame, ns._erbGroupHost}) do
      onChrome(host)
    end
    for host in pairs(coloredHosts) do
      onChrome(host)
    end

    for _, funcName in ipairs({"ERB_ApplyBlizzBarChrome", "ERB_ApplyClassicBarChrome", "ERB_ApplyBlizzGroupPanel"}) do
      if type(ns[funcName]) == "function" then
        self:HookFunc(ns, funcName, onChrome)
      end
    end
  end

  function skin:OnDisable()
    -- FrameColor removes the hooks before OnDisable is called.
    for host in pairs(coloredHosts) do
      applyToHost(host, WHITE, 0)
    end
  end
end

-------------------------------------------------------------------------------
--  Action bars
--
--  EllesmereUI builds its own action buttons (ns.barButtons[barKey]), the
--  stance and pet bar reuse Blizzard's buttons. In "Blizzard Style" and
--  "Classic WoW UI" the button frame is the button's NormalTexture (the stock
--  icon frame or the vanilla slot ring). The end caps of a bar are in
--  ns._abChrome[barKey].capL / .capR. Every completed layout pass of a bar
--  ends with EAB:ApplyCooldownFontsForBar(barKey), after the buttons and the
--  caps were (re)built, so the skin is applied again from there.
--  The WoW Forever variant (FOREVER ART) adds a frame behind the bar
--  (ns._abChrome[barKey].border) and dividers between the buttons
--  (.divs[i], three textures each).
--  The style is read live (ns.AB_Style); changing it reloads the UI.
--  The WoW Forever variant reads as "blizzard" there.
-------------------------------------------------------------------------------
local AB_FOLDER = "EllesmereUIActionBars"

-- True if the action bars render "Blizzard Style" (incl. the WoW Forever variant) or "Classic WoW UI".
local function isActionBarStockStyle(ns)
  if type(ns.AB_Style) ~= "function" then
    return false
  end
  local style = ns.AB_Style()
  return style == "blizzard" or style == "classic"
end

local function applyToActionBar(ns, barKey, color, desaturation)
  local buttons = ns.barButtons and ns.barButtons[barKey]
  if buttons then
    for _, button in pairs(buttons) do
      if type(button) == "table" and button.GetNormalTexture then
        colorTexture(button.NormalTexture or button:GetNormalTexture(), color, desaturation)
      end
    end
  end

  local chrome = ns._abChrome and ns._abChrome[barKey]
  if chrome then
    colorTexture(chrome.capL, color, desaturation)
    colorTexture(chrome.capR, color, desaturation)

    -- WoW Forever variant: bar frame and dividers.
    colorTexture(chrome.border, color, desaturation)
    if chrome.divs then
      for _, divider in pairs(chrome.divs) do
        for _, texture in ipairs(divider) do
          colorTexture(texture, color, desaturation)
        end
      end
    end
  end
end

-- The skins replace FrameColor's action bar skins of the same name (the Blizzard bars are hidden
-- while EllesmereUI's action bars are loaded). Not with Bartender4 or Dominos, they replace them too.
local canSkinActionBars = getModuleNS(AB_FOLDER) ~= nil
  and not C_AddOns.IsAddOnLoaded("Bartender4")
  and not C_AddOns.IsAddOnLoaded("Dominos")

-- Registers the skin for one EllesmereUI action bar.
-- barKey: the EllesmereUI bar key ("MainBar", "Bar2" - "Bar10", "StanceBar", "PetBar").
function private.RegisterEllesmereActionBarSkin(options, isReplacement, barKey)
  if not canSkinActionBars then
    return
  end

  local skin, success = API.RegisterSkin(options, isReplacement)
  if not success then
    return
  end

  function skin:OnEnable()
    local ns = getModuleNS(AB_FOLDER)
    if not ns then
      return
    end

    local color = self:GetColor("main")

    local function apply()
      if isActionBarStockStyle(ns) then
        applyToActionBar(ns, barKey, color, 1)
        self.isApplied = true
      end
    end

    -- The bar may not exist yet when the skin is enabled at login, the hook applies the skin then.
    apply()

    if ns.EAB and type(ns.EAB.ApplyCooldownFontsForBar) == "function" then
      self:HookFunc(ns.EAB, "ApplyCooldownFontsForBar", function(_, key)
        if key == barKey then
          apply()
        end
      end)
    end
  end

  function skin:OnDisable()
    -- FrameColor removes the hooks before OnDisable is called.
    local ns = getModuleNS(AB_FOLDER)
    if not (ns and self.isApplied) then
      return
    end
    applyToActionBar(ns, barKey, WHITE, 0)
    self.isApplied = nil
  end
end
