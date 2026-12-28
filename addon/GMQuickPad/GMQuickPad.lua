GMQuickPadDB = GMQuickPadDB or {}; GMQuickPadDB.cache = GMQuickPadDB.cache or {}
local isGM, checkingPerm, allowNotFound = false, false, false
local quietUntil, dbScanUntil = 0, 0
local pendingCmd = nil
local playerList, accountList, playerToAcct, playerSet, accountSet = {}, {}, {}, {}, {}; local curLookupAcct, curPinfoTarget = nil, nil

local function IsBotName(n) if not n or n == "" then return false end; local u = string.upper(strtrim(n)); return u:match("^RNDBOT%d+$") ~= nil or u:match("_%d%d%d%d%d$") ~= nil end

function GMQP_AddDBEntry(pName, aName)
    if IsBotName(pName) or IsBotName(aName) then return end
    if aName and aName ~= "" then
        aName = strtrim(aName)
        if not accountSet[aName] then accountSet[aName] = true; table.insert(accountList, aName); table.sort(accountList) end
    end
    if pName and pName ~= "" and aName and aName ~= "" then
        pName = strtrim(pName)
        if not playerSet[pName] then playerSet[pName] = true; table.insert(playerList, pName); table.sort(playerList) end
        playerToAcct[pName] = aName; if GMQuickPadDB and GMQuickPadDB.cache then GMQuickPadDB.cache[pName] = aName end
    end
end

local f = CreateFrame("Frame", "GMQuickPadFrame", UIParent)
f:SetSize(450, 438); f:SetPoint("CENTER")
f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
f:SetBackdropColor(0.05, 0.07, 0.11, 0.98); f:SetBackdropBorderColor(0.22, 0.30, 0.44, 1)
f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving)
f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); local p, _, rp, x, y = self:GetPoint(); GMQuickPadDB.pos = { p, rp, x, y } end)
f:Hide(); tinsert(UISpecialFrames, "GMQuickPadFrame")

local ddMenu = CreateFrame("Frame", "GMQuickPadDropMenu", f)
ddMenu:SetFrameStrata("DIALOG")
ddMenu:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
ddMenu:SetBackdropColor(0.07, 0.10, 0.16, 0.99); ddMenu:SetBackdropBorderColor(0.35, 0.48, 0.68, 1); ddMenu:Hide()
local mainGroup = CreateFrame("Frame", nil, f); mainGroup:SetAllPoints(f)
local helpGroup = CreateFrame("Frame", nil, f); helpGroup:SetAllPoints(f); helpGroup:Hide()

local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); title:SetPoint("TOPLEFT", 14, -12); title:SetText("|cff38bdf8GMQuickPad|r |cff94a3b8v1.0.0|r")
local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); sub:SetPoint("TOPLEFT", 14, -30); sub:SetText("|cff94a3b8AzerothCore 3.3.5a Admin, Travel & Playerbots Console (/gmqp)|r")

local function TopBtn(xOff, label, fn)
    local b = CreateFrame("Button", nil, f); b:SetSize(20, 20); b:SetPoint("TOPRIGHT", xOff, -10)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 8, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    b:SetBackdropColor(0.48, 0.05, 0.05, 1); b:SetBackdropBorderColor(0.75, 0.58, 0.22, 1)
    local t = b:CreateFontString(nil, "OVERLAY", "GameFontNormal"); t:SetPoint("CENTER", 0, 0); t:SetText(label); b.label = t
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(0.72, 0.10, 0.10, 1) end)
    b:SetScript("OnLeave", function(self) self:SetBackdropColor(0.48, 0.05, 0.05, 1) end)
    b:SetScript("OnClick", fn); return b
end
local OpenDropdown, ebPlayer, ebAcct, ebLoc, lblSync
local close = TopBtn(-8, "X", function() f:Hide() end)
local helpBtn = TopBtn(-32, "?", function(self)
    ddMenu:Hide()
    if helpGroup:IsShown() then helpGroup:Hide(); mainGroup:Show(); self.label:SetText("?") else mainGroup:Hide(); helpGroup:Show(); self.label:SetText("<") end
end)
f:SetScript("OnHide", function() ddMenu:Hide(); helpGroup:Hide(); mainGroup:Show(); helpBtn.label:SetText("?"); for _, b in ipairs({ebAcct, ebPlayer, ebLoc}) do if b then b:ClearFocus(); b:SetText("") end end end)

local pinfoQueue = {}
local RefreshActiveDropdown
local scanTimer = CreateFrame("Frame"); local scanElapsed = 0; scanTimer:Hide()
scanTimer:SetScript("OnUpdate", function(self, elapsed) scanElapsed = scanElapsed + elapsed; if scanElapsed >= 0.20 then scanElapsed = 0; local nextName = table.remove(pinfoQueue, 1); if nextName then if not playerToAcct[nextName] then curPinfoTarget = nextName; dbScanUntil = GetTime() + 2.0; SendChatMessage(".pinfo " .. nextName, "SAY") end else self:Hide(); RefreshActiveDropdown() end end end)
RefreshActiveDropdown = function() if ddMenu:IsShown() and ddMenu.owner == ebAcct then OpenDropdown(ebAcct, accountList, ebAcct:GetText(), function(v) ebAcct:SetText(v) end) elseif ddMenu:IsShown() and ddMenu.owner == ebPlayer then OpenDropdown(ebPlayer, playerList, ebPlayer:GetText(), function(v) ebPlayer:SetText(v); if playerToAcct[v] then ebAcct:SetText(playerToAcct[v]) end end) end end
local function QueueLookupPrefix(cmdPrefix, term) if not isGM then return end; term = strtrim(term or ""); if term == "" then return end; dbScanUntil = GetTime() + 2.5; SendChatMessage(cmdPrefix .. " " .. term, "SAY") end
local function HarvestRoster() local me = UnitName("player"); if me and me ~= "" and not IsBotName(me) then GMQP_AddDBEntry(me, nil); if not playerToAcct[me] then table.insert(pinfoQueue, me) end end; if UnitExists("target") and UnitIsPlayer("target") then local tn = UnitName("target"); if tn and tn ~= "" and not IsBotName(tn) then GMQP_AddDBEntry(tn, nil); if not playerToAcct[tn] then table.insert(pinfoQueue, tn) end end end; for i = 1, GetNumRaidMembers() do local rn = GetRaidRosterInfo(i); if rn and rn ~= "" and not IsBotName(rn) then GMQP_AddDBEntry(rn, nil); if not playerToAcct[rn] then table.insert(pinfoQueue, rn) end end end; for i = 1, GetNumPartyMembers() do local pn = UnitName("party" .. i); if pn and pn ~= "" and not IsBotName(pn) then GMQP_AddDBEntry(pn, nil); if not playerToAcct[pn] then table.insert(pinfoQueue, pn) end end end end
local function RefreshDBLists(silent) if not isGM then return end; wipe(pinfoQueue); wipe(playerList); wipe(accountList); wipe(playerToAcct); wipe(playerSet); wipe(accountSet); GMQuickPadDB.cache = GMQuickPadDB.cache or {}; for pName, aName in pairs(GMQuickPadDB.cache) do if IsBotName(pName) or IsBotName(aName) or not aName or aName == "" then GMQuickPadDB.cache[pName] = nil else GMQP_AddDBEntry(pName, aName ~= "" and aName or nil) end end; HarvestRoster(); if #pinfoQueue > 0 then scanElapsed = 0.20; scanTimer:Show() end; RefreshActiveDropdown(); if lblSync then local t = date("*t"); local h = t.hour % 12; if h == 0 then h = 12 end; local ap = (t.hour >= 12) and "PM" or "AM"; lblSync:SetText(string.format("|cff94a3b8Last Synced: %d/%d/%02d %d:%02d:%02d %s|r", t.month, t.day, t.year % 100, h, t.min, t.sec, ap)) end; if not silent then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Synced " .. #playerList .. " human players & " .. #accountList .. " accounts.") end end

local function ToggleConsole()
    if not isGM then return end
    if f:IsShown() then f:Hide() else f:Show(); RefreshDBLists(true) end
end
local function Cmd(text, silentTag)
    if not isGM then return end
    quietUntil = GetTime() + 1.5; allowNotFound = not text:find("^%.unban"); pendingCmd = silentTag and nil or text
    SendChatMessage(text, "SAY")
end
local function BotCmd(text)
    if not isGM then return end
    if GetNumRaidMembers() > 0 then SendChatMessage(text, "RAID"); DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Bot command (/ra): |cffffffff" .. text .. "|r")
    elseif GetNumPartyMembers() > 0 then SendChatMessage(text, "PARTY"); DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Bot command (/p): |cffffffff" .. text .. "|r")
    else DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Join a party or raid first to send bot command: |cffffffff" .. text .. "|r") end
end

local helpTxt = helpGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
helpTxt:SetPoint("TOPLEFT", 16, -52); helpTxt:SetWidth(418); helpTxt:SetJustifyH("LEFT"); helpTxt:SetSpacing(3)
helpTxt:SetText("|cff60a5fa1. Travel & Character QoL|r\n|cffffffffDalaran / Orgrimmar / Stormwind / Shattrath:|r Teleports to city.\n|cffffffff+1,000g / Set Lvl / Learn Spells / Max Skills:|r Modifies target or self.\n|cffffffffSpeed 3x/1x, Fly On/Off, GM On/Off:|r Toggles speed, flight, or GM flag.\n\n|cff60a5fa2. AI Playerbots (Auto-Routes to /p or /ra)|r\n|cffffffffSummon Bots / Follow / Stay / Attack / Auto-Gear / Grind:|r Controls bots.\n|cffffffffServer Info / Respawn:|r Realm info or respawns nearby NPCs.\n\n|cff60a5fa3. Moderation, DB Search & Target Suite|r\n|cffffffffPlayer / Account Search + [v]:|r Type to live-filter DB entries or click [v] to pick.\n|cffffffffUse Target / Auto-Sync:|r Grabs target name; DB lists auto-sync when /gmqp opens.\n|cffffffffAppear / Summon / Add Bot / Tele Loc / Kick / Ban / Mute / Unban:|r GM actions.")

local function Header(label, y) local h = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontNormal"); h:SetPoint("TOPLEFT", 14, y); h:SetText("|cff60a5fa" .. label .. "|r") end
local function Btn(label, x, y, w, fn) local b = CreateFrame("Button", nil, mainGroup, "UIPanelButtonTemplate"); b:SetSize(w, 22); b:SetPoint("TOPLEFT", x, y); b:SetText(label); b:SetScript("OnClick", fn); return b end
local function StyledBox(parent, x, y, w, h, def, maxC)
    local eb = CreateFrame("EditBox", nil, parent); eb:SetSize(w, h); eb:SetPoint("TOPLEFT", x, y); eb:SetFontObject("GameFontHighlightSmall"); eb:SetTextInsets(6, 6, 0, 0); eb:SetAutoFocus(false)
    eb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 8, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    eb:SetBackdropColor(0.09, 0.12, 0.18, 1); eb:SetBackdropBorderColor(0.28, 0.38, 0.54, 1)
    eb:SetScript("OnEscapePressed", function(self) ddMenu:Hide(); self:ClearFocus() end); eb:SetScript("OnEnterPressed", function(self) ddMenu:Hide(); self:ClearFocus() end)
    if maxC then eb:SetMaxLetters(maxC) end; if def then eb:SetText(def) end; return eb
end

StaticPopupDialogs["GMQUICKPAD_SELF_CONFIRM"] = { text = "No other player is targeted.\nApply |cff38bdf8%s|r to |cffffd100YOURSELF|r?", button1 = "Yes (Self)", button2 = "Cancel", OnAccept = function(self, data) if data then Cmd(data) end end, timeout = 0, whileDead = true, hideOnEscape = true }
local function SelfOrTargetCmd(label, cmd) if UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then Cmd(cmd) else local d = StaticPopup_Show("GMQUICKPAD_SELF_CONFIRM", label); if d then d.data = cmd end end end
Header("1. Travel & Character QoL", -50)
Btn("Dalaran", 14, -68, 98, function() Cmd(".tele dalaran") end); Btn("Orgrimmar", 118, -68, 98, function() Cmd(".tele orgrimmar") end); Btn("Stormwind", 222, -68, 98, function() Cmd(".tele stormwind") end); Btn("Shattrath", 326, -68, 110, function() Cmd(".tele shattrath") end)
Btn("+1,000g", 14, -94, 98, function() SelfOrTargetCmd("+1,000g", ".modify money 10000000") end)
local ebLvl = StyledBox(mainGroup, 186, -94, 30, 22, "80", 3)
Btn("Set Lvl", 118, -94, 64, function()
    local raw = strtrim(ebLvl:GetText() or "80"); local hasO = UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player"); local cur = hasO and UnitLevel("target") or UnitLevel("player")
    local diff = raw:match("^[+-]%d+$") and tonumber(raw) or (math.max(1, math.min(80, tonumber(raw) or 80)) - cur)
    if diff == 0 then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Target is already level " .. cur .. "."); return end
    SelfOrTargetCmd("Level " .. raw, ".levelup " .. diff)
end)
Btn("Learn Spells", 222, -94, 98, function() SelfOrTargetCmd("Learn Spells", ".learn all my spells") end); Btn("Max Skills", 326, -94, 110, function() SelfOrTargetCmd("Max Skills", ".maxskill") end)
Btn("Speed 3x", 14, -120, 78, function() SelfOrTargetCmd("Speed 3x", ".modify speed 3") end); Btn("Speed 1x", 96, -120, 78, function() Cmd(".modify speed 1") end)
Btn("Fly On", 178, -120, 62, function() Cmd(".gm fly on") end); Btn("Fly Off", 244, -120, 62, function() Cmd(".gm fly off") end); Btn("GM On", 310, -120, 60, function() Cmd(".gm on") end); Btn("GM Off", 374, -120, 62, function() Cmd(".gm off") end)

Header("2. AI Playerbots (Auto-Routes to /p or /ra)", -152)
Btn("Summon Bots", 14, -170, 102, function() BotCmd("summon") end); Btn("Follow", 120, -170, 74, function() BotCmd("follow") end); Btn("Stay", 198, -170, 74, function() BotCmd("stay") end); Btn("Attack", 276, -170, 78, function() BotCmd("attack") end); Btn("Auto-Gear", 358, -170, 78, function() BotCmd("autogear") end)
Btn("Grind On", 14, -196, 98, function() BotCmd("nc +grind") end); Btn("Grind Off", 118, -196, 98, function() BotCmd("nc -grind") end); Btn("Server Info", 222, -196, 102, function() Cmd(".server info") end); Btn("Respawn", 328, -196, 108, function() Cmd(".respawn") end)

Header("3. Moderation, DB Search & Custom Commands", -228)
lblSync = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblSync:SetPoint("TOPLEFT", 14, -244); lblSync:SetText("|cff94a3b8Last Synced: Never|r")
local ddRows = {}
for i = 1, 8 do
    local r = CreateFrame("Button", nil, ddMenu); r:SetHeight(18); r:SetPoint("TOPLEFT", 5, -4 - ((i - 1) * 18)); r:SetPoint("TOPRIGHT", -5, -4 - ((i - 1) * 18))
    local hl = r:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(r); hl:SetTexture(0.22, 0.35, 0.55, 0.6)
    local fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fs:SetPoint("LEFT", 4, 0); fs:SetJustifyH("LEFT"); r.text = fs; ddRows[i] = r
end
OpenDropdown = function(anchorBox, items, filterText, onPick)
    local q = string.lower(strtrim(filterText or "")); local matches = {}
    for _, v in ipairs(items) do if q == "" or string.find(string.lower(v), q, 1, true) then table.insert(matches, v) end end
    ddMenu:ClearAllPoints(); ddMenu:SetPoint("TOPLEFT", anchorBox, "BOTTOMLEFT", 0, -2); ddMenu:SetWidth(anchorBox:GetWidth() + 24)
    if #matches == 0 then ddMenu:SetHeight(26); ddRows[1].text:SetText("|cff94a3b8No DB matches (type to search)|r"); ddRows[1]:SetScript("OnClick", function() ddMenu:Hide() end); ddRows[1]:Show(); for i = 2, 8 do ddRows[i]:Hide() end; ddMenu:Show(); return end
    local cnt = math.min(8, #matches); ddMenu:SetHeight((cnt * 18) + 8)
    for i = 1, 8 do
        if i <= cnt then
            local val = matches[i]; local sa = (items == playerList and playerToAcct[val]) and (" |cff64748b(" .. playerToAcct[val] .. ")|r") or ""
            ddRows[i].text:SetText(val .. sa); ddRows[i]:SetScript("OnClick", function() onPick(val); ddMenu:Hide() end); ddRows[i]:Show()
        else ddRows[i]:Hide() end
    end; ddMenu:Show()
end
local lblP = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblP:SetPoint("TOPLEFT", 14, -288); lblP:SetText("Player (Search):")
ebPlayer = StyledBox(mainGroup, 114, -283, 192, 22, "", nil)
local function PickPlayer(v) ebPlayer:SetText(v); if playerToAcct[v] then ebAcct:SetText(playerToAcct[v]) end end
Btn("v", 308, -283, 22, function() if ddMenu:IsShown() and ddMenu.owner == ebPlayer then ddMenu:Hide() else ddMenu.owner = ebPlayer; OpenDropdown(ebPlayer, playerList, ebPlayer:GetText(), PickPlayer) end end)
ebPlayer:SetScript("OnTextChanged", function(self, u) if u then ddMenu.owner = ebPlayer; QueueLookupPrefix(".lookup player", self:GetText()); OpenDropdown(ebPlayer, playerList, self:GetText(), PickPlayer) end end)
Btn("Use Target", 336, -283, 100, function() ddMenu:Hide(); if UnitExists("target") and UnitIsPlayer("target") then local tn = UnitName("target"); PickPlayer(tn); dbScanUntil = GetTime() + 1.5; curPinfoTarget = tn; SendChatMessage(".pinfo " .. tn, "SAY") else DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r No player targeted.") end end)

local lblA = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblA:SetPoint("TOPLEFT", 14, -262); lblA:SetText("Account (Search):")
ebAcct = StyledBox(mainGroup, 114, -257, 192, 22, "", nil)
Btn("v", 308, -257, 22, function() if ddMenu:IsShown() and ddMenu.owner == ebAcct then ddMenu:Hide() else ddMenu.owner = ebAcct; OpenDropdown(ebAcct, accountList, ebAcct:GetText(), function(v) ebAcct:SetText(v) end) end end)
ebAcct:SetScript("OnTextChanged", function(self, u) if u then ddMenu.owner = ebAcct; QueueLookupPrefix(".lookup player account", self:GetText()); OpenDropdown(ebAcct, accountList, self:GetText(), function(v) ebAcct:SetText(v) end) end end)
Btn("Clear Fields", 336, -257, 100, function() ddMenu:Hide(); for _, b in ipairs({ebAcct, ebPlayer, ebLoc}) do if b then b:ClearFocus(); b:SetText("") end end end)

local lblLoc = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblLoc:SetPoint("TOPLEFT", 14, -314); lblLoc:SetText("Loc:")
ebLoc = StyledBox(mainGroup, 42, -309, 104, 22, "", nil)
local lblDur = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblDur:SetPoint("TOPLEFT", 152, -314); lblDur:SetText("Dur:")
local ebDur = StyledBox(mainGroup, 180, -309, 52, 22, "1d", nil)
local lblReason = mainGroup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lblReason:SetPoint("TOPLEFT", 238, -314); lblReason:SetText("Reason:")
local ebReason = StyledBox(mainGroup, 288, -309, 148, 22, "Rule violation", nil)

local function GetP() local v = strtrim(ebPlayer:GetText() or ""); if v ~= "" then return v end; if UnitExists("target") and UnitIsPlayer("target") then return UnitName("target") end; return "" end
local function GetA() local a = strtrim(ebAcct:GetText() or ""); if a ~= "" then return a end; local p = GetP(); return (p ~= "" and playerToAcct[p]) or p end
Btn("Appear", 14, -342, 80, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".appear "..n) end end)
Btn("Summon", 98, -342, 80, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".summon "..n) end end)
Btn("Add Bot", 182, -342, 80, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".playerbots bot add "..n) end end)
Btn("Tele Loc", 266, -342, 82, function() ddMenu:Hide(); local n=strtrim(ebLoc:GetText() or ""); if n~="" then Cmd(".tele "..n) end end)
Btn("Kick", 352, -342, 84, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".kick "..n.." "..strtrim(ebReason:GetText() or "")) end end)
Btn("Ban Acct", 14, -370, 98, function() ddMenu:Hide(); local a=GetA(); if a~="" then Cmd(".ban account "..a.." "..strtrim(ebDur:GetText() or "1d").." "..strtrim(ebReason:GetText() or "Banned")) end end)
Btn("Ban Char", 118, -370, 98, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".ban character "..n.." "..strtrim(ebDur:GetText() or "1d").." "..strtrim(ebReason:GetText() or "Banned")) end end)
Btn("Mute (Min)", 222, -370, 102, function() ddMenu:Hide(); local n=GetP(); if n~="" then Cmd(".mute "..n.." "..strtrim(ebDur:GetText() or "15").." "..strtrim(ebReason:GetText() or "Muted")) end end)
Btn("Unban", 328, -370, 108, function() ddMenu:Hide(); local a=GetA(); local p=GetP(); if a~="" then Cmd(".unban account "..a, true) end; if p~="" then Cmd(".unban character "..p, true) end; if a~="" or p~="" then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Unban executed.") end end)

local hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); hint:SetPoint("BOTTOMLEFT", 14, 14); hint:SetText("|cff94a3b8Drag window to move. ESC or /gmqp toggles.|r")
local lockCb = CreateFrame("CheckButton", "GMQuickPadLockCheck", mainGroup, "UICheckButtonTemplate"); lockCb:SetSize(20, 20); lockCb:SetPoint("BOTTOMRIGHT", -96, 10)
local lockTxt = lockCb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lockTxt:SetPoint("LEFT", lockCb, "RIGHT", 2, 0); lockTxt:SetText("Lock Minimap")
lockCb:SetScript("OnClick", function(self) GMQuickPadDB.locked = self:GetChecked() and true or false end)

local mm = CreateFrame("Button", "GMQuickPadMinimapBtn", Minimap); mm:SetSize(31, 31); mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8); mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"); mm:Hide()
local mmBg = mm:CreateTexture(nil, "BACKGROUND"); mmBg:SetSize(20, 20); mmBg:SetPoint("CENTER", 0, 1); mmBg:SetTexture("Interface\\Icons\\INV_Misc_Gear_01")
local mmBorder = mm:CreateTexture(nil, "OVERLAY"); mmBorder:SetSize(52, 52); mmBorder:SetPoint("TOPLEFT", 0, 0); mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
local mmTxt = mm:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); mmTxt:SetPoint("CENTER", 0, 0); mmTxt:SetText("|cff38bdf8GM|r")
local function UpdateMinimapPos() local ang = math.rad(GMQuickPadDB.minimapAngle or 210); mm:ClearAllPoints(); mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(ang) * 80, math.sin(ang) * 80) end
mm:SetScript("OnClick", ToggleConsole)
mm:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:AddLine("|cff38bdf8GMQuickPad|r v1.0.0"); GameTooltip:AddLine("Left-click to toggle GM Console", 1, 1, 1); GameTooltip:Show() end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
mm:RegisterForDrag("LeftButton")
mm:SetScript("OnDragStart", function(self) if GMQuickPadDB.locked then return end; self:SetScript("OnUpdate", function() local mx, my = Minimap:GetCenter(); local px, py = GetCursorPosition(); local s = Minimap:GetEffectiveScale(); GMQuickPadDB.minimapAngle = math.deg(math.atan2((py/s)-my, (px/s)-mx)); UpdateMinimapPos() end) end)
mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(self, event, msg)
    if GetTime() < dbScanUntil and msg then
        local clean = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H[^|]+|h", ""):gsub("|h", "")
        local hdrAcct = clean:match("Characters at account%s+([%w_@%.%-]+)%s*%(Id:")
        if hdrAcct then curLookupAcct = hdrAcct; GMQP_AddDBEntry(nil, hdrAcct); RefreshActiveDropdown(); return true end
        local pChar, pAcct = clean:match("Player%s+([%a]+)%s*%(guid:[^%)]+%)%s*Account:%s*([%w_@%.%-]+)")
        if pChar and pAcct then GMQP_AddDBEntry(pChar, pAcct); return true end
        local cFull, aFull = clean:match("^%s*([%a]+)%s*%([Gg]uid:[^%)]+%)%s*%-%s*Account:%s*([%w_@%.%-]+)"); if cFull and aFull then GMQP_AddDBEntry(cFull, aFull); RefreshActiveDropdown(); return true end; local subChar = clean:match("^%s*([%a]+)%s*%([Gg]uid:")
        if subChar then GMQP_AddDBEntry(subChar, curLookupAcct); RefreshActiveDropdown(); return true end
        local pa = clean:match("Account:%s*([%w_@%.%-]+)")
        if pa then local tn = curPinfoTarget or strtrim(ebPlayer:GetText() or ""); if tn ~= "" then GMQP_AddDBEntry(tn, pa); if strtrim(ebPlayer:GetText() or "") == tn then ebAcct:SetText(pa) end; curPinfoTarget = nil; RefreshActiveDropdown() else GMQP_AddDBEntry(nil, pa); RefreshActiveDropdown() end; return true end
        return true
    end
    if GetTime() < quietUntil and msg then
        if msg:find("not found") or msg:find("Incorrect syntax") or msg:find("There is no such command") then pendingCmd = nil; if not allowNotFound then return true end; return false end
        if not allowNotFound and msg:find("error removing the ban") then return true end
        if msg:find("banned") or msg:find("muted") or msg:find("kicked") or msg:find("teleported") or msg:find("appears") or msg:find("summoned") or msg:find("speed") or msg:find("Fly mode") or msg:find("GM mode") or msg:find("skills") or msg:find("spells") then
            if pendingCmd then DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Executed: |cffffffff" .. pendingCmd .. "|r"); pendingCmd = nil end; return true
        end
    end
    if checkingPerm and msg then
        local lvl = msg:match("[Aa]ccount level[^%d]*(%d+)") or msg:match("[Ss]ecurity level[^%d]*(%d+)")
        if lvl then checkingPerm = false; if tonumber(lvl) and tonumber(lvl) >= 1 then isGM = true; lockCb:SetChecked(GMQuickPadDB.locked and true or false); UpdateMinimapPos(); mm:Show(); DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[GMQuickPad]|r Loaded v1.0.0 (GM " .. lvl .. ") — click |cff38bdf8GM|r on minimap or type |cffffffff/gmqp|r."); RefreshDBLists(true); if GMQuickPadDB.reopen then GMQuickPadDB.reopen = nil; f:Show() end end; return true
        elseif msg:find("There is no such command") then checkingPerm = false; return true end
    end
    return false
end)

local ev = CreateFrame("Frame"); ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(self, event) GMQuickPadDB.cache = GMQuickPadDB.cache or {}; for pName, aName in pairs(GMQuickPadDB.cache) do if IsBotName(pName) or IsBotName(aName) or not aName or aName == "" then GMQuickPadDB.cache[pName] = nil else GMQP_AddDBEntry(pName, aName ~= "" and aName or nil) end end; if GMQuickPadDB.pos then f:ClearAllPoints(); f:SetPoint(GMQuickPadDB.pos[1], UIParent, GMQuickPadDB.pos[2], GMQuickPadDB.pos[3], GMQuickPadDB.pos[4]) end; if not isGM then checkingPerm = true; SendChatMessage(".account", "SAY") end end)
SLASH_GMQUICKPAD1 = "/gmqp"; SLASH_GMQUICKPAD2 = "/gmconsole"; SlashCmdList["GMQUICKPAD"] = ToggleConsole
