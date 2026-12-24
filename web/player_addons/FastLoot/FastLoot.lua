local f = CreateFrame("Frame")
local lastLoot = 0

f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("LOOT_OPENED")
f:SetScript("OnEvent", function(_, event, autoLoot)
    if event == "PLAYER_LOGIN" then
        if GetCVar("autoLootDefault") ~= "1" then
            SetCVar("autoLootDefault", "1")
        end
        DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[FastLoot]|r Loaded v1.0.0 — instant zero-delay auto-loot active.")
        return
    end
    local now = GetTime()
    if (now - lastLoot) < 0.05 then return end
    lastLoot = now
    if autoLoot or GetCVarBool("autoLootDefault") then
        for i = GetNumLootItems(), 1, -1 do
            LootSlot(i)
        end
    end
end)
