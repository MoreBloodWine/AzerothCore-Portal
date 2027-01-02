<?php
@ini_set('memory_limit', '512M');
header('Content-Type: application/json');
header('Cache-Control: no-store');
$authDb = @new mysqli('ac-database', 'root', 'password', 'acore_auth');
if ($authDb->connect_error) { echo json_encode(['ok' => false]); exit; }
require_once __DIR__ . '/auth_gate.php';
$db = $authDb;
$soapU = $db->real_escape_string(strtoupper(trim((string)(getenv('SOAP_USER') ?: 'AC_MAINT_SOAP'))));
$botIds = [];
$rs = @$db->query("SELECT id FROM account WHERE UPPER(username) REGEXP '^(RNDBOT|ADDCLASS)' OR username LIKE 'RNDBOT%' OR username LIKE 'ADDCLASS%' OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapU')");
while ($rs && ($r = $rs->fetch_row())) $botIds[] = intval($r[0]);
$bList = count($botIds) ? implode(',', $botIds) : '0';
$cfgPre = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
$rCountPre = max(1, min(5, intval($cfgPre['realm_count'] ?? (($cfgPre['realm_mode'] ?? '') === 'dual' ? 2 : 1))));
$charDbs = [];
for ($riDb = 1; $riDb <= $rCountPre; $riDb++) {
    $charDbs[] = ($riDb === 1) ? 'acore_characters' : (($riDb === 2) ? 'acore_characters_pvp' : ('acore_characters_' . $riDb));
}
$accRows = [];
$ar = @$db->query("SELECT id, online, last_login FROM account WHERE id IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapU'))");
while ($ar && ($row = $ar->fetch_assoc())) $accRows[intval($row['id'])] = ['on' => intval($row['online']) === 1 ? 1 : 0, 'll' => !empty($row['last_login']) ? date('n/j/y g:ia', strtotime($row['last_login'])) : 'Never'];
$charRows = []; $onMap = []; $bots = 0; $hChars = 0; $lvl80 = 0; $ah = 0; $guilds = 0;
foreach ($charDbs as $cdb) {
    $cr = @$db->query("SELECT c.account, c.name, c.level, c.online, c.money, c.totaltime, c.totalKills, COALESCE(cap.counter,0) AS pve_kills, COALESCE(qr.completed_quests,0) AS quests FROM `{$cdb}`.characters c LEFT JOIN `{$cdb}`.character_achievement_progress cap ON c.guid=cap.guid AND cap.criteria=4944 LEFT JOIN (SELECT guid, COUNT(*) AS completed_quests FROM `{$cdb}`.character_queststatus_rewarded GROUP BY guid) qr ON c.guid=qr.guid WHERE c.account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapU'))");
    while ($cr && ($row = $cr->fetch_assoc())) {
        if (intval($row['online']) === 1) { $onMap[intval($row['account'])] = 1; $accRows[intval($row['account'])]['on'] = 1; }
        $charRows[$row['name']] = $row;
    }
    $bots += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE online=1 AND account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) LIKE 'RNDBOT%' OR UPPER(username) LIKE 'ADDCLASS%' OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapU'))")->fetch_assoc()['c'] ?? 0);
    $hChars += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapU'))")->fetch_assoc()['c'] ?? 0);
    $lvl80 += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) LIKE 'RNDBOT%' OR UPPER(username) LIKE 'ADDCLASS%' OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapU')) AND level=80")->fetch_assoc()['c'] ?? 0);
    $ah += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.auctionhouse")->fetch_assoc()['c'] ?? 0);
    $guilds += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.guild")->fetch_assoc()['c'] ?? 0);
}
$hAccs = count($accRows);
$cfg = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
$mode = $cfg['realm_mode'] ?? 'single_pve';
$rCount = max(1, min(5, intval($cfg['realm_count'] ?? ($mode === 'dual' ? 2 : 1))));
$prim = (($cfg['primary_realm'] ?? '') === 'pvp' || $mode === 'single_pvp') ? 'pvp' : 'pve';
$t1 = $prim === 'pvp' ? 'PvP' : 'PvE'; $t2 = $prim === 'pvp' ? 'PvE' : 'PvP';
$fl = []; $ic = []; $fr = @$db->query("SELECT id, flag, icon FROM realmlist WHERE id BETWEEN 1 AND 5");
while ($fr && ($r = $fr->fetch_assoc())) { $fl[intval($r['id'])] = intval($r['flag']); $ic[intval($r['id'])] = intval($r['icon']); }
$fmtU = function($row) { $s = $row ? max(0, time() - intval($row['starttime'])) : 0; return sprintf('%sd %dh %dm', number_format(floor($s/86400)), floor(($s%86400)/3600), floor(($s%3600)/60)); };
$rBadges = [];
$typeLblMap = [0 => 'PvE', 1 => 'PvP', 6 => 'RP', 8 => 'RP-PvP'];
for ($ri = 1; $ri <= 5; $ri++) {
    if ($ri <= $rCount) {
        $wsHost = ($ri === 1) ? 'ac-worldserver' : (($ri === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $ri));
        $isUp = (($fl[$ri] ?? 2) === 0) && (($fp = @fsockopen($wsHost, 8085, $e, $s, 0.20)) ? (fclose($fp) || true) : false);
        $ur = @$db->query("SELECT starttime FROM uptime WHERE realmid={$ri} ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
        $defTag = ($ri === 1) ? $t1 : (($ri === 2) ? $t2 : 'PvE');
        $rTag = isset($ic[$ri]) ? ($typeLblMap[$ic[$ri]] ?? $defTag) : $defTag;
        $rBadges[$ri] = ['act' => true, 'txt' => $rTag . ': ' . ($isUp ? ('Online &bull; ' . $fmtU($ur)) : 'Booting'), 'cls' => $isUp ? 'b-on' : 'b-gm'];
    } else {
        $rBadges[$ri] = ['act' => false, 'txt' => 'Realm ' . $ri . ': Inactive', 'cls' => 'b-off'];
    }
}
$ver = 'v1.1.1';
if (preg_match("/define\('APP_VERSION',\s*'(v[0-9.]+)'\)/", (string)@file_get_contents(__DIR__ . '/index.php'), $vm)) $ver = $vm[1];
$upd = is_file('/ac_backups/.update_state.json') ? (json_decode((string)@file_get_contents('/ac_backups/.update_state.json'), true) ?: []) : [];
echo json_encode([
    'ok' => true, 'app_version' => $ver, 'update_available' => !empty($upd['available']),
    'r1_txt' => $rBadges[1]['txt'], 'r1_cls' => $rBadges[1]['cls'],
    'r2_txt' => $rBadges[2]['txt'] ?? '', 'r2_cls' => $rBadges[2]['cls'] ?? 'b-gm',
    'r_badges' => $rBadges,
    'acc_online' => $accRows, 'chars' => $charRows,
    'cards' => [number_format(count($onMap)), number_format($bots), number_format($hAccs), number_format($hChars), number_format($lvl80), number_format($ah), number_format($guilds)]
]);
