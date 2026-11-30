local addonName, private = ...

-- Version of the FrameColor API these skins are written for (see API.md of FrameColor).
local REQUIRED_API_VERSION = 1

local API = FrameColor and FrameColor.API

private.API = API
-- Every skin checks this flag and is not registered if the API does not match.
private.isAPICompatible = type(API) == "table" and API.VERSION == REQUIRED_API_VERSION

if not private.isAPICompatible then
  -- Tell the user once the chat is ready why no skins are available.
  local frame = CreateFrame("Frame")
  frame:RegisterEvent("PLAYER_LOGIN")
  frame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local title = C_AddOns.GetAddOnMetadata(addonName, "Title") or addonName
    local found = type(API) == "table" and tostring(API.VERSION) or "none"
    print(string.format(
      "|cffff8000%s|r: The installed FrameColor version is not compatible (API version %s, required %d). Please update FrameColor and %s. The skins are disabled.",
      title, found, REQUIRED_API_VERSION, title
    ))
  end)
end
