# Changelog

All notable changes to **AzerothCore Portal** will be documented in this file.

## [v1.0.2] - FINAL (2026-12-30)
* **Owner-Only Maintenance Suite (`Cron Schedules`, `Broadcast Messages` & `Database Backups`):** Consolidated **Database Backups & Atomic Restore**, a flexible **Server Reset Scheduler** (`Daily`, `Weekly`, or `Monthly` at any `HH:MM`, `1`–`30` min warning lead-time, custom `{cadence}`/`{time}`/`{mins}` SOAP broadcast templates, and instant live-draft **Test Broadcast**), and **DB Backup / Weekly Core Update** cron controls inside a dedicated `Maintenance` tab visible strictly to the Realm Owner—hiding the tab bar completely for non-Owner staff (`Mod`, `GM`, `Admin`).
* **Hardware-Aware Realm Identity, AI Bots & Player Capacity Controls:** Auto-detects host RAM & CPU threads (`/proc/meminfo` & `/proc/cpuinfo`) to dynamically scale the sweet-spot pill and live RAM/CPU/disk advisories; Added Owner-only controls in the `Maintenance` tab for **Realm Name**, **AI Bots Min/Max** (`playerbots.conf`), **Human Slot Cap** (`PlayerLimit` / `AC_PLAYER_LIMIT`), **Auto-Scaling AH Listings (`15×` Bots or manual `AH Min/Max`)**, and **Max Snapshots Kept**, keeping `32GB` defaults untouched while providing real-time RAM, disk footprint, retention-day, and restart advisories when scaling above defaults.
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
