--[[
	RecipeKnown
	v0.26
	Main LUA File
]]

RecipeKnown_Version = "0.26";

local RecipeKnown_Color1 = "|CFF5555FF";
local RecipeKnown_Color2 = "|CFF55FF55";

local Realm, Faction, CharName = tostring(GetRealmName()), UnitFactionGroup("player"), UnitName("player");
local _, ClassName = UnitClass("player");

local db_cutoff = {
	["CharData"] = "0.25 Cata 01";
	["Options"] = "0.25 Cata 01";
}

RecipeKnown_KeyRing = {};

RecipeKnown_Defaults = {
	["Options"] = {
		["Version"] = RecipeKnown_Version,
		["Toggles"] = {};
		["Colors"] = {};
	},
	["Colors"] = {
		["Known"] = {0.1,1,0.1},
		["KnownAlt"] = {0.5,0.75,0.5},
		["Learn"] = {1,1,1},
		["LearnAlt"] = {1,1,0},
		["LearnAltLater"] = {0.1,0.5,0.75},
		["NeverLearn"] = {0.35,0.35,0.35},
	},
	["Toggles"] = {
		["Known"] = 1,
		["KnownAlt"] = 1,
		["Learn"] = 1,
		["LearnAlt"] = 1,
		["LearnAltLater"] = 0,
		["NeverLearn"] = 0,
	},
}

-- Events List
local EventList = {
	-- 1-5 Detection Events
	"TRADE_SKILL_SHOW",
	"TRADE_SKILL_UPDATE",
	"PLAYER_LEVEL_UP",
	"CHAT_MSG_SYSTEM",
	"CHAT_MSG_SKILL",

	-- 6-7 Merchant Events
	"MERCHANT_SHOW",
	"MERCHANT_UPDATE",

	-- 8-11 Auction House Events
	"AUCTION_HOUSE_SHOW",
	"AUCTION_ITEM_LIST_UPDATE",
	"AUCTION_BIDDER_LIST_UPDATE",
	"AUCTION_OWNED_LIST_UPDATE",

	-- 12-14 Trading Events
	"TRADE_PLAYER_ITEM_CHANGED",
	"TRADE_TARGET_ITEM_CHANGED",
	"TRADE_CLOSED",
}

--== Common Functions ==--
function RecipeKnown_Msg(msg,channel)
	if (msg == nil) then return; end
	if channel ~= nil then
		channel = strlower(channel);
	end

	if (channel == "error") then
		DEFAULT_CHAT_FRAME:AddMessage("|cffff2020"..RECIPEKNOWN_TITLE.." "..RECIPEKNOWN_ERROR..": |r"..msg);
	else
		DEFAULT_CHAT_FRAME:AddMessage(RecipeKnown_Color1..RECIPEKNOWN_TITLE..": |r"..msg);
	end
end

function RecipeKnown_OnLoad(self)
	-- Event Registration
	self:RegisterEvent("SKILL_LINES_CHANGED");
	foreach(EventList,function(k,v) self:RegisterEvent(v); end)

	-- Slash Commands
	SLASH_RecipeKnown1 = "/recipeknown";
	SLASH_RecipeKnown2 = "/rk";
	SlashCmdList["RecipeKnown"] = RecipeKnown_commandline;
end

function RecipeKnown_OnEvent(self,event,...)
	local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10, arg11, arg12, arg13, arg14, arg15, arg16, arg17, arg18 = ...;

	--RecipeKnown_Msg("Event: "..tostring(event).."\r  arg1:"..tostring(arg1)..", arg2:"..tostring(arg2)..", arg3:"..tostring(arg3).."\r  arg4:"..tostring(arg4)..", arg5:"..tostring(arg5)..", arg6:"..tostring(arg6).."\r  arg7:"..tostring(arg7)..", arg8:"..tostring(arg8)..", arg9:"..tostring(arg9).."\r  arg10:"..tostring(arg10)..", arg11:"..tostring(arg11)..", arg12:"..tostring(arg12).."\r  arg13:"..tostring(arg13)..", arg14:"..tostring(arg14)..", arg15:"..tostring(arg15).."\r  arg16:"..tostring(arg16)..", arg17:"..tostring(arg17)..", arg18:"..tostring(arg18));

	if (event == "SKILL_LINES_CHANGED") then
		RecipeKnown_Loaded();
		self:UnregisterEvent("SKILL_LINES_CHANGED");
	elseif (event == "CHAT_MSG_SYSTEM") then
		--RecipeKnown_Msg("string:"..tostring(arg1)..", Match:"..tostring(strmatch(arg1,gsub(ERR_SPELL_UNLEARNED_S, "%%s", "%%a+"))));
		if (strmatch(arg1,gsub(ERR_LEARN_RECIPE_S, "%%s", "%%a+"))) then
			--RecipeKnown_Msg("You have Learned something!")
			if (TradeSkillFrame)and(TradeSkillFrame:IsVisible()) then
				RecipeKnown_Scanner("Recipes");
			end
		elseif (strmatch(arg1,gsub(ERR_SPELL_UNLEARNED_S, "%%s", "%%a+"))) then
			--RecipeKnown_Msg("You have Unlearned something!")
			for k,skill in pairs(RecipeKnown_Skills) do
				if (strfind(arg1,skill)) then
					RecipeKnown_UnlearnSkill(skill);
					break;
				end
			end
		end
	elseif (event == "CHAT_MSG_SKILL") then
		RecipeKnown_Scanner("ClassSkills");
	elseif (event == "TRADE_SKILL_SHOW") then
		RecipeKnown_ScanData_Build();
		RecipeKnown_Scanner("Recipes");
	elseif  (event == "TRADE_SKILL_UPDATE") then
		RecipeKnown_Scanner("Recipes");
	elseif (event == "AUCTION_HOUSE_SHOW") then
		RecipeKnown_ScanData_Build();
	elseif (event == "MERCHANT_SHOW") then
		RecipeKnown_ScanData_Build();
		RecipeKnown_ScanItems(RecipeKnown_ScanData("Merchant"));
	elseif (event == "MERCHANT_UPDATE") then
		RecipeKnown_ScanItems(RecipeKnown_ScanData("Merchant"));
	elseif (event == "AUCTION_ITEM_LIST_UPDATE") or (event == "AUCTION_BIDDER_LIST_UPDATE") or (event == "AUCTION_OWNED_LIST_UPDATE") then
		RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
	elseif (event == "PLAYER_LEVEL_UP") then
		RecipeKnown_CharData[Realm][Faction]["data"][CharName]["Level"] = tostring(arg1);
		RecipeKnown_Scanner("ClassSkills");
	elseif (event == "TRADE_PLAYER_ITEM_CHANGED") then
		RecipeKnown_ColorClean("TradePlayer", arg1);
		RecipeKnown_ScanItems(RecipeKnown_ScanData("TradePlayer"));
	elseif (event == "TRADE_TARGET_ITEM_CHANGED") then
		RecipeKnown_ColorClean("TradeTarget", arg1);
		RecipeKnown_ScanItems(RecipeKnown_ScanData("TradeTarget"));
	elseif (event == "TRADE_CLOSED") then
		for x=1,MAX_TRADE_ITEMS do
			RecipeKnown_ColorClean("TradePlayer", x);
			RecipeKnown_ColorClean("TradeTarget", x);
		end
	end
end

function RecipeKnown_Loaded()
	RecipeKnown_GenerateDatabase();
--	RecipeKnown_Database_Update();

	--== Function Hooks ==--
	-- Load AuctionUI
	local BAUI = UIParentLoadAddOn("Blizzard_AuctionUI");

	-- Merchant Window
	RecipeKnown_Orig_MerchantFrame_UpdateMerchantInfo = MerchantFrame_UpdateMerchantInfo;
	MerchantFrame_UpdateMerchantInfo = RecipeKnown_MerchantFrame_Update;

	-- Auction Browse Window
	RecipeKnown_Orig_AuctionFrameBrowse_Update = AuctionFrameBrowse_Update;
	AuctionFrameBrowse_Update = RecipeKnown_AuctionFrameBrowse_Update;

	-- Auction Bid Window
	RecipeKnown_Orig_AuctionFrameBid_Update = AuctionFrameBid_Update;
	AuctionFrameBid_Update = RecipeKnown_AuctionFrameBid_Update;

	-- Auction Owner Window
	RecipeKnown_Orig_AuctionFrameAuctions_Update = AuctionFrameAuctions_Update;
	AuctionFrameAuctions_Update = RecipeKnown_AuctionFrameAuctions_Update;

	-- Auction Tab Button
	RecipeKnown_Orig_AuctionFrameTab_OnClick = AuctionFrameTab_OnClick;
	AuctionFrameTab_OnClick = RecipeKnown_AuctionFrameTab_OnClick;

	-- Tooltips
	GameTooltip:HookScript("OnTooltipSetItem", RecipeKnown_Tooltip_Show);
	ItemRefTooltip:HookScript("OnTooltipSetItem", RecipeKnown_Tooltip_Show);
	GameTooltip:HookScript("OnTooltipCleared", RecipeKnown_Tooltip_Hide);
	ItemRefTooltip:HookScript("OnTooltipCleared", RecipeKnown_Tooltip_Hide);


--[[

	hooksecurefunc(ItemRefTooltip, "Show", RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "Show", RecipeKnown_Tooltip_Show);
	hooksecurefunc(ItemRefTooltip, "Hide", RecipeKnown_Tooltip_Hide);
	hooksecurefunc(GameTooltip, "Hide", RecipeKnown_Tooltip_Hide);

	hooksecurefunc(ItemRefTooltip, "SetHyperlink", RecipeKnown_Tooltip_SetHyperlink);
	hooksecurefunc(GameTooltip, "SetHyperlink", RecipeKnown_Tooltip_SetHyperlink);

	hooksecurefunc(GameTooltip, "SetAuctionItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetBagItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetBuybackItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetGuildBankItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetInboxItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetLootItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetLootRollItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetMerchantItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetQuestItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetQuestLogItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetSendMailItem",		RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetTradePlayerItem",	RecipeKnown_Tooltip_Show);
	hooksecurefunc(GameTooltip, "SetTradeTargetItem",	RecipeKnown_Tooltip_Show);

]]

	RecipeKnown_Scanner("ClassSkills");
	RecipeKnown_Msg("Loaded");
end

-- ItemID Function
function RecipeKnown_GetItemID(itemlink)
	if (not itemlink) or (itemlink == nil) then
		return;
	end

	-- If a number was entered, then it was an ItemID.
	if (type(itemlink) == "number") then
		return itemlink, "itemid";
	end

	local justItemId = string.gsub(itemlink,".-\124H([^\124]*)\124h.*", "%1");
	local type, itemid, enchantId, jewelId1, jewelId2, jewelId3, jewelId4, suffixId, uniqueId, linklevel = strsplit(":",justItemId);

--	RecipeKnown_Msg("IDType:"..tostring(type));

	if (type == nil) then
		type = "unknown";
	end

	if (itemid == nil) then
		RecipeKnown_Msg("Returned Unknown.","error");
		return type, "unknown";
	end

	return gsub(itemid, "\124", "\124\124"), type;
end

-- Update Windows
function RecipeKnown_UpdateWindows()
	RecipeKnown_ScanData_Build();
	if (MerchantFrame) and (MerchantFrame:IsVisible()) then
		RecipeKnown_ScanItems(RecipeKnown_ScanData("Merchant"));
	end
	if ((AuctionFrameBrowse) and (AuctionFrameBrowse:IsVisible())) or ((AuctionFrameBid) and (AuctionFrameBid:IsVisible())) or ((AuctionFrameAuctions) and (AuctionFrameAuctions:IsVisible())) then
		RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
	end
end

--== Database Updating Functions ==--
function RecipeKnown_Database_Update(isdbupdate)
	if (not isdbupdate) then
		if (not RecipeKnown_Options) or (not RecipeKnown_CharData) then
			RecipeKnown_GenerateDatabase();
			return;
		end
		if (not RecipeKnown_Options["Version"]) or (RecipeKnown_Options["Version"] <= db_cutoff["Options"]) or (RecipeKnown_Options["Version"] <= db_cutoff["CharData"]) then
			RecipeKnown_GenerateDatabase();
			return;
		end
	end


	local temp = RecipeKnown_Defaults["Options"];
	local db = RecipeKnown_Options;

	-- Update Options function
	for k,v in pairs(db) do
		if (type(temp[k])=="table") and (type(db[k]) == "table") then
			for k2,v2 in pairs(db[k]) do
				if (type(temp[k][k2])=="table") and (type(db[k][k2]) == "table") then
					for k3,v3 in pairs(db[k][k2]) do
						if (type(temp[k][k2][k3])=="table") and (type(db[k][k2][k3]) == "table") then
							for k4,v4 in pairs(db[k][k2][k3]) do
								if (type(temp[k][k2][k3][k4])=="table") and (type(db[k][k2][k3][k4]) == "table") then
									for k5,v5 in pairs(db[k][k2][k3][k4]) do
										if ((db[k][k2][k3][k4][k5]) and (v5 ~= nil)) then
											temp[k][k2][k3][k4][k5] = v5;
										end
									end
								elseif ((db[k][k2][k3][k4]) and (v4 ~= nil)) then
									temp[k][k2][k3][k4] = v4;
								end
							end
						elseif ((db[k][k2][k3]) and (v3 ~= nil)) then
							temp[k][k2][k3] = v3;
						end
					end
				elseif ((db[k][k2]) and (v2 ~= nil)) then
					temp[k][k2] = v2;
				end
			end
		elseif ((db[k]) and (v ~= nil)) then
			temp[k] = v;
		end
	end

	temp["Version"] = RecipeKnown_Version;
	RecipeKnown_Options = {};
	RecipeKnown_Options = temp;
end

function RecipeKnown_GenerateDatabase()
	local cutoff = false;
	if (RecipeKnown_Options) and (RecipeKnown_Options["Version"]) then
		if (RecipeKnown_Options["Version"] <= db_cutoff["CharData"]) then
			RecipeKnown_Msg(RECIPEKNOWN_ERROR_DATABASE_CHARDATA_OUTOFDATEANDDELETED,"error");
			RecipeKnown_CharData = nil;
			cutoff = true;
		end
		if (RecipeKnown_Options["Version"] <= db_cutoff["Options"]) then
			RecipeKnown_Msg(RECIPEKNOWN_ERROR_DATABASE_OPTIONS_OUTOFDATEANDDELETED,"error");
			RecipeKnown_Options = nil;
			cutoff = true;
		end
	end

	if (not RecipeKnown_ItemID2TsID) then
		RecipeKnown_ItemID2TsID = {};
	end

	if (not RecipeKnown_CharData) then
		RecipeKnown_CharData = {};
	end
	if (not RecipeKnown_CharData[Realm]) then
		RecipeKnown_CharData[Realm] = {};
	end
	if (not RecipeKnown_CharData[Realm][Faction]) then
		RecipeKnown_CharData[Realm][Faction] = {
			["data"] = {},
			["recipes"] = {},
		};
	end
	if (not RecipeKnown_CharData[Realm][Faction]["data"][CharName]) then
		RecipeKnown_CharData[Realm][Faction]["data"][CharName] = {
			["Level"] = UnitLevel("player"),
			["Race"] = UnitRace("player"),
			["Class"] = ClassName,
			["Professions"] = {},
		};
	end

	if (not RecipeKnown_Options) or (not RecipeKnown_Options["Version"]) then
		--RecipeKnown_Msg("Setting Options Defaults")
		RecipeKnown_Options = RecipeKnown_Defaults["Options"];
	end

	if (not RecipeKnown_Options["Toggles"]) then
		--RecipeKnown_Msg("Creating Toggles Group");
		RecipeKnown_Options["Toggles"] = {};
	end
	if (not RecipeKnown_Options["Toggles"][Realm]) then
		--RecipeKnown_Msg("Setting Toggles Realm for Realm:"..tostring(Realm))
		RecipeKnown_Options["Toggles"][Realm] = {};
	end
	if (not RecipeKnown_Options["Toggles"][Realm][CharName]) then
		--RecipeKnown_Msg("Setting Toggles Default for Char:"..tostring(CharName))
		RecipeKnown_Options["Toggles"][Realm][CharName] = RecipeKnown_Defaults["Toggles"];
	end

	if (not RecipeKnown_Options["Colors"]) then
		--RecipeKnown_Msg("Creating Colors Group");
		RecipeKnown_Options["Colors"] = {};
	end
	if (not RecipeKnown_Options["Colors"][Realm]) then
		--RecipeKnown_Msg("Setting Colors Realm for Realm:"..tostring(Realm));
		RecipeKnown_Options["Colors"][Realm] = {};
	end
	if (not RecipeKnown_Options["Colors"][Realm][CharName]) then
		--RecipeKnown_Msg("Setting Colors Default for Char:"..tostring(CharName))
		RecipeKnown_Options["Colors"][Realm][CharName] = RecipeKnown_Defaults["Colors"];
	end

	if (cutoff == false) and (RecipeKnown_Options["Version"] <= RecipeKnown_Version) then
		RecipeKnown_Database_Update(1);
	end
end

function RecipeKnown_commandline(cmd)
	cmd = strlower(cmd);

--	RecipeKnown_Msg("Currently no commandline options available.")

	if (cmd == "a") then
		RecipeKnown_Timer("Test", 0.1, function() RecipeKnown_Msg("Timer 0.1") end);
		RecipeKnown_Timer("Test", 0.5, function() RecipeKnown_Msg("Timer 0.5") end)
		RecipeKnown_Timer("Test", 1, function() RecipeKnown_Msg("Timer 1") end)
		RecipeKnown_Timer("Test", 2, function() RecipeKnown_Msg("Timer 2") end)
	elseif (cmd == "b") then
		local profarray = { GetProfessions() };
		for k, profID in pairs(profarray) do
			local name, icon, skillLevel, maxSkillLevel, return5, return6, return7, r8, r9 = GetProfessionInfo(profID)
			RecipeKnown_Msg(format("ProfInfo: ID: %s, name: %s, R5: %s, R6: %s, R7: %s, R8: %s, R9: %s", tostring(profID), tostring(name), tostring(return5), tostring(return6), tostring(return7), tostring(r8), tostring(r9)));
		end
	elseif (cmd == "c") then
		RecipeKnown_Msg(BuildColoredListString(GetTradeSkillTools(11)));
	else
		RecipeKnown_Msg("Command Not Found");
	end

end

function RecipeKnown_UnlearnSkill(skill)
	-- RecipeKnown_Msg("Killing Skill:"..skill);
	RecipeKnown_GenerateDatabase();

	local db = RecipeKnown_CharData[Realm][Faction]["recipes"];
	local temp, jobtemp = {}, {};
	local jobcount, tooncount = 0,0;

	if (not db[skill]) then
		--RecipeKnown_Msg("Skill not found. Killing...")
		return;
	end 

	for job,v in pairs(db) do
		if (skill == job) then
			for toon, v2 in pairs(db[job]) do
				if (toon ~= CharName) then
					tooncount = tooncount + 1;
					temp[toon] = v2;
				end
			end
		else
			jobtemp[job] = v;
			jobcount = jobcount + 1;
		end
	end

	if (jobcount == 0) then
		RecipeKnown_CharData[Realm][Faction]["recipes"] = {};
	elseif (tooncount == 0) then
		RecipeKnown_CharData[Realm][Faction]["recipes"] = jobtemp;
	else
		RecipeKnown_CharData[Realm][Faction]["recipes"][skill] = temp;
	end
	RecipeKnown_CharData[Realm][Faction]["data"][CharName]["Professions"] = {};

	-- RecipeKnown_Msg("Done! ["..skill.."]="..tostring(RecipeKnown_CharData[Realm][Faction][skill][CharName]));
end


-- Timer function
function RecipeKnown_Timer(name,targettime,functiontodo, ...)
	local framename = "RecipeKnownTimerFrame"..name;
	if getglobal(framename) and (getglobal(framename):GetScript("OnUpdate") ~= nil) then
		return;
	end

	--ChatFrame1:AddMessage("Target Time:"..targettime);

	local funcvar1, funcvar2, funcvar3, funcvar4 = ...;

	local frame = CreateFrame("Frame", framename);
	
	local totalElapsed = 0.0;
	local tickcount = 0;

	local function RecipeKnownTimer_onUpdate(self, elapsed)
		totalElapsed = totalElapsed + elapsed;
		if (totalElapsed < 0.1) then return; end
		totalElapsed = totalElapsed - floor(totalElapsed);
		tickcount = tickcount + 0.1;

		if (tickcount == targettime) or (tickcount == 30) then
			local result = functiontodo(funcvar1, funcvar2, funcvar3, funcvar4);
			frame:SetScript("OnUpdate", nil);
			return result;
		end
		-- Enable for timing debugging
		--ChatFrame1:AddMessage("tick... "..tickcount..", Elapsed:"..totalElapsed);
	end
	frame:SetScript("OnUpdate", RecipeKnownTimer_onUpdate);
	frame:Show();
end


--== Hook Functions ==--
-- Merchant Updater
function RecipeKnown_MerchantFrame_Update()
	RecipeKnown_Orig_MerchantFrame_UpdateMerchantInfo();
	RecipeKnown_ScanItems(RecipeKnown_ScanData("Merchant"));
end

-- Auction Browse Updated
function RecipeKnown_AuctionFrameBrowse_Update()
	--RecipeKnown_Msg("Running Auction Update Function");
	RecipeKnown_Orig_AuctionFrameBrowse_Update();
	RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
end

-- Auction Bid Updated
function RecipeKnown_AuctionFrameBid_Update()
	--RecipeKnown_Msg("Running Auction Update Function");
	RecipeKnown_Orig_AuctionFrameBid_Update();
	RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
end

-- Auction Owner Updated
function RecipeKnown_AuctionFrameAuctions_Update()
	--RecipeKnown_Msg("Running Auction Update Function");
	RecipeKnown_Orig_AuctionFrameAuctions_Update();
	RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
end

-- Auction Tab Change
function RecipeKnown_AuctionFrameTab_OnClick(self, index)
	RecipeKnown_Orig_AuctionFrameTab_OnClick(self, index);

	RecipeKnown_ScanItems(RecipeKnown_ScanData("Auction"));
end