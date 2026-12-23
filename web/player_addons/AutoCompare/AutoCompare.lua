local orig = IsModifiedClick
function IsModifiedClick(action)
    if action == "COMPAREITEMS" then return true end
    return orig(action)
end
GameTooltip:HookScript("OnTooltipSetItem", function(self)
    if not ShoppingTooltip1:IsShown() then
        GameTooltip_ShowCompareItem(self)
    end
end)
ItemRefTooltip:HookScript("OnTooltipSetItem", function(self)
    if not ShoppingTooltip1:IsShown() then
        GameTooltip_ShowCompareItem(self)
    end
end)
DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[AutoCompare]|r Loaded v" .. (GetAddOnMetadata("AutoCompare", "Version") or "1.0.0") .. " — automatic gear comparison active.")
