local addonName, addon = ...
local readable = addon.IsReadable
local texture = "Interface\\AddOns\\" .. addonName .. "\\Media\\Chevron"
local cards = {}
local compass
local directions = 0
local elapsed = 0
local spacing = 118

local function createCard()
    local card = CreateFrame("Frame", nil, compass)
    card:SetSize(spacing - 4, 42)
    card:EnableMouse(false)
    local background = card:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0.025, 0.035, 0.055, 0.72)
    card.arrow = CreateFrame("Frame", nil, card)
    card.arrow:SetPoint("LEFT", card, "LEFT", 3, 0)
    card.outline = card.arrow:CreateTexture(nil, "ARTWORK")
    card.outline:SetAllPoints()
    card.outline:SetTexture(texture .. "Outline.tga")
    card.outline:SetVertexColor(0.035, 0.04, 0.055)
    card.fill = card.arrow:CreateTexture(nil, "OVERLAY")
    card.fill:SetAllPoints()
    card.fill:SetTexture(texture .. "Fill.tga")
    card.name = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.name:SetPoint("TOPLEFT", card, "TOPLEFT", 34, -7)
    card.name:SetWidth(77)
    card.name:SetWordWrap(false)
    card.name:SetJustifyH("LEFT")
    card.range = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    card.range:SetPoint("TOPLEFT", card.name, "BOTTOMLEFT", 0, -3)
    return card
end

local function validNumber(value)
    return readable(value) and type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function position(unit)
    if not UnitPosition then return end
    local north, west, _, map = UnitPosition(unit)
    if validNumber(north) and validNumber(west) and validNumber(map) and map >= 0 then
        return north, west, map
    end
end

local function updateDirection(card, north, west, map, facing)
    if UnitIsConnected then
        local online = UnitIsConnected(card.unit)
        if not readable(online) or not online then
            card.range:SetText(readable(online) and "Offline" or "Unknown")
            return false
        end
    end
    local targetNorth, targetWest, targetMap = position(card.unit)
    if not map or targetMap ~= map then
        card.range:SetText("No position")
        return false
    end
    local dn, dw = targetNorth - north, targetWest - west
    local yards = math.sqrt(dn * dn + dw * dw)
    if yards < 1 then
        card.range:SetText("Here")
        return false
    end
    card.range:SetText(("%d yd"):format(math.floor(yards + 0.5)))
    if not validNumber(facing) then return false end
    -- UnitPosition axes point north and west. Our unrotated chevron points down.
    local angle = math.atan2(dw, dn) - facing + math.pi
    card.fill:SetRotation(angle)
    card.outline:SetRotation(angle)
    return true
end

local function refreshDirections()
    directions = 0
    if IsInInstance() or IsInRaid() or not IsInGroup() then
        compass:Hide()
        return
    end
    local north, west, map = position("player")
    local facing = GetPlayerFacing and GetPlayerFacing()
    for _, card in pairs(cards) do
        if card.unit then
            local pointing = updateDirection(card, north, west, map, facing)
            card.arrow:SetShown(pointing)
            if pointing then directions = directions + 1 end
        end
    end
end

local function onUpdate(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 0.1 then
        elapsed = 0
        refreshDirections()
    end
end

function addon.CompassCount()
    return directions
end

function addon.UpdateCompass(unitsByGuid, slots)
    directions = 0
    if not unitsByGuid then
        if compass then compass:Hide() end
        return
    end
    if not compass then
        compass = CreateFrame("Frame", nil, UIParent)
        compass:EnableMouse(false)
        compass:SetPoint("TOP", UIParent, "TOP", 0, -88)
        compass:SetScript("OnUpdate", onUpdate)
    end
    local count = 0
    for slot = 1, 4 do
        local unit = unitsByGuid[slots[slot]]
        local card = cards[slot]
        if unit then
            card = card or createCard()
            cards[slot] = card
            card.unit = unit
            card:ClearAllPoints()
            card:SetPoint("LEFT", compass, "LEFT", count * spacing + 2, 0)
            local size = math.max(18, addon.settings.size)
            card.arrow:SetSize(size, size)
            local r, g, b = addon.MarkerColor(slot, unit)
            card.fill:SetVertexColor(r, g, b)
            card.name:SetTextColor(r, g, b)
            local name = UnitName(unit)
            if not readable(name) or not name then name = "Party " .. slot end
            if addon.settings.showNumbers then name = slot .. ". " .. name end
            card.name:SetText(name)
            card:Show()
            count = count + 1
        elseif card then
            card.unit = nil
            card:Hide()
        end
    end
    compass:SetSize(count * spacing, 42)
    compass:Show()
    refreshDirections()
end
