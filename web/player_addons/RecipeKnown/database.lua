--[[
	RecipeKnown Database
	v0.26
]]

-- Used to force conversion of items that are stubborn about coloring. Also used for items which have mis-matched names.
RecipeKnown_List_ItemEnch = {
	-- Recipe ItemID = EnchantID
	-- Sorted by Job, then by EnchantID

	-- Alchemy
	[2555] = 2335,		-- Swiftness Potion
	[3832] = 3453,		-- Elixir of Detect Lesser Invisibiliy
	[5640] = 6617,		-- Rage Potion
	[9294] = 11458,		-- Wildvine Potion
	[9304] = 11479,		-- Transmute: Iron to Gold
	[9305] = 11480,		-- Transmute: Mithril to Truesilver
	[12958] = 17187,	-- Transmute: Arcanite
	[13482] = 17559,	-- Transmute: Air to Fire
	[13484] = 17561,	-- Transmute: Earth to Water
	[13485] = 17562,	-- Transmute: Water to Air
	[13486] = 17563,	-- Transmute: Undeath to Water
	[13487] = 17564,	-- Transmute: Water to Undeath
	[13488] = 17565,	-- Transmute: Life to Earth
	[13489] = 17566,	-- Transmute: Earth to Life
	[20761] = 25146,	-- Transmute: Elemental Fire
	[22913] = 28564,	-- Haste Potion (BoE version)
	[22915] = 28566,	-- Transmute: Primal Air to Fire
	[22916] = 28567,	-- Transmute: Primal Earth to Water
	[22917] = 28568,	-- Transmute: Primal Fire to Earth (Horde Version)
	[22918] = 28569,	-- Transmute: Primal Water to Air
	[23574] = 29688,	-- Transmute: Primal Might
	[25869] = 32765,	-- Transmute: Earthstorm Diamond
	[25870] = 32766,	-- Transmute: Skyfire Diamond (Alliance Edition)
	[29232] = 32766,	-- Transmute: Skyfire Diamond (Horde Edition)
	[30443] = 28568,	-- Transmute: Primal Fire to Earth (Alliance Version)
	[35295] = 28564,	-- Haste Potion (Kael'thas Sunstrider Edition)

	-- Blacksmithing
	[3609] = 3321,		-- Copper Chain Vest

	-- Cooking
	[6039] = 7213,		-- Giant Clam Scorcho
	[17062] = 20916,	-- Mithril Head Trout
	[17200] = 21143,	-- Gingerbread Cookie
	[27688] = 33284,	-- Ravager Dog

	-- Enchanting
	[11081] = 13464,	-- Enchant Shield - Lesser Protection
	[16223] = 20029,	-- Enchant Weapon - Icy Chill
	[16248] = 20033,	-- Enchant Weapon - Unholy
	[16255] = 20035,	-- Enchant 2H Weapon - Major Spirit
	[19447] = 23802,	-- Enchant Bracer - Healing Power
	[22531] = 27911,	-- Enchant Bracer - Superior Healing (Alliance Version)
	[24000] = 27911,	-- Enchant Bracer - Superior Healing (Horde Version)
	[44498] = 60767,	-- Enchant Bracers - Superior Spellpower
	[44944] = 62256,	-- Enchant Bracers - Major Stamina

	-- Engineering
	[4408] = 3928,		-- Mechanical Squirrel
	[17720]	= 21940,	-- Snowmaster 9000
	[18654] = 23096,	-- Gnomish Alarm-O-Bot
	[35186] = 46111,	-- Annihilator Holo-Gogs

	-- Inscription
	[46108] = 64051,	-- Rituals of the New Moon
	[50166] = 71101,	-- Glyph of Eternal Water
	[50167] = 71015,	-- Glyph of Rapid Rejuvenation
	[50168] = 71102,	-- Glyph of Quick Decay

	-- Leatherworking
	[4300] = 3777,		-- Guardian Leather Bracers
	[7288] = 9064,		-- Rugged Leather Pants
	[14635] = 3778,		-- Gem-studded Leather Belt
	[15724] = 19048,	-- Heavy Scorpid Bracers
	[15728] = 19052,	-- Wicked Leather Bracers
	[15732] = 19059,	-- Volcanic Leggings
	[15738] = 19064,	-- Heavy Scorpid Gauntlets
	[15748] = 19075,	-- Heavy Scorpid Leggings
	[15752] = 19078,	-- Living Leggings
	[15762] = 19088,	-- Heavy Scorpid Helm
	[17722] = 21943,	-- Gloves of the Greatfather
	[29214] = 32499,	-- Felstalker Bracer
	[29720] = 35555,	-- Clefthide Leg Armor
	[44534] = 60732,	-- Swiftarrow Gauntlets

	-- Jewelcrafting
	[21941] = 26875,	-- Figurine - Black Pearl Panther
	[35202] = 46126,	-- Amulet of Flowing Life
	[41708] = 55396,	-- Insightful Earthsiege Diamond
	[41782] = 54004,	-- Shining Forest Emerald
	[41788] = 55405,	-- Beaming Earthsiege Diamond
	[42315] = 56089,	-- Thick Dragon's Eye
	[42650] = 56498,	-- Titanium Spellshock Ring

	-- Tailoring
	[5771] = 6686,		-- Red Linen Bag
	[14630] = 3857,		-- Enchanter's Cowl
	[21722] = 26403,	-- Festival Dress
	[21723]	= 26407,	-- Festive Red Pant Suit

	-- Unsorted
	-- Gathered by RK's Database Generator
	[15752] = 19078,
	[23816] = 30348,
	[20758] = 25124,
	[30483] = 36686,
	[17724] = 21945,
	[41581] = 53954,
	[42651] = 56499,
	[12231] = 15861,
	[12239] = 15906,
	[21916] = 26760,
	[21948] = 26897,
	[46931] = 66504,
	[46947] = 66566,
	[30156] = 36210,
	[13309] = 3939,
	[5642] = 6624,
	[44472] = 47898,
	[44488] = 47899,
	[44536] = 60735,
	[27689] = 33285,
	[10311] = 12064,
	[10315] = 12078,
	[9301] = 11476,
	[3611] = 3334,
	[41726] = 53974,
	[6716] = 8339,
	[46916] = 66446,
	[13940] = 18239,
	[13948] = 18246,
	[14467] = 18404,
	[14471] = 18408,
	[44489] = 60692,
	[23817] = 30349,
	[14483] = 18419,
	[44537] = 60737,
	[17709] = 21923,
	[17725] = 21931,
	[34413] = 45022,
	[16048] = 19796,
	[8387] = 10531,
	[21358] = 26085,
	[20855] = 25323,
	[22907] = 28555,
	[21893] = 26749,
	[21901] = 26778,
	[21917] = 26762,
	[7289] = 9070,
	[21949] = 26900,
	[6271] = 7629,
	[6275] = 7643,
	[20975] = 25619,
	[5772] = 6688,
	[44490] = 60763,
	[5786] = 6702,
	[27690] = 33286,
	[41568] = 53921,
	[20576] = 24940,
	[35564] = 46684,
	[11098] = 13522,
	[6325] = 7751,
	[3678] = 3370,
	[3679] = 3371,
	[3680] = 3372,
	[10607] = 12617,
	[4293] = 3762,
	[18652] = 23077,
	[15733] = 19060,
	[15737] = 19063,
	[15741] = 19067,
	[38327] = 50644,
	[6349] = 7793,
	[23810] = 30337,
	[20752] = 25125,
	[15761] = 19087,
	[11166] = 13698,
	[6369] = 7828,
	[12228] = 15855,
	[12232] = 15863,
	[6892] = 8607,
	[12240] = 15910,
	[41697] = 53998,
	[4345] = 3847,
	[4349] = 3851,
	[21942] = 26878,
	[44859] = 62051,
	[4355] = 3862,
	[6401] = 3870,
	[2697] = 2542,
	[38328] = 50647,
	[2699] = 2547,
	[2700] = 2548,
	[2701] = 2549,
	[44524] = 60720,
	[12839] = 56478,
	[27699] = 33295,
	[7453] = 9208,
	[10300] = 12056,
	[10312] = 12066,
	[18046] = 22480,
	[10320] = 12084,
	[28282] = 34009,
	[35566] = 46688,
	[4409] = 3933,
	[13941] = 18241,
	[13945] = 18243,
	[13949] = 18247,
	[6475] = 7954,
	[23803] = 30316,
	[14476] = 18412,
	[20753] = 25126,
	[5972] = 7133,
	[44541] = 60748,
	[13478] = 17554,
	[13490] = 17570,
	[16053] = 19825,
	[8400] = 10564,
	[21895] = 26751,
	[21911] = 26755,
	[21919] = 26763,
	[41747] = 53963,
	[44861] = 62045,
	[46921] = 66451,
	[46937] = 66556,
	[7561] = 9273,
	[18949] = 23399,
	[37340] = 44588,
	[37915] = 49677,
	[27692] = 33288,
	[27700] = 33296,
	[6056] = 7258,
	[25720] = 32455,
	[16221] = 20026,
	[44862] = 62044,
	[7613] = 3772,
	[15734] = 19061,
	[16249] = 20036,
	[15746] = 19073,
	[10644] = 11456,
	[17201] = 21144,
	[22902] = 28549,
	[21896] = 26773,
	[41701] = 53967,
	[10728] = 3873,
	[4609] = 4094,
	[46939] = 66558,
	[6663] = 8240,
	[44496] = 59619,
	[18487] = 22902,
	[18519] = 22928,
	[22647] = 28267,
	[45774] = 63924,
	[41718] = 53946,
	[47022] = 66586,
	[46950] = 66569,
	[46948] = 66567,
	[3681] = 3373,
	[46924] = 66497,
	[18647] = 23066,
	[13942] = 18240,
	[13946] = 18244,
	[21737] = 26443,
	[46935] = 66554,
	[14469] = 18406,
	[23805] = 30318,
	[46934] = 66553,
	[46917] = 66447,
	[46919] = 66449,
	[15727] = 19051,
	[46897] = 66338,
	[11150] = 13612,
	[42138] = 53952,
	[21945] = 26887,
	[16046] = 19814,
	[13495] = 17575,
	[16054] = 19830,
	[41698] = 53997,
	[8397] = 10533,
	[8401] = 10568,
	[41705] = 55384,
	[21897] = 26774,
	[41703] = 53971,
	[41719] = 53948,
	[41687] = 53991,
	[41686] = 53984,
	[16220] = 20024,
	[7290] = 9072,
	[6270] = 7630,
	[42653] = 56501,
	[6274] = 7639,
	[42649] = 56497,
	[16767] = 20626,
	[20971] = 25612,
	[2889] = 2795,
	[21918] = 26761,
	[34262] = 44953,
	[44858] = 62049,
	[43318] = 58148,
	[44530] = 60728,
	[37349] = 44631,
	[5787] = 6703,
	[5789] = 6705,
	[42298] = 56049,
	[2598] = 2389,
	[41576] = 53830,
	[44495] = 59625,
	[5974] = 7153,
	[21099] = 25704,
	[44491] = 47901,
	[44494] = 44576,
	[728] = 2543,
	[44487] = 60714,
	[32381] = 39895,
	[10325] = 12091,
	[6326] = 7752,
	[6328] = 7753,
	[44483] = 60691,
	[41784] = 53962,
	[42311] = 56086,
	[4292] = 3758,
	[4294] = 3767,
	[7362] = 9147,
	[21219] = 25954,
	[2409] = 2169,
	[15743] = 19070,
	[15747] = 19074,
	[11152] = 13620,
	[15755] = 19081,
	[18731] = 23190,
	[37347] = 44591,
	[18648] = 23068,
	[17722] = 21943,
	[15779] = 19104,
	[44471] = 47672,
	[6368] = 7827,
	[22307] = 27658,
	[42188] = 56011,
	[15739] = 19065,
	[12226] = 15935,
	[6342] = 7443,
	[7364] = 9149,
	[13491] = 17571,
	[41689] = 53983,
	[10713] = 12895,
	[3683] = 3377,
	[4346] = 3844,
	[2407] = 2163,
	[9294] = 11458,
	[13288] = 4097,
	[46911] = 66441,
	[21892] = 26747,
	[21947] = 26896,
	[6329] = 7754,
	[14627] = 3869,
	[7114] = 3854,
	[47007] = 66574,
	[18656] = 23080,
	[44484] = 44575,
	[7363] = 9148,
	[5788] = 6704,
	[44532] = 60730,
	[45059] = 62948,
	[21547] = 26277,
	[41574] = 53869,
	[27695] = 33291,
	[16055] = 19831,
	[2406] = 2158,
	[41578] = 53949,
	[10302] = 12060,
	[3393] = 3172,
	[42648] = 56496,
	[10314] = 12075,
	[9296] = 11466,
	[42185] = 56006,
	[8399] = 10554,
	[5489] = 6419,
	[41722] = 53993,
	[4410] = 3940,
	[4412] = 3954,
	[4414] = 3960,
	[4416] = 3968,
	[6474] = 7953,
	[6476] = 7955,
	[13939] = 18238,
	[13943] = 18242,
	[13947] = 18245,
	[44533] = 60731,
	[24302] = 31442,
	[23799] = 30313,
	[44485] = 44625,
	[23815] = 30347,
	[14482] = 18418,
	[5973] = 7149,
	[14490] = 18434,
	[6377] = 7867,
	[16044] = 19793,
	[27694] = 33290,
	[27696] = 33292,
	[8395] = 10525,
	[41579] = 53961,
	[34319] = 44958,
	[8390] = 10562,
	[14526] = 18560,
	[8398] = 10542,
	[8402] = 10570,
	[14499] = 18445,
	[10317] = 12080,
	[41707] = 55407,
	[21915] = 26759,
	[4299] = 3773,
	[2698] = 2545,
	[21957] = 26915,
	[41787] = 55395,
	[22901] = 28546,
	[21738] = 26442,
	[16111] = 15915,
	[13499] = 17578,
	[16110] = 15933,
	[20973] = 25617,
	[7560] = 9269,
	[5485] = 6415,
	[44486] = 60707,
	[24316] = 31373,
	[4296] = 3769,
	[3610] = 3325,
	[3872] = 3507,
	[44510] = 50971,
	[41720] = 53957,
	[2601] = 2403,
	[3830] = 3450,
	[21943] = 26881,
	[21944] = 26882,
	[11163] = 13646,
	[27684] = 33279,
	[12836] = 64729,
	[3682] = 3376,
	[6057] = 7259,
	[18239] = 22711,
	[10602] = 12597,
	[21898] = 26775,
	[16243] = 20051,
	[41777] = 53976,
	[27697] = 33293,
	[14512] = 18456,
	[14639] = 3952,
	[2408] = 2164,
	[6344] = 7766,
	[10609] = 12624,
	[16218] = 20009,
	[6346] = 7776,
	[16251] = 20011,
	[7449] = 9195,
	[7087] = 8789,
	[16254] = 20032,
	[4624] = 4942,
	[4348] = 3868,
	[16224] = 20015,
	[9298] = 11472,
	[41785] = 53964,
	[20856] = 25320,
	[14513] = 18457,
	[3734] = 3397,
	[10606] = 12616,
	[41780] = 53977,
	[22562] = 28016,
	[6272] = 7633,
	[22563] = 28019,
	[41786] = 55390,
	[21899] = 26776,
	[22729] = 28327,
	[15759] = 19085,
	[10604] = 12614,
	[11203] = 13841,
	[16049] = 19799,
	[13311] = 3969,
	[10603] = 12607,
	[23814] = 30344,
	[28271] = 33994,
	[25735] = 32495,
	[25736] = 32496,
	[25737] = 32497,
	[22909] = 28557,
	[5528] = 6501,
	[21548] = 26279,
	[6047] = 3503,
	[41564] = 53888,
	[6053] = 7255,
	[28271] = 33994,
	[42187] = 56009,
	[11101] = 13536,
	[16215] = 20020,
	[18658] = 23082,
	[16247] = 20030,
	[5578] = 2673,
	[44503] = 60867,
	[15760] = 19086,
	[44535] = 60734,
	[43018] = 45555,
	[43034] = 57440,
	[41565] = 53879,
	[18267] = 22761,
	[2553] = 3230,
	[20854] = 25339,
	[42172] = 55993,
	[41725] = 53965,
	[20974] = 25618,
	[47011] = 66577,
	[22539] = 27945,
	[22547] = 27960,
	[43019] = 45556,
	[43035] = 57441,
	[41566] = 53875,
	[9293] = 11453,
	[28272] = 33997,
	[25725] = 32461,
	[22683] = 28210,
	[41742] = 55393,
	[6712] = 8334,
	[10858] = 3494,
	[46900] = 66430,
	[38229] = 50194,
	[7742] = 3971,
	[6211] = 3188,
	[43020] = 45557,
	[43036] = 57442,
	[41567] = 53917,
	[16052] = 19819,
	[13501] = 17580,
	[41727] = 53960,
	[41743] = 55387,
	[46933] = 66506,
	[19442] = 23787,
	[5774] = 6693,
	[11038] = 13380,
	[43021] = 45558,
	[43037] = 57443,
	[27698] = 33294,
	[19027] = 23507,
	[25726] = 32482,
	[24209] = 31102,
	[41728] = 53955,
	[41744] = 55388,
	[46902] = 66432,
	[46918] = 66448,
	[15725] = 19049,
	[7361] = 9146,
	[44954] = 62350,
	[22772] = 28482,
	[25846] = 32665,
	[44539] = 60746,
	[43022] = 45559,
	[44587] = 60999,
	[25910] = 32874,
	[41569] = 53933,
	[6375] = 7859,
	[11206] = 13882,
	[22900] = 28543,
	[21894] = 26750,
	[21902] = 26779,
	[4347] = 3849,
	[49953] = 70550,
	[46903] = 66433,
	[43023] = 45567,
	[7451] = 9202,
	[41570] = 53932,
	[24170] = 31072,
	[10316] = 12047,
	[28274] = 34003,
	[25735] = 32495,
	[41730] = 53986,
	[49954] = 70551,
	[4417] = 3972,
	[18661] = 23129,
	[22773] = 28481,
	[24314] = 31459,
	[23811] = 30341,
	[22310] = 27724,
	[41571] = 53924,
	[13494] = 17574,
	[5483] = 6413,
	[22909] = 28557,
	[49955] = 70552,
	[16113] = 10840,
	[18414] = 22866,
	[11039] = 13419,
	[43025] = 45571,
	[18518] = 22927,
	[20075] = 24418,
	[7084] = 8793,
	[24195] = 31087,
	[7088] = 8802,
	[6068] = 3449,
	[41732] = 53990,
	[49956] = 70553,
	[46906] = 66436,
	[15726] = 19050,
	[22774] = 28480,
	[25848] = 32665,
	[44511] = 60645,
	[43505] = 58527,
	[34834] = 45695,
	[43026] = 45570,
	[41573] = 53929,
	[12229] = 15856,
	[12233] = 15865,
	[4597] = 4508,
	[41733] = 53981,
	[41781] = 54003,
	[21952] = 26906,
	[6661] = 8238,
	[5643] = 6618,
	[43506] = 58528,
	[43027] = 57433,
	[10301] = 12059,
	[23142] = 28918,
	[9295] = 11464,
	[9303] = 11459,
	[25737] = 32497,
	[24212] = 31105,
	[41734] = 53978,
	[46940] = 66559,
	[24292] = 31430,
	[47020] = 66584,
	[25849] = 32667,
	[20755] = 25128,
	[44545] = 60752,
	[43028] = 57434,
	[13479] = 17555,
	[41559] = 53857,
	[41575] = 53865,
	[16050] = 19815,
	[8389] = 10560,
	[22392] = 27837,
	[22911] = 28562,
	[41735] = 54014,
	[2881] = 2667,
	[41783] = 53966,
	[3394] = 3174,
	[46925] = 66498,
	[46941] = 66560,
	[33160] = 42593,
	[19446] = 23801,
	[37344] = 44524,
	[22552] = 27967,
	[44546] = 60754,
	[43029] = 57435,
	[54798] = 75597,
	[41560] = 53943,
	[42183] = 56004,
	[41736] = 54013,
	[10601] = 12587,
	[7360] = 3765,
	[12162] = 3492,
	[6348] = 7786,
	[23814] = 30344,
	[44531] = 60729,
	[44547] = 60755,
	[43030] = 57436,
	[29213] = 32498,
	[18517] = 22926,
	[41796] = 53970,
	[22308] = 27659,
	[41790] = 53951,
	[6347] = 7782,
	[11204] = 13846,
	[11208] = 13915,
	[29215] = 32500,
	[42184] = 56005,
	[6330] = 7755,
	[7091] = 8782,
	[41721] = 53988,
	[41737] = 54005,
	[3866] = 3493,
	[31877] = 39462,
	[4352] = 3860,
	[21954] = 26910,
	[46927] = 66500,
	[10323] = 12089,
	[11223] = 13931,
	[13308] = 3957,
	[24218] = 31111,
	[42178] = 55999,
	[3395] = 3175,
	[25736] = 32496,
	[6390] = 7892,
	[6391] = 7893,
	[22905] = 28553,
	[43033] = 57439,
	[47630] = 67082,
	[3608] = 3297,
	[7450] = 9197,
	[15763] = 19089,
	[41562] = 53877,
	[22312] = 27725,
	[5486] = 6416,
	[24217] = 31110,
	[15420] = 19062,
	[22536] = 27924,
	[10318] = 12081,
	[30833] = 37873,
	[25847] = 32667,
	[41706] = 55392,
	[12227] = 15853,
	[41738] = 54000,
	[14494] = 18439,
	[11205] = 13868,
	[49112] = 68253,
	[15729] = 19053,
	[46928] = 66501,
	[18649] = 23067,
	[20253] = 19068,
	[15758] = 19084,
	[43024] = 45568,
	[16252] = 20034,
	[20733] = 25082,
	[23807] = 30329,
	[19216] = 23664,
	[43017] = 57423,
	[27686] = 33277,
	[44549] = 60757,
	[43032] = 57438,
	[14634] = 3454,
	[43031] = 57437,
	[15770] = 19094,
	[41563] = 53884,
	[14514] = 18458,
	[8386] = 10520,
	[3736] = 3399,
	[5482] = 6412,
	[5484] = 6414,
	[19328] = 23705,
	[5488] = 6418,
	[2883] = 3295,
	[39152] = 45546,
	[20754] = 25127,
	[41739] = 54010,
	[19217] = 23665,
	[20732] = 25081,
	[7086] = 8797,
	[41740] = 53968,
	[46929] = 66502,
	[29719] = 35549,
	[21953] = 26909,
	[3735] = 3398,
	[41572] = 53919,
	[11207] = 13898,
	[41778] = 54023,
	[33165] = 42620,
	[22538] = 27927,
	[3682] = 3376,
	[3869] = 3500,
	[4353] = 3863,
	[44515] = 60703,
	[4354] = 3872,
	[44509] = 50970,
	[34872] = 45765,
	[7976] = 9939,
	[7992] = 9995,
	[43509] = 58523,
	[44519] = 60711,
	[3831] = 3451,
	[18418] = 22870,
	[13497] = 17577,
	[27685] = 33276,
	[20757] = 25130,
	[27687] = 33278,
	[13310] = 3979,
	[35500] = 46594,
	[17017] = 20848,
	[41704] = 55389,
	[10326] = 12093,
	[44543] = 60750,
	[41797] = 55401,
	[10321] = 12085,
	[19219] = 23666,
	[19444] = 23799,
	[33871] = 43758,
	[44492] = 59621,
	[49050] = 68067,
	[19448] = 23803,
	[44516] = 60704,
	[3873] = 3511,
	[19766] = 24093,
	[31674] = 38868,
	[31675] = 38867,
	[41799] = 55398,
	[46912] = 66442,
	[33873] = 43765,
	[44514] = 60702,
	[46910] = 66440,
	[43510] = 58525,
	[2882] = 3330,
	[44542] = 60749,
	[43508] = 58521,
	[44526] = 60723,
	[52023] = 72953,
	[43507] = 58512,
	[44520] = 60712,
	[44518] = 60706,
	[46930] = 66503,
	[44538] = 60743,
	[32070] = 39637,
	[46936] = 66555,
	[45201] = 26420,
	[23883] = 30551,
	[44548] = 60756,
	[17018] = 20849,
	[33925] = 43779,
	[44513] = 60697,
	[22565] = 28022,
	[5487] = 6417,
	[44517] = 60705,
}

-- Items that should not be handled by RecipeKnown
RecipeKnown_List_BadItems = {
	27736,			-- Master Cookbook
	45912,			-- Book of Glyph Mastery
	46809,			-- Bountiful Cookbook (Alliance)
	46810,			-- Bountiful Cookbook (Horde)
}

RecipeKnown_List_ClassBooks = {
	-- Druid Books (Book of)
	17682,			-- Gift of the Wild
	17683,			-- Gift of the Wild 2
	22146,			-- Gift of the Wild 3
	21294,			-- Healing Touch 11
	21295,			-- Starfire 7
	21296,			-- Rejuvenation 11
	24345,			-- Cower 4
	-- Mage Books (Tome of)
	18600,			-- Arcane Brilliance
	22153,			-- Arcane Brilliance 2
	21214,			-- Frostbolt 11
	21279,			-- Fireball 12
	21280,			-- Arcane Missles 8
	22739,			-- Polymorph: Turtle
	22890, 			-- Frost Ward 5
	22897,			-- Conjure Food 7
	31501,			-- Conjure Food 8
	29550, 			-- Conjure Water 9
	44602,			-- Dalaran Intellect
	44709,			-- Polymorph: Black Cat
	44714,			-- Dalaran Brilliance
	-- Priest Books (Codex:)
	17413,			-- Prayer of Fortitude
	17414, 			-- Prayer of Fortitude 2
	29549,			-- Prayer of Fortitude 3
	21284,			-- Greater Heal 5
	21285,			-- Renew 10
	21287,			-- Prayer of Healing 5
	22393,			-- Prayer of Shadow Protection
	31837,			-- Prayer of Shadow Protection 2
	-- Rogue Books (Handbook of)
	21300,			-- Backstab 9
	21302, 			-- Deadly Poison 5
	21303,			-- Feint 5
	-- Shaman (Tablet of)
	23320,			-- Flame Shock 6
	21291,			-- Healing Wave 10
	21292, 			-- Strength of Earth Totem 5
	21293,			-- Grace of Air Totem 3
	-- Warlock Books (Grimoire of)
	4213,			-- Doom (BoP) Added for later Loot support
	9214,			-- Inferno (BoP) Added for later Loot support
	21281,			-- Shadow Bolt 10
	21282,			-- Immolate 8
	21283,			-- Corruption 7
	22891, 			-- Shadow Ward 4
}

RecipeKnown_List_MountItems = {
	-- Mount Item ID = Mount Spell ID
	[5656] = 458,			-- Brown Horse
	[2411] = 470,			-- Black Stallion
	[2414] = 472,			-- Pinto
	[1132] = 580,			-- Timber Wolf
	[5655] = 6648,			-- Chestnut Mare
	[5665] = 6653,			-- Dire Wolf
	[5668] = 6654,			-- Brown Wolf
	[5864] = 6777,			-- Gray Ram
	[5873] = 6898,			-- White Ram
	[5872] = 6899,			-- Brown Ram
	[8631] = 8394,			-- Striped Frostsaber
	[8588] = 8395,			-- Emerald Raptor
	[8632] = 10789,			-- Spotted Frostsaber
	[8629] = 10793,			-- Striped Nightsaber
	[8591] = 10796,			-- Turquoise Raptor
	[8592] = 10799,			-- Violet Raptor
	[8563] = 10873,			-- Red Mechanostrider
	[8595] = 10969,			-- Blue Mechanostrider
	[13326] = 15779,	 	-- White Mechanostrider Mod B
	[12303] = 16055,		-- Black Nightsaber
	[12302] = 16056,		-- Ancient Frostsaber
	[12330] = 16080,	 	-- Red Wolf
	[12351] = 16081,		-- Winter Wolf
	[12354] = 16082,		-- Palomino
	[12353] = 16083,		-- White Stallion
	[8586] = 16084,			-- Mottled Red Raptor
	[13086] = 17229,		-- Winterspring Frostsaber
	[13317] = 17450,		-- Ivory Raptor
	[13321] = 17453,		-- Green Mechanostrider
	[13322] = 17454,		-- Unpainted Mechanostrider
	[13327] = 17459,		-- Icy Blue Mechanostrider Mod A
	[13329] = 17460,		-- Frost Ram
	[13328] = 17461,		-- Black Ram
	[18248] = 17462,		-- Red Skeletal Horse
	[29470] = 17462,		-- Red Skeletal Horse
	[13332] = 17463,		-- Blue Skeletal Horse
	[13333] = 17464,		-- Brown Skeletal Horse
	[13334] = 17465,		-- Green Skeletal Warhorse
	[13335] = 17481,		-- Rivendare's Deathcharger
	[15277] = 18989,		-- Gray Kodo
	[15290] = 18990,		-- Brown Kodo
	[15292] = 18991,		-- Green Kodo
	[15293] = 18992,		-- Teal Kodo
	[18241] = 22717,		-- Black War Steed
	[29468] = 22717,		-- Black War Steed
	[18247] = 22718,		-- Black War Kodo
	[29466] = 22718,		-- Black War Kodo
	[18243] = 22719,		-- Black Battlestrider
	[29465] = 22719,		-- Black Battlestrider
	[18244] = 22720,		-- Black War Ram
	[29467] = 22720,		-- Black War Ram
	[18246] = 22721,		-- Black War Raptor
	[29472] = 22721,		-- Black War Raptor
	[18248] = 22722,		-- Red Skeletal Warhorse
	[29470] = 22722,		-- Red Skeletal Warhorse
	[18242] = 22723,		-- Black War Tiger
	[29471] = 22723,		-- Black War Tiger
	[18245] = 22724,		-- Black War Wolf
	[29469] = 22724,		-- Black War Wolf
	[18767] = 23219,		-- Swift Mistsaber
	[18766] = 23221,		-- Swift Frostsaber
	[18774] = 23222,		-- Swift Yellow Mechanostrider
	[18773] = 23223,		-- Swift White Mechanostrider
	[18772] = 23225,		-- Swift Green Mechanostrider
	[18776] = 23227,		-- Swift Palomino
	[18778] = 23228,		-- Swift White Steed
	[18777] = 23229,		-- Swift Brown Steed
	[18786] = 23238,		-- Swift Brown Ram
	[18787] = 23239,		-- Swift Gray Ram
	[18785] = 23240,		-- Swift White Ram
	[18788] = 23241,		-- Swift Blue Raptor
	[18789] = 23242,		-- Swift Olive Raptor
	[18790] = 23243,		-- Swift Orange Raptor
	[18791] = 23246,		-- Purple Skeletal Warhorse
	[18793] = 23247,		-- Great White Kodo
	[18795] = 23248,		-- Great Gray Kodo
	[18794] = 23249,		-- Great Brown Kodo
	[18796] = 23250,		-- Swift Brown Wolf
	[18797] = 23251,		-- Swift Timber Wolf
	[18798] = 23252,		-- Swift Gray Wolf
	[18902] = 23338,		-- Swift Stormsaber
	[19029] = 23509,		-- Frostwolf Howler
	[19030] = 23510,		-- Stormpike Battle Charger
	[19872] = 24242,		-- Swift Razzashi Raptor
	[19902] = 24252,		-- Swift Zulian Tiger
	[21218] = 25953,		-- Blue Qiraji Battle Tank
	[21321] = 26054,		-- Red Qiraji Battle Tank
	[21324] = 26055,		-- Yellow Qiraji Battle Tank
	[21323] = 26056,		-- Green Qiraji Battle Tank
	[21176] = 26656,		-- Black Qiraji Battle Tank
	[23720] = 30174,		-- Riding Turtle
	[25470] = 32235,		-- Golden Gryphon
	[25471] = 32239,		-- Ebon Gryphon
	[25472] = 32240,		-- Snowy Gryphon
	[25473] = 32242,		-- Swift Blue Gryphon
	[25474] = 32243,		-- Tawny Wind Rider
	[25475] = 32244,		-- Blue Wind Rider
	[25476] = 32245,		-- Green Wind Rider
	[25477] = 32246,		-- Swift Red Wind Rider
	[25527] = 32289,		-- Swift Red Gryphon
	[25528] = 32290,		-- Swift Green Gryphon
	[25529] = 32292,		-- Swift Purple Gryphon
	[25531] = 32295,		-- Swift Green Wind Rider
	[25532] = 32296,		-- Swift Yellow Wind Rider
	[25533] = 32297,		-- Swift Purple Wind Rider
	[28936] = 33660,		-- Swift Pink Hawkstrider
	[28481] = 34406,		-- Brown Elekk
	[29228] = 34790,		-- Dark War Talbuk
	[28927] = 34795,		-- Red Hawkstrider
	[29102] = 34896,		-- Cobalt War Talbuk (Horde)
	[29227] = 34896,		-- Cobalt War Talbuk (Alliance)
	[29103] = 34897,		-- White War Talbuk (Horde)
	[29231] = 34897,		-- White War Talbuk (Alliance)
	[29104] = 34898,		-- Silver War Talbuk (Horde)
	[29229] = 34898,		-- Silver War Talbuk (Alliance)
	[29105] = 34899,		-- Tan War Talbuk (Horde)
	[29230] = 34899,		-- Tan War Talbuk (Alliance)
	[29222] = 35018,		-- Purple Hawkstrider
	[29220] = 35020,		-- Blue Hawkstrider
	[29221] = 35022,		-- Black Hawkstrider
	[29223] = 35025,		-- Swift Green Hawkstrider
	[29224] = 35027,		-- Swift Purple Hawkstrider
	[34129] = 35028,		-- Swift Warstrider
	[29744] = 35710,		-- Gray Elekk
	[29743] = 35711,		-- Purple Elekk
	[29746] = 35712,		-- Great Green Elekk
	[29745] = 35713,		-- Great Blue Elekk
	[29747] = 35714,		-- Great Purple Elekk
	[30480] = 36702, 		-- Firey Warhorse
	[30609] = 37015,		-- Swift Nether Drake
	[31829] = 39315,		-- Cobalt Riding Talbuk (Horde)
	[31830] = 39315,		-- Cobalt Riding Talbuk (Alliance)
	[28915] = 39316,		-- Dark Riding Talbuk
	[31831] = 39317,		-- Silver Riding Talbuk (Horde)
	[31832] = 39317,		-- Silver Riding Talbuk (Alliance)
	[31833] = 39318,		-- Tan Riding Talbuk (Horde)
	[31834] = 39318,		-- Tan Riding Talbuk (Alliance)
	[31835] = 39319,		-- White Riding Talbuk (Horde)
	[31836] = 39319,		-- White Riding Talbuk (Alliance)
	[32314] = 39798,		-- Green Riding Nether Ray
	[32317] = 39800,		-- Red Riding Nether Ray
	[32316] = 39801,		-- Purple Riding Nether Ray
	[32318] = 39802,		-- Silver Riding Nether Ray
	[32319] = 39803,		-- Blue Riding Nether Ray
	[32458] = 40192,		-- Ashes of Al'ar
	[32768] = 41252,		-- Raven Lord
	[32857] = 41513,		-- Onyx Netherwing Drake
	[32858] = 41514,		-- Azure Netherwing Drake
	[32859] = 41515,		-- Cobalt Netherwing Drake
	[32860] = 41516,		-- Purple Netherwing Drake
	[32861] = 41517,		-- Veridian Netherwing Drake
	[32862] = 41518,		-- Violet Netherwing Drake
	[33224] = 42776,		-- Spectral Tiger
	[33225] = 42777,		-- Swift Spectral Tiger
	[33809] = 43688,		-- Amani War Bear
	[33976] = 43899,		-- Brewfest Ram
	[33977] = 43900,		-- Swift Brewfest Ram
	[33999] = 43927,		-- Cenarion War Hippogryph
	[34061] = 44151,		-- Turbo-Charged Flying Machine
	[34060] = 44153,		-- Flying Machine
	[34092] = 44744,		-- Merciless Nether Drake
	[35225] = 46197,		-- X-51 Nether-Rocket
	[35226] = 46199,		-- X-51 Nether-Rocket X-TREME
	[35513] = 46628,		-- Swift White Hawkstrider
	[37012] = 48025,		-- Headless Horseman's Mount
	[35906] = 48027,		-- Black War Elekk
	[37676] = 49193,		-- Vengeful Nether Drake
	[37719] = 49322,		-- Swift Zhevra
	[37828] = 49379,		-- Great Brewfest Kodo
	[38576] = 51412,		-- Big Battle Bear
	[40775] = 54729,		-- Winged Steed of the Ebon Blade (Death Knight Flying Mount)
	[43962] = 54753,		-- White Polar Bear Mount
	[41508] = 55531,		-- Mechano-hog
	[43516] = 58615,		-- Brutal Nether Drake
	[43952] = 59567,		-- Azure Drake
	[43953] = 59568,		-- Blue Drake
	[43951] = 59569,		-- Bronze Drake
	[43955] = 59570,		-- Red Drake
	[43986] = 59650,		-- Black Drake
	[44160] = 59961,		-- Red Proto-Drake
	[44164] = 59976,		-- Black Proto-Drake
	[44151] = 59996,		-- Blue Proto-Drake
	[43599] = 58983,		-- Big Blizzard Bear
	[43956] = 59785,		-- Black War Mammoth (Alliance)
	[44077] = 59788,		-- Black War Mammoth (Horde)
	[44230] = 59791,		-- Wooly Mammoth (Alliance)
	[44231] = 59793,		-- Wooly Mammoth (Horde)
	[44080] = 59797,		-- Ice Mammoth (Horde)
	[43958] = 59799,		-- Ice Mammoth (Alliance)
	[44168] = 60002,		-- Time-Lost Proto-Drake
	[44178] = 60025,		-- Albino Drake
	[44225] = 60114,		-- Armored Brown Bear (Alliance)
	[44226] = 60116,		-- Armored Brown Bear (Horde)
	[44223] = 60118,		-- Black War Bear (Alliance)
	[44224] = 60119,		-- Black War Bear (Horde)
	[44413] = 60424,		-- Mekgineer's Chopper
	[44557] = 60975,		-- Swift Ebonweave Carpet
	[44689] = 61229,		-- Armored Snowy Gryphon
	[44690] = 61230,		-- Armored Blue Wind Rider
	[44558] = 61309,		-- Magnificent Flying Carpet
	[44235] = 61425,		-- Traveler's Tundra Mammoth (Alliance)
	[44234] = 61447,		-- Traveler's Tundra Mammoth (Horde)
	[44554] = 61451,		-- Flying Carpet
	[44086] = 61469,		-- Grand Ice Mammoth (Horde)
	[43961] = 61470,		-- Grand Ice Mammoth (Alliance)
	[46109] = 64731,		-- Sea Turtle
}

RecipeKnown_List_HeroicKeys = {
	-- Common Keys
	30623,			-- Reservoir Key (Coilfang Reservoir)
	30633,			-- Auchenai Key (Auchindoun)
	30634,			-- Warpforged Key (Tempest Keep)
	30635,			-- Key of Time (Caverns of Time)

	-- Alliance Keys
	30622,			-- Flamewrought Key (Hellfire Citadel)
	-- Horde Keys
	30637,			-- Flamewrought Key (Hellfire Citadel)
}

--== Derived & Static Values==--

RecipeKnown_Skills = {
	RECIPEKNOWN_SKILL_ALCHEMY,
	RECIPEKNOWN_SKILL_BLACKSMITHING,
	RECIPEKNOWN_SKILL_COOKING,
	RECIPEKNOWN_SKILL_ENCHANTING,
	RECIPEKNOWN_SKILL_ENGINEERING,
	RECIPEKNOWN_SKILL_FIRSTAID,
	RECIPEKNOWN_SKILL_INSCRIPTION,
	RECIPEKNOWN_SKILL_JEWELCRAFTING,
	RECIPEKNOWN_SKILL_LEATHERWORKING,
	RECIPEKNOWN_SKILL_TAILORING,
}

RecipeKnown_Prefixes = {
	RECIPEKNOWN_PREFIX_DESIGN,
	RECIPEKNOWN_PREFIX_FORMULA,
	RECIPEKNOWN_PREFIX_MANUAL,
	RECIPEKNOWN_PREFIX_PLANS,
	RECIPEKNOWN_PREFIX_PATTERN,
	RECIPEKNOWN_PREFIX_RECIPE,
	RECIPEKNOWN_PREFIX_SCHEMATIC,
	RECIPEKNOWN_PREFIX_TECHNIQUE,
}

RecipeKnown_Rank_Conversion = {
	["2"] = " II",
	["3"] = " III",
	["4"] = " IV",
	["5"] = " V",
	["6"] = " VI",
	["7"] = " VII",
	["8"] = " VIII",
	["9"] = " IX",
	["10"] = " X",
	["11"] = " XI",
	["12"] = " XII",
	["13"] = " XIII",
	["14"] = " XIV",
	["15"] = " XV",
	["16"] = " XVI",
	["17"] = " XVII",
	["18"] = " XVIII",
	["19"] = " XIX",
	["20"] = " XX",
}