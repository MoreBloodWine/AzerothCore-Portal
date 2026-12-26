--[[

	BottomBar: Adds two twelve button bars to the bottom of the screen
		copyright 2004 by Telo

	- Use << /bottombar help >> or just << /bb >> for a list of commands

]]

--------------------------------------------------------------------------------------------------
-- Localizable strings
--------------------------------------------------------------------------------------------------

BINDING_HEADER_BOTTOMBAR = "BottomBar Buttons";
BINDING_NAME_BOTTOMACTIONBUTTON1 = "BottomBar Button 1";
BINDING_NAME_BOTTOMACTIONBUTTON2 = "BottomBar Button 2";
BINDING_NAME_BOTTOMACTIONBUTTON3 = "BottomBar Button 3";
BINDING_NAME_BOTTOMACTIONBUTTON4 = "BottomBar Button 4";
BINDING_NAME_BOTTOMACTIONBUTTON5 = "BottomBar Button 5";
BINDING_NAME_BOTTOMACTIONBUTTON6 = "BottomBar Button 6";
BINDING_NAME_BOTTOMACTIONBUTTON7 = "BottomBar Button 7";
BINDING_NAME_BOTTOMACTIONBUTTON8 = "BottomBar Button 8";
BINDING_NAME_BOTTOMACTIONBUTTON9 = "BottomBar Button 9";
BINDING_NAME_BOTTOMACTIONBUTTON10 = "BottomBar Button 10";
BINDING_NAME_BOTTOMACTIONBUTTON11 = "BottomBar Button 11";
BINDING_NAME_BOTTOMACTIONBUTTON12 = "BottomBar Button 12";
BINDING_NAME_BOTTOMACTIONBUTTON13 = "BottomBar Button 13";
BINDING_NAME_BOTTOMACTIONBUTTON14 = "BottomBar Button 14";
BINDING_NAME_BOTTOMACTIONBUTTON15 = "BottomBar Button 15";
BINDING_NAME_BOTTOMACTIONBUTTON16 = "BottomBar Button 16";
BINDING_NAME_BOTTOMACTIONBUTTON17 = "BottomBar Button 17";
BINDING_NAME_BOTTOMACTIONBUTTON18 = "BottomBar Button 18";
BINDING_NAME_BOTTOMACTIONBUTTON19 = "BottomBar Button 19";
BINDING_NAME_BOTTOMACTIONBUTTON20 = "BottomBar Button 20";
BINDING_NAME_BOTTOMACTIONBUTTON21 = "BottomBar Button 21";
BINDING_NAME_BOTTOMACTIONBUTTON22 = "BottomBar Button 22";
BINDING_NAME_BOTTOMACTIONBUTTON23 = "BottomBar Button 23";
BINDING_NAME_BOTTOMACTIONBUTTON24 = "BottomBar Button 24";

BOTTOMBAR_HELP = "help";				-- must be lowercase; displays help
BOTTOMBAR_HIDE_ENDCAPS = "hidecaps";	-- must be lowercase; hides endcap art
BOTTOMBAR_SHOW_ENDCAPS = "showcaps";	-- must be lowercase; shows endcap art
BOTTOMBAR_LOCK = "lock";				-- must be lowercase; locks buttons
BOTTOMBAR_UNLOCK = "unlock";			-- must be lowercase; unlocks buttons
BOTTOMBAR_STATUS = "status";			-- must be lowercase; shows status
BOTTOMBAR_HIDE_LABELS = "hidelabels";	-- must be lowercase; hides hotkey labels
BOTTOMBAR_SHOW_LABELS = "showlabels";	-- must be lowercase; shows hotkey labels
BOTTOMBAR_HIDE_GRID = "hidegrid";		-- must be lowercase; hides the grid of empty buttons
BOTTOMBAR_SHOW_GRID = "showgrid";		-- must be lowercase; shows the grid of empty buttons

BOTTOMBAR_STATUS_HEADER = "|cffffff00BottomBar status:|r";
BOTTOMBAR_ENDCAPS_HIDDEN = "BottomBar: endcap art hidden";
BOTTOMBAR_ENDCAPS_SHOWN = "BottomBar: endcap art shown";
BOTTOMBAR_LOCKED = "BottomBar: buttons locked";
BOTTOMBAR_UNLOCKED = "BottomBar: buttons unlocked";
BOTTOMBAR_LABELS_HIDDEN = "BottomBar: hotkey labels hidden";
BOTTOMBAR_LABELS_SHOWN = "BottomBar: hotkey labels shown";
BOTTOMBAR_GRID_HIDDEN = "BottomBar: grid hidden";
BOTTOMBAR_GRID_SHOWN = "BottomBar: grid shown";

BOTTOMBAR_HELP_TEXT0 = " ";
BOTTOMBAR_HELP_TEXT1 = "|cffffff00BottomBar command help:|r";
BOTTOMBAR_HELP_TEXT2 = "|cff00ff00Use |r|cffffffff/bottombar <command>|r|cff00ff00 or |r|cffffffff/bb <command>|r|cff00ff00 to perform the following commands:|r";
BOTTOMBAR_HELP_TEXT3 = "|cffffffff"..BOTTOMBAR_HELP.."|r|cff00ff00: displays this message.|r";
BOTTOMBAR_HELP_TEXT4 = "|cffffffff"..BOTTOMBAR_STATUS.."|r|cff00ff00: displays status information about the current option settings.|r";
BOTTOMBAR_HELP_TEXT5 = "|cffffffff"..BOTTOMBAR_HIDE_ENDCAPS.."|r|cff00ff00: hides the main bar interface art.|r";
BOTTOMBAR_HELP_TEXT6 = "|cffffffff"..BOTTOMBAR_SHOW_ENDCAPS.."|r|cff00ff00: shows the main bar interface art.|r";
BOTTOMBAR_HELP_TEXT7 = "|cffffffff"..BOTTOMBAR_LOCK.."|r|cff00ff00: when locked, you have to shift-click to remove buttons from the bar.|r";
BOTTOMBAR_HELP_TEXT8 = "|cffffffff"..BOTTOMBAR_UNLOCK.."|r|cff00ff00: when unlocked, you can click and drag buttons from the bar.|r";
BOTTOMBAR_HELP_TEXT9 = "|cffffffff"..BOTTOMBAR_HIDE_LABELS.."|r|cff00ff00: hides the keyboard shortcut labels from the buttons.|r";
BOTTOMBAR_HELP_TEXT10 = "|cffffffff"..BOTTOMBAR_SHOW_LABELS.."|r|cff00ff00: shows the keyboard shortcut labels on the buttons.|r";
BOTTOMBAR_HELP_TEXT11 = "|cffffffff"..BOTTOMBAR_HIDE_GRID.."|r|cff00ff00: hides the grid of empty buttons, except when dragging.|r";
BOTTOMBAR_HELP_TEXT12 = "|cffffffff"..BOTTOMBAR_SHOW_GRID.."|r|cff00ff00: shows the grid of empty buttons always.|r";
BOTTOMBAR_HELP_TEXT13 = " ";
BOTTOMBAR_HELP_TEXT14 = "|cff00ff00For example: |r|cffffffff/bottombar hidecaps|r|cff00ff00 will turn off the eagle interface art from the main bar.|r";

--------------------------------------------------------------------------------------------------
-- Local variables
--------------------------------------------------------------------------------------------------

-- Function hooks
local lOriginal_UIParent_ManageFramePositions;
local lOriginal_SetItemRef;

--------------------------------------------------------------------------------------------------
-- Global variables
--------------------------------------------------------------------------------------------------

-- A few globals
BOTTOMBAR_OFFSET_Y = 36;
BOTTOMBAR_PETFIX_Y = 15;

--------------------------------------------------------------------------------------------------
-- Internal functions
--------------------------------------------------------------------------------------------------

local function BottomBar_SetState()
	if( BottomBarState ) then
		if( BottomBarState.HideEndCaps ) then
			-- Hide the end caps if desired
			getglobal("MainMenuBarLeftEndCap"):Hide();
			getglobal("MainMenuBarRightEndCap"):Hide();
		else
			getglobal("MainMenuBarLeftEndCap"):Show();
			getglobal("MainMenuBarRightEndCap"):Show();
		end
		local iButton;
		local label;
		local button;
		for iButton = 1, 24 do
			label = getglobal("BottomBarButton"..iButton.."HotKey");
			if( BottomBarState.HideLabels ) then
				label:Hide();
			elseif( label:GetText() ~= RANGE_INDICATOR ) then
				label:Show();
			end
			button = getglobal("BottomBarButton"..iButton);
			if( BottomBarState.HideGrid and button.showgrid - 1 == 0 and not HasAction(this:GetID()) ) then
				button:Hide();
			else
				button:Show();
			end
		end
	end
end

local function BottomBar_Status()
	DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_STATUS_HEADER);
	if( BottomBarState ) then
		if( BottomBarState.HideEndCaps ) then
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_ENDCAPS_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_ENDCAPS_SHOWN);
		end
		if( BottomBarState.Lock ) then
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LOCKED);
		else
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_UNLOCKED);
		end
		if( BottomBarState.HideLabels ) then
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LABELS_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LABELS_SHOWN);
		end
		if( BottomBarState.HideGrid ) then
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_GRID_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_GRID_SHOWN);
		end
	else
		DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_ENDCAPS_SHOWN);
		DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_UNLOCKED);
		DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LABELS_SHOWN);
		DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_GRID_SHOWN);
	end
end

function BottomBar_SlashCommandHandler(msg)
	if( msg ) then
		local command = string.lower(msg);
		if( command == "" or command == BOTTOMBAR_HELP ) then
			local index = 0;
			local value = getglobal("BOTTOMBAR_HELP_TEXT"..index);
			while( value ) do
				DEFAULT_CHAT_FRAME:AddMessage(value);
				index = index + 1;
				value = getglobal("BOTTOMBAR_HELP_TEXT"..index);
			end
		elseif( command == BOTTOMBAR_STATUS ) then
			BottomBar_Status();
		elseif( command == BOTTOMBAR_HIDE_ENDCAPS ) then
			BottomBarState.HideEndCaps = 1;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_ENDCAPS_HIDDEN);
		elseif( command == BOTTOMBAR_SHOW_ENDCAPS ) then
			BottomBarState.HideEndCaps = nil;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_ENDCAPS_SHOWN);
		elseif( command == BOTTOMBAR_LOCK ) then
			BottomBarState.Lock = 1;
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LOCKED);
		elseif( command == BOTTOMBAR_UNLOCK ) then
			BottomBarState.Lock = nil;
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_UNLOCKED);
		elseif( command == BOTTOMBAR_HIDE_LABELS ) then
			BottomBarState.HideLabels = 1;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LABELS_HIDDEN);
		elseif( command == BOTTOMBAR_SHOW_LABELS ) then
			BottomBarState.HideLabels = nil;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_LABELS_SHOWN);
		elseif( command == BOTTOMBAR_HIDE_GRID ) then
			BottomBarState.HideGrid = 1;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_GRID_HIDDEN);
		elseif( command == BOTTOMBAR_SHOW_GRID ) then
			BottomBarState.HideGrid = nil;
			BottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(BOTTOMBAR_GRID_SHOWN);
		end
	end
end

--------------------------------------------------------------------------------------------------
-- OnFoo functions
--------------------------------------------------------------------------------------------------

function BottomBar_OnLoad()
	this:RegisterEvent("VARIABLES_LOADED");

	-- Register our slash command
	SLASH_BOTTOMBAR1 = "/bottombar";
	SLASH_BOTTOMBAR2 = "/bb";
	SlashCmdList["BOTTOMBAR"] = function(msg)
		BottomBar_SlashCommandHandler(msg);
	end
	
	-- Hook UIParent_ManageFramePositions
	lOriginal_UIParent_ManageFramePositions = UIParent_ManageFramePositions;
	UIParent_ManageFramePositions = BottomBar_UIParent_ManageFramePositions;
	
	-- Hook SetItemRef
	lOriginal_SetItemRef = SetItemRef;
	SetItemRef = BottomBar_SetItemRef;

	if( DEFAULT_CHAT_FRAME ) then
		DEFAULT_CHAT_FRAME:AddMessage("Telo's BottomBar AddOn loaded");
	end
	UIErrorsFrame:AddMessage("Telo's BottomBar AddOn loaded", 1.0, 1.0, 1.0, 1.0, UIERRORS_HOLD_TIME);
end

function BottomBar_OnShow()
	-- Leverage the frame management functionality to manage our position
	UIPARENT_MANAGED_FRAME_POSITIONS["BottomBar"] = {baseY = 17, reputation = 9, maxLevel = -5, anchorTo = "ActionButton1", point = "BOTTOMLEFT", rpoint = "TOPLEFT"};
	BottomBar_UIParent_ManageFramePositions();
	
	BottomBar_SetState();
end

function BottomBar_OnEvent()
	if( event == "VARIABLES_LOADED" ) then
		if( not BottomBarState ) then
			BottomBarState = { };
		else
			BottomBar_SetState();
		end
	end
end

function BottomBar_Liar()
	return true;
end

function BottomBar_UIParent_ManageFramePositions()
	-- Set the state so that both of the bottom multibars are present
	local lOriginal_SHOW_MULTI_ACTIONBAR_1 = SHOW_MULTI_ACTIONBAR_1;
	local lOriginal_SHOW_MULTI_ACTIONBAR_2 = SHOW_MULTI_ACTIONBAR_2;
	SHOW_MULTI_ACTIONBAR_1 = true;
	SHOW_MULTI_ACTIONBAR_2 = true;
	
	-- Hook both of the IsShown methods to say that both multibars are shown
	local lOriginal_MultiBarBottomRight_IsShown = MultiBarBottomRight.IsShown;
	MultiBarBottomRight.IsShown = BottomBar_Liar;
	local lOriginal_MultiBarBottomLeft_IsShown = MultiBarBottomLeft.IsShown;
	MultiBarBottomLeft.IsShown = BottomBar_Liar;
	
	-- And hook the IsVisible method for both, as well
	local lOriginal_MultiBarBottomRight_IsVisible = MultiBarBottomRight.IsVisible;
	MultiBarBottomRight.IsVisible = BottomBar_Liar;
	local lOriginal_MultiBarBottomLeft_IsVisible = MultiBarBottomLeft.IsVisible;
	MultiBarBottomLeft.IsVisible = BottomBar_Liar;

	-- Call the original function
	lOriginal_UIParent_ManageFramePositions();
	
	-- Unhook the IsVisible methods
	MultiBarBottomRight.IsVisible = lOriginal_MultiBarBottomRight_IsVisible;
	MultiBarBottomLeft.IsVisible = lOriginal_MultiBarBottomLeft_IsVisible;

	-- Unhook the IsShown methods
	MultiBarBottomRight.IsShown = lOriginal_MultiBarBottomRight_IsShown;
	MultiBarBottomLeft.IsShown = lOriginal_MultiBarBottomLeft_IsShown;
	
	-- Restore state
	SHOW_MULTI_ACTIONBAR_1 = lOriginal_SHOW_MULTI_ACTIONBAR_1;
	SHOW_MULTI_ACTIONBAR_2 = lOriginal_SHOW_MULTI_ACTIONBAR_2;
end

function BottomBar_SetItemRef(link, text, button)
	lOriginal_SetItemRef(link, text, button);
	
	if( ItemRefTooltip:IsShown() ) then
		ItemRefTooltip:ClearAllPoints();
		ItemRefTooltip:SetPoint("BOTTOM", "UIParent", "BOTTOM", 0, 105 + BOTTOMBAR_OFFSET_Y);
	end
end

function BottomBarButton_OnLoad()
	this.showgrid = 1;
	this.flashing = 0;
	this.flashtime = 0;
	this:SetAttribute("type", "action");
	this:SetAttribute("checkselfcast", true);
	this:SetAttribute("useparent-unit", true);
	this:RegisterForDrag("LeftButton", "RightButton");
	this:RegisterForClicks("AnyUp");
	this:RegisterEvent("PLAYER_ENTERING_WORLD");
	this:RegisterEvent("ACTIONBAR_SHOWGRID");
	this:RegisterEvent("ACTIONBAR_HIDEGRID");
	this:RegisterEvent("ACTIONBAR_SLOT_CHANGED");
	this:RegisterEvent("UPDATE_BINDINGS");
	BottomBarButton_Update();	

	BottomBarButton_UpdateHotkeys();
end

function BottomBarButton_UpdateHotkeys()
	local name = this:GetName();
	local hotkey = getglobal(name.."HotKey");
	local id = this:GetID();
	local s, e, num = string.find(name, "^BottomBarButton(%d+)$");
	local action = "BOTTOMACTIONBUTTON"..num;
	local key = GetBindingKey(action) or GetBindingKey("CLICK "..name..":LeftButton");
	local text = GetBindingText(key, "KEY_", 1);
	
	if( text == "" ) then
		hotkey:SetText(RANGE_INDICATOR);
		hotkey:SetPoint("TOPLEFT", this, "TOPLEFT", 1, -2);
		hotkey:Hide();
	else
		text = string.gsub(text, "CTRL%-", "C-");
		text = string.gsub(text, "ALT%-", "A-");
		text = string.gsub(text, "SHIFT%-", "S-");
		text = string.gsub(text, "Num Pad", "NP");
		text = string.gsub(text, "Backspace", "Bksp");
		text = string.gsub(text, "Spacebar", "Space");
		text = string.gsub(text, "Page", "Pg");
		text = string.gsub(text, "Down", "Dn");
		text = string.gsub(text, "Arrow", "");
		text = string.gsub(text, "Insert", "Ins");
		text = string.gsub(text, "Delete", "Del");
		
		hotkey:SetText(text);
		hotkey:SetPoint("TOPLEFT", this, "TOPLEFT", -2, -2);
		if( not BottomBarState.HideLabels ) then
			hotkey:Show();
		end
	end
end

function BottomBarButton_Update()
	local icon = getglobal(this:GetName().."Icon");
	local buttonCooldown = getglobal(this:GetName().."Cooldown");
	local action = this:GetID();
	local texture = GetActionTexture(action);
	if( texture ) then
		icon:SetTexture(texture);
		icon:Show();
		this.rangeTimer = -1;
		this:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2");
	else
		icon:Hide();
		buttonCooldown:Hide();
		this.rangeTimer = nil;
		this:SetNormalTexture("Interface\\Buttons\\UI-Quickslot");
		local hotkey = getglobal(this:GetName().."HotKey");
		if( hotkey:GetText() == RANGE_INDICATOR ) then
			hotkey:Hide();
		else
			hotkey:SetVertexColor(0.6, 0.6, 0.6);
		end
	end
	BottomBarButton_UpdateCount();
	if( HasAction(action) ) then
		if( not this.eventsRegistered ) then
			this:RegisterEvent("ACTIONBAR_UPDATE_STATE");
			this:RegisterEvent("ACTIONBAR_UPDATE_USABLE");
			this:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN");
			this:RegisterEvent("UPDATE_INVENTORY_ALERTS");
			this:RegisterEvent("PLAYER_AURAS_CHANGED");
			this:RegisterEvent("PLAYER_TARGET_CHANGED");
			this:RegisterEvent("UNIT_INVENTORY_CHANGED");
			this:RegisterEvent("CRAFT_SHOW");
			this:RegisterEvent("CRAFT_CLOSE");
			this:RegisterEvent("TRADE_SKILL_SHOW");
			this:RegisterEvent("TRADE_SKILL_CLOSE");
			this:RegisterEvent("PLAYER_ENTER_COMBAT");
			this:RegisterEvent("PLAYER_LEAVE_COMBAT");
			this:RegisterEvent("START_AUTOREPEAT_SPELL");
			this:RegisterEvent("STOP_AUTOREPEAT_SPELL");
			this.eventsRegistered = 1;
		end
		if( not this:GetAttribute("statehidden") ) then
			this:Show();
		end
		BottomBarButton_UpdateState();
		BottomBarButton_UpdateUsable();
		BottomBarButton_UpdateCooldown();
		BottomBarButton_UpdateFlash();
	else
		if( this.eventsRegistered ) then
			this:UnregisterEvent("ACTIONBAR_UPDATE_STATE");
			this:UnregisterEvent("ACTIONBAR_UPDATE_USABLE");
			this:UnregisterEvent("ACTIONBAR_UPDATE_COOLDOWN");
			this:UnregisterEvent("UPDATE_INVENTORY_ALERTS");
			this:UnregisterEvent("PLAYER_AURAS_CHANGED");
			this:UnregisterEvent("PLAYER_TARGET_CHANGED");
			this:UnregisterEvent("UNIT_INVENTORY_CHANGED");
			this:UnregisterEvent("CRAFT_SHOW");
			this:UnregisterEvent("CRAFT_CLOSE");
			this:UnregisterEvent("TRADE_SKILL_SHOW");
			this:UnregisterEvent("TRADE_SKILL_CLOSE");
			this:UnregisterEvent("PLAYER_ENTER_COMBAT");
			this:UnregisterEvent("PLAYER_LEAVE_COMBAT");
			this:UnregisterEvent("START_AUTOREPEAT_SPELL");
			this:UnregisterEvent("STOP_AUTOREPEAT_SPELL");
			this.eventsRegistered = nil;
		end

		local showgrid = this.showgrid;
		if( BottomBarState and BottomBarState.HideGrid ) then
			showgrid = showgrid - 1;
		end
		if( showgrid == 0 ) then
			this:Hide();
		else
			buttonCooldown:Hide();
		end
	end

	-- Add a green border if button is an equipped item
	local border = getglobal(this:GetName().."Border");
	if( IsEquippedAction(action) ) then
		border:SetVertexColor(0, 1.0, 0, 0.35);
		border:Show();
	else
		border:Hide();
	end

	-- Update Macro Text
	local macroName = getglobal(this:GetName().."Name");
	if( not IsConsumableAction(action) and not IsStackableAction(action) ) then
		macroName:SetText(GetActionText(action));
	else
		macroName:SetText("");
	end
	
	-- Update tooltip
	if( GameTooltip:GetOwner() == this ) then
		BottomBarButton_SetTooltip(this);
	end
	
	this.feedback_action = action;
end

function BottomBarButton_ShowGrid(button)
	if( not button ) then
		button = this;
	end

	button.showgrid = button.showgrid + 1;
	getglobal(button:GetName().."NormalTexture"):SetVertexColor(1.0, 1.0, 1.0);
	if( not button:GetAttribute("statehidden") ) then
		button:Show();
	end
end

function BottomBarButton_HideGrid(button)
	if( not button ) then
		button = this;
	end
	
	button.showgrid = button.showgrid - 1;
	local showgrid = button.showgrid;
	if( BottomBarState and BottomBarState.HideGrid ) then
		showgrid = showgrid - 1;
	end
	if( showgrid == 0 and not HasAction(button:GetID()) ) then
		button:Hide();
	end
end

function BottomBarButton_UpdateState(button)
	if( not button ) then
		button = this;
	end

	if( IsCurrentAction(button:GetID()) or IsAutoRepeatAction(button:GetID()) ) then
		button:SetChecked(1);
	else
		button:SetChecked(0);
	end
end

function BottomBarButton_UpdateUsable()
	local icon = getglobal(this:GetName().."Icon");
	local normalTexture = getglobal(this:GetName().."NormalTexture");
	local isUsable, notEnoughMana = IsUsableAction(this:GetID());
	if( isUsable ) then
		icon:SetVertexColor(1.0, 1.0, 1.0);
		normalTexture:SetVertexColor(1.0, 1.0, 1.0);
	elseif( notEnoughMana ) then
		icon:SetVertexColor(0.5, 0.5, 1.0);
		normalTexture:SetVertexColor(0.5, 0.5, 1.0);
	else
		icon:SetVertexColor(0.4, 0.4, 0.4);
		normalTexture:SetVertexColor(1.0, 1.0, 1.0);
	end
end

function BottomBarButton_UpdateCount()
	local text = getglobal(this:GetName().."Count");
	local action = this:GetID();
	if( IsConsumableAction(action) or IsStackableAction(action) ) then
		text:SetText(GetActionCount(action));
	else
		text:SetText("");
	end
end

function BottomBarButton_UpdateCooldown()
	local cooldown = getglobal(this:GetName().."Cooldown");
	local start, duration, enable = GetActionCooldown(this:GetID());
	CooldownFrame_SetTimer(cooldown, start, duration, enable);
end

function BottomBarButton_OnEvent(event)
	if( event == "PLAYER_ENTERING_WORLD" ) then
		local id = this:GetID();
		-- Cooperate with SideBar if present
		if( SideBar_OnLoad ) then
			if( id > 96 ) then
				if( UnitClass("player") == "Druid" ) then
					this:SetID(id - 48);
				elseif( UnitClass("player") == "Warrior" ) then
					this:SetID(id - 60);
				elseif( UnitClass("player") == "Rogue" and id < 109 ) then
					this:SetID(id - 36);
				else
					this:SetID(id - 24);
				end
			end
		else
			if( id > 96 and id < 109 ) then
				if( UnitClass("player") == "Druid" ) then
					this:SetID(id - 12);
				elseif( UnitClass("player") == "Warrior" ) then
					this:SetID(id - 36);
				end
			end
		end
		BottomBarButton_Update();
		return;
	end
	if( event == "ACTIONBAR_SLOT_CHANGED" ) then
		if( arg1 == 0 or arg1 == this:GetID() ) then
			BottomBarButton_Update();
		end
		return;
	end
	if( event == "ACTIONBAR_SHOWGRID" ) then
		BottomBarButton_ShowGrid();
		return;
	end
	if( event == "ACTIONBAR_HIDEGRID" ) then
		BottomBarButton_HideGrid();
		return;
	end
	if( event == "UPDATE_BINDINGS" ) then
		BottomBarButton_UpdateHotkeys();
	end

	-- All event handlers below this line are only set when the button has an action
	if( event == "PLAYER_TARGET_CHANGED" ) then
		this.rangeTimer = -1;
	elseif( event == "ACTIONBAR_UPDATE_STATE" ) then
		BottomBarButton_UpdateState();
	elseif( event == "ACTIONBAR_UPDATE_USABLE" ) then
		BottomBarButton_UpdateUsable();
	elseif( event == "ACTIONBAR_UPDATE_COOLDOWN" ) then
		BottomBarButton_UpdateCooldown();
	elseif( event == "CRAFT_SHOW" or event == "CRAFT_CLOSE" or event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_CLOSE" ) then
		BottomBarButton_UpdateState();
	elseif( event == "PLAYER_ENTER_COMBAT" ) then
		if( IsAttackAction(this:GetID()) ) then
			BottomBarButton_StartFlash();
		end
	elseif( event == "PLAYER_LEAVE_COMBAT" ) then
		if( IsAttackAction(this:GetID()) ) then
			BottomBarButton_StopFlash();
		end
	elseif( event == "START_AUTOREPEAT_SPELL" ) then
		if( IsAutoRepeatAction(this:GetID()) ) then
			BottomBarButton_StartFlash();
		end
	elseif( event == "STOP_AUTOREPEAT_SPELL" ) then
		if( BottomBarButton_IsFlashing() and not IsAttackAction(this:GetID()) ) then
			BottomBarButton_StopFlash();
		end
	end
end

function BottomBarButton_SetTooltip(self)
	local s, e, num = string.find(self:GetName(), "^BottomBarButton(%d+)$");
	if( (num + 0) > 12 ) then
		GameTooltip:SetOwner(self, "ANCHOR_LEFT");
	else
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	end
		
	if( GameTooltip:SetAction(self:GetID()) ) then
		self.updateTooltip = BottomBarButton_SetTooltip;
	else
		self.updateTooltip = nil;
	end
end

function BottomBarButton_OnUpdate(elapsed)
	if( BottomBarButton_IsFlashing() ) then
		this.flashtime = this.flashtime - elapsed;
		if( this.flashtime <= 0 ) then
			local overtime = -this.flashtime;
			if( overtime >= ATTACK_BUTTON_FLASH_TIME ) then
				overtime = 0;
			end
			this.flashtime = ATTACK_BUTTON_FLASH_TIME - overtime;

			local flashTexture = getglobal(this:GetName().."Flash");
			if( flashTexture:IsShown() ) then
				flashTexture:Hide();
			else
				flashTexture:Show();
			end
		end
	end
	
	-- Handle range indicator
	if( this.rangeTimer ) then
		this.rangeTimer = this.rangeTimer - elapsed;

		if( this.rangeTimer <= 0 ) then
			local count = getglobal(this:GetName().."HotKey");
			local valid = IsActionInRange(this:GetID());
			if( count:GetText() == RANGE_INDICATOR ) then
				if( valid == 0 ) then
					count:Show();
					count:SetVertexColor(1.0, 0.1, 0.1);
				elseif( valid == 1 ) then
					count:Show();
					count:SetVertexColor(0.6, 0.6, 0.6);
				else
					count:Hide();
				end
			else
				if( valid == 0 ) then
					count:SetVertexColor(1.0, 0.1, 0.1);
				else
					count:SetVertexColor(0.6, 0.6, 0.6);
				end
			end
			this.rangeTimer = TOOLTIP_UPDATE_TIME;
		end
	end
end

function BottomBarButton_UpdateFlash()
	local id = this:GetID();
	if( (IsAttackAction(id) and IsCurrentAction(id)) or IsAutoRepeatAction(id) ) then
		BottomBarButton_StartFlash();
	else
		BottomBarButton_StopFlash();
	end
end

function BottomBarButton_StartFlash()
	this.flashing = 1;
	this.flashtime = 0;
	BottomBarButton_UpdateState();
end

function BottomBarButton_StopFlash()
	this.flashing = 0;
	getglobal(this:GetName().."Flash"):Hide();
	BottomBarButton_UpdateState();
end

function BottomBarButton_IsFlashing()
	if( this.flashing == 1 ) then
		return 1;
	else
		return nil;
	end
end
