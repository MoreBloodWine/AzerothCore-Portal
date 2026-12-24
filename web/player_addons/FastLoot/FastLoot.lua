local f = CreateFrame("Frame")
local lastLoot = 0

f:RegisterEvent("LOOT_OPENED")
f:SetScript("OnEvent", function(_, _, autoLoot)
    local now = GetTime()
    if (now - lastLoot) < 0.05 then return end
    lastLoot = now
    if autoLoot or GetCVarBool("autoLootDefault") then
        for i = GetNumLootItems(), 1, -1 do
            LootSlot(i)
        end
    end
end)
