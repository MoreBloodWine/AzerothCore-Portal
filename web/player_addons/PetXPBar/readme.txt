Updated for WoW 3.0.8
=====================
24Jan09
Updater: Sithehenn

Changed attribute display portion of tooltip to reflect the changes made with WotLK.

The following issues were fixed with the assistance of Alex Storm:
------------------------------------------------------------------
Fixed a couple issues with the Stabled Pets and number of slots not being reported properly.
Fixed an issue with pet name initially showing as "Unknown".



Still looking into a report of pet's last xp showing as zero after a period of time out of combat.



Updated to WoW 2.4 (May 2008)
-----------------------------
26 May 2008
Updater: Sithehenn

Made it a completely seperate Frame.  No longer requires the Blizz PetFrame.
A couple other minor updates required by WoW 2.4


Updated to WoW 2.0.6 (Jan 2007)!

Added command /pxb update to force PXB to update data.
------------------------
Readme for PetXPBar 2.00 [Release 7]
July 10, 2006

Installation: 
In order to use this mod for DUF or Perl, you must copy the two files contained in the Discord or Perl subfolders and overwrite those files in main folder.
It is recommended to turn the level icon off when using Discord or Perl by using the command /pxb level

Changes:
Added custom font support! - use /pxb font 0-5
Added custom status bar textures! - use /pxb texture 0-3
Added tooltip color support! - use /pxb tooltipcolor 
Added support for Discord Frames! 
Added support for Perl Unit Frames!
Fixed code a little, cleaned up some stuff
Fixed bug with stabled pet numbers
Made PetXPBar use its own tooltip instead of GameTooltip and cleaned up code for it a bit
Optimized tooltip to be more... space effecient and added some additional info
Optimized event code a bit

--------------------------
Readme for PetXPBar 1.95 [Release 6]
June 13, 2006

Fixed several bone headed bugs
removed superfluous settings which caused above mention bugs
added style settings to PXB - use /pxb style 0-3 to set it
added tooltip fade feature - use /pxb toolfade to set
added debug command - use /pxb debug to see
fixed problem with stable tooltip not showing up

PetXPBar should now be able to be localized much easier.
All strings are now contained within the localization.lua file,
if you make a translation please submit it to me, gideon@tomeeboy.com
--------------------------
Readme for PetXPBar 1.9 [Release 5]
June 11, 2006

Big update
Added pet icon (next to status bar, preliminary support for TitanMod)
Made status bar draggable / lockable (this should fix problems people are having with buffs)
Added more pet stats to tooltip
Made it so XP information does not show inside the tooltip when the pet is the same level as you

Added tooltip which appears when pressing CTRL (shows information on all stabled pets)
--- You have to visit your stable master once so PXB can get all the data on your stabled pets, you do not need to pull each pet out, just open the stable master up.

All settings are on a per-character basis now, you might have to delete the following file if you encounter problems:
	World of Warcraft\WTF\Account\%ACCOUNT%\SavedVariables\PetXPBar.lua 
Thank you to Johnny Elliott for all of his updates to this addon. I've included his readme for continuity.

New Commands:
/pxb icon This toggles whether the pet icon is displayed next to the status bar.
/pxb lock Toggles the ability to move the status bar.
/pxb reset Resets the status bar position to default.
--------------------------
Readme for PetXPBar 1.8.3.7
February 27, 2006
Updater: Mark Murray

Added combat icon for when pet is in combat (draws aggro etc)
Level icon needs to be shown for this to work

---------------------------

Readme for PetXPBar 1.8.3.6
December 5, 2005
Updater: Johnny Elliott

Removed /pxb swap
Corrected the fact that the addon showed up on the warlocks pet as well.
Cleaned up code a bit.

---------------------------

Readme for PetXPBar 1.8.3.5
November 29, 2005
Updater: Johnny Elliott

Fixed couple of bugs.

---------------------------

Readme for PetXPBar 1.8.3.4
November 20, 2005
Updater: Johnny Elliott

Fixed bug that caused error when pet levels.

---------------------------

Readme for PetXPBar 1.8.3.3
November 19, 2005
Updater: Johnny Elliott

Fixed bug with 'fade'.

---------------------------

Readme for PetXPBar 1.8.3.2
November 19, 2005
Updater: Johnny Elliott

Added /pxb rollover to deactivate the rollover tooltip.

Usage:
/pxb raw - Toggles between raw XP and percentage viewing modes.
/pxb tooltip - Toggles between highly detailed and simple tooltip viewing modes.
/pxb tell - Debug command that just dumps out information about the bar.
/pxb fade - Sets the addon into fade mode, where the bar has no text until mouseover.
/pxb level - Hides or shows the level icon.
/pxb bar - Hides or shows the statusbar.
/pxb rollover - Activates or deactivates the rollover tooltip.

--Size Settings: 
/pxb medium - Sets the bar in medium mode (Default)
/pxb large - Sets the bar in a larger mode.

--Color Settings: 
 
/pxb red <value> - Sets the Red RGB Channel to <value>.
/pxb green <value> - Sets the Green RGB Channel to <value>. 
/pxb blue <value> - Sets the Blue RGB Channel to <value>.
/pxb alpha <value> - Sets the Alpha Channel to <value>.
/pxb resetcolor - Resets the addon to the original color values.

---------------------------

Readme for PetXPBar 1.8.3.1
November 17, 2005
Updater: Johnny Elliott

I've updated this mod to work with v1.8.3 of WoW.

I've included the original readme below:

---------------------------

Readme for PetXPBar Release 4
February 28, 2005
Author: Mark Murray
Email: gideon@gideonwear.com

Thanks for trying R4! This release adds a ton of new features and polishes out previous features.

Summary:
Adds a little XP bar below your pets focus bar letting you know information about your pet.

Usage:
/pxb raw - Toggles between raw XP and percentage viewing modes.
/pxb tooltip - Toggles between highly detailed and simple tooltip viewing modes.
/pxb swap - Toggles between displaying the statusbar above or below your pet picture.
/pxb tell - Debug command that just dumps out information about the bar.
/pxb fade - Sets the addon into fade mode, where the bar has no text until mouseover.
/pxb level - Hides or shows the level icon.
/pxb bar - Hides or shows the statusbar.

--Size Settings: 
/pxb medium - Sets the bar in medium mode (Default)
/pxb large - Sets the bar in a larger mode.

--Color Settings: 
 
/pxb red <value> - Sets the Red RGB Channel to <value>.
/pxb green <value> - Sets the Green RGB Channel to <value>. 
/pxb blue <value> - Sets the Blue RGB Channel to <value>.
/pxb alpha <value> - Sets the Alpha Channel to <value>.
/pxb resetcolor - Resets the addon to the original color values.

Bug Fixes:
Added several new features (please read the readme.txt)
Cleaned/fixed up/polished the tooltip look/feel.
Fixed several minor bugs. 
Improved the overall look of the statusbar.
Added a level icon attached to the pet pic (like the players level icon).
Updated for build 4216

Notes: 
Please send any additions you may add to it, or changes you would like to see to my email address. I'll be happy
to get back to you ASAP.

Credits:
I wrote most of the code, but borrowed some from PetStats 1.9 and SmartPet. Credit for those portions go to those writers. Thank you

Limitations:
None! Free software, just please credit me if you use anything or make a modded version, and let me know!