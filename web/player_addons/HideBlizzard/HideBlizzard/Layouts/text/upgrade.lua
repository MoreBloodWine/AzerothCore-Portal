local HideBlizzard = LibStub("AceAddon-3.0"):GetAddon("HideBlizzard")
assert(HideBlizzard, "Viewer/Upgrade::HideBlizzard does not exist")

HideBlizzard_Upgrade ="   Version |cffffff331.0.55|r has been detected!!!\
\
   You will need to reload your interface for HideBlizzard to work properly\
\
"
function HideBlizzard:ShowUpgrade()
	self:ShowText(HideBlizzard_Upgrade, "|cff40bbffHideBlizzard|r", 250, 10, 10)
end