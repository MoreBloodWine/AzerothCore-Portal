local AceConfigRegistry = LibStub("AceConfigRegistry-3.0")
local AceConfigDialog = LibStub("AceConfigDialog-3.0")
local AceDBOptions = LibStub("AceDBOptions-3.0")

local get, set
do
	function get(info)
		local key = info[#info] 
		return HideBlizzard.db.profile[key]
	end

	function set(info, value)
		local key = info[#info]
		HideBlizzard.db.profile[key] = value
		HideBlizzard:UpdateView()
	end
end
-- TODO: DISPLAY VERSION
local options, moduleOptions = nil, {}
local function generalOptions()
	if not options then
		options = {
			name = "HideBlizzard",
			type = "group",
			args = {
				HideBlizzardOptions = {
					order = 1,
					type = "group",
					name = "HideBlizzard",
					get = get,
					set = set,
					args = {
						reset = {
							type = "execute",
							order = 2,
							name = "reset",
							desc = "Reset database to defaults. This cannot be undone!",
							width = "full",
							confirm = true,
							func = function() HideBlizzard:GlobalReset() end,
						},
					},
				},
			},
		}
		for k, v in pairs(moduleOptions) do
			options.args[k] = type(v) == "function" and v() or v
		end
	end
	return options
end

local optionFrame = {}
function HideBlizzard:RegisterOptions()
	self.optionFrame = {}

	AceConfigRegistry:RegisterOptionsTable("HideBlizzard", generalOptions)
	self.optionFrame.HideBlizzard = AceConfigDialog:AddToBlizOptions("HideBlizzard", nil, nil, "HideBlizzardOptions")
	self:RegisterModuleOptions("Profiles", AceDBOptions:GetOptionsTable(self.db), "Profiles")
end

function HideBlizzard:RegisterModuleOptions(name, optionTbl, displayName)
	moduleOptions[name] = optionTbl
	self.optionFrame[name] = AceConfigDialog:AddToBlizOptions("HideBlizzard", displayName, "HideBlizzard", name)
end
