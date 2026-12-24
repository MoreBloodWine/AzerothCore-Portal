local f = CreateFrame("Frame")
local lastItem = nil

local function tryCompare()
    if InCombatLockdown() then return end
    if not GameTooltip:IsShown() then
        lastItem = nil
        return
    end
    if IsShiftKeyDown() then return end
    local _, link = GameTooltip:GetItem()
    if not link then
        lastItem = nil
        return
    end
    if link == lastItem and ShoppingTooltip1:IsShown() then return end
    lastItem = link
    if IsEquippableItem(link) and type(GameTooltip_ShowCompareItem) == "function" then
        GameTooltip_ShowCompareItem(GameTooltip)
    end
end

f:SetScript("OnUpdate", function()
    tryCompare()
end)

f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[AutoCompare]|r Loaded v1.0.0 — automatic gear comparison tooltips active.")
end)
