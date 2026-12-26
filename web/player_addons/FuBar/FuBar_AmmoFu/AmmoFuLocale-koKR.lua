local L = AceLibrary("AceLocale-2.2"):new("FuBar_AmmoFu")

L:RegisterTranslations("koKR", function() return {
	["Show as percentage"] = "백분률로 표시",
	["Toggle to show remaining ammunition as a percentage"] = "남은 투사체의 양을 백분률로 표시 기능 토글",
	["Soul Bag"] = "영혼의 가방",
	["Ammo Pouch"] = "탄약통",
	["Quiver"] = "화살통",
	["Thrown"] = "투척 무기",
	["Click to open your shard bag"] = "클릭하면 영혼의 조각 가방을 엽니다",
	["Click to open your ammunition bag"] = "클릭하면 투사체 가방을 엽니다",
	
	["AceConsole-Commands"] = { "/ammofu", "/amfu" },
} end)