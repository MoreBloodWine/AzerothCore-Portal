QGH_History = {};
QGH_FullHistory = {};
QuestGuru_HistoryHeaders = {};
QuestGuru_numHistory = 0;
QuestGuru_currHistory = 2;
QuestGuru_LastCompleteQuest = {};
QuestGuru_LastXPRep = {};

QuestGuru_HistoryList = {};
QuestGuru_HistoryListHeaders = {};
QuestGuru_currHistoryList = 2;

QGC_Cache = {};
QGC_Active = {};

StaticPopupDialogs["QUESTGURU_DELETEHISTORYTITLE"] = {
  text = QG_HISTORY_DELETE,
  button1 = YES,
  button2 = NO,
  OnAccept = function()
	local qhTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame));
	local i, qH;
   	for i, qH in ipairs(QGH_History) do
   		if (qH.Link == qhTitle.Link) then
   			tremove(QGH_History, i)
			local qi, qj, qNum = string.find(qH.Link, (":(%d+):"));
			QuestGuru_Quests[QuestGuru_RealmName][qNum]["~"..QuestGuru_Player] = nil;
			break;
		end
	end
	QuestGuru_UpdateHistory();
  end,
  timeout = 0,
  whileDead = 1,
  hideOnEscape = 1
};


function QuestGuru_History_OnLoad(self)
	local tabInfo = {};
	tabInfo.click = QuestGuru_HistoryTabClick;
	tabInfo.expand = QuestGuru_HistoryTabExpand;
	tabInfo.text = QG_TAB_HISTORY;
	tabInfo.frame = QuestGuru_TabPage2;
	tabInfo.name = "History";
	QuestGuru_AddTab(tabInfo, 2);

	self:RegisterEvent("VARIABLES_LOADED");
	self:RegisterEvent("QUEST_COMPLETE");
	self:RegisterEvent("PLAYER_LOGIN");
	self:RegisterEvent("QUEST_QUERY_COMPLETE");
	self:RegisterEvent("QUEST_LOG_UPDATE");
	
	tinsert(UISpecialFrames, "QuestGuru_HistoryListFrame");
end

function QuestGuru_History_OnEvent(self, event, arg1, arg2, arg3, arg4)
	if (event == "VARIABLES_LOADED") then
		if (QuestGuru_History == nil) then QuestGuru_History = {}; end
		if (QGH_History == nil) then QGH_History = {}; end

		QuestGuru_CheckHistoryVersion();
		QuestGuru_UpdateHistory();

		wipe(QGC_Cache);
		for i, qh in ipairs(QGC_Both) do tinsert(QGC_Cache, qh); end
		for i, qh in ipairs(getglobal("QGC_"..QuestGuru_PlayerFaction)) do tinsert(QGC_Cache, qh); end
		table.sort(QGC_Cache, function(a, b) return (a.Header < b.Header or ((a.Header == b.Header) and (a.Level < b.Level)) or ((a.Header == b.Header) and (a.Level == b.Level) and (a.Title < b.Title))); end);
		wipe(QGC_Both);
		wipe(QGC_Horde);
		wipe(QGC_Alliance);
	elseif (event == "QUEST_COMPLETE") then
		-- Save Current Quest info
		local qNum = GetQuestLogIndexByName(GetTitleText());
		if (qNum) then QuestGuru_LastCompleteQuest.Link = GetQuestLink(qNum); end
		QuestGuru_SaveLastQuest();
	elseif (event == "PLAYER_LOGIN") then
		QueryQuestsCompleted();
	elseif (event == "QUEST_QUERY_COMPLETE") then
		QuestGuru_HistoryList = GetQuestsCompleted();
		QuestGuru_HistoryList_Update();
	elseif (event=="QUEST_LOG_UPDATE") then
		wipe(QGC_Active);
		local numEntries, numQuests = GetNumQuestLogEntries();
		for i=1, numEntries do
			local qLink = GetQuestLink(i);
			if (qLink) then
				local qi, qj, questNum = string.find(qLink, (":(%d+):"));
				if (questNum) then QGC_Active[questNum]="true"; end
			end
		end
	end
end

function QuestGuru_HistoryTabClick()
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame)
	local n = QuestGuru_currHistory - scrollOffset;
	if ((n > 0) and (n <= QUESTGURU_QUESTS_DISPLAYED)) then
		getglobal("QuestGuru_QuestHistoryTitle"..n):Click();
	end
end

function QuestGuru_HistoryTabExpand()
	local i, qH;
	local collapsed=true;

	for i, qH in ipairs(QGH_History) do
		if (QuestGuru_HistoryHeaders[qH.Header]) then collapsed=false; end
	end
	if (collapsed) then
		for i, qH in ipairs(QGH_History) do
			QuestGuru_HistoryHeaders[qH.Header] = true;
		end
		QuestLog_SetHistorySelection(2);
	else
		for i, qH in ipairs(QGH_History) do
			QuestGuru_HistoryHeaders[qH.Header] = false;
		end
		QuestLog_SetHistorySelection(0);
	end
	FauxScrollFrame_SetOffset(QuestGuru_QuestHistoryListScrollFrame, 0);
	QuestGuru_UpdateHistory();
end

function QuestGuru_QuestHistoryTitleMenu_OnLoad()
	local info = UIDropDownMenu_CreateInfo();
	info.func = QuestGuru_QuestHistoryTitleMenu_OnClick;
	info.checked = nil;
	info.icon = nil;

	info.text = QG_DELETE_QUEST;
	info.value = "delete";
	UIDropDownMenu_AddButton(info, 1);

	info.text = "-----------------";
	info.value = "-";
	info.isTitle = 1;
	UIDropDownMenu_AddButton(info, 1);

	info = UIDropDownMenu_CreateInfo();
	info.func = QuestGuru_QuestHistoryTitleMenu_OnClick;
	info.checked = nil;
	info.icon = nil;
	info.text = CANCEL;
	info.value = "cancel";
	UIDropDownMenu_AddButton(info, 1);

end

function QuestGuru_QuestHistoryTitleMenu_OnClick(self, button, down)
	local qhTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame));
	if (self.value == "delete") then
		StaticPopup_Show("QUESTGURU_DELETEHISTORYTITLE", qhTitle:GetText());
	end
end

function QuestGuru_QuestHistoryTitleButton_OnLoad(self)
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp");
	self:RegisterEvent("UNIT_QUEST_LOG_CHANGED");
	self:RegisterEvent("PARTY_MEMBER_ENABLE");
	self:RegisterEvent("PARTY_MEMBER_DISABLE");
end

function QuestGuru_QuestHistoryTitleButton_OnEvent(self, event, ...)
	if ( GameTooltip:IsOwned(self) ) then
		GameTooltip:Hide();
		QuestGuru_UpdateHistoryPartyInfoTooltip();
	end
end

function QuestGuru_QuestHistoryTitleButton_OnClick(self, button, down)
	local questName = self:GetText();
	local questIndex = self:GetID() + FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	
	QuestLog_SetHistorySelection(questIndex)
	if (button == "LeftButton") then
		if ( IsShiftKeyDown() ) then
			-- If header then return
			if ( self.isHeader ) then
				return;
			end
			-- Otherwise try to put it into chat
			local activeWindow = ChatEdit_GetActiveWindow();
			if ( activeWindow ) then
				if (self.Link) then
					activeWindow:Insert(self.Link);
				else
					activeWindow:Insert(strtrim("["..self.Level.."] "..self.Title));
				end
			end
		end
	elseif (button == "RightButton") then
		ToggleDropDownMenu(1, nil, QuestGuru_QuestHistoryTitleMenu, self:GetName(), 0, 0)
	end	
	QuestGuru_UpdateHistory();
end

function QuestGuru_QuestHistoryTitleButton_OnEnter(self, motion)
	-- Set highlight
	getglobal(self:GetName().."Tag"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
	getglobal(self:GetName().."Level"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);

	-- Set group info tooltip
	QuestGuru_UpdateHistoryPartyInfoTooltip(self);
end

function QuestGuru_UpdateHistoryPartyInfoTooltip(frame)
	if (frame.isHeader) then return; end
	if (not QuestGuru_Settings.ShowAltStatus) then return; end

	local index = frame:GetID() + FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	GameTooltip_SetDefaultAnchor(GameTooltip, frame);
	
	local lastHeader = "";
	local altOnQuest;
	for i, questHistory in ipairs(QGH_History) do
		if (questHistory.Header ~= lastHeader) then
			lastHeader = questHistory.Header;
			index = index - 1;
		end
		if (not QuestGuru_HistoryHeaders[questHistory.Header]) then
			index = index + 1;
		end
		if (i == index) then
			local questTitleText = questHistory.Title;
			GameTooltip:SetText(questTitleText);

			local i, v;
			local qID = frame.qID;
	
			if (QuestGuru_Quests[QuestGuru_RealmName][qID] ~= nil) then
				for i, v in pairs(QuestGuru_Quests[QuestGuru_RealmName][qID]) do
					if (string.find(i, "~") and (i ~= "~"..QuestGuru_Player)) then
						if (not altOnQuest) then
							GameTooltip:AddLine(QG_ALT_STATUS_HEAD);
							altOnQuest = true;
						end
						if (v == "Complete") then
							GameTooltip:AddDoubleLine(i, COMPLETE, 1, 1, 1, 0, 1, 0);
						elseif (v == "Abandoned") then
							GameTooltip:AddDoubleLine(i, QG_ABANDONED, 1, 1, 1, 1, 0, 0);
						else
							GameTooltip:AddDoubleLine(i, QG_ACTIVE, 1, 1, 1, 0, 1, 1);
							local currStatus = { strsplit(";", v) };

							local numObjectives = questHistory.Objectives;
			
							if (numObjectives ~= nil) then
								for j=1, numObjectives, 1 do
									local text = questHistory.Objective[j].Description;
									local type = questHistory.Objective[j].Type;
				
									if (type == "item") then
										local numNeeded = questHistory.Objective[j].numNeeded;
										GameTooltip:AddDoubleLine("  - "..text, currStatus[j+1].."/"..numNeeded, 1, 1, 1, 1, 1, 1);
									elseif ((type == "monster") or (type == "object")) then
										local x, y, name, numItems, numNeeded = string.find(text, QG_ITEM_REQ_STR);
										GameTooltip:AddDoubleLine("  - "..name, currStatus[j+1].."/"..numNeeded, 1, 1, 1, 1, 1, 1);
									else
										if (currStatus[j+1] == 1) then
											GameTooltip:AddDoubleLine("  - "..text, COMPLETE, 1, 1, 1, 0, 1, 0);
										else
											GameTooltip:AddDoubleLine("  - "..text, QG_INCOMPLETE, 1, 1, 1, 1, 0, 0);
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end
	if (altOnQuest) then
		GameTooltip:Show();
	else
		GameTooltip:Hide();
	end
end

function QuestGuru_QuestHistoryStart_OnClick(self, button, down)
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then
		LoadAddOn(dbFile);
		QuestGuru_CommAddTimer(2, 1, QuestLog_UpdateQuestHistoryDetails);
	else
		questHistory = getglobal(dbFile)[qNum];
		if (questHistory.Daily == 1) then
			QuestGuru_WorldmapIconTexture:SetTexCoord(0.375, 0.5, 0.5, 1);
		else
			QuestGuru_WorldmapIconTexture:SetTexCoord(0.125, 0.25, 0.5, 1);
		end
		QuestGuru_ShowMap(questHistory.StartNPCZone, questHistory.StartPosX, questHistory.StartPosY, questHistory.StartNPCName, questHistory.Title);
	end
end

function QuestGuru_QuestHistoryStart_OnEnter(self, motion)
	local tempWidth, maxWidth;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (IsAddOnLoaded(dbFile)) then
		local questHistory = getglobal(dbFile)[qNum];

		local NPCColor, AreaColor;
		if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
			NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
		else
			NPCColor = { r=0, g=0, b=0 };
		end
		if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
			AreaColor = QuestGuru_Settings.Colorize.AreaNames.Color;
		else
			AreaColor = { r=0, g=0, b=0 };
		end

		QuestGuru_QuestStartInfoFrame:ClearAllPoints();
		QuestGuru_QuestStartInfoFrame:SetPoint("BOTTOM", QuestGuru_QuestHistoryStart, "TOP");
		QuestGuru_QuestStartInfoTitle:SetText(QG_QSTART_HEAD);
		maxWidth = QuestGuru_QuestStartInfoTitle:GetWidth();

		QuestGuru_QuestStartInfoNPC:SetText(questHistory.StartNPCName);
		QuestGuru_QuestStartInfoNPC:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);

		QuestGuru_QuestStartInfoPOS:SetText("("..questHistory.StartPosX..","..questHistory.StartPosY..")");
		QuestGuru_QuestStartInfoPOS:SetTextColor(AreaColor.r, AreaColor.g, AreaColor.b);
		tempWidth = QuestGuru_QuestStartInfoNPC:GetWidth() + QuestGuru_QuestStartInfoPOS:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoArea:SetText(questHistory.StartNPCZone);
		QuestGuru_QuestStartInfoArea:SetTextColor(AreaColor.r, AreaColor.g, AreaColor.b);
		tempWidth = QuestGuru_QuestStartInfoArea:GetWidth();
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoTimeLabel:SetText(QG_QSTART_TIME);
		QuestGuru_QuestStartInfoTime:SetText(questHistory.StartTime);
		tempWidth = QuestGuru_QuestStartInfoTimeLabel:GetWidth() + QuestGuru_QuestStartInfoTime:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoLevelLabel:SetText(QG_QSTART_LEVEL);
		QuestGuru_QuestStartInfoLevel:SetText(questHistory.StartLevel);
		tempWidth = QuestGuru_QuestStartInfoLevelLabel:GetWidth() + QuestGuru_QuestStartInfoLevel:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoFrame:SetWidth(maxWidth + 18);
		QuestGuru_QuestStartInfoFrame:Show();
	end
end

function QuestGuru_QuestHistoryFinish_OnClick(self, button, down)
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then
		LoadAddOn(dbFile);
		QuestGuru_CommAddTimer(1, 1, QuestLog_UpdateQuestHistoryDetails);
	else
		questHistory = getglobal(dbFile)[qNum];
		if (questHistory.Daily == 1) then
			QuestGuru_WorldmapIconTexture:SetTexCoord(0.5, 0.625, 0.5, 1);
		else
			QuestGuru_WorldmapIconTexture:SetTexCoord(0.25, 0.375, 0.5, 1);
		end
		QuestGuru_ShowMap(questHistory.FinishNPCZone, questHistory.FinishPosX, questHistory.FinishPosY, questHistory.FinishNPCName, questHistory.Title);
	end
end

function QuestGuru_QuestHistoryFinish_OnEnter(self, motion)
	local tempWidth, maxWidth;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (IsAddOnLoaded(dbFile)) then
		local questHistory = getglobal(dbFile)[qNum];
		local NPCColor, AreaColor;
		if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
			NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
		else
			NPCColor = { r=0, g=0, b=0 };
		end
		if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
			AreaColor = QuestGuru_Settings.Colorize.AreaNames.Color;
		else
			AreaColor = { r=0, g=0, b=0 };
		end

		QuestGuru_QuestStartInfoFrame:ClearAllPoints();
		QuestGuru_QuestStartInfoFrame:SetPoint("BOTTOM", QuestGuru_QuestHistoryFinish, "TOP");
		QuestGuru_QuestStartInfoTitle:SetText(QG_QFINISH_HEAD);
		maxWidth = QuestGuru_QuestStartInfoTitle:GetWidth();

		QuestGuru_QuestStartInfoNPC:SetText(questHistory.FinishNPCName);
		QuestGuru_QuestStartInfoNPC:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);

		QuestGuru_QuestStartInfoPOS:SetText("("..questHistory.FinishPosX..","..questHistory.FinishPosY..")");
		QuestGuru_QuestStartInfoPOS:SetTextColor(AreaColor.r, AreaColor.g, AreaColor.b);
		tempWidth = QuestGuru_QuestStartInfoNPC:GetWidth() + QuestGuru_QuestStartInfoPOS:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoArea:SetText(questHistory.FinishNPCZone);
		QuestGuru_QuestStartInfoArea:SetTextColor(AreaColor.r, AreaColor.g, AreaColor.b);
		tempWidth = QuestGuru_QuestStartInfoArea:GetWidth();
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoTimeLabel:SetText(QG_QFINISH_TIME);
		QuestGuru_QuestStartInfoTime:SetText(questHistory.FinishTime);
		tempWidth = QuestGuru_QuestStartInfoTimeLabel:GetWidth() + QuestGuru_QuestStartInfoTime:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoLevelLabel:SetText(QG_QFINISH_LEVEL);
		QuestGuru_QuestStartInfoLevel:SetText(questHistory.FinishLevel);
		tempWidth = QuestGuru_QuestStartInfoLevelLabel:GetWidth() + QuestGuru_QuestStartInfoLevel:GetWidth() + 8;
		if (tempWidth > maxWidth) then maxWidth = tempWidth; end

		QuestGuru_QuestStartInfoFrame:SetWidth(maxWidth + 18);
		QuestGuru_QuestStartInfoFrame:Show();
	end
end


local old_QuestRewardCompleteButton_OnClick = QuestRewardCompleteButton_OnClick;
function QuestRewardCompleteButton_OnClick()
	local inserted = false;
	local i;

	local totalFree, freeSlots, bagFamily = 0;
	for i = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
		freeSlots, bagFamily = GetContainerNumFreeSlots(i);
		if ( bagFamily == 0 ) then
			totalFree = totalFree + freeSlots;
		end
	end

	if (GetNumQuestRewards() > totalFree) then
		old_QuestRewardCompleteButton_OnClick();
		return;
	end
	if (GetNumQuestChoices() > 0) then
		if ((QuestFrameRewardPanel.itemChoice == 0) or (totalFree == 0)) then
			old_QuestRewardCompleteButton_OnClick();
			return;
		else
			if (QuestGuru_LastCompleteQuest.Choice) then
				for i, choice in ipairs(QuestGuru_LastCompleteQuest.Choice) do
					if (i == QuestFrameRewardPanel.itemChoice) then
						choice.Selected = true;
					end
				end
			end
		end
	end

	if (QuestGuru_LastCompleteQuest.Link ==  nil) then
		old_QuestRewardCompleteButton_OnClick();
		return;
	end

	local qLink = QuestGuru_LastCompleteQuest.Link;
	if (qLink) then
		local qLinki, qLinkj, qLinkNum = string.find(qLink, (":(%d+):"));
		QuestGuru_HistorySaveQuest(QuestGuru_LastCompleteQuest, true);
	end

	QuestGuru_LastCompleteQuest = {};
	QuestGuru_UpdateHistory();
	if (qLinkNum) then
		QuestGuru_CommSendPGMessage("010A", qLinkNum);
		QuestGuru_Quests[QuestGuru_RealmName][qLinkNum]["~"..QuestGuru_Player] = "Complete";
	end
	old_QuestRewardCompleteButton_OnClick();
	QuestLog_SetSelection(2);
end
QuestFrameCompleteQuestButton:SetScript("OnClick", QuestRewardCompleteButton_OnClick);

function QuestGuru_SaveLastQuest()
	if (QuestGuru_LastCompleteQuest.Link == nil) then return; end
	local lastHeader;
	local numEntries, numQuests = GetNumQuestLogEntries();
	local i, j;
	local lqi, lqj, lqNum = string.find(QuestGuru_LastCompleteQuest.Link, (":(%d+):"));
	if (not lqNum) then return; end
	
	local prevQuestLogEntry = GetQuestLogSelection();
	for i=1, numEntries do
		local qLink = GetQuestLink(i);
		local qi, qj, qNum;
		if (qLink) then
			qi, qj, qNum = string.find(qLink, (":(%d+):"));
		end
		local questTitle, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily = GetQuestLogTitle(i);
		if (isHeader) then
			QuestGuru_LastCompleteQuest.Header = questTitle;
		elseif (qNum == lqNum) then
			SelectQuestLogEntry(i);
			QuestGuru_LastCompleteQuest.Title = questTitle;
			QuestGuru_LastCompleteQuest.Level = level;
			QuestGuru_LastCompleteQuest.Tag = questTag;
			QuestGuru_LastCompleteQuest.SuggestedGroup = suggestedGroup;
			QuestGuru_LastCompleteQuest.Daily = isDaily;
			if (QuestGuru_LastCompleteQuest.Daily == 1) then
				QuestGuru_LastCompleteQuest.Count = 1;
			end
			QuestGuru_LastCompleteQuest.LastCompleted = time();
			QuestGuru_LastCompleteQuest.FinishTime = date(QG_DATETIME);
			QuestGuru_LastCompleteQuest.FinishLevel = UnitLevel("player");
			SetMapToCurrentZone();
			local player_x, player_y = GetPlayerMapPosition("player");
			QuestGuru_LastCompleteQuest.FinishPosX = floor(player_x * 10000) / 100;
			QuestGuru_LastCompleteQuest.FinishPosY = floor(player_y * 10000) / 100;

			if (not UnitName("npc") or UnitIsPlayer("npc")) then
				QuestGuru_LastCompleteQuest.FinishNPCName = QG_UNKNOWN;
				QuestGuru_LastCompleteQuest.FinishNPCZone = QG_UNKNOWN;
			else
				QuestGuru_LastCompleteQuest.FinishNPCName = UnitName("npc");
				local mmzText = GetMinimapZoneText();
				local zText = GetRealZoneText();
				if (mmzText == zText) then
					QuestGuru_LastCompleteQuest.FinishNPCZone = zText;
				else
					QuestGuru_LastCompleteQuest.FinishNPCZone = mmzText .. ", " .. zText;
				end
			end

			if (QuestGuru_QuestStart[questTitle] == nil) then
				QuestGuru_QuestStart[questTitle] = {};
				QuestGuru_QuestStart[questTitle].StartTime = date(QG_DATETIME);
				QuestGuru_QuestStart[questTitle].NPCName = QG_UNKNOWN;
				QuestGuru_QuestStart[questTitle].NPCZone = QG_UNKNOWN;
				QuestGuru_QuestStart[questTitle].PosX = 0;
				QuestGuru_QuestStart[questTitle].PosY = 0;
				QuestGuru_QuestStart[questTitle].Level = 0;
			end
			QuestGuru_LastCompleteQuest.StartTime = QuestGuru_QuestStart[questTitle].StartTime;
			QuestGuru_LastCompleteQuest.StartNPCName = QuestGuru_QuestStart[questTitle].NPCName;
			QuestGuru_LastCompleteQuest.StartNPCZone = QuestGuru_QuestStart[questTitle].NPCZone;
			QuestGuru_LastCompleteQuest.StartPosX = QuestGuru_QuestStart[questTitle].PosX;
			QuestGuru_LastCompleteQuest.StartPosY = QuestGuru_QuestStart[questTitle].PosY;
			QuestGuru_LastCompleteQuest.StartLevel = QuestGuru_QuestStart[questTitle].Level;

			local questDescription, questObjectives = GetQuestLogQuestText();
			QuestGuru_LastCompleteQuest.Description = gsub(questDescription,QuestGuru_Player,"<name>");
			QuestGuru_LastCompleteQuest.ObjectiveText = gsub(questObjectives,QuestGuru_Player,"<name>");

			local numObjectives = GetNumQuestLeaderBoards();
			QuestGuru_LastCompleteQuest.Objectives = numObjectives;
			QuestGuru_LastCompleteQuest.Objective = {};
			for j=1, numObjectives do
				local desc, type, done = GetQuestLogLeaderBoard(j, i);
				QuestGuru_LastCompleteQuest.Objective[j] = {};
				QuestGuru_LastCompleteQuest.Objective[j].Type = type;
				if (type == "item") then
					local itemLink = QuestGuru_GetQuestItemLink(j, i);
					local x, y, name, numItems, numNeeded = string.find(desc, QG_ITEM_REQ_STR);
					if (itemLink == nil) then
						itemLink = name;
					end
					QuestGuru_LastCompleteQuest.Objective[j].Description = itemLink;
					QuestGuru_LastCompleteQuest.Objective[j].numNeeded = numNeeded;
				else
					QuestGuru_LastCompleteQuest.Objective[j].Description = desc;
				end

			end

			QuestGuru_LastCompleteQuest.RequiredMoney = GetQuestLogRequiredMoney();

			local numRewards = GetNumQuestLogRewards();
			QuestGuru_LastCompleteQuest.Rewards = numRewards;
			QuestGuru_LastCompleteQuest.Reward = {};
			for j=1, numRewards do
				name, texture, numItems, quality, isUsable = GetQuestLogRewardInfo(j);
				QuestGuru_LastCompleteQuest.Reward[j] = {};
				QuestGuru_LastCompleteQuest.Reward[j].Link = GetQuestLogItemLink("reward", j);
				QuestGuru_LastCompleteQuest.Reward[j].Count = numItems;
			end

			local numChoices = GetNumQuestLogChoices();
			QuestGuru_LastCompleteQuest.Choices = numChoices;
			QuestGuru_LastCompleteQuest.Choice = {};
			for j=1, numChoices do
				name, texture, numItems, quality, isUsable = GetQuestLogChoiceInfo(j);
				QuestGuru_LastCompleteQuest.Choice[j] = {};
				QuestGuru_LastCompleteQuest.Choice[j].Link = GetQuestLogItemLink("choice", j);
				QuestGuru_LastCompleteQuest.Choice[j].Count = numItems;
			end

			if (GetRewardSpell()) then
			    QuestGuru_LastCompleteQuest.SpellRewards = 1;
			    QuestGuru_LastCompleteQuest.SpellReward = {};
				texture, name, isTradeskillSpell, isSpellLearned = GetQuestLogRewardSpell();
				QuestGuru_LastCompleteQuest.SpellReward.Texture = texture;
				QuestGuru_LastCompleteQuest.SpellReward.Name = name;
			else
			    QuestGuru_LastCompleteQuest.SpellRewards = 0;
			end
			
			QuestGuru_LastCompleteQuest.RewardMoney = GetRewardMoney();
			QuestGuru_LastCompleteQuest.Talents = GetRewardTalents();
			QuestGuru_LastCompleteQuest.RewardTitle = GetQuestLogRewardTitle();

			SelectQuestLogEntry(prevQuestLogEntry);
			return;
		end
	end
	QuestGuru_LastCompleteQuest = {};
end

function QuestGuru_HistorySaveQuest(saveQuest, saveXPRep)
	if (saveQuest.Link == nil) then return; end
	local qLinki, qLinkj, qLinkNum = string.find(saveQuest.Link, (":(%d+):"));
	local i, questHistory;
	local inserted = false;
	local tmpQuest = {};
	
	tmpQuest.Title = saveQuest.Title;
	tmpQuest.Tag = saveQuest.Tag;
	tmpQuest.SuggestedGroup = saveQuest.SuggestedGroup;
	tmpQuest.Level = saveQuest.Level;
	tmpQuest.Link = saveQuest.Link;
	tmpQuest.Header = saveQuest.Header;
	tmpQuest.Daily = saveQuest.Daily;
	tmpQuest.Count = saveQuest.Count;
	
	for i, questHistory in ipairs(QGH_History) do
		if (tmpQuest.Link == questHistory.Link) then
			if (questHistory.Count == nil) then questHistory.Count = 1; end
			questHistory.Count = questHistory.Count + 1;
			inserted = true;
		end
	end
	if (not inserted) then tinsert(QGH_History, tmpQuest); end
	table.sort(QGH_History, function(a, b) return (a.Header < b.Header or ((a.Header == b.Header) and (a.Level < b.Level)) or ((a.Header == b.Header) and (a.Level == b.Level) and (a.Title < b.Title))); end);

	local dbFile;
	if (saveQuest.Level < 10) then
		dbFile = "QuestGuru_History1";
	elseif (saveQuest.Level < 20) then
		dbFile = "QuestGuru_History2";
	elseif (saveQuest.Level < 30) then
		dbFile = "QuestGuru_History3";
	elseif (saveQuest.Level < 40) then
		dbFile = "QuestGuru_History4";
	elseif (saveQuest.Level < 50) then
		dbFile = "QuestGuru_History5";
	elseif (saveQuest.Level < 60) then
		dbFile = "QuestGuru_History6";
	elseif (saveQuest.Level < 70) then
		dbFile = "QuestGuru_History7";
	elseif (saveQuest.Level < 80) then
		dbFile = "QuestGuru_History8";
	elseif (saveQuest.Level >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then LoadAddOn(dbFile); end
	local dbFileDB = getglobal(dbFile);
	if (dbFileDB == nil) then dbFileDB = {}; end
	if (dbFileDB[qLinkNum] == nil) then
		dbFileDB[qLinkNum] = saveQuest;
	else
		if (dbFileDB[qLinkNum].Count == nil) then dbFileDB[qLinkNum].Count = 1; end
		if (saveQuest.Daily) then dbFileDB[qLinkNum].LastCompleted = saveQuest.LastCompleted; end
		dbFileDB[qLinkNum].Count = dbFileDB[qLinkNum].Count + 1;
	end
	setglobal(dbFile, dbFileDB);

	if (saveXPRep) then
		QuestGuru_LastXPRep = {};
		QuestGuru_CommAddTimer(3, 1, QuestGuru_SaveLastXPRep, qLinkNum, saveQuest.Level);
	end
end

function QuestGuru_SaveLastXPRep(qLinkNum, Level)
	local i, j, qH, XPRep;

	local dbFile;
	if (Level < 10) then
		dbFile = "QuestGuru_History1";
	elseif (Level < 20) then
		dbFile = "QuestGuru_History2";
	elseif (Level < 30) then
		dbFile = "QuestGuru_History3";
	elseif (Level < 40) then
		dbFile = "QuestGuru_History4";
	elseif (Level < 50) then
		dbFile = "QuestGuru_History5";
	elseif (Level < 60) then
		dbFile = "QuestGuru_History6";
	elseif (Level < 70) then
		dbFile = "QuestGuru_History7";
	elseif (Level < 80) then
		dbFile = "QuestGuru_History8";
	elseif (Level >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then LoadAddOn(dbFile); end
	local dbFileDB = getglobal(dbFile);
	if (dbFileDB == nil) then return; end
	if (dbFileDB[qLinkNum] == nil) then return; end

	for j, XPRep in pairs(QuestGuru_LastXPRep) do
		if (j == "XP") then -- experience gain
			dbFileDB[qLinkNum].XP = XPRep;
		else -- Faction
			if (dbFileDB[qLinkNum].FactionGain == nil) then
				dbFileDB[qLinkNum].FactionGain = {};
			end
			dbFileDB[qLinkNum].FactionGain[j] = XPRep;
		end
	end
	setglobal(dbFile, dbFileDB);
	QuestGuru_LastXPRep = {};
end

function QuestGuru_UpdateHistory()
	local count=0;
	local headCount = 0;
	local titleCount = 0;
	local currHistory = 1;
	local lastHeader = 0;
	local currHeadCount = 0;
	local currHeader = "";
	local questHistory;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	
	local questIndex, questHistoryTitle, questTitleTag, questLevel, questNormalText, questHighlight;
	local questLogTitleText, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily, color;
	local numPartyMembers, partyMembersOnQuest, tempWidth, textWidth;
	local questTagText, strLvl, textLeft;
	
	QuestGuru_QuestHistoryHighlightFrame:Hide();

	for i, questHistory in ipairs(QGH_History) do
		if ((titleCount+headCount >= scrollOffset) or (questHistory.Header ~= currHeader and titleCount+headCount+1==scrollOffset)) then
			if (currHistory <= QUESTGURU_QUESTS_DISPLAYED) then

				if ((titleCount+headCount+1) == scrollOffset and questHistory.Header ~= currHeader) then
					currHeader = questHistory.Header;
					headCount = headCount + 1;
				else
					if (questHistory.Header ~= currHeader) then
						if (lastHeader > 0) then
							lastHeadTitle = getglobal("QuestGuru_QuestHistoryTitle"..lastHeader);
							if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
						end
						currHeadCount = 0;
						lastHeader = currHistory;
						questHistoryTitle = getglobal("QuestGuru_QuestHistoryTitle"..currHistory);
						questTitleTag = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Tag");
						questLevel = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Level");
						questNormalText = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."NormalText");
						questHighlight = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Highlight");
						questHistoryTitle:SetText(questHistory.Header);
						if (QuestGuru_HistoryHeaders[questHistory.Header] ~= false) then
							questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-Up");
							QuestGuru_HistoryHeaders[questHistory.Header] = true;
						else
							questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up");
						end
						questHighlight:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight");
						questHistoryTitle.isHeader = true;
						questHistoryTitle.qID = "";
						currHeader = questHistory.Header;
						color = QuestDifficultyColors["header"];
						questTitleTag:SetText("");
						questTitleTag:SetTextColor(color.r, color.g, color.b);
						questLevel:SetText("");
						questHistoryTitle:SetNormalFontObject(color.font);
						questHistoryTitle.r = color.r;
						questHistoryTitle.g = color.g;
						questHistoryTitle.b = color.b;
						questHistoryTitle:Show();
						textLeft = 20;
						questNormalText:SetPoint("LEFT", textLeft, 0);
						headCount = headCount + 1;
						currHistory = currHistory + 1;
					end
				end

				if (
					(currHistory <= QUESTGURU_QUESTS_DISPLAYED) and
					(QuestGuru_HistoryHeaders[questHistory.Header] ~= false) and
					(strfind(strlower(questHistory.Title),strlower(QuestGuru_QuestHistorySearch:GetText())) or strfind(strlower(questHistory.Header),strlower(QuestGuru_QuestHistorySearch:GetText())))
					) then
					questHistoryTitle = getglobal("QuestGuru_QuestHistoryTitle"..currHistory);
					questTitleTag = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Tag");
					questLevel = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Level");
					questNormalText = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."NormalText");
					questHighlight = getglobal("QuestGuru_QuestHistoryTitle"..currHistory.."Highlight");
	
					strLvl = questHistory.Level
					if (questHistory.Daily) then
					    strLvl = strLvl.."Y";
					end
					if (questHistory.Tag ~= nil) then
						if ((questHistory.Tag == "Group") and (questHistory.SuggestedGroup > 0)) then
							strLvl = strLvl.."G"..questHistory.SuggestedGroup;
						elseif (questHistory.Tag == "Dungeon") then
							strLvl = strLvl.."D";
						else
							strLvl = strLvl.."+"
						end
					end
					questLevel:SetText(strLvl);
					local s = questHistory.Title;
					if (questHistory.Count ~= nil and questHistory.Daily) then
						s = s.." ("..questHistory.Count..")";
					end
					questHistoryTitle:SetText(s);
					questHistoryTitle.Title = questHistory.Title;

					if (QuestGuru_Settings.ShowLevels == nil) then
					    QuestGuru_Settings.ShowLevels = {};
					end
					if (QuestGuru_Settings.ShowLevels.History) then
					    questLevel:Show();
					    textLeft = 40;
					else
					    questLevel:Hide();
					    textLeft = 16;
					end
					questNormalText:SetPoint("LEFT", textLeft, 0);

					QuestGuru_QuestLogDummyText:SetText(s);
	
					questHistoryTitle:SetNormalTexture("");
					questHighlight:SetTexture("");
    	
					-- Save if its a header or not
					questHistoryTitle.isHeader = false;
					
					questHistoryTitle.Level = questHistory.Level;
					if (questHistory.Link) then
						questHistoryTitle.Link = questHistory.Link;
						local qIDi, qIDj, qNum = string.find(questHistory.Link, (":(%d+):"));
						if (QuestGuru_Quests[QuestGuru_RealmName][qNum] == nil) then
							QuestGuru_Quests[QuestGuru_RealmName][qNum] = {};
							QuestGuru_Quests[QuestGuru_RealmName][qNum].level = questHistory.Level;
							QuestGuru_Quests[QuestGuru_RealmName][qNum]["_link"] = questHistory.Link;
						end
						QuestGuru_Quests[QuestGuru_RealmName][qNum]["~"..QuestGuru_Player] = "Complete";
					end
    	
					questTag = questHistory.Tag;
					if ( questTag ) then
					    if ((questTag == "Group") and (questHistory.SuggestedGroup == 0)) then
					        questTag = "Elite";
						end
						questTagText = "("..questTag
						if ((questHistory.SuggestedGroup ~= nil) and (questHistory.SuggestedGroup > 0)) then
							questTagText = questTagText..":"..questHistory.SuggestedGroup;
						end
						questTagText = questTagText..")";
						questTitleTag:SetText(questTagText);
						-- Shrink text to accomdate quest tags without wrapping
						tempWidth = 300 - textLeft - 8 - questTitleTag:GetWidth();
					
						if ( QuestGuru_QuestLogDummyText:GetWidth() > tempWidth ) then
							textWidth = tempWidth;
						else
							textWidth = QuestGuru_QuestLogDummyText:GetWidth();
						end
					
						questNormalText:SetWidth(tempWidth);
					else
						questTitleTag:SetText("");
						questNormalText:SetWidth(300 - textLeft);
					end
    	
					-- Color the quest title and highlight according to the difficulty level
					local playerLevel = UnitLevel("player");
					color = GetQuestDifficultyColor(questHistory.Level);
					questTitleTag:SetTextColor(color.r, color.g, color.b);
					questHistoryTitle:SetNormalFontObject(color.font);
					questLevel:SetTextColor(color.r, color.g, color.b);
					questHistoryTitle.r = color.r;
					questHistoryTitle.g = color.g;
					questHistoryTitle.b = color.b;
					questHistoryTitle:Show();
        	
					-- Place the highlight and lock the highlight state
					if ( QuestGuru_currHistory == currHistory + scrollOffset ) then
						QuestGuru_QuestHistoryHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryTitle"..currHistory, "TOPLEFT", 0, 0);
						QuestGuru_QuestHistorySkillHighlight:SetVertexColor(questHistoryTitle.r, questHistoryTitle.g, questHistoryTitle.b);
						QuestGuru_QuestHistoryHighlightFrame:Show();
						questTitleTag:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
						questLevel:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
						questHistoryTitle:LockHighlight();
					else
						questHistoryTitle:UnlockHighlight();
					end

					currHistory = currHistory + 1;
				end
			else
				if (questHistory.Header ~= currHeader) then
					if (lastHeader > 0) then
						lastHeadTitle = getglobal("QuestGuru_QuestHistoryTitle"..lastHeader);
						if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
					end
					currHeadCount = 0;
					lastHeader = 0;
					currHeader = questHistory.Header;
					headCount = headCount + 1;
				end
			end
		else
			if (questHistory.Header ~= currHeader) then
				if (lastHeader > 0) then
					lastHeadTitle = getglobal("QuestGuru_QuestHistoryTitle"..lastHeader);
					if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
				end
				currHeadCount = 0;
				lastHeader = 0;
				currHeader = questHistory.Header;
				headCount = headCount + 1;
			end
		end
		if (QuestGuru_HistoryHeaders[questHistory.Header] ~= false) then
			titleCount = titleCount + 1;
		end
		currHeadCount = currHeadCount + 1;
		count = count + 1;
	end
	if (lastHeader > 0) then
		lastHeadTitle = getglobal("QuestGuru_QuestHistoryTitle"..lastHeader);
		if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
	end

	-- ScrollFrame update
	FauxScrollFrame_Update(QuestGuru_QuestHistoryListScrollFrame, titleCount + headCount, QUESTGURU_QUESTS_DISPLAYED, QUESTLOG_QUEST_HEIGHT, nil, nil, nil, QuestGuru_QuestHistoryHighlightFrame, 293, 316 )
	local currTab = QuestGuru_GetCurrTabName();
	if ( count == 0 ) then
		if (currTab == "History") then
			QuestGuru_QuestLogNoQuestsText:SetText(QG_HISTORY_NONE);
			QuestGuru_EmptyQuestLogFrame:Show();
		end
		QuestGuru_QuestHistoryDetailScrollFrame:Hide();
	else
		if (currTab == "History") then
			QuestGuru_EmptyQuestLogFrame:Hide();
		end
		QuestGuru_QuestHistoryDetailScrollFrame:Show();
	end
	QuestGuru_UpdateTabText("History", QG_TAB_HISTORY.." ("..count..")");

	for i=currHistory, QUESTGURU_QUESTS_DISPLAYED do
		getglobal("QuestGuru_QuestHistoryTitle"..i):Hide();
	end
end

function QuestLog_SetHistorySelection(questID)
	local selectedQuest;

	QuestGuru_currHistory = questID;

	if ( questID == 0 ) then
		QuestGuru_QuestHistoryDetailScrollFrame:Hide();
		QuestGuru_UpdateHistory();
		return;
	end

	-- Get xml id
	local id = questID - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);

	local titleButton = getglobal("QuestGuru_QuestHistoryTitle"..id);
	local titleButtonTag = getglobal("QuestGuru_QuestHistoryTitle"..id.."Tag");

	if ( titleButton.isHeader ) then
		local n, qH, currHead;
		local c = 0;
		for n, qH in ipairs(QGH_History) do
			if (qH.Header ~= currHead) then
				currHead = qH.Header;
				c = c + 1;
				if (c == questID) then
					if ( QuestGuru_HistoryHeaders[currHead] == true ) then
						QuestGuru_HistoryHeaders[currHead] = false;
					else
						QuestGuru_HistoryHeaders[currHead] = true;
					end
				end
			end
			if (QuestGuru_HistoryHeaders[currHead] ~= false) then
				c = c + 1;
			end
		end
		QuestGuru_UpdateHistory();
	else
		-- Set newly selected quest and highlight it
		local scrollFrameOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
		if ( questID > scrollFrameOffset and questID <= (scrollFrameOffset + QUESTGURU_QUESTS_DISPLAYED) ) then
			titleButton:LockHighlight();
			titleButtonTag:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
			QuestGuru_QuestHistorySkillHighlight:SetVertexColor(titleButton.r, titleButton.g, titleButton.b);
			QuestGuru_QuestHistoryHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryTitle"..id, "TOPLEFT", 5, 0);
			QuestGuru_QuestHistoryHighlightFrame:Show();
		end
		QuestLog_UpdateQuestHistoryDetails();
	end
end

function QuestLog_UpdateQuestHistoryDetails(doNotScroll)
	local questHistory;
	local questFound = false;
	local i, qH, NPCColor, PosColor;

	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qLevel = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset).Level;
	local qLink = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset).Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

-- Added LightHeaded support
if (IsAddOnLoaded("LightHeaded")) then
	if (QuestGuru_GetCurrTabName() == "History") then
		if (qNum) then
			if LightHeaded.db.profile.singlepage then
				LightHeaded:UpdateFrame(tonumber(qNum), nil)
			else
				LightHeaded:UpdateFrame(tonumber(qNum), 1)
			end
		else
			LightHeaded:UpdateFrame(0, nil);
		end
	end
end
-- End LightHeaded support

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then -- Display message and allow for loading DB
		QuestGuru_QuestHistoryQuestTitle:SetText(QG_HISTORY_NOTLOADED);
		QuestGuru_QuestHistoryStartLabel:SetText("");
		QuestGuru_QuestHistoryStartPos:SetText("");
		local tempWidth = QuestGuru_QuestHistoryStartLabel:GetWidth() + QuestGuru_QuestHistoryStartPos:GetWidth();
		QuestGuru_QuestHistoryStartNPCName:SetWidth(285 - tempWidth);
		QuestGuru_QuestHistoryStartNPCName:SetText(QG_HISTORY_CLICKTOLOAD);
		QuestGuru_QuestHistoryStart:Show();
		QuestGuru_QuestHistoryObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryStart", "BOTTOMLEFT", 0, -8);
		QuestGuru_QuestHistoryObjectivesText:Hide();
		QuestGuru_QuestHistoryFinish:Hide();
		QuestGuru_QuestHistoryTimerText:Hide();
		for i=1, 10 do
			getglobal("QuestGuru_QuestHistoryObjective"..i):Hide();
			getglobal("QuestGuru_QuestHistoryObjectiveItem"..i):Hide();
		end
		QuestGuru_QuestHistoryRequiredMoneyText:Hide();
		QuestGuru_QuestHistoryRequiredMoneyFrame:Hide();
		QuestGuru_QuestHistorySuggestedGroupNum:Hide();
		QuestGuru_QuestHistoryRewardTitleText:Hide();
		QuestGuru_QuestHistoryQuestDescription:SetText(QG_HISTORY_DBLOADDESC);
		QuestGuru_QuestHistoryDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryStartNPCName", "BOTTOMLEFT", 0, -12);
		local questItemName = "QuestGuru_QuestHistoryItem";
		local moneyFrame = getglobal("QuestGuru_QuestHistoryMoneyFrame");
		local talentFrame = getglobal("QuestGuru_QuestHistoryTalentFrame");
		local playerTitleFrame = getglobal("QuestGuru_QuestHistoryPlayerTitleFrame");
		local questItemReceiveText = getglobal("QuestGuru_QuestHistoryItemReceiveText")
		local itemChooseText = getglobal("QuestGuru_QuestHistoryItemChooseText");
		for i = 1, 10 do
			getglobal(questItemName..i):Hide();
		end
		moneyFrame:Hide();
		talentFrame:Hide();
		playerTitleFrame:Hide();
		questItemReceiveText:Hide();
		itemChooseText:Hide();
		QuestGuru_QuestHistoryXPText:Hide();
		QuestGuru_QuestHistoryRepText:Hide();
		QuestHistoryItemHighlight:Hide();
	else
		local dbFileDB = getglobal(dbFile);
		if (dbFileDB == nil) then return; end
		if (dbFileDB[qNum] == nil) then return; end
		questHistory = dbFileDB[qNum];

		local questTitle = questHistory.Title;
		local lastObjective;

		if ( not questTitle ) then questTitle = ""; end
		QuestGuru_QuestHistoryQuestTitle:SetText(questTitle);

		local questDescription = gsub(questHistory.Description,"<name>",QuestGuru_Player);

		QuestGuru_QuestHistoryObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryQuestTitle", "BOTTOMLEFT", 0, -5);
		QuestGuru_QuestHistoryStartLabel:SetText(QG_QSTART_NPC);
		QuestGuru_QuestHistoryStart:Hide();
		QuestGuru_QuestHistoryFinish:Hide();
		if (questHistory ~= nil) then
			if ((questHistory.StartNPCName == nil) or (questHistory.StartNPCName == "Unknown") or (questHistory.StartNPCName == QG_UNKNOWN)) then
				if (questHistory.Link) then
					local qhi, qhj, qNum = string.find(questHistory.Link, (":(%d+):"));
					if (qNum and QuestGuru_Quests[QuestGuru_RealmName][qNum] and QuestGuru_Quests[QuestGuru_RealmName][qNum].StartInfo) then
						local qsi, qsj, qsNPC, qsZone, qsX, qsY = string.find(QuestGuru_Quests[QuestGuru_RealmName][qNum].StartInfo, "(.*);(.*);(.*);(.*)");
						if (qsi and qsj) then
							questHistory.StartNPCName = qsNPC;
							questHistory.StartNPCZone = qsZone;
							questHistory.StartPosX = qsX;
							questHistory.StartPosY = qsY;
						end
					end
				end
			end
			if ((questHistory.StartNPCName ~= nil) and (questHistory.StartNPCName ~= QG_UNKNOWN) and (questHistory.StartNPCName ~= "Unknown") and (questHistory.StartPosX ~= nil) and (questHistory.StartPosY ~= nil)) then
				QuestGuru_QuestHistoryStartNPCName:SetText(questHistory.StartNPCName);
				if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
					NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
				else
					NPCColor = { r=0, g=0, b=0 };
				end
				QuestGuru_QuestHistoryStartNPCName:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);
				QuestGuru_QuestHistoryStartPos:SetText("(" .. floor(questHistory.StartPosX) .. "," .. floor(questHistory.StartPosY) .. ")");
				if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
					PosColor = QuestGuru_Settings.Colorize.AreaNames.Color;
				else
					PosColor = { r=0, g=0, b=0 };
				end
				QuestGuru_QuestHistoryStartPos:SetTextColor(PosColor.r, PosColor.g, PosColor.b);
				local tempWidth = QuestGuru_QuestHistoryStartLabel:GetWidth() + QuestGuru_QuestHistoryStartPos:GetWidth();
				QuestGuru_QuestHistoryStartNPCName:SetWidth(285 - tempWidth);
				QuestGuru_QuestHistoryStart:Show();
				QuestGuru_QuestHistoryObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryStart", "BOTTOMLEFT", 0, -8);
			else
				if (questHistory.Link) then
					local qhi, qhj, qNum = string.find(questHistory.Link, (":(%d+):"));
					if (qNum) then QuestGuru_CommSendPGMessage("0209", qNum); end
				end
			end
			if ((questHistory.FinishNPCName == nil) or (questHistory.FinishNPCName == "Unknown") or (questHistory.FinishNPCName == QG_UNKNOWN)) then
				if (questHistory.Link) then
					local qhi, qhj, qNum = string.find(questHistory.Link, (":(%d+):"));
					if (qNum and QuestGuru_Quests[QuestGuru_RealmName][qNum] and QuestGuru_Quests[QuestGuru_RealmName][qNum].FinishInfo) then
						local qsi, qsj, qsNPC, qsZone, qsX, qsY = string.find(QuestGuru_Quests[QuestGuru_RealmName][qNum].FinishInfo, "(.*);(.*);(.*);(.*)");
						if (qsi and qsj) then
							questHistory.FinishNPCName = qsNPC;
							questHistory.FinishNPCZone = qsZone;
							questHistory.FinishPosX = qsX;
							questHistory.FinishPosY = qsY;
						end
					end
				end
			end
			if ((questHistory.FinishNPCName ~= nil) and (questHistory.FinishNPCName ~= QG_UNKNOWN) and (questHistory.FinishNPCName ~= "Unknown") and (questHistory.FinishPosX ~= nil) and (questHistory.FinishPosY ~= nil)) then
				QuestGuru_QuestHistoryFinishNPCName:SetText(questHistory.FinishNPCName);
				if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
					NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
				else
					NPCColor = { r=0, g=0, b=0 };
				end
				QuestGuru_QuestHistoryFinishNPCName:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);
				QuestGuru_QuestHistoryFinishPos:SetText("(" .. floor(questHistory.FinishPosX) .. "," .. floor(questHistory.FinishPosY) .. ")");
				if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
					PosColor = QuestGuru_Settings.Colorize.AreaNames.Color;
				else
					PosColor = { r=0, g=0, b=0 };
				end
				QuestGuru_QuestHistoryFinishPos:SetTextColor(PosColor.r, PosColor.g, PosColor.b);
				local tempWidth = QuestGuru_QuestHistoryFinishLabel:GetWidth() + QuestGuru_QuestHistoryFinishPos:GetWidth();
				QuestGuru_QuestHistoryFinishNPCName:SetWidth(285 - tempWidth);
				QuestGuru_QuestHistoryFinish:Show();
				QuestGuru_QuestHistoryObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryFinish", "BOTTOMLEFT", 0, -8);
			else
				if (questHistory.Link) then
					local qhi, qhj, qNum = string.find(questHistory.Link, (":(%d+):"));
					if (qNum) then QuestGuru_CommSendPGMessage("020B", qNum); end
				end
			end
		end

		local questObjectives = gsub(questHistory.ObjectiveText,"<name>",QuestGuru_Player);

		questObjectives = QuestGuru_ColorizeText(questObjectives);
		QuestGuru_QuestHistoryObjectivesText:SetText(questObjectives);
		QuestGuru_QuestHistoryObjectivesText:Show();

		QuestGuru_QuestHistoryTimerText:Hide();
		QuestGuru_QuestHistoryObjective1:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectivesText", "BOTTOMLEFT", 0, -10);

		local numObjectives = questHistory.Objectives;
		local currObj = 0;

		for i=1, 10 do
			getglobal("QuestGuru_QuestHistoryObjective"..i):Hide();
			getglobal("QuestGuru_QuestHistoryObjectiveItem"..i):Hide();
		end

		for i=1, numObjectives, 1 do
			local text = questHistory.Objective[i].Description;
			local type = questHistory.Objective[i].Type;
			if (type ~= "item") then
				currObj = currObj + 1;
				local string = getglobal("QuestGuru_QuestHistoryObjective"..currObj);
				if ( not text or strlen(text) == 0 ) then
					text = type;
				end
				string:SetTextColor(0, 0, 0);
				string:SetText(text);
				string:Show();
				lastObjective = string;
			end
		end

		local currObjItem = 0;
		for i=1, numObjectives, 1 do
			local text = questHistory.Objective[i].Description;
			local type = questHistory.Objective[i].Type;
			local texture, link;
			if (type == "item") then
				currObjItem = currObjItem + 1;
				local questItem = getglobal("QuestGuru_QuestHistoryObjectiveItem"..currObjItem);
				questItem.type = "required";
				numItems = 1;
				local itemLink = text;
				local numNeeded = questHistory.Objective[i].numNeeded;
				if (not itemLink) then
					texture = "Interface\\Icons\\INV_Misc_QuestionMark";
				else
					name, link, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, texture = GetItemInfo(itemLink);
					if ((texture == nil) and string.find(itemLink, "Hitem:")) then
						GameTooltip:SetHyperlink(itemLink);
						GameTooltip:Show();
						GameTooltip:Hide();
						questItem.timerEnabled = true;
					elseif (not string.find(itemLink, "Hitem:")) then
					    texture = GetItemIcon(itemLink);
					    if (not texture) then texture = "Interface\\Icons\\INV_Misc_QuestionMark"; end
					    name = itemLink;
					    itemLink = nil;
					end
				end
				questItem:SetID(currObjItem)
				-- For the tooltip
				questItem.rewardType = "item"
				questItem.link = itemLink;
				getglobal(questItem:GetName().."Name"):SetText(name);
				SetItemButtonCount(questItem, tonumber(numNeeded));
				SetItemButtonTexture(questItem, texture);
				SetItemButtonTextureVertexColor(questItem, 1, 1, 1);
				SetItemButtonNameFrameVertexColor(questItem, 1, 1, 1);
				if ( currObjItem > 1 ) then
					if ( mod(currObjItem, 2) == 1 ) then
						questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectiveItem"..(currObjItem - 2), "BOTTOMLEFT", 0, -2);
						lastObjective = questItem;
					else
						questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectiveItem"..(currObjItem - 1), "TOPRIGHT", 1, 0);
						lastObjective = getglobal("QuestGuru_QuestHistoryObjectiveItem"..(currObjItem - 1));
					end
				else
					if (currObj > 0) then
						questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjective"..currObj, "BOTTOMLEFT", 0, -5);
					else
						questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectivesText", "BOTTOMLEFT", 0, -10);
					end
					lastObjective = questItem;
				end
				questItem:Show();
			end
		end

		-- If there's money required then anchor and display it
		if ( questHistory.RequiredMoney > 0 ) then
			if ( numObjectives > 0 ) then
				QuestGuru_QuestHistoryRequiredMoneyText:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -4);
			else
				QuestGuru_QuestHistoryRequiredMoneyText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectivesText", "BOTTOMLEFT", 0, -10);
			end

			MoneyFrame_Update("QuestGuru_QuestHistoryRequiredMoneyFrame", questHistory.RequiredMoney);

			QuestGuru_QuestHistoryRequiredMoneyText:SetTextColor(0.2, 0.2, 0.2);
			SetMoneyFrameColor("QuestGuru_QuestHistoryRequiredMoneyFrame", 1.0, 1.0, 1.0);

			QuestGuru_QuestHistoryRequiredMoneyText:Show();
			QuestGuru_QuestHistoryRequiredMoneyFrame:Show();
		else
			QuestGuru_QuestHistoryRequiredMoneyText:Hide();
			QuestGuru_QuestHistoryRequiredMoneyFrame:Hide();
		end

		if ( questHistory.SuggestedGroup > 0 ) then
			local suggestedGroupString = format(QUEST_SUGGESTED_GROUP_NUM, questHistory.SuggestedGroup);
			QuestGuru_QuestHistorySuggestedGroupNum:SetText(suggestedGroupString);
			QuestGuru_QuestHistorySuggestedGroupNum:Show();
			QuestGuru_QuestHistorySuggestedGroupNum:ClearAllPoints();
			if ( questHistory.RequiredMoney > 0 ) then
				QuestGuru_QuestHistorySuggestedGroupNum:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryRequiredMoneyText", "BOTTOMLEFT", 0, -4);
			elseif ( numObjectives > 0 ) then
				QuestGuru_QuestHistorySuggestedGroupNum:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -4);
			else
				QuestGuru_QuestHistorySuggestedGroupNum:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectivesText", "BOTTOMLEFT", 0, -10);
			end
		else
			QuestGuru_QuestHistorySuggestedGroupNum:Hide();
		end

		if ( questHistory.SuggestedGroup > 0 ) then
			QuestGuru_QuestHistoryDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistorySuggestedGroupNum", "BOTTOMLEFT", 0, -10);
		elseif ( questHistory.RequiredMoney > 0 ) then
			QuestGuru_QuestHistoryDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryRequiredMoneyText", "BOTTOMLEFT", 0, -10);
		elseif ( numObjectives > 0 ) then
			QuestGuru_QuestHistoryDescriptionTitle:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -10);
		else
			QuestGuru_QuestHistoryDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryObjectivesText", "BOTTOMLEFT", 0, -10);
		end
		if ( questDescription ) then
		    questDescription = QuestGuru_ColorizeText(questDescription);
			QuestGuru_QuestHistoryQuestDescription:SetText(questDescription);
		end
		local numRewards = questHistory.Rewards;
		local numChoices = questHistory.Choices;
		local money = questHistory.RewardMoney;
		local talents = questHistory.Talents;
		local playerTitle = questHistory.RewardTitle;
		local XP = questHistory.XP;
		if (XP == nil) then XP = 0; end

		if ( playerTitle or (numRewards + numChoices + money + talents + XP) > 0 ) then
			QuestGuru_QuestHistoryRewardTitleText:Show();
		else
			QuestGuru_QuestHistoryRewardTitleText:Hide();
		end

		QuestGuru_QuestHistoryFrameItems_Update("QuestHistory");
		if ( not doNotScroll ) then
			QuestGuru_QuestHistoryDetailScrollFrameScrollBar:SetValue(0);
		end
		QuestGuru_QuestHistoryDetailScrollFrame:UpdateScrollChildRect();
	end
end

function QuestGuru_QuestHistoryFrameItems_Update(questState)
	local isQuestLog = 0;
	local questHistory;
	local i, j, qH;
	
	if ( questState == "QuestHistory" ) then
		isQuestLog = 1;
		questState = "QuestGuru_QuestHistory";
	end

	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryListScrollFrame);
	local qLevel = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset).Level;
	local qLink = getglobal("QuestGuru_QuestHistoryTitle"..QuestGuru_currHistory - scrollOffset).Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local dbFile;
	if (qLevel < 10) then
		dbFile = "QuestGuru_History1";
	elseif (qLevel < 20) then
		dbFile = "QuestGuru_History2";
	elseif (qLevel < 30) then
		dbFile = "QuestGuru_History3";
	elseif (qLevel < 40) then
		dbFile = "QuestGuru_History4";
	elseif (qLevel < 50) then
		dbFile = "QuestGuru_History5";
	elseif (qLevel < 60) then
		dbFile = "QuestGuru_History6";
	elseif (qLevel < 70) then
		dbFile = "QuestGuru_History7";
	elseif (qLevel < 80) then
		dbFile = "QuestGuru_History8";
	elseif (qLevel >= 80) then
		dbFile = "QuestGuru_History9";
	else
		return;
	end
	if (not IsAddOnLoaded(dbFile)) then
	    return;
	else
   		local dbFileDB = getglobal(dbFile);
		if (dbFileDB == nil) then return; end
		if (dbFileDB[qNum] == nil) then return; end
		questHistory = dbFileDB[qNum];
	end

	local numQuestRewards = questHistory.Rewards;
	local numQuestChoices = questHistory.Choices;
	local numQuestSpellRewards = questHistory.SpellRewards;
	local money = questHistory.RewardMoney;
	local talents = questHistory.Talents;
	local playerTitle = questHistory.RewardTitle;
	local XP = questHistory.XP;
	if (XP == nil) then XP=0; end
	local spacerFrame = QuestGuru_QuestHistorySpacerFrame;

	local totalRewards = numQuestRewards + numQuestChoices + numQuestSpellRewards;
	local questItemName = questState.."Item";
	local material = QuestFrame_GetMaterial();
	local moneyFrame = getglobal(questState.."MoneyFrame");
	local talentFrame = getglobal(questState.."TalentFrame");
	local playerTitleFrame = getglobal(questState.."PlayerTitleFrame");
	local questItemReceiveText = getglobal(questState.."ItemReceiveText")
	local anchorFrame = nil;
	
	anchorFrame = getglobal(questState.."RewardTitleText");
	if ((totalRewards == 0) and (money == 0) and (talents == 0) and (XP == 0) and (not playerTitle)) then
		anchorFrame:Hide();
	else
		anchorFrame:Show();
		QuestFrame_SetTitleTextColor(anchorFrame, material);
	end
	if ( money == 0 ) then
		moneyFrame:Hide();
	else
		anchorFrame = questItemReceiveText;
		moneyFrame:Show();
		MoneyFrame_Update(questState.."MoneyFrame", money);
	end

	if (talents == 0) then
		talentFrame:Hide();
	else
		talentFrame:Show();
		anchorFrame = talentFrame;
--		QuestTalentFrame_Update(questState.."TalentFrame", talents);
		getglobal(questState.."TalentFramePoints"):SetText(talents);
	end

	if ( not playerTitle ) then
		playerTitleFrame:Hide();
	else
		playerTitleFrame:SetPoint("TOP", anchorFrame, "BOTTOM", 0, -5);
		playerTitleFrame:SetPoint("LEFT", questState.."ItemReceiveText", "LEFT", -3, -5);
		getglobal(questState.."PlayerTitleFrameTitle"):SetText(playerTitle);
		playerTitleFrame:Show();
		anchorFrame = playerTitleFrame;
	end
	
	-- Hide unused rewards
	for i = 1, 10 do
		getglobal(questItemName..i):Hide();		
	end

	local questItem, name, texture, isTradeskillSpell, isSpellLearned, quality, isUsable, numItems;
	local rewardsCount = 0;

	-- Setup choosable rewards
	QuestHistoryItemHighlight:Hide();
	if ( numQuestChoices > 0 ) then
		local itemChooseText = getglobal(questState.."ItemChooseText");
		itemChooseText:Show();
		QuestFrame_SetTextColor(itemChooseText, material);

		local index;
		local baseIndex = rewardsCount;
		for i=1, numQuestChoices, 1 do
			index = i + baseIndex;
			questItem = getglobal(questItemName..index);
			questItem.type = "choice";
			if (questHistory.Choice[i].Link) then
				name, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, texture = GetItemInfo(questHistory.Choice[i].Link)
				if (texture == nil) then
					GameTooltip:SetHyperlink(questHistory.Choice[i].Link);
					GameTooltip:Show();
					GameTooltip:Hide();
					questItem.timerEnabled = true;
				end
			else
				texture = "Interface\\Icons\\INV_Misc_QuestionMark";
				name = "Unknown";
			end
			numItems = questHistory.Choice[i].Count;
			if (not numItems) then numItems = 1; end

			questItem:SetID(i)
			questItem:Show();
			-- For the tooltip
			questItem.rewardType = "item"
			getglobal(questItemName..index.."Name"):SetText(name);
			SetItemButtonCount(questItem, numItems);
			SetItemButtonTexture(questItem, texture);
			questItem.link = questHistory.Choice[i].Link;
			if (questHistory.Choice[i].Selected) then
				QuestHistoryItemHighlight:SetPoint("TOPLEFT", questItem, "TOPLEFT", -8, 7);
				QuestHistoryItemHighlight:Show();
			end
			if ( i > 1 ) then
				if ( mod(i,2) == 1 ) then
					questItem:SetPoint("TOPLEFT", questItemName..(index - 2), "BOTTOMLEFT", 0, -2);
					anchorFrame = getglobal(questItemName..index);
				else
					questItem:SetPoint("TOPLEFT", questItemName..(index - 1), "TOPRIGHT", 1, 0);
					anchorFrame = getglobal(questItemName..(index - 1));
				end
			else
				questItem:SetPoint("TOPLEFT", itemChooseText, "BOTTOMLEFT", -3, -5);
				anchorFrame = getglobal(questItemName..index);
			end
			rewardsCount = rewardsCount + 1;
		end
	else
		getglobal(questState.."ItemChooseText"):Hide();
	end

	-- Setup spell rewards
	if ( numQuestSpellRewards > 0 ) then
		local learnSpellText = getglobal(questState.."SpellLearnText");
		learnSpellText:Show();
		QuestFrame_SetTextColor(learnSpellText, material);

		--Anchor learnSpellText if there were choosable rewards
		if ( rewardsCount > 0 ) then
			learnSpellText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 3, -5);
		else
			learnSpellText:SetPoint("TOPLEFT", questState.."RewardTitleText", "BOTTOMLEFT", 0, -5);
		end

		texture = questHistory.SpellReward.Texture;
		name = questHistory.SpellReward.Name;

		learnSpellText:SetText(REWARD_SPELL);

		rewardsCount = rewardsCount + 1;
		questItem = getglobal(questItemName..rewardsCount);
		questItem:Show();
		-- For the tooltip
		questItem.link = GetSpellLink(name);
		questItem.rewardType = "spell";
		SetItemButtonCount(questItem, 0);
		SetItemButtonTexture(questItem, texture);
		getglobal(questItemName..rewardsCount.."Name"):SetText(name);
		questItem:SetPoint("TOPLEFT", learnSpellText, "BOTTOMLEFT", -3, -5);
		anchorFrame = getglobal(questItemName..rewardsCount);
	else
		getglobal(questState.."SpellLearnText"):Hide();
	end

	-- Setup mandatory rewards
	if ( numQuestRewards > 0 or money > 0 or talents > 0) then
		QuestFrame_SetTextColor(questItemReceiveText, material);
		-- Anchor the reward text differently if there are choosable rewards
		if ( numQuestSpellRewards > 0  ) then
			questItemReceiveText:SetText(REWARD_ITEMS);
			questItemReceiveText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 3, -5);
		elseif ( numQuestChoices > 0  ) then
			questItemReceiveText:SetText(REWARD_ITEMS);
			local index = numQuestChoices;
			if ( mod(index, 2) == 0 ) then
				index = index - 1;
			end
			questItemReceiveText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 3, -5);
		else
			questItemReceiveText:SetText(REWARD_ITEMS_ONLY);
			questItemReceiveText:SetPoint("TOPLEFT", questState.."RewardTitleText", "BOTTOMLEFT", 3, -5);
		end
		anchorFrame = questItemReceiveText;
		if (talents ~= 0) then anchorFrame = talentFrame; end
		if (playerTitle) then achorFrame = playerTitleFrame; end
		questItemReceiveText:Show();
		-- Setup mandatory rewards
		local index;
		local baseIndex = rewardsCount;
		for i=1, numQuestRewards, 1 do
			index = i + baseIndex;
			questItem = getglobal(questItemName..index);

			questItem.type = "reward";
			name, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, texture = GetItemInfo(questHistory.Reward[i].Link);
			if (texture == nil) then
				GameTooltip:SetHyperlink(questHistory.Reward[i].Link);
				GameTooltip:Show();
				GameTooltip:Hide();
				questItem.timerEnabled = true;
			end
			numItems = questHistory.Reward[i].Count;

			questItem:SetID(i)
			questItem:Show();
			-- For the tooltip
			questItem.link = questHistory.Reward[i].Link;
			questItem.rewardType = "item";
			getglobal(questItemName..index.."Name"):SetText(name);
			SetItemButtonCount(questItem, numItems);
			SetItemButtonTexture(questItem, texture);
			SetItemButtonTextureVertexColor(questItem, 1.0, 1.0, 1.0);
			SetItemButtonNameFrameVertexColor(questItem, 1.0, 1.0, 1.0);

			anchorFrame = getglobal(questItemName..index);
			if ( i > 1 ) then
				if ( mod(i,2) == 1 ) then
					questItem:SetPoint("TOPLEFT", questItemName..(index - 2), "BOTTOMLEFT", 0, -2);
				else
					questItem:SetPoint("TOPLEFT", questItemName..(index - 1), "TOPRIGHT", 1, 0);
					anchorFrame = getglobal(questItemName..(index-1));
				end
			elseif (talents > 0) then
				questItem:SetPoint("TOPLEFT", talentFrame, "BOTTOMLEFT", -3, -5);
			else
				questItem:SetPoint("TOPLEFT", questState.."ItemReceiveText", "BOTTOMLEFT", -3, -5);
			end
			rewardsCount = rewardsCount + 1;
		end
	else
		questItemReceiveText:Hide();
	end
		
	if (questHistory.XP) then
		QuestGuru_QuestHistoryXPText:SetText(QG_HISTORY_EXPGAIN..questHistory.XP);
		if (rewardsCount > 0) then
			QuestGuru_QuestHistoryXPText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 3, -5)
		else
			QuestGuru_QuestHistoryXPText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -5)
		end
		QuestGuru_QuestHistoryXPText:Show();
		anchorFrame = QuestGuru_QuestHistoryXPText;
	else
		QuestGuru_QuestHistoryXPText:SetText("");
		QuestGuru_QuestHistoryXPText:Hide();
	end
		
	if (questHistory.FactionGain) then
		local tmp = QG_HISTORY_REPGAIN;
		for i, j in pairs (questHistory.FactionGain) do
			tmp = tmp.."\n"..i..": ";
			if (tonumber(j) > 0) then tmp = tmp.."+"; end
			tmp = tmp..j;
		end
		QuestGuru_QuestHistoryRepText:SetText(tmp);
		QuestGuru_QuestHistoryRepText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -4);
		QuestGuru_QuestHistoryRepText:Show();
	else
		QuestGuru_QuestHistoryRepText:SetText("");
		QuestGuru_QuestHistoryRepText:Hide();
	end
end

function QuestGuru_CheckHistoryVersion()
	local i, qH, prevH, z, ls, rs;
	
	if (QuestGuru_History.Version == nil) then
		for i, qH in ipairs(QuestGuru_History) do
			qH.Description = gsub(qH.Description, QuestGuru_Player, "<name>");
			qH.ObjectiveText = gsub(qH.ObjectiveText, QuestGuru_Player, "<name>");
			if (qH.Daily == 1 and qH.Count == nil) then qH.Count = 1; end
		end
		QuestGuru_History.Version = 2;
	end
	
	if (QuestGuru_History.Version == 2) then
		QuestGuru_History.Version = 3;
	end
	
	if (QuestGuru_History.Version == 3) then
		for i, qH in ipairs(QuestGuru_History) do
			if (qH.Talents == nil) then qH.Talents = 0; end
			if (qH.StartTime == nil) then qH.StartTime = date(QG_DATETIME); end
			if (qH.FinishTime == nil) then qH.FinishTime = date(QG_DATETIME); end
			if (qH.Daily == 1 and qH.Count == nil) then qH.Count = 1; end
			if (qH.StartNPCName == nil) then qH.StartNPCName = QG_UNKNOWN; end
			if (qH.StartNPCZone == nil) then qH.StartNPCZone = QG_UNKNOWN; end
			if (qH.StartPosX == nil) then qH.StartPosX = 0; end
			if (qH.StartPosY == nil) then qH.StartPosY = 0; end
			if (qH.StartLevel == nil) then qH.StartLevel = 0; end
			if (qH.FinishNPCName == nil) then qH.FinishNPCName = QG_UNKNOWN; end
			if (qH.FinishNPCZone == nil) then qH.FinishNPCZone = QG_UNKNOWN; end
			if (qH.FinishPosX == nil) then qH.FinishPosX = 0; end
			if (qH.FinishPosY == nil) then qH.FinishPosY = 0; end
			if (qH.FinishLevel == nil) then qH.FinishLevel = 0; end
			if (qH.RewardMoney == nil) then qH.RewardMoney = 0; end
			if (qH.XP == nil) then qH.XP = 0; end
			qH.qID = nil;
    	
   			local questObjectives = qH.ObjectiveText;
			if (string.find(questObjectives, "Quest initiated by:")) then
				-- Convert QuestInitiators data to QuestStart data
				local qii, qij, qiNPC, qiArea, qiZone, qiX, qiY = string.find(questObjectives, "Quest initiated by: %c(.-), in (.-) of (.-). %(([%d]+),([%d]+)%)|r%c%c");
				if (qii and qij) then
					qH.StartNPCName = qiNPC;
					qH.StartPosX = qiX;
					qH.StartPosY = qiY;
					qH.StartNPCZone = qiArea..", "..qiZone;
					qH.ObjectiveText = string.sub(questObjectives, qij+1);
		   		else
					qii, qij = string.find(questObjectives, "Quest initiated by: %cPlayer or Item. Exact location unknown.|r%c%c");
					if (qii and qij) then
						qH.ObjectiveText = string.sub(questObjectives, qij+1);
					end
				end
			end
    	
			if (qH.StartNPCZone) then
				z = string.find(qH.StartNPCZone, " in ");
				if (z) then
					ls = strsub(qH.StartNPCZone, 1, z - 1);
					rs = strsub(qH.StartNPCZone, z + 4);
					qH.StartNPCZone = ls..", "..rs;
				end
			end
			if (qH.FinishNPCZone) then
				z = string.find(qH.FinishNPCZone, " in ");
				if (z) then
					ls = strsub(qH.FinishNPCZone, 1, z - 1);
					rs = strsub(qH.FinishNPCZone, z + 4);
					qH.FinishNPCZone = ls..", "..rs;
				end
			end
			QuestGuru_HistorySaveQuest(qH, false);
		end
		QuestGuru_History = nil;
	end
end
	
function QuestGuru_HistoryListFrame_OnShow(self)
	QueryQuestsCompleted();
end

function QuestGuru_HistoryListTitleButton_OnEnter(self, motion)
	getglobal(self:GetName().."Tag"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
	getglobal(self:GetName().."Level"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);

	if (self.Link ~= nil) then
		GameTooltip:SetOwner(self, "ANCHOR_LEFT");
		GameTooltip:SetHyperlink(self.Link);
		GameTooltip:Show();
	end
end

function QuestGuru_HistoryListTitleButton_OnClick(self, button, down)
	local questName = self:GetText();
	local questIndex = self:GetID() + FauxScrollFrame_GetOffset(QuestGuru_HistoryListListScrollFrame);
	
	QuestLog_SetHistoryListSelection(questIndex)
	if (button == "LeftButton") then
		if ( IsShiftKeyDown() ) then
			-- If header then return
			if ( self.isHeader ) then
				return;
			end
			-- Otherwise try to put it into chat
			local activeWindow = ChatEdit_GetActiveWindow();
			if ( activeWindow ) then
				if (self.Link) then
--					activeWindow:Insert(self.Link);
				else
					activeWindow:Insert(strtrim("["..self.Level.."] "..self.Title));
				end
			end
		end
	end	
	QuestGuru_HistoryList_Update();
end

function QuestLog_SetHistoryListSelection(questID)
	QuestGuru_currHistoryList = questID;

	if ( questID == 0 ) then
		QuestGuru_HistoryList_Update();
		return;
	end

	-- Get xml id
	local id = questID - FauxScrollFrame_GetOffset(QuestGuru_HistoryListListScrollFrame);

	local titleButton = getglobal("QuestGuru_HistoryListTitle"..id);
	local titleButtonTag = getglobal("QuestGuru_HistoryListTitle"..id.."Tag");
	local titleButtonStart = getglobal("QuestGuru_HistoryListTitle"..id.."Start");

	if ( titleButton.isHeader ) then
		if ( QuestGuru_HistoryListHeaders[titleButton.Title] == true ) then
			QuestGuru_HistoryListHeaders[titleButton.Title] = false;
		else
			QuestGuru_HistoryListHeaders[titleButton.Title] = true;
		end
		QuestGuru_HistoryList_Update();
	else
		-- Set newly selected quest and highlight it
		local scrollFrameOffset = FauxScrollFrame_GetOffset(QuestGuru_HistoryListListScrollFrame);
		if ( questID > scrollFrameOffset and questID <= (scrollFrameOffset + 27) ) then
			titleButton:LockHighlight();
			titleButtonTag:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
			titleButtonStart:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
			QuestGuru_HistoryListSkillHighlight:SetVertexColor(titleButton.r, titleButton.g, titleButton.b);
			QuestGuru_HistoryListHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_HistoryListTitle"..id, "TOPLEFT", 5, 0);
			QuestGuru_HistoryListHighlightFrame:Show();
		end
	end
end

function QuestGuru_HistoryListExpandCollapse()
	local i, qH;
	local collapsed=true;

	for i, qH in ipairs(QGC_Cache) do
		if (QuestGuru_HistoryListHeaders[qH.Header]) then collapsed=false; end
	end
	if (collapsed) then
		for i, qH in ipairs(QGC_Cache) do
			QuestGuru_HistoryListHeaders[qH.Header] = true;
		end
--		QuestLog_SetHistoryListSelection(2);
	else
		for i, qH in ipairs(QGC_Cache) do
			QuestGuru_HistoryListHeaders[qH.Header] = false;
		end
--		QuestLog_SetHistoryListSelection(0);
	end
	FauxScrollFrame_SetOffset(QuestGuru_HistoryListListScrollFrame, 0);
	QuestGuru_HistoryList_Update();
end

function QuestGuru_HistoryList_Update()
	local count=0;
	local headCount = 0;
	local titleCount = 0;
	local currHistory = 1;
	local lastHeader = 0;
	local currHeadCount = 0;
	local currCompleteCount = 0;
	local currHeader = "";
	local questHistory;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_HistoryListListScrollFrame);
	
	local questIndex, questHistoryTitle, questTitleTag, questLevel, questNormalText, questHighlight;
	local questLogTitleText, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily, color;
	local numPartyMembers, partyMembersOnQuest, tempWidth, textWidth;
	local strLvl, textLeft;
	
	QuestGuru_HistoryListHighlightFrame:Hide();

	for i, questHistory in ipairs(QGC_Cache) do
		if ((strfind(strlower(questHistory.Title),strlower(QuestGuru_HistoryListSearch:GetText()))) or (strfind(strlower(questHistory.Header),strlower(QuestGuru_HistoryListSearch:GetText())))) then
			if ((titleCount+headCount >= scrollOffset) or (questHistory.Header ~= currHeader and titleCount+headCount+1==scrollOffset)) then
				if (currHistory <= 27) then
					if ((titleCount+headCount+1) == scrollOffset and questHistory.Header ~= currHeader) then
						currHeader = questHistory.Header;
						headCount = headCount + 1;
					else
						if (questHistory.Header ~= currHeader) then
							if (lastHeader > 0) then
								lastHeadTitle = getglobal("QuestGuru_HistoryListTitle"..lastHeader);
								if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currCompleteCount.."/"..currHeadCount..")"); end
							end
							currHeadCount = 0;
							currCompleteCount = 0;
							lastHeader = currHistory;
							questHistoryTitle = getglobal("QuestGuru_HistoryListTitle"..currHistory);
							questTitleTag = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Tag");
							questLevel = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Level");
							questTitleStart = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Start");
							questNormalText = getglobal("QuestGuru_HistoryListTitle"..currHistory.."NormalText");
							questHighlight = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Highlight");
							questHistoryTitle:SetText(questHistory.Header);
							questHistoryTitle.Title=questHistory.Header;
							if (QuestGuru_HistoryListHeaders[questHistory.Header] ~= false) then
								questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-Up");
								QuestGuru_HistoryListHeaders[questHistory.Header] = true;
							else
								questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up");
							end
							questHighlight:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight");
							questHistoryTitle.isHeader = true;
							questHistoryTitle.qID = "";
							questHistoryTitle.Link = nil;
							currHeader = questHistory.Header;
							color = QuestDifficultyColors["header"];
							questTitleTag:SetText("");
							questTitleTag:SetTextColor(color.r, color.g, color.b);
							questTitleStart:SetText("");
							questTitleStart:SetTextColor(color.r, color.g, color.b);
							questLevel:SetText("");
							questHistoryTitle:SetNormalFontObject(color.font);
							questHistoryTitle.r = color.r;
							questHistoryTitle.g = color.g;
							questHistoryTitle.b = color.b;
							questHistoryTitle:Show();
							textLeft = 20;
							questNormalText:SetPoint("LEFT", textLeft, 0);
							headCount = headCount + 1;
							currHistory = currHistory + 1;
						end
					end

					if ((currHistory <= 27) and (QuestGuru_HistoryListHeaders[questHistory.Header] ~= false)) then
						questHistoryTitle = getglobal("QuestGuru_HistoryListTitle"..currHistory);
						questTitleTag = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Tag");
						questLevel = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Level");
						questTitleStart = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Start");
						questNormalText = getglobal("QuestGuru_HistoryListTitle"..currHistory.."NormalText");
						questHighlight = getglobal("QuestGuru_HistoryListTitle"..currHistory.."Highlight");
		
						strLvl = questHistory.Level;
						if (strLvl == -1) then strLvl="*"; end
						if (questHistory.Daily) then
							strLvl = strLvl.."Y";
						end
						if (questHistory.Tag ~= nil) then
							if ((questHistory.Tag == "Group") and (questHistory.SuggestedGroup > 0)) then
								strLvl = strLvl.."G"..questHistory.SuggestedGroup;
							elseif (questHistory.Tag == "Dungeon") then
								strLvl = strLvl.."D";
							else
								strLvl = strLvl.."+"
							end
						end
						questLevel:SetText(strLvl);
						local s = questHistory.Title;
						if (questHistory.Count ~= nil and questHistory.Daily) then
							s = s.." ("..questHistory.Count..")";
						end
						questHistoryTitle:SetText(s);
						questHistoryTitle.Title = questHistory.Title;
						QuestGuru_HistoryListDummyText:SetText(s);

						if (QuestGuru_Settings.ShowLevels == nil) then
						    QuestGuru_Settings.ShowLevels = {};
						end
						if (QuestGuru_Settings.ShowLevels.History) then
						    questLevel:Show();
						    textLeft = 40;
						else
						    questLevel:Hide();
						    textLeft = 16;
						end
						questNormalText:SetPoint("LEFT", textLeft, 0);
						questNormalText:SetWidth(288 + (40 - textLeft));

						questHistoryTitle:SetNormalTexture("");
						questHighlight:SetTexture("");
		
						-- Save if its a header or not
						questHistoryTitle.isHeader = false;
						
						questHistoryTitle.Level = questHistory.Level;
						
						questHistoryTitle.Link = "\124cffffff00\124Hquest:"..questHistory.QuestID..":"..questHistory.Level.."\124h["..questHistory.Title.."]\124h\124r";
		
						if (QuestGuru_HistoryList[questHistory.QuestID+0]) then
							questTitleTag:SetText("("..COMPLETE..")");
							--currCompleteCount = currCompleteCount + 1;
						elseif (QGC_Active[questHistory.QuestID]) then
							questTitleTag:SetText("("..QG_ACTIVE..")");
						else
							questTitleTag:SetText("");
						end
						
						questTitleStart:SetText(questHistory.Start);
		
						-- Color the quest title and highlight according to the difficulty level
						local playerLevel = UnitLevel("player");
						color = GetQuestDifficultyColor(questHistory.Level);
						questTitleTag:SetTextColor(color.r, color.g, color.b);
						questTitleStart:SetTextColor(color.r, color.g, color.b);
						questHistoryTitle:SetNormalFontObject(color.font);
						questLevel:SetTextColor(color.r, color.g, color.b);
						questHistoryTitle.r = color.r;
						questHistoryTitle.g = color.g;
						questHistoryTitle.b = color.b;
						questHistoryTitle:Show();
			
						-- Place the highlight and lock the highlight state
						if ( QuestGuru_currHistoryList == currHistory + scrollOffset ) then
							QuestGuru_HistoryListHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_HistoryListTitle"..currHistory, "TOPLEFT", 0, 0);
							QuestGuru_HistoryListSkillHighlight:SetVertexColor(questHistoryTitle.r, questHistoryTitle.g, questHistoryTitle.b);
							QuestGuru_HistoryListHighlightFrame:Show();
							questTitleTag:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
							questTitleStart:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
							questLevel:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
							questHistoryTitle:LockHighlight();
						else
							questHistoryTitle:UnlockHighlight();
						end

						currHistory = currHistory + 1;
					end
				else
					if (questHistory.Header ~= currHeader) then
						if (lastHeader > 0) then
							lastHeadTitle = getglobal("QuestGuru_HistoryListTitle"..lastHeader);
							if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currCompleteCount.."/"..currHeadCount..")"); end
						end
						currHeadCount = 0;
						lastHeader = 0;
						currHeader = questHistory.Header;
						headCount = headCount + 1;
					end
				end
			else
				if (questHistory.Header ~= currHeader) then
					if (lastHeader > 0) then
						lastHeadTitle = getglobal("QuestGuru_HistoryListTitle"..lastHeader);
						if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currCompleteCount.."/"..currHeadCount..")"); end
					end
					currHeadCount = 0;
					lastHeader = 0;
					currHeader = questHistory.Header;
					headCount = headCount + 1;
				end
			end
			if (QuestGuru_HistoryListHeaders[questHistory.Header] ~= false) then
				titleCount = titleCount + 1;
			end
			currHeadCount = currHeadCount + 1;
			if (QuestGuru_HistoryList[questHistory.QuestID+0]) then currCompleteCount = currCompleteCount + 1; end
			count = count + 1;
		end
	end
	if (lastHeader > 0) then
		lastHeadTitle = getglobal("QuestGuru_HistoryListTitle"..lastHeader);
		if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currCompleteCount.."/"..currHeadCount..")"); end
	end

	-- ScrollFrame update
	FauxScrollFrame_Update(QuestGuru_HistoryListListScrollFrame, titleCount + headCount, 27, 16, nil, nil, nil, QuestGuru_HistoryListHighlightFrame, 293, 316 )

	for i=currHistory, 27 do
		getglobal("QuestGuru_HistoryListTitle"..i):Hide();
	end
end