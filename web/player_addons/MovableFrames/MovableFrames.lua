MovableFramesDB = MovableFramesDB or {}

local BASE_FRAMES = {
    "CharacterFrame", "SpellBookFrame", "QuestLogFrame", "FriendsFrame",
    "MailFrame", "MerchantFrame", "GossipFrame", "BankFrame",
    "HelpFrame", "VideoOptionsFrame", "InterfaceOptionsFrame", "GameMenuFrame",
    "WorldMapFrame", "DressUpFrame", "ItemTextFrame", "PetitionFrame",
    "TabardFrame", "TaxiFrame", "TradeFrame", "LootFrame", "PVPParentFrame"
}

local LOD_FRAMES = {
    Blizzard_Calendar = { "CalendarFrame" },
    Blizzard_TalentUI = { "PlayerTalentFrame" },
    Blizzard_AchievementUI = { "AchievementFrame" },
    Blizzard_MacroUI = { "MacroFrame" },
    Blizzard_AuctionUI = { "AuctionFrame" },
    Blizzard_TradeSkillUI = { "TradeSkillFrame" },
    Blizzard_TrainerUI = { "ClassTrainerFrame" },
    Blizzard_GuildBankUI = { "GuildBankFrame" },
    Blizzard_InspectUI = { "InspectFrame" },
    Blizzard_BindingUI = { "KeyBindingFrame" },
    Blizzard_TimeManager = { "TimeManagerFrame" },
    Blizzard_ItemSocketingUI = { "ItemSocketingFrame" }
}

local function ApplyPos(f, name)
    local pos = MovableFramesDB[name]
    if not pos then return end
    f:ClearAllPoints()
    f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
end

local function MakeMovable(name)
    local f = _G[name]
    if not f or f._mfHooked then return end
    f._mfHooked = true
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        if p and rp and x and y then
            MovableFramesDB[name] = { p, rp, x, y }
        end
    end)
    f:HookScript("OnShow", function(self) ApplyPos(self, name) end)
    ApplyPos(f, name)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" then
        for _, name in ipairs(BASE_FRAMES) do MakeMovable(name) end
    elseif event == "ADDON_LOADED" and LOD_FRAMES[arg1] then
        for _, name in ipairs(LOD_FRAMES[arg1]) do MakeMovable(name) end
    end
end)

SLASH_MOVABLEFRAMES1 = "/mfreset"
SlashCmdList["MOVABLEFRAMES"] = function()
    wipe(MovableFramesDB)
    ReloadUI()
end
