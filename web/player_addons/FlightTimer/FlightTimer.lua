local addonName = ...
local f = CreateFrame("Frame", "FlightTimerFrame", UIParent)
f:SetSize(220, 22)
f:SetPoint("TOP", UIParent, "TOP", 0, -140)
f:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
f:SetBackdropColor(0.05, 0.08, 0.14, 0.9)
f:SetBackdropBorderColor(0.25, 0.45, 0.75, 0.9)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    FlightTimerDB.pos = { point, relPoint, x, y }
end)
f:Hide()

local bar = CreateFrame("StatusBar", nil, f)
bar:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -4)
bar:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
bar:SetStatusBarColor(0.15, 0.65, 0.95, 0.95)
bar:SetMinMaxValues(0, 1)
bar:SetValue(0)

local txt = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
txt:SetPoint("CENTER", bar, "CENTER", 0, 0)
txt:SetText("FlightTimer")

local startTime, duration, activeKey, destName = 0, 0, nil, ""
local onTaxi = false

local function fmtTime(sec)
    if sec < 0 then sec = 0 end
    local m = math.floor(sec / 60)
    local s = math.floor(sec % 60)
    return string.format("%d:%02d", m, s)
end

local function stopFlight(record)
    if record and activeKey and startTime > 0 then
        local elapsed = GetTime() - startTime
        if elapsed > 3 and elapsed < 1800 then
            FlightTimerDB.routes[activeKey] = math.floor(elapsed + 0.5)
        end
    end
    onTaxi = false
    startTime = 0
    duration = 0
    activeKey = nil
    f:Hide()
end

hooksecurefunc("TakeTaxiNode", function(slot)
    local src = "Unknown"
    for i = 1, NumTaxiNodes() do
        if TaxiNodeGetType(i) == "CURRENT" then
            src = TaxiNodeName(i) or "Unknown"
            break
        end
    end
    local dst = TaxiNodeName(slot) or "Destination"
    local fac = UnitFactionGroup("player") or "Neutral"
    activeKey = fac .. ":" .. src .. "->" .. dst
    destName = dst:match("^([^,]+)") or dst
end)

f:SetScript("OnUpdate", function(self, elapsed)
    if not onTaxi then
        if UnitOnTaxi("player") then
            onTaxi = true
            startTime = GetTime()
            duration = (activeKey and FlightTimerDB.routes[activeKey]) or 0
            f:Show()
        end
        return
    end
    if not UnitOnTaxi("player") then
        stopFlight(true)
        return
    end
    local el = GetTime() - startTime
    if duration > 0 then
        local rem = duration - el
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(math.max(0, rem))
        txt:SetText(string.format("%s — %s", destName ~= "" and destName or "In Flight", fmtTime(rem)))
    else
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(1)
        txt:SetText(string.format("%s — %s (learning)", destName ~= "" and destName or "In Flight", fmtTime(el)))
    end
end)

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        FlightTimerDB = FlightTimerDB or {}
        FlightTimerDB.routes = FlightTimerDB.routes or {}
        if FlightTimerDB.pos then
            f:ClearAllPoints()
            f:SetPoint(FlightTimerDB.pos[1], UIParent, FlightTimerDB.pos[2], FlightTimerDB.pos[3], FlightTimerDB.pos[4])
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if UnitOnTaxi("player") then
            onTaxi = true
            if startTime == 0 then startTime = GetTime() end
            f:Show()
        else
            stopFlight(false)
        end
    end
end)

local ftLog = CreateFrame("Frame")
ftLog:RegisterEvent("PLAYER_LOGIN")
ftLog:SetScript("OnEvent", function() DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[FlightTimer]|r Loaded v1.0.0 — zero-config taxi countdown bar active.") end)
