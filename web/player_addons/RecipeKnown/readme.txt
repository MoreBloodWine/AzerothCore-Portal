RecipeKnown
Version 0.26
October 12th, 2010

Introduction:
RecipeKnown is a simple addon, designed to color the recipes you or your alts already know, allowing you to make faster and smarter decisions about what recipes to buy!


Acknowledgements:
 1) I'd like to thank Ayradyss for creating Grimoire Keeper. Without his work, I'd probably have never thought of making RecipeKnown.
 2) I gotta thank Bhim on ui.worldofwar.net for sending me the German Localization info!
 3) I want to thank ceric35 on wow.curse-gaming.com for helping me with the French localization!
 4) Thanks to Thargan on ui.worldofwar.net for pointing out that recipe can change their names when learned.
 5) I HAVE to thank all the Beta Testers who've helped me improve RK beyond what I initially imagined! Thank you all!

-=To Do List=-
 - Rework the Scanning section a bit to use less memory and cpu cycles.
 - Add a "Gray" color to indicate recipes that none of your toons will ever have to learn.
 - Add a User Interface.
 - Add Command-line options.
 - You will be able to change the colors!
 - Modes will be officially dropped. Individual options will be in place for each of the colors.
 - Tooltip can be turned off, or not list a certain group. (Hiding the "Already Knows" group, for example.)
 - Add coloring support for the following windows: Mailbox, Bank, Guild Bank.


-= Changes from 0.114a =-
v0.26:
 - Updated for 4.0.x
 - Rewrote the entire addon's code to make it more streamlined, and easier to adjust.
 - Completely changed the Database. All previous data will be lost.
 - Added a direct recipe/spell database. Things listed in this database will always color, no matter what language RecipeKnown is being used with.
 - Added a triple-redundancy system for detecting known recipes on the current toon.
 - Recipes that you can learn are now colored white, no matter how many toons you have that already know it.
 - Unlearning a tradeskill will now remove it from the character's RecipeKnown Database.
 - The Trading Window will now color recipes.
 - The RecipeKnown Report Tooltip now works in all situations.
 - The Tooltip will now be in color for faster recognition of who needs recipes!
 - The Tooltip will now list the characters that can use the current recipe!
 - RecipeKnown's Tooltip now work with your rogue's lockpicking and lockboxes!
 - Added a database for items that should not be colored, or generate a tooltip. This is used for items that are listed as recipes, but are not recipes themselves, like the Bountiful Cookbook.


 -= History =-
v0.26
 - Offical 4.0.x release.
 - Reenabled Rogue Lockpicking. (Still testing...)
 - No longer Beta release.

v0.25 Cata 01:
 - Initial Update for Cataclysm.
 - Tooltip now states how many toons out of total number know, can know or don't know a recipe.
 - Rogue Lockpicking tooltip disabled for now. (I hope to restore this soon!)
 - Class Skills disabled.

v0.25 Beta 5e:
 - Fixed a bug that wouldn't let recipes color.

v0.25 Beta 5d:
 - RecipeKnown's Tooltip now work with your rogue's lockpicking and lockboxes!
 - Added esES localization data. (Needs Testing)
 - Fixed a mispelling bug in the Database Update function.
 - Fixed a bug in the ItemID conversion function.

v0.25 Beta 5c:
 - Fixed the update function so it won't constantly remove the old options values, causing the coloring bug in Beta 5b.

v0.25 Beta 5b:
 - Fixed a coloring bug.
 - Fixed a bug that wouldn't let the database record a character's colors.

v0.25 Beta 5a:
 - Fixed a database bug that would occur if you didn't have an RK database already.
 - Changed the Options Database's format to reflect changes from Beta 6.

v0.25 Beta 5:
 - Updated ToC for Patch 3.3.
 - Fixed all the Reporting problems with Beta 4.
 - Made major changes to the database again. All previous data will be lost.
 - The Inscription tradeskill and associated techniques will now properly work.
 - Unlearning a tradeskill will now remove it from the character's RecipeKnown Database.
 - Changed the meaning of the "Blue" color. Now indicates recipes your alts will eventually be able to learn.
 - Changed the Detection method. This will help reduce low-frame rates.
 - Added a lot of new recipes to the Database. Database still needs to be sorted!
 - RK will now build an ItemId to Tradeskill ID database, based on your tradeskills, and their associated items. This will help speed up detection.
 - Reworked detection and coloring to be more universal and easier to manage.
 - Reworked how the tooltips operate to help reduce CPU usage.
 - Fixed a bug that occured when updating your Tradeskills, and no headers are present.


 --==Notes==--
 - There is a small "lag spike" when viewing recipes for the first time each session. This is because RK is building a color info database, which allows one of the new functionalities to work. The lag is worse if you have lots of toons that know the recipe skill being viewed. (IE: Larger lag spike when looking at Cooking recipes) I'm looking for a way to reduce this lag even more, hopefully removing it.
 - Merchants, Trading, and the Auction House are currently the only windows that color.
 - There is now a "Yellow" color to indicate recipes that your other toons can learn.
 - There is now a "Blue" color used for recipes that Alts will eventually be able to learn.
 - There is now a "Gray" color that tells you that the specified recipe will never be known, or have to be learned, by any of your toons.
 - Only Recipes and BC Keys color at the moment. Class skills/books are pending.
 - English is fully supported.
 - French & German functionality has been installed. Cosmetic translations (found in localization.en.lua) requested.
 - Functionality & Cosmetic translations for other locales requested.