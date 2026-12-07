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
local noop = function() end

local function region()
    return setmetatable({
        SetText = function(self, text) self.text = text end,
        SetShown = function(self, shown) self.shown = shown end,
    }, { __index = function() return noop end })
end

function CreateFrame(_, _, parent)
    local frame = region()
    frame.parent = parent
    frame.SetParent = function(self, value) self.parent = value end
    frame.CreateTexture = region
    frame.CreateFontString = region
    frame.SetScript = function(self, _, callback) self.callback = callback end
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
