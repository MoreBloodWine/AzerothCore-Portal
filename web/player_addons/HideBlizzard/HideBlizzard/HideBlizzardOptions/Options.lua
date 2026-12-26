local credits = 'See toc file'
local category = GetAddOnMetadata('HideBlizzard', 'X-Category')
local email = GetAddOnMetadata('HideBlizzard', 'X-eMail')
local license = GetAddOnMetadata('HideBlizzard', 'X-License')
local version = GetAddOnMetadata('HideBlizzard', 'Version')

local options = {
	type = 'group',
	args = {
		main = {
			type = 'group',
			name = 'HideBlizzard',
			args = {
				intro = {
					type = 'description',
					order = 1,
					name = 'HideBlizzard lets you hide blizzard frames located on the interface. You can toggle any of the available frames listed to hide them. The settings are saved per-character so you can have individual settings for each of them.\n\nIf you need help, press the "Help!" button. If you would like to reset the database, then press the "Reset" button.\n',
				},
				help = {
					type = 'execute',
					order = 2,
					name = 'Help!',
					desc = 'Open the help dialog.',
					func = function()
						HideBlizzard:HelpDialog()
					end,
				},
				reset = {
					type = 'execute',
					order = 3,
					name = 'Reset',
					desc = 'Reset settings to defaults.',
					func = function()
						StaticPopup_Show('RESET_CONFIRM')
					end,
				},
				credits = {
					type = 'description',
					order = 4,
					name = '\n|cffFFFF00Credits:|r '..credits,
				},
				category = {
					type = 'description',
					order = 5,
					name = '\n|cffFFFF00Category:|r '..category,
				},
				email = {
					type = 'description',
					order = 6,
					name = '\n|cffFFFF00Email:|r '..email,
				},
				license = {
					type = 'description',
					order = 7,
					name = '\n|cffFFFF00License:|r '..license,
				},
				version = {
					type = 'description',
					order = 8,
					name = '\n|cffFFFF00Version:|r '..version,
				},
			},
		},
		modules = {
			type = 'group',
			name = 'Modules',
			desc = 'Modules',
			args = {}
		},
	},
}

function HideBlizzard:RegisterOptions()
	self.optionFrame = {}

	LibStub('AceConfigRegistry-3.0'):RegisterOptionsTable('HideBlizzard', options)
	LibStub('AceConfigRegistry-3.0'):RegisterOptionsTable('HideBlizzardModules', options.args.modules)
	self.optionFrame.HideBlizzard = LibStub('AceConfigDialog-3.0'):AddToBlizOptions('HideBlizzard', nil, nil, 'main')

	if not options.args.Profiles then
		options.args.Profiles = LibStub('AceDBOptions-3.0'):GetOptionsTable(self.db)
		self.optionFrame.Profiles = LibStub('AceConfigDialog-3.0'):AddToBlizOptions('HideBlizzard', 'Profiles', 'HideBlizzard', 'Profiles')
	end

	StaticPopupDialogs['RESET_CONFIRM'] = {
		text = 'Are you sure you want to reset and reload ui?',
		button1 = 'Yes',
		button2 = 'No',
		OnAccept = function()
			wipe(HideBlizzardDB)
			ReloadUI()
		end,
		OnCancel = function()
			StaticPopup_Hide('RESET_CONFIRM')
		end,
		showAlert = 1,
		exclusive = 1,
		timeout = 0,
		whileDead = 1,
		hideOnEscape = 1,
	}

	for k, v in self:IterateModules() do
		options.args.modules.args[k:gsub(' ', '_')] = {
			type = 'group',
			name = (v.modName or k),
			args = nil
		}
		local t
		if v.GetOptions then
			t = v:GetOptions()
			t.settingsHeader = {
				type = 'header',
				name = 'Settings',
				order = 12,
			}
		end
		t = t or {}
		t.toggle = {
			type = 'toggle',
			name = v.toggleLabel or ('Enable '..(v.modName or k)),
			desc = v.Info and v:Info() or ('Enable '..(v.modName or k)),
			order = 11,
			get = function()
				return HideBlizzard.db.profile.modules[k] ~= false or false
			end,
			set = function(info, v)
				HideBlizzard.db.profile.modules[k] = v
				if v then
					HideBlizzard:EnableModule(k)
				else
					HideBlizzard:DisableModule(k)
				end
			end,
		}
		if v.Info then
			t.description = {
				type = 'description',
				name = v:Info()..'\n\n',
				order = 10,
			}
		end
		options.args.modules.args[k:gsub(' ', '_')].args = t
	end

	local moduleList = {}
	local moduleNames = {}
	for k, v in pairs(options.args.modules.args) do
		moduleList[v.name] = k
		table.insert(moduleNames, v.name)
	end
	table.sort(moduleNames)
	for _, name in ipairs(moduleNames) do
		LibStub('AceConfigDialog-3.0'):AddToBlizOptions('HideBlizzardModules', name, 'HideBlizzard', moduleList[name])
	end
end