--[[
	RecipeKnown Color Gnomes functions
	v0.26
]]

local backgrounds = {
	["NameFrame"] = {0.5,0.5,0.5},
}

local Realm, Faction, CharName = GetRealmName(), UnitFactionGroup("player"), UnitName("player");
local nodata = false;
local ItemColorData = {};

function RecipeKnown_ColorBox(itemid,colordata,bg,type)
	--RecipeKnown_Msg("Building Color data");
	local color = {1,1,1};
	local player = UnitName("player");
	local need = false;

	-- Recipes
	if (type == "Recipe") then
		local tooncount, ckcount, dkcount = 0, 0, 0;
		local iname, link = GetItemInfo(itemid);
		local job, reqskill = RecipeKnown_Tooltip_GetJob(link);
		local db1 = RecipeKnown_CharData[Realm][Faction]["recipes"];
		local hasskill = false;

		local tsid = RecipeKnown_Link2TsID(itemid);
			
		--RecipeKnown_Msg("ID Conversion successfully passed. Current TSID:"..tostring(tsid));

		
		if (tsid ~= nil) then
			if (db1[job]) and (db1[job][player]) and (db1[job][player]["recipes"][tostring(tsid)]) then
				--RecipeKnown_Msg("ColorBox TSID exists!")
				hasskill = true;
			end
		end

		--RecipeKnown_Msg("hasskill:"..tostring(hasskill))
		--RecipeKnown_Msg("ItemColorData:"..tostring(ItemColorData[tostring(itemid)]));

		RecipeKnown_BuildItemColorData(link);

		if (not ItemColorData[tostring(itemid)]) then
			--RecipeKnown_Msg("Color Data Trouble with itemid:"..tostring(itemid)..", name:"..tostring(iname));
			ckcount = 0;
			dkcount = 0;
		else
			ckcount = tonumber(ItemColorData[tostring(itemid)]["CanKnow"]);
			dkcount = tonumber(ItemColorData[tostring(itemid)]["DontKnow"]);
		end

		for toon,skill in pairs(colordata) do
			tooncount = tooncount + 1;
		end

--[[
New Method:

If I can learn it: (Selfish+)
	Color White
elseif an alt can learn it: (Simple+)
	color yellow
elseif Alts Can eventually know it: (Advanced)
	Color Blue
elseif I know it: (Selfish+)
	Color Green
elseif all available Alts Know it: (Simple+)
	Color Light Green
elseif no one can learn it: (Advanced)
	Color Grey
end
]]

		if (db1[job]) and (db1[job][player]) and (tonumber(db1[job][player]["data"]["current"]) >= tonumber(reqskill)) and (hasskill == false) then
			--RecipeKnown_Msg("I can Learn it")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["Learn"];
			need = true;
		elseif (ckcount > 0) then
			--RecipeKnown_Msg("Alt can Learn it")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["LearnAlt"];
		elseif (dkcount > 0) then
			--RecipeKnown_Msg("An Alt will one day know it")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["LearnAltLater"];
		elseif (hasskill == true) then
			--RecipeKnown_Msg("I Know it")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["Known"];
		elseif (tooncount >= 1) then
			--RecipeKnown_Msg("Alts Know it")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["KnownAlt"];
		elseif (not db1[job]) then
			RecipeKnown_Msg("No one can Know it.")
			color = RecipeKnown_Options["Colors"][Realm][CharName]["NeverLearn"];
			nodata = true;
		end
	end

	-- Keys
	if (type == "Key") then
		for k,id in pairs(RecipeKnown_KeyRing) do
			if (id == itemid) then
				color = RecipeKnown_Options["Colors"][Realm][CharName]["Known"];
				break;
			end
		end
	end

	-- Done Last so it won't get over-written;
	if (need == true) and (bg ~= nil) then
		--RecipeKnown_Msg("Returning Background");
		return bg[1], bg[2], bg[3];
	end

	return color[1], color[2], color[3];
end

function RecipeKnown_ColorGnomes(info, colorlist, colordata, type)
	--RecipeKnown_Msg("Running Color Gnomes!");

	for slot,itemid in pairs(colorlist) do
		local trueslot = slot;
		while (trueslot > info["perpage"]) do
			trueslot = trueslot - info["perpage"];
		end

		for k,layer in pairs(info["colorlist"]) do
			local bg = nil;
			--RecipeKnown_Msg("Trying to find:"..info["itemname"]..trueslot..layer.." for item slot:"..slot)
			local thisitem = getglobal(info["itemname"]..trueslot..layer);
			if (thisitem ~= nil) then
				local bg = nil;
				if backgrounds[layer] then
					bg = backgrounds[layer];
				end
				--RecipeKnown_Msg("Found! Coloring...")
				thisitem:SetVertexColor(RecipeKnown_ColorBox(itemid,colordata[slot]["toons"],bg,type));
				if (nodata == true) then
					SetDesaturation(thisitem, 1);
				end
			end
		end
	end
end

function RecipeKnown_ColorClean(ScanType, slot)
	local info = RecipeKnown_ScanData(ScanType);

	local trueslot = slot;
	while (trueslot > info["perpage"]) do
		trueslot = trueslot - info["perpage"];
	end
	
	for k2,layer in pairs(info["colorlist"]) do
		local thisitem = getglobal(info["itemname"]..trueslot..layer);

		thisitem:SetVertexColor(1,1,1);
	end
end

function RecipeKnown_BuildItemColorData(link)
	if (link == nil) then return; end
	local _,link,_,_,_,itype = GetItemInfo(link);
	local id = RecipeKnown_GetItemID(link);

	-- RecipeKnown_Msg("Build ID:"..tostring(id));

	if (not id) or (itype ~= RECIPEKNOWN_ITEMTYPE_RECIPE) then return; end

	if (not ItemColorData[id]) then
		-- RecipeKnown_Msg("Building item data for:"..link)
		local _, _, _, k, ck, dk = RecipeKnown_Tooltip_GetInfo(link);

		ItemColorData[id] = {
			["Known"] = tonumber(k) or 0,
			["CanKnow"] = tonumber(ck) or 0,
			["DontKnow"] = tonumber(dk) or 0,
		}
	end

	-- RecipeKnown_Msg("Build Result:"..tostring(ItemColorData[id]["CanKnow"]));
end