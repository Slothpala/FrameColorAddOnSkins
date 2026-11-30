local _, private = ...

if not private.isAPICompatible then
  return
end

if not C_AddOns.DoesAddOnExist("WorldQuestTab") then
  return
end

local API = private.API

-- Specify the options.
local options = {
  name = "_WorldQuestTab",
  displayedName = "World Quest Tab",
  order = 1,
  category = "AddonSkins",
  followSkin = "_WorldMapFrame",
}

-- Register the skin.
local skin, success = API.RegisterSkin(options)
if not success then
  return
end

function skin:OnEnable()
  local tabsColor = self:GetLeaderColor("tabs")
  local controlsColor = self:GetLeaderColor("controls")
  self:Apply(tabsColor, controlsColor, 1)
end

function skin:OnDisable()
  local color = {1,1,1,1}
  self:Apply(color, color, 0)
end

function skin:Apply(tabsColor, controlsColor, desaturation)
  -- Controls.
  for _, scrollFrame in pairs({
    WQT_ListContainer,
  }) do
    self:SkinScrollBarOf(scrollFrame, controlsColor, desaturation)
  end

  for _, texture in pairs({
    WQT_ListContainer.SortDropdown.Background,
    WQT_ListContainer.FilterDropdown.Background,
  }) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(controlsColor))
  end

  -- Tabs.
  for _, texture in pairs({
    WQT_QuestMapTab.Background
  }) do
    texture:SetDesaturation(desaturation)
    texture:SetVertexColor(unpack(tabsColor))
  end
end
