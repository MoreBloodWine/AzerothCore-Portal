--[[

	SecondBottomBar: Adds two twelve button bars to the bottom of the screen above Telo's BottomBar
		Bottombar copyright: 2004 by Telo

	- There are hotkey bindings for each of the added buttons

]]

--------------------------------------------------------------------------------------------------
-- Localizable strings
--------------------------------------------------------------------------------------------------

BINDING_HEADER_SECONDBOTTOMBAR = "SecondBottomBar Buttons";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON1 = "SecondBottomBar Button 1";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON2 = "SecondBottomBar Button 2";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON3 = "SecondBottomBar Button 3";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON4 = "SecondBottomBar Button 4";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON5 = "SecondBottomBar Button 5";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON6 = "SecondBottomBar Button 6";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON7 = "SecondBottomBar Button 7";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON8 = "SecondBottomBar Button 8";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON9 = "SecondBottomBar Button 9";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON10 = "SecondBottomBar Button 10";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON11 = "SecondBottomBar Button 11";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON12 = "SecondBottomBar Button 12";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON13 = "SecondBottomBar Button 13";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON14 = "SecondBottomBar Button 14";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON15 = "SecondBottomBar Button 15";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON16 = "SecondBottomBar Button 16";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON17 = "SecondBottomBar Button 17";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON18 = "SecondBottomBar Button 18";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON19 = "SecondBottomBar Button 19";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON20 = "SecondBottomBar Button 20";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON21 = "SecondBottomBar Button 21";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON22 = "SecondBottomBar Button 22";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON23 = "SecondBottomBar Button 23";
BINDING_NAME_SECONDBOTTOMACTIONBUTTON24 = "SecondBottomBar Button 24";

SECONDBOTTOMBAR_HELP = "help";				-- must be lowercase; displays help
SECONDBOTTOMBAR_HIDE_ENDCAPS = "hidecaps";	-- must be lowercase; hides endcap art
SECONDBOTTOMBAR_SHOW_ENDCAPS = "showcaps";	-- must be lowercase; shows endcap art
SECONDBOTTOMBAR_LOCK = "lock";				-- must be lowercase; locks buttons
SECONDBOTTOMBAR_UNLOCK = "unlock";			-- must be lowercase; unlocks buttons
SECONDBOTTOMBAR_STATUS = "status";			-- must be lowercase; shows status
SECONDBOTTOMBAR_HIDE_LABELS = "hidelabels";	-- must be lowercase; hides hotkey labels
SECONDBOTTOMBAR_SHOW_LABELS = "showlabels";	-- must be lowercase; shows hotkey labels
SECONDBOTTOMBAR_HIDE_GRID = "hidegrid";		-- must be lowercase; hides the grid of empty buttons
SECONDBOTTOMBAR_SHOW_GRID = "showgrid";		-- must be lowercase; shows the grid of empty buttons

SECONDBOTTOMBAR_STATUS_HEADER = "|cffffff00SecondBottomBar status:|r";
SECONDBOTTOMBAR_ENDCAPS_HIDDEN = "SecondBottomBar: endcap art hidden";
SECONDBOTTOMBAR_ENDCAPS_SHOWN = "SecondBottomBar: endcap art shown";
SECONDBOTTOMBAR_LOCKED = "SecondBottomBar: buttons locked";
SECONDBOTTOMBAR_UNLOCKED = "SecondBottomBar: buttons unlocked";
SECONDBOTTOMBAR_LABELS_HIDDEN = "SecondBottomBar: hotkey labels hidden";
SECONDBOTTOMBAR_LABELS_SHOWN = "SecondBottomBar: hotkey labels shown";
SECONDBOTTOMBAR_GRID_HIDDEN = "SecondBottomBar: grid hidden";
SECONDBOTTOMBAR_GRID_SHOWN = "SecondBottomBar: grid shown";

SECONDBOTTOMBAR_HELP_TEXT0 = " ";
SECONDBOTTOMBAR_HELP_TEXT1 = "|cffffff00SecondBottomBar command help:|r";
SECONDBOTTOMBAR_HELP_TEXT2 = "|cff00ff00Use |r|cffffffff/secondbottombar <command>|r|cff00ff00 or |r|cffffffff/bb <command>|r|cff00ff00 to perform the following commands:|r";
SECONDBOTTOMBAR_HELP_TEXT3 = "|cffffffff"..SECONDBOTTOMBAR_HELP.."|r|cff00ff00: displays this message.|r";
SECONDBOTTOMBAR_HELP_TEXT4 = "|cffffffff"..SECONDBOTTOMBAR_STATUS.."|r|cff00ff00: displays status information about the current option settings.|r";
SECONDBOTTOMBAR_HELP_TEXT5 = "|cffffffff"..SECONDBOTTOMBAR_HIDE_ENDCAPS.."|r|cff00ff00: hides the main bar interface art.|r";
SECONDBOTTOMBAR_HELP_TEXT6 = "|cffffffff"..SECONDBOTTOMBAR_SHOW_ENDCAPS.."|r|cff00ff00: shows the main bar interface art.|r";
SECONDBOTTOMBAR_HELP_TEXT7 = "|cffffffff"..SECONDBOTTOMBAR_LOCK.."|r|cff00ff00: when locked, you have to shift-click to remove buttons from the bar.|r";
SECONDBOTTOMBAR_HELP_TEXT8 = "|cffffffff"..SECONDBOTTOMBAR_UNLOCK.."|r|cff00ff00: when unlocked, you can click and drag buttons from the bar.|r";
SECONDBOTTOMBAR_HELP_TEXT9 = "|cffffffff"..SECONDBOTTOMBAR_HIDE_LABELS.."|r|cff00ff00: hides the keyboard shortcut labels from the buttons.|r";
SECONDBOTTOMBAR_HELP_TEXT10 = "|cffffffff"..SECONDBOTTOMBAR_SHOW_LABELS.."|r|cff00ff00: shows the keyboard shortcut labels on the buttons.|r";
SECONDBOTTOMBAR_HELP_TEXT11 = "|cffffffff"..SECONDBOTTOMBAR_HIDE_GRID.."|r|cff00ff00: hides the grid of empty buttons, except when dragging.|r";
SECONDBOTTOMBAR_HELP_TEXT12 = "|cffffffff"..SECONDBOTTOMBAR_SHOW_GRID.."|r|cff00ff00: shows the grid of empty buttons always.|r";
SECONDBOTTOMBAR_HELP_TEXT13 = " ";
SECONDBOTTOMBAR_HELP_TEXT14 = "|cff00ff00For example: |r|cffffffff/secondbottombar hidecaps|r|cff00ff00 will turn off the eagle interface art from the main bar.|r";

--------------------------------------------------------------------------------------------------
-- Internal functions
--------------------------------------------------------------------------------------------------

local function SecondBottomBar_SetState()
	if( SecondBottomBarState ) then
		if( SecondBottomBarState.HideEndCaps ) then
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
			label = getglobal("SecondBottomBarButton"..iButton.."HotKey");
			if( SecondBottomBarState.HideLabels ) then
				label:Hide();
			elseif( label:GetText() ~= RANGE_INDICATOR ) then
				label:Show();
			end
			button = getglobal("SecondBottomBarButton"..iButton);
			if( SecondBottomBarState.HideGrid and button.showgrid - 1 == 0  and not HasAction(button:GetID()) ) then
				button:Hide();
			else
				button:Show();
			end
		end
	end
end

local function SecondBottomBar_Status()
	DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_STATUS_HEADER);
	if( SecondBottomBarState ) then
		if( SecondBottomBarState.HideEndCaps ) then
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_ENDCAPS_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_ENDCAPS_SHOWN);
		end
		if( SecondBottomBarState.Lock ) then
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LOCKED);
		else
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_UNLOCKED);
		end
		if( SecondBottomBarState.HideLabels ) then
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LABELS_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LABELS_SHOWN);
		end
		if( SecondBottomBarState.HideGrid ) then
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_GRID_HIDDEN);
		else
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_GRID_SHOWN);
		end
	else
		DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_ENDCAPS_SHOWN);
		DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_UNLOCKED);
		DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LABELS_SHOWN);
		DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_GRID_SHOWN);
	end
end

function SecondBottomBar_SlashCommandHandler(msg)
	if( msg ) then
		local command = string.lower(msg);
		if( command == "" or command == SECONDBOTTOMBAR_HELP ) then
			local index = 0;
			local value = getglobal("SECONDBOTTOMBAR_HELP_TEXT"..index);
			while( value ) do
				DEFAULT_CHAT_FRAME:AddMessage(value);
				index = index + 1;
				value = getglobal("SECONDBOTTOMBAR_HELP_TEXT"..index);
			end
		elseif( command == SECONDBOTTOMBAR_STATUS ) then
			SecondBottomBar_Status();
		elseif( command == SECONDBOTTOMBAR_HIDE_ENDCAPS ) then
			SecondBottomBarState.HideEndCaps = 1;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_ENDCAPS_HIDDEN);
		elseif( command == SECONDBOTTOMBAR_SHOW_ENDCAPS ) then
			SecondBottomBarState.HideEndCaps = nil;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_ENDCAPS_SHOWN);
		elseif( command == SECONDBOTTOMBAR_LOCK ) then
			SecondBottomBarState.Lock = 1;
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LOCKED);
		elseif( command == SECONDBOTTOMBAR_UNLOCK ) then
			SecondBottomBarState.Lock = nil;
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_UNLOCKED);
		elseif( command == SECONDBOTTOMBAR_HIDE_LABELS ) then
			SecondBottomBarState.HideLabels = 1;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LABELS_HIDDEN);
		elseif( command == SECONDBOTTOMBAR_SHOW_LABELS ) then
			SecondBottomBarState.HideLabels = nil;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_LABELS_SHOWN);
		elseif( command == SECONDBOTTOMBAR_HIDE_GRID ) then
			SecondBottomBarState.HideGrid = 1;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_GRID_HIDDEN);
		elseif( command == SECONDBOTTOMBAR_SHOW_GRID ) then
			SecondBottomBarState.HideGrid = nil;
			SecondBottomBar_SetState();
			DEFAULT_CHAT_FRAME:AddMessage(SECONDBOTTOMBAR_GRID_SHOWN);
		end
	end
end

--------------------------------------------------------------------------------------------------
-- OnFoo functions
--------------------------------------------------------------------------------------------------

function SecondBottomBar_OnLoad()
	this:RegisterEvent("VARIABLES_LOADED");
	PETACTIONBAR_YPOS = 98;
	-- Register our slash command
	SLASH_SECONDBOTTOMBAR1 = "/secondbottombar";
	SLASH_SECONDBOTTOMBAR2 = "/sbb";
	SlashCmdList["SECONDBOTTOMBAR"] = function(msg)
		SecondBottomBar_SlashCommandHandler(msg);
	end

	if( DEFAULT_CHAT_FRAME ) then
		DEFAULT_CHAT_FRAME:AddMessage("SecondBottomBar AddOn loaded");
	end
	UIErrorsFrame:AddMessage("SecondBottomBar AddOn loaded", 1.0, 1.0, 1.0, 1.0, UIERRORS_HOLD_TIME);

	end

function SecondBottomBar_OnShow()

	--Hide the petbar and shapeshiftbar backdrop, as they don´t like being moved around.
	SlidingActionBarTexture0:Hide();
	SlidingActionBarTexture1:Hide();
	
	--Move the Shapeshift/Stance/Aura bar
	UIPARENT_MANAGED_FRAME_POSITIONS["ShapeshiftBarFrame"] = {baseY = 0, bottomLeft = 2, reputation = 9, maxLevel = -5, anchorTo = "SecondBottomBar", point = "BOTTOMLEFT", rpoint = "TOPLEFT", xOffset = 17};
	
	BottomBar_UIParent_ManageFramePositions();
	SecondBottomBar_SetState();
end

function SecondBottomBar_OnEvent()
	if( event == "VARIABLES_LOADED" ) then
		if( not SecondBottomBarState ) then
			SecondBottomBarState = { };
		else
			SecondBottomBar_SetState();
		end
	end
end

function SecondBottomBarButton_OnLoad()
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
	SecondBottomBarButton_Update();
	
	SecondBottomBarButton_UpdateHotkeys();
end

function SecondBottomBarButton_UpdateHotkeys()
	local name = this:GetName();
	local hotkey = getglobal(name.."HotKey");
	local id = this:GetID();
	local s, e, num = string.find(name, "^SecondBottomBarButton(%d+)$");
	local action = "SECONDBOTTOMACTIONBUTTON"..id;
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

function SecondBottomBarButton_Update()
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
	SecondBottomBarButton_UpdateCount();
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
		SecondBottomBarButton_UpdateState();
		SecondBottomBarButton_UpdateUsable();
		SecondBottomBarButton_UpdateCooldown();
		SecondBottomBarButton_UpdateFlash();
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
		if( SecondBottomBarState and SecondBottomBarState.HideGrid ) then
			showgrid = showgrid - 1;
		end
		if ( showgrid == 0 ) then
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
		SecondBottomBarButton_SetTooltip(this);
	end
	
	this.feedback_action = action;
end

function SecondBottomBarButton_ShowGrid(button)
	if( not button ) then
		button = this;
	end

	button.showgrid = button.showgrid + 1;
	getglobal(button:GetName().."NormalTexture"):SetVertexColor(1.0, 1.0, 1.0);
	if( not button:GetAttribute("statehidden") ) then
		button:Show();
	end
end

function SecondBottomBarButton_HideGrid(button)
	if( not button ) then
		button = this;
	end
	
	button.showgrid = button.showgrid - 1;
	local showgrid = button.showgrid;
	if( SecondBottomBarState and SecondBottomBarState.HideGrid ) then
		showgrid = showgrid - 1;
	end
	if( showgrid == 0 and not HasAction(button:GetID()) ) then
		button:Hide();
	end
end

function SecondBottomBarButton_UpdateState(button)
	if( not button ) then
		button = this;
	end

	if( IsCurrentAction(button:GetID()) or IsAutoRepeatAction(button:GetID()) ) then
		button:SetChecked(1);
	else
		button:SetChecked(0);
	end
end

function SecondBottomBarButton_UpdateUsable()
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

function SecondBottomBarButton_UpdateCount()
	local text = getglobal(this:GetName().."Count");
	local action = this:GetID();
	if( IsConsumableAction(action) or IsStackableAction(action) ) then
		text:SetText(GetActionCount(action));
	else
		text:SetText("");
	end
end

function SecondBottomBarButton_UpdateCooldown()
	local cooldown = getglobal(this:GetName().."Cooldown");
	local start, duration, enable = GetActionCooldown(this:GetID());
	CooldownFrame_SetTimer(cooldown, start, duration, enable);
end

function SecondBottomBarButton_OnEvent(event)

	if( event == "ACTIONBAR_SLOT_CHANGED" ) then
		if( arg1 == 0 or arg1 == this:GetID() ) then
			SecondBottomBarButton_Update();
		end
		return;
	end
	if ( event == "ACTIONBAR_SHOWGRID" ) then
		SecondBottomBarButton_ShowGrid();
		return;
	end
	if ( event == "ACTIONBAR_HIDEGRID" ) then
		SecondBottomBarButton_HideGrid();
		return;
	end
	if ( event == "UPDATE_BINDINGS" ) then
		SecondBottomBarButton_UpdateHotkeys();
	end
	
	-- All event handlers below this line are only set when the button has an action
	if( event == "PLAYER_TARGET_CHANGED" ) then
		this.rangeTimer = -1;
	elseif( event == "ACTIONBAR_UPDATE_STATE" ) then
		SecondBottomBarButton_UpdateState();
	elseif( event == "ACTIONBAR_UPDATE_USABLE" ) then
		SecondBottomBarButton_UpdateUsable();
	elseif( event == "ACTIONBAR_UPDATE_COOLDOWN" ) then
		SecondBottomBarButton_UpdateCooldown();
	elseif( event == "CRAFT_SHOW" or event == "CRAFT_CLOSE" or event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_CLOSE" ) then
		SecondBottomBarButton_UpdateState();
	elseif( event == "PLAYER_ENTER_COMBAT" ) then
		if( IsAttackAction(this:GetID()) ) then
			SecondBottomBarButton_StartFlash();
		end
	elseif( event == "PLAYER_LEAVE_COMBAT" ) then
		if( IsAttackAction(this:GetID()) ) then
			SecondBottomBarButton_StopFlash();
		end
	elseif( event == "START_AUTOREPEAT_SPELL" ) then
		if( IsAutoRepeatAction(this:GetID()) ) then
			SecondBottomBarButton_StartFlash();
		end
	elseif( event == "STOP_AUTOREPEAT_SPELL" ) then
		if( SecondBottomBarButton_IsFlashing() and not IsAttackAction(this:GetID()) ) then
			SecondBottomBarButton_StopFlash();
		end
	end
end

function SecondBottomBarButton_SetTooltip(self)
	local s, e, num = string.find(self:GetName(), "^SecondBottomBarButton(%d+)$");
	if( (num + 0) > 12 ) then
		GameTooltip:SetOwner(self, "ANCHOR_LEFT");
	else
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	end
		
	if( GameTooltip:SetAction(self:GetID()) ) then
		self.updateTooltip = SecondBottomBarButton_SetTooltip;
	else
		self.updateTooltip = nil;
	end
end

function SecondBottomBarButton_OnUpdate(elapsed)
	if( SecondBottomBarButton_IsFlashing() ) then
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

function SecondBottomBarButton_UpdateFlash()
	local id = this:GetID();
	if( (IsAttackAction(id) and IsCurrentAction(id)) or IsAutoRepeatAction(id) ) then
		SecondBottomBarButton_StartFlash();
	else
		SecondBottomBarButton_StopFlash();
	end
end

function SecondBottomBarButton_StartFlash()
	this.flashing = 1;
	this.flashtime = 0;
	SecondBottomBarButton_UpdateState();
end

function SecondBottomBarButton_StopFlash()
	this.flashing = 0;
	getglobal(this:GetName().."Flash"):Hide();
	SecondBottomBarButton_UpdateState();
end

function SecondBottomBarButton_IsFlashing()
	if( this.flashing == 1 ) then
		return 1;
	else
		return nil;
	end
end
