QuestGuru_HistoryDaily = {};
QuestGuru_HistoryDailyHeaders = {};
QuestGuru_numHistoryDaily = 0;
QuestGuru_currHistoryDaily = 2;

StaticPopupDialogs["QUESTGURU_DELETEHISTORYDAILYTITLE"] = {
  text = QG_HISTORYDAILY_DELETE,
  button1 = YES,
  button2 = NO,
  OnAccept = function()
	local qhTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame));
	local qi, qj, qNum = string.find(qhTitle.Link, (":(%d+):"));
	QuestGuru_HistoryDaily[qNum] = nil;
	QuestGuru_Quests[QuestGuru_RealmName][qNum]["~"..QuestGuru_Player] = nil;
	QuestGuru_UpdateHistoryDaily();
  end,
  timeout = 0,
  whileDead = 1,
  hideOnEscape = 1
};


function QuestGuru_HistoryDaily_OnLoad(self)
	local tabInfo = {};
	tabInfo.click = QuestGuru_HistoryDailyTabClick;
	tabInfo.expand = QuestGuru_HistoryDailyTabExpand;
	tabInfo.text = QG_TAB_HISTORYDAILY;
	tabInfo.frame = QuestGuru_QuestHistoryDailyFrame;
	tabInfo.name = "Daily";
	QuestGuru_AddTab(tabInfo,3);

	self:RegisterEvent("VARIABLES_LOADED");
end

function QuestGuru_HistoryDaily_OnEvent(self, event, arg1, arg2, arg3, arg4)
	if (event == "VARIABLES_LOADED") then
		if (QuestGuru_HistoryDaily == nil) then QuestGuru_HistoryDaily = {}; end

		QuestGuru_CheckHistoryDailyVersion();
		QuestGuru_UpdateHistoryDaily();
	end
end

function QuestGuru_HistoryDailyTabClick()
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame)
	local n = QuestGuru_currHistoryDaily - scrollOffset;
	if ((n > 0) and (n <= QUESTGURU_QUESTS_DISPLAYED)) then
		getglobal("QuestGuru_QuestHistoryDailyTitle"..n):Click();
	end
end

function QuestGuru_HistoryDailyTabExpand()
	local i, qH;
	local collapsed=true;

	for i, qH in ipairs(QuestGuru_HistoryDaily) do
		if (QuestGuru_HistoryDailyHeaders[qH.Header]) then collapsed=false; end
	end
	if (collapsed) then
		for i, qH in ipairs(QuestGuru_HistoryDaily) do
			QuestGuru_HistoryDailyHeaders[qH.Header] = true;
		end
		QuestLog_SetHistoryDailySelection(2);
	else
		for i, qH in ipairs(QuestGuru_HistoryDaily) do
			QuestGuru_HistoryDailyHeaders[qH.Header] = false;
		end
		QuestLog_SetHistoryDailySelection(0);
	end
	FauxScrollFrame_SetOffset(QuestGuru_QuestHistoryDailyListScrollFrame, 0);
	QuestGuru_UpdateHistoryDaily();
end

function QuestGuru_QuestHistoryDailyTitleMenu_OnLoad()
	local info = UIDropDownMenu_CreateInfo();
	info.func = QuestGuru_QuestHistoryDailyTitleMenu_OnClick;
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
	info.func = QuestGuru_QuestHistoryDailyTitleMenu_OnClick;
	info.checked = nil;
	info.icon = nil;
	info.text = CANCEL;
	info.value = "cancel";
	UIDropDownMenu_AddButton(info, 1);

end

function QuestGuru_QuestHistoryDailyTitleMenu_OnClick()
	local qhTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame));
	if (this.value == "delete") then
		StaticPopup_Show("QUESTGURU_DELETEHISTORYDAILYTITLE", qhTitle:GetText());
	end
end

function QuestGuru_QuestHistoryDailyTitleButton_OnLoad(self)
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp");
	self:RegisterEvent("UNIT_QUEST_LOG_CHANGED");
	self:RegisterEvent("PARTY_MEMBER_ENABLE");
	self:RegisterEvent("PARTY_MEMBER_DISABLE");
end

function QuestGuru_QuestHistoryDailyTitleButton_OnEvent(self, event, ...)
	if ( GameTooltip:IsOwned(self) ) then
		GameTooltip:Hide();
		QuestGuru_UpdateHistoryDailyPartyInfoTooltip();
	end
end

function QuestGuru_QuestHistoryDailyTitleButton_OnClick(self, button, down)
	local questName = self:GetText();
	local questIndex = self:GetID() + FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	
	QuestLog_SetHistoryDailySelection(questIndex)
	if (button == "LeftButton") then
		if ( IsShiftKeyDown() ) then
			-- If header then return
			if ( self.isHeader ) then
				return;
			end
			-- Otherwise try to put it into chat
			if ( ChatFrameEditBox:IsVisible() ) then
				if (self.Link) then
					ChatFrameEditBox:Insert(self.Link);
				else
					ChatFrameEditBox:Insert(strtrim("["..self.Level.."] "..self.Title));
				end
			end
		end
	elseif (button == "RightButton") then
		ToggleDropDownMenu(1, nil, QuestGuru_QuestHistoryDailyTitleMenu, self:GetName(), 0, 0)
	end	
	QuestGuru_UpdateHistoryDaily();
end

function QuestGuru_QuestHistoryDailyTitleButton_OnEnter(self, motion)
	-- Set highlight
	getglobal(self:GetName().."Tag"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
	getglobal(self:GetName().."Level"):SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);

	-- Set group info tooltip
	QuestGuru_UpdateHistoryDailyPartyInfoTooltip();
end

function QuestGuru_UpdateHistoryDailyPartyInfoTooltip()
	if (this.isHeader) then return; end
	if (not QuestGuru_Settings.ShowAltStatus) then return; end

	local index = this:GetID() + FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	GameTooltip_SetDefaultAnchor(GameTooltip, this);
	
	local lastHeader = "";
	local altOnQuest;
	for i, questHistory in ipairs(QuestGuru_HistoryDaily) do
		if (questHistory.Header ~= lastHeader) then
			lastHeader = questHistory.Header;
			index = index - 1;
		end
		if (not QuestGuru_HistoryDailyHeaders[questHistory.Header]) then
			index = index + 1;
		end
		if (i == index) then
			local questTitleText = questHistory.Title;
			GameTooltip:SetText(questTitleText);

			local i, v;
			local questDescription = questHistory.Description;
			local questObjectives = questHistory.ObjectiveText;
			local qID = this.qID;
	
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

function QuestGuru_QuestHistoryDailyStart_OnClick(self, button, down)
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset);
	if (qTitle == nil) then return; end
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	questHistory = QuestGuru_HistoryDaily[qNum];
	QuestGuru_WorldmapIconTexture:SetTexCoord(0.375, 0.5, 0.5, 1);
	QuestGuru_ShowMap(questHistory.StartNPCZone, questHistory.StartPosX, questHistory.StartPosY, questHistory.StartNPCName, questHistory.Title);
end

function QuestGuru_QuestHistoryDailyStart_OnEnter(self, motion)
	local tempWidth, maxWidth;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local questHistory = QuestGuru_HistoryDaily[qNum];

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
	QuestGuru_QuestStartInfoFrame:SetPoint("BOTTOM", QuestGuru_QuestHistoryDailyStart, "TOP");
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

function QuestGuru_QuestHistoryDailyFinish_OnClick(self, button, down)
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset);
	if (qTitle == nil) then return; end
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	questHistory = QuestGuru_HistoryDaily[qNum];
	QuestGuru_WorldmapIconTexture:SetTexCoord(0.5, 0.625, 0.5, 1);
	QuestGuru_ShowMap(questHistory.FinishNPCZone, questHistory.FinishPosX, questHistory.FinishPosY, questHistory.FinishNPCName, questHistory.Title);
end

function QuestGuru_QuestHistoryDailyFinish_OnEnter(self, motion)
	local tempWidth, maxWidth;
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset);
	if (qTitle == nil) then return; end
	local qLevel = qTitle.Level;
	local qLink = qTitle.Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	local questHistory = QuestGuru_HistoryDaily[qNum];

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
	QuestGuru_QuestStartInfoFrame:SetPoint("BOTTOM", QuestGuru_QuestHistoryDailyFinish, "TOP");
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

function QuestGuru_UpdateHistoryDaily()
	local count=0;
	local headCount = 0;
	local titleCount = 0;
	local currHistory = 1;
	local lastHeader = 0;
	local currHeadCount = 0;
	local currHeader = "";
	local questHistory;
	local QGH_Daily = {};
	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	
	local questIndex, questHistoryTitle, questTitleTag, questLevel, questNormalText, questHighlight;
	local questLogTitleText, level, questTag, suggestedGroup, isHeader, isCollapsed, isComplete, isDaily, color;
	local numPartyMembers, partyMembersOnQuest, tempWidth, textWidth;
	local questTagText, strLvl, textLeft;
	
	QuestGuru_QuestHistoryDailyHighlightFrame:Hide();

	for i, qH in next,QuestGuru_HistoryDaily,nil do
		questHistory = QuestGuru_HistoryDaily[i];
		local qHD = {};
		qHD.ID = i;
		qHD.Header = questHistory.Header;
		qHD.Title = questHistory.Title;
		qHD.LastCompleted = questHistory.LastCompleted;
		qHD.Level = questHistory.Level;
		tinsert(QGH_Daily, qHD);
	end
	
	table.sort(QGH_Daily, function(a, b) return (a.Header < b.Header or ((a.Header == b.Header) and (a.Level < b.Level)) or ((a.Header == b.Header) and (a.Level == b.Level) and (a.Title < b.Title))); end);
	
	for i, qH in ipairs(QGH_Daily) do
		questHistory = QuestGuru_HistoryDaily[qH.ID];
		if ((titleCount+headCount >= scrollOffset) or (questHistory.Header ~= currHeader and titleCount+headCount+1==scrollOffset)) then
			if (currHistory <= QUESTGURU_QUESTS_DISPLAYED) then
				if ((titleCount+headCount+1) == scrollOffset and questHistory.Header ~= currHeader) then
					currHeader = questHistory.Header;
					headCount = headCount + 1;
				else
					if (questHistory.Header ~= currHeader) then
						if (lastHeader > 0) then
							lastHeadTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..lastHeader);
							if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
						end
						currHeadCount = 0;
						lastHeader = currHistory;
						questHistoryTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory);
						questTitleTag = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Tag");
						questLevel = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Level");
						questNormalText = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."NormalText");
						questHighlight = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Highlight");
						questHistoryTitle:SetText(questHistory.Header);
						if (QuestGuru_HistoryDailyHeaders[questHistory.Header] ~= false) then
							questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-Up");
							QuestGuru_HistoryDailyHeaders[questHistory.Header] = true;
						else
							questHistoryTitle:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up");
						end
						questHighlight:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight");
						questHistoryTitle.isHeader = true;
						questHistoryTitle.qID = questHistory.Header;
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

				if ((currHistory <= QUESTGURU_QUESTS_DISPLAYED) and (QuestGuru_HistoryDailyHeaders[questHistory.Header] ~= false) and (strfind(strlower(questHistory.Title),strlower(QuestGuru_QuestHistoryDailySearch:GetText())))) then
					questHistoryTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory);
					questTitleTag = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Tag");
					questLevel = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Level");
					questNormalText = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."NormalText");
					questHighlight = getglobal("QuestGuru_QuestHistoryDailyTitle"..currHistory.."Highlight");
	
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
					end

					questTitleTag:SetText(date(QG_SHORTDATE, questHistory.LastCompleted));
					questNormalText:SetWidth(300 - textLeft - 8 - questTitleTag:GetWidth());
					
--~					questTag = questHistory.Tag;
--~ 					if ( questTag ) then
--~ 						if ((questTag == "Group") and (questHistory.SuggestedGroup == 0)) then
--~ 							questTag = "Elite";
--~ 						end
--~ 						questTagText = "("..questTag
--~ 						if ((questHistory.SuggestedGroup ~= nil) and (questHistory.SuggestedGroup > 0)) then
--~ 							questTagText = questTagText..":"..questHistory.SuggestedGroup;
--~ 						end
--~ 						questTagText = questTagText..")";
--~ 						questTitleTag:SetText(questTagText);
--~ 						-- Shrink text to accomdate quest tags without wrapping
--~ 						tempWidth = 300 - textLeft - 8 - questTitleTag:GetWidth();
--~ 					
--~ 						if ( QuestGuru_QuestLogDummyText:GetWidth() > tempWidth ) then
--~ 							textWidth = tempWidth;
--~ 						else
--~ 							textWidth = QuestGuru_QuestLogDummyText:GetWidth();
--~ 						end
--~ 					
--~ 						questNormalText:SetWidth(tempWidth);
--~ 					else
--~ 						questTitleTag:SetText("");
--~						questNormalText:SetWidth(300 - textLeft);
--~ 					end
    	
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
					if ( QuestGuru_currHistoryDaily == currHistory + scrollOffset ) then
						QuestGuru_QuestHistoryDailyHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyTitle"..currHistory, "TOPLEFT", 0, 0);
						QuestGuru_QuestHistoryDailySkillHighlight:SetVertexColor(questHistoryTitle.r, questHistoryTitle.g, questHistoryTitle.b);
						QuestGuru_QuestHistoryDailyHighlightFrame:Show();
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
						lastHeadTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..lastHeader);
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
					lastHeadTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..lastHeader);
					if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
				end
				currHeadCount = 0;
				lastHeader = 0;
				currHeader = questHistory.Header;
				headCount = headCount + 1;
			end
		end
		if (QuestGuru_HistoryDailyHeaders[questHistory.Header] ~= false) then
			titleCount = titleCount + 1;
		end
		currHeadCount = currHeadCount + 1;
		count = count + 1;
	end
	if (lastHeader > 0) then
		lastHeadTitle = getglobal("QuestGuru_QuestHistoryDailyTitle"..lastHeader);
		if (QuestGuru_Settings.HeaderQuests) then lastHeadTitle:SetText(currHeader.." ("..currHeadCount..")"); end
	end

	-- ScrollFrame update
	FauxScrollFrame_Update(QuestGuru_QuestHistoryDailyListScrollFrame, titleCount + headCount, QUESTGURU_QUESTS_DISPLAYED, QUESTLOG_QUEST_HEIGHT, nil, nil, nil, QuestGuru_QuestHistoryDailyHighlightFrame, 293, 316 )
	local currTab = QuestGuru_GetCurrTabName();
	if ( count == 0 ) then
		if (currTab == "Daily") then
			QuestGuru_QuestLogNoQuestsText:SetText(QG_HISTORYDAILY_NONE);
			QuestGuru_EmptyQuestLogFrame:Show();
		end
		QuestGuru_QuestHistoryDailyDetailScrollFrame:Hide();
	else
		if (currTab == "Daily") then
			QuestGuru_EmptyQuestLogFrame:Hide();
		end
		QuestGuru_QuestHistoryDailyDetailScrollFrame:Show();
	end
	QuestGuru_UpdateTabText("Daily", QG_TAB_HISTORYDAILY.." ("..count..")");

	for i=currHistory, QUESTGURU_QUESTS_DISPLAYED do
		getglobal("QuestGuru_QuestHistoryDailyTitle"..i):Hide();
	end
end

function QuestLog_SetHistoryDailySelection(questID)
	local selectedQuest;

	QuestGuru_currHistoryDaily = questID;

	if ( questID == 0 ) then
		QuestGuru_QuestHistoryDailyDetailScrollFrame:Hide();
		QuestGuru_UpdateHistoryDaily();
		return;
	end

	-- Get xml id
	local id = questID - FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);

	local titleButton = getglobal("QuestGuru_QuestHistoryDailyTitle"..id);
	local titleButtonTag = getglobal("QuestGuru_QuestHistoryDailyTitle"..id.."Tag");

	if ( titleButton.isHeader ) then
		if ( QuestGuru_HistoryDailyHeaders[titleButton.qID] == true ) then
			QuestGuru_HistoryDailyHeaders[titleButton.qID] = false;
		else
			QuestGuru_HistoryDailyHeaders[titleButton.qID] = true;
		end
		QuestGuru_UpdateHistoryDaily();
	else
		-- Set newly selected quest and highlight it
		local scrollFrameOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
		if ( questID > scrollFrameOffset and questID <= (scrollFrameOffset + QUESTGURU_QUESTS_DISPLAYED) ) then
			titleButton:LockHighlight();
			titleButtonTag:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
			QuestGuru_QuestHistoryDailySkillHighlight:SetVertexColor(titleButton.r, titleButton.g, titleButton.b);
			QuestGuru_QuestHistoryDailyHighlightFrame:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyTitle"..id, "TOPLEFT", 5, 0);
			QuestGuru_QuestHistoryDailyHighlightFrame:Show();
		end
		QuestLog_UpdateQuestHistoryDailyDetails();
	end
end

function QuestLog_UpdateQuestHistoryDailyDetails(doNotScroll)
	local questHistory;
	local questFound = false;
	local i, qH, NPCColor, PosColor;

	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qLevel = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset).Level;
	local qLink = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset).Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	questHistory = QuestGuru_HistoryDaily[qNum];

	local questTitle = questHistory.Title;
	local lastObjective;

-- Added LightHeaded support
if (IsAddOnLoaded("LightHeaded")) then
	if (QuestGuru_GetCurrTabName() == "Daily") then
		if (questHistory.Link) then
			local i, j, qNum = string.find(questHistory.Link, (":(%d+):"));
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

	if ( not questTitle ) then questTitle = ""; end
	QuestGuru_QuestHistoryDailyQuestTitle:SetText(questTitle);

	local questDescription = gsub(questHistory.Description,"<name>",QuestGuru_Player);

	QuestGuru_QuestHistoryDailyObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyQuestTitle", "BOTTOMLEFT", 0, -5);
	QuestGuru_QuestHistoryDailyStartLabel:SetText(QG_QSTART_NPC);
	QuestGuru_QuestHistoryDailyStart:Hide();
	QuestGuru_QuestHistoryDailyFinish:Hide();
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
			QuestGuru_QuestHistoryDailyStartNPCName:SetText(questHistory.StartNPCName);
			if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
				NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
			else
				NPCColor = { r=0, g=0, b=0 };
			end
			QuestGuru_QuestHistoryDailyStartNPCName:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);
			QuestGuru_QuestHistoryDailyStartPos:SetText("(" .. floor(questHistory.StartPosX) .. "," .. floor(questHistory.StartPosY) .. ")");
			if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
				PosColor = QuestGuru_Settings.Colorize.AreaNames.Color;
			else
				PosColor = { r=0, g=0, b=0 };
			end
			QuestGuru_QuestHistoryDailyStartPos:SetTextColor(PosColor.r, PosColor.g, PosColor.b);
			local tempWidth = QuestGuru_QuestHistoryDailyStartLabel:GetWidth() + QuestGuru_QuestHistoryDailyStartPos:GetWidth();
			QuestGuru_QuestHistoryDailyStartNPCName:SetWidth(285 - tempWidth);
			QuestGuru_QuestHistoryDailyStart:Show();
			QuestGuru_QuestHistoryDailyObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyStart", "BOTTOMLEFT", 0, -8);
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
			QuestGuru_QuestHistoryDailyFinishNPCName:SetText(questHistory.FinishNPCName);
			if (QuestGuru_Settings.Colorize.NPCNames.Enabled) then
				NPCColor = QuestGuru_Settings.Colorize.NPCNames.Color;
			else
				NPCColor = { r=0, g=0, b=0 };
			end
			QuestGuru_QuestHistoryDailyFinishNPCName:SetTextColor(NPCColor.r, NPCColor.g, NPCColor.b);
			QuestGuru_QuestHistoryDailyFinishPos:SetText("(" .. floor(questHistory.FinishPosX) .. "," .. floor(questHistory.FinishPosY) .. ")");
			if (QuestGuru_Settings.Colorize.AreaNames.Enabled) then
				PosColor = QuestGuru_Settings.Colorize.AreaNames.Color;
			else
				PosColor = { r=0, g=0, b=0 };
			end
			QuestGuru_QuestHistoryDailyFinishPos:SetTextColor(PosColor.r, PosColor.g, PosColor.b);
			local tempWidth = QuestGuru_QuestHistoryDailyFinishLabel:GetWidth() + QuestGuru_QuestHistoryDailyFinishPos:GetWidth();
			QuestGuru_QuestHistoryDailyFinishNPCName:SetWidth(285 - tempWidth);
			QuestGuru_QuestHistoryDailyFinish:Show();
			QuestGuru_QuestHistoryDailyObjectivesText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyFinish", "BOTTOMLEFT", 0, -8);
		else
			if (questHistory.Link) then
				local qhi, qhj, qNum = string.find(questHistory.Link, (":(%d+):"));
				if (qNum) then QuestGuru_CommSendPGMessage("020B", qNum); end
			end
		end
	end

	local questObjectives = gsub(questHistory.ObjectiveText,"<name>",QuestGuru_Player);

	questObjectives = QuestGuru_ColorizeText(questObjectives);
	QuestGuru_QuestHistoryDailyObjectivesText:SetText(questObjectives);
	QuestGuru_QuestHistoryDailyObjectivesText:Show();

	QuestGuru_QuestHistoryDailyTimerText:Hide();
	QuestGuru_QuestHistoryDailyObjective1:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectivesText", "BOTTOMLEFT", 0, -10);

	local numObjectives = questHistory.Objectives;
	local currObj = 0;

	for i=1, 10 do
		getglobal("QuestGuru_QuestHistoryDailyObjective"..i):Hide();
		getglobal("QuestGuru_QuestHistoryDailyObjectiveItem"..i):Hide();
	end

	for i=1, numObjectives, 1 do
		local text = questHistory.Objective[i].Description;
		local type = questHistory.Objective[i].Type;
		if (type ~= "item") then
			currObj = currObj + 1;
			local string = getglobal("QuestGuru_QuestHistoryDailyObjective"..currObj);
			if ( not text or strlen(text) == 0 ) then
				text = type;
			end
			string:SetTextColor(0, 0, 0);
			string:SetText(text);
			string:Show();
			QuestFrame_SetAsLastShown(string);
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
			local questItem = getglobal("QuestGuru_QuestHistoryDailyObjectiveItem"..currObjItem);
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
			QuestFrame_SetAsLastShown(questItem, QuestGuru_QuestHistoryDailySpacerFrame);
			getglobal(questItem:GetName().."Name"):SetText(name);
			SetItemButtonCount(questItem, tonumber(numNeeded));
			SetItemButtonTexture(questItem, texture);
			SetItemButtonTextureVertexColor(questItem, 1, 1, 1);
			SetItemButtonNameFrameVertexColor(questItem, 1, 1, 1);
			if ( currObjItem > 1 ) then
				if ( mod(currObjItem, 2) == 1 ) then
					questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectiveItem"..(currObjItem - 2), "BOTTOMLEFT", 0, -2);
					lastObjective = questItem;
				else
					questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectiveItem"..(currObjItem - 1), "TOPRIGHT", 1, 0);
					lastObjective = getglobal("QuestGuru_QuestHistoryDailyObjectiveItem"..(currObjItem - 1));
				end
			else
				if (currObj > 0) then
					questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjective"..currObj, "BOTTOMLEFT", 0, -5);
				else
					questItem:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectivesText", "BOTTOMLEFT", 0, -10);
				end
				lastObjective = questItem;
			end
			questItem:Show();
		end
	end

	-- If there's money required then anchor and display it
	if ( questHistory.RequiredMoney > 0 ) then
		if ( numObjectives > 0 ) then
			QuestGuru_QuestHistoryDailyRequiredMoneyText:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -4);
		else
			QuestGuru_QuestHistoryDailyRequiredMoneyText:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectivesText", "BOTTOMLEFT", 0, -10);
		end
		MoneyFrame_Update("QuestGuru_QuestHistoryDailyRequiredMoneyFrame", questHistory.RequiredMoney);
		QuestGuru_QuestHistoryDailyRequiredMoneyText:SetTextColor(0.2, 0.2, 0.2);
		SetMoneyFrameColor("QuestGuru_QuestHistoryDailyRequiredMoneyFrame", 1.0, 1.0, 1.0);
		QuestGuru_QuestHistoryDailyRequiredMoneyText:Show();
		QuestGuru_QuestHistoryDailyRequiredMoneyFrame:Show();
	else
		QuestGuru_QuestHistoryDailyRequiredMoneyText:Hide();
		QuestGuru_QuestHistoryDailyRequiredMoneyFrame:Hide();
	end

	if ( questHistory.SuggestedGroup > 0 ) then
		local suggestedGroupString = format(QUEST_SUGGESTED_GROUP_NUM, questHistory.SuggestedGroup);
		QuestGuru_QuestHistoryDailySuggestedGroupNum:SetText(suggestedGroupString);
		QuestGuru_QuestHistoryDailySuggestedGroupNum:Show();
		QuestGuru_QuestHistoryDailySuggestedGroupNum:ClearAllPoints();
		if ( questHistory.RequiredMoney > 0 ) then
			QuestGuru_QuestHistoryDailySuggestedGroupNum:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyRequiredMoneyText", "BOTTOMLEFT", 0, -4);
		elseif ( numObjectives > 0 ) then
			QuestGuru_QuestHistoryDailySuggestedGroupNum:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -4);
		else
			QuestGuru_QuestHistoryDailySuggestedGroupNum:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectivesText", "BOTTOMLEFT", 0, -10);
		end
	else
		QuestGuru_QuestHistoryDailySuggestedGroupNum:Hide();
	end

	if ( questHistory.SuggestedGroup > 0 ) then
		QuestGuru_QuestHistoryDailyDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailySuggestedGroupNum", "BOTTOMLEFT", 0, -10);
	elseif ( questHistory.RequiredMoney > 0 ) then
		QuestGuru_QuestHistoryDailyDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyRequiredMoneyText", "BOTTOMLEFT", 0, -10);
	elseif ( numObjectives > 0 ) then
		QuestGuru_QuestHistoryDailyDescriptionTitle:SetPoint("TOPLEFT", lastObjective, "BOTTOMLEFT", 0, -10);
	else
		QuestGuru_QuestHistoryDailyDescriptionTitle:SetPoint("TOPLEFT", "QuestGuru_QuestHistoryDailyObjectivesText", "BOTTOMLEFT", 0, -10);
	end
	if ( questDescription ) then
		questDescription = QuestGuru_ColorizeText(questDescription);
		QuestGuru_QuestHistoryDailyQuestDescription:SetText(questDescription);
		QuestFrame_SetAsLastShown(QuestGuru_QuestHistoryDailyQuestDescription);
	end
	local numRewards = questHistory.Rewards;
	local numChoices = questHistory.Choices;
	local money = questHistory.RewardMoney;
	local honor = questHistory.Honor;
	local talents = questHistory.Talents;
	local playerTitle = questHistory.RewardTitle;
	local XP = questHistory.XP;
	if (XP == nil) then XP = 0; end

	if ( playerTitle or (numRewards + numChoices + money + honor + talents + XP) > 0 ) then
		QuestGuru_QuestHistoryDailyRewardTitleText:Show();
		QuestFrame_SetAsLastShown(QuestGuru_QuestHistoryDailyRewardTitleText);
	else
		QuestGuru_QuestHistoryDailyRewardTitleText:Hide();
	end

	QuestGuru_QuestHistoryDailyFrameItems_Update("QuestHistoryDaily");
	if ( not doNotScroll ) then
		QuestGuru_QuestHistoryDailyDetailScrollFrameScrollBar:SetValue(0);
	end
	QuestGuru_QuestHistoryDailyDetailScrollFrame:UpdateScrollChildRect();
end

function QuestGuru_QuestHistoryDailyFrameItems_Update(questState)
	local isQuestLog = 0;
	local questHistory;
	local i, j, qH;
	
	if ( questState == "QuestHistoryDaily" ) then
		isQuestLog = 1;
		questState = "QuestGuru_QuestHistoryDaily";
	end

	local scrollOffset = FauxScrollFrame_GetOffset(QuestGuru_QuestHistoryDailyListScrollFrame);
	local qLevel = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset).Level;
	local qLink = getglobal("QuestGuru_QuestHistoryDailyTitle"..QuestGuru_currHistoryDaily - scrollOffset).Link;
	local qLinki, qLinkj, qNum = string.find(qLink, (":(%d+):"));

	questHistory = QuestGuru_HistoryDaily[qNum];

	local numQuestRewards = questHistory.Rewards;
	local numQuestChoices = questHistory.Choices;
	local numQuestSpellRewards = questHistory.SpellRewards;
	local money = questHistory.RewardMoney;
	local honor = questHistory.Honor;
	local talents = questHistory.Talents;
	local playerTitle = questHistory.RewardTitle;
	local XP = questHistory.XP;
	if (XP == nil) then XP=0; end
	local spacerFrame = QuestGuru_QuestHistoryDailySpacerFrame;

	local totalRewards = numQuestRewards + numQuestChoices + numQuestSpellRewards;
	local questItemName = questState.."Item";
	local material = QuestFrame_GetMaterial();
	local moneyFrame = getglobal(questState.."MoneyFrame");
	local honorFrame = getglobal(questState.."HonorFrame");
	local talentFrame = getglobal(questState.."TalentFrame");
	local playerTitleFrame = getglobal(questState.."PlayerTitleFrame");
	local questItemReceiveText = getglobal(questState.."ItemReceiveText")
	local anchorFrame = nil;
	
	anchorFrame = getglobal(questState.."RewardTitleText");
	if ((totalRewards == 0) and (money == 0) and (honor == 0) and (talents == 0) and (XP == 0) and (not playerTitle)) then
		anchorFrame:Hide();
	else
		anchorFrame:Show();
		QuestFrame_SetTitleTextColor(anchorFrame, material);
		QuestFrame_SetAsLastShown(anchorFrame, spacerFrame);
	end
	if ( money == 0 ) then
		moneyFrame:Hide();
	else
		anchorFrame = questItemReceiveText;
		moneyFrame:Show();
		QuestFrame_SetAsLastShown(moneyFrame, spacerFrame);
		MoneyFrame_Update(questState.."MoneyFrame", money);
	end

	if (honor == 0) then
		honorFrame:Hide();
	else
		honorFrame:Show();
		QuestHonorFrame_Update(questState.."HonorFrame", honor);
		honorFrame:ClearAllPoints();
		if (money == 0) then
			honorFrame:SetPoint("LEFT", questItemReceiveText, "RIGHT", 15, 0);
			anchorFrame = questItemReceiveText;
		else
			honorFrame:SetPoint("LEFT", moneyFrame, "RIGHT", -5, 0);
			anchorFrame = honorFrame;
		end
		QuestFrame_SetAsLastShown(honorFrame, spacerFrame);
	end

	if (talents == 0) then
		talentFrame:Hide();
	else
		if ( honor ~= 0 ) then
			talentFrame:SetPoint("TOPLEFT", honorFrame, "BOTTOMLEFT", 0, -5);
		end
		talentFrame:Show();
		anchorFrame = talentFrame;
		QuestTalentFrame_Update(questState.."TalentFrame", talents);
		QuestFrame_SetAsLastShown(talentFrame, spacerFrame);
	end

	if ( not playerTitle ) then
		playerTitleFrame:Hide();
	else
		playerTitleFrame:SetPoint("TOP", anchorFrame, "BOTTOM", 0, -5);
		playerTitleFrame:SetPoint("LEFT", questState.."ItemReceiveText", "LEFT", -3, -5);
		getglobal(questState.."PlayerTitleFrameTitle"):SetText(playerTitle);
		playerTitleFrame:Show();
		anchorFrame = playerTitleFrame;
		QuestFrame_SetAsLastShown(playerTitleFrame, spacerFrame);
	end
	
	-- Hide unused rewards
	for i = 1, 10 do
		getglobal(questItemName..i):Hide();		
	end

	local questItem, name, texture, isTradeskillSpell, isSpellLearned, quality, isUsable, numItems;
	local rewardsCount = 0;

	-- Setup choosable rewards
	QuestHistoryDailyItemHighlight:Hide();
	if ( numQuestChoices > 0 ) then
		local itemChooseText = getglobal(questState.."ItemChooseText");
		itemChooseText:Show();
		QuestFrame_SetTextColor(itemChooseText, material);
		QuestFrame_SetAsLastShown(itemChooseText, spacerFrame);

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
			QuestFrame_SetAsLastShown(questItem, spacerFrame);
			getglobal(questItemName..index.."Name"):SetText(name);
			SetItemButtonCount(questItem, numItems);
			SetItemButtonTexture(questItem, texture);
			questItem.link = questHistory.Choice[i].Link;
			if (questHistory.Choice[i].Selected) then
				QuestHistoryDailyItemHighlight:SetPoint("TOPLEFT", questItem, "TOPLEFT", -8, 7);
				QuestHistoryDailyItemHighlight:Show();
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
		QuestFrame_SetAsLastShown(learnSpellText, spacerFrame);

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
	if ( numQuestRewards > 0 or money > 0 or honor > 0 or talents > 0) then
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
		if (money ~=0 and honor ~=0) then anchorFrame = honorFrame; end
		if (talents ~= 0) then anchorFrame = talentFrame; end
		if (playerTitle) then achorFrame = playerTitleFrame; end
		questItemReceiveText:Show();
		QuestFrame_SetAsLastShown(questItemReceiveText, spacerFrame);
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
			QuestFrame_SetAsLastShown(questItem, spacerFrame);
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
			elseif (honor > 0) then
				questItem:SetPoint("TOPLEFT", questState.."HonorFrame", "BOTTOMLEFT", -3, -5);
			else
				questItem:SetPoint("TOPLEFT", questState.."ItemReceiveText", "BOTTOMLEFT", -3, -5);
			end
			rewardsCount = rewardsCount + 1;
		end
	else
		questItemReceiveText:Hide();
	end
		
	if (questHistory.XP) then
		QuestGuru_QuestHistoryDailyXPText:SetText(QG_HISTORY_EXPGAIN..questHistory.XP);
		if (rewardsCount > 0) then
			QuestGuru_QuestHistoryDailyXPText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 3, -5)
		else
			QuestGuru_QuestHistoryDailyXPText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -5)
		end
		QuestGuru_QuestHistoryDailyXPText:Show();
		anchorFrame = QuestGuru_QuestHistoryDailyXPText;
	else
		QuestGuru_QuestHistoryDailyXPText:SetText("");
		QuestGuru_QuestHistoryDailyXPText:Hide();
	end
		
	if (questHistory.FactionGain) then
		local tmp = QG_HISTORY_REPGAIN;
		for i, j in pairs (questHistory.FactionGain) do
			tmp = tmp.."\n"..i..": ";
			if (tonumber(j) > 0) then tmp = tmp.."+"; end
			tmp = tmp..j;
		end
		QuestGuru_QuestHistoryDailyRepText:SetText(tmp);
		QuestGuru_QuestHistoryDailyRepText:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -4);
		QuestGuru_QuestHistoryDailyRepText:Show();
	else
		QuestGuru_QuestHistoryDailyRepText:SetText("");
		QuestGuru_QuestHistoryDailyRepText:Hide();
	end
end

function QuestGuru_CheckHistoryDailyVersion()
	QuestGuru_HistoryDaily.Version = nil;
end