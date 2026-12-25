#!/bin/bash
cd /volume1/docker/azerothcore || exit 1
# Enforce 20s logout timer for all accounts including GMs (remove RBAC perm 1 'Instant logout' from GM roles)
docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_auth -e "DELETE FROM rbac_linked_permissions WHERE linkedId = 1 AND id IN (192,193,194,195,196,197,198,199);"' >/dev/null 2>&1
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
# Auto-configure 3-faction AuctionHouseBot target pool (5k-10k per house = 15k-30k total)
AH_LOW=$(docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world -N -e "SELECT COUNT(*) FROM mod_auctionhousebot WHERE auctionhouse IN (2,6,7) AND (minitems < 5000 OR maxitems < 10000);"' 2>/dev/null)
if [ "${AH_LOW:-0}" -gt 0 ]; then
  docker exec ac-database sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world -e "UPDATE mod_auctionhousebot SET minitems=5000, maxitems=10000 WHERE auctionhouse IN (2,6,7);"' >/dev/null 2>&1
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
  python3 -c 'import urllib.request,json,zipfile,io,os,shutil; d="/volume1/docker/azerothcore/web/player_addons/Questie-335"; hdr={"User-Agent":"AC-Portal"}; r=json.loads(urllib.request.urlopen(urllib.request.Request("https://github.com",headers=hdr),timeout=20).read()); u=(r.get("assets") or [{}])[0].get("browser_download_url") or r.get("zipball_url"); z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(urllib.request.Request(u,headers=hdr),timeout=30).read())); t=d+"_tmp"; shutil.rmtree(t,ignore_errors=True); z.extractall(t); td=next((root for root,_,f in os.walk(t) if "Questie-335.toc" in f),None); td and (shutil.rmtree(d,ignore_errors=True),shutil.move(td,d)); shutil.rmtree(t,ignore_errors=True)' >/dev/null 2>&1 && chmod -R 775 /volume1/docker/azerothcore/web/player_addons/Questie-335
  python3 -c 'import urllib.request,zipfile,io,os,shutil; d="/volume1/docker/azerothcore/web/player_addons/CartoMapper"; u="https://"+"github"+".com/Zendevve/CartoMapper/archive/refs/heads/main.zip"; z=zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"AC-Portal"}),timeout=20).read())); t=d+"_tmp"; shutil.rmtree(t,ignore_errors=True); z.extractall(t); td=next((r for r,_,f in os.walk(t) if "CartoMapper.toc" in f),None); td and (shutil.rmtree(d,ignore_errors=True),shutil.move(td,d)); shutil.rmtree(t,ignore_errors=True)' >/dev/null 2>&1 && chmod -R 775 /volume1/docker/azerothcore/web/player_addons/CartoMapper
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
