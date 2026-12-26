--[[
	ReceipeKnown v0.107.20003 Localization File
	Localization File
	French Edition
]]

if (GetLocale() == "frFR") then

--== Core Functions ==--

-- What seperates the "Recipe" title from the actual name
RecipeKnown_Recipe_Seperator = " : ";

-- Recipe Types
RECIPEKNOWN_PLANS = "Plans";
RECIPEKNOWN_PATTERN = "Patron";
RECIPEKNOWN_RECIPE = "Recette";
RECIPEKNOWN_FORMULA = "Formel";
RECIPEKNOWN_MANUAL = "Manuel";
RECIPEKNOWN_SCHEMATIC = "Schéma";
RECIPEKNOWN_DESIGN = "Dessin";

-- Profession names
RECIPEKNOWN_ALCHEMY = "Alchimie";
RECIPEKNOWN_BEASTTRAINING = "Dressage des bêtes";
RECIPEKNOWN_BLACKSMITHING = "Forge";
RECIPEKNOWN_COOKING = "Cuisine";
RECIPEKNOWN_ENCHANTING = "Enchantement";
RECIPEKNOWN_ENGINEERING = "Ingénierie";
RECIPEKNOWN_FIRSTAID = "Premiers soins";
RECIPEKNOWN_FISHING = "Pêche";
RECIPEKNOWN_HERBALISM = "Herborisme";
RECIPEKNOWN_JEWELCRAFTING = "Joaillerie";
RECIPEKNOWN_LEATHERWORKING = "Travail du cuir";
RECIPEKNOWN_MINING = "Minage";
RECIPEKNOWN_SKINNING = "Dépecage";
RECIPEKNOWN_TAILORING = "Couture";

-- Error Corrector
-- This is used in case a profession could not be identified.
RECIPEKNOWN_UNKNOWN = "INCONNU";

-- It seems that some items are listed in the skill lists as one thing, but the recipe is something else.
-- This array is put here in case items in English and German match, but they don't match in Chinese or Spanish.
-- ["Tradeskill Name"] = "Recipe Name"

RecipeKnown_Translate = {
}

--== End Core Functions ==--

end