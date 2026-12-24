local f = CreateFrame("Frame")

local function fmtMoney(copper)
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    if g > 0 then
        return string.format("%dg %ds %dc", g, s, c)
    elseif s > 0 then
        return string.format("%ds %dc", s, c)
    else
        return string.format("%dc", c)
    end
end

f:RegisterEvent("MERCHANT_SHOW")
f:SetScript("OnEvent", function()
    if IsShiftKeyDown() then return end

    local soldCount, soldCopper = 0, 0
    for bag = 0, 4 do
        local slots = GetContainerNumSlots(bag)
        for slot = 1, slots do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local _, _, quality, _, _, _, _, _, _, _, sellPrice = GetItemInfo(link)
                local _, count = GetContainerItemInfo(bag, slot)
                if quality == 0 and sellPrice and sellPrice > 0 then
                    UseContainerItem(bag, slot)
                    soldCount = soldCount + (count or 1)
                    soldCopper = soldCopper + (sellPrice * (count or 1))
                end
            end
        end
    end

    local repairCopper = 0
    if CanMerchantRepair() then
        local cost, canRepair = GetRepairAllCost()
        if canRepair and cost and cost > 0 and GetMoney() >= cost then
            RepairAllItems()
            repairCopper = cost
        end
    end

    local parts = {}
    if soldCount > 0 then
        table.insert(parts, string.format("Sold %d gray item(s) for %s", soldCount, fmtMoney(soldCopper)))
    end
    if repairCopper > 0 then
        table.insert(parts, string.format("Repaired gear for %s", fmtMoney(repairCopper)))
    end
    if #parts > 0 then
        DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[VendorHelper]|r " .. table.concat(parts, " | "))
    end
end)
