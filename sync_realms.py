import json, os, re, shutil, socket, subprocess

cfg_path = "/volume1/docker/_git/.ac-runtime/backups/.reset_schedule.json"
rt_dir = "/volume1/docker/_git/.ac-runtime"
db_pw = "password"
if os.path.isfile(f"{rt_dir}/.env"):
    for ln in open(f"{rt_dir}/.env", encoding="utf-8", errors="ignore"):
        if ln.startswith("DOCKER_DB_ROOT_PASSWORD="):
            db_pw = ln.split("=", 1)[1].strip().strip('"').strip("'")
d = json.load(open(cfg_path, encoding="utf-8"))
rm = d.get("realm_mode", "single_pve")
r_count = max(1, int(d.get("realm_count") or (2 if rm == "dual" else 1)))
pr = d.get("primary_realm", "pvp" if rm == "single_pvp" else "pve")
rn1 = str(d.get("realm_name") or "AzerothCore").strip()[:32]
rn2 = str(d.get("realm_name_2") or (rn1 + " 2")).strip()[:32]
ahmin = max(0, int(d.get("ah_min", 22500)))
ahmax = max(ahmin, int(d.get("ah_max", 30000)))
bmin = max(0, int(d.get("bots_min", 60)))
bmax = max(bmin, int(d.get("bots_max", 80)))
fold_target = max(1, min(r_count, int(d.get("fold_target_realm") or 1)))

type_to_int = {"pve": 0, "pvp": 1, "rp": 6, "rppvp": 8, "0": 0, "1": 1, "6": 6, "8": 8}
r_names = {1: rn1, 2: rn2}
r_types = {1: type_to_int.get(str(pr).lower(), 0), 2: (0 if pr == "pvp" else 1)}
rmeta = d.get("realms_meta") if isinstance(d.get("realms_meta"), dict) else {}
for idx in range(1, r_count + 1):
    m = rmeta.get(str(idx)) if isinstance(rmeta.get(str(idx)), dict) else {}
    if m.get("name"):
        r_names[idx] = str(m["name"]).strip()[:32]
    elif idx not in r_names:
        r_names[idx] = f"{rn1} {idx}"
    if "type" in m and str(m["type"]).lower() in type_to_int:
        r_types[idx] = type_to_int[str(m["type"]).lower()]
    elif idx not in r_types:
        r_types[idx] = 0

def db_exec(sql, db="acore_auth", fetch=False):
    b64 = subprocess.check_output(["base64", "-w0"], input=sql.encode()).decode().strip()
    cmd = f'echo "{b64}" | base64 -d | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" {"-N " if fetch else ""}{db}'
    res = subprocess.run(["docker", "exec", "ac-database", "sh", "-c", cmd], capture_output=True, text=True)
    return res.stdout.strip() if fetch else (res.returncode == 0)

def port_in_use(p):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sk:
        sk.settimeout(0.15)
        if sk.connect_ex(("127.0.0.1", p)) == 0:
            return True
    out = subprocess.run(["ss", "-tlnH"], capture_output=True, text=True).stdout
    return bool(re.search(rf":{p}\b", out))

def char_db(i): return "acore_characters" if i == 1 else ("acore_characters_pvp" if i == 2 else f"acore_characters_{i}")
def world_db(i): return "acore_world" if i == 1 else ("acore_world_pvp" if i == 2 else f"acore_world_{i}")
def bots_db(i): return "acore_playerbots" if i == 1 else ("acore_playerbots_pvp" if i == 2 else f"acore_playerbots_{i}")
def etc_dir(i): return "etc" if i == 1 else ("etc_pvp" if i == 2 else f"etc_{i}")
def logs_dir(i): return "logs" if i == 1 else ("logs_pvp" if i == 2 else f"logs_{i}")
def svc_name(i): return "ac-worldserver" if i == 1 else ("ac-worldserver-pvp" if i == 2 else f"ac-worldserver-{i}")

pdel = d.get("pending_delete_realm")
if isinstance(pdel, dict) and int(pdel.get("del_id") or 0) >= 2:
    did = int(pdel["del_id"])
    ftg = int(pdel.get("fold_target") or 0)
    if ftg >= 1 and ftg != did:
        fold_target = ftg
    d.pop("pending_delete_realm", None)
    open(cfg_path, "w", encoding="utf-8").write(json.dumps(d, indent=4))

existing_ids_raw = db_exec("SELECT id FROM realmlist WHERE id > 1 ORDER BY id DESC;", fetch=True)
existing_ids = [int(x) for x in existing_ids_raw.splitlines() if x.strip().isdigit()]
tgt_cdb = char_db(fold_target)
for rid in existing_ids:
    if rid <= r_count:
        continue
    src_cdb = char_db(rid)
    if db_exec(f"SHOW DATABASES LIKE '{src_cdb}';", fetch=True):
        humans = int(db_exec(f"SELECT COUNT(*) FROM `{src_cdb}`.characters c JOIN acore_auth.account a ON c.account=a.id WHERE a.username NOT LIKE 'RNDBOT%' AND a.username NOT LIKE 'ADDCLASS%' AND UPPER(a.username)<>'AC_MAINT_SOAP';", fetch=True) or "0")
        if humans > 0:
            ts = subprocess.check_output(["date", "+%F_%H%M%S"]).decode().strip()
            subprocess.run(["sh", "-c", f'docker exec ac-database sh -c \'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --force --databases {tgt_cdb} {src_cdb}\' | gzip > "{rt_dir}/backups/pre_fold_r{rid}_to_r{fold_target}_{ts}.sql.gz"'])
            fold_sql = f"""
SET @g_off = (SELECT COALESCE(MAX(guid), 0) + 1000 FROM `{tgt_cdb}`.characters);
SET @i_off = (SELECT COALESCE(MAX(guid), 0) + 10000 FROM `{tgt_cdb}`.item_instance);
CREATE TEMPORARY TABLE tmp_fold_chars AS
SELECT c.guid AS old_guid, c.guid + @g_off AS new_guid, c.account,
       IF(EXISTS(SELECT 1 FROM `{tgt_cdb}`.characters x WHERE x.name = c.name), CONCAT(LEFT(c.name, 10), "_{rid}"), c.name) AS new_name,
       IF(EXISTS(SELECT 1 FROM `{tgt_cdb}`.characters x WHERE x.name = c.name), c.at_login | 1, c.at_login) AS new_at_login
FROM `{src_cdb}`.characters c JOIN acore_auth.account a ON c.account = a.id
WHERE a.username NOT LIKE "RNDBOT%" AND a.username NOT LIKE "ADDCLASS%" AND UPPER(a.username) <> "AC_MAINT_SOAP";
INSERT INTO `{tgt_cdb}`.characters SELECT t.new_guid, c.account, t.new_name, c.race, c.class, c.gender, c.level, c.xp, c.money, c.skin, c.face, c.hairStyle, c.hairColor, c.facialStyle, c.bankSlots, c.restState, c.playerFlags, c.position_x, c.position_y, c.position_z, c.map, c.instance_id, c.instance_mode_mask, c.orientation, c.taximask, 0, c.cinematic, c.totaltime, c.leveltime, c.rest_bonus, c.logout_time, c.is_logout_resting, c.resettalents_cost, c.resettalents_time, c.trans_x, c.trans_y, c.trans_z, c.trans_o, c.transguid, c.extra_flags, c.stable_slots, t.new_at_login, c.zone, c.death_expire_time, c.taxi_path, c.arenaPoints, c.totalHonorPoints, c.todayHonorPoints, c.yesterdayHonorPoints, c.totalKills, c.todayKills, c.yesterdayKills, c.chosenTitle, c.knownCurrencies, c.watchedFaction, c.drunk, c.health, c.power1, c.power2, c.power3, c.power4, c.power5, c.power6, c.power7, c.latency, c.talentGroupsCount, c.activeTalentGroup, c.exploredZones, c.equipmentCache, c.ammoId, c.knownTitles, c.actionBars, c.grantableLevels, c.order, c.creation_date, c.deleteInfos_Account, c.deleteInfos_Name, c.deleteDate FROM `{src_cdb}`.characters c JOIN tmp_fold_chars t ON c.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.item_instance SELECT ii.guid + @i_off, ii.itemEntry, t.new_guid, ii.creatorGuid, ii.giftCreatorGuid, ii.count, ii.duration, ii.charges, ii.flags, ii.enchantments, ii.randomPropertyId, ii.durability, ii.playedTime, ii.text FROM `{src_cdb}`.item_instance ii JOIN tmp_fold_chars t ON ii.owner_guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_inventory SELECT t.new_guid, ci.bag, ci.slot, ci.item + @i_off FROM `{src_cdb}`.character_inventory ci JOIN tmp_fold_chars t ON ci.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_spell SELECT t.new_guid, cs.spell, cs.active, cs.disabled FROM `{src_cdb}`.character_spell cs JOIN tmp_fold_chars t ON cs.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_skills SELECT t.new_guid, sk.skill, sk.value, sk.max FROM `{src_cdb}`.character_skills sk JOIN tmp_fold_chars t ON sk.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_queststatus SELECT t.new_guid, qs.quest, qs.status, qs.explored, qs.timer, qs.mobcount1, qs.mobcount2, qs.mobcount3, qs.mobcount4, qs.itemcount1, qs.itemcount2, qs.itemcount3, qs.itemcount4, qs.playercount FROM `{src_cdb}`.character_queststatus qs JOIN tmp_fold_chars t ON qs.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_queststatus_rewarded SELECT t.new_guid, qr.quest, qr.active FROM `{src_cdb}`.character_queststatus_rewarded qr JOIN tmp_fold_chars t ON qr.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_reputation SELECT t.new_guid, cr.faction, cr.standing, cr.flags FROM `{src_cdb}`.character_reputation cr JOIN tmp_fold_chars t ON cr.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_achievement SELECT t.new_guid, ca.achievement, ca.date FROM `{src_cdb}`.character_achievement ca JOIN tmp_fold_chars t ON ca.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_achievement_progress SELECT t.new_guid, cap.criteria, cap.counter, cap.date FROM `{src_cdb}`.character_achievement_progress cap JOIN tmp_fold_chars t ON cap.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_action SELECT t.new_guid, act.spec, act.button, act.action, act.type FROM `{src_cdb}`.character_action act JOIN tmp_fold_chars t ON act.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_talent SELECT t.new_guid, ct.spell, ct.spec FROM `{src_cdb}`.character_talent ct JOIN tmp_fold_chars t ON ct.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_glyphs SELECT t.new_guid, cg.spec, cg.glyph1, cg.glyph2, cg.glyph3, cg.glyph4, cg.glyph5, cg.glyph6 FROM `{src_cdb}`.character_glyphs cg JOIN tmp_fold_chars t ON cg.guid = t.old_guid;
INSERT IGNORE INTO `{tgt_cdb}`.character_homebind SELECT t.new_guid, ch.mapId, ch.zoneId, ch.posX, ch.posY, ch.posZ FROM `{src_cdb}`.character_homebind ch JOIN tmp_fold_chars t ON ch.guid = t.old_guid;
DELETE FROM `{src_cdb}`.character_inventory WHERE guid IN (SELECT old_guid FROM tmp_fold_chars);
DELETE FROM `{src_cdb}`.item_instance WHERE owner_guid IN (SELECT old_guid FROM tmp_fold_chars);
DELETE FROM `{src_cdb}`.characters WHERE guid IN (SELECT old_guid FROM tmp_fold_chars);
DROP TEMPORARY TABLE tmp_fold_chars;
"""
            db_exec(fold_sql, tgt_cdb)
    db_exec(f"DELETE FROM realmlist WHERE id = {rid};")
    subprocess.run(["docker", "stop", svc_name(rid)], capture_output=True)
    if rid >= 3:
        subprocess.run(["docker", "rm", "-f", svc_name(rid)], capture_output=True)

assigned_wports = {1: 8085}
assigned_sports = {1: 7879}
for line in db_exec("SELECT id, port FROM realmlist WHERE id BETWEEN 2 AND 5;", fetch=True).splitlines():
    parts = line.split()
    if len(parts) == 2 and parts[0].isdigit() and parts[1].isdigit() and not port_in_use(int(parts[1])):
        assigned_wports[int(parts[0])] = int(parts[1])

reserved_w = set(assigned_wports.values())
reserved_s = {7879}
for idx in range(2, r_count + 1):
    if idx == 2 and 2 not in assigned_wports:
        assigned_wports[2] = 8086
        reserved_w.add(8086)
    elif idx not in assigned_wports:
        cand = 8086
        while cand in reserved_w or port_in_use(cand):
            cand += 1
        assigned_wports[idx] = cand
        reserved_w.add(cand)
    cand_s = 7880 if idx == 2 else 7881
    while cand_s in reserved_s or (idx > 2 and port_in_use(cand_s)):
        cand_s += 1
    assigned_sports[idx] = cand_s
    reserved_s.add(cand_s)

extra_compose = []
for idx in range(1, r_count + 1):
    rname_esc = r_names[idx].replace("'", "''")
    rtype = r_types[idx]
    wport = assigned_wports[idx]
    sport = assigned_sports[idx]
    wdb, cdb, bdb = world_db(idx), char_db(idx), bots_db(idx)
    edir, ldir = f"{rt_dir}/env/dist/{etc_dir(idx)}", f"{rt_dir}/env/dist/{logs_dir(idx)}"
    os.makedirs(edir, exist_ok=True)
    os.makedirs(ldir, exist_ok=True)
    subprocess.run(["chown", "-R", "1000:1000", edir, ldir], capture_output=True)
    subprocess.run(["chmod", "-R", "777", edir, ldir], capture_output=True)
    if idx >= 2:
        ov_p = f"{rt_dir}/docker-compose.override.yml"
        if os.path.isfile(ov_p):
            ov_t = open(ov_p, encoding="utf-8").read()
            if "./etc/modules/playerbots.conf:/azerothcore/env/dist/etc/modules/playerbots.conf:ro" in ov_t:
                open(ov_p, "w", encoding="utf-8", newline="").write(ov_t.replace("./etc/modules/playerbots.conf:/azerothcore/env/dist/etc/modules/playerbots.conf:ro", "./env/dist/etc_pvp/modules/playerbots.conf:/azerothcore/env/dist/etc/modules/playerbots.conf:ro", 1))
        db_exec(f"CREATE DATABASE IF NOT EXISTS `{wdb}`; CREATE DATABASE IF NOT EXISTS `{cdb}`; CREATE DATABASE IF NOT EXISTS `{bdb}`;")
        dst_w = int(db_exec(f"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='{wdb}';", fetch=True) or "0")
        dst_c = int(db_exec(f"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='{cdb}';", fetch=True) or "0")
        dst_b = int(db_exec(f"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='{bdb}';", fetch=True) or "0")
        if dst_w == 0 or dst_c == 0 or dst_b == 0:
            db_exec("SET GLOBAL max_allowed_packet=1073741824;")
            if dst_w == 0:
                subprocess.run(["docker", "exec", "ac-database", "sh", "-c", f'mysqldump --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" acore_world | mysql --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" {wdb}'], capture_output=True)
            if dst_c == 0:
                subprocess.run(["docker", "exec", "ac-database", "sh", "-c", f'mysqldump --no-data -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" {cdb} && mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" acore_characters worldstates | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" {cdb}'], capture_output=True)
            if dst_b == 0:
                subprocess.run(["docker", "exec", "ac-database", "sh", "-c", f'mysqldump --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" acore_playerbots | mysql --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" {bdb}'], capture_output=True)
            for db_t, sub_t, cur_cnt in [(cdb, "db_characters", dst_c), (bdb, "db_playerbots", dst_b)]:
                if cur_cnt > 0:
                    continue
                sql_files = []
                alt_t = sub_t.replace("db_", "")
                for root_s in [f"{rt_dir}/data/sql/base/{sub_t}", f"{rt_dir}/data/sql/updates/{sub_t}"] + [
                    f"{rt_dir}/modules/{m}/data/sql/{d_t}/{st}"
                    for m in (sorted(os.listdir(f"{rt_dir}/modules")) if os.path.isdir(f"{rt_dir}/modules") else [])
                    for d_t in [sub_t, alt_t]
                    for st in ["base", "updates"]
                ]:
                    if os.path.isdir(root_s):
                        for r_dir, _, fns in os.walk(root_s):
                            for fn in sorted(fns):
                                if fn.endswith(".sql"):
                                    sql_files.append(f"{r_dir}/{fn}")
                for sf in sorted(sql_files):
                    with open(sf, "rb") as sfp:
                        subprocess.run(["docker", "exec", "-i", "ac-database", "sh", "-c", f'mysql --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" {db_t}'], stdin=sfp, capture_output=True)
            for _skip in []:
                if cur_cnt > 0:
                    continue
                sql_files = []
                alt_t = sub_t.replace("db_", "")
                for root_s in [f"{rt_dir}/data/sql/base/{sub_t}"] + [
                    f"{rt_dir}/modules/{m}/data/sql/{d_t}/{st}"
                    for m in (sorted(os.listdir(f"{rt_dir}/modules")) if os.path.isdir(f"{rt_dir}/modules") else [])
                    for d_t in [sub_t, alt_t]
                    for st in ["base"]
                ]:
                    if os.path.isdir(root_s):
                        for r_dir, _, fns in os.walk(root_s):
                            for fn in sorted(fns):
                                if fn.endswith(".sql"):
                                    sql_files.append(f"{r_dir}/{fn}")
                for sf in sorted(sql_files):
                    with open(sf, "rb") as sfp:
                        subprocess.run(["docker", "exec", "-i", "ac-database", "sh", "-c", f'mysql --max_allowed_packet=1G -uroot -p"$MYSQL_ROOT_PASSWORD" {db_t}'], stdin=sfp, capture_output=True)
        for cf in os.listdir(f"{rt_dir}/env/dist/etc"):
            src_f, dst_f = f"{rt_dir}/env/dist/etc/{cf}", f"{edir}/{cf}"
            if os.path.isfile(src_f) and not os.path.exists(dst_f):
                shutil.copy2(src_f, dst_f)
        os.makedirs(f"{edir}/modules", exist_ok=True)
        if os.path.isdir(f"{rt_dir}/etc/modules"):
            for mf in os.listdir(f"{rt_dir}/etc/modules"):
                src_m, dst_m = f"{rt_dir}/etc/modules/{mf}", f"{edir}/modules/{mf}"
                if mf.endswith(".conf") and os.path.isfile(src_m) and os.path.getsize(src_m) > 0:
                    shutil.copy2(src_m, dst_m)
        db_exec(f"INSERT INTO realmlist (id, name, address, localAddress, localSubnetMask, port, icon, flag, timezone, allowedSecurityLevel, population, gamebuild) SELECT {idx}, '{rname_esc}', address, localAddress, localSubnetMask, {wport}, {rtype}, 0, timezone, allowedSecurityLevel, 0, gamebuild FROM realmlist WHERE id=1 ON DUPLICATE KEY UPDATE name='{rname_esc}', port={wport}, icon={rtype};")
        db_exec(f"UPDATE `{wdb}`.mod_auctionhousebot SET minitems={ahmin}, maxitems={ahmax} WHERE auctionhouse=7;")
        db_exec(f"INSERT INTO `{wdb}`.command (name, security, help) VALUES ('gmqp', 1, 'Syntax: .gmqp $subcommand'), ('gmqp sync', 1, 'Syncs GMQuickPad account and character lists.'), ('gmqp next', 1, 'Fetches next page of GMQuickPad sync rows.') ON DUPLICATE KEY UPDATE security=1;")
    else:
        db_exec(f"UPDATE realmlist SET name='{rname_esc}', icon={rtype}, port=8085 WHERE id=1;")
    wconf = f"{edir}/worldserver.conf"
    if os.path.isfile(wconf):
        wc = open(wconf, encoding="utf-8", errors="ignore").read()
        wc = re.sub(r"^GameType\s*=.*$", f"GameType = {rtype}", wc, flags=re.M)
        wc = re.sub(r"^RealmID\s*=.*$", f"RealmID = {idx}", wc, flags=re.M)
        if idx >= 2:
            wc = re.sub(r"^LogsDir\s*=.*$", f'LogsDir = "/azerothcore/env/dist/{logs_dir(idx)}"', wc, flags=re.M)
        wc = re.sub(r"^SOAP\.Enabled\s*=.*$", "SOAP.Enabled = 1", wc, flags=re.M)
        wc = re.sub(r"^SOAP\.IP\s*=.*$", 'SOAP.IP = "0.0.0.0"', wc, flags=re.M)
        wc = re.sub(r"^SOAP\.Port\s*=.*$", "SOAP.Port = 7878", wc, flags=re.M)
        if idx >= 2:
            wc = re.sub(r"^Updates\.EnableDatabases\s*=.*$", "Updates.EnableDatabases = 15", wc, flags=re.M)
            wc = re.sub(r"^Updates\.AutoSetup\s*=.*$", "Updates.AutoSetup = 1", wc, flags=re.M)
        open(wconf, "w", encoding="utf-8").write(wc)
    if idx >= 2:
        extra_compose.append(f"""  {svc_name(idx)}:
    image: acore/ac-wotlk-worldserver:${{DOCKER_IMAGE_TAG:-master}}
    container_name: {svc_name(idx)}
    networks:
      - ac-network
    ports:
      - "{wport}:8085"
      - "{sport}:7878"
    mem_limit: 24g
    restart: unless-stopped
    volumes:
      - ./env/dist/{etc_dir(idx)}:/azerothcore/env/dist/etc
      - ./env/dist/{logs_dir(idx)}:/azerothcore/env/dist/{logs_dir(idx)}:delegated
      - ${{DOCKER_VOL_DATA:-ac-client-data}}:/azerothcore/env/dist/data/:ro
      - /etc/localtime:/etc/localtime:ro
      - /etc/timezone:/etc/timezone:ro
      - ./modules:/azerothcore/modules:ro
    environment:
      AC_REALM_ID: "{idx}"
      AC_DATA_DIR: "/azerothcore/env/dist/data"
      AC_LOGS_DIR: "/azerothcore/env/dist/{logs_dir(idx)}"
      AC_LOGIN_DATABASE_INFO: "ac-database;3306;root;${{DOCKER_DB_ROOT_PASSWORD:-password}};acore_auth"
      AC_WORLD_DATABASE_INFO: "ac-database;3306;root;${{DOCKER_DB_ROOT_PASSWORD:-password}};{wdb}"
      AC_CHARACTER_DATABASE_INFO: "ac-database;3306;root;${{DOCKER_DB_ROOT_PASSWORD:-password}};{cdb}"
      AC_PLAYERBOTS_DATABASE_INFO: "ac-database;3306;root;${{DOCKER_DB_ROOT_PASSWORD:-password}};{bdb}"
      AC_SOAP_ENABLED: "1"
      AC_SOAP_IP: "0.0.0.0"
      AC_PLAYERBOTS_RANDOM_BOT_ACCOUNT_PREFIX: "rndbot{idx}"
      AC_UPDATES_ENABLE_DATABASES: "15"
      AC_UPDATES_AUTO_SETUP: "1"
      AC_APPENDER_SERVER: "2,6,1,Server.log,w"
      AC_APPENDER_ERRORS: "2,3,1,Errors.log,w"
      AC_LOGGER_ROOT: "4,Console Server Errors"
      AC_LOGGER_SERVER: "6,Console Server Errors"
      AC_LOGGER_SCRIPTS: "2,Console Server Errors"
      AC_LOGGER_SQL_SQL: "2,Console Server Errors"
      AC_LOGGER_ENTITIES_PLAYER_CHEAT: "2,Console Server Errors"
      AC_LOGGER_MAPS: "2,Console Server Errors"
      AC_APPENDER_PLAYERBOTS: "2,6,1,Playerbots.log,w"
      AC_LOGGER_PLAYERBOTS: "6,Playerbots"
""")

subprocess.run(["docker", "exec", "ac-worldserver", "sed", "-i", f"s/^GameType[[:space:]]*=.*/GameType = {r_types[1]}/", "/azerothcore/env/dist/etc/worldserver.conf"], capture_output=True)
if extra_compose:
    open(f"{rt_dir}/docker-compose.multi.yml", "w", encoding="utf-8").write("services:\n" + "\n".join(extra_compose))
    subprocess.run(["sh", "-c", f'cd "{rt_dir}" && docker compose -f docker-compose.yml -f docker-compose.override.yml -f docker-compose.multi.yml up -d'], capture_output=True)

# 4. Scale Playerbots.RandomBotAccountCount across active realms (250 per realm) & enable AH seller
bot_acct_tot = max(250, bmax * 3 * r_count)
for _ri in range(1, r_count + 1):
    d_sub = etc_dir(_ri)
    pb_p = f"{rt_dir}/env/dist/{d_sub}/modules/playerbots.conf"
    if os.path.isfile(pb_p):
        pt = open(pb_p, encoding="utf-8", errors="ignore").read()
        pt = re.sub(r"^Playerbots\.RandomBotAccountCount\s*=.*$", f"Playerbots.RandomBotAccountCount = {bot_acct_tot}", pt, flags=re.M)
        _pfx = "RNDBOT" if d_sub == "etc" else f"RNDBOT{2 if d_sub == 'etc_pvp' else d_sub.split('_')[1]}_"
        pt = re.sub(r"^Playerbots\.RandomBotAccountPrefix\s*=.*$", f'Playerbots.RandomBotAccountPrefix = "{_pfx}"', pt, flags=re.M)
        open(pb_p, "w", encoding="utf-8").write(pt)
    ah_p = f"{rt_dir}/env/dist/{d_sub}/modules/mod_ahbot.conf"
    if os.path.isfile(ah_p):
        at = open(ah_p, encoding="utf-8", errors="ignore").read()
        at = re.sub(r"^AuctionHouseBot\.Seller\.Enabled\s*=.*$", "AuctionHouseBot.Seller.Enabled = 1", at, flags=re.M)
        open(ah_p, "w", encoding="utf-8").write(at)

subprocess.run(["docker", "restart", "ac-authserver"], capture_output=True)
