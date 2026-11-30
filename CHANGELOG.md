# **Changelog**
## Version [1.2.0] - 2026-11-30
#### Changed
* Split the skins by client like FrameColor: Skins\_shared_ (Retail and WoW Forever), Skins\_retail_ and Skins\_camelot_.
  * FrameColorAddOnSkins.toc (Retail) loads _shared_ and _retail_, the new FrameColorAddOnSkins_Camelot.toc (WoW Forever) loads _shared_ and _camelot_.
  * All existing skins were developed for Retail and are therefore only loaded on Retail for now. They are moved to _shared_ once they are checked on WoW Forever.
  * Bartender4, Dominos -> moved to _shared_, the skins are now loaded on Retail and WoW Forever.
* Bartender4 and Dominos added to OptionalDeps, so they are always loaded before their skins check whether they are loaded.
* Ported all skins to the reworked FrameColor API (API version 1, FrameColor 4.11.0 or newer):
  * Skins are registered with FrameColor.API.RegisterSkin(options, isReplacement) and OnEnable / OnDisable are defined on the returned skin.
  * Default colors come from FrameColor.API.GetDefaultColor(key) instead of an own copy of the color table.
  * The defaults are no longer updated manually, RegisterSkin does that now (FrameColor.API:UpdateDefaults was removed from the API).
* Init.lua -> checks FrameColor.API.VERSION. With an incompatible FrameColor version no skins are registered and a message is printed in chat.
* Skins -> colors are now passed with unpack(color) instead of color[1], color[2], color[3], color[4].
#### Fixed
* Dominos -> updated for Dominos 12. The bars 1 - 8 now reuse Blizzard's action buttons, the pet bar reuses Blizzard's pet buttons and the buttons of a bar depend on the bar size, so the skins no longer found their buttons or colored the wrong bars.
  * The buttons are now taken from the Dominos bars themselves (new DominosSkinUtil.lua shared by all Dominos skins), which also works with other bar sizes (/dom abs).
  * The skins are applied again after Dominos rebuilds its bars (profile change, number or size of the action bars changed).
* Bartender4 -> updated for Bartender4 4.19.2 (new BartenderSkinUtil.lua shared by all Bartender4 skins):
  * Buttons that Bartender4 creates later (a bar is enabled, its button count is raised, the pet or stance bar is enabled, a new form is learned) are colored right away instead of after the next reload.
  * _ActionBar1 -> the modern "Blizzard Art" (border, button slots, dividers, menu / bag art) is colored again. The skin still used nineSliceParent, which no longer exists in Bartender4 (the art is now under modernArtParent), so only the end caps were colored. The art is also colored when the module is enabled later.
* FrameColorAddOnSkins.toc -> 120100 was in the X-Curse-Project-ID line instead of the Interface line.
* _Krowi_ExtendedVendorUI, Bartender4 / Dominos _ActionBar1 -> the skin files were loaded twice. With the new API this would print a "name is already registered" error.
#### Removed
* FrameColorAddOnSkins.lua -> no longer needed.
* Removed the Baganator skin (_BaganatorBlizzardTheme).

## Version [1.1.3] - 2026-08-09
#### Updated
* Interface version to 120100.

## Version [1.1.2] - 2026-06-21
#### Updated
* Interface version to 120007.

## Version [1.1.1] - 2026-20-23
#### Updated
* Interface version to 120000.

#### Removed
* Removed the WeakAurasOptions skin.

## Version [1.1.0] - 2025-09-01
#### Added
* New Skin: _WorldQuestTab.
* New Skin (Experimental): _BaganatorBlizzardTheme.

### Updated
* Interface version to 110200.

## Version [1.0.2] - 2025-06-23
#### Updated
* Interface version to 110107.

### Version [1.0.1] - 2025-04-30
#### Updated
* Interface version to 110105.

### Version [1.0.0] - 2025-03-16
#### Inital Release
