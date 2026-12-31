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
    for CTR in ac-worldserver ac-worldserver-pvp; do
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

if [ "$1" = "restart_warn" ] || [ "$1" = "test_warn" ]; then
    ENV_FILE="/volume1/docker/azerothcore/.soap_maint.env"
    [ -f "$ENV_FILE" ] || ENV_FILE="$(dirname "$(readlink -f "$0")")/.soap_maint.env"
    if [ ! -f "$ENV_FILE" ] && docker ps --format '{{.Names}}' | grep -qx 'ac-web' && docker ps --format '{{.Names}}' | grep -qx 'ac-database'; then
        NEW_PW=$(head -c 8 /dev/urandom | od -An -tx1 | tr -d ' \n')
        printf "SOAP_USER=AC_MAINT_SOAP\nSOAP_PASS=%s\n" "$NEW_PW" > "$ENV_FILE"
        chmod 600 "$ENV_FILE"
        PAIR=$(docker exec -e SOAP_U="AC_MAINT_SOAP" -e SOAP_P="$NEW_PW" ac-web php -r '$u=strtoupper(getenv("SOAP_U"));$p=strtoupper(getenv("SOAP_P"));$s=random_bytes(32);$g=gmp_init(7);$N=gmp_init("894B645E89E1535BBDAD5B8B290650530801B18EBFBF5E8FAB3C82872A3E9BB7",16);$h1=sha1("$u:$p",true);$h2=sha1($s.$h1,true);$x=gmp_import($h2,1,GMP_LSW_FIRST);$v=str_pad(gmp_export(gmp_powm($g,$x,$N),1,GMP_LSW_FIRST),32,"\0");echo bin2hex($s).":".bin2hex($v);')
        SALT=${PAIR%%:*}; VER=${PAIR##*:}
        docker exec ac-database sh -c "mysql -uroot -p\"$MYSQL_ROOT_PASSWORD\" -e \"DELETE FROM acore_auth.account_access WHERE id IN (SELECT id FROM acore_auth.account WHERE username='AC_MAINT_SOAP'); DELETE FROM acore_auth.account WHERE username='AC_MAINT_SOAP'; INSERT INTO acore_auth.account (username, salt, verifier, email, reg_mail, expansion) VALUES ('AC_MAINT_SOAP', UNHEX('$SALT'), UNHEX('$VER'), '', '', 2); INSERT INTO acore_auth.account_access (id, gmlevel, RealmID) VALUES (LAST_INSERT_ID(), 3, -1);\"" >/dev/null 2>&1 || true
    fi
    [ -f "$ENV_FILE" ] && . "$ENV_FILE"
    WARN_SEC=300
    FULL_MSG="Daily 6:00 AM maintenance — back in ~2 minutes!"
    if [ -f "/volume1/docker/azerothcore/backups/.reset_schedule.json" ]; then
        eval "$(python3 - << 'PY'
import json, datetime, shlex
d = json.load(open("/volume1/docker/azerothcore/backups/.reset_schedule.json"))
rt = d.get("reset_time", "06:00")
wm = max(1, min(30, int(d.get("warn_min", 5))))
t = datetime.datetime.strptime(rt, "%H:%M")
fq = d.get("freq", "daily").capitalize()
tlbl = t.strftime("%-I:%M %p")
tmpl = str(d.get("message") or "{cadence} {time} maintenance — back in ~2 minutes!")
rendered = tmpl.replace("{cadence}", fq).replace("{time}", tlbl).replace("{mins}", str(wm))
rendered = "".join(ch for ch in rendered if ch not in '<>&"')
print(f"WARN_SEC={wm*60}; FULL_MSG={shlex.quote(rendered)}")
PY
)"
    fi
    if [ "$1" = "test_warn" ]; then
        SOAP_CMD="announce [TEST] ${FULL_MSG}"
    else
        SOAP_CMD="server restart ${WARN_SEC} ${FULL_MSG}"
    fi
    if [ -n "$SOAP_USER" ] && [ -n "$SOAP_PASS" ]; then
        docker exec -e SOAP_U="$SOAP_USER" -e SOAP_P="$SOAP_PASS" -e SOAP_CMD="$SOAP_CMD" ac-worldserver bash -c '
            AUTH=$(printf "%s:%s" "$SOAP_U" "$SOAP_P" | base64 -w0)
            NS="http://""schemas.xmlsoap.org""/soap/envelope/"
            BODY="<?xml version=\"1.0\" encoding=\"UTF-8\"?><SOAP-ENV:Envelope xmlns:SOAP-ENV=\"$NS\" xmlns:ns1=\"urn:AC\"><SOAP-ENV:Body><ns1:executeCommand><command>${SOAP_CMD}</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>"
            LEN=${#BODY}
            exec 3<>/dev/tcp/127.0.0.1/7878
            printf "POST / HTTP/1.1\r\nHost: 127.0.0.1:7878\r\nAuthorization: Basic %s\r\nContent-Type: text/xml; charset=utf-8\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" "$AUTH" "$LEN" "$BODY" >&3
            cat <&3 >/dev/null
        ' >/dev/null 2>&1 || true
    fi
    exit 0
fi

# Sync Single (PvE/PvP) vs Dual-Realm (PvE + PvP) topology from .reset_schedule.json
if [ -f "$SCRIPT_DIR/backups/.reset_schedule.json" ]; then
    eval "$(python3 - << 'PY'
import json, shlex
d = json.load(open("/volume1/docker/azerothcore/backups/.reset_schedule.json"))
rm = d.get("realm_mode", "single_pve")
pr = d.get("primary_realm", "pvp" if rm == "single_pvp" else "pve")
rn = str(d.get("realm_name") or "AzerothCore").strip()[:28]
ahmin = max(0, int(d.get("ah_min", 22500)))
ahmax = max(ahmin, int(d.get("ah_max", 30000)))
print(f"R_MODE={shlex.quote(rm)}; R_PRIM={shlex.quote(pr)}; R_NAME={shlex.quote(rn)}; R_AHMIN={ahmin}; R_AHMAX={ahmax}")
PY
)"
    if [ "$R_PRIM" = "pvp" ]; then
        G1=1; I1=1; L1="PvP"; G2=0; I2=0; L2="PvE"
    else
        G1=0; I1=0; L1="PvE"; G2=1; I2=1; L2="PvP"
    fi
    docker exec ac-worldserver sed -i "s/^GameType[[:space:]]*=.*/GameType = ${G1}/" /azerothcore/env/dist/etc/worldserver.conf >/dev/null 2>&1 || true
    if [ "$R_MODE" = "dual" ]; then
        docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -e "CREATE DATABASE IF NOT EXISTS acore_world_pvp; CREATE DATABASE IF NOT EXISTS acore_characters_pvp; CREATE DATABASE IF NOT EXISTS acore_playerbots_pvp;"' >/dev/null 2>&1
        HAS_TBL=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=\x27acore_world_pvp\x27;"' 2>/dev/null)
        if [ "${HAS_TBL:-0}" -eq 0 ]; then
            docker exec ac-database sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world_pvp' >/dev/null 2>&1
            docker exec ac-database sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --no-data acore_characters | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters_pvp && mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters_pvp -e "INSERT IGNORE INTO active_arena_season SELECT * FROM acore_characters.active_arena_season;"' >/dev/null 2>&1
            docker exec ac-database sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --no-data acore_playerbots | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_playerbots_pvp' >/dev/null 2>&1
        fi
        SQL_B64=$(printf "UPDATE realmlist SET name='%s', icon=%s, port=8085 WHERE id=1; INSERT INTO realmlist (id, name, address, localAddress, localSubnetMask, port, icon, flag, timezone, allowedSecurityLevel, population, gamebuild) SELECT 2, '%s 2', address, localAddress, localSubnetMask, 8086, %s, 0, timezone, allowedSecurityLevel, 0, gamebuild FROM realmlist WHERE id=1 ON DUPLICATE KEY UPDATE name='%s 2', port=8086, icon=%s;" "$R_NAME" "$I1" "$R_NAME" "$I2" "$R_NAME" "$I2" | base64 -w0)
        docker exec -e SQL_B64="$SQL_B64" ac-database sh -c 'echo "$SQL_B64" | base64 -d | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth' >/dev/null 2>&1
        docker exec ac-database sh -c "mysql -uroot -p"\$MYSQL_ROOT_PASSWORD" acore_world_pvp -e 'UPDATE mod_auctionhousebot SET minitems=${R_AHMIN}, maxitems=${R_AHMAX} WHERE auctionhouse=7;'" >/dev/null 2>&1
        docker exec ac-worldserver-pvp sed -i "s/^GameType[[:space:]]*=.*/GameType = ${G2}/" /azerothcore/env/dist/etc/worldserver.conf >/dev/null 2>&1 || true
        cd "$SCRIPT_DIR" && docker compose -f docker-compose.yml -f docker-compose.override.yml --profile dual up -d ac-worldserver-pvp >/dev/null 2>&1 || true
        docker restart ac-authserver >/dev/null 2>&1 || true
    else
        SQL_B64=$(printf "UPDATE realmlist SET name='%s', icon=%s, port=8085 WHERE id=1; DELETE FROM realmlist WHERE id=2;" "$R_NAME" "$I1" | base64 -w0)
        docker exec -e SQL_B64="$SQL_B64" ac-database sh -c 'echo "$SQL_B64" | base64 -d | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth' >/dev/null 2>&1
        cd "$SCRIPT_DIR" && docker compose -f docker-compose.yml -f docker-compose.override.yml --profile dual stop ac-worldserver-pvp >/dev/null 2>&1 || true
        docker restart ac-authserver >/dev/null 2>&1 || true
    fi
fi
# Ensure SOAP is enabled and bound to 0.0.0.0 in worldserver.conf
docker exec ac-worldserver sed -i 's/^SOAP\.Enabled\s*=.*/SOAP.Enabled = 1/; s/^SOAP\.IP\s*=.*/SOAP.IP = "0.0.0.0"/; s/^SOAP\.AllowedIPs\s*=/#SOAP.AllowedIPs =/' /azerothcore/env/dist/etc/worldserver.conf >/dev/null 2>&1 || true
cd /volume1/docker/azerothcore || exit 1
# Enforce 20s logout timer for all accounts including GMs (remove RBAC perm 1 'Instant logout' from GM roles)
docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -e "DELETE FROM rbac_linked_permissions WHERE linkedId = 1 AND id IN (192,193,194,195,196,197,198,199);"' >/dev/null 2>&1
docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -e "INSERT IGNORE INTO rbac_linked_permissions (id, linkedId) SELECT r.id, p.linkedId FROM (SELECT 193 id UNION SELECT 194 UNION SELECT 195 UNION SELECT 197 UNION SELECT 198 UNION SELECT 199) r CROSS JOIN (SELECT 451 linkedId UNION SELECT 452 UNION SELECT 453 UNION SELECT 454) p;"' >/dev/null 2>&1
NEEDS_WS_RESTART=0
# Auto-bind AuctionHouseBot Account & GUID if unset (0)
AH_CONF="/volume1/docker/azerothcore/etc/modules/mod_ahbot.conf"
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
AH_LOW=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world -N -e "SELECT COUNT(*) FROM mod_auctionhousebot WHERE auctionhouse = 7 AND (minitems < 15000 OR maxitems < 30000);"' 2>/dev/null)
if [ "${AH_LOW:-0}" -gt 0 ]; then
  docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world -e "UPDATE mod_auctionhousebot SET minitems=15000, maxitems=30000 WHERE auctionhouse=7; UPDATE mod_auctionhousebot SET minitems=0, maxitems=0 WHERE auctionhouse IN (2,6);"' >/dev/null 2>&1
  NEEDS_WS_RESTART=1
fi
if [ "$NEEDS_WS_RESTART" -eq 1 ]; then
  docker restart ac-worldserver >/dev/null 2>&1
fi
docker exec ac-database sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --databases acore_auth acore_characters acore_playerbots' | gzip > /volume1/docker/azerothcore/backups/ac_backup_$(date +%F_%H%M).sql.gz && chmod 644 /volume1/docker/azerothcore/backups/ac_backup_*.sql.gz
ls -1t /volume1/docker/azerothcore/backups/ac_backup_*.sql.gz 2>/dev/null | tail -n +751 | xargs -r rm -f
if [ "$1" = "update" ]; then
  MOD_CHANGED=0
  for REPO_DIR in /volume1/docker/azerothcore /volume1/docker/azerothcore/modules/mod-playerbots /volume1/docker/azerothcore/modules/mod-transmog /volume1/docker/azerothcore/modules/mod-1v1-arena /volume1/docker/azerothcore/modules/mod-challenge-modes /volume1/docker/azerothcore/modules/mod-solocraft /volume1/docker/azerothcore/modules/mod-aoe-loot; do
    if [ -d "$REPO_DIR/.git" ]; then
      docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo fetch --depth 1 >/dev/null 2>&1
      DIFF=$(docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo rev-list HEAD..FETCH_HEAD --count 2>/dev/null || echo 0)
      if [ "${DIFF:-0}" -gt 0 ]; then
        docker run --rm -v "$REPO_DIR":/repo alpine/git -C /repo reset --hard FETCH_HEAD >/dev/null 2>&1
        MOD_CHANGED=1
      fi
    fi
  done
  sed -i 's/void OnPlayerResurrect(Player\* player, float \/\*restore_percent\*\/, bool \/\*applySickness\*\/) override/void OnPlayerResurrect(Player* player, float \/*restore_percent*\/, bool\& \/*applySickness*\/) override/' /volume1/docker/azerothcore/modules/mod-challenge-modes/src/ChallengeModes.cpp 2>/dev/null
  if [ "$MOD_CHANGED" -eq 1 ]; then
    docker compose -f docker-compose.yml -f docker-compose.override.yml up -d --build ac-worldserver
  fi
fi
BKP_CNT=$(ls -1 /volume1/docker/azerothcore/backups/ac_backup_*.sql.gz 2>/dev/null | wc -l); LAST_BKP=$(ls -1t /volume1/docker/azerothcore/backups/ac_backup_*.sql.gz 2>/dev/null | head -n1 | xargs -r basename); echo "{\"interval_hours\":3,\"max_keep\":750,\"count\":$BKP_CNT,\"last_file\":\"$LAST_BKP\"}" > /volume1/docker/azerothcore/web/.backup_meta.json && chmod 644 /volume1/docker/azerothcore/web/.backup_meta.json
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

