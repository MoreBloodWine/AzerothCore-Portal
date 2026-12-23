GMQuickPadDB = GMQuickPadDB or {}
local isGM, checkingPerm, quietUntil, allowNotFound, pendingCmd = false, false, 0, false, nil

local f = CreateFrame("Frame", "GMQuickPadFrame", UIParent)
f:SetSize(450, 415)
f:SetPoint("CENTER")
f:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
f:SetBackdropColor(0.05, 0.07, 0.11, 0.98)
f:SetBackdropBorderColor(0.22, 0.30, 0.44, 1)
f:EnableMouse(true)
f:SetMovable(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    GMQuickPadDB.pos = { point, relPoint, x, y }
end)
f:Hide()
tinsert(UISpecialFrames, "GMQuickPadFrame")
f:SetScript("OnHide", function() helpGroup:Hide(); mainGroup:Show(); helpBtn.label:SetText("?") end)

local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 14, -12)
title:SetText("|cff38bdf8GMQuickPad|r |cff94a3b8v1.0.0|r")

local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
sub:SetPoint("TOPLEFT", 14, -30)
sub:SetText("|cff94a3b8AzerothCore 3.3.5a Admin, Travel & Playerbots Console (/gmqp)|r")

local function TopBtn(xOff, label, fn)
    local b = CreateFrame("Button", nil, f)
    b:SetSize(20, 20)
    b:SetPoint("TOPRIGHT", xOff, -10)
    b:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    b:SetBackdropColor(0.48, 0.05, 0.05, 1)
    b:SetBackdropBorderColor(0.75, 0.58, 0.22, 1)
    local t = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t:SetPoint("CENTER", 0, 0)
    t:SetText(label)
    b.label = t
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(0.72, 0.10, 0.10, 1) end)
    b:SetScript("OnLeave", function(self) self:SetBackdropColor(0.48, 0.05, 0.05, 1) end)
    b:SetScript("OnClick", fn)
    return b
end
local close = TopBtn(-8, "X", function() f:Hide() end)

local function ToggleConsole()
    if not isGM then return end
    if f:IsShown() then f:Hide() else f:Show() end
end

local function Cmd(text, silentTag)
    if not isGM then return end
    quietUntil = GetTime() + 1.5
    allowNotFound = not text:find("^%.unban")
    pendingCmd = silentTag and nil or text
    SendChatMessage(text, "SAY")
end

local function BotCmd(text)
    if not isGM then return end
    if GetNumRaidMembers() > 0 then
        SendChatMessage(text, "RAID")
        DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Bot command (/ra): |cffffffff" .. text .. "|r")
    elseif GetNumPartyMembers() > 0 then
        SendChatMessage(text, "PARTY")
        DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Bot command (/p): |cffffffff" .. text .. "|r")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Join a party or raid first to send bot command: |cffffffff" .. text .. "|r")
    end
end

local mainGroup = CreateFrame("Frame", nil, f)
mainGroup:SetAllPoints(f)

local helpGroup = CreateFrame("Frame", nil, f)
helpGroup:SetAllPoints(f)
helpGroup:Hide()

local helpTxt = helpGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
helpTxt:SetPoint("TOPLEFT", 16, -52)
helpTxt:SetWidth(418)
helpTxt:SetJustifyH("LEFT")
helpTxt:SetSpacing(3)
helpTxt:SetText(
    "|cff60a5fa1. Travel & Character QoL|r\n" ..
    "|cffffffffDalaran / Orgrimmar / Stormwind / Shattrath:|r Teleports you to that city.\n" ..
    "|cffffffff+1,000g:|r Adds 1,000g to targeted player (prompts Yes/Cancel if untargeted).\n" ..
    "|cffffffffSet Lvl [1-80]:|r Sets exact level (or +N/-N delta) on target or self (with prompt).\n" ..
    "|cffffffffLearn Spells / Max Skills:|r Teaches all class spells or maxes skills on target/self.\n" ..
    "|cffffffffSpeed 3x / 1x:|r Sets 300% speed (with self prompt) or resets to 100%.\n" ..
    "|cffffffffFly On/Off & GM On/Off:|r Toggles 3D flight mode or your <GM> flag.\n\n" ..
    "|cff60a5fa2. AI Playerbots (Auto-Routes to /p or /ra)|r\n" ..
    "|cffffffffSummon Bots:|r Teleports all party/raid bots to your location.\n" ..
    "|cffffffffFollow / Stay / Attack:|r Sets bot movement stance or orders attack on target.\n" ..
    "|cffffffffAuto-Gear:|r Makes bots equip stat upgrades from their bags.\n" ..
    "|cffffffffGrind On / Off:|r Toggles autonomous mob pulling, killing, and looting.\n" ..
    "|cffffffffServer Info / Respawn:|r Prints realm uptime/counts or respawns nearby NPCs.\n\n" ..
    "|cff60a5fa3. Moderation & Target Suite|r\n" ..
    "|cffffffffUse Target:|r Copies targeted player name into the input box.\n" ..
    "|cffffffffAppear / Summon:|r Teleports you to player or summons player to you.\n" ..
    "|cffffffffAdd Bot / Tele Loc:|r Spawns a named bot or teleports to custom location.\n" ..
    "|cffffffffKick / Ban Acct / Ban Char / Mute:|r Applies action with Duration & Reason.\n" ..
    "|cffffffffUnban:|r Clears both account and character bans in one click.\n" ..
    "|cffffffffLock Minimap:|r Freezes the GM minimap button so it cannot be dragged."
)

local helpBtn = TopBtn(-32, "?", function(self)
    if helpGroup:IsShown() then
        helpGroup:Hide(); mainGroup:Show(); self.label:SetText("?")
    else
        mainGroup:Hide(); helpGroup:Show(); self.label:SetText("<")
    end
end)

local function Header(label, y)
    local h = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    h:SetPoint("TOPLEFT", 14, y)
    h:SetText("|cff60a5fa" .. label .. "|r")
end

local function Btn(label, x, y, w, fn)
    local b = CreateFrame("Button", nil, mainGroup, "UIPanelButtonTemplate")
    b:SetSize(w, 22)
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(label)
    b:SetScript("OnClick", fn)
    return b
end

StaticPopupDialogs["GMQUICKPAD_SELF_CONFIRM"] = {
    text = "No other player is targeted.\nApply |cff38bdf8%s|r to |cffffd100YOURSELF|r?",
    button1 = "Yes (Self)",
    button2 = "Cancel",
    OnAccept = function(self, data) if data then Cmd(data) end end,
    timeout = 0, whileDead = true, hideOnEscape = true
}
local function SelfOrTargetCmd(label, cmd)
    if UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
        Cmd(cmd)
    else
        local d = StaticPopup_Show("GMQUICKPAD_SELF_CONFIRM", label)
        if d then d.data = cmd end
    end
end

local function StyledBox(parent, x, y, w, h, defaultText, maxChars)
    local eb = CreateFrame("EditBox", nil, parent)
    eb:SetSize(w, h)
    eb:SetPoint("TOPLEFT", x, y)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetTextInsets(6, 6, 0, 0)
    eb:SetAutoFocus(false)
    eb:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    eb:SetBackdropColor(0.09, 0.12, 0.18, 1)
    eb:SetBackdropBorderColor(0.28, 0.38, 0.54, 1)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    if maxChars then eb:SetMaxLetters(maxChars) end
    if defaultText then eb:SetText(defaultText) end
    return eb
end

Header("1. Travel & Character QoL", -50)
Btn("Dalaran",      14,  -68, 98, function() Cmd(".tele dalaran") end)
Btn("Orgrimmar",   118,  -68, 98, function() Cmd(".tele orgrimmar") end)
Btn("Stormwind",   222,  -68, 98, function() Cmd(".tele stormwind") end)
Btn("Shattrath",   326,  -68, 110, function() Cmd(".tele shattrath") end)

Btn("+1,000g",      14,  -94, 98, function() SelfOrTargetCmd("+1,000g", ".modify money 10000000") end)
local ebLvl = StyledBox(mainGroup, 186, -94, 30, 22, "80", 3)
Btn("Set Lvl",     118,  -94, 64, function()
    local raw = strtrim(ebLvl:GetText() or "80")
    local hasOther = UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player")
    local cur = hasOther and UnitLevel("target") or UnitLevel("player")
    local diff = raw:match("^[+-]%d+$") and tonumber(raw) or (math.max(1, math.min(80, tonumber(raw) or 80)) - cur)
    if diff == 0 then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Target is already level " .. cur .. "."); return end
    SelfOrTargetCmd("Level " .. raw, ".levelup " .. diff)
end)
Btn("Learn Spells",222,  -94, 98, function() SelfOrTargetCmd("Learn Spells", ".learn all my spells") end)
Btn("Max Skills",  326,  -94, 110, function() SelfOrTargetCmd("Max Skills", ".maxskill") end)

Btn("Speed 3x",     14, -120, 78, function() SelfOrTargetCmd("Speed 3x", ".modify speed 3") end)
Btn("Speed 1x",     96, -120, 78, function() Cmd(".modify speed 1") end)
Btn("Fly On",      178, -120, 62, function() Cmd(".gm fly on") end)
Btn("Fly Off",     244, -120, 62, function() Cmd(".gm fly off") end)
Btn("GM On",       310, -120, 60, function() Cmd(".gm on") end)
Btn("GM Off",      374, -120, 62, function() Cmd(".gm off") end)

Header("2. AI Playerbots (Auto-Routes to /p or /ra)", -152)
Btn("Summon Bots",  14, -170, 102, function() BotCmd("summon") end)
Btn("Follow",      120, -170, 74,  function() BotCmd("follow") end)
Btn("Stay",        198, -170, 74,  function() BotCmd("stay") end)
Btn("Attack",      276, -170, 78,  function() BotCmd("attack") end)
Btn("Auto-Gear",   358, -170, 78,  function() BotCmd("autogear") end)

Btn("Grind On",     14, -196, 98,  function() BotCmd("nc +grind") end)
Btn("Grind Off",   118, -196, 98,  function() BotCmd("nc -grind") end)
Btn("Server Info", 222, -196, 102, function() Cmd(".server info") end)
Btn("Respawn",     328, -196, 108, function() Cmd(".respawn") end)

Header("3. Moderation, Target & Custom Commands", -228)
local lblName = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblName:SetPoint("TOPLEFT", 14, -248); lblName:SetText("Player / Account / Loc:")
local ebName = StyledBox(mainGroup, 164, -243, 166, 22, "", nil)
Btn("Use Target", 336, -243, 100, function() if UnitExists("target") and UnitIsPlayer("target") then ebName:SetText(UnitName("target")) else DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r No player targeted.") end end)

local lblDur = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblDur:SetPoint("TOPLEFT", 14, -274); lblDur:SetText("Duration (e.g. 1d, -1):")
local ebDur = StyledBox(mainGroup, 164, -269, 75, 22, "1d", nil)
local lblReason = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblReason:SetPoint("TOPLEFT", 246, -274); lblReason:SetText("Reason:")
local ebReason = StyledBox(mainGroup, 296, -269, 140, 22, "Rule violation", nil)

local function GetTargetOrInput()
    local v = strtrim(ebName:GetText() or "")
    if v ~= "" then return v end
    if UnitExists("target") and UnitIsPlayer("target") then return UnitName("target") end
    return ""
end

Btn("Appear",     14, -302, 80, function() local n=GetTargetOrInput(); if n~="" then Cmd(".appear "..n) end end)
Btn("Summon",     98, -302, 80, function() local n=GetTargetOrInput(); if n~="" then Cmd(".summon "..n) end end)
Btn("Add Bot",   182, -302, 80, function() local n=GetTargetOrInput(); if n~="" then Cmd(".playerbots bot add "..n) end end)
Btn("Tele Loc",  266, -302, 82, function() local n=strtrim(ebName:GetText() or ""); if n~="" then Cmd(".tele "..n) end end)
Btn("Kick",      352, -302, 84, function() local n=GetTargetOrInput(); if n~="" then Cmd(".kick "..n.." "..strtrim(ebReason:GetText() or "")) end end)

Btn("Ban Acct",   14, -330, 98, function() local n=GetTargetOrInput(); if n~="" then Cmd(".ban account "..n.." "..strtrim(ebDur:GetText() or "1d").." "..strtrim(ebReason:GetText() or "Banned")) end end)
Btn("Ban Char",  118, -330, 98, function() local n=GetTargetOrInput(); if n~="" then Cmd(".ban character "..n.." "..strtrim(ebDur:GetText() or "1d").." "..strtrim(ebReason:GetText() or "Banned")) end end)
Btn("Mute (Min)",222, -330, 102, function() local n=GetTargetOrInput(); if n~="" then Cmd(".mute "..n.." "..strtrim(ebDur:GetText() or "15").." "..strtrim(ebReason:GetText() or "Muted")) end end)
Btn("Unban",     328, -330, 108, function() local n=GetTargetOrInput(); if n~="" then Cmd(".unban account "..n, true); Cmd(".unban character "..n, true); DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Unban executed for player / account: |cffffffff"..n.."|r.") end end)

local hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); hint:SetPoint("BOTTOMLEFT", 14, 14); hint:SetText("|cff94a3b8Drag window to move. ESC or /gmqp toggles.|r")
local lockCb = CreateFrame("CheckButton", "GMQuickPadLockCheck", mainGroup, "UICheckButtonTemplate"); lockCb:SetSize(20, 20); lockCb:SetPoint("BOTTOMRIGHT", -96, 10)
local lockTxt = lockCb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lockTxt:SetPoint("LEFT", lockCb, "RIGHT", 2, 0); lockTxt:SetText("Lock Minimap")
lockCb:SetScript("OnClick", function(self) GMQuickPadDB.locked = self:GetChecked() and true or false end)

local mm = CreateFrame("Button", "GMQuickPadMinimapBtn", Minimap); mm:SetSize(31, 31); mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8); mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"); mm:Hide()
local mmBg = mm:CreateTexture(nil, "BACKGROUND"); mmBg:SetSize(20, 20); mmBg:SetPoint("CENTER", 0, 1); mmBg:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
local mmBorder = mm:CreateTexture(nil, "OVERLAY"); mmBorder:SetSize(52, 52); mmBorder:SetPoint("TOPLEFT", 0, 0); mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
local mmTxt = mm:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); mmTxt:SetPoint("CENTER", 0, 0); mmTxt:SetText("|cff38bdf8GM|r")

local function UpdateMinimapPos()
    local a = math.rad(GMQuickPadDB.minimapAngle or 210)
    mm:ClearAllPoints(); mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

mm:SetScript("OnClick", ToggleConsole)
mm:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:AddLine("|cff38bdf8GMQuickPad|r v1.0.0"); GameTooltip:AddLine("Left-click to toggle GM Console", 1, 1, 1); GameTooltip:AddLine(GMQuickPadDB.locked and "Minimap button is locked" or "Drag to move around Minimap", 0.6, 0.7, 0.8); GameTooltip:Show() end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
mm:RegisterForDrag("LeftButton")
mm:SetScript("OnDragStart", function(self) if GMQuickPadDB.locked then return end; self:SetScript("OnUpdate", function() local mx, my = Minimap:GetCenter(); local px, py = GetCursorPosition(); local s = Minimap:GetEffectiveScale(); GMQuickPadDB.minimapAngle = math.deg(math.atan2(py/s - my, px/s - mx)); UpdateMinimapPos() end) end)
mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(self, event, msg)
    if GetTime() < quietUntil and msg then
        if msg:find("not found") or msg:find("Incorrect syntax") or msg:find("There is no such command") then pendingCmd = nil; if not allowNotFound then return true end; return false end
        if not allowNotFound and msg:find("error removing the ban") then return true end
        if msg:find("banned") or msg:find("muted") or msg:find("kicked") or msg:find("teleported") or msg:find("appears") or msg:find("summoned") or msg:find("speed") or msg:find("Fly mode") or msg:find("GM mode") or msg:find("skills") or msg:find("spells") then
            if pendingCmd then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Executed: |cffffffff" .. pendingCmd .. "|r"); pendingCmd = nil end
            return true
        end
    end
    if checkingPerm and msg then
        local lvl = msg:match("[Aa]ccount level[^%d]*(%d+)") or msg:match("[Ss]ecurity level[^%d]*(%d+)")
        if lvl then
            checkingPerm = false
            if tonumber(lvl) and tonumber(lvl) >= 1 then isGM = true; lockCb:SetChecked(GMQuickPadDB.locked and true or false); UpdateMinimapPos(); mm:Show(); DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Loaded v1.0.0 (GM " .. lvl .. ") — click |cff38bdf8GM|r on minimap or type |cffffffff/gmqp|r.") end
            return true
        elseif msg:find("There is no such command") then checkingPerm = false; return true end
    end
    return false
end)

local ev = CreateFrame("Frame"); ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
    if GMQuickPadDB.pos then f:ClearAllPoints(); f:SetPoint(GMQuickPadDB.pos[1], UIParent, GMQuickPadDB.pos[2], GMQuickPadDB.pos[3], GMQuickPadDB.pos[4]) end
    if not isGM then checkingPerm = true; SendChatMessage(".account", "SAY") end
end)

SLASH_GMQUICKPAD1 = "/gmqp"; SLASH_GMQUICKPAD2 = "/gmconsole"; SlashCmdList["GMQUICKPAD"] = ToggleConsole
