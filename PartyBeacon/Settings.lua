local _, addon = ...

local function nextChoice(options, current)
    for index, value in ipairs(options) do
        if value == current then
            return options[index % #options + 1]
        end
    end
    return options[1]
end

local function label(parent, text, x, y, font)
    local line = parent:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
    line:SetPoint("TOPLEFT", x, y)
    line:SetText(text)
    return line
end

local function button(parent, text, width, x, y)
    local control = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    control:SetSize(width, 24)
    control:SetPoint("TOPLEFT", x, y)
    control:SetText(text)
    return control
end

local function slider(parent, name, range, x, y)
    local control = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    control:SetPoint("TOPLEFT", x, y)
    control:SetWidth(180)
    control:SetMinMaxValues(unpack(range))
    control:SetValueStep(1)
    control:SetObeyStepOnDrag(true)
    _G[name .. "Low"]:SetText(range[1])
    _G[name .. "High"]:SetText(range[2])
    _G[name .. "Text"]:Hide()
    return control
end

function addon.RegisterSettings()
    local panel = CreateFrame("Frame")
    label(panel, "Party Beacon", 20, -20, "GameFontHighlightLarge")
    label(panel, "With friendly nameplates off, the compass points toward your party.", 20, -51,
        "GameFontHighlight")

    local enabled = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    enabled:SetPoint("TOPLEFT", 15, -71)
    label(panel, "Show party markers", 48, -79)
    local showNumbers = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    showNumbers:SetPoint("TOPLEFT", 190, -71)
    label(panel, "Show party numbers", 222, -79)

    label(panel, "Shape", 20, -119)
    local shape = button(panel, "", 142, 130, -113)
    label(panel, "Color mode", 20, -151)
    local colorMode = button(panel, "", 142, 130, -145)
    local chooseColor = button(panel, "Pick color", 104, 280, -145)

    local sizeText = label(panel, "", 20, -192)
    local size = slider(panel, "PartyBeaconSizeSlider", addon.sizeRange, 130, -190)
    local heightText = label(panel, "", 20, -233)
    local height = slider(panel, "PartyBeaconHeightSlider", addon.heightRange, 130, -231)

    local compass = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    compass:SetPoint("TOPLEFT", 15, -252)
    label(panel, "Always use compass, even with friendly nameplates on", 48, -260)
    label(panel, "Overhead preview", 20, -286)
    local previews = {}
    for slot = 1, 4 do
        local sample = label(panel, "Party " .. slot, 26 + (slot - 1) * 72, -360, "GameFontHighlight")
        previews[slot] = { anchor = sample, marker = addon.CreateMarker(panel) }
    end
    local reset = button(panel, "Reset defaults", 120, 20, -402)
    local status = button(panel, "Show status in chat", 145, 150, -402)

    local updating = false
    local function updatePanel()
        local settings = addon.settings
        updating = true
        enabled:SetChecked(settings.enabled)
        compass:SetChecked(settings.alwaysCompass)
        showNumbers:SetChecked(settings.showNumbers)
        shape:SetText(settings.shape)
        colorMode:SetText(settings.colorMode)
        chooseColor:SetEnabled(settings.colorMode == "Custom")
        size:SetValue(settings.size)
        sizeText:SetText("Size: " .. settings.size)
        height:SetValue(settings.height)
        heightText:SetText("Height: " .. settings.height)
        updating = false
        for slot, preview in ipairs(previews) do
            addon.StyleMarker(preview.marker, preview.anchor, slot, "player")
            preview.marker:Show()
        end
    end

    local function apply()
        updatePanel()
        addon.RefreshMarkers()
    end

    enabled:SetScript("OnClick", function(control)
        addon.settings.enabled = not not control:GetChecked()
        apply()
    end)
    showNumbers:SetScript("OnClick", function(control)
        addon.settings.showNumbers = not not control:GetChecked()
        apply()
    end)
    compass:SetScript("OnClick", function(control)
        addon.settings.alwaysCompass = not not control:GetChecked()
        apply()
    end)
    shape:SetScript("OnClick", function()
        addon.settings.shape = nextChoice(addon.shapes, addon.settings.shape)
        apply()
    end)
    colorMode:SetScript("OnClick", function()
        addon.settings.colorMode = nextChoice(addon.colorModes, addon.settings.colorMode)
        apply()
    end)
    chooseColor:SetScript("OnClick", function()
        local r, g, b = unpack(addon.settings.color)
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r,
            g = g,
            b = b,
            hasOpacity = false,
            swatchFunc = function()
                addon.settings.color = { ColorPickerFrame:GetColorRGB() }
                apply()
            end,
            cancelFunc = function()
                addon.settings.color = { r, g, b }
                apply()
            end,
        })
    end)
    size:SetScript("OnValueChanged", function(_, value)
        if not updating then
            addon.settings.size = math.floor(value + 0.5)
            apply()
        end
    end)
    height:SetScript("OnValueChanged", function(_, value)
        if not updating then
            addon.settings.height = math.floor(value + 0.5)
            apply()
        end
    end)
    reset:SetScript("OnClick", function()
        addon.ResetSettings()
        apply()
    end)
    status:SetScript("OnClick", addon.PrintStatus)

    panel:SetScript("OnShow", updatePanel)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "Party Beacon")
    Settings.RegisterAddOnCategory(category)

    SLASH_PARTYBEACON1 = "/partybeacon"
    SlashCmdList.PARTYBEACON = function(message)
        if message:match("^%s*(.-)%s*$"):lower() == "status" then
            addon.PrintStatus()
        else
            Settings.OpenToCategory(category:GetID())
        end
    end
end
