HideBlizzard_Welcome="|cffffff00       Welcome!|r\
\
Type|r |cff40bbff/hb|r or |cff40bbff/hideblizzard|r to see the list of available commands.\
\
"
function HideBlizzard:WelcomeDialog()
	self:ShowText(HideBlizzard_Welcome, 'HideBlizzard')
end