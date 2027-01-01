<?php
header('Content-Type: application/json');
header('Cache-Control: no-store');
$authDb = @new mysqli('ac-database', 'root', 'password', 'acore_auth');
if ($authDb->connect_error) { echo json_encode(['ok' => false]); exit; }
require_once __DIR__ . '/auth_gate.php';
$db = $authDb;
$soapU = $db->real_escape_string(strtoupper(trim((string)(getenv('SOAP_USER') ?: 'AC_MAINT_SOAP'))));
$botIds = [];
$rs = @$db->query("SELECT id FROM account WHERE username LIKE 'RNDBOT%' OR username LIKE 'ADDCLASS%' OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapU')");
while ($rs && ($r = $rs->fetch_row())) $botIds[] = intval($r[0]);
$bList = count($botIds) ? implode(',', $botIds) : '0';
$charDbs = ['acore_characters'];
$dbr = @$db->query("SHOW DATABASES");
while ($dbr && ($dr = $dbr->fetch_row())) { if (strpos($dr[0], 'acore_characters_') === 0) $charDbs[] = $dr[0]; }
$accRows = [];
$ar = @$db->query("SELECT id, last_login FROM account WHERE id NOT IN ($bList)");
while ($ar && ($row = $ar->fetch_assoc())) $accRows[intval($row['id'])] = ['on' => 0, 'll' => !empty($row['last_login']) ? date('n/j/y g:ia', strtotime($row['last_login'])) : 'Never'];
$charRows = []; $onMap = []; $bots = 0; $hChars = 0; $lvl80 = 0; $ah = 0; $guilds = 0;
foreach ($charDbs as $cdb) {
    $cr = @$db->query("SELECT c.account, c.name, c.level, c.online, c.money, c.totaltime, c.totalKills, COALESCE(cap.counter,0) AS pve_kills, COALESCE(qr.completed_quests,0) AS quests FROM `{$cdb}`.characters c LEFT JOIN `{$cdb}`.character_achievement_progress cap ON c.guid=cap.guid AND cap.criteria=4944 LEFT JOIN (SELECT guid, COUNT(*) AS completed_quests FROM `{$cdb}`.character_queststatus_rewarded GROUP BY guid) qr ON c.guid=qr.guid WHERE c.account NOT IN ($bList)");
    while ($cr && ($row = $cr->fetch_assoc())) {
        if (intval($row['online']) === 1) { $onMap[intval($row['account'])] = 1; $accRows[intval($row['account'])]['on'] = 1; }
        $charRows[$row['name']] = $row;
    }
    $bots += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE online=1 AND account IN ($bList)")->fetch_assoc()['c'] ?? 0);
    $hChars += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE account NOT IN ($bList)")->fetch_assoc()['c'] ?? 0);
    $lvl80 += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.characters WHERE account IN ($bList) AND level=80")->fetch_assoc()['c'] ?? 0);
    $ah += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.auctionhouse")->fetch_assoc()['c'] ?? 0);
    $guilds += intval(@$db->query("SELECT COUNT(*) c FROM `{$cdb}`.guild")->fetch_assoc()['c'] ?? 0);
}
$hAccs = count($accRows);
$cfg = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
$mode = $cfg['realm_mode'] ?? 'single_pve';
$prim = (($cfg['primary_realm'] ?? '') === 'pvp' || $mode === 'single_pvp') ? 'pvp' : 'pve';
$t1 = $prim === 'pvp' ? 'PvP' : 'PvE'; $t2 = $prim === 'pvp' ? 'PvE' : 'PvP';
$fl = []; $fr = @$db->query("SELECT id, flag FROM realmlist WHERE id IN (1, 2)");
while ($fr && ($r = $fr->fetch_assoc())) $fl[intval($r['id'])] = intval($r['flag']);
$up1 = (($fl[1] ?? 2) === 0) && (($fp = @fsockopen('ac-worldserver', 8085, $e, $s, 0.25)) ? (fclose($fp) || true) : false);
$up2 = ($mode === 'dual') ? ((($fl[2] ?? 2) === 0) && (($fp = @fsockopen('ac-worldserver-pvp', 8085, $e, $s, 0.25)) ? (fclose($fp) || true) : false)) : false;
$u1 = @$db->query("SELECT starttime FROM uptime WHERE realmid=1 ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
$u2 = @$db->query("SELECT starttime FROM uptime WHERE realmid=2 ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
$fmtU = function($row) { $s = $row ? max(0, time() - intval($row['starttime'])) : 0; return sprintf('%sd %dh %dm', number_format(floor($s/86400)), floor(($s%86400)/3600), floor(($s%3600)/60)); };
$ver = 'v1.1.0';
if (preg_match("/define\('APP_VERSION',\s*'(v[0-9.]+)'\)/", (string)@file_get_contents(__DIR__ . '/index.php'), $vm)) $ver = $vm[1];
$upd = is_file('/ac_backups/.update_state.json') ? (json_decode((string)@file_get_contents('/ac_backups/.update_state.json'), true) ?: []) : [];
echo json_encode([
    'ok' => true, 'app_version' => $ver, 'update_available' => !empty($upd['available']),
    'r1_txt' => $t1 . ': ' . ($up1 ? ('Online &bull; ' . $fmtU($u1)) : 'Booting'), 'r1_cls' => $up1 ? 'b-on' : 'b-gm',
    'r2_txt' => $t2 . ': ' . ($up2 ? ('Online &bull; ' . $fmtU($u2)) : 'Booting'), 'r2_cls' => $up2 ? 'b-on' : 'b-gm',
    'acc_online' => $accRows, 'chars' => $charRows,
    'cards' => [number_format(count($onMap)), number_format($bots), number_format($hAccs), number_format($hChars), number_format($lvl80), number_format($ah), number_format($guilds)]
]);
