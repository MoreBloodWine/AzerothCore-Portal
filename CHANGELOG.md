# Changelog

All notable changes to **AzerothCore Portal** will be documented in this file.

## [v1.0.0] - 2026-12-14
* **Initial Release:** Self-hosted WotLK (3.3.5a) realm control, moderation, and 15-second live telemetry portal built for zero-dependency Docker deployments.
* **First-Boot Setup & Native SRP6 / 5-Tier RBAC:** Zero-config Owner registration gate on initial boot with full SRP6 login verification and Owner, Admin (GM 3), Game Master (GM 2), Moderator (GM 1), and Player (0) isolation (including automatic 30-player queue bypass for staff).
* **24/7 Autonomous World:** Coordinates 1,500–2,000 AI Playerbots (`mod-playerbots`) alongside an auto-bound, self-stocking 3-faction Auction House Bot (`mod-ah-bot`, 15k–30k listings).
* **Live SOAP Console & Telemetry:** Real-time worldserver command execution, 3-second live log streaming, and bulk account moderation controls.
* **Hands-Off Maintenance & Self-Updater:** 3-hour automated database snapshots (750 kept / ~94d retention), one-click atomic restore, container watchdog recovery, and automatic GitHub release detection with one-click self-updates.
