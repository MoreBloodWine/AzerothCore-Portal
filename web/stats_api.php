<?php
$sysTz = trim(@file_get_contents('/etc/timezone') ?: (getenv('TZ') ?: 'UTC'));
if (@date_default_timezone_set($sysTz) === false) date_default_timezone_set('UTC');
session_start();
header('Content-Type: application/json; charset=UTF-8');
if (empty($_SESSION['ac_admin'])) {
    http_response_code(403);
    echo json_encode(['ok' => false]);
    exit;
}
$idxRaw = @file_get_contents(__DIR__ . '/index.php') ?: '';
$dbPass = getenv('MYSQL_ROOT_PASSWORD') ?: '';
if ($dbPass === '' && preg_match('/\$DB_PASS\s*=\s*[\'"]([^\'"]+)[\'"]/', $idxRaw, $m)) {
    $dbPass = $m[1];
}
$appVer = preg_match("/define\('APP_VERSION',\s*'([^']+)'\)/", $idxRaw, $vm) ? $vm[1] : 'v1.0.2 - FINAL';
$uSt = is_file(__DIR__ . '/.update_state.json') ? json_decode(@file_get_contents(__DIR__ . '/.update_state.json'), true) : null;
$authDb = new mysqli('ac-database', 'root', $dbPass, 'acore_auth');
// Ensure Cross-Faction AH Bot (house 7) holds 15k-30k listings on Day-1 first boot
if (isset($authDb) && $authDb instanceof mysqli && !$authDb->connect_errno) {
    $_ahC = is_file("/ac_backups/.reset_schedule.json") ? json_decode((string)@file_get_contents("/ac_backups/.reset_schedule.json"), true) : null; $_ahA = !is_array($_ahC) || !array_key_exists("ah_auto", $_ahC) || !empty($_ahC["ah_auto"]); $_b0 = is_array($_ahC) && isset($_ahC["bot_min"]) ? intval($_ahC["bot_min"]) : 1500; $_b1 = is_array($_ahC) && isset($_ahC["bot_max"]) ? intval($_ahC["bot_max"]) : 2000; $_m0 = $_ahA ? max(1000, $_b0 * 15) : max(0, intval($_ahC["ah_min"] ?? 15000)); $_m1 = $_ahA ? max($_m0, $_b1 * 15) : max($_m0, intval($_ahC["ah_max"] ?? 30000)); @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=$_m0, maxitems=$_m1 WHERE auctionhouse=7 AND (minitems <> $_m0 OR maxitems <> $_m1)");
    @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=0, maxitems=0 WHERE auctionhouse IN (2,6) AND (minitems > 0 OR maxitems > 0)");
}
$charDb = new mysqli('ac-database', 'root', $dbPass, 'acore_characters');
if ($authDb->connect_error || $charDb->connect_error) {
    http_response_code(500);
    echo json_encode(['ok' => false]);
    exit;
}
$oRow = $authDb->query("SELECT MIN(a.id) AS oid FROM account a JOIN account_access aa ON a.id = aa.id WHERE aa.gmlevel >= 3 AND a.username NOT LIKE 'RNDBOT%' AND a.username NOT LIKE 'ADDCLASS%'")->fetch_assoc();
$ownerUid = intval($oRow['oid'] ?? 0);
$curU = strtoupper($_SESSION['ac_admin'] ?? '');
$cRow = $curU !== '' ? $authDb->query("SELECT id FROM account WHERE username = '" . $authDb->real_escape_string($curU) . "'")->fetch_assoc() : null;
$curUid = intval($cRow['id'] ?? 0);
$isOwnerApi = ($ownerUid > 0 && $curUid === $ownerUid);
$updAvail = $isOwnerApi && is_array($uSt) && !empty($uSt['available']) && version_compare(ltrim($uSt['latest'] ?? '', 'v'), ltrim($appVer, 'v'), '>');
$upRow = $authDb->query("SELECT starttime FROM uptime WHERE realmid = 1 ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
$uptimeSec = $upRow ? max(0, time() - intval($upRow['starttime'])) : 0;
$uptimeStr = sprintf('%sd %dh %dm', number_format(floor($uptimeSec/86400)), floor(($uptimeSec%86400)/3600), floor(($uptimeSec%3600)/60));

$onlineHumans = intval($charDb->query("SELECT COUNT(*) c FROM characters c JOIN acore_auth.account a ON c.account = a.id WHERE c.online = 1 AND UPPER(a.username) NOT LIKE 'RNDBOT%' AND UPPER(a.username) NOT LIKE 'ADDCLASS%'")->fetch_assoc()['c'] ?? 0);
$onlineBots = intval($charDb->query("SELECT COUNT(*) c FROM characters c JOIN acore_auth.account a ON c.account = a.id WHERE c.online = 1 AND (UPPER(a.username) LIKE 'RNDBOT%' OR UPPER(a.username) LIKE 'ADDCLASS%')")->fetch_assoc()['c'] ?? 0);
$humanAccs = intval($authDb->query("SELECT COUNT(*) c FROM account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) <> 'AC_MAINT_SOAP'")->fetch_assoc()['c'] ?? 0);
$humanChars = intval($charDb->query("SELECT COUNT(*) c FROM characters c JOIN acore_auth.account a ON c.account = a.id WHERE UPPER(a.username) NOT LIKE 'RNDBOT%' AND UPPER(a.username) NOT LIKE 'ADDCLASS%'")->fetch_assoc()['c'] ?? 0);
$lvl80Bots = intval($charDb->query("SELECT COUNT(*) c FROM characters c JOIN acore_auth.account a ON c.account = a.id WHERE c.level = 80 AND (UPPER(a.username) LIKE 'RNDBOT%' OR UPPER(a.username) LIKE 'ADDCLASS%')")->fetch_assoc()['c'] ?? 0);
$ahItems = intval($charDb->query("SELECT COUNT(*) c FROM auctionhouse")->fetch_assoc()['c'] ?? 0);
$guilds = intval($charDb->query("SELECT COUNT(*) c FROM guild")->fetch_assoc()['c'] ?? 0);

echo json_encode([
    'ok' => true,
    'uptime' => 'Uptime: ' . $uptimeStr,
    'realm_state' => (function() use ($authDb) {
        $cfg = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
        $dm = ($cfg['realm_mode'] ?? '') === 'dual';
        $pr = (($cfg['primary_realm'] ?? '') === 'pvp' || ($cfg['realm_mode'] ?? '') === 'single_pvp') ? 'pvp' : 'pve';
        $fl = [];
        $rs = @$authDb->query("SELECT id, flag FROM realmlist WHERE id IN (1, 2)");
        while ($rs && ($rr = $rs->fetch_assoc())) $fl[intval($rr['id'])] = intval($rr['flag']);
        $r1 = (($fl[1] ?? 2) === 0) && (($f1 = @fsockopen('ac-worldserver', 8085, $e1, $s1, 0.25)) ? (fclose($f1) || true) : false);
        if (!$dm) return 'Realm: ' . ($r1 ? 'Online' : 'Booting');
        $r2 = (($fl[2] ?? 2) === 0) && (($f2 = @fsockopen('ac-worldserver-pvp', 8085, $e2, $s2, 0.25)) ? (fclose($f2) || true) : false);
        $t1 = $pr === 'pvp' ? 'PvP' : 'PvE'; $t2 = $pr === 'pvp' ? 'PvE' : 'PvP';
        return $t1 . ': ' . ($r1 ? 'Online' : 'Booting') . ' &bull; ' . $t2 . ': ' . ($r2 ? 'Online' : 'Booting');
    })(),
    'realm_state_cls' => (function() use ($authDb) {
        $cfg = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
        $dm = ($cfg['realm_mode'] ?? '') === 'dual';
        $fl = [];
        $rs = @$authDb->query("SELECT id, flag FROM realmlist WHERE id IN (1, 2)");
        while ($rs && ($rr = $rs->fetch_assoc())) $fl[intval($rr['id'])] = intval($rr['flag']);
        $r1 = (($fl[1] ?? 2) === 0) && (($f1 = @fsockopen('ac-worldserver', 8085, $e1, $s1, 0.25)) ? (fclose($f1) || true) : false);
        if (!$dm) return $r1 ? 'b-on' : 'b-gm';
        $r2 = (($fl[2] ?? 2) === 0) && (($f2 = @fsockopen('ac-worldserver-pvp', 8085, $e2, $s2, 0.25)) ? (fclose($f2) || true) : false);
        return ($r1 && $r2) ? 'b-on' : (($r1 || $r2) ? 'b-gm' : 'b-ban');
    })(),
    'app_version' => $appVer,
    'update_available' => $updAvail,
    'cards' => [
        number_format($onlineHumans),
        number_format($onlineBots),
        number_format($humanAccs),
        number_format($humanChars),
        number_format($lvl80Bots),
        number_format($ahItems),
        number_format($guilds),
    ]
]);
