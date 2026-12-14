-- Run from the repository root with Lua 5.1: lua tests/party_slots.lua
local party = {}
local byNameplate = {}
local visiblePlates = {}
local raidTargets = {}
local markerFrames = {}
local chat = {}
local enabledNameplates = "1"
local inInstance = false
local inRaid = false
local eventFrame
local compass
local positions = { player = { 100, 100, 0, 1 }, party1 = { 110, 100, 0, 1 }, party2 = { 100, 90, 0, 1 } }
local facing = 0
local secret = {}
local offline = {}
function issecretvalue(value) return value == secret end
function UnitName(unit) return UnitGUID(unit) end
function UnitPosition(unit) return unpack(positions[unit] or {}) end
function GetPlayerFacing() return facing end
function UnitIsConnected(unit) return not offline[unit] end
local noop = function() end

local function region()
    return setmetatable({
        SetText = function(self, text) self.text = text end,
        SetShown = function(self, shown) self.shown = shown end,
        SetRotation = function(self, angle) self.rotation = angle end,
    }, { __index = function() return noop end })
end

function CreateFrame(_, _, parent)
    local frame = region()
    frame.parent = parent
    frame.SetParent = function(self, value) self.parent = value end
    frame.CreateTexture = region
    frame.CreateFontString = region
    frame.SetScript = function(self, event, callback)
        self.callback = callback
        if event == "OnUpdate" then compass = self end
    end
    frame.Show = function(self) self.shown = true end
    frame.Hide = function(self) self.shown = false end
    if parent then
        markerFrames[#markerFrames + 1] = frame
    else
        eventFrame = frame
    end
    return frame
end

UIParent = {}
STANDARD_TEXT_FONT = "Font"
C_Timer = { After = function(_, callback) callback() end }
C_CVar = { GetCVar = function() return enabledNameplates end }
C_NamePlate = { GetNamePlates = function() return visiblePlates end }
function IsInGroup() return #party > 0 end
function GetNumSubgroupMembers() return #party end
function IsInRaid() return inRaid end
function IsInInstance() return inInstance end
function GetRaidTargetIndex(unit) return raidTargets[unit] end
function UnitGUID(unit)
    if unit == "player" then return "Self" end
    local index = unit:match("^party(%d)$")
    return index and party[tonumber(index)] or byNameplate[unit]
end
function print(line) chat[#chat + 1] = line end

local function plate(unit, guid, forbidden)
    byNameplate[unit] = guid
    visiblePlates[#visiblePlates + 1] = {
        GetUnit = function() return unit end,
        GetFrameLevel = function() return 1 end,
        IsShown = function() return true end,
        IsForbidden = function() return forbidden end,
    }
end

local function markerNumber(unit)
    for _, marker in ipairs(markerFrames) do
        if marker.shown and marker.unit == unit then
            return marker.number.text, marker.number.shown
        end
    end
end

local addon = { RegisterSettings = noop }
assert(loadfile("PartyBeacon/Settings.lua"))
assert(loadfile("PartyBeacon/Core.lua"))("PartyBeacon", addon)
assert(loadfile("PartyBeacon/Compass.lua"))("PartyBeacon", addon)
eventFrame.callback(nil, "ADDON_LOADED", "PartyBeacon")
assert(addon.settings.showNumbers == false)
addon.settings.showNumbers = true

plate("nameplate1", "Self")
plate("nameplate2", "A")
plate("nameplate3", "B")
plate("nameplate4", "B", true)
plate("nameplate5", "C")
party = { "A", "B" }
addon.RefreshMarkers()
assert(markerNumber("nameplate1") == nil)
assert(markerNumber("nameplate2") == "1")
local number, numberShown = markerNumber("nameplate3")
assert(number == "2" and numberShown == true)
assert(markerNumber("nameplate4") == nil and markerNumber("nameplate5") == nil)

party = { "B", "A" }
addon.RefreshMarkers()
assert(markerNumber("nameplate2") == "1" and markerNumber("nameplate3") == "2")
party = { "B" }
addon.RefreshMarkers()
assert(markerNumber("nameplate2") == nil and markerNumber("nameplate3") == "2")
party = { "B", "C" }
addon.RefreshMarkers()
assert(markerNumber("nameplate5") == "1")

raidTargets.nameplate3 = 8
addon.RefreshMarkers()
assert(markerNumber("nameplate3") == nil)
addon.PrintStatus()
assert(chat[#chat]:find("Visible party nameplates: 2. Markers shown: 1.", 1, true))
raidTargets.nameplate3 = nil

enabledNameplates = "0"
eventFrame.callback(nil, "CVAR_UPDATE", "nameplateShowFriendlyPlayers")
assert(markerNumber("nameplate5") == nil)
addon.PrintStatus()
assert(chat[#chat - 1]:find("nameplates: off", 1, true))
assert(compass.shown and addon.CompassCount() == 2)
local function cardFor(unit)
    for _, frame in ipairs(markerFrames) do
        if frame.parent == compass and frame.unit == unit then return frame end
    end
end
local first, second = cardFor("party1"), cardFor("party2")
assert(first.name.text == "2. B" and second.name.text == "1. C")
assert(first.range.text == "10 yd" and first.arrow.shown)
assert(math.abs(first.fill.rotation - math.pi) < 0.001)
assert(math.abs(second.fill.rotation - math.pi / 2) < 0.001)
facing = math.pi / 2
compass.callback(compass, 0.11)
assert(math.abs(first.fill.rotation - math.pi / 2) < 0.001)
positions.party1[4] = 2
positions.party2[1] = secret
compass.callback(compass, 0.11)
assert(not first.arrow.shown and not second.arrow.shown and addon.CompassCount() == 0)
positions.party1 = { 100, 100, 0, 1 }
offline.party2 = true
compass.callback(compass, 0.11)
assert(first.range.text == "Here" and second.range.text == "Offline")
offline.party2 = nil
positions.party2 = { 100, 90, 0, 1 }
facing = nil
compass.callback(compass, 0.11)
assert(second.range.text == "10 yd" and not second.arrow.shown)
facing = 0
local platesAPI = C_NamePlate
C_NamePlate = nil
enabledNameplates = "1"
addon.RefreshMarkers()
assert(compass.shown and addon.CompassCount() == 1)
C_NamePlate = platesAPI
addon.settings.alwaysCompass = true
addon.RefreshMarkers()
assert(compass.shown and markerNumber("nameplate3") == nil)
inRaid = true
addon.RefreshMarkers()
assert(not compass.shown)
inRaid = false
party = {}
addon.RefreshMarkers()
assert(not compass.shown)
party = { "C", "B" }
addon.RefreshMarkers()
assert(compass.shown)
addon.settings.enabled = false
addon.RefreshMarkers()
assert(not compass.shown)
addon.settings.enabled = true
addon.settings.alwaysCompass = false
addon.RefreshMarkers()
assert(not compass.shown and markerNumber("nameplate3") == "2")

enabledNameplates = "1"
inInstance = true
addon.RefreshMarkers()
assert(markerNumber("nameplate3") == nil)
inInstance = false
addon.RefreshMarkers()
assert(markerNumber("nameplate3") == "2")
addon.settings.enabled = false
addon.RefreshMarkers()
addon.PrintStatus()
assert(chat[#chat]:find("Visible party nameplates: 2. Markers shown: 0.", 1, true))
assert(markerNumber("nameplate3") == nil)
io.write("Party Beacon Lua smoke test passed\n")
