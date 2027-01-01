# Changelog

All notable changes to **AzerothCore Portal** will be documented in this file.

## [v1.1.0] (2026-12-31)
- **Unified Capacity & Backup Header + Live-Named Per-Realm Folder Tabs:** Restructured the Maintenance tab so hardware scaling, ISP upload tier, Dual-Realm mode/ruleset configuration, and automated backup/core-update schedules remain unified at the top while each realm (`Realm 1` / `Realm 2`) gets its own dedicated folder tab underneath with independent reset schedules, 1-to-1 SOAP test broadcasts, and per-realm 5-minute restart countdowns (`301s` / `WARN_SEC + 1` tick-1 trigger).
- **Immediate Ruleset Sync & Per-Realm Character Backups:** Added automatic `ac-authserver` reload on schedule/ruleset changes so `(PVP)` / `Normal` realm flags update immediately in the client, plus `--ignore-error` multi-realm `acore_characters_pvp` inclusion in `auto_maintain.sh`.

## [v1.0.6] (2026-12-31)
- **Primary Ruleset Selector (`PvE` / `PvP`) & Dual-Realm Live Console Switcher:** Added a dedicated `Primary` (`PvE` / `PvP`) ruleset toggle alongside `Mode` (`Single Realm` / `Dual-Realm`) so Realm 1 and Realm 2 rulesets flip cleanly, plus a live realm tab switcher on the Dashboard Worldserver Console (`Realm 1` / `Realm 2`) and cross-realm character/account telemetry aggregation.
- **10-Second Live Sync Header Pills & Retention Persistence:** Added live polling (`stats_api.php`) for real-time realm online/booting status badges, uptime counters, and backup retention tracking (`Max Kept` synced across `.reset_schedule.json` and `.backup_meta.json`).

## [v1.0.5] (2026-12-31)
* **Single-Scale Multi-Realm Mode (`Single PvE`, `Single PvP`, `Dual-Realm PvE + PvP`):** Added a **Realm Mode** selector inside the **Maintenance** tab that lets the Realm Owner switch seamlessly between a single PvE realm, a single PvP realm, or a side-by-side **Dual-Realm (`PvE` on `8085` + `PvP` on `8086`)** deployment—automatically provisioning `acore_world_pvp` / `acore_characters_pvp` / `acore_playerbots_pvp`, adding second-worldserver RAM overhead into the live Green/Yellow/Red scale math, and mirroring the configured bots, player cap, and AH listings onto each realm (doubling combined RAM and upload load)—preserving existing characters with **zero wipes** when switching `Single PvE` ↔ `Single PvP` or expanding `Single PvE` → `Dual-Realm`.
* **Immediate `Save & Restart (5m Warn)` Live SOAP Countdown:** Added a confirmation-gated **Save & Restart (5m Warn)** action button that saves all Maintenance & Realm Capacity changes and broadcasts an immediate 5-minute in-game restart warning (`server restart 300`) across active worldservers.

## [v1.0.4] (2026-12-31)
* **ISP Connection Tier Selector & Upload Bottleneck Delineation (`Coax 100M–2G`, `High-Split Coax`, `Fiber 300M–10G`, `DSL/5G/Starlink`):** Added a grouped ISP connection selector with a built-in `?` plain-English upload guide directly beside the **Quick Hardware Scale** slider and `1× – 4×` multiplier—evaluating both hardware RAM/CPU headroom and real-world upload bandwidth (`~70 Kbps/player`) so asymmetric cable/coax users get accurate player-cap warnings alongside fiber users.

## [v1.0.3] (2026-12-31)
* **Layman-Friendly `1% – 100%` Quick Hardware Scale & `1× – 4×` Multiplier:** Replaced manual capacity inputs with a single **`1% – 100%` Quick Hardware Scale** slider and **`1× – 4×`** multiplier that smoothly scales **AI Bots Min/Max**, **Human Slot Cap**, and **`15×` Auto-AH Listings** across muted read-only display fields—paired with live **Safe (Green)**, **Heavy Load (Yellow)**, and **Overload Risk (Red)** RAM headroom readouts and a one-click **Reset Defaults** button.
* **Complete Service Account Isolation (`GMQuickPad` + Portal) & Self-Healing Permissions:** Excluded `AC_MAINT_SOAP` from both the web portal and `mod-gmquickpad-sync` C++ in-game sync queries, hardened SOAP `<result>` verification, and baked automatic `www-data` bind-mount permission self-healing into `auto_maintain.sh` and `ac-web` startup.

## [v1.0.2] (2026-12-30)
* **Owner-Only Maintenance Suite (`Cron Schedules`, `Broadcast Messages` & `Database Backups`):** Consolidated **Database Backups & Atomic Restore**, a flexible **Server Reset Scheduler** (`Daily`, `Weekly`, or `Monthly` at any `HH:MM`, `1`–`30` min warning lead-time, custom `{cadence}`/`{time}`/`{mins}` SOAP broadcast templates, and instant live-draft **Test Broadcast**), and **DB Backup / Weekly Core Update** cron controls inside a dedicated `Maintenance` tab visible strictly to the Realm Owner—hiding the tab bar completely for non-Owner staff (`Mod`, `GM`, `Admin`).
* **Hardware-Aware Quick Hardware Scale (`1% – 100%`) & Reset Defaults:** Auto-detects host RAM & CPU threads (`/proc/meminfo` & `/proc/cpuinfo`) and replaces manual capacity guesswork with a single **`1% – 100%` Quick Hardware Scale** slider that smoothly scales **AI Bots Min/Max**, **Human Slot Cap**, and **`15×` Auto-AH Listings** across read-only display fields with a plain-English RAM/headroom readout and a one-click **Reset Defaults** button.
* **Service Account Isolation (`AC_MAINT_SOAP`) & Canonical `PUBLIC_URL` Redirect:** Excluded the automated `AC_MAINT_SOAP` service account from human account/character tables, counters, and moderation actions, and added optional `PUBLIC_URL` canonical domain redirection for reverse-proxy / Cloudflare Tunnel setups, plus automatic `www-data` bind-mount permission self-healing on container boot and cron execution.

## [v1.0.1] - 2026-12-24
* **SoloCraft & AOE Loot Modules:** Added `mod-solocraft` (proportional dungeon & raid stat scaling based on missing party/raid slots alongside AI Playerbots) and `mod-aoe-loot` (multi-corpse area looting) to the realm module stack and `auto_maintain.sh` update pipeline.
* **GMQuickPad In-Game Staff Console (`addon/GMQuickPad/`):** Added server-verified (`gmlevel >= 1`) floating GM console and minimap button with target-aware utilities, Playerbot controls, moderation suite, and in-portal overview/download modal.
* **GMQuickPad Live C++ MariaDB Auto-Sync (`mod-gmquickpad-sync`):** Added paginated `.gmqp sync` + `.gmqp next` C++ server module under `addon/GMQuickPad/server_module/mod-gmquickpad-sync/` for real-time human account/character syncing with zero `.zip` re-downloads, green/red ban status dots (`dot_green.tga` / `dot_red.tga`), end-of-stream `Syncing DB... Please wait...` locking, two-line comma-formatted dynamic plural account/player ban counts, and automatic `0.6s` post-ban/unban resyncing.
* **Login-Page Player QoL Addons (`web/player_addons/`):** Added zero-config `.toc` auto-discovery, recursive `.zip` packaging with automatic `PLAYER_LOGIN` chat confirmation injection, and starter addons (`ChatHover`, `AutoCompare`, `FastLoot`, `FlightTimer`, `VendorHelper`).

## [v1.0.0] - 2026-12-14
* **Initial Release:** Self-hosted WotLK (3.3.5a) realm control, moderation, and 15-second live telemetry portal built for zero-dependency Docker deployments.
* **First-Boot Setup & Native SRP6 / 5-Tier RBAC:** Zero-config Owner registration gate on initial boot with full SRP6 login verification and Owner, Admin (GM 3), Game Master (GM 2), Moderator (GM 1), and Player (0) isolation (including automatic 30-player queue bypass for staff).
* **24/7 Autonomous World:** Coordinates 1,500–2,000 AI Playerbots (`mod-playerbots`) alongside an auto-bound, self-stocking 3-faction Auction House Bot (`mod-ah-bot`, 15k–30k listings).
* **Live SOAP Console & Telemetry:** Real-time worldserver command execution, 3-second live log streaming, and bulk account moderation controls.
* **Hands-Off Maintenance & Self-Updater:** 3-hour automated database snapshots (750 kept / ~94d retention), one-click atomic restore, container watchdog recovery, and automatic GitHub release detection with one-click self-updates.
