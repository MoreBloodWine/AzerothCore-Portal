local HideBlizzard = LibStub("AceAddon-3.0"):GetAddon("HideBlizzard")
assert(HideBlizzard, "Viewer/Welcome::HideBlizzard does not exist")

HideBlizzard_Welcome ="   Options:    |cffffff33/hb|r\
\
\
"
function HideBlizzard:ShowWelcome()
	self:ShowText(HideBlizzard_Welcome, "|cff40bbffHideBlizzard|r", 250, 10, 10)
end