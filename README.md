> [!CAUTION]
> **DO NOT USE — LIVE TESTING IN PROGRESS (Updated: 2027-01-02 06:35 AM EST)** This repository is currently undergoing active live testing and deployment verification. Please wait until this notice is removed before cloning or installing.

# AzerothCore Portal

A lightweight, single-container PHP realm control, moderation, and live telemetry portal built for self-hosted **Wrath of the Lich King (3.3.5a)** Docker deployments running `mod-playerbots`, `mod-ah-bot`, `mod-transmog`, `mod-1v1-arena`, `mod-challenge-modes`, `mod-solocraft`, and `mod-aoe-loot`.

Unlike public-server CMS storefronts (cash shops, forums, armory portals, donation ledgers), **AzerothCore Portal** is an administrative operations dashboard designed specifically for private/self-hosted realm owners—packaged as a zero-dependency PHP 8.2 container (`ac-web`) that layers cleanly onto your `mod-playerbots/azerothcore-wotlk` Docker stack via `docker-compose.override.yml`.

---

## Architecture & Design Overview

* **Single-Container PHP Runtime (`ac-web`):** Built on `php:8.2-apache` with `mysqli`, `pdo_mysql`, and `gmp` (required for native WoW 3.3.5a SRP6 cryptographic authentication). No Node.js, Composer, Redis, or external build pipelines.
* **Upstream-Safe Overlay Design:** Keeps your portal (`web/`), service overrides (`docker-compose.override.yml`), and maintenance automation (`auto_maintain.sh`) completely decoupled from the upstream `mod-playerbots/azerothcore-wotlk` Git tree—allowing unattended upstream core and playerbot rebuilds without overwriting your portal.
* **Direct Container Telemetry & 24-Hour Log Streaming:** Reads separated `worldserver` and `authserver` logs directly via read-only volume mount (`/ac_logs`), aggregates live realm, bot, AH, and guild counts across all active realms (`1`–`5`) from MariaDB (`acore_auth`, `acore_characters*`), refreshes both the **Human Accounts** and **Human Characters** tables via live JSON every 15 seconds (auto-sorting `Online First, then A -> Z` and inserting newly created accounts/characters automatically) alongside top telemetry cards (with independent per-user saved sort dropdowns defaulting to `Online First, then A -> Z`, a **Registered** timestamp column, and a **New Acct.** modal featuring an `Allow Player Queue Bypass (GM 3)` selector), and parses `playerbots.conf` and `.backup_meta.json` in real time—retaining a **true 24-hour rolling log window** with native `Flags=1` timestamps across all active realm log folders and all four tabs (`Server.log`, `Playerbots.log`, `Errors.log`, `Auth.log`) via binary 24-hour seek (`up to 10,000 entries` per tab with 3-second polling) paired with automated copy-truncate pruning in `auto_maintain.sh`.
* **SOAP Command Bridge:** Communicates directly with `ac-worldserver` over HTTP XML-SOAP (`port 7878`) using the authenticated staff member's SRP6 credentials—meaning every in-portal SOAP command is audited and permission-checked natively by the worldserver itself.
* **Realm Gameplay & QoL Module Stack:** Configured at **1x baseline XP** (`Rate.XP.* = 1`) with **full Cross-Faction play** (groups, guilds, chat, channels, trade, mail, auction house, and battlegrounds/dungeons), **Transmog** (`mod-transmog` Warpweaver NPCs in Stormwind & Orgrimmar), **1v1 Arena** (`mod-1v1-arena` Battlemaster NPCs in Stormwind & Orgrimmar), **Optional Challenge Modes** (`mod-challenge-modes` opt-in Hardcore / Ironman / Bloodthirsty Shrines at starting zones), and a **universal 20-second outdoor logout timer enforced by default for all accounts (including GMs)** via RBAC (`Instant logout` permission `1` removed from GM role tiers while keeping `.gm on/off` intact).
* **5-Tier Role-Based Access Control (RBAC):** Enforces strict privilege separation across **Owner**, **Admin (`GM 3`)**, **Game Master (`GM 2`)**, **Moderator (`GM 1`)**, and **Player (`0`)** accounts.
* **Automatic Update Detection & Self-Updater:** Automatically checks `MoreBloodWine/AzerothCore-Portal` for new releases, displaying a header notification pill when an update is available and allowing the Realm Owner to apply syntax-verified (`php -l`) atomic updates in one click.

---

## Screenshots

### Realm Telemetry & Overview
![Realm Telemetry](screenshots/telemetry.png)

### Human Accounts & 5-Tier RBAC Moderation

Manages non-bot player and staff accounts across **ID**, **Username**, **Role**, **Toons**, **Status** (live Online / Offline / Banned with countdowns), **Last IP** (with one-click gold/amber padlock IP Lock toggle), **Registered**, **Last Login**, and **Controls & Ban Suite**—complete with bulk moderation actions, a **New Acct.** modal (`Allow Player Queue Bypass (GM 3)` selector), and an independent per-user saved **Sort** dropdown.
![Human Accounts & Moderation](screenshots/accounts.png)

### Human Characters & Progression
Tracks live human character progression across **Level**, live **Online / Offline / Banned** status (with active ban countdowns), **Race / Class**, **Guild**, **Gold**, **Playtime (`/played` in `y/d/h/m`)**, **Quests** (completed quests via `character_queststatus_rewarded`), **Creature Kills** (lifetime PvE kills via `character_achievement_progress` criteria `4944`), and **PvP Kills** (lifetime Honorable Kills via `characters.totalKills`).

![Human Characters & Progression](screenshots/characters.png)

### Live Worldserver Console & SOAP Runner
![Live Worldserver Console](screenshots/console.png)

### `GMQuickPad` In-Game Admin Addon (`WoW 3.3.5a`)
Included in `addon/GMQuickPad/` (and available via the **GM Addon (.zip)** overview & download modal in the **Human Accounts & Moderation** panel for `GM 1+` staff) is a lightweight, zero-dependency **WoW `3.3.5a (12340)`** floating GM console:
* **Server-Verified Permission Gating (`GM 1+`):** Remains completely hidden (`GM` minimap icon and `/gmqp` disabled) for regular players (`gmlevel = 0`), unlocking automatically only after verifying `gmlevel >= 1` with the worldserver on login.
* **One-Click Travel, QoL & AI Playerbots:** Instant teleports (`Dalaran`, `Orgrimmar`, `Stormwind`, `Shattrath`), target-aware character utilities (`+1,000g`, `Set Lvl` for any custom `1–80` level, `Learn Spells`, `Max Skills`, `Speed 3x`—applying immediately to a targeted player or prompting a self-confirmation popup when no other player is targeted—plus `Speed 1x`, `Fly On/Off`, and `GM On/Off`), and auto-routed `/p` / `/ra` Playerbot controls (`Summon Bots`, `Follow`, `Stay`, `Attack`, `Auto-Gear`, `Grind On/Off`).
* **Live C++ MariaDB Auto-Sync (`mod-gmquickpad-sync`) & Target Moderation Suite:** Powered by the bundled `addon/GMQuickPad/server_module/mod-gmquickpad-sync/` C++ worldserver module (`.gmqp sync` + `.gmqp next` cursor pagination), GMQuickPad dynamically discovers all `acore_characters%` databases across all configured realms (`1`–`5`) to stream live non-bot human accounts and characters straight from MariaDB with zero `.zip` re-downloads—holding `Syncing DB... Please wait...` until the stream completes, displaying live green/red ban status dots (`dot_green.tga` / `dot_red.tga`) alongside a two-line comma-formatted dynamic plural breakdown (`X account(s) found, of which Y are banned.` / `X player(s) found, of which Y are banned.`), and auto-resyncing `0.6s` after `Ban Acct`, `Ban Char`, or `Unban`. Supports live search dropdowns, `Clear Fields`, `Use Target`, or manual input with configurable duration and reason for `Appear`, `Summon`, `Add Bot`, `Tele Loc`, `Kick`, `Ban Acct`, `Ban Char`, `Mute (Min)`, and smart `Unban`, plus a `Lock Minimap` toggle and a built-in `?` in-game command reference.

| Minimap Button (`GM 1+` Verified) | Floating GM Console (`/gmqp`) |
| :---: | :---: |
| ![GMQuickPad Minimap Button](screenshots/gmquickpad-minimap.png) | ![GMQuickPad Live MariaDB Sync Demo](screenshots/gmquickpad-sync.gif) |

### Public Login-Page `Player QoL Addons` Distribution (`WoW 3.3.5a`)
Right on the portal login screen, players can browse and download lightweight **WoW `3.3.5a (12340)`** Quality-of-Life addons without needing a staff account:
* **WoW `3.3.5a` Game Client Link (`-> ChromieCraft DL <-`):** Provides a direct login-screen link to the external ChromieCraft `3.3.5a (12340)` client download page so new players can grab the compatible game client without bloating the portal container.
* **Zero-Config Auto-Discovery (`web/player_addons/`):** Automatically scans `web/player_addons/<AddonName>/` for `.toc` metadata (`## Title:`, `## Notes:`, `## Version:`), opens a searchable, paginated **Browse & Download** catalog modal (`5` per page) with individual `.toc` feature/install `Info` previews, multi-select batch `.zip` packaging (`AzerothCore-QoL-Addons.zip`), and Chrome/Edge direct-to-`AddOns/` folder installation.
* **Bundled Player QoL Addons (`web/player_addons/` — 42 Addons Included in Repo):**
    * **Questing & Tracking:** `_NPCScan`, `Cartographer`, `FlightTimer`, `LibRareSpawns`, `LightHeaded`, `QuestGuru`, `SavedInstances`, `TomTom`, `TravelAgent`.
    * **UI & Action Bars:** `ActionPetbar`, `AutoCompare`, `Bazooka`, `BEB`, `BottomBar`, `Castbars`, `ChatHover`, `CooldownBars`, `MovableFrames`, `oGlow`, `PetXPBar`, `RatingBuster`, `SecondBottomBar`.
    * **Combat & Raid:** `DBM`, `Decursive`, `Recount`.
    * **Economy, Bags & Professions:** `AckisRecipeList`, `AtlasLoot`, `Auctioneer`, `Bagnon`, `CurrencyTracker`, `DoubleWideProfession`, `FastLoot`, `JebusMail`, `ReagentRestocker`, `RecipeKnown`, `TradeTabs`, `TrainerSkills`, `VendorHelper`, `XLoot`.
    * **Social & Minimap:** `FuBar`, `HideBlizzard`, `WIM`.
* **Adding Future Player Addons (`.toc` Blueprint):** Drop any single-folder addon into `web/player_addons/<AddonName>/`—or drop a multi-folder suite inside a wrapper folder `web/player_addons/<MainAddonName>/`—and the portal automatically publishes it, rewrites outdated `.toc` versions to `## Interface: 30300` on the fly, and injects a `PLAYER_ENTERING_WORLD` login chat confirmation with zero PHP edits.

| Login-Page Addon Selector | Addon Details & Download Modal |
| :---: | :---: |
| ![Login-Page Addon Selector](screenshots/login-qol-dropdown.png) | ![Addon Details & Download Modal](screenshots/login-qol-modal.png) |

### `AzerothCore-AddonManager.exe` Desktop Addon Manager (`Windows`)
For players using browsers without File System Access API support (such as Firefox) or anyone who prefers a standalone desktop utility, **[`dist/AzerothCore-AddonManager.exe`](dist/AzerothCore-AddonManager.exe)** (also downloadable directly from the portal login page via **`-> Desktop Client <-`**) syncs your realm's `Player QoL Addons` directly into your local **WoW `3.3.5a (12340)`** client:
* **Standalone & Configurable (`%APPDATA%` Saved):** Run `AzerothCore-AddonManager.exe` from anywhere on Windows—enter your base **Portal API** URL (`http://<YOUR_HOST_IP>:8088`, silently resolving `/addons_api.php` behind the scenes) and select your local `Interface/AddOns/` directory once via **Folder...**.
* **Live Sync, Theme Toggle & Single-Instance Lock:** Features a portal-matched dark theme with a **Light Mode** toggle, single-instance protection with a theme-aware centered dialog, live **Available on Server** vs. **Installed** counts, and `.toc` description previews.
* **90-Day Last-Updated Badges & In-Place Updating:** Automatically displays `(M/d/yy)` badges beside any addon modified within the past 90 days (showing the server deploy date on fresh setups) and includes one-click `.zip` **Install Selected**, **Uninstall Selected**, and in-place **Update Selected** actions powered by built-in PHP `PharData` (no `php-zip` extension required).

![AzerothCore Addon Manager](screenshots/addon-installer.png)

### Owner-Only Maintenance Suite (`Cron Schedules`, `Broadcasts` & `Hardware Capacity`)
Features a flexible **Server Reset & In-Game Broadcast** scheduler (with instant direct-SOAP **Test Broadcast**), a layman-friendly **`1% – 100%` Quick Hardware Scale** slider with **`1× – 4×`** multiplier and selectable **ISP Connection Tier** (`Coax 100M–2G`, `High-Split Coax`, `Fiber 300M–10G`, `DSL/5G/Starlink` + `?` guide) (auto-scaling **AI Bots Min/Max**, **Human Slot Cap**, and **`15×` Auto-AH Listings** with live Green/Yellow/Red RAM headroom readouts), automated **DB Backup / Weekly Core Update** cron controls, selectable **Realms (`1`–`5`)** with per-realm rulesets (`PvE`, `PvP`, `RP`, `RP-PvP`), `0.1%` decimal scale box (`1.0%–100.0%`), `1×–5×` mirrored capacity & ISP upload math, **Save & Restart All (5m Warn)** across all active realms, and per-realm folder tabs, and one-click **Reset Defaults**.
![Owner-Only Maintenance Suite](screenshots/maintenance.png)

### Database Backups & Atomic Restore
![Database Backups](screenshots/backups.png)

---

## Full Deployment & Setup Guide

### 1. Prerequisites
* A working Docker deployment of **`mod-playerbots/azerothcore-wotlk`** with `mod-playerbots` and `mod-ah-bot` enabled.
* Docker Compose v2 (`docker compose`).
* At least **32 GB of host RAM** recommended for `ac-worldserver`, `ac-database`, and 1,500–2,000 active AI Playerbots (`ac-worldserver` and `ac-database` have no Docker `mem_limit` and scale automatically when raising `AC_PLAYER_LIMIT` or `AC_AI_PLAYERBOT_MAX_RANDOM_BOTS`).
* Host directories mapped in your AzerothCore root (`/path/to/azerothcore/`):
  * `./web` — Portal PHP source & `Dockerfile`
  * `./backups` — Automated `.sql.gz` snapshot directory
  * `./env/dist/logs` — Worldserver log output directory
  * `./etc/modules/` — `playerbots.conf` and `mod_ahbot.conf`

### 2. Required `worldserver` & Docker Environment Settings
Ensure SOAP and your desired realm caps are enabled in `docker-compose.override.yml` (under `ac-worldserver` and `ac-web`):

```yaml
  ac-worldserver:
    environment:
      AC_PLAYER_LIMIT: "30"
      AC_ALLOW_TWO_SIDE_INTERACTION_CALENDAR: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_CHAT: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_CHANNEL: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_GROUP: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_GUILD: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_AUCTION: "1"
      AC_ALLOW_TWO_SIDE_INTERACTION_MAIL: "1"
      AC_ALLOW_TWO_SIDE_WHO_LIST: "1"
      AC_ALLOW_TWO_SIDE_ADD_FRIEND: "1"
      AC_ALLOW_TWO_SIDE_TRADE: "1"
      AC_BATTLEGROUND_CROSSFACTION_ENABLED: "1"
      AC_ENABLE_PLAYER_SETTINGS: "1"
      AC_RATE_XP_KILL: "1"
      AC_RATE_XP_QUEST: "1"
      AC_RATE_XP_EXPLORE: "1"
      AC_SOAP_ENABLED: "1"
      AC_SOAP_IP: "0.0.0.0"
      AC_AI_PLAYERBOT_RANDOM_BOT_AUTOLOGIN: "1"
      AC_AI_PLAYERBOT_MIN_RANDOM_BOTS: "1500"
      AC_AI_PLAYERBOT_MAX_RANDOM_BOTS: "2000"
      AC_AUCTION_HOUSE_BOT_ENABLE: "1"
      AC_APPENDER_SERVER: "2,6,1,Server.log,w"
      AC_APPENDER_ERRORS: "2,3,1,Errors.log,w"
      AC_LOGGER_ROOT: "4,Console Server Errors"
      AC_LOGGER_SERVER: "6,Console Server Errors"
      AC_APPENDER_PLAYERBOTS: "2,6,1,Playerbots.log,w"
      AC_LOGGER_PLAYERBOTS: "6,Playerbots"

  ac-authserver:
    environment:
      AC_APPENDER_AUTH: "2,6,1,Auth.log,w"
      AC_LOGGER_ROOT: "6,Console Auth"

  ac-web:
    build:
      context: ./web
    container_name: ac-web
    restart: unless-stopped
    mem_limit: 256m
    networks:
      - ac-network
    ports:
      - "8088:80"
    environment:
      AC_PLAYER_LIMIT: "30"
    depends_on:
      - ac-database
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - /etc/timezone:/etc/timezone:ro
      - ./web:/var/www/html
      - ./etc/modules/playerbots.conf:/etc/playerbots.conf
      - ./env/dist/logs:/ac_logs:ro
      - ./backups:/ac_backups
      - /var/spool/cron/crontabs/root:/etc/host_crontab:ro
    command: sh -c 'chown -R root:www-data /ac_backups /etc/playerbots.conf 2>/dev/null; chmod 775 /ac_backups 2>/dev/null; chmod 664 /ac_backups/.reset_schedule* /etc/playerbots.conf 2>/dev/null || true; exec docker-php-entrypoint apache2-foreground'
```

> **Host Port Note:** Default exposed ports are **`8088`** (Web Portal), **`3724`** (Authserver), and **`8085`** (Worldserver). Remap the host side in `docker-compose.override.yml` (e.g., `"8089:80"`) if another service on your host already occupies those ports.

### 2b. Optional: Enable Live In-Game GMQuickPad DB Sync (`mod-gmquickpad-sync`)

To enable `.gmqp sync` and `.gmqp next` live MariaDB streaming inside **GMQuickPad**, copy `addon/GMQuickPad/server_module/mod-gmquickpad-sync` into your AzerothCore `modules/` directory before building `ac-worldserver`:

```bash
cp -r addon/GMQuickPad/server_module/mod-gmquickpad-sync /path/to/azerothcore/modules/
```

### 3. Database Connection Configuration
Verify the MariaDB host, user, and password inside `web/index.php` (top configuration block) match your `ac-database` container settings (`ac-database`, `root`, and your `MYSQL_ROOT_PASSWORD`).

### 4. Build & Start the Stack
From your AzerothCore root directory:
```bash
docker compose -f docker-compose.yml -f docker-compose.override.yml build ac-web && docker compose -f docker-compose.yml -f docker-compose.override.yml up -d
```

> **First-Boot Timing Note:** On a brand-new database, initial SQL schema import (`ac-db-import`) and the one-time 80-level `mod-playerbots` destination cache build take roughly **30–40 minutes** before the worldserver finishes initializing and logs in the AI bots. Subsequent restarts take ~2 minutes.

### 5. First-Time Owner Initialization
1. Open `http://<YOUR_HOST_IP>:8088` in your browser.
2. When no non-bot `gmlevel >= 3` account exists in `acore_auth`, `auth_gate.php` automatically presents **First-Time Owner Setup**.
3. Register your **Owner** username and password:
   * Generates a 32-byte SRP6 salt & verifier directly in `acore_auth.account`.
   * Assigns `gmlevel = 3` across all realms (`RealmID = -1`) in `acore_auth.account_access`.
   * Locks that account ID as the permanent **Realm Owner** (immune to ban, demotion, or deletion from the portal).
4. Point your WoW 3.3.5a client's `realmlist.wtf` to `set realmlist <YOUR_HOST_IP>` and log in.

---

## Autonomous Maintenance (`auto_maintain.sh`)

`auto_maintain.sh` handles unattended realm upkeep, database snapshots, Auction House Bot binding, and upstream updates without touching your custom `web/` portal files.

### Schedule via Cron / Task Scheduler
Run every 3 hours for backups and watchdog recovery, plus an optional weekly/scheduled `update` run:
```cron
0 */3 * * * /path/to/azerothcore/auto_maintain.sh
55 5 * * * /path/to/azerothcore/auto_maintain.sh restart_warn
```


### What `auto_maintain.sh` Automates
* **Staff RBAC Policy Enforcement:** Automatically enforces the universal 20-second outdoor logout timer across all GM tiers (`linkedId = 1` removed) so GM 1+ staff follow the same outdoor logout rule as regular players.
* **AuctionHouseBot Auto-Binding & Dynamic Pool:** Binds `AuctionHouseBot.Account` and `GUID` in `etc/modules/mod_ahbot.conf` if unset (`0`), and enforces the configured or auto-scaled (`15×` AI bots, default `22,500–30,000`) listing bounds on the shared Cross-Faction Auction House (`auctionhouse = 7`) in `acore_world.mod_auctionhousebot`.
* **Rolling Compressed Backups:** Dumps and gzips `acore_auth`, `acore_playerbots`, and every active realm character database (`acore_characters%`) into `./backups/` while reconciling `acore_auth.realmcharacters` counts, retains the configured snapshot count (default **750** snapshots / ~94 days at 3-hour intervals), and writes `.backup_meta.json` for live portal telemetry.
* **24-Hour Rolling Log Pruning:** Trims entries older than 24 hours from `Server.log`, `Playerbots.log`, `Errors.log`, and `Auth.log` using copy-truncate (`cat tmp > log`) so open container file descriptors stay intact.
* **Container & Bot Watchdog:** Restarts `ac-worldserver` automatically if the container stops or if active Playerbots drop to `0` after 40 minutes of uptime.

### Owner-Only Maintenance Tab (`Reset Scheduler`, `Broadcast Messages`, `Cron Jobs` & `Backups`)
- **Owner-Only Navigation:** Completely hidden from all non-Owner staff (`Mod`, `GM`, `Admin`), collapsing the top tab bar for non-Owner staff into a single streamlined **Dashboard & Moderation** view.
- **Unified Capacity Header & Live-Named Per-Realm Reset Folder Tabs:** Keeps hardware scaling, ISP upload tier, a 5-slot Realm Identity grid (`Realm 1`–`Realm 5`, graying out inactive slots), inline `Realms` + `Fold Into` scale bar, and automated backup/core-update schedules unified at the top of the **Maintenance** tab while rendering dedicated per-realm folder tabs (`Realm 1` / `Realm 2`) underneath—each with independent **Daily**, **Weekly**, or **Monthly** reset schedules (`HH:MM`, `1`–`30` min lead-time, `{cadence}`/`{time}`/`{mins}` broadcast templates), 1-to-1 SOAP **Test Broadcast**, and per-realm **Save & Restart (5m Warn)** countdown triggers.
- **Hardware-Aware Quick Hardware Scale (`1% – 100%`) & Realm Identity:** Auto-detects host RAM & CPU threads (`/proc/meminfo` & `/proc/cpuinfo`) and gives the Realm **Owner** a single foolproof **`1% – 100%` Quick Hardware Scale** slider with a **`1× – 4×`** multiplier and selectable **ISP Connection Tier** (`Coax 100M–2G`, `High-Split Coax`, `Fiber 300M–10G`, `DSL/5G/Starlink` + `?` guide) that proportionally scales **AI Bots Min/Max**, **Human Slot Cap**, and **`15×` Auto-AH Listings** across dimmed read-only display boxes—paired with a live plain-English RAM/headroom summary, editable **Max Snapshots Kept**, a **Realms (`1`–`5`)** selector (`sync_realms.py` + `auto_maintain.sh`) with native SQL schema/module provisioning, automatic free host port discovery (`8085+` World / `7879+` SOAP), proportional `RandomBotAccountCount` and `AuctionHouseBot` scaling across all realms, independent per-realm **Name** and **Ruleset** (`PvE`, `PvP`, `RP`, `RP-PvP`), `1×`–`5×` mirrored capacity & ISP upload math, a **Fold Removed Realms Into** selector plus per-realm `×` deletion with strict all-caps `DELETE` confirmation (**zero character wipes**), **Save & Restart All (5m Warn)** across all active realms, and a one-click **Reset Defaults** button.
- **Background Backup & Core Update Cron Controls:** Configures the automated MariaDB backup interval (`1h`–`24h`, dynamically recalculating header retention days immediately) and weekly upstream core/module update schedule (`auto_maintain.sh backup` & `update`), syncing all three cron jobs safely to the host within 60 seconds.
- **Database Backups & Atomic Restore:** Displays all `.sql.gz` snapshots (`10` per page) with timestamps, sizes, age, and one-click `RESTORE`-confirmed atomic database recovery.

---

## 5-Tier Role Permissions Matrix

All staff tiers (`GM 1+`) automatically bypass the configured realm player queue cap (`AC_PLAYER_LIMIT`).

| Capability / Action | Player (0) | Mod (1) | GM (2) | Admin (3) | Owner |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Login-Page Player QoL Addons & Desktop Addon Manager | Yes | Yes | Yes | Yes | Yes |
| In-Game Queue Bypass | No | Yes | Yes | Yes | Yes |
| Web Portal Login & Live Telemetry | No | Yes | Yes | Yes | Yes |
| Create Player Accounts & Reset Passwords | No | Yes | Yes | Yes | Yes |
| Ban / Unban / IP Lock Player Accounts | No | Yes | Yes | Yes | Yes |
| In-Game `GMQuickPad` Addon & `.zip` Download | No | Yes | Yes | Yes | Yes |
| Live Worldserver SOAP Console | No | No | Yes | Yes | Yes |
| Moderate Lower Staff Tiers (Self or Lower) | No | Yes | Yes | Yes | Yes |
| Promote / Demote Staff (Non-Owner) | No | No | No | No | Yes |
| Immune to Ban / Demote / Deletion | No | No | No | No | Yes |
| Create Admin (`GM 3`) Bypass Accounts | No | No | No | No | Yes |
| Delete Accounts & Owner Maintenance Tab (Backups & Reset Schedule) | No | No | No | No | Yes |
| In-App GitHub Self-Updater | No | No | No | No | Yes |

## Custom Domain & Canonical Redirect (`PUBLIC_URL`, Optional)
Set `PUBLIC_URL: "https://yourdomain.com"` under `environment:` in `docker-compose.override.yml` to expose this portal behind Cloudflare Tunnel or a reverse proxy with automatic free HTTPS. Any external visitor hitting `www.` or raw `http://<wan-ip>:<port>` automatically redirects (`302`) to `PUBLIC_URL`, while local LAN visitors (`192.168.x.x`) bypass the redirect and retain direct LAN access.

---

## Credits & License

* **Author:** MoreBloodWine
* **Built For:** AzerothCore & `mod-playerbots`
* **License:** GNU AGPL-3.0 (matching AzerothCore)

