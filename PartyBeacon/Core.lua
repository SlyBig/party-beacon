local addonName, addon = ...
local events = CreateFrame("Frame")
local markers = {}
local partySlots = {}
local refreshQueued = false
local mediaPath = "Interface\\AddOns\\" .. addonName .. "\\Media\\"
local friendlyNameplatesCVar = "nameplateShowFriendlyPlayers"

addon.shapes = { "Chevron", "Diamond", "Dot" }
addon.colorModes = { "Custom", "Class", "Party slot" }
addon.sizeRange = { 10, 28 }
addon.heightRange = { 0, 24 }

local slotColors = {
    { 0.25, 0.92, 1.00 },
    { 1.00, 0.74, 0.24 },
    { 0.58, 1.00, 0.40 },
    { 1.00, 0.53, 0.85 },
}

local function choice(value, choices)
    for _, option in ipairs(choices) do
        if value == option then
            return option
        end
    end
    return choices[1]
end

local function bounded(value, fallback, low, high)
    if type(value) ~= "number" or value ~= value then
        return fallback
    end
    return math.floor(math.max(low, math.min(high, value)) + 0.5)
end

local function colorChannel(value, fallback)
    if type(value) ~= "number" or value ~= value then
        return fallback
    end
    return math.max(0, math.min(1, value))
end

local function loadSettings(saved)
    saved = type(saved) == "table" and saved or {}
    local color = type(saved.color) == "table" and saved.color or {}
    return {
        enabled = saved.enabled ~= false,
        alwaysCompass = saved.alwaysCompass == true,
        showNumbers = saved.showNumbers == true,
        shape = choice(saved.shape, addon.shapes),
        colorMode = choice(saved.colorMode, addon.colorModes),
        size = bounded(saved.size, 16, unpack(addon.sizeRange)),
        height = bounded(saved.height, 6, unpack(addon.heightRange)),
        color = {
            colorChannel(color[1], slotColors[1][1]),
            colorChannel(color[2], slotColors[1][2]),
            colorChannel(color[3], slotColors[1][3]),
        },
    }
end

local function isReadable(value)
    return not issecretvalue or not issecretvalue(value)
end
addon.IsReadable = isReadable

function addon.CreateMarker(parent)
    local marker = CreateFrame("Frame", nil, parent)
    marker:EnableMouse(false)
    marker:Hide()

    marker.outline = marker:CreateTexture(nil, "ARTWORK")
    marker.outline:SetAllPoints()
    marker.outline:SetVertexColor(0.035, 0.04, 0.055)

    marker.fill = marker:CreateTexture(nil, "OVERLAY")
    marker.fill:SetAllPoints()
    marker.number = marker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    marker.number:SetPoint("BOTTOMLEFT", marker, "CENTER", 3, 1)
    marker.number:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    marker.number:SetTextColor(1, 1, 1)
    return marker
end

function addon.MarkerColor(slot, partyUnit)
    local settings = addon.settings
    if settings.colorMode == "Party slot" then
        return unpack(slotColors[slot])
    end
    if settings.colorMode == "Class" then
        local _, class = UnitClass(partyUnit)
        local color = isReadable(class) and class and RAID_CLASS_COLORS[class]
        if color then
            return color.r, color.g, color.b
        end
    end
    return unpack(settings.color)
end

function addon.StyleMarker(marker, anchor, slot, partyUnit)
    local settings = addon.settings
    local texture = mediaPath .. settings.shape
    marker:SetSize(settings.size, settings.size)
    marker:ClearAllPoints()
    marker:SetPoint("BOTTOM", anchor, "TOP", 0, settings.height)
    marker.outline:SetTexture(texture .. "Outline.tga")
    marker.fill:SetTexture(texture .. "Fill.tga")
    marker.fill:SetVertexColor(addon.MarkerColor(slot, partyUnit))
    marker.number:SetText(tostring(slot))
    marker.number:SetShown(settings.showNumbers)
end

local function hideMarker(marker)
    marker:Hide()
    marker:ClearAllPoints()
    marker:SetParent(UIParent)
    marker.unit = nil
end

local function findPartySlot(unit, partyGuids)
    if not isReadable(unit) or not unit or unit == "player" then
        return nil
    end
    local guid = UnitGUID(unit)
    if isReadable(guid) and guid then
        return partyGuids[guid]
    end
end

local function updatePartySlots()
    if not IsInGroup() or IsInRaid() then
        partySlots = {}
        return {}
    end

    local playerGuid = UnitGUID("player")
    if not isReadable(playerGuid) or not playerGuid then
        return {}
    end
    local unitsByGuid, orderedGuids = {}, {}
    for index = 1, GetNumSubgroupMembers() do
        local unit = "party" .. index
        local guid = UnitGUID(unit)
        if not isReadable(guid) or not guid then
            return {}
        end
        if guid ~= playerGuid and not unitsByGuid[guid] then
            unitsByGuid[guid] = unit
            orderedGuids[#orderedGuids + 1] = guid
        end
    end

    local partyGuids = {}
    for slot = 1, 4 do
        local guid = partySlots[slot]
        if guid and unitsByGuid[guid] then
            partyGuids[guid] = slot
        else
            partySlots[slot] = nil
        end
    end
    local nextSlot = 1
    for _, guid in ipairs(orderedGuids) do
        if not partyGuids[guid] then
            while partySlots[nextSlot] do
                nextSlot = nextSlot + 1
            end
            partySlots[nextSlot] = guid
            partyGuids[guid] = nextSlot
        end
    end
    return partyGuids, unitsByGuid
end

local function friendlyNameplateSetting()
    if not C_CVar or not C_CVar.GetCVar then return end
    local value = C_CVar.GetCVar(friendlyNameplatesCVar)
    if not isReadable(value) then return end
    if value == nil then
        value = C_CVar.GetCVar("nameplateShowFriends")
    end
    if isReadable(value) then return value end
end

local function useCompass()
    return addon.settings.alwaysCompass or friendlyNameplateSetting() ~= "1"
        or not C_NamePlate or not C_NamePlate.GetNamePlates
end

local function visiblePartyPlates(partyGuids, unitsByGuid)
    local plates, eligibleCount, shownCount = {}, 0, 0
    if not next(partyGuids) then
        return plates, eligibleCount, shownCount
    end
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        if not plate:IsForbidden() and plate:IsShown() then
            local unit = plate:GetUnit()
            local slot = findPartySlot(unit, partyGuids)
            if slot and not plates[slot] then
                eligibleCount = eligibleCount + 1
                local raidIcon = GetRaidTargetIndex(unit)
                local canMark = isReadable(raidIcon) and not raidIcon
                plates[slot] = {
                    plate = plate,
                    unit = unit,
                    partyUnit = unitsByGuid[partySlots[slot]],
                    canMark = canMark,
                }
                if canMark then
                    shownCount = shownCount + 1
                end
            end
        end
    end
    return plates, eligibleCount, shownCount
end

function addon.RefreshMarkers()
    local partyGuids, unitsByGuid = updatePartySlots()
    local plates = {}
    local active = addon.settings.enabled and not IsInInstance() and next(partyGuids)
    local compass = active and useCompass()
    addon.UpdateCompass(compass and unitsByGuid, partySlots)
    if active and not compass then
        plates = visiblePartyPlates(partyGuids, unitsByGuid)
    end
    for slot = 1, 4 do
        local entry = plates[slot]
        local marker = markers[slot]
        if entry and entry.canMark then
            if not marker then
                marker = addon.CreateMarker(UIParent)
                markers[slot] = marker
            end
            marker:SetParent(entry.plate)
            marker:SetFrameLevel(entry.plate:GetFrameLevel() + 5)
            marker.unit = entry.unit
            addon.StyleMarker(marker, entry.plate, slot, entry.partyUnit)
            marker:Show()
        elseif marker and marker.unit then
            hideMarker(marker)
        end
    end
end

function addon.PrintStatus()
    local setting = friendlyNameplateSetting()
    local nameplates = setting == "1" and "on" or setting == "0" and "off" or "unknown"
    local enabled = addon.settings.enabled
    local partyGuids, unitsByGuid = updatePartySlots()
    local visible, shown = 0, 0
    local scope = "open-world party"
    print(("Party Beacon: %s. Friendly player nameplates: %s."):format(enabled and "enabled" or "disabled", nameplates))
    if IsInInstance() then
        scope = "markers unavailable in instances"
    elseif IsInRaid() then
        scope = "markers unavailable in raids"
    elseif not IsInGroup() then
        scope = "solo"
    elseif useCompass() then
        print(("Party Beacon: compass. Directions shown: %d."):format(addon.CompassCount()))
        return
    else
        local _
        _, visible, shown = visiblePartyPlates(partyGuids, unitsByGuid)
    end
    print(("Party Beacon: %s. Visible party nameplates: %d. Markers shown: %d."):format(scope, visible, enabled and shown or 0))
end

function addon.ResetSettings()
    PartyBeaconDB = loadSettings()
    addon.settings = PartyBeaconDB
end

local function queueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0, function()
        refreshQueued = false
        addon.RefreshMarkers()
    end)
end

events:SetScript("OnEvent", function(_, event, unit)
    if event == "ADDON_LOADED" then
        if unit ~= addonName then
            return
        end
        PartyBeaconDB = loadSettings(PartyBeaconDB)
        addon.settings = PartyBeaconDB
        addon.RegisterSettings()
        events:UnregisterEvent(event)
    elseif event == "UNIT_NAME_UPDATE" and (not isReadable(unit) or not unit or not unit:match("^party%d$")) then
        return
    elseif event == "NAME_PLATE_UNIT_REMOVED" and isReadable(unit) then
        for _, marker in pairs(markers) do
            if marker.unit == unit then
                hideMarker(marker)
            end
        end
    elseif event == "CVAR_UPDATE" and unit ~= friendlyNameplatesCVar
        and unit ~= "nameplateShowFriends" and unit ~= "nameplateShowOnlyNameForFriendlyPlayerUnits" then
        return
    end
    if addon.settings then
        queueRefresh()
    end
end)

for _, event in ipairs({
    "ADDON_LOADED",
    "PLAYER_ENTERING_WORLD",
    "GROUP_ROSTER_UPDATE",
    "UNIT_NAME_UPDATE",
    "NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED",
    "RAID_TARGET_UPDATE",
    "PLAYER_REGEN_ENABLED",
    "CVAR_UPDATE",
}) do
    events:RegisterEvent(event)
end
