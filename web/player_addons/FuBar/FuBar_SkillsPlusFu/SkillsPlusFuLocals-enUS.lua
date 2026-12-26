-- binding labels
BINDING_HEADER_SKILLSPLUSHEADER = "SkillsPlusFu"
BINDING_NAME_SKILLSPLUSNAME     = "Use the selected skill."

-- constants
COOLDOWN_TIMER_FREQUENCY =  30     -- update interval
COOLDOWN_NOTIFYTIME      = 300     -- warning when ready in less than five minutes
 
local AceLocale = AceLibrary("AceLocale-2.2"):new("SkillsPlusFu")

AceLocale:RegisterTranslations("enUS", function() 
    return {
        -- general labels
        ["NAME"] = "FuBar - SkillsPlusFu",
        ["DESCRIPTION"] = "Show and access skills, also shows cooldowns.",
        ["CMD_OPTIONS"] = {"/spfu", "/skillsplusfu"},
        
        ["SP_FACTION"] = "Faction",
        ["SP_FACTION_ALLIANCE"] = "Alliance",
        ["SP_FACTION_HORDE"] = "Horde",
        
        ["TOOLTIP_HINT"] = "|cffeda55fClick|r to access the named skill.\n|cffeda55fRight-click|r to select a skill.",

        ["FUBAR_LABEL"] = "Skills",
        
        -- skill labels
        ["CATEGORY_LANGUAGES"] = "Languages",
        ["CATEGORY_WEAPON_SKILLS"] = "Weapon Skills",
        
        -- menu labels
        ["MENU_SHOW_BOOLEAN_SKILLS"] = "Show boolean skills",
        ["MENU_SHOW_LANGUAGE_SKILLS"] = "Show languages",
        ["MENU_SHOW_WEAPON_SKILLS"] = "Show weapon skills",
        ["MENU_SHOW_OTHER_TOON_SKILLS"] = "Show other player skills",
        ["MENU_HIDE_TOON"] = "Hide all",        
        ["MENU_SHOW_SKILL_LABEL"] = "Show skill label",
        ["MENU_SHOW_CROSS_FACTION_SKILLS"] = "Show cross faction skills",
        ["MENU_PURGE_CHARACTER"] = "Purge character",
        ["MENU_SHOW_TOON_NAMES"] = "Show player names",
        ["MENU_SHOW_NOTIFICATION"]  = "Show cooldown notification",
        ["MENU_CLEAR_COOLDOWN_DATA"] = "Clear current cooldown data",
        ["MENU_HIDE_COOLDOWN_FOR"] = "Hide cooldown data for",

        -- cooldown labels
        ["COOLDOWN_IS_READY"] = "|cff00FF00Cooldown:|r %s for %s: %s is ready.",
        ["COOLDOWN_WILL_BE_READY"] = "|cff00FF00Cooldown:|r %s for %s: %s will be ready in less than five minutes.",

        ["COOLDOWN_CATEGORY"] = "Cooldown",
        ["COOLDOWN_READY"] = "Ready!",

        ["COOLDOWN_ELUNES_LANTERN"] = "Elune\'s Lantern",
        ["COOLDOWN_ELUNE_STONE"] = "Elune Stone",
        ["COOLDOWN_REFINED_SALT"] = "Refined Deeprock Salt",
        ["COOLDOWN_SALT_SHAKER"] = "Salt Shaker",
        ["COOLDOWN_SNOWMASTER"] = "SnowMaster 9000",
        ["COOLDOWN_SNOWBALL"] = "Snowball",
		["COOLDOWN_ENCHANTING"] = "Enchanting Transmute",
        ["COOLDOWN_TRANSMUTE_MATCH"] = "Transmute",
        ["COOLDOWN_TRANSMUTES"] = "Transmutes",
        ["COOLDOWN_CREATE_ITEM"] = "You create",

        ["COOLDOWN_TIME_FORMAT"] = "%dD %02d:%02d",
     }

end)