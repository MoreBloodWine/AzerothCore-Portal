--[[
	ReceipeKnown v0.107.20200 Localization File
		(Partial v0.112 support)
	Localization File
	German Edition
]]

if (GetLocale() == "deDE") then

-- What seperates the "Recipe" title from the actual name
RecipeKnown_Recipe_Seperator = ": ";
RECIPEKNOWN_GRIM_SEPERATOR = " de[rs]+ ";
RECIPEKNOWN_GRIM_RANK = "Rang";

-- Recipe Types
RECIPEKNOWN_PLANS = "Pläne";
RECIPEKNOWN_PATTERN = "Muster";
RECIPEKNOWN_RECIPE = "Rezept";
RECIPEKNOWN_FORMULA = "Formel";
RECIPEKNOWN_MANUAL = "Handbuch";
RECIPEKNOWN_SCHEMATIC = "Bauplan";
RECIPEKNOWN_DESIGN = "Vorlage";
RECIPEKNOWN_GRIMOIRE = "Zauberfoliant";

-- Profession names
RECIPEKNOWN_ALCHEMY = "Alchimie";
RECIPEKNOWN_BEASTTRAINING = "Wildtierausbildung";
RECIPEKNOWN_BLACKSMITHING = "Schmiedekunst";
RECIPEKNOWN_COOKING = "Kochkunst";
RECIPEKNOWN_ENCHANTING = "Verzauberkunst";
RECIPEKNOWN_ENGINEERING = "Ingenieurskunst";
RECIPEKNOWN_FIRSTAID = "Erste Hilfe";
RECIPEKNOWN_FISHING = "Angeln";
RECIPEKNOWN_HERBALISM = "Kräuterkunde";
RECIPEKNOWN_JEWELCRAFTING = "Juwelenschleifen";
RECIPEKNOWN_LEATHERWORKING = "Lederverarbeitung";
RECIPEKNOWN_MINING = "Bergbau";
RECIPEKNOWN_SKINNING = "Kürschnerei";
RECIPEKNOWN_TAILORING = "Schneiderei";

-- Error Corrector
-- This is used in case a profession could not be identified.
RECIPEKNOWN_UNKNOWN = "UNBEKANNT";


-- It seems that some items are listed in the skill lists as one thing, but the recipe is something else.
-- This array is put here in case items in English and German match, but they don't match in Chinese or Spanish.
-- ["Tradeskill Name"] = "Recipe Name"

RecipeKnown_Translate = {
	["Alarm-O-Bot"] = "Gnomischer Alarm-O-Bot",
	["Rotes Festtagskleid"] = "Festtagskleid",
	["Festlicher roter Hosenanzug"] = "Festtagsanzug",
	["Transmutieren Feuer zu Erde"] ="Feuer zu Erde transmutieren",
	["Transmutieren Leben zu Erde"] ="Leben zu Erde transmutieren",
	["Transmutieren Untod zu Wasser"] ="Untod zu Wasser transmutieren",
	["Transmutieren Erde zu Leben"] ="Erde zu Leben transmutieren",
	["Transmutieren Erde zu Wasser"] ="Erde zu Wasser transmutieren",
	["Transmutieren Wasser zu Luft"] ="Wasser zu Luft transmutieren",
	["Transmutieren Wasser zu Untod"] ="Wasser zu Untod transmutieren",
	["Transmutieren Luft zu Feuer"] ="Luft zu Feuer transmutieren",
	["Transmutieren Mithril in Echtsilber"] ="Mithril in Echtsilber transmutieren",
	["Transmutieren Eisen in Gold"] ="Eisen in Gold transmutieren",
	["Transmutieren Arkanit"] ="Arkanit transmutieren",
	["Gr\195\188nes Festtagsshemd"] ="Gr\195\188nes Festtagshemd",
	["Waffe - Unheilige Waffe"] = "Waffe - Unheilige",
}

end