local hoverTypes = { item=true, quest=true, spell=true, enchant=true, talent=true, achievement=true, glyph=true }
for i = 1, 7 do
    local cf = _G["ChatFrame" .. i]
    if cf then
        cf:HookScript("OnHyperlinkEnter", function(self, link)
            local ltype = link and link:match("^([^:]+):")
            if ltype and hoverTypes[ltype] then
                GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
                GameTooltip:SetHyperlink(link)
                GameTooltip:Show()
            end
        end)
        cf:HookScript("OnHyperlinkLeave", function() GameTooltip:Hide() end)
    end
end
DEFAULT_CHAT_FRAME:AddMessage("|cff38bdf8[ChatHover]|r Loaded v" .. (GetAddOnMetadata("ChatHover", "Version") or "1.0.0") .. " — mouseover chat link tooltips active.")
