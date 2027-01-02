#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
chown -R root:33 "$SCRIPT_DIR/backups" "$SCRIPT_DIR/etc/modules/playerbots.conf" 2>/dev/null || true
chmod 775 "$SCRIPT_DIR/backups" 2>/dev/null || true
chmod 664 "$SCRIPT_DIR/backups/.reset_schedule"* "$SCRIPT_DIR/etc/modules/playerbots.conf" 2>/dev/null || true
[ -f "$SCRIPT_DIR/.soap_maint.env" ] && cp -f "$SCRIPT_DIR/.soap_maint.env" "$SCRIPT_DIR/backups/.soap_maint.env" && chown root:33 "$SCRIPT_DIR/backups/.soap_maint.env" && chmod 640 "$SCRIPT_DIR/backups/.soap_maint.env" 2>/dev/null || true

if [ "$1" = "apply_now" ]; then
    ENV_FILE="$SCRIPT_DIR/.soap_maint.env"
    [ -f "$ENV_FILE" ] && . "$ENV_FILE"
    MSG="Realm configuration updated - server restarting in 5 minutes to apply new settings. Please wrap up and find a safe spot!"
    for CTR in $(docker ps --format '{{.Names}}' | grep '^ac-worldserver'); do
        if docker ps --format '{{.Names}}' | grep -qx "$CTR" && [ -n "$SOAP_USER" ] && [ -n "$SOAP_PASS" ]; then
            docker exec -e SOAP_U="$SOAP_USER" -e SOAP_P="$SOAP_PASS" -e SOAP_CMD="server restart 300 $MSG" "$CTR" bash -c '
                AUTH=$(printf "%s:%s" "$SOAP_U" "$SOAP_P" | base64 -w0)
                NS="http://""schemas.xmlsoap.org""/soap/envelope/"
                BODY="<?xml version="1.0" encoding="UTF-8"?><SOAP-ENV:Envelope xmlns:SOAP-ENV="$NS" xmlns:ns1="urn:AC"><SOAP-ENV:Body><ns1:executeCommand><command>${SOAP_CMD}</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>"
                exec 3<>/dev/tcp/127.0.0.1/7878
                printf "POST / HTTP/1.1
Host: 127.0.0.1:7878
Authorization: Basic %s
Content-Type: text/xml; charset=utf-8
Content-Length: %d
Connection: close

%s" "$AUTH" "${#BODY}" "$BODY" >&3
                cat <&3 >/dev/null
            ' >/dev/null 2>&1 || true
        fi
    done
    exit 0
fi

if [ "$1" = "sync_cron" ]; then
    SELF_PATH="$(readlink -f "$0")"
    BKP_DIR="${BACKUP_DIR:-$(dirname "$SELF_PATH")/backups}"
    [ -d "/volume1/docker/_git/.ac-runtime/backups" ] && BKP_DIR="/volume1/docker/_git/.ac-runtime/backups"
    python3 - "$SELF_PATH" "$BKP_DIR" << 'PY'
import json, subprocess, os, sys
sh, bdir = sys.argv[1], sys.argv[2]
cfg = os.path.join(bdir, ".reset_schedule.json")
d = json.load(open(cfg)) if os.path.isfile(cfg) else {}
bkp_h = max(1, min(24, int(d.get("backup_hours", 3))))
upd_en = bool(d.get("upd_enabled", True))
upd_dow = max(0, min(6, int(d.get("upd_dow", 0))))
upd_h, upd_m = [int(x) for x in str(d.get("upd_time", "04:00")).split(":")]
is_dual = (str(d.get("realm_mode", "single")) == "dual")
cur = subprocess.run(["crontab", "-l"], capture_output=True, text=True).stdout.splitlines()
keep = [ln for ln in cur if "auto_maintain.sh" not in ln]
keep.append(f"* * * * * [ -f {bdir}/.reset_schedule_dirty ] && {sh} sync_cron")
keep.append(f"0 */{bkp_h} * * * {sh} backup")
if upd_en:
    keep.append(f"{upd_m} {upd_h} * * {upd_dow} {sh} update")
rcfg = d.get("realms") if isinstance(d.get("realms"), dict) else {}
for rid in (["1", "2"] if is_dual else ["1"]):
    rc = rcfg.get(rid) if isinstance(rcfg.get(rid), dict) else (d if rid == "1" else {})
    if not bool(rc.get("enabled", False)):
        continue
    freq = str(rc.get("freq", "daily"))
    dow = max(0, min(6, int(rc.get("dow", 0))))
    dom = max(1, min(28, int(rc.get("dom", 1))))
    rh, rm = [int(x) for x in str(rc.get("reset_time", "06:00")).split(":")]
    wm = max(1, min(30, int(rc.get("warn_min", 5))))
    wh, wmin = divmod((rh * 60 + rm - wm) % 1440, 60)
    if freq == "weekly":
        keep.append(f"{wmin} {wh} * * {dow} {sh} restart_warn {rid}")
    elif freq == "monthly":
        keep.append(f"{wmin} {wh} {dom} * * {sh} restart_warn {rid}")
    else:
        keep.append(f"{wmin} {wh} * * * {sh} restart_warn {rid}")
subprocess.run(["crontab", "-"], input="\n".join(keep) + "\n", text=True, check=True)
PY
    docker restart ac-authserver >/dev/null 2>&1 || true
    rm -f "$BKP_DIR/.reset_schedule_dirty"
    exit 0
fi

if [ "$1" = "restart_warn" ] || [ "$1" = "test_warn" ]; then
    TARGET_REALM="${2:-all}"
    BKP_DIR="${BACKUP_DIR:-$(dirname "$(readlink -f "$0")")/backups}"
    [ -d "/volume1/docker/_git/.ac-runtime/backups" ] && BKP_DIR="/volume1/docker/_git/.ac-runtime/backups"
    [ -f "$BKP_DIR/.soap_maint.env" ] && . "$BKP_DIR/.soap_maint.env"
    eval "$(python3 - "$BKP_DIR" "$TARGET_REALM" << 'PY'
import json, datetime, os, sys
bdir, tr = sys.argv[1], sys.argv[2]
cfg = os.path.join(bdir, ".reset_schedule.json")
d = json.load(open(cfg)) if os.path.isfile(cfg) else {}
rc = (d.get("realms") or {}).get(tr, d) if tr in ("1", "2") else d
freq = str(rc.get("freq", "daily")).capitalize()
rt = str(rc.get("reset_time", "06:00"))
wm = max(1, min(30, int(rc.get("warn_min", 5))))
msg = str(rc.get("message", "{cadence} {time} maintenance — back in ~2 minutes!"))
try:
    hh, mm = [int(x) for x in rt.split(":")]
    t_disp = datetime.time(hh, mm).strftime("%-I:%M %p")
except Exception:
    t_disp = rt
msg = msg.replace("{cadence}", freq).replace("{time}", t_disp).replace("{mins}", str(wm))
msg = "".join(ch for ch in msg.replace("—", "-").replace("–", "-") if ch not in '<>&"')
print(f"WARN_SEC={wm*60+1}")
print("FINAL_MSG=" + repr(msg))
PY
)"
    [ -z "$WARN_SEC" ] && WARN_SEC=301
    [ -z "$FINAL_MSG" ] && FINAL_MSG="Scheduled maintenance - back in ~2 minutes!"
    SOAP_CMD="server restart ${WARN_SEC} ${FINAL_MSG}"
    [ "$1" = "test_warn" ] && SOAP_CMD="announce [TEST] ${FINAL_MSG}"
    if [ -n "$SOAP_USER" ] && [ -n "$SOAP_PASS" ]; then
        if [ "$TARGET_REALM" = "1" ]; then CTRS="ac-worldserver"
        elif [ "$TARGET_REALM" = "2" ]; then CTRS="ac-worldserver-pvp"
        else CTRS=$(docker ps --format '{{.Names}}' | grep '^ac-worldserver'); fi
        for CTR in $CTRS; do
            docker exec -e SOAP_U="$SOAP_USER" -e SOAP_P="$SOAP_PASS" -e SOAP_CMD="$SOAP_CMD" "$CTR" bash -c '
                AUTH=$(printf "%s:%s" "$SOAP_U" "$SOAP_P" | base64 -w0); NS="http://""schemas.xmlsoap.org""/soap/envelope/"
                BODY="<?xml version=\\"1.0\\" encoding=\\"UTF-8\\"?><SOAP-ENV:Envelope xmlns:SOAP-ENV=\\"$NS\\" xmlns:ns1=\\"urn:AC\\"><SOAP-ENV:Body><ns1:executeCommand><command>${SOAP_CMD}</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>"
                exec 3<>/dev/tcp/127.0.0.1/7878
                printf "POST / HTTP/1.1\\r\\nHost: 127.0.0.1:7878\\r\\nAuthorization: Basic %s\\r\\nContent-Type: text/xml; charset=utf-8\\r\\nContent-Length: %d\\r\\nConnection: close\\r\\n\\r\\n%s" "$AUTH" "${#BODY}" "$BODY" >&3; cat <&3 >/dev/null
            ' >/dev/null 2>&1 || true
        done
    fi
    exit 0
fi

# Sync Single (PvE/PvP) vs Dual-Realm (PvE + PvP) topology from .reset_schedule.json
if [ -f "$SCRIPT_DIR/backups/.reset_schedule.json" ] && [ -f "$SCRIPT_DIR/sync_realms.py" ]; then
    python3 "$SCRIPT_DIR/sync_realms.py" >/dev/null 2>&1 || true
fi
# Ensure SOAP is enabled and bound to 0.0.0.0 in worldserver.conf
docker exec ac-worldserver sed -i 's/^SOAP\.Enabled\s*=.*/SOAP.Enabled = 1/; s/^SOAP\.IP\s*=.*/SOAP.IP = "0.0.0.0"/; s/^SOAP\.AllowedIPs\s*=/#SOAP.AllowedIPs =/' /azerothcore/env/dist/etc/worldserver.conf >/dev/null 2>&1 || true
cd /volume1/docker/_git/AzerothCore-Portal-git || exit 1
# Enforce 20s logout timer for all accounts including GMs (remove RBAC perm 1 'Instant logout' from GM roles)
docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -e "DELETE FROM rbac_linked_permissions WHERE linkedId = 1 AND id IN (192,193,194,195,196,197,198,199);"' >/dev/null 2>&1
docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -e "INSERT IGNORE INTO rbac_linked_permissions (id, linkedId) SELECT r.id, p.linkedId FROM (SELECT 193 id UNION SELECT 194 UNION SELECT 195 UNION SELECT 197 UNION SELECT 198 UNION SELECT 199) r CROSS JOIN (SELECT 451 linkedId UNION SELECT 452 UNION SELECT 453 UNION SELECT 454) p;"' >/dev/null 2>&1
NEEDS_WS_RESTART=0
# Auto-bind AuctionHouseBot Account & GUID if unset (0)
AH_CONF="/volume1/docker/_git/.ac-runtime/etc/modules/mod_ahbot.conf"
if [ -f "$AH_CONF" ] && grep -qE "^AuctionHouseBot\.(Account|GUID) = 0$" "$AH_CONF"; then
  ROW=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters -N -e "SELECT account, guid FROM characters LIMIT 1;"' 2>/dev/null)
  AH_ACC=$(echo "$ROW" | awk '{print $1}')
  AH_GUID=$(echo "$ROW" | awk '{print $2}')
  if [ -n "$AH_ACC" ] && [ -n "$AH_GUID" ]; then
    sed -i "s/^AuctionHouseBot\.Account = .*/AuctionHouseBot.Account = $AH_ACC/; s/^AuctionHouseBot\.GUID = .*/AuctionHouseBot.GUID = $AH_GUID/" "$AH_CONF"
    NEEDS_WS_RESTART=1
  fi
fi
# Auto-configure Cross-Faction AuctionHouseBot target pool (15k-30k on shared house 7)
TARGET_AH_MIN=${R_AHMIN:-22500}
TARGET_AH_MAX=${R_AHMAX:-30000}
docker exec ac-database sh -c "mysql -uroot -p\"\$MYSQL_ROOT_PASSWORD\" acore_world -e 'UPDATE mod_auctionhousebot SET minitems=${TARGET_AH_MIN}, maxitems=${TARGET_AH_MAX} WHERE auctionhouse=7 AND (minitems <> ${TARGET_AH_MIN} OR maxitems <> ${TARGET_AH_MAX}); UPDATE mod_auctionhousebot SET minitems=0, maxitems=0 WHERE auctionhouse IN (2,6) AND (minitems > 0 OR maxitems > 0);'" >/dev/null 2>&1 || true
if [ "$NEEDS_WS_RESTART" -eq 1 ]; then
  docker restart ac-worldserver >/dev/null 2>&1
fi
docker exec ac-database sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --force --databases acore_auth acore_characters acore_characters_pvp acore_playerbots' | gzip > /volume1/docker/_git/.ac-runtime/backups/ac_backup_$(date +%F_%H%M).sql.gz && chmod 644 /volume1/docker/_git/.ac-runtime/backups/ac_backup_*.sql.gz
ls -1t /volume1/docker/_git/.ac-runtime/backups/ac_backup_*.sql.gz 2>/dev/null | tail -n +751 | xargs -r rm -f
if [ "$1" = "update" ]; then
  MOD_CHANGED=0
  for REPO_DIR in /volume1/docker/_git/AzerothCore-Portal-git /volume1/docker/_git/.ac-runtime/modules/mod-playerbots /volume1/docker/_git/.ac-runtime/modules/mod-transmog /volume1/docker/_git/.ac-runtime/modules/mod-1v1-arena /volume1/docker/_git/.ac-runtime/modules/mod-challenge-modes /volume1/docker/_git/.ac-runtime/modules/mod-solocraft /volume1/docker/_git/.ac-runtime/modules/mod-aoe-loot; do
    if [ -d "$REPO_DIR/.git" ]; then
      docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo fetch --depth 1 >/dev/null 2>&1
      DIFF=$(docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo rev-list HEAD..FETCH_HEAD --count 2>/dev/null || echo 0)
      if [ "${DIFF:-0}" -gt 0 ]; then
        docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo reset --hard FETCH_HEAD >/dev/null 2>&1
        MOD_CHANGED=1
      fi
    fi
  done
  sed -i 's/void OnPlayerResurrect(Player\* player, float \/\*restore_percent\*\/, bool \/\*applySickness\*\/) override/void OnPlayerResurrect(Player* player, float \/*restore_percent*\/, bool\& \/*applySickness*\/) override/' /volume1/docker/_git/.ac-runtime/modules/mod-challenge-modes/src/ChallengeModes.cpp 2>/dev/null
  if [ "$MOD_CHANGED" -eq 1 ]; then
    docker compose -f docker-compose.yml -f docker-compose.override.yml up -d --build ac-worldserver
  fi
fi
BKP_CNT=$(ls -1 /volume1/docker/_git/.ac-runtime/backups/ac_backup_*.sql.gz 2>/dev/null | wc -l); LAST_BKP=$(ls -1t /volume1/docker/_git/.ac-runtime/backups/ac_backup_*.sql.gz 2>/dev/null | head -n1 | xargs -r basename); echo "{\"interval_hours\":3,\"max_keep\":750,\"count\":$BKP_CNT,\"last_file\":\"$LAST_BKP\"}" > $BACKUP_DIR/.backup_meta.json && chmod 644 $BACKUP_DIR/.backup_meta.json
WS_STATE=$(docker inspect -f '{{.State.Status}}' ac-worldserver 2>/dev/null)
if [ "$WS_STATE" != "running" ]; then
  docker compose -f docker-compose.yml -f docker-compose.override.yml up -d ac-worldserver
else
  UP_SEC=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -N -e "SELECT UNIX_TIMESTAMP() - COALESCE(MAX(starttime), UNIX_TIMESTAMP()) FROM uptime WHERE realmid=1;"' 2>/dev/null)
  BOT_ON=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters -N -e "SELECT COUNT(*) FROM characters c JOIN acore_auth.account a ON c.account=a.id WHERE c.online=1 AND (a.username LIKE '\''RNDBOT%'\'' OR a.username LIKE '\''ADDCLASS%'\'');"' 2>/dev/null)
  if [ "${UP_SEC:-0}" -gt 2400 ] && [ "${BOT_ON:-1}" -eq 0 ]; then
    docker restart ac-worldserver
  fi
fi

