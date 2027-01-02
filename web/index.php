<?php
$__pubUrl = rtrim(trim((string)getenv('PUBLIC_URL')), '/');
if ($__pubUrl !== '' && ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'GET' && !isset($_GET['action'])) {
    $__rem = trim((string)($_SERVER['REMOTE_ADDR'] ?? ''));
    $__fwd = trim((string)($_SERVER['HTTP_CF_CONNECTING_IP'] ?? (explode(',', (string)($_SERVER['HTTP_X_FORWARDED_FOR'] ?? ''))[0] ?? '')));
    $__chk = ($__fwd !== '' && filter_var($__fwd, FILTER_VALIDATE_IP)) ? $__fwd : $__rem;
    $__isLan = ($__chk === '127.0.0.1' || $__chk === '::1' || (filter_var($__chk, FILTER_VALIDATE_IP, FILTER_FLAG_IPV4) && filter_var($__chk, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE) === false));
    if (!$__isLan) {
        $__reqH = strtolower(preg_replace('/:\d+$/', '', (string)($_SERVER['HTTP_HOST'] ?? '')));
        $__pubH = strtolower((string)parse_url($__pubUrl, PHP_URL_HOST));
        if ($__pubH !== '' && $__reqH !== $__pubH) { header('Location: ' . $__pubUrl . ($_SERVER['REQUEST_URI'] ?? '/'), true, 302); exit; }
    }
}

define('APP_VERSION', 'v1.1.1');
define('GITHUB_REPO', 'MoreBloodWine/AzerothCore-Portal');

function acFetchGithubFile($relPath){ $rel=ltrim($relPath,"/"); $ctx=stream_context_create(["http"=>["timeout"=>10,"header"=>"User-Agent: AzerothCore-Portal\r\nAccept: application/vnd.github.raw\r\n"]]); $rawUrl=sprintf("https://%s.%s/%s/main/%s?t=%d","raw","githubusercontent.com",GITHUB_REPO,$rel,time()); $body=@file_get_contents($rawUrl,false,$ctx); if(is_string($body)&&strlen($body)>50&&strpos($body,"<?php")!==false)return $body; $apiUrl=sprintf("https://%s.%s/repos/%s/contents/%s?ref=main","api","github.com",GITHUB_REPO,$rel); $apiBody=@file_get_contents($apiUrl,false,$ctx); if(is_string($apiBody)&&strlen($apiBody)>50){ if(strpos($apiBody,"<?php")!==false)return $apiBody; $j=json_decode($apiBody,true); if(is_array($j)&&!empty($j["content"])){ $dec=base64_decode($j["content"]); if(is_string($dec)&&strlen($dec)>50)return $dec; } } return false; }

function acLoadUpdateState() {
    $f = '/ac_backups/.update_state.json';
    $st = is_file($f) ? json_decode(@file_get_contents($f), true) : null;
    if (!is_array($st)) $st = ['checked_at' => 0, 'latest' => APP_VERSION, 'available' => false];
    return $st;
}

function acCheckGithubUpdate($force = false) {
    $f = '/ac_backups/.update_state.json';
    $st = acLoadUpdateState();
    $st['available'] = version_compare(ltrim($st['latest'] ?? APP_VERSION, 'v'), ltrim(APP_VERSION, 'v'), '>');
    if (!$force && (time() - intval($st['checked_at'] ?? 0)) < 86400) return [true, $st];
    $code = acFetchGithubFile('web/index.php');
    if ($code === false || !preg_match("/define\('APP_VERSION',\s*'(v[0-9.]+)'\)/", $code, $m)) {
        $st['checked_at'] = time();
        @file_put_contents($f, json_encode($st));
        return [false, $st];
    }
    $latest = $m[1];
    $avail = version_compare(ltrim($latest, 'v'), ltrim(APP_VERSION, 'v'), '>');
    $st = ['checked_at' => time(), 'latest' => $latest, 'available' => $avail];
    @file_put_contents($f, json_encode($st));
    return [true, $st];
}
$sysTz = trim(@file_get_contents('/etc/timezone') ?: (getenv('TZ') ?: 'UTC')); if (@date_default_timezone_set($sysTz) === false) date_default_timezone_set('UTC');
$DB_HOST = 'ac-database';
$DB_USER = 'root';
$DB_PASS = 'password';

try {
    $authDb = new mysqli($DB_HOST, $DB_USER, $DB_PASS, 'acore_auth');
// Ensure Cross-Faction AH Bot (house 7) holds 15k-30k listings on Day-1 first boot
if (isset($authDb) && $authDb instanceof mysqli && !$authDb->connect_errno) {
    $_ahCfg = is_file('/ac_backups/.reset_schedule.json') ? json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) : null;
    $_ahAuto = !is_array($_ahCfg) || !array_key_exists('ah_auto', $_ahCfg) || !empty($_ahCfg['ah_auto']);
    $_bMin0 = is_array($_ahCfg) && isset($_ahCfg['bot_min']) ? intval($_ahCfg['bot_min']) : 1500;
    $_bMax0 = is_array($_ahCfg) && isset($_ahCfg['bot_max']) ? intval($_ahCfg['bot_max']) : 2000;
    $_ahMin0 = $_ahAuto ? max(1000, $_bMin0 * 15) : max(0, intval($_ahCfg['ah_min'] ?? 15000));
    $_ahMax0 = $_ahAuto ? max($_ahMin0, $_bMax0 * 15) : max($_ahMin0, intval($_ahCfg['ah_max'] ?? 30000));
    @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=$_ahMin0, maxitems=$_ahMax0 WHERE auctionhouse=7 AND (minitems <> $_ahMin0 OR maxitems <> $_ahMax0)");
    @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=0, maxitems=0 WHERE auctionhouse IN (2,6) AND (minitems > 0 OR maxitems > 0)");
}
} catch (Throwable $e) {
    http_response_code(503);
    echo '<!doctype html><html><head><meta charset="utf-8"><meta http-equiv="refresh" content="5"><title>AzerothCore Portal — Starting</title><style>body{background:#0b0f17;color:#e2e8f0;font-family:system-ui,sans-serif;display:flex;align-items:center;justify-content:center;height:100vh;margin:0}.box{background:#111827;border:1px solid #1f2937;border-radius:10px;padding:28px 34px;max-width:440px;text-align:center}h2{margin:0 0 10px;color:#38bdf8;font-size:1.2rem}p{margin:0;color:#94a3b8;font-size:.9rem;line-height:1.5}</style></head><body><div class="box"><h2>Database Initializing&hellip;</h2><p>Waiting for <strong>ac-database</strong> to finish startup. This page will automatically refresh every 5 seconds.</p></div></body></html>';
    exit;
}
require_once __DIR__ . '/auth_gate.php';
$charDb = new mysqli($DB_HOST, $DB_USER, $DB_PASS, 'acore_characters');

if ($authDb->connect_error || $charDb->connect_error) {
    die("Database connection failed: " . ($authDb->connect_error ?: $charDb->connect_error));
}

function makeVerifier($user, $pass) {
    $salt = random_bytes(32);
    $h1 = sha1(strtoupper($user) . ':' . strtoupper($pass), true);
    $h2 = sha1($salt . $h1, true);
    $g = gmp_init(7);
    $N = gmp_init('894B645E89E1535BBDAD5B8B290650530801B18EBFBF5E8FAB3C82872A3E9BB7', 16);
    $x = gmp_import(strrev($h2));
    $verifier = str_pad(strrev(gmp_export(gmp_powm($g, $x, $N))), 32, "\0", STR_PAD_RIGHT);
    return [$salt, $verifier];
}

$soapUserEsc = $authDb->real_escape_string(strtoupper(trim((string)(getenv('SOAP_USER') ?: 'AC_MAINT_SOAP'))));
$ownerRow = $authDb->query("SELECT MIN(a.id) AS oid FROM account a JOIN account_access aa ON a.id = aa.id WHERE aa.gmlevel >= 3 AND a.username NOT LIKE 'RNDBOT%' AND a.username NOT LIKE 'ADDCLASS%' AND UPPER(a.username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc')")->fetch_assoc();
$ownerId = intval($ownerRow['oid'] ?? 0);
$curUser = strtoupper($_SESSION['ac_admin'] ?? '');
$curRow = $curUser !== '' ? $authDb->query("SELECT a.id, COALESCE(aa.gmlevel,0) AS gm FROM account a LEFT JOIN account_access aa ON a.id=aa.id WHERE a.username = '" . $authDb->real_escape_string($curUser) . "'")->fetch_assoc() : null;
$curId = intval($curRow['id'] ?? 0);
$curGm = intval($curRow['gm'] ?? 0);
$isOwner = ($ownerId > 0 && $curId === $ownerId);
function canModerateTarget($db, $tid, $ownerId, $curGm, $isOwner) {
    if ($tid <= 0 || $tid === $ownerId) return false;
    $chkS = $db->query("SELECT username FROM account WHERE id = " . intval($tid))->fetch_assoc();
    $_uChk = strtoupper(trim((string)($chkS['username'] ?? ''))); if ($_uChk === '' || preg_match('/^(RNDBOT|ADDCLASS)/', $_uChk) || in_array($_uChk, ['AC_MAINT_SOAP', strtoupper(trim((string)(getenv('SOAP_USER') ?: 'AC_MAINT_SOAP')))], true)) return false;
    if ($isOwner) return true;
    $r = $db->query("SELECT COALESCE(gmlevel, 0) AS gm FROM account_access WHERE id = " . intval($tid))->fetch_assoc();
    $tGm = $r ? intval($r['gm']) : 0;
    return ($tGm < $curGm);
}
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
$flash = $_SESSION['ac_flash'] ?? '';
unset($_SESSION['ac_flash']);
$flashType = 'ok';
[, $_updState] = $isOwner ? acCheckGithubUpdate(false) : [false, ['available' => false]];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    if ($action === 'download_gmquickpad' && ($curGm >= 1 || $isOwner)) {
        $addonDir = __DIR__ . '/addon/GMQuickPad';
        $files = [];
        foreach (['GMQuickPad.toc', 'GMQuickPad.lua'] as $fn) {
            if (is_file($addonDir . '/' . $fn)) $files['GMQuickPad/' . $fn] = file_get_contents($addonDir . '/' . $fn);
        }
        if ($files) {
            $data = ''; $cd = ''; $offset = 0; $count = 0;
            foreach ($files as $name => $content) {
                $crc = crc32($content); $len = strlen($content); $nlen = strlen($name);
                $lh = "\x50\x4b\x03\x04\x0a\x00\x00\x00\x00\x00\x00\x00\x21\x00" . pack('VVVvv', $crc, $len, $len, $nlen, 0) . $name;
                $data .= $lh . $content;
                $cd .= "\x50\x4b\x01\x02\x00\x00\x0a\x00\x00\x00\x00\x00\x00\x00\x21\x00" . pack('VVVvvvvvVV', $crc, $len, $len, $nlen, 0, 0, 0, 0, 32, $offset) . $name;
                $offset += strlen($lh) + $len; $count++;
            }
            $zipBin = $data . $cd . "\x50\x4b\x05\x06\x00\x00\x00\x00" . pack('vvVVv', $count, $count, strlen($cd), strlen($data), 0);
            header('Content-Type: application/zip');
            header('Content-Disposition: attachment; filename="GMQuickPad.zip"');
            header('Content-Length: ' . strlen($zipBin));
            echo $zipBin;
            exit;
        }
    }
    $uid = intval($_POST['uid'] ?? 0);
    if ($action === 'apply_update' && $isOwner) {
        $code = acFetchGithubFile('web/index.php');
        if ($code === false || strpos($code, 'APP_VERSION') === false || strpos($code, 'auth_gate.php') === false) {
            $flash = 'Update aborted: failed to download a valid release file from GitHub.';
            $flashType = 'err';
        } else {
            $tmp = __DIR__ . '/.index.php.upd.' . getmypid();
            @file_put_contents($tmp, $code);
            @chmod($tmp, 0644);
            $lintOk = false; try { $toks = @token_get_all($code, TOKEN_PARSE); $lintOk = is_array($toks) && count($toks) > 100 && substr(trim($code), -2) === "?>" || strpos($code, "</html>") !== false; } catch (Throwable $e) { $lintOk = false; }
            if (!$lintOk) {
                @unlink($tmp);
                $flash = 'Update aborted: PHP syntax check failed on downloaded release.';
                $flashType = 'err';
            } elseif (!@rename($tmp, __DIR__ . '/index.php') && @file_put_contents(__DIR__ . '/index.php', $code) === false) {
                @unlink($tmp);
                $flash = 'Update aborted: atomic file swap failed.';
                $flashType = 'err';
            } else {
                $doneVer = preg_match("/define\('APP_VERSION',\s*'(v[0-9.]+)'\)/", $code, $vm) ? $vm[1] : ($_updState['latest'] ?? APP_VERSION);
                @file_put_contents('/ac_backups/.update_state.json', json_encode(['checked_at' => time(), 'latest' => $doneVer, 'available' => false]));
                clearstatcache(true);
                if (function_exists('opcache_invalidate')) @opcache_invalidate(__DIR__ . '/index.php', true);
                $_SESSION['ac_flash'] = 'Portal updated cleanly to ' . $doneVer . '.';
                header('Location: /');
                exit;
            }
        }
    } else
    if ($action === 'create') {
        $user = strtoupper(trim($_POST['username'] ?? ''));
        $pass = trim($_POST['password'] ?? '');
        $gm = ($isOwner && !empty($_POST['is_admin'])) ? 3 : 0;
        if (strlen($user) < 3 || strlen($pass) < 3 || !ctype_alnum($user)) {
            $flash = 'Username must be 3+ alphanumeric characters and password 3+ characters.';
            $flashType = 'err';
        } else {
            [$salt, $verifier] = makeVerifier($user, $pass);
            $stmt = $authDb->prepare("INSERT INTO account (username, salt, verifier) VALUES (?, ?, ?)");
            $stmt->bind_param('sss', $user, $salt, $verifier);
            if ($stmt->execute()) {
                $newId = $stmt->insert_id;
                if ($gm > 0) {
                    $authDb->query("INSERT INTO account_access (id, gmlevel, RealmID) VALUES ($newId, $gm, -1)");
                }
                $flash = "Account '$user' created" . ($gm > 0 ? " with Admin Bypass." : ".");
            } else {
                $flash = "Error creating account: " . $stmt->error;
                $flashType = 'err';
            }
        }
    } elseif ($action === 'ban' && $uid !== $curId && canModerateTarget($authDb, $uid, $ownerId, $curGm, $isOwner)) {
        $days = floatval($_POST['days'] ?? 0);
        $reason = trim($_POST['reason'] ?? 'Banned by Admin');
        if ($reason === '') $reason = 'Banned by Admin';
        $now = time();
        $unban = ($days <= 0) ? $now : intval($now + ($days * 86400));
        $authDb->query("UPDATE account_banned SET active = 0 WHERE id = $uid");
        $stmt = $authDb->prepare("INSERT INTO account_banned (id, bandate, unbandate, bannedby, banreason, active) VALUES (?, ?, ?, 'WebAdmin', ?, 1)");
        $stmt->bind_param('iiis', $uid, $now, $unban, $reason);
        $stmt->execute();
        $flash = ($days <= 0) ? "Account #$uid permanently banned." : "Account #$uid banned for $days day(s).";
    } elseif ($action === 'unban' && $uid !== $curId && canModerateTarget($authDb, $uid, $ownerId, $curGm, $isOwner)) {
        $authDb->query("UPDATE account_banned SET active = 0 WHERE id = $uid");
        $flash = "Account #$uid unbanned.";
    } elseif ($action === 'reset_pass' && $uid > 0) {
        $newPass = trim($_POST['new_pass'] ?? '');
        $res = $authDb->query("SELECT username FROM account WHERE id = $uid")->fetch_assoc();
        if ($uid !== $curId && !canModerateTarget($authDb, $uid, $ownerId, $curGm, $isOwner)) {
            $flash = "Only the Owner can reset another admin's password.";
            $flashType = 'err';
        } elseif ($res && strlen($newPass) >= 3) {
            [$salt, $verifier] = makeVerifier($res['username'], $newPass);
            $stmt = $authDb->prepare("UPDATE account SET salt = ?, verifier = ? WHERE id = ?");
            $stmt->bind_param('ssi', $salt, $verifier, $uid);
            $stmt->execute();
            $flash = "Password updated for '{$res['username']}'.";
        } else {
            $flash = "Password must be at least 3 characters.";
            $flashType = 'err';
        }
    } elseif ($action === 'set_role' && $uid > 0 && $uid !== $ownerId && $isOwner) {
        $newLvl = max(0, min(3, intval($_POST['gmlevel'] ?? 0)));
        if ($newLvl === 0) {
            $authDb->query("DELETE FROM account_access WHERE id = $uid");
            $flash = "Account #$uid set to Player (GM 0).";
        } else {
            $authDb->query("REPLACE INTO account_access (id, gmlevel, RealmID) VALUES ($uid, $newLvl, -1)");
            $rNames = [1 => 'Moderator', 2 => 'Game Master', 3 => 'Admin (GM)'];
            $flash = "Account #$uid role updated to " . $rNames[$newLvl] . ".";
        }
    } elseif ($action === 'toggle_lock' && $uid > 0 && ($uid === $curId || canModerateTarget($authDb, $uid, $ownerId, $curGm, $isOwner))) {
        $authDb->query("UPDATE account SET locked = IF(locked=1, 0, 1) WHERE id = $uid");
        $flash = "Toggled IP lock on account #$uid.";
    } elseif ($action === 'delete' && $isOwner && $uid > 0 && $uid !== $ownerId && canModerateTarget($authDb, $uid, $ownerId, $curGm, $isOwner)) {
        $authDb->query("DELETE FROM account WHERE id = $uid");
        $authDb->query("DELETE FROM account_access WHERE id = $uid");
        $authDb->query("DELETE FROM account_banned WHERE id = $uid");
        $delChars = 0;
        if (isset($charDb) && $charDb) {
            $gRes = $charDb->query("SELECT guid FROM characters WHERE account = $uid");
            $guids = [];
            while ($gRes && ($gr = $gRes->fetch_assoc())) $guids[] = intval($gr['guid']);
            if (count($guids)) {
                $gList = implode(',', $guids);
                $charDb->query("DELETE FROM guild_member WHERE guid IN ($gList)");
                $charDb->query("DELETE FROM characters WHERE guid IN ($gList)");
                $delChars = max(0, intval($charDb->affected_rows));
            }
        }
        $flash = "Account #$uid deleted" . ($delChars > 0 ? " (along with $delChars character" . ($delChars === 1 ? "" : "s") . ")." : ".");
    } elseif ($action === 'bulk_action') {
        $bType = $_POST['bulk_type'] ?? '';
        $rawIds = array_unique(array_filter(array_map('intval', explode(',', $_POST['uids'] ?? '')), fn($x) => $x > 0 && $x !== $ownerId && $x !== $curId));
        $validIds = [];
        foreach ($rawIds as $tid) {
            if (canModerateTarget($authDb, $tid, $ownerId, $curGm, $isOwner)) $validIds[] = $tid;
        }
        if (!count($validIds)) {
            $flash = "No eligible accounts selected."; $flashType = 'err';
        } else {
            $idList = implode(',', $validIds); $cnt = count($validIds);
            if ($bType === 'ban') {
                $days = max(0, intval($_POST['days'] ?? 0)); $hours = max(0, intval($_POST['hours'] ?? 0)); $mins = max(0, intval($_POST['minutes'] ?? 0));
                $reason = $authDb->real_escape_string(trim($_POST['reason'] ?? '') ?: 'Banned by admin');
                $by = $authDb->real_escape_string($curUser);
                $durSec = ($days * 86400) + ($hours * 3600) + ($mins * 60);
                $unbanTs = $durSec > 0 ? (time() + $durSec) : 0;
                $authDb->query("UPDATE account_banned SET active = 0 WHERE id IN ($idList)");
                foreach ($validIds as $tid) {
                    $authDb->query("INSERT INTO account_banned (id, bandate, unbandate, bannedby, banreason, active) VALUES ($tid, UNIX_TIMESTAMP(), $unbanTs, '$by', '$reason', 1)");
                }
                $flash = "Banned " . number_format($cnt) . " account" . ($cnt === 1 ? "" : "s") . ".";
            } elseif ($bType === 'unban') {
                $authDb->query("UPDATE account_banned SET active = 0 WHERE id IN ($idList)");
                $flash = "Unbanned " . number_format($cnt) . " account" . ($cnt === 1 ? "" : "s") . ".";
            } elseif ($bType === 'lock') {
                $authDb->query("UPDATE account SET locked = 1 WHERE id IN ($idList)");
                $flash = "Locked IP on " . number_format($cnt) . " account" . ($cnt === 1 ? "" : "s") . ".";
            } elseif ($bType === 'unlock') {
                $authDb->query("UPDATE account SET locked = 0 WHERE id IN ($idList)");
                $flash = "Unlocked IP on " . number_format($cnt) . " account" . ($cnt === 1 ? "" : "s") . ".";
            } elseif ($bType === 'delete' && $isOwner) {
                $authDb->query("DELETE FROM account WHERE id IN ($idList)");
                $authDb->query("DELETE FROM account_access WHERE id IN ($idList)");
                $authDb->query("DELETE FROM account_banned WHERE id IN ($idList)");
                $delChars = 0;
                if (isset($charDb) && $charDb) {
                    $gRes = $charDb->query("SELECT guid FROM characters WHERE account IN ($idList)");
                    $guids = [];
                    while ($gRes && ($gr = $gRes->fetch_assoc())) $guids[] = intval($gr['guid']);
                    if (count($guids)) {
                        $gList = implode(',', $guids);
                        $charDb->query("DELETE FROM guild_member WHERE guid IN ($gList)");
                        $charDb->query("DELETE FROM characters WHERE guid IN ($gList)");
                        $delChars = max(0, intval($charDb->affected_rows));
                    }
                }
                $flash = "Deleted " . number_format($cnt) . " account" . ($cnt === 1 ? "" : "s") . ($delChars > 0 ? " and " . number_format($delChars) . " character" . ($delChars === 1 ? "" : "s") : "") . ".";
            }
        }
    } elseif ($action === 'soap_cmd' && $curGm >= 3) {
        $soapCmd = ltrim(trim($_POST['soap_command'] ?? ''), '.');
        $soapPassInput = trim($_POST['soap_pass'] ?? '');
        $secretFile = '/ac_backups/.soap_secret';
        $savedSecrets = is_file($secretFile) ? (json_decode(@file_get_contents($secretFile), true) ?: []) : [];
        if ($soapPassInput !== '') {
            $savedSecrets[$curUser] = $soapPassInput;
            @file_put_contents($secretFile, json_encode($savedSecrets));
            @chmod($secretFile, 0600);
        }
        $usePass = $savedSecrets[$curUser] ?? '';
        if ($soapCmd === '') {
            $flash = "Enter a console command to send."; $flashType = 'err';
        } elseif ($usePass === '') {
            $flash = "Enter your GM 3 account password once to authenticate SOAP commands."; $flashType = 'err';
        } else {
            $xmlBody = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><SOAP-ENV:Envelope xmlns:SOAP-ENV=\"http://xmlsoap.org\" xmlns:ns1=\"urn:AC\"><SOAP-ENV:Body><ns1:executeCommand><command>" . htmlspecialchars($soapCmd, ENT_XML1, 'UTF-8') . "</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>";
            $ctx = stream_context_create([
                'http' => [
                    'method' => 'POST',
                    'header' => "Content-Type: text/xml; charset=utf-8\r\nAuthorization: Basic " . base64_encode($curUser . ":" . $usePass) . "\r\nContent-Length: " . strlen($xmlBody) . "\r\n",
                    'content' => $xmlBody,
                    'timeout' => 8,
                    'ignore_errors' => true,
                ]
            ]);
            $_wsList = ['ac-worldserver'];
            $_rlS = @$authDb->query("SELECT id FROM realmlist WHERE id > 1 ORDER BY id ASC");
            while ($_rlS && ($_rs = $_rlS->fetch_assoc())) { $_rid = intval($_rs['id']); $_wsList[] = ($_rid === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $_rid); }
            $_okOutputs = []; $_lastErr = '';
            foreach ($_wsList as $_wsTarget) {
                $rawResp = @file_get_contents('http://' . $_wsTarget . ':7878/', false, $ctx);
                if ($rawResp === false) {
                    $_lastErr = "SOAP connection failed on {$_wsTarget} — ensure worldserver is running with SOAP.Enabled = 1.";
                } elseif (preg_match('/<result>(.*?)<\/result>/s', $rawResp, $m)) {
                    $_outTxt = trim(html_entity_decode($m[1], ENT_QUOTES | ENT_XML1, 'UTF-8'));
                    $_okOutputs[] = (count($_wsList) > 1 ? "[{$_wsTarget}] " : "") . ($_outTxt !== '' ? $_outTxt : 'OK');
                } elseif (preg_match('/<faultstring>(.*?)<\/faultstring>/s', $rawResp, $m)) {
                    $_lastErr = "SOAP Error: " . html_entity_decode($m[1], ENT_QUOTES | ENT_XML1, 'UTF-8');
                } else {
                    $_lastErr = "SOAP authentication failed or unexpected response (check GM 3 password).";
                }
            }
            if (count($_okOutputs) > 0) {
                $_SESSION['soap_last_cmd'] = "." . $soapCmd;
                $_SESSION['soap_last_out'] = implode("\n", $_okOutputs);
                $flash = "Command executed across " . count($_okOutputs) . " realm(s): ." . $soapCmd;
            } else {
                $flash = $_lastErr ?: "SOAP command failed."; $flashType = 'err';
            }
        }
    } elseif ($action === 'test_reset_warn' && $isOwner) {
        $_SESSION['ac_next_tab'] = 'maintenance';
        $_trId = max(1, min(5, intval($_POST['target_realm'] ?? 1)));
        $_SESSION['ac_maint_realm'] = $_trId;
        $_tCfg = is_file('/ac_backups/.reset_schedule.json')
            ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
        $_tSub = (isset($_tCfg['realms'][strval($_trId)]) && is_array($_tCfg['realms'][strval($_trId)]))
            ? $_tCfg['realms'][strval($_trId)] : ($_trId === 1 ? $_tCfg : []);
        $_tFreqRaw = in_array($_POST['reset_freq'] ?? '', ['daily','weekly','monthly'], true)
            ? $_POST['reset_freq'] : (string)($_tSub['freq'] ?? 'daily');
        $_tTimeRaw = preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', trim((string)($_POST['reset_time'] ?? '')))
            ? trim((string)($_POST['reset_time'])) : (string)($_tSub['reset_time'] ?? '06:00');
        $_tMinsVal = isset($_POST['warn_min'])
            ? max(1, min(30, intval($_POST['warn_min']))) : max(1, min(30, intval($_tSub['warn_min'] ?? 5)));
        $_tTmplRaw = (isset($_POST['reset_message']) && trim((string)$_POST['reset_message']) !== '')
            ? mb_substr(trim((string)$_POST['reset_message']), 0, 140)
            : trim((string)($_tSub['message'] ?? '{cadence} {time} maintenance — back in ~2 minutes!'));
        $_tOverride = [$_trId => ['freq'=>$_tFreqRaw,'reset_time'=>$_tTimeRaw,'warn_min'=>$_tMinsVal,'message'=>$_tTmplRaw]];
        $_tMsg = str_replace(['{cadence}','{time}','{mins}'],
            [ucfirst($_tFreqRaw), date('g:i A', strtotime($_tTimeRaw)), strval($_tMinsVal)], $_tTmplRaw);
        $_sUser = $curUser; $_sPass = '';
        if (is_file('/ac_backups/.soap_maint.env')) {
            foreach (@file('/ac_backups/.soap_maint.env', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [] as $_el) {
                if (strpos($_el, 'SOAP_USER=') === 0) $_sUser = trim(substr($_el, 10));
                if (strpos($_el, 'SOAP_PASS=') === 0) $_sPass = trim(substr($_el, 10));
            }
        }
        if ($_sPass === '') {
            $_sec = is_file('/ac_backups/.soap_secret')
                ? (json_decode((string)@file_get_contents('/ac_backups/.soap_secret'), true) ?: []) : [];
            $_sPass = $_sec[$curUser] ?? '';
        }
        if ($_sPass === '') { $flash = 'SOAP credentials missing.'; $flashType = 'err'; }
        else {
            $_wsB = ($_trId === 1) ? 'ac-worldserver' : (($_trId === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $_trId));
            $_rRowN = @$authDb->query("SELECT name FROM realmlist WHERE id = {$_trId}")->fetch_assoc();
            $_rDispN = $_rRowN['name'] ?? ("Realm {$_trId}");
            $_cmdTxt = 'announce [TEST] Restart in ' . $_tMinsVal . ':00 - '
                . str_replace(["\xe2\x80\x94", "\xe2\x80\x93"], '-', $_tMsg);
            $_ns = 'http://' . 'schemas.xmlsoap.org' . '/soap/envelope/';
            $_xml = '<?xml version="1.0" encoding="UTF-8"?><SOAP-ENV:Envelope xmlns:SOAP-ENV="' . $_ns
                . '" xmlns:ns1="urn:AC"><SOAP-ENV:Body><ns1:executeCommand><command>'
                . htmlspecialchars($_cmdTxt, ENT_XML1, 'UTF-8')
                . '</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>';
            $_hdr = "Content-Type: text/xml; charset=utf-8\r\nAuthorization: Basic "
                . base64_encode($_sUser . ':' . $_sPass) . "\r\nContent-Length: " . strlen($_xml) . "\r\n";
            $_ctx = stream_context_create(['http'=>['method'=>'POST','header'=>$_hdr,'content'=>$_xml,'timeout'=>6,'ignore_errors'=>true]]);
            $_resp = @file_get_contents('http://' . $_wsB . ':7878/', false, $_ctx);
            if ($_resp !== false && strpos($_resp, '<result>') !== false && stripos($_resp, 'permission') === false) {
                $flash = "Sent live broadcast to {$_rDispN}: {$_cmdTxt}"; $flashType = 'ok';
            } else { $flash = "SOAP broadcast failed on {$_rDispN}"; $flashType = 'err'; }
        }
    } elseif ($action === 'save_realm_schedule' && $isOwner) {
        $_SESSION['ac_next_tab'] = 'maintenance';
        $_trId = max(1, min(5, intval($_POST['target_realm'] ?? 1)));
        $_SESSION['ac_maint_realm'] = $_trId;
        $enabled = !empty($_POST['reset_enabled']);
        $freq = in_array($_POST['reset_freq'] ?? '', ['daily','weekly','monthly'], true) ? $_POST['reset_freq'] : 'daily';
        $dow = max(0, min(6, intval($_POST['reset_dow'] ?? 0)));
        $dom = max(1, min(28, intval($_POST['reset_dom'] ?? 1)));
        $rTime = trim((string)($_POST['reset_time'] ?? '06:00'));
        $warnMin = max(1, min(30, intval($_POST['warn_min'] ?? 5)));
        $msgTmpl = mb_substr(trim((string)($_POST['reset_message'] ?? '')) ?: '{cadence} {time} maintenance — back in ~2 minutes!', 0, 140);
        if (!preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', $rTime)) { $flash = 'Invalid time format.'; $flashType = 'err'; }
        else {
            $_curAll = is_file('/ac_backups/.reset_schedule.json')
                ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
            if (!isset($_curAll['realms']) || !is_array($_curAll['realms'])) $_curAll['realms'] = [];
            $_rEntry = ['enabled'=>$enabled,'freq'=>$freq,'dow'=>$dow,'dom'=>$dom,'reset_time'=>$rTime,'warn_min'=>$warnMin,'message'=>$msgTmpl];
            $_curAll['realms'][strval($_trId)] = $_rEntry;
            if ($_trId === 1) $_curAll = array_merge($_curAll, $_rEntry);
            $_curAll['updated_at'] = time();
            @file_put_contents('/ac_backups/.reset_schedule.json', json_encode($_curAll, JSON_PRETTY_PRINT));
            @chmod('/ac_backups/.reset_schedule.json', 0666);
            @file_put_contents('/ac_backups/.reset_schedule_dirty', '1');
            @chmod('/ac_backups/.reset_schedule_dirty', 0666);
            $_rRowN = @$authDb->query("SELECT name FROM realmlist WHERE id = {$_trId}")->fetch_assoc();
            $_rDispN = $_rRowN['name'] ?? ("Realm {$_trId}");
            if (!empty($_POST['apply_restart_now'])) {
                $_secLead = ($warnMin * 60) + 1;
                $_mClean = str_replace(["\xe2\x80\x94", "\xe2\x80\x93"], '-', str_replace(['{cadence}','{time}','{mins}'], [ucfirst($freq), date('g:i A', strtotime($rTime)), strval($warnMin)], $msgTmpl));
                $_cmdApply = 'server restart ' . $_secLead . ' ' . $_rDispN . ' - ' . $_mClean;
                $_sU = $curUser; $_sP = '';
                if (is_file('/ac_backups/.soap_maint.env')) {
                    foreach (@file('/ac_backups/.soap_maint.env', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [] as $_el) {
                        if (strpos($_el, 'SOAP_USER=') === 0) $_sU = trim(substr($_el, 10));
                        if (strpos($_el, 'SOAP_PASS=') === 0) $_sP = trim(substr($_el, 10));
                    }
                }
                if ($_sP !== '') {
                    $_wsH = ($_trId === 1) ? 'ac-worldserver' : (($_trId === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $_trId));
                    $_ns = 'http://' . 'schemas.xmlsoap.org' . '/soap/envelope/';
                    $_xOne = '<?xml version="1.0" encoding="UTF-8"?><SOAP-ENV:Envelope xmlns:SOAP-ENV="' . $_ns
                        . '" xmlns:ns1="urn:AC"><SOAP-ENV:Body><ns1:executeCommand><command>'
                        . htmlspecialchars($_cmdApply, ENT_XML1, 'UTF-8')
                        . '</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>';
                    $_hdr = "Content-Type: text/xml; charset=utf-8\r\nAuthorization: Basic "
                        . base64_encode($_sU . ':' . $_sP) . "\r\nContent-Length: " . strlen($_xOne) . "\r\n";
                    $_ctxOne = stream_context_create(['http'=>['method'=>'POST','header'=>$_hdr,'content'=>$_xOne,'timeout'=>4,'ignore_errors'=>true]]);
                    @file_get_contents('http://' . $_wsH . ':7878/', false, $_ctxOne);
                }
                $flash = "{$_rDispN} schedule saved & 5-minute restart countdown sent!";
            } else { $flash = "{$_rDispN} reset & broadcast schedule saved."; }
            $flashType = 'ok';
        }
    } elseif ($action === 'delete_realm' && $isOwner) {
        $_SESSION['ac_next_tab'] = 'maintenance';
        $_delId = max(2, min(5, intval($_POST['del_realm_id'] ?? 0)));
        $_foldTo = max(0, min(5, intval($_POST['fold_target'] ?? 1)));
        if ($_foldTo === $_delId) $_foldTo = 1;
        $_curAll = is_file('/ac_backups/.reset_schedule.json') ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : [];
        $_curCnt = max(2, min(5, intval($_curAll['realm_count'] ?? 2)));
        $_curAll['pending_delete_realm'] = ['del_id' => $_delId, 'fold_target' => $_foldTo];
        $_curAll['realm_count'] = max(1, $_curCnt - 1);
        $_curAll['realm_mode'] = ($_curAll['realm_count'] >= 2) ? 'dual' : ((($_curAll['primary_realm'] ?? 'pve') === 'pvp') ? 'single_pvp' : 'single_pve');
        @file_put_contents('/ac_backups/.reset_schedule.json', json_encode($_curAll, JSON_PRETTY_PRINT));
        @chmod('/ac_backups/.reset_schedule.json', 0666);
        @touch('/ac_backups/.reset_schedule_dirty'); @chmod('/ac_backups/.reset_schedule_dirty', 0666);
        $_dName = $_curAll['realms_meta'][strval($_delId)]['name'] ?? ("Realm {$_delId}");
        $_tName = $_foldTo > 0 ? ($_curAll['realms_meta'][strval($_foldTo)]['name'] ?? ("Realm {$_foldTo}")) : 'Archived DB Only';
        $flash = "Scheduled removal of {$_dName} (folding characters into {$_tName}) — syncing within 60s.";
        $flashType = 'ok';
    } elseif ($action === 'reset_maint_defaults' && $isOwner) {
        $_SESSION['ac_next_tab'] = 'maintenance';
        $defArr = [
            'enabled' => false, 'freq' => 'daily', 'dow' => 0, 'dom' => 1,
            'reset_time' => '06:00', 'warn_min' => 5,
            'message' => '{cadence} {time} maintenance — back in ~2 minutes!',
            'backup_hours' => 3, 'backup_max_keep' => 750,
            'upd_enabled' => true, 'upd_dow' => 0, 'upd_time' => '04:00',
            'realm_mode' => 'single_pve', 'realm_name' => 'AzerothCore', 'bot_min' => 1500, 'bot_max' => 2000,
            'player_limit' => 30, 'ah_auto' => true, 'ah_min' => 22500, 'ah_max' => 30000
        ];
        if (@file_put_contents('/ac_backups/.reset_schedule.json', json_encode($defArr, JSON_PRETTY_PRINT)) === false) {
            $flash = 'Reset failed: /ac_backups/.reset_schedule.json is not writable by www-data.'; $flashType = 'err';
        } else {
            @touch('/ac_backups/.reset_schedule_dirty'); @chmod('/ac_backups/.reset_schedule_dirty', 0666);
            @$authDb->query("UPDATE acore_auth.realmlist SET name='AzerothCore' WHERE id=1");
            @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=22500, maxitems=30000 WHERE auctionhouse=7");
            $pbRaw = is_file('/etc/playerbots.conf') ? (string)@file_get_contents('/etc/playerbots.conf') : '';
            if ($pbRaw !== '') {
                $pbRaw = preg_replace('/^AiPlayerbot\.MinRandomBots\s*=.*$/m', 'AiPlayerbot.MinRandomBots = 1500', $pbRaw, 1);
                $pbRaw = preg_replace('/^AiPlayerbot\.MaxRandomBots\s*=.*$/m', 'AiPlayerbot.MaxRandomBots = 2000', $pbRaw, 1);
                @file_put_contents('/etc/playerbots.conf', $pbRaw);
            }
            $flash = 'All Maintenance & Realm Capacity settings restored to factory defaults.'; $flashType = 'ok';
        }
    } elseif ($action === 'save_reset_schedule' && $isOwner) {
        $_SESSION['ac_next_tab'] = 'maintenance';
        $enabled = !empty($_POST['reset_enabled']);
        $freq = in_array($_POST['reset_freq'] ?? '', ['daily', 'weekly', 'monthly'], true) ? $_POST['reset_freq'] : 'daily';
        $dow = max(0, min(6, intval($_POST['reset_dow'] ?? 0)));
        $dom = max(1, min(28, intval($_POST['reset_dom'] ?? 1)));
        $rTime = trim((string)($_POST['reset_time'] ?? '06:00'));
        $warnMin = max(1, min(30, intval($_POST['warn_min'] ?? 5)));
        $msgTmpl = trim((string)($_POST['reset_message'] ?? '{cadence} {time} maintenance — back in ~2 minutes!'));
        if ($msgTmpl === '') $msgTmpl = '{cadence} {time} maintenance — back in ~2 minutes!';
        $msgTmpl = mb_substr($msgTmpl, 0, 140);
        $bkpHrs = intval($_POST['backup_hours'] ?? 3);
        if (!in_array($bkpHrs, [1, 2, 3, 4, 6, 12, 24], true)) $bkpHrs = 3;
        $updEn = !empty($_POST['upd_enabled']);
        $updDow = max(0, min(6, intval($_POST['upd_dow'] ?? 0)));
        $updTime = trim((string)($_POST['upd_time'] ?? '04:00'));
        if (!preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', $rTime) || !preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', $updTime)) {
            $flash = 'Invalid time format (use HH:MM).';
            $flashType = 'err';
        } else {
            $payload = json_encode([
                'enabled' => $enabled, 'freq' => $freq, 'dow' => $dow, 'dom' => $dom,
                'reset_time' => $rTime, 'warn_min' => $warnMin, 'message' => $msgTmpl,
                'backup_hours' => $bkpHrs, 'upd_enabled' => $updEn, 'upd_dow' => $updDow, 'upd_time' => $updTime,
                'updated_at' => time()
            ], JSON_PRETTY_PRINT);
            @file_put_contents('/ac_backups/.reset_schedule.json', $payload);
            @chmod('/ac_backups/.reset_schedule.json', 0666);
            @file_put_contents('/ac_backups/.reset_schedule_dirty', '1');
            @chmod('/ac_backups/.reset_schedule_dirty', 0666);
            $realmIn = trim((string)($_POST['realm_name'] ?? ''));
            if ($realmIn !== '' && strlen($realmIn) <= 32) {
                $stR = $authDb->prepare("UPDATE realmlist SET name = ? WHERE id = 1");
                if ($stR) { $stR->bind_param('s', $realmIn); $stR->execute(); }
            }
            $botMinIn = max(10, min(5000, intval($_POST['bot_min'] ?? 1500)));
            $botMaxIn = max(10, max($botMinIn, min(5000, intval($_POST['bot_max'] ?? 2000))));
            if (is_file('/etc/playerbots.conf') && is_writable('/etc/playerbots.conf')) {
                $pbTxt = (string)@file_get_contents('/etc/playerbots.conf');
                $pbTxt = preg_replace('/^Playerbots\.MinRandomBots\s*=\s*\d+/m', 'Playerbots.MinRandomBots = ' . $botMinIn, $pbTxt);
                $pbTxt = preg_replace('/^Playerbots\.MaxRandomBots\s*=\s*\d+/m', 'Playerbots.MaxRandomBots = ' . $botMaxIn, $pbTxt);
                @file_put_contents('/etc/playerbots.conf', $pbTxt);
            }
            $pLimIn = max(5, min(2000, intval($_POST['player_limit'] ?? 30)));
            $bkpKeepIn = max(10, min(3000, intval($_POST['backup_max_keep'] ?? 750)));
            $fullArr = json_decode($payload, true) ?: [];
            $fullArr['player_limit'] = $pLimIn;
            $fullArr['backup_max_keep'] = $bkpKeepIn;
            $ahAutoIn = !empty($_POST['ah_auto']);
            $ahMinIn = $ahAutoIn ? max(1000, $botMinIn * 15) : max(0, min(150000, intval($_POST['ah_min'] ?? 15000)));
            $ahMaxIn = $ahAutoIn ? max($ahMinIn, $botMaxIn * 15) : max($ahMinIn, min(150000, intval($_POST['ah_max'] ?? 30000)));
            @$authDb->query("UPDATE acore_world.mod_auctionhousebot SET minitems=$ahMinIn, maxitems=$ahMaxIn WHERE auctionhouse=7");
            $fullArr['bot_min'] = $botMinIn;
            $fullArr['bot_max'] = $botMaxIn;
            $fullArr['ah_auto'] = $ahAutoIn;
            $fullArr['ah_min'] = $ahMinIn;
            $fullArr['ah_max'] = $ahMaxIn;
            $_rCountIn = max(1, min(5, intval($_POST['realm_count'] ?? (($_POST['realm_mode'] ?? '') === 'dual' ? 2 : 1))));
            $_foldTgtIn = max(1, min($_rCountIn, intval($_POST['fold_target_realm'] ?? 1)));
            $_typeMap = ['pve' => 0, 'pvp' => 1, 'rp' => 6, 'rppvp' => 8];
            $_rMeta = [];
            for ($_ri = 1; $_ri <= 5; $_ri++) {
                $_rnRaw = trim((string)($_POST['realm_name_' . $_ri] ?? ($_ri === 1 ? $realmIn : '')));
                $_rnClean = ($_rnRaw !== '' && strlen($_rnRaw) <= 32) ? $_rnRaw : (($_ri === 1) ? 'AzerothCore' : ((trim((string)($_POST['realm_name_1'] ?? $realmIn)) ?: 'AzerothCore') . ' ' . $_ri));
                $_rtRaw = strtolower(trim((string)($_POST['realm_type_' . $_ri] ?? ($_ri === 1 ? ($_POST['primary_realm'] ?? 'pve') : ($_ri === 2 ? 'pvp' : 'pve')))));
                if (!isset($_typeMap[$_rtRaw])) $_rtRaw = 'pve';
                $_rMeta[strval($_ri)] = ['name' => $_rnClean, 'type' => $_rtRaw];
            }
            $_pRealmIn = ($_rMeta['1']['type'] === 'pvp' || $_rMeta['1']['type'] === 'rppvp') ? 'pvp' : 'pve';
            $fullArr['realm_count'] = $_rCountIn;
            $fullArr['fold_target_realm'] = $_foldTgtIn;
            $fullArr['realms_meta'] = $_rMeta;
            $fullArr['primary_realm'] = $_pRealmIn;
            $fullArr['realm_mode'] = ($_rCountIn >= 2) ? 'dual' : ($_pRealmIn === 'pvp' ? 'single_pvp' : 'single_pve');
            $fullArr['realm_name'] = $_rMeta['1']['name'];
            $fullArr['realm_name_2'] = $_rMeta['2']['name'];
            for ($_ri = 1; $_ri <= $_rCountIn; $_ri++) {
                $_rnEsc = $authDb->real_escape_string($_rMeta[strval($_ri)]['name']);
                $_icVal = $_typeMap[$_rMeta[strval($_ri)]['type']];
                if ($_ri === 1) {
                    @$authDb->query("UPDATE realmlist SET name='{$_rnEsc}', icon={$_icVal}, port=8085 WHERE id=1");
                    if (is_writable('/ac_etc_1/worldserver.conf')) { @file_put_contents('/ac_etc_1/worldserver.conf', preg_replace('/^GameType\s*=.*$/m', 'GameType = ' . $_icVal, (string)@file_get_contents('/ac_etc_1/worldserver.conf'))); }
                } else {
                    $_defP = ($_ri === 2) ? 8086 : (8085 + $_ri);
                    @$authDb->query("INSERT INTO realmlist (id, name, address, localAddress, localSubnetMask, port, icon, flag, timezone, allowedSecurityLevel, population, gamebuild) SELECT {$_ri}, '{$_rnEsc}', address, localAddress, localSubnetMask, {$_defP}, {$_icVal}, 0, timezone, allowedSecurityLevel, 0, gamebuild FROM realmlist WHERE id=1 ON DUPLICATE KEY UPDATE name='{$_rnEsc}', icon={$_icVal}");
                    if ($_ri === 2 && is_writable('/ac_etc_2/worldserver.conf')) { @file_put_contents('/ac_etc_2/worldserver.conf', preg_replace('/^GameType\s*=.*$/m', 'GameType = ' . $_icVal, (string)@file_get_contents('/ac_etc_2/worldserver.conf'))); }
                }
            }
            if (!empty($_POST['apply_restart_now'])) {
                $_bIds = [];
                $_bRes = @$authDb->query("SELECT id FROM account WHERE UPPER(username) IN ('AC_MAINT_SOAP', '$soapUserEsc')");
                while ($_bRes && ($_br = $_bRes->fetch_assoc())) $_bIds[] = intval($_br['id']);
                $_bList = count($_bIds) ? implode(',', $_bIds) : '0';
                foreach (['acore_characters', 'acore_characters_pvp'] as $_cDbN) {
                    @$authDb->query("DELETE FROM `{$_cDbN}`.auctionhouse WHERE itemowner NOT IN (SELECT guid FROM `{$_cDbN}`.characters WHERE account NOT IN ($_bList))");
                }
                $_cmdApply = 'server restart 301 Shared realm configuration updated!';
                $_sU = $curUser; $_sP = '';
                if (is_file('/ac_backups/.soap_maint.env')) {
                    foreach (@file('/ac_backups/.soap_maint.env', FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) ?: [] as $_el) {
                        if (strpos($_el, 'SOAP_USER=') === 0) $_sU = trim(substr($_el, 10));
                        if (strpos($_el, 'SOAP_PASS=') === 0) $_sP = trim(substr($_el, 10));
                    }
                }
                if ($_sP !== '') {
                    $_ns = 'http://' . 'schemas.xmlsoap.org' . '/soap/envelope/';
                    $_wsTargets = ['ac-worldserver'];
                    $_rlH = @$authDb->query("SELECT id FROM realmlist WHERE id > 1 ORDER BY id ASC");
                    while ($_rlH && ($_rh = $_rlH->fetch_assoc())) { $_rid = intval($_rh['id']); $_wsTargets[] = ($_rid === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $_rid); }
                    $_soapOkCnt = 0; $_soapErrs = [];
                    foreach ($_wsTargets as $_wsH) {
                        $_xOne = '<?xml version="1.0" encoding="UTF-8"?><SOAP-ENV:Envelope xmlns:SOAP-ENV="' . $_ns . '" xmlns:ns1="urn:AC"><SOAP-ENV:Body><ns1:executeCommand><command>' . htmlspecialchars($_cmdApply, ENT_XML1, 'UTF-8') . '</command></ns1:executeCommand></SOAP-ENV:Body></SOAP-ENV:Envelope>';
                        $_ctxOne = stream_context_create(['http' => ['method' => 'POST', 'header' => "Content-Type: text/xml; charset=utf-8\r\nAuthorization: Basic " . base64_encode($_sU . ':' . $_sP) . "\r\nContent-Length: " . strlen($_xOne) . "\r\n", 'content' => $_xOne, 'timeout' => 5, 'ignore_errors' => true]]);
                        $_rSoap = @file_get_contents('http://' . $_wsH . ':7878/', false, $_ctxOne);
                        if ($_rSoap !== false && strpos($_rSoap, '<result>') !== false && stripos($_rSoap, 'permission') === false) { $_soapOkCnt++; }
                        else { $_soapErrs[] = $_wsH; }
                    }
                }
            }
            if (@file_put_contents('/ac_backups/.reset_schedule.json', json_encode($fullArr, JSON_PRETTY_PRINT)) === false) { $flash = 'Save failed: /ac_backups/.reset_schedule.json is not writable by www-data.'; $flashType = 'err'; }
            $bmFile = '/ac_backups/.backup_meta.json';
            $bm = is_file($bmFile) ? (json_decode((string)@file_get_contents($bmFile), true) ?: []) : [];
            $bm['interval_hours'] = $bkpHrs;
            $bm['max_keep'] = $bkpKeepIn;
            @file_put_contents($bmFile, json_encode($bm));
            if ($flashType !== 'err') { if (!empty($_POST['apply_restart_now'])) { $flash = 'Settings saved — 5-minute restart countdown sent to ' . $_soapOkCnt . '/' . count($_wsTargets ?? ['ac-worldserver']) . ' realm(s)' . (count($_soapErrs ?? []) ? ' (offline/booting: ' . implode(', ', $_soapErrs) . ')' : '!'); } else { $flash = 'Realm capacity, AI bot targets, backup retention & maintenance schedules saved.'; } $flashType = 'ok'; }
        }
    } elseif ($action === 'restore_backup' && $isOwner) {
        $bFile = basename(trim($_POST['backup_file'] ?? ''));
        $bPath = "/ac_backups/" . $bFile;
        if (!preg_match('/^ac_backup_[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{4}\.sql\.gz$/', $bFile) || !is_file($bPath) || !is_readable($bPath)) {
            $flash = "Backup file missing or unreadable.";
            $flashType = 'err';
        } else {
            @set_time_limit(0);
            @ini_set('memory_limit', '220M');
            $rDb = new mysqli($DB_HOST, $DB_USER, $DB_PASS);
            if ($rDb->connect_error) {
                $flash = "Restore DB connect failed: " . $rDb->connect_error;
                $flashType = 'err';
            } else {
                $gz = @gzopen($bPath, 'rb');
                $sqlBuf = '';
                $inStr = false;
                $strChar = '';
                $errMsg = '';
                $stmtCount = 0;
                while ($gz && !gzeof($gz)) {
                    $line = gzgets($gz, 1048576);
                    if ($line === false) break;
                    $trim = ltrim($line);
                    if (!$inStr && ($trim === '' || strpos($trim, '--') === 0 || $trim[0] === '#')) continue;
                    $len = strlen($line);
                    for ($i = 0; $i < $len; $i++) {
                        $ch = $line[$i];
                        if ($inStr) {
                            if ($ch === '\\') { $i++; continue; }
                            if ($ch === $strChar) $inStr = false;
                        } else {
                            if ($ch === '"' || $ch === "'") { $inStr = true; $strChar = $ch; }
                        }
                    }
                    $sqlBuf .= $line;
                    if (!$inStr && substr(rtrim($sqlBuf), -1) === ';') {
                        if (!$rDb->query($sqlBuf)) {
                            $errMsg = $rDb->error;
                            break;
                        }
                        $stmtCount++;
                        $sqlBuf = '';
                    }
                }
                if ($gz) gzclose($gz);
                $rDb->close();
                if ($errMsg !== '') {
                    $flash = "Restore failed on statement #" . number_format($stmtCount + 1) . ": " . $errMsg;
                    $flashType = 'err';
                } else {
                    $flash = "Restored backup " . $bFile . " (" . number_format($stmtCount) . " SQL statements). Restart ac-worldserver if characters were online.";
                    $flashType = 'ok';
                }
            }
        }
    }
}

$nowTs = time();
$authDb->query("UPDATE account_banned SET active = 0 WHERE active = 1 AND unbandate > bandate AND unbandate <= $nowTs");

$botAccIds = [];
$botRes = $authDb->query("SELECT id FROM account WHERE UPPER(username) IN ('AC_MAINT_SOAP', '$soapUserEsc')");
while ($r = $botRes->fetch_assoc()) $botAccIds[] = intval($r['id']);
$botIdList = count($botAccIds) ? implode(',', $botAccIds) : '0';

$onlineHumans = $authDb->query("SELECT COUNT(*) c FROM account WHERE online = 1 AND id NOT IN ($botIdList)")->fetch_assoc()['c'] ?? 0;
$_plCfgEarly = is_file('/ac_backups/.reset_schedule.json') ? json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) : null;
$_activeRCnt = max(1, intval($_plCfgEarly['realm_count'] ?? (($_plCfgEarly['realm_mode'] ?? '') === 'dual' ? 2 : 1)));
$_charDbs = [];
for ($_riDb = 1; $_riDb <= $_activeRCnt; $_riDb++) {
    $_charDbs[] = ($_riDb === 1) ? 'acore_characters' : (($_riDb === 2) ? 'acore_characters_pvp' : ('acore_characters_' . $_riDb));
}
$onlineBots = 0; $totalHumanChars = 0; $lvl80Bots = 0; $activeAuctions = 0; $totalGuilds = 0;
foreach ($_charDbs as $_cdb) {
    try {
        $onlineBots += intval(@$authDb->query("SELECT COUNT(*) c FROM `{$_cdb}`.characters WHERE online = 1 AND account IN (SELECT id FROM acore_auth.account WHERE (UPPER(username) LIKE 'RNDBOT%' OR UPPER(username) LIKE 'ADDCLASS%') OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapUserEsc'))")->fetch_assoc()['c'] ?? 0);
        $totalHumanChars += intval(@$authDb->query("SELECT COUNT(*) c FROM `{$_cdb}`.characters WHERE account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc')) AND account NOT IN (SELECT id FROM acore_auth.account WHERE (UPPER(username) LIKE 'RNDBOT%' OR UPPER(username) LIKE 'ADDCLASS%'))")->fetch_assoc()['c'] ?? 0);
        $lvl80Bots += intval(@$authDb->query("SELECT COUNT(*) c FROM `{$_cdb}`.characters WHERE account IN (SELECT id FROM acore_auth.account WHERE (UPPER(username) LIKE 'RNDBOT%' OR UPPER(username) LIKE 'ADDCLASS%') OR UPPER(username) IN ('AC_MAINT_SOAP', '$soapUserEsc')) AND level = 80")->fetch_assoc()['c'] ?? 0);
        $activeAuctions += intval(@$authDb->query("SELECT COUNT(*) c FROM `{$_cdb}`.auctionhouse")->fetch_assoc()['c'] ?? 0);
        $totalGuilds += intval(@$authDb->query("SELECT COUNT(*) c FROM `{$_cdb}`.guild")->fetch_assoc()['c'] ?? 0);
    } catch (Throwable $_e) {}
}
$totalHumanAccs = $authDb->query("SELECT COUNT(*) c FROM account a WHERE a.id NOT IN ($botIdList) AND UPPER(a.username) NOT LIKE 'RNDBOT%' AND UPPER(a.username) NOT LIKE 'ADDCLASS%' AND UPPER(a.username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc')")->fetch_assoc()['c'] ?? 0;

$uptimeRow = $authDb->query("SELECT starttime FROM uptime WHERE realmid = 1 ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
$uptimeSec = $uptimeRow ? max(0, time() - intval($uptimeRow['starttime'])) : 0;
$uptimeRow2 = $authDb->query("SELECT starttime FROM uptime WHERE realmid = 2 ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
$uptimeSec2 = $uptimeRow2 ? max(0, time() - intval($uptimeRow2['starttime'])) : 0;
$realmRow = $authDb->query("SELECT name, gamebuild FROM realmlist WHERE id = 1")->fetch_assoc();
$realmName = $realmRow['name'] ?? 'AzerothCore';
$gameBuild = intval($realmRow['gamebuild'] ?? 12340);
$buildMap = [12340 => '3.3.5a', 15595 => '4.3.4', 18414 => '5.4.8'];
$wowVer = $buildMap[$gameBuild] ?? ("Build " . number_format($gameBuild));
$_plCfg = is_file('/ac_backups/.reset_schedule.json') ? json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) : null;
$playerLimit = (is_array($_plCfg) && !empty($_plCfg['player_limit'])) ? max(1, min(2000, intval($_plCfg['player_limit']))) : intval(getenv('AC_PLAYER_LIMIT') ?: 30);
$botMin = 0; $botMax = 0;
if (file_exists('/etc/playerbots.conf')) {
    $conf = file_get_contents('/etc/playerbots.conf');
    if (preg_match('/^Playerbots\.MinRandomBots\s*=\s*(\d+)/m', $conf, $m)) $botMin = intval($m[1]);
    if (preg_match('/^Playerbots\.MaxRandomBots\s*=\s*(\d+)/m', $conf, $m)) $botMax = intval($m[1]);
}
$botTargetStr = ($botMax > 0) ? (number_format($botMin) . "-" . number_format($botMax) . " AI Bots") : (number_format($onlineBots) . " AI Bots Active");
$backupStr = "";
if (file_exists('/ac_backups/.backup_meta.json')) {
    $bm = @json_decode(@file_get_contents('/ac_backups/.backup_meta.json'), true);
    if (is_array($bm) && !empty($bm['interval_hours'])) {
        $ih = intval($bm['interval_hours']); $mk = intval($bm['max_keep'] ?? 0); $cnt = is_dir('/ac_backups') ? count(array_filter(@scandir('/ac_backups') ?: [], fn($f) => preg_match('/^ac_backup_.*\.sql\.gz$/', $f))) : intval($bm['count'] ?? 0); $days = ($ih > 0 && $mk > 0) ? round(($ih * $mk) / 24) : 0; $backupStr = "Auto-Backups Every " . number_format($ih) . "h" . ($mk > 0 ? " (" . number_format($cnt) . "/" . number_format($mk) . " Kept &bull; ~" . number_format($days) . "d Retention)" : "");
    }
}
$_hdrMode = is_array($_plCfg) ? ($_plCfg['realm_mode'] ?? 'single_pve') : 'single_pve';
$_hdrPrim = (is_array($_plCfg) && ($_plCfg['primary_realm'] ?? '') === 'pvp') || $_hdrMode === 'single_pvp' ? 'pvp' : 'pve';
$_hdrModeLbl = $_hdrMode === 'dual' ? ($_hdrPrim === 'pvp' ? 'PvP &amp; PvE' : 'PvE &amp; PvP') : ($_hdrPrim === 'pvp' ? 'PvP' : 'PvE');
$_hdrModeCls = $_hdrMode === 'dual' ? 'b-gm2' : ($_hdrPrim === 'pvp' ? 'b-gm' : 'b-on');
$_rlFlags = [];
$_rlRes = @$authDb->query("SELECT id, flag FROM realmlist WHERE id IN (1, 2)");
while ($_rlRes && ($_rr = $_rlRes->fetch_assoc())) $_rlFlags[intval($_rr['id'])] = intval($_rr['flag']);
$_r1Up = (($_rlFlags[1] ?? 2) === 0) && (($fp1 = @fsockopen('ac-worldserver', 8085, $_e1, $_s1, 0.25)) ? (fclose($fp1) || true) : false);
$_r2Up = ($_hdrMode === 'dual') ? ((($_rlFlags[2] ?? 2) === 0) && (($fp2 = @fsockopen('ac-worldserver-pvp', 8085, $_e2, $_s2, 0.25)) ? (fclose($fp2) || true) : false)) : false;
$_r1Tag = $_hdrPrim === 'pvp' ? 'PvP' : 'PvE';
$_r2Tag = $_hdrPrim === 'pvp' ? 'PvE' : 'PvP';
$uptimeStr = sprintf('%sd %dh %dm', number_format(floor($uptimeSec/86400)), floor(($uptimeSec%86400)/3600), floor(($uptimeSec%3600)/60));
$uptimeStr2 = sprintf('%sd %dh %dm', number_format(floor($uptimeSec2/86400)), floor(($uptimeSec2%86400)/3600), floor(($uptimeSec2%3600)/60));
$_r1Txt = $_r1Tag . ': ' . ($_r1Up ? ('Online &bull; ' . $uptimeStr) : 'Booting');
$_r1Cls = $_r1Up ? 'b-on' : 'b-gm';
$_r2Txt = $_r2Tag . ': ' . ($_r2Up ? ('Online &bull; ' . $uptimeStr2) : 'Booting');
$_r2Cls = $_r2Up ? 'b-on' : 'b-gm';
$subParts = [$botTargetStr, number_format($playerLimit) . " Human Slot Cap + Admin Bypass"];
if ($backupStr !== "") $subParts[] = $backupStr;
$dynamicSub = implode(" &bull; ", $subParts);

$_sortUserSlug = preg_replace('/[^a-zA-Z0-9_]/', '_', $_SESSION['ac_user'] ?? 'staff');
$accSortOpts = [
    'online_user' => ['label' => 'Online First, then A -> Z', 'sql' => 'a.online DESC, a.username ASC'],
    'user_asc'    => ['label' => 'Username: A -> Z',          'sql' => 'a.username ASC'],
    'user_desc'   => ['label' => 'Username: Z -> A',          'sql' => 'a.username DESC'],
    'id_asc'      => ['label' => 'ID: Low -> High',           'sql' => 'a.id ASC'],
    'id_desc'     => ['label' => 'ID: High -> Low',           'sql' => 'a.id DESC'],
    'role_desc'   => ['label' => 'Role: High -> Low',         'sql' => 'gmlevel DESC, a.username ASC'],
    'login_desc'  => ['label' => 'Last Login: Recent -> Old', 'sql' => 'a.last_login DESC, a.username ASC'],
    'join_desc'   => ['label' => 'Registered: Recent -> Old', 'sql' => 'a.joindate DESC, a.username ASC'],
    'join_asc'    => ['label' => 'Registered: Old -> Recent', 'sql' => 'a.joindate ASC, a.username ASC'],
];
$_accSortCookie = 'ac_acc_sort_' . $_sortUserSlug;
if (isset($_GET['acc_sort']) && isset($accSortOpts[$_GET['acc_sort']])) {
    $accSort = $_GET['acc_sort'];
    @setcookie($_accSortCookie, $accSort, time() + 31536000, '/');
} elseif (isset($_COOKIE[$_accSortCookie]) && isset($accSortOpts[$_COOKIE[$_accSortCookie]])) {
    $accSort = $_COOKIE[$_accSortCookie];
} else {
    $accSort = 'online_user';
}
$accOrderSql = $accSortOpts[$accSort]['sql'];

$_onlineAccMap = [];
foreach ($_charDbs as $_cdb) {
    try { $_onRs = @$authDb->query("SELECT DISTINCT account FROM `{$_cdb}`.characters WHERE online = 1 AND account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc'))"); } catch (Throwable $_e) { $_onRs = false; }
    while ($_onRs && ($_or = $_onRs->fetch_row())) $_onlineAccMap[intval($_or[0])] = 1;
}
$onlineHumans = count($_onlineAccMap);
$accounts = [];
$accRes = $authDb->query("SELECT a.id, a.username, a.online, a.last_ip, a.joindate, a.last_login, a.locked, COALESCE(aa.gmlevel, 0) AS gmlevel, b.bandate, b.unbandate, b.banreason, b.active AS banned FROM account a LEFT JOIN account_access aa ON a.id = aa.id LEFT JOIN account_banned b ON a.id = b.id AND b.active = 1 WHERE a.id NOT IN ($botIdList) AND UPPER(a.username) NOT LIKE 'RNDBOT%' AND UPPER(a.username) NOT LIKE 'ADDCLASS%' AND UPPER(a.username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc') ORDER BY $accOrderSql");
while ($row = $accRes->fetch_assoc()) {
    if (!empty($_onlineAccMap[intval($row['id'])])) $row['online'] = 1;
    $accounts[] = $row;
}

$races = [1=>'Human',2=>'Orc',3=>'Dwarf',4=>'Night Elf',5=>'Undead',6=>'Tauren',7=>'Gnome',8=>'Troll',10=>'Blood Elf',11=>'Draenei'];
$classes = [1=>'Warrior',2=>'Paladin',3=>'Hunter',4=>'Rogue',5=>'Priest',6=>'Death Knight',7=>'Shaman',8=>'Mage',9=>'Warlock',11=>'Druid'];
$accNames = [];
foreach ($accounts as $a) $accNames[$a['id']] = $a['username'];

$charSortOpts = [
    'online_name' => ['label' => 'Online First, then A -> Z', 'sql' => 'c.online DESC, c.name ASC'],
    'name_asc'    => ['label' => 'Name: A -> Z',              'sql' => 'c.name ASC'],
    'name_desc'   => ['label' => 'Name: Z -> A',              'sql' => 'c.name DESC'],
    'level_desc'  => ['label' => 'Level: High -> Low',        'sql' => 'c.level DESC, c.name ASC'],
    'gold_desc'   => ['label' => 'Gold: High -> Low',         'sql' => 'c.money DESC, c.name ASC'],
    'time_desc'   => ['label' => 'Playtime: High -> Low',     'sql' => 'c.totaltime DESC, c.name ASC'],
    'quests_desc' => ['label' => 'Quests: High -> Low',       'sql' => 'completed_quests DESC, c.name ASC'],
    'pve_desc'    => ['label' => 'Creature Kills: High -> Low','sql' => 'pve_kills DESC, c.name ASC'],
    'pvp_desc'    => ['label' => 'PvP Kills: High -> Low',    'sql' => 'c.totalKills DESC, c.name ASC'],
];
$_charSortCookie = 'ac_char_sort_' . $_sortUserSlug;
if (isset($_GET['char_sort']) && isset($charSortOpts[$_GET['char_sort']])) {
    $charSort = $_GET['char_sort'];
    @setcookie($_charSortCookie, $charSort, time() + 31536000, '/');
} elseif (isset($_COOKIE[$_charSortCookie]) && isset($charSortOpts[$_COOKIE[$_charSortCookie]])) {
    $charSort = $_COOKIE[$_charSortCookie];
} else {
    $charSort = 'online_name';
}
$charOrderSql = $charSortOpts[$charSort]['sql'];

$chars = [];
foreach ($_charDbs as $_cdb) {
    try { $charRes = @$authDb->query("SELECT c.guid, c.account, c.name, c.race, c.class, c.level, c.money, c.totaltime, c.online, c.totalKills, COALESCE(cap.counter, 0) AS pve_kills, COALESCE(qr.completed_quests, 0) AS completed_quests, g.name AS guild_name, cb.active AS char_banned, cb.bandate AS char_bandate, cb.unbandate AS char_unbandate, cb.banreason AS char_banreason FROM `{$_cdb}`.characters c LEFT JOIN `{$_cdb}`.guild_member gm ON c.guid = gm.guid LEFT JOIN `{$_cdb}`.guild g ON gm.guildid = g.guildid LEFT JOIN `{$_cdb}`.character_achievement_progress cap ON c.guid = cap.guid AND cap.criteria = 4944 LEFT JOIN (SELECT guid, COUNT(*) AS completed_quests FROM `{$_cdb}`.character_queststatus_rewarded GROUP BY guid) qr ON c.guid = qr.guid LEFT JOIN `{$_cdb}`.character_banned cb ON c.guid = cb.guid AND cb.active = 1 WHERE c.account IN (SELECT id FROM acore_auth.account WHERE UPPER(username) NOT LIKE 'RNDBOT%' AND UPPER(username) NOT LIKE 'ADDCLASS%' AND UPPER(username) NOT IN ('AC_MAINT_SOAP', '$soapUserEsc'))");
    while ($charRes && ($row = $charRes->fetch_assoc())) $chars[] = $row;
    } catch (Throwable $_e) {}
}
usort($chars, function($a, $b) use ($charSort) {
    switch ($charSort) {
        case 'name_asc': return strcasecmp($a['name'], $b['name']);
        case 'name_desc': return strcasecmp($b['name'], $a['name']);
        case 'level_desc': return (intval($b['level']) <=> intval($a['level'])) ?: strcasecmp($a['name'], $b['name']);
        case 'gold_desc': return (intval($b['money']) <=> intval($a['money'])) ?: strcasecmp($a['name'], $b['name']);
        case 'time_desc': return (intval($b['totaltime']) <=> intval($a['totaltime'])) ?: strcasecmp($a['name'], $b['name']);
        case 'quests_desc': return (intval($b['completed_quests']) <=> intval($a['completed_quests'])) ?: strcasecmp($a['name'], $b['name']);
        case 'pve_desc': return (intval($b['pve_kills']) <=> intval($a['pve_kills'])) ?: strcasecmp($a['name'], $b['name']);
        case 'pvp_desc': return (intval($b['totalKills']) <=> intval($a['totalKills'])) ?: strcasecmp($a['name'], $b['name']);
        default: return (intval($b['online']) <=> intval($a['online'])) ?: strcasecmp($a['name'], $b['name']);
    }
});
?>
<?php
function renderPager($curPage, $totalPages, $paramName, $otherParam, $otherVal, $totalRows, $perPage) {
    if ($totalPages <= 1) return '';
    $start = ($curPage - 1) * $perPage + 1;
    $end = min($totalRows, $curPage * $perPage);
    $mkUrl = function($pg) use ($paramName, $otherParam, $otherVal) {
        $q = [$paramName => $pg];
        if ($otherVal > 1) $q[$otherParam] = $otherVal;
        return '?' . http_build_query($q);
    };
    $h = '<div class="pg-bar"><span class="sub">Showing ' . number_format($start) . '–' . number_format($end) . ' of ' . number_format($totalRows) . '</span><div class="pg-btns">';
    $h .= '<a class="pg-btn' . ($curPage <= 1 ? ' disabled' : '') . '" href="' . $mkUrl(max(1, $curPage - 1)) . '">&laquo; Prev</a>';
    $h .= '<span class="pg-btn active" style="cursor:default;">' . number_format($curPage) . ' / ' . number_format($totalPages) . '</span>';
    $h .= '<a class="pg-btn' . ($curPage >= $totalPages ? ' disabled' : '') . '" href="' . $mkUrl(min($totalPages, $curPage + 1)) . '">Next &raquo;</a>';
    $h .= '</div></div>';
    return $h;
}
$toonCounts = [];
foreach ($chars as $_c) {
    $_aid = intval($_c['account'] ?? 0);
    $toonCounts[$_aid] = ($toonCounts[$_aid] ?? 0) + 1;
}
$_sessTab = $_SESSION['ac_next_tab'] ?? ''; unset($_SESSION['ac_next_tab']);
$activeTab = ($isOwner && ($_sessTab === 'maintenance' || isset($_GET['bkp_p']))) ? 'maintenance' : 'overview';
$backupFiles = [];
if (is_dir('/ac_backups')) {
    foreach (@scandir('/ac_backups') ?: [] as $_fn) {
        if (!preg_match('/^ac_backup_.*\.sql\.gz$/', $_fn)) continue;
        $fp = '/ac_backups/' . $_fn;
        $bn = basename($fp);
        $sz = @filesize($fp) ?: 0;
        $mt = @filemtime($fp) ?: 0;
        $backupFiles[] = ['name' => $bn, 'size' => $sz, 'mtime' => $mt];
    }
    usort($backupFiles, function($x, $y) { return $y['mtime'] <=> $x['mtime']; });
}
$bkpPerPage = 10;
$totalBkpRows = count($backupFiles);
$bkpTotalPages = max(1, intval(ceil($totalBkpRows / $bkpPerPage)));
$bkpPage = max(1, min($bkpTotalPages, intval($_GET['bkp_p'] ?? 1)));
$pagedBackups = array_slice($backupFiles, ($bkpPage - 1) * $bkpPerPage, $bkpPerPage);
function fmtBytes($b) {
    if ($b >= 1073741824) return number_format($b / 1073741824, 2) . ' GB';
    if ($b >= 1048576) return number_format($b / 1048576, 2) . ' MB';
    if ($b >= 1024) return number_format($b / 1024, 1) . ' KB';
    return number_format($b) . ' B';
}
$perPage = 10;
$totalAccRows = count($accounts);
$accTotalPages = max(1, intval(ceil($totalAccRows / $perPage)));
$accPage = max(1, min($accTotalPages, intval($_GET['acc_p'] ?? 1)));
$pagedAccounts = array_slice($accounts, ($accPage - 1) * $perPage, $perPage);
$totalCharRows = count($chars);
$charTotalPages = max(1, intval(ceil($totalCharRows / $perPage)));
$charPage = max(1, min($charTotalPages, intval($_GET['char_p'] ?? 1)));
$pagedChars = array_slice($chars, ($charPage - 1) * $perPage, $perPage);
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>AzerothCore Control & Telemetry Portal</title>
<style>
  :root { --bg:#0f1115; --card:#181b22; --border:#2a2f3d; --text:#e2e8f0; --muted:#94a3b8; --blue:#1f2430; --green:#10b981; --red:#ef4444; --amber:#f59e0b; }
  html { overflow-y:scroll; } * { box-sizing:border-box; }
  body { background:var(--bg); color:var(--text); font-family:system-ui,-apple-system,sans-serif; margin:0; padding:24px 24px 20px; }
  .wrap { max-width:1380px; margin:0 auto; }
  .topbar { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:1.4rem; }
  .sub { color:var(--muted); font-size:.85rem; }
  .btn { background:var(--blue); color:#f8fafc; border:1px solid #333a4b; white-space:nowrap; padding:7px 12px; border-radius:5px; font-weight:600; cursor:pointer; font-size:.82rem; text-decoration:none; }
  .btn:hover { opacity:.9; }
  .btn-sm { padding:6px 11px; font-size:.78rem; }
  .actions .btn-sm { padding:4px 8px; font-size:.63rem; }
  .btn-red { background:var(--red); }
  .btn-green { background:var(--green); }
  .btn-amber { background:var(--amber); color:#111; }
  .btn-dark { background:#181b22; border:1px solid #2d3343; }
  .grid { display:grid; grid-template-columns:repeat(7, minmax(0, 1fr)); gap:12px; margin-bottom:22px; }
  .stat { background:var(--card); border:1px solid var(--border); border-radius:8px; padding:14px 16px; }
  .stat-label { color:var(--muted); font-size:.74rem; text-transform:uppercase; letter-spacing:.5px; }
  .stat-val { font-size:1.45rem; font-weight:700; margin-top:4px; }
  .card { background:var(--card); border:1px solid var(--border); border-radius:8px; padding:18px; margin-bottom:22px; overflow-x:hidden; }
  .tab-pane > .card:last-child { margin-bottom:4px; }
  .card h2 { margin:0 0 14px; font-size:1.05rem; border-bottom:1px solid var(--border); padding-bottom:10px; }
  .flash { padding:10px 14px; border-radius:6px; margin-bottom:18px; font-size:.9rem; font-weight:500; }
  .flash.ok { background:rgba(16,185,129,.15); border:1px solid var(--green); color:#6ee7b7; }
  .flash.err { background:rgba(239,68,68,.15); border:1px solid var(--red); color:#fca5a5; }
  .create-form { display:flex; flex-wrap:wrap; gap:12px; align-items:center; }
  input[type=text], input[type=password], input[type=number] { background:#101319; border:1px solid var(--border); color:#fff; padding:7px 10px; border-radius:5px; font-size:.84rem; }
  table { width:100%; border-collapse:collapse; font-size:.84rem; }
  th, td { text-align:left; padding:9px 10px; border-bottom:1px solid var(--border); vertical-align:middle; } tbody tr:last-child td { border-bottom:none; }
  th { white-space:nowrap; color:var(--muted); font-weight:600; font-size:.74rem; text-transform:uppercase; }
  .badge { display:inline-block; white-space:nowrap; padding:2px 7px; border-radius:4px; font-size:.72rem; font-weight:700; }
  .b-on { background:rgba(16,185,129,.2); color:#34d399; }
  .b-off { background:rgba(148,163,184,.15); color:#94a3b8; }
  .b-ban { background:rgba(239,68,68,.2); color:#f87171; }
  .b-gm { background:rgba(245,158,11,.2); color:#fbbf24; }
  .b-mod { background:rgba(59,130,246,.2); color:#60a5fa; }
  .b-gm2 { background:rgba(168,85,247,.2); color:#c084fc; }
  .cell-clip { max-width:150px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; } .ip-clip { max-width:125px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; } .coin { display:inline-block; width:9px; height:9px; border-radius:50%; margin-left:2px; vertical-align:middle; box-shadow:inset 0 0 0 1px rgba(0,0,0,.45); } .coin-g { background:radial-gradient(circle at 35% 35%, #fff3a1, #ffd100 60%, #a67c00); } .coin-s { background:radial-gradient(circle at 35% 35%, #ffffff, #cfd4dc 60%, #6f7782); } .coin-c { background:radial-gradient(circle at 35% 35%, #ffd2a6, #d9823b 60%, #7a3e12); } @media (max-width:1200px) { .actions { flex-wrap:wrap; white-space:normal; } } .actions { display:flex; flex-wrap:nowrap; gap:6px; align-items:center; white-space:nowrap; } .inline-form { display:inline-flex; align-items:center; margin:0; } .ac-modal { display:none; position:fixed; inset:0; background:rgba(0,0,0,.65); z-index:999; align-items:center; justify-content:center; } .ac-modal.open { display:flex; } .ac-mbox { background:var(--card); border:1px solid var(--border); border-radius:8px; padding:18px; width:320px; max-width:92vw; } .ac-mbox h3 { margin:0 0 12px; font-size:1rem; } .ac-mbox label { display:block; font-size:.76rem; color:var(--muted); margin:8px 0 4px; } .ac-mbox input { width:100%; } .ac-macts { display:flex; justify-content:flex-end; gap:8px; margin-top:14px; }
  .inline-form { display:inline-flex; gap:4px; align-items:center; }
.pg-bar { display:flex; justify-content:space-between; align-items:center; margin-top:12px; padding-top:10px; border-top:1px solid var(--border); font-size:.82rem; } .pg-btns { display:flex; gap:6px; align-items:center; } .pg-btn { padding:4px 10px; border-radius:5px; border:1px solid var(--border); background:#161b22; color:var(--text); text-decoration:none; font-size:.8rem; } .pg-btn.active { background:#238636; border-color:#238636; color:#fff; font-weight:600; } .pg-btn.disabled { opacity:.45; pointer-events:none; }
.nav-tabs { display:flex; gap:8px; margin-bottom:18px; border-bottom:1px solid var(--border); padding-bottom:10px; } .nav-tab { padding:6px 14px; border-radius:6px; border:1px solid var(--border); background:#161b22; color:var(--muted); text-decoration:none; font-size:.84rem; font-weight:600; cursor:pointer; } .nav-tab.active { background:#238636; border-color:#238636; color:#fff; } .tab-pane { display:none; } .tab-pane.active { display:block; }
#accCard th, #accCard td { padding-left:7px; padding-right:7px; }
.chk-col { width:24px; line-height:1; padding-top:6px !important; padding-bottom:6px !important; text-align:center; padding-left:4px !important; padding-right:4px !important; } .acc-chk { width:14px; height:14px; accent-color:#238636; cursor:pointer; vertical-align:middle; } .bulk-bar { display:none; align-items:center; justify-content:space-between; gap:10px; background:#161b22; border:1px solid var(--border); border-radius:6px; padding:7px 12px; margin:0 0 10px; font-size:.8rem; } .bulk-bar.open { display:flex; }
</style>
</head>
<body>
<div class="wrap">
  <div class="topbar" style="flex-direction:column;align-items:stretch;gap:8px;">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;">
      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
        <h1 style="white-space:nowrap;line-height:1.1;margin:0;">AzerothCore <?= htmlspecialchars($wowVer) ?> Portal</h1>
        <span id="appVerBadge" class="badge b-off" style="font-size:.78rem;padding:4px 9px;display:inline-flex;align-items:center;line-height:1.1;"><?= APP_VERSION ?></span>
        <?php if ($isOwner && !empty($_updState['available']) && version_compare(ltrim($_updState['latest'] ?? '', 'v'), ltrim(APP_VERSION, 'v'), '>')): ?><span id="updPillBadge" class="badge" title="Click to review and install update" style="cursor:pointer;font-size:.78rem;padding:3px 10px;background:rgba(239,68,68,.18);color:#fca5a5;border:1px solid rgba(239,68,68,.48);transition:all .15s;" onmouseover="this.style.background='rgba(239,68,68,.3)';this.style.borderColor='#f87171'" onmouseout="this.style.background='rgba(239,68,68,.18)';this.style.borderColor='rgba(239,68,68,.48)'" onclick="document.getElementById('updModal').classList.add('open')">&rarr; Update Available &bull; <?= htmlspecialchars($_updState['latest']) ?> &larr;</span><?php endif; ?>
      </div>
      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
        <button type="button" class="btn btn-dark" onclick="openClModal()">Changelog</button>
        <button type="button" class="btn btn-dark" onclick="openAboutModal(1)">About</button>
        <a href="https://github.com" target="_blank" rel="noopener noreferrer" class="btn btn-dark">GitHub</a>
        <a href="/?logout=1" class="btn btn-dark">Logout</a>
      </div>
    </div>
    <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
      <?php
        $_hdrRCount = max(1, intval($_plCfg['realm_count'] ?? ($_hdrMode === 'dual' ? 2 : 1)));
        $_typeLbls = [0 => 'PvE', 1 => 'PvP', 6 => 'RP', 8 => 'RP-PvP'];
        $_rlAll = [];
        $_rlAllQ = @$authDb->query("SELECT id, name, icon, flag FROM realmlist WHERE id BETWEEN 1 AND {$_hdrRCount} ORDER BY id ASC");
        while ($_rlAllQ && ($_ra = $_rlAllQ->fetch_assoc())) $_rlAll[intval($_ra['id'])] = $_ra;
        for ($_bi = 1; $_bi <= 5; $_bi++):
          $_bAct = ($_bi <= $_hdrRCount);
          if ($_bAct) {
            $_bWs = ($_bi === 1) ? 'ac-worldserver' : (($_bi === 2) ? 'ac-worldserver-pvp' : ('ac-worldserver-' . $_bi));
            $_bHostIp = @gethostbyname($_bWs);
            $_bRunning = ($_bHostIp !== '' && $_bHostIp !== $_bWs);
            $_bUp = $_bRunning && (intval($_rlAll[$_bi]['flag'] ?? 2) === 0) && (($fpB = @fsockopen($_bWs, 8085, $_eb, $_sb, 0.20)) ? (fclose($fpB) || true) : false);
            $_bUrow = @$authDb->query("SELECT starttime FROM uptime WHERE realmid={$_bi} ORDER BY starttime DESC LIMIT 1")->fetch_assoc();
            $_bUsec = $_bUrow ? max(0, time() - intval($_bUrow['starttime'])) : 0;
            $_bUstr = sprintf('%sd %dh %dm', number_format(floor($_bUsec/86400)), floor(($_bUsec%86400)/3600), floor(($_bUsec%3600)/60));
            $_bTag = $_typeLbls[intval($_rlAll[$_bi]['icon'] ?? ($_bi === 2 ? 1 : 0))] ?? 'PvE';
            $_bTxt = $_bTag . ': ' . ($_bUp ? ('Online &bull; ' . $_bUstr) : ($_bRunning ? 'Booting' : 'Offline'));
            $_bCls = $_bUp ? 'b-on' : ($_bRunning ? 'b-gm' : 'b-ban');
          } else {
            $_bTxt = 'Realm ' . $_bi . ': Inactive';
            $_bCls = 'b-off';
          }
      ?><span id="realmStateBadge<?= $_bi ?>" class="badge <?= $_bCls ?>" style="font-size:.78rem;padding:4px 9px;display:inline-flex;align-items:center;line-height:1.1;font-variant-numeric:tabular-nums;<?= $_bAct?'':'opacity:.35;filter:grayscale(.7);' ?>"><?= $_bTxt ?></span><?php endfor; ?>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;">
      <span class="sub" style="white-space:nowrap;"><?= ($_hdrRCount >= 2 ? "Per Realm: " : "") . $dynamicSub ?></span>
      <span class="sub" style="white-space:nowrap;font-variant-numeric:tabular-nums;">Last refreshed: <span id="refTime"></span> &bull; Live sync in <span id="refSec" style="display:inline-block;min-width:3ch;text-align:left;">15s</span></span>
    </div>
  </div>
  <?php if ($flash): ?><div class="flash <?= $flashType ?>"><?= htmlspecialchars($flash) ?></div><?php endif; ?>
  <?php if ($isOwner): ?>
  <div class="nav-tabs">
    <button type="button" class="nav-tab<?= $activeTab === 'overview' ? ' active' : '' ?>" data-tab="overview" onclick="switchTab('overview')">Dashboard &amp; Moderation</button>
    <button type="button" class="nav-tab<?= $activeTab === 'maintenance' ? ' active' : '' ?>" data-tab="maintenance" onclick="switchTab('maintenance')">Maintenance</button>
  </div>
  <?php endif; ?>
  <div id="pane-overview" class="tab-pane<?= $activeTab === 'overview' ? ' active' : '' ?>">
  <div class="grid">
    <div class="stat"><div class="stat-label">Online Humans</div><div class="stat-val"><?= number_format($onlineHumans) ?></div></div>
    <div class="stat"><div class="stat-label">Online AI Bots</div><div class="stat-val"><?= number_format($onlineBots) ?></div></div>
    <div class="stat"><div class="stat-label">Human Accounts</div><div class="stat-val"><?= number_format($totalHumanAccs) ?></div></div>
    <div class="stat"><div class="stat-label">Human Characters</div><div class="stat-val"><?= number_format($totalHumanChars) ?></div></div>
    <div class="stat"><div class="stat-label">Level 80 AI Bots</div><div class="stat-val"><?= number_format($lvl80Bots) ?></div></div>
    <div class="stat"><div class="stat-label">AH Listings</div><div class="stat-val"><?= number_format($activeAuctions) ?></div></div>
    <div class="stat"><div class="stat-label">Active Guilds</div><div class="stat-val"><?= number_format($totalGuilds) ?></div></div>
    
  </div>
  <div class="card" id="accCard">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:12px;">
      <h2 style="margin:0;">Human Accounts &amp; Moderation (<?= number_format(count($accounts)) ?>)</h2>
      <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
        <button type="button" class="btn btn-sm" onclick="openNewAccModal()">New Acct.</button>
        <?php if ($curGm >= 1 || $isOwner): ?><button type="button" class="btn btn-sm" onclick="document.getElementById('gmqpModal').classList.add('open')" title="View & Download GMQuickPad WoW 3.3.5a Admin Addon">GM Addon (.zip)</button><?php endif; ?>
        <div style="display:flex;align-items:center;gap:6px;">
          <label for="accSortSel" class="sub" style="font-size:.8rem;white-space:nowrap;">Sort:</label>
          <select id="accSortSel" onchange="setCardSort('accCard','acc_sort','acc_p',this.value)" style="padding:4px 6px;font-size:.82rem;border-radius:6px;border:1px solid var(--border);background:var(--bg);color:var(--fg);">
            <?php foreach ($accSortOpts as $_sk => $_sv): ?>
              <option value="<?= htmlspecialchars($_sk) ?>"<?= $accSort === $_sk ? ' selected' : '' ?>><?= htmlspecialchars($_sv['label']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
      </div>
      <div id="bulkBar" class="bulk-bar" style="margin:0;">
        <span><strong id="bulkCount">0</strong> selected</span>
        <div class="actions">
          <button type="button" class="btn btn-sm btn-red" onclick="openBulkBanModal()">Ban Selected</button>
          <form method="post" class="inline-form" onsubmit="return submitBulkSimple(this)"><input type="hidden" name="action" value="bulk_action"><input type="hidden" name="bulk_type" value="unban"><input type="hidden" name="uids" value=""><button type="submit" class="btn btn-sm btn-green">Unban Selected</button></form>
          <form method="post" class="inline-form" onsubmit="return submitBulkSimple(this)"><input type="hidden" name="action" value="bulk_action"><input type="hidden" name="bulk_type" value="lock"><input type="hidden" name="uids" value=""><button type="submit" class="btn btn-sm btn-dark">Lock IP</button></form>
          <form method="post" class="inline-form" onsubmit="return submitBulkSimple(this)"><input type="hidden" name="action" value="bulk_action"><input type="hidden" name="bulk_type" value="unlock"><input type="hidden" name="uids" value=""><button type="submit" class="btn btn-sm btn-dark">Unlock IP</button></form>
          <?php if ($isOwner): ?><button type="button" class="btn btn-sm btn-red" onclick="openBulkDeleteModal()">Delete Selected</button><?php endif; ?>
        </div>
      </div>
    </div>
    <table>
      <thead><tr><th class="chk-col"><input type="checkbox" id="accChkAll" class="acc-chk" title="Select all on page" onchange="toggleAllAcc(this)"></th><th>ID</th><th>Username</th><th>Role</th><th>Toons</th><th>Status</th><th>Last IP</th><th>Registered</th><th>Last Login</th><th>Controls &amp; Ban Suite</th></tr></thead>
      <tbody>
      <?php foreach ($pagedAccounts as $a):
        $isBanned = intval($a['banned']) === 1;
        $banText = ''; $banRem = '';
        if ($isBanned) {
          if ($a['unbandate'] <= $a['bandate']) {
            $banText = 'PERMANENT';
            $banRem = 'Permanent';
          } else {
            $banText = 'Until ' . date('Y-m-d H:i', $a['unbandate']);
            $rem = max(0, intval($a['unbandate']) - time());
            $banRem = number_format(floor($rem / 86400)) . 'd ' . floor(($rem % 86400) / 3600) . 'h ' . floor(($rem % 3600) / 60) . 'm';
          }
        }
      ?>
        <?php $_tid = intval($a['id']); $_isSelf = ($_tid === $curId); $_isTargetOwner = ($_tid === $ownerId); $_tGm = intval($a['gmlevel']); $_canBulk = !$_isSelf && !$_isTargetOwner && ($isOwner || $_tGm < $curGm); ?>
        <tr>
          <td class="chk-col"><?php if ($_canBulk): ?><input type="checkbox" class="acc-chk acc-row-chk" value="<?= $_tid ?>" onchange="syncBulkBar()"><?php endif; ?></td>
          <td><?= $_tid ?></td>
          <td class="cell-clip" title="<?= htmlspecialchars($a['username'], ENT_QUOTES) ?>"><strong><?= htmlspecialchars($a['username']) ?></strong></td>
          <td><?php $_gml = intval($a['gmlevel']); echo $_gml >= 3 ? '<span class="badge b-gm">Admin (GM)</span>' : ($_gml === 2 ? '<span class="badge b-gm2">Game Master</span>' : ($_gml === 1 ? '<span class="badge b-mod">Moderator</span>' : '<span class="badge b-off">Player</span>')); ?></td>
          <td><?= number_format($toonCounts[intval($a['id'])] ?? 0) ?></td>
          <td>
            <?php if ($isBanned): ?>
              <span class="badge b-ban" style="cursor:help;" title="<?= htmlspecialchars($banText . ($a['banreason'] ? ' — ' . $a['banreason'] : '')) ?>">BANNED</span><div class="sub" style="font-size:.73rem;white-space:nowrap;margin-top:2px;">Remaining: <?= $banRem ?></div>
            <?php elseif (intval($a['online']) === 1): ?>
              <span class="badge b-on">ONLINE</span>
            <?php else: ?>
              <span class="badge b-off">Offline</span>
            <?php endif; ?>
          </td>
          <td style="white-space:nowrap;"><?php
            $_ipLocked = intval($a['locked']) === 1;
            $_canToggleIp = ($_tid === $curId) || (!($ownerId > 0 && $_tid === $ownerId) && ($isOwner || $_tGm < $curGm));
            $_lockSvg = $_ipLocked
              ? '<svg width="14" height="14" viewBox="0 0 24 24" style="vertical-align:-2px;"><defs><linearGradient id="acLkG" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#fbbf24"/><stop offset="100%" stop-color="#d97706"/></linearGradient></defs><path d="M7 11V7a5 5 0 0 1 10 0v4" fill="none" stroke="#cbd5e1" stroke-width="2.4" stroke-linecap="round"/><rect x="4" y="10" width="16" height="12" rx="2.5" fill="url(#acLkG)" stroke="#b45309" stroke-width="1"/><circle cx="12" cy="15" r="1.5" fill="#451a03"/><path d="M12 16v2.5" stroke="#451a03" stroke-width="1.6" stroke-linecap="round"/></svg>'
              : '<svg width="14" height="14" viewBox="0 0 24 24" style="vertical-align:-2px;opacity:.72;"><defs><linearGradient id="acUlG" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#fcd34d"/><stop offset="100%" stop-color="#ea580c"/></linearGradient></defs><path d="M11 10V6.5a4.5 4.5 0 0 1 8.8-1.3" fill="none" stroke="#cbd5e1" stroke-width="2.4" stroke-linecap="round"/><rect x="3" y="10" width="15" height="12" rx="2.5" fill="url(#acUlG)" stroke="#c2410c" stroke-width="1"/><circle cx="10.5" cy="15" r="1.5" fill="#451a03"/><path d="M10.5 16v2.5" stroke="#451a03" stroke-width="1.6" stroke-linecap="round"/></svg>';
            if ($_canToggleIp): ?>
              <form method="post" class="inline-form" style="display:inline-flex;vertical-align:middle;margin-right:4px;">
                <input type="hidden" name="action" value="toggle_lock"><input type="hidden" name="uid" value="<?= $_tid ?>">
                <button type="submit" title="<?= $_ipLocked ? 'IP Locked — Click to unlock' : 'IP Unlocked — Click to lock' ?>" style="background:none;border:none;padding:2px;cursor:pointer;display:inline-flex;align-items:center;line-height:1;"><?= $_lockSvg ?></button>
              </form>
            <?php else: ?>
              <span title="<?= $_ipLocked ? 'IP Locked' : 'IP Unlocked' ?>" style="display:inline-flex;align-items:center;vertical-align:middle;margin-right:4px;cursor:help;"><?= $_lockSvg ?></span>
            <?php endif; ?>
            <?= htmlspecialchars($a['last_ip'] ?: '—') ?></td>
          <td style="white-space:nowrap;"><?= !empty($a['joindate']) ? date('n/j/y g:ia', strtotime($a['joindate'])) : '—' ?></td>
          <td style="white-space:nowrap;"><?= !empty($a['last_login']) ? date('n/j/y g:ia', strtotime($a['last_login'])) : 'Never' ?></td>

          <td>
            <div class="actions">
              <?php
                $tid = intval($a['id']);
                $uEsc = htmlspecialchars($a['username'], ENT_QUOTES);
                $isSelf = ($ownerId > 0 && $tid === $ownerId);
                $isCurUser = ($tid === $curId);
                $tGm = intval($a['gmlevel']);
                $canMod = (!$isSelf && !$isCurUser && ($isOwner || $tGm < $curGm));
                $canSelfOrMod = ($isCurUser || $canMod);
              ?>
              <?php if ($canMod): ?>
                <?php if ($isBanned): ?>
                  <form method="post" class="inline-form">
                    <input type="hidden" name="action" value="unban"><input type="hidden" name="uid" value="<?= $tid ?>">
                    <button type="submit" class="btn btn-sm btn-green">Unban</button>
                  </form>
                <?php else: ?>
                  <button type="button" class="btn btn-sm btn-red" onclick="openBanModal(<?= $tid ?>, '<?= $uEsc ?>')">Ban</button>
                <?php endif; ?>
              <?php endif; ?>
              <?php if ($canSelfOrMod): ?>
                <button type="button" class="btn btn-sm btn-dark" onclick="openPassModal(<?= $tid ?>, '<?= $uEsc ?>')">Set Pass</button>
              <?php endif; ?>
              <?php if ($isOwner && !$isSelf): ?>
                <button type="button" class="btn btn-sm btn-amber" onclick="openRoleModal(<?= $tid ?>, '<?= $uEsc ?>', <?= intval($a['gmlevel']) ?>)">Promote / Demote</button>
              <?php endif; ?>

              <?php if ($isOwner && !$isSelf): ?>
                <button type="button" class="btn btn-sm btn-red" onclick="openDeleteModal(<?= $tid ?>, '<?= $uEsc ?>')">Delete</button>
              <?php elseif ($isSelf): ?>
                <span class="badge b-on">Protected (Owner)</span>
              <?php endif; ?>
            </div>
          </td>
        </tr>
      <?php endforeach; ?>
      </tbody>
    </table>
    <?= renderPager($accPage, $accTotalPages, 'acc_p', 'char_p', $charPage, $totalAccRows, $perPage) ?>
  </div>
  <div class="card" id="charCard">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:12px;">
      <h2 style="margin:0;">Human Characters &amp; Progression (<?= number_format(count($chars)) ?>)</h2>
      <div style="display:flex;align-items:center;gap:6px;">
        <label for="charSortSel" class="sub" style="font-size:.8rem;white-space:nowrap;">Sort:</label>
        <select id="charSortSel" onchange="setCardSort('charCard','char_sort','char_p',this.value)" style="padding:4px 6px;font-size:.82rem;border-radius:6px;border:1px solid var(--border);background:var(--bg);color:var(--fg);">
          <?php foreach ($charSortOpts as $_sk => $_sv): ?>
            <option value="<?= htmlspecialchars($_sk) ?>"<?= $charSort === $_sk ? ' selected' : '' ?>><?= htmlspecialchars($_sv['label']) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
    </div>
    <table>
      <thead><tr><th>Character</th><th>Account</th><th>Level</th><th>Status</th><th>Race / Class</th><th>Guild</th><th>Gold</th><th>Playtime (/played)</th><th>Quests</th><th>Creature Kills</th><th>PvP Kills</th></tr></thead>
      <tbody>
      <?php if (!count($chars)): ?>
        <tr><td colspan="11" class="sub">No human characters created yet — log in with your WoW <?= htmlspecialchars($wowVer) ?> client to create your first character.</td></tr>
      <?php endif; ?>
      <?php foreach ($pagedChars as $c):
        $m = max(0, intval($c['money']));
        $gold = intval(floor($m / 10000));
        $silver = intval(floor(($m % 10000) / 100));
        $copper = $m % 100;
        $moneyParts = [];
        if ($gold > 0) $moneyParts[] = number_format($gold) . '<span class="coin coin-g" title="Gold" aria-label="gold"></span>';
        if ($silver > 0) $moneyParts[] = $silver . '<span class="coin coin-s" title="Silver" aria-label="silver"></span>';
        if ($copper > 0 || !$moneyParts) $moneyParts[] = $copper . '<span class="coin coin-c" title="Copper" aria-label="copper"></span>';
        $moneyStr = implode(' ', $moneyParts);
        $hrs = floor($c['totaltime'] / 3600);
        $mins = floor(($c['totaltime'] % 3600) / 60);
      ?>
        <tr>
          <td><strong><?= htmlspecialchars($c['name']) ?></strong></td>
          <td><?= htmlspecialchars($accNames[$c['account']] ?? ('#'.$c['account'])) ?></td>
          <td><strong><?= $c['level'] ?></strong></td>
          <td><?php
            $cBan = intval($c['char_banned'] ?? 0) === 1 && (intval($c['char_unbandate'] ?? 0) === intval($c['char_bandate'] ?? 0) || intval($c['char_unbandate'] ?? 0) > time());
            if ($cBan) {
                $cbRem = intval($c['char_unbandate']) === intval($c['char_bandate']) ? 'Permanent' : (function($s){ $s=max(0,$s); return floor($s/86400).'d '.floor(($s%86400)/3600).'h '.floor(($s%3600)/60).'m'; })(intval($c['char_unbandate']) - time());
                $cbTip = 'Character banned' . (!empty($c['char_banreason']) ? ' — ' . $c['char_banreason'] : '');
                echo '<span class="badge b-ban" style="cursor:help;" title="' . htmlspecialchars($cbTip) . '">BANNED</span><div class="sub" style="font-size:.73rem;white-space:nowrap;margin-top:2px;">Remaining: ' . $cbRem . '</div>';
            } elseif (intval($c['online']) === 1) {
                echo '<span class="badge b-on">ONLINE</span>';
            } else {
                echo '<span class="badge b-off">Offline</span>';
            }
          ?></td>
          <td><?= ($races[$c['race']] ?? 'Unknown') . ' ' . ($classes[$c['class']] ?? 'Unknown') ?></td>
          <td><?= htmlspecialchars($c['guild_name'] ?: '—') ?></td>
          <td><?= $moneyStr ?></td>
          <td style="white-space:nowrap;"><?= (function($t){ $t=max(0,intval($t)); $d=intval(floor($t/86400)); $y=intval(floor($d/365)); $rd=$d%365; return number_format($y).'y '.$rd.'d '.floor(($t%86400)/3600).'h '.floor(($t%3600)/60).'m'; })($c['totaltime']) ?></td>
          <td><?= number_format($c['completed_quests']) ?></td>
          <td><?= number_format($c['pve_kills']) ?></td>
          <td><?= number_format($c['totalKills']) ?></td>
        </tr>
      <?php endforeach; ?>
      </tbody>
    </table>
    <?= renderPager($charPage, $charTotalPages, 'char_p', 'acc_p', $accPage, $totalCharRows, $perPage) ?>
  </div>
  <div style="display:flex;align-items:flex-end;gap:4px;margin-bottom:-1px;padding-left:6px;position:relative;z-index:2;flex-wrap:wrap;">
    <?php for ($_ci = 1; $_ci <= max(5, $_hdrRCount); $_ci++):
      $_cAct = ($_ci <= $_hdrRCount);
      $_cNm = $_rlAll[$_ci]['name'] ?? ($_ci === 1 ? $realmName : ($realmName . ' ' . $_ci));
      $_cIc = intval($_rlAll[$_ci]['icon'] ?? ($_ci === 2 ? 1 : 0));
      $_cTg = $_typeLbls[$_cIc] ?? 'PvE';
      $_cPvp = in_array($_cIc, [1, 8], true);
    ?><button type="button" id="conRealmBtn<?= $_ci ?>"<?= $_cAct?'':' disabled' ?> onclick="setConsoleRealm(<?= $_ci ?>)" style="padding:8px 16px;border-radius:8px 8px 0 0;border:1px solid var(--border);border-bottom:<?= $_ci===1?'1px solid var(--card)':'1px solid var(--border)' ?>;background:<?= $_ci===1?'var(--card)':'#101319' ?>;color:<?= $_ci===1?'#fff':'#94a3b8' ?>;font-weight:700;font-size:.84rem;cursor:<?= $_cAct?'pointer':'default' ?>;display:inline-flex;align-items:center;gap:7px;<?= $_cAct?'':'opacity:.35;pointer-events:none;filter:grayscale(.7);' ?>"><span><?= htmlspecialchars($_cNm) ?></span><span class="badge <?= $_cAct?($_cPvp?'b-gm':'b-on'):'b-off' ?>" style="font-size:.68rem;padding:1px 6px;"><?= $_cTg ?></span></button><?php endfor; ?>
  </div>
  <div class="card" style="border-top-left-radius:0;">
    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--border);padding-bottom:10px;margin-bottom:12px;flex-wrap:wrap;gap:10px;">
      <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
        <h2 style="margin:0;border:none;padding:0;">Live Worldserver Console</h2>
        <span id="logLiveDot" class="badge b-on">LIVE (3s)</span><span id="logClock" class="sub" style="font-size:.78rem;font-variant-numeric:tabular-nums;"></span>
      </div>
      <div class="actions">
        <select id="logFileSel" style="background:#101319;border:1px solid var(--border);color:#fff;padding:4px 8px;border-radius:5px;font-size:.78rem;">
          <option value="Server.log" selected>Server.log (Players &amp; World Events)</option>
          <option value="Playerbots.log">Playerbots.log (Bot Activity)</option>
          <option value="Errors.log">Errors.log</option>
          <option value="Auth.log">Auth.log</option>
        </select>
        <button type="button" id="logPauseBtn" class="btn btn-sm btn-dark">Pause</button>
        <button type="button" id="logScrollBtn" class="btn btn-sm btn-dark">Auto-Scroll: ON</button>
        <button type="button" id="logClearBtn" class="btn btn-sm btn-dark">Clear View</button>
      </div>
    </div>
    <pre id="liveConsole" style="background:#0a0c10;border:1px solid var(--border);border-radius:6px;padding:12px;height:480px;overflow-y:auto;margin:0;font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:.78rem;line-height:1.45;color:#cbd5e1;white-space:pre-wrap;word-break:break-word;">Loading live worldserver stream...</pre>
      <?php if ($curGm >= 3):
      $_soapSecrets = is_file('/ac_backups/.soap_secret') ? (json_decode(@file_get_contents('/ac_backups/.soap_secret'), true) ?: []) : [];
      $_hasSoapPass = !empty($_soapSecrets[$curUser]);
      $_soapOut = $_SESSION['soap_last_out'] ?? '';
      $_soapCmdPrev = $_SESSION['soap_last_cmd'] ?? '';
    ?>
    <div style="margin-top:12px;padding-top:12px;border-top:1px solid var(--border);">
      <div style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px;align-items:center;">
        <span class="sub" style="font-size:.75rem;margin-right:4px;">Send Command:</span>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.server info')">.server info</button>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.account onlinelist')">.account onlinelist</button>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.announce ')">.announce</button>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.saveall')">.saveall</button>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.reload config')">.reload config</button>
        <button type="button" class="btn btn-sm btn-dark" onclick="fillSoap('.send mail PlayerName &quot;Subject&quot; &quot;Body&quot;')">.send mail</button>
      </div>
      <form method="post" class="create-form" style="align-items:stretch;">
        <input type="hidden" name="action" value="soap_cmd">
        <input type="text" id="soapCmdInput" name="soap_command" placeholder=".announce Server restart in 15 minutes!" style="flex:1;min-width:260px;font-family:monospace;" required>
        <input type="password" name="soap_pass" placeholder="<?= $_hasSoapPass ? 'SOAP Password (Saved)' : 'Your GM 3 Password (Saved Once)' ?>" style="width:245px;" <?= $_hasSoapPass ? '' : 'required' ?>>
        <button type="submit" class="btn btn-green">Send Command</button>
      </form>
      <?php if ($_soapOut !== ''): ?>
        <div style="margin-top:10px;background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:10px 12px;font-family:monospace;font-size:.78rem;white-space:pre-wrap;color:#a5d6ff;max-height:110px;overflow-y:auto;"><span style="color:var(--muted);">&gt; <?= htmlspecialchars($_soapCmdPrev) ?></span>
<?= htmlspecialchars(trim($_soapOut)) ?></div>
      <?php endif; ?>
    </div>
    <?php endif; ?>
  </div>
</div>
<script>(function(){
  const box=document.getElementById("liveConsole"),sel=document.getElementById("logFileSel"),pBtn=document.getElementById("logPauseBtn"),sBtn=document.getElementById("logScrollBtn"),cBtn=document.getElementById("logClearBtn"),dot=document.getElementById("logLiveDot");
  let paused=false,autoScroll=true,clearedId="",lastId="",curRealm=1;
  function esc(t){return t.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}
  function fmt(l,ts){
    let e=esc(l);
    let prefix=ts?"<span style=\"color:#64748b;\">["+ts+"]</span> ":"";
    if(/Random Bots Stats:|Update time diff:/i.test(l)) return prefix+"<span style=\"color:#34d399;font-weight:600;\">"+e+"</span>";
    if(/ERROR|Fatal|not allowed|failed|hacking/i.test(l)) return prefix+"<span style=\"color:#f87171;\">"+e+"</span>";
    if(/logged in/i.test(l)) return prefix+"<span style=\"color:#60a5fa;\">"+e+"</span>";
    return prefix+e;
  }
  async function poll(){
    if(paused) return;
    try{
      const r=await fetch("/logs_api.php?file="+encodeURIComponent(sel.value)+"&realm="+curRealm,{cache:"no-store"});
      const d=await r.json();
      const nowStr=new Date().toLocaleTimeString([],{hour:"numeric",minute:"2-digit",second:"2-digit"});
      document.getElementById("logClock").textContent="Server/Local Time: "+nowStr;
      if(d&&Array.isArray(d.items)){
        let items=d.items;
        const newLast=items.length?items[items.length-1].id:"";if(newLast===lastId&&box.dataset.loaded==="1")return;lastId=newLast;box.dataset.loaded="1";
        if(clearedId){const idx=items.findIndex(x=>x.id===clearedId);if(idx!==-1)items=items.slice(idx+1);}
        box.innerHTML=items.length?items.map(it=>fmt(it.text,it.ts)).join("\n"):"<span style=\"color:#64748b;\">[Waiting for new log lines...]</span>";
        if(autoScroll) box.scrollTop=box.scrollHeight;
      }
    }catch(e){}
  }
  pBtn.onclick=()=>{paused=!paused;pBtn.textContent=paused?"Resume":"Pause";dot.textContent=paused?"PAUSED":"LIVE (3s)";dot.className="badge "+(paused?"b-gm":"b-on");if(!paused)poll();};
  sBtn.onclick=()=>{autoScroll=!autoScroll;sBtn.textContent="Auto-Scroll: "+(autoScroll?"ON":"OFF");if(autoScroll)box.scrollTop=box.scrollHeight;};
  cBtn.onclick=()=>{if(lastId)clearedId=lastId;box.innerHTML="<span style=\"color:#64748b;\">[View cleared — waiting for new lines...]</span>";};
  sel.onchange=()=>{clearedId="";lastId="";box.dataset.loaded="0";box.textContent="Switching to "+sel.value+"...";poll();};
  window._acPollLogs=poll;
  window.setConsoleRealm=function(r){
    curRealm=Math.max(1,parseInt(r||"1",10));
    document.querySelectorAll("[id^='conRealmBtn']").forEach(b=>{
      const i=parseInt(b.id.replace("conRealmBtn",""),10);
      b.style.background=curRealm===i?"var(--card)":"#101319";
      b.style.color=curRealm===i?"#fff":"#94a3b8";
      b.style.borderBottom=curRealm===i?"1px solid var(--card)":"1px solid var(--border)";
    });
    clearedId="";lastId="";box.dataset.loaded="0";box.textContent="Switching to Realm "+curRealm+" ("+sel.value+")...";poll();
  };
})();</script><script>(function(){
  const rt=document.getElementById("refTime"),rs=document.getElementById("refSec");
  let sec=15;
  function setTime(){if(rt) rt.textContent=new Date().toLocaleTimeString([],{hour:"numeric",minute:"2-digit",second:"2-digit"});}
  async function syncStats(){
    try{
      const r=await fetch("/stats_api.php?_="+Date.now(),{cache:"no-store",credentials:"same-origin"});
      const d=await r.json();
      if(d&&d.ok){
        if(d.r_badges){Object.keys(d.r_badges).forEach(k=>{const el=document.getElementById("realmStateBadge"+k),inf=d.r_badges[k];if(el&&inf){el.innerHTML=inf.txt;el.className="badge "+(inf.cls||"b-on");el.style.opacity=inf.act?"1":"0.35";el.style.filter=inf.act?"none":"grayscale(0.7)";}});}
        const vb=document.getElementById("appVerBadge");
        if(vb&&d.app_version) vb.textContent=d.app_version;
        const pb=document.getElementById("updPillBadge");
        if(pb&&d.update_available===false) pb.remove();
        const vals=document.querySelectorAll(".grid .stat .stat-val");
        d.cards.forEach((v,i)=>{if(vals[i]) vals[i].textContent=v;});
        if(d.acc_online){
          const ab=document.querySelector("#accCard tbody");
          if(ab){
            ab.querySelectorAll("tr").forEach(tr=>{
              const id=parseInt(tr.children[1]?.textContent||"0",10);
              const info=d.acc_online[id];
              if(!info)return;
              const st=tr.children[5]?.querySelector(".badge");
              if(st&&!st.classList.contains("b-ban")){
                const on=info.on===1;
                st.textContent=on?"ONLINE":"Offline";
                st.className="badge "+(on?"b-on":"b-off");
              }
              if(tr.children[8]&&info.ll) tr.children[8].textContent=info.ll;
            });
            if((document.getElementById("accSortSel")?.value||"online_user")==="online_user"){
              Array.from(ab.querySelectorAll("tr")).sort((a,b)=>{
                const ao=a.children[5]?.textContent?.includes("ONLINE")?1:0;
                const bo=b.children[5]?.textContent?.includes("ONLINE")?1:0;
                return (bo-ao)||(a.children[2]?.textContent||"").localeCompare(b.children[2]?.textContent||"");
              }).forEach(r=>ab.appendChild(r));
            }
          }
        }
        if(d.chars){
          const cb=document.querySelector("#charCard tbody");
          if(cb){
            cb.querySelectorAll("tr").forEach(tr=>{
              const nm=tr.children[0]?.textContent?.trim();
              const c=nm?d.chars[nm]:null;
              if(!c)return;
              if(tr.children[2]) tr.children[2].innerHTML="<strong>"+c.level+"</strong>";
              const st=tr.children[3]?.querySelector(".badge");
              if(st&&!st.classList.contains("b-ban")){
                const on=parseInt(c.online,10)===1;
                st.textContent=on?"ONLINE":"Offline";
                st.className="badge "+(on?"b-on":"b-off");
              }
              if(tr.children[6]&&c.money!==undefined){
                const m=Math.max(0,parseInt(c.money,10)||0),g=Math.floor(m/10000),sv=Math.floor((m%10000)/100),cp=m%100,pts=[];
                if(g>0)pts.push(g.toLocaleString()+'<span class="coin coin-g" title="Gold"></span>');
                if(sv>0)pts.push(sv+'<span class="coin coin-s" title="Silver"></span>');
                if(cp>0||!pts.length)pts.push(cp+'<span class="coin coin-c" title="Copper"></span>');
                tr.children[6].innerHTML=pts.join(" ");
              }
              if(tr.children[7]&&c.totaltime!==undefined){
                const t=Math.max(0,parseInt(c.totaltime,10)||0),dy=Math.floor(t/86400),yr=Math.floor(dy/365),rd=dy%365;
                tr.children[7].textContent=yr.toLocaleString()+"y "+rd+"d "+Math.floor((t%86400)/3600)+"h "+Math.floor((t%3600)/60)+"m";
              }
              if(tr.children[8]) tr.children[8].textContent=Number(c.quests).toLocaleString();
              if(tr.children[9]) tr.children[9].textContent=Number(c.pve_kills).toLocaleString();
              if(tr.children[10]) tr.children[10].textContent=Number(c.totalKills).toLocaleString();
            });
            if((document.getElementById("charSortSel")?.value||"online_name")==="online_name"){
              Array.from(cb.querySelectorAll("tr")).sort((a,b)=>{
                const ao=a.children[3]?.textContent?.includes("ONLINE")?1:0;
                const bo=b.children[3]?.textContent?.includes("ONLINE")?1:0;
                return (bo-ao)||(a.children[0]?.textContent||"").localeCompare(b.children[0]?.textContent||"");
              }).forEach(r=>cb.appendChild(r));
            }
          }
        }
      }
    }catch(e){}
    setTime();sec=15;if(rs) rs.textContent=sec+"s";
  }
  let tick=0,logBusy=false,statBusy=false;
  const stamp=()=>new Date().toLocaleTimeString([],{hour:"numeric",minute:"2-digit",second:"2-digit"});
  if(window._acPollLogs) window._acPollLogs();
  setTime();
  setInterval(async()=>{
    tick++;
    const now=stamp();
    const lc=document.getElementById("logClock");
    if(lc) lc.textContent="Server/Local Time: "+now;
    if(tick%3===0&&!logBusy&&window._acPollLogs){logBusy=true;try{await window._acPollLogs();}finally{logBusy=false;}}
    sec--;
    if(sec<=0){if(!statBusy){statBusy=true;try{await syncStats();}finally{statBusy=false;}}}
    else if(rs){rs.textContent=sec+"s";}
  },1000);
})();</script>
  </div>
  <?php if ($isOwner): ?>
  <div id="pane-maintenance" class="tab-pane<?= $activeTab === 'maintenance' ? ' active' : '' ?>">
    <?php
      $_rstCfg = array_merge(['enabled'=>false,'freq'=>'daily','dow'=>0,'dom'=>1,'reset_time'=>'06:00',
        'warn_min'=>5,'message'=>'{cadence} {time} maintenance — back in ~2 minutes!',
        'backup_hours'=>3,'backup_max_keep'=>750,'upd_enabled'=>true,'upd_dow'=>0,'upd_time'=>'04:00'],
        is_file('/ac_backups/.reset_schedule.json')
          ? (json_decode((string)@file_get_contents('/ac_backups/.reset_schedule.json'), true) ?: []) : []);
      $_bkpHrs = intval($_rstCfg['backup_hours'] ?? 3); $_updEn = !empty($_rstCfg['upd_enabled']);
      $_bkpKeepUi = intval($_rstCfg['backup_max_keep'] ?? ($bm['max_keep'] ?? 750));
      $_updDow = max(0, min(6, intval($_rstCfg['upd_dow'] ?? 0)));
      $_updTime = preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', (string)($_rstCfg['upd_time'] ?? ''))
        ? $_rstCfg['upd_time'] : '04:00';
      $_dowNames = ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];
      $_ordFn = fn($n) => $n . ((($n % 100) >= 11 && ($n % 100) <= 13)
        ? 'th' : (['th','st','nd','rd','th','th','th','th','th','th'][$n % 10]));
      $_memKb = (is_readable("/proc/meminfo") && preg_match("/^MemTotal:\s+(\d+)\s+kB/m",
        (string)@file_get_contents("/proc/meminfo"), $_mm)) ? intval($_mm[1]) : 0;
      $_hostRamGb = $_memKb > 0 ? max(4, (int)round($_memKb / 1048576)) : 32;
      $_cpuCores = is_readable("/proc/cpuinfo")
        ? max(1, (int)preg_match_all("/^processor\s*:/m", (string)@file_get_contents("/proc/cpuinfo"))) : 4;
      $_recMaxBots = max(250, min(5000, min((int)(floor(max(250,
        (($_hostRamGb * 0.72) - 6.5) / 0.0055) / 50) * 50), $_cpuCores * 250)));
      $_recMinBots = max(100, (int)(floor(($_recMaxBots * 0.75) / 50) * 50));
      $_recHumanCap = $_hostRamGb <= 16 ? 20 : ($_hostRamGb >= 64 ? 60 : 30);
      $_ahAutoUi = !array_key_exists("ah_auto", $_rstCfg) || !empty($_rstCfg["ah_auto"]);
      $_curBMin = $botMin > 0 ? $botMin : 1500; $_curBMax = $botMax > 0 ? $botMax : 2000;
      $_ahMinUi = $_ahAutoUi ? max(1000, $_curBMin * 15) : intval($_rstCfg["ah_min"] ?? 15000);
      $_ahMaxUi = $_ahAutoUi ? max($_ahMinUi, $_curBMax * 15) : intval($_rstCfg["ah_max"] ?? 30000);
      $_rCountUi = max(1, min(5, intval($_rstCfg['realm_count'] ?? (($_rstCfg['realm_mode'] ?? '') === 'dual' ? 2 : 1))));
      $_rModeUi = ($_rCountUi >= 2) ? 'dual' : 'single';
      $_pRealmUi = ((($_rstCfg['primary_realm'] ?? '') === 'pvp')
        || (($_rstCfg['realm_mode'] ?? '') === 'single_pvp')) ? 'pvp' : 'pve';
      $_foldTgtUi = max(1, min($_rCountUi, intval($_rstCfg['fold_target_realm'] ?? 1)));
      $_iconToType = [0 => 'pve', 1 => 'pvp', 6 => 'rp', 8 => 'rppvp'];
      $_typeLblMap = ['pve' => 'PvE', 'pvp' => 'PvP', 'rp' => 'RP', 'rppvp' => 'RP-PvP'];
      $_rMetaUi = [];
      $_rlQ = @$authDb->query("SELECT id, name, icon FROM realmlist WHERE id BETWEEN 1 AND 5");
      $_rlDb = [];
      while ($_rlQ && ($_rr = $_rlQ->fetch_assoc())) $_rlDb[intval($_rr['id'])] = $_rr;
      for ($_ri = 1; $_ri <= 5; $_ri++) {
        $_sm = (isset($_rstCfg['realms_meta'][strval($_ri)]) && is_array($_rstCfg['realms_meta'][strval($_ri)])) ? $_rstCfg['realms_meta'][strval($_ri)] : [];
        $_defN = $_rlDb[$_ri]['name'] ?? ($_sm['name'] ?? ($_ri === 1 ? $realmName : ($realmName . ' ' . $_ri)));
        $_defT = isset($_rlDb[$_ri]['icon']) ? ($_iconToType[intval($_rlDb[$_ri]['icon'])] ?? 'pve') : ($_sm['type'] ?? ($_ri === 1 ? $_pRealmUi : ($_ri === 2 ? 'pvp' : 'pve')));
        $_rMetaUi[$_ri] = ['name' => $_defN, 'type' => $_defT];
      }
      $_realmName2 = $_rMetaUi[2]['name'];
      $_activeMaintRealm = ($_rCountUi >= 2 && isset($_SESSION['ac_maint_realm']))
        ? max(1, min($_rCountUi, intval($_SESSION['ac_maint_realm']))) : 1;
      unset($_SESSION['ac_maint_realm']);
    ?>
    <form method="post" action="/" style="margin:0 0 18px;">
      <input type="hidden" name="action" value="save_reset_schedule">
<div id="capCard" data-ram-gb="<?= $_hostRamGb ?>" data-cpu-cores="<?= $_cpuCores ?>" data-rec-max="<?= $_recMaxBots ?>" class="card" data-rec-cap="<?= $_recHumanCap ?>" style="margin:0 0 18px 0;">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:nowrap;margin-bottom:10px;">
          <div style="display:flex;align-items:center;gap:6px;min-width:0;overflow:hidden;"><h2 style="margin:0;border:none;padding:0;white-space:nowrap;">Realm Identity, Bots &amp; Player Capacity</h2><span id="capHostPill" class="badge b-on" style="font-size:.69rem;padding:2px 6px;overflow:hidden;text-overflow:ellipsis;"><?= $_hostRamGb ?>GB / <?= $_cpuCores ?>T Ceiling: <?= number_format($_recMinBots) ?>–<?= number_format($_recMaxBots) ?> Bots &bull; <?= $_recHumanCap ?> Cap &bull; Peak Est: ~18.1 GB</span></div>
          <div style="display:inline-flex;align-items:center;gap:6px;flex-shrink:0;"><button type="submit" name="action" value="reset_maint_defaults" class="btn btn-sm btn-dark" onclick="return confirm('Restore factory defaults?');">Reset Defaults</button><button type="submit" name="apply_restart_now" value="1" class="btn btn-sm btn-amber" onclick="return confirm('Save shared settings and broadcast a 5-minute restart countdown across ALL active realms?');">Save &amp; Restart All (5m Warn)</button><button type="submit" name="action" value="save_reset_schedule" class="btn btn-sm btn-green">Save Shared Settings</button></div>
        </div>
        <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;background:#101319;border:1px solid var(--border);border-radius:6px;padding:8px 12px;margin-bottom:10px;">
          <label for="realmCountSel" style="font-size:.82rem;font-weight:600;color:#e2e8f0;white-space:nowrap;">Realms:</label>
          <select id="realmCountSel" name="realm_count" data-orig-count="<?= $_rCountUi ?>" onchange="onRealmCountChange(this.value)" style="background:#181b22;border:1px solid var(--border);color:#fff;padding:4px 7px;border-radius:5px;font-size:.8rem;font-weight:600;"><?php for ($_rc=1;$_rc<=5;$_rc++): ?><option value="<?= $_rc ?>"<?= $_rCountUi===$_rc?' selected':'' ?>><?= $_rc ?> Realm<?= $_rc===1?'':'s' ?></option><?php endfor; ?></select>
          <div id="foldTargetWrap" style="display:none;align-items:center;gap:5px;"><span style="font-size:.76rem;font-weight:600;color:#fbbf24;white-space:nowrap;">Fold Into:</span><select id="foldTargetSel" name="fold_target_realm" style="background:#181b22;border:1px solid #f59e0b;color:#fff;padding:4px 7px;border-radius:5px;font-size:.78rem;"><?php for ($_ft=1;$_ft<=5;$_ft++): ?><option value="<?= $_ft ?>"<?= $_foldTgtUi===$_ft?' selected':'' ?>>Realm <?= $_ft ?> (<?= htmlspecialchars($_rMetaUi[$_ft]['name']) ?>)</option><?php endfor; ?></select></div>
          <span style="color:var(--border);">|</span>
          <label for="hwScaleSlider" style="font-size:.82rem;font-weight:600;color:#e2e8f0;white-space:nowrap;">Scale:</label>
          <select id="hwScaleMult" onchange="applyHwScale(document.getElementById('hwScaleSlider').value)" style="background:#181b22;border:1px solid var(--border);color:#fff;padding:4px 7px;border-radius:5px;font-size:.8rem;font-weight:600;" title="Capacity Multiplier"><option value="1" selected>1&times;</option><option value="2">2&times;</option><option value="3">3&times;</option><option value="4">4&times;</option></select>
          <div style="display:inline-flex;align-items:center;gap:4px;position:relative;">
            <select id="netConnType" onchange="try{localStorage.setItem('ac_net_conn',this.value);}catch(e){}evalCapacityWarn(true)" style="background:#181b22;border:1px solid var(--border);color:#fff;padding:4px 7px;border-radius:5px;font-size:.8rem;" title="Select your ISP connection type and speed tier">
              <optgroup label="Cable / Coax (Asymmetric Upload)">
                <option value="coax_300">Coax 100–300 Mbps (~10 Mbps Up)</option>
                <option value="coax_500">Coax 500 Mbps (~20 Mbps Up)</option>
                <option value="coax_1g" selected>Coax 1 Gig (~35 Mbps Up)</option>
                <option value="coax_2g">Coax 1.2–2 Gig (~40 Mbps Up)</option>
                <option value="coax_hs">High-Split Coax 1–2 Gig (~200 Mbps Up)</option>
              </optgroup>
              <optgroup label="Fiber Internet (Symmetric Up = Down)">
                <option value="fib_300">Fiber 300 Mbps Symmetric</option>
                <option value="fib_500">Fiber 500 Mbps Symmetric</option>
                <option value="fib_1g">Fiber 1 Gig Symmetric</option>
                <option value="fib_2_5g">Fiber 2.5 Gig Symmetric</option>
                <option value="fib_5g">Fiber 5 Gig Symmetric</option>
                <option value="fib_10g">Fiber 10 Gig Symmetric</option>
              </optgroup>
              <optgroup label="DSL / Cellular / Satellite">
                <option value="dsl_cell">DSL / Fixed Wireless / 5G (~10 Mbps Up)</option>
                <option value="sat_leo">Starlink / Satellite (~20 Mbps Up)</option>
              </optgroup>
            </select>
            <button type="button" onclick="const el=document.getElementById('netHelpPop');el.style.display=el.style.display==='block'?'none':'block';" title="Coax vs. Fiber upload guide" style="background:#181b22;border:1px solid var(--border);color:#94a3b8;width:22px;height:24px;border-radius:5px;font-size:.76rem;font-weight:700;cursor:pointer;padding:0;">?</button>
            <div id="netHelpPop" style="display:none;position:absolute;top:30px;left:0;z-index:50;width:390px;max-width:90vw;background:#181b22;border:1px solid var(--border);border-radius:8px;padding:12px 14px;box-shadow:0 10px 25px rgba(0,0,0,.65);font-size:.78rem;line-height:1.45;color:#cbd5e1;">
              <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;"><strong style="color:#fff;">Why Upload Speed Matters (Coax vs. Fiber)</strong><button type="button" onclick="document.getElementById('netHelpPop').style.display='none'" style="background:none;border:none;color:#94a3b8;cursor:pointer;font-size:1rem;line-height:1;">&times;</button></div>
              <div style="margin-bottom:5px;"><strong style="color:#e2e8f0;">Standard Cable / Coax (100M – 2 Gig):</strong> Fast download, but DOCSIS cable caps upload at <strong>10–40 Mbps</strong>—safely supporting <strong>80–300 players</strong> depending on your plan tier.</div>
              <div style="margin-bottom:5px;"><strong style="color:#e2e8f0;">High-Split Coax (1–2 Gig):</strong> Upgraded cable areas offering ~200 Mbps upload—easily supporting <strong>1,000+ players</strong>.</div>
              <div style="margin-bottom:5px;"><strong style="color:#e2e8f0;">Fiber (300M – 10 Gig Symmetric):</strong> Upload matches download (300 to 10,000 Mbps)—network bandwidth is never a bottleneck, so your server scales purely to your RAM &amp; CPU ceiling.</div>
              <div><strong style="color:#e2e8f0;">DSL / 5G / Satellite:</strong> Lower or variable upload (~10–20 Mbps)—best for smaller friend groups (<strong>80–140 players</strong>).</div>
            </div>
          </div>
          <div style="display:inline-flex;align-items:center;gap:3px;"><input type="text" id="hwScaleNumInp" inputmode="decimal" maxlength="5" value="3.0" oninput="applyHwScale(this.value,false)" onblur="applyHwScale(this.value,true)" onkeydown="if(event.key==='Enter'){event.preventDefault();applyHwScale(this.value,true);this.blur();}" style="width:54px;height:28px;padding:3px 7px;font-size:.8rem;font-variant-numeric:tabular-nums;text-align:right;"><span class="sub" style="font-size:.78rem;">%</span></div><input type="range" id="hwScaleSlider" min="1.0" max="100" step="0.1" value="3.0" oninput="applyHwScale(this.value,true)" style="flex:1;min-width:150px;accent-color:#238636;cursor:pointer;">
          <span id="hwScalePct" class="badge b-on" style="min-width:64px;text-align:center;">66% (1&times;)</span>
          <span id="hwScalePlain" class="sub" style="font-size:.8rem;">67% of your machine &rarr; 1,500–2,000 AI bots &bull; 30 human players &bull; 30,000 AH items</span>
        </div>
        <div style="display:flex;flex-direction:column;gap:12px;">
          <div style="display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:8px;">
            <?php for ($_ri=1;$_ri<=5;$_ri++): $_rActive = ($_ri <= $_rCountUi); ?>
            <div id="realmSlotBox<?= $_ri ?>" style="display:flex;flex-direction:column;gap:5px;background:#101319;border:1px solid var(--border);border-radius:6px;padding:7px 9px;transition:opacity .15s;<?= $_rActive?'':'opacity:.38;pointer-events:none;filter:grayscale(.6);' ?>">
              <div style="display:flex;justify-content:space-between;align-items:center;gap:6px;">
                <span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">Realm <?= $_ri ?><?= $_ri===1?' (Main)':'' ?></span>
                <div style="display:inline-flex;align-items:center;gap:4px;"><select name="realm_type_<?= $_ri ?>"<?= $_rActive?'':' disabled' ?> style="background:#181b22;border:1px solid var(--border);color:#fff;padding:2px 6px;border-radius:4px;font-size:.74rem;">
                  <?php foreach ($_typeLblMap as $_tk=>$_tl): ?><option value="<?= $_tk ?>"<?= $_rMetaUi[$_ri]['type']===$_tk?' selected':'' ?>><?= $_tl ?></option><?php endforeach; ?></select><?php if ($_ri >= 2): ?><button type="button" onclick="openDelRealmModal(<?= $_ri ?>,'<?= htmlspecialchars($_rMetaUi[$_ri]['name'], ENT_QUOTES) ?>')"<?= $_rActive?'':' disabled' ?> title="Delete & Fold Realm <?= $_ri ?>" style="background:rgba(239,68,68,.16);border:1px solid rgba(239,68,68,.4);color:#f87171;border-radius:4px;padding:1px 5px;font-size:.72rem;font-weight:700;cursor:pointer;line-height:1.2;">&times;</button><?php endif; ?></div>
              </div>
              <input type="text" <?= $_ri===1?'id="realmNameInp" ':'' ?>name="realm_name_<?= $_ri ?>" maxlength="32" value="<?= htmlspecialchars($_rMetaUi[$_ri]['name']) ?>" style="width:100%;height:30px;font-size:.8rem;"<?= $_ri===1?' required':'' ?><?= $_rActive?'':' disabled' ?>>
            </div>
            <?php endfor; ?>
          </div>
          <div style="border-top:1px solid rgba(255,255,255,0.06);padding-top:10px;display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:8px;align-items:end;">
            <input type="hidden" id="botMinInp" name="bot_min" value="<?= $_curBMin ?>">
            <input type="hidden" id="botMaxInp" name="bot_max" value="<?= $_curBMax ?>">
            <input type="hidden" id="pLimInp" name="player_limit" value="<?= $playerLimit ?>">
            <input type="hidden" id="ahMinInp" name="ah_min" value="<?= $_ahMinUi ?>">
            <input type="hidden" id="ahMaxInp" name="ah_max" value="<?= $_ahMaxUi ?>">
            <div style="display:flex;flex-direction:column;gap:4px;text-align:center;"><span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">Bots Min</span><span class="badge b-off" style="font-size:.82rem;height:33px;width:100%;padding:0 6px;background:#101319;border:1px solid var(--border);color:#fff;display:inline-flex;align-items:center;justify-content:center;font-variant-numeric:tabular-nums;"><strong id="botMinPill"><?= number_format($_curBMin) ?></strong></span></div>
            <div style="display:flex;flex-direction:column;gap:4px;text-align:center;"><span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">Bots Max</span><span class="badge b-off" style="font-size:.82rem;height:33px;width:100%;padding:0 6px;background:#101319;border:1px solid var(--border);color:#fff;display:inline-flex;align-items:center;justify-content:center;font-variant-numeric:tabular-nums;"><strong id="botMaxPill"><?= number_format($_curBMax) ?></strong></span></div>
            <div style="display:flex;flex-direction:column;gap:4px;text-align:center;"><span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">Human Cap</span><span class="badge b-off" style="font-size:.82rem;height:33px;width:100%;padding:0 6px;background:#101319;border:1px solid var(--border);color:#fff;display:inline-flex;align-items:center;justify-content:center;font-variant-numeric:tabular-nums;"><strong id="pLimPill"><?= number_format($playerLimit) ?></strong></span></div>
            <div style="display:flex;flex-direction:column;gap:4px;text-align:center;"><span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">AH Min (15&times;)</span><span class="badge b-off" style="font-size:.82rem;height:33px;width:100%;padding:0 6px;background:#101319;border:1px solid var(--border);color:#fff;display:inline-flex;align-items:center;justify-content:center;font-variant-numeric:tabular-nums;"><strong id="ahMinPill"><?= number_format($_ahMinUi) ?></strong></span></div>
            <div style="display:flex;flex-direction:column;gap:4px;text-align:center;"><span class="sub" style="font-size:.68rem;text-transform:uppercase;letter-spacing:.4px;">AH Max (15&times;)</span><span class="badge b-off" style="font-size:.82rem;height:33px;width:100%;padding:0 6px;background:#101319;border:1px solid var(--border);color:#fff;display:inline-flex;align-items:center;justify-content:center;font-variant-numeric:tabular-nums;"><strong id="ahMaxPill"><?= number_format($_ahMaxUi) ?></strong></span></div>
          </div>
        </div>
        <div id="capSmartWarn" style="margin-top:10px;padding-top:10px;border-top:1px solid var(--border);font-size:.82rem;color:#94a3b8;line-height:1.45;"></div>
              </div>
      <div class="card" style="margin:0;">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
          <h2 style="margin:0;border:none;padding:0;">Automated Backup &amp; Core Update Crons</h2>
          <span class="sub" style="font-size:.76rem;">Syncs within 60s of saving</span>
        </div>
        <div class="create-form" style="align-items:center;gap:12px;flex-wrap:wrap;">
          <label class="sub" style="font-size:.8rem;">DB Backups:</label>
          <select id="bkpHrsSel" name="backup_hours" onchange="evalCapacityWarn()"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
            <?php foreach ([1,2,3,4,6,12,24] as $_bh): ?>
              <option value="<?= $_bh ?>"<?= $_bkpHrs===$_bh?" selected":"" ?>>Every <?= $_bh ?>h</option>
            <?php endforeach; ?>
          </select>
          <label class="sub" style="font-size:.8rem;">Max Kept:</label>
          <input type="number" id="bkpKeepInp" name="backup_max_keep" min="10" max="3000" step="10"
            value="<?= $_bkpKeepUi ?>" oninput="evalCapacityWarn()" style="width:78px;" required>
          <span>|</span>
          <label style="display:inline-flex;align-items:center;gap:6px;font-size:.82rem;cursor:pointer;">
            <input type="checkbox" name="upd_enabled" value="1"<?= $_updEn?" checked":"" ?>
              style="width:15px;height:15px;accent-color:#238636;">Weekly Core Update</label>
          <select name="upd_dow"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
            <?php foreach ($_dowNames as $_di=>$_dn): ?>
              <option value="<?= $_di ?>"<?= $_updDow===$_di?" selected":"" ?>><?= $_dn ?></option>
            <?php endforeach; ?>
          </select>
          <input type="time" name="upd_time" value="<?= htmlspecialchars($_updTime) ?>"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;" required>
        </div>
      </div>
    </form>
    <div style="display:flex;align-items:flex-end;gap:4px;margin-bottom:-1px;padding-left:6px;position:relative;z-index:2;flex-wrap:wrap;">
      <?php for ($_fi = 1; $_fi <= 5; $_fi++):
        $_fAct = ($_fi <= $_rCountUi);
        $_fTitle = $_rMetaUi[$_fi]['name'];
        $_fTag = $_typeLblMap[$_rMetaUi[$_fi]['type']] ?? 'PvE';
        $_fIsPvp = in_array($_rMetaUi[$_fi]['type'], ['pvp', 'rppvp'], true);
      ?><button type="button" id="mFolderTab<?= $_fi ?>"<?= $_fAct?'':' disabled' ?> onclick="switchMaintRealm(<?= $_fi ?>)" style="padding:8px 16px;border-radius:8px 8px 0 0;border:1px solid var(--border);border-bottom:<?= $_activeMaintRealm===$_fi?'1px solid var(--card)':'1px solid var(--border)' ?>;background:<?= $_activeMaintRealm===$_fi?'var(--card)':'#101319' ?>;color:<?= $_activeMaintRealm===$_fi?'#fff':'#94a3b8' ?>;font-weight:700;font-size:.84rem;cursor:<?= $_fAct?'pointer':'default' ?>;display:inline-flex;align-items:center;gap:7px;transition:opacity .15s;<?= $_fAct?'':'opacity:.35;pointer-events:none;filter:grayscale(.7);' ?>"><span><?= htmlspecialchars($_fTitle) ?></span><span class="badge <?= $_fAct?($_fIsPvp?'b-gm':'b-on'):'b-off' ?>" style="font-size:.68rem;padding:1px 6px;"><?= $_fTag ?></span></button><?php endfor; ?>
    </div>
    <?php foreach (range(1, $_rCountUi) as $_ridLoop):
      $_rSub = (isset($_rstCfg['realms'][strval($_ridLoop)]) && is_array($_rstCfg['realms'][strval($_ridLoop)]))
        ? $_rstCfg['realms'][strval($_ridLoop)] : ($_ridLoop === 1 ? $_rstCfg : []);
      if (!empty($_tOverride[$_ridLoop])) $_rSub = array_merge($_rSub, $_tOverride[$_ridLoop]);
      $_rEn = !empty($_rSub['enabled']);
      $_rFr = in_array($_rSub['freq'] ?? '', ['daily','weekly','monthly'], true) ? $_rSub['freq'] : 'daily';
      $_rDw = max(0, min(6, intval($_rSub['dow'] ?? 0)));
      $_rDm = max(1, min(28, intval($_rSub['dom'] ?? 1)));
      $_rTm = preg_match('/^([01]\d|2[0-3]):([0-5]\d)$/', (string)($_rSub['reset_time'] ?? ''))
        ? $_rSub['reset_time'] : '06:00';
      $_rWm = max(1, min(30, intval($_rSub['warn_min'] ?? 5)));
      $_rMs = (string)($_rSub['message'] ?? '{cadence} {time} maintenance — back in ~2 minutes!');
      $_rDisp = date('g:i A', strtotime($_rTm));
      $_rTitle = $_rMetaUi[$_ridLoop]['name'];
      $_rBdg = !$_rEn ? 'Disabled' : ($_rFr === 'weekly'
        ? ('Active &bull; Weekly (' . $_dowNames[$_rDw] . ' ' . $_rDisp . ')')
        : ($_rFr === 'monthly' ? ('Active &bull; Monthly (' . $_ordFn($_rDm) . ' ' . $_rDisp . ')')
        : ('Active &bull; Daily (' . $_rDisp . ')')));
      $_rPrev = str_replace(['{cadence}', '{time}', '{mins}'], [ucfirst($_rFr), $_rDisp, (string)$_rWm], $_rMs);
    ?>
    <form method="post" action="/" id="mFolderPane<?= $_ridLoop ?>"
      style="display:<?= $_activeMaintRealm===$_ridLoop?'block':'none' ?>;margin:0 0 18px;">
      <input type="hidden" name="action" value="save_realm_schedule">
      <input type="hidden" name="target_realm" value="<?= $_ridLoop ?>">
      <div class="card" style="margin:0;border-top-left-radius:0;">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:12px;">
          <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
            <h2 style="margin:0;border:none;padding:0;"><?= htmlspecialchars($_rTitle) ?> &mdash; Reset &amp; Broadcast</h2>
            <span class="badge <?= $_rEn?'b-on':'b-off' ?>"><?= $_rBdg ?></span>
          </div>
          <div style="display:inline-flex;gap:8px;">
            <button type="submit" id="rRestartBtn<?= $_ridLoop ?>" name="apply_restart_now" value="1" class="btn btn-sm btn-amber"
              onclick="return confirm('Save and broadcast restart countdown to <?= htmlspecialchars($_rTitle, ENT_QUOTES) ?>?');">
              Save &amp; Restart (<?= $_rWm ?>m Warn)</button>
            <button type="submit" name="action" value="save_realm_schedule" class="btn btn-sm btn-green">
              Save Schedule</button>
          </div>
        </div>
        <div class="create-form" style="align-items:center;gap:8px;margin-bottom:10px;">
          <label style="display:inline-flex;align-items:center;gap:6px;font-size:.82rem;cursor:pointer;">
            <input type="checkbox" name="reset_enabled" value="1"<?= $_rEn?' checked':'' ?>
              style="width:15px;height:15px;accent-color:#238636;">Enable</label>
          <select name="reset_freq" onchange="toggleResetCadence(this.value,<?= $_ridLoop ?>)"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
            <option value="daily"<?= $_rFr==='daily'?' selected':'' ?>>Daily</option>
            <option value="weekly"<?= $_rFr==='weekly'?' selected':'' ?>>Weekly</option>
            <option value="monthly"<?= $_rFr==='monthly'?' selected':'' ?>>Monthly</option>
          </select>
          <div id="resetDowWrap<?= $_ridLoop ?>" style="display:<?= $_rFr==='weekly'?'inline-flex':'none' ?>;">
            <select name="reset_dow"
              style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
              <?php foreach ($_dowNames as $_di=>$_dn): ?>
                <option value="<?= $_di ?>"<?= $_rDw===$_di?' selected':'' ?>><?= $_dn ?></option>
              <?php endforeach; ?>
            </select>
          </div>
          <div id="resetDomWrap<?= $_ridLoop ?>" style="display:<?= $_rFr==='monthly'?'inline-flex':'none' ?>;">
            <select name="reset_dom"
              style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
              <?php for ($_m=1;$_m<=28;$_m++): ?>
                <option value="<?= $_m ?>"<?= $_rDm===$_m?' selected':'' ?>><?= $_ordFn($_m) ?></option>
              <?php endfor; ?>
            </select>
          </div>
          <input type="time" name="reset_time" value="<?= htmlspecialchars($_rTm) ?>"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;" required>
          <select name="warn_min" onchange="const b=document.getElementById('rRestartBtn<?= $_ridLoop ?>');if(b)b.textContent='Save & Restart ('+this.value+'m Warn)';"
            style="background:#101319;border:1px solid var(--border);color:#fff;padding:6px 8px;border-radius:5px;font-size:.82rem;">
            <?php foreach ([1,2,3,5,10,15,20,30] as $_wm): ?>
              <option value="<?= $_wm ?>"<?= $_rWm===$_wm?' selected':'' ?>><?= $_wm ?>m lead</option>
            <?php endforeach; ?>
          </select>
        </div>
        <div style="display:flex;gap:8px;align-items:center;margin-bottom:8px;">
          <input type="text" name="reset_message" maxlength="140" value="<?= htmlspecialchars($_rMs) ?>" style="flex:1;">
          <button type="submit" name="action" value="test_reset_warn" class="btn btn-sm btn-dark">Test Broadcast</button>
        </div>
        <div style="font-size:.76rem;color:#94a3b8;padding-top:6px;border-top:1px solid var(--border);">
          <strong style="color:#e2e8f0;">Preview:</strong>
          <code>[SERVER] Restart in <?= $_rWm ?>:00 &mdash; <?= htmlspecialchars($_rPrev) ?></code>
        </div>
      </div>
    </form>
    <?php endforeach; ?>
    <script>function onRealmCountChange(val){
  const n=Math.max(1,Math.min(5,parseInt(val||"1",10)));
  const sel=document.getElementById("realmCountSel");
  const orig=parseInt(sel?.dataset.origCount||"1",10);
  for(let i=1;i<=5;i++){
    const box=document.getElementById("realmSlotBox"+i);
    if(box){
      const on=(i<=n);
      box.style.display="flex";
      box.style.opacity=on?"1":"0.38";
      box.style.pointerEvents=on?"auto":"none";
      box.style.filter=on?"none":"grayscale(0.6)";
      box.querySelectorAll("input,select,button").forEach(el=>{el.disabled=!on;});
    }
    const mt=document.getElementById("mFolderTab"+i);
    if(mt){const on=(i<=n);mt.disabled=!on;mt.style.opacity=on?"1":"0.35";mt.style.pointerEvents=on?"auto":"none";mt.style.filter=on?"none":"grayscale(0.7)";mt.style.cursor=on?"pointer":"default";}
  }
  const fw=document.getElementById("foldTargetWrap"), fs=document.getElementById("foldTargetSel");
  if(fw&&fs){
    fw.style.display=(n<orig)?"flex":"none";
    Array.from(fs.options).forEach(o=>{o.disabled=(parseInt(o.value,10)>n);o.style.display=(parseInt(o.value,10)<=n)?"":"none";});
    if(parseInt(fs.value,10)>n) fs.value="1";
  }
  evalCapacityWarn(true);
}
function switchMaintRealm(r){[1,2,3,4,5].forEach(i=>{
      const p=document.getElementById('mFolderPane'+i),t=document.getElementById('mFolderTab'+i);
      if(p)p.style.display=(i===r)?'block':'none';
      if(t){t.style.background=(i===r)?'var(--card)':'#101319';t.style.color=(i===r)?'#fff':'#94a3b8';
        t.style.borderBottom=(i===r)?'1px solid var(--card)':'1px solid var(--border)';}});}
    function toggleResetCadence(v,i){i=i||1;
      const dw=document.getElementById('resetDowWrap'+i),dm=document.getElementById('resetDomWrap'+i);
      if(dw)dw.style.display=(v==='weekly')?'inline-flex':'none';
      if(dm)dm.style.display=(v==='monthly')?'inline-flex':'none';}
function applyHwScale(pct,commit){
  let raw=parseFloat(String(pct).replace(/[^0-9.]/g,""));
  const sld=document.getElementById("hwScaleSlider"),num=document.getElementById("hwScaleNumInp");
  if(isNaN(raw)){if(commit){raw=1.0;}else{return;}}
  pct=Math.max(1.0,Math.min(100,Math.round(raw*10)/10));
  if(sld && parseFloat(sld.value)!==pct) sld.value=String(pct);
  if(num && (commit || document.activeElement!==num)) num.value=pct.toFixed(1);
  const mult=Math.max(1,Math.min(4,parseInt(document.getElementById("hwScaleMult")?.value||"1",10)));
  const card=document.getElementById("capCard");
  const recMax=parseInt(card?.dataset.recMax||"3000",10);
  const ramGb=parseInt(card?.dataset.ramGb||"32",10);
  const safeRam=Math.max(8,Math.round(ramGb*0.85));
  const maxPlayers=Math.min(1000,Math.max(30,Math.floor((safeRam-6.5-(recMax*0.0055))*40)));
  let bMax=Math.min(20000,Math.max(10,Math.round((recMax*(pct/100)*mult)/10)*10));
  let bMin=Math.max(10,Math.round((bMax*0.75)/10)*10);
  let pCap=Math.min(10000,Math.max(5,Math.round((maxPlayers*(pct/100)*mult)/5)*5));
  const iB0=document.getElementById("botMinInp"),iB1=document.getElementById("botMaxInp"),iP=document.getElementById("pLimInp");
  if(iB0)iB0.value=bMin; if(iB1)iB1.value=bMax; if(iP)iP.value=pCap; const pB0=document.getElementById('botMinPill'),pB1=document.getElementById('botMaxPill'),pP=document.getElementById('pLimPill'); if(pB0)pB0.textContent=bMin.toLocaleString(); if(pB1)pB1.textContent=bMax.toLocaleString(); if(pP)pP.textContent=pCap.toLocaleString();
  evalCapacityWarn(true);
}
function evalCapacityWarn(fromSlider){
  const card=document.getElementById("capCard"),box=document.getElementById("capSmartWarn");
  if(!card||!box)return;
  const ramGb=parseInt(card.dataset.ramGb||"32",10),cores=parseInt(card.dataset.cpuCores||"4",10);
  const recMax=parseInt(card.dataset.recMax||"3000",10);
  const bMin=parseInt(document.getElementById("botMinInp")?.value||"1500",10);
  const bMax=parseInt(document.getElementById("botMaxInp")?.value||"2000",10);
  const pCap=parseInt(document.getElementById("pLimInp")?.value||"30",10);
  const bHrs=parseInt(document.getElementById("bkpHrsSel")?.value||"3",10);
  const bKeep=parseInt(document.getElementById("bkpKeepInp")?.value||"750",10);
  const a0=Math.max(1000,bMin*15),a1=Math.max(a0,bMax*15);
  const i0=document.getElementById("ahMinInp"),i1=document.getElementById("ahMaxInp");
  if(i0)i0.value=a0; if(i1)i1.value=a1; const pA0=document.getElementById('ahMinPill'),pA1=document.getElementById('ahMaxPill'),pB0b=document.getElementById('botMinPill'),pB1b=document.getElementById('botMaxPill'),pPb=document.getElementById('pLimPill'); if(pA0)pA0.textContent=a0.toLocaleString(); if(pA1)pA1.textContent=a1.toLocaleString(); if(pB0b)pB0b.textContent=bMin.toLocaleString(); if(pB1b)pB1b.textContent=bMax.toLocaleString(); if(pPb)pPb.textContent=pCap.toLocaleString();
  const ahMax=a1;
  const rCnt=Math.max(1,Math.min(5,parseInt(document.getElementById("realmCountSel")?.value||"1",10)));
  const isDual=(rCnt>=2);
  const totBMin=bMin*rCnt, totBMax=bMax*rCnt, totPCap=pCap*rCnt, totAhMax=ahMax*rCnt;
  const baseWsGb=6.5+((rCnt-1)*5.5);
  const safeRam=Math.max(8,Math.round(ramGb*0.85));
  const peakGb=baseWsGb+(totBMax*0.0055)+(totPCap*0.02)+(totAhMax*0.000005);
  const leftGb=Math.max(0,safeRam-peakGb).toFixed(1);
  const pctRam=Math.min(999,Math.round((peakGb/safeRam)*100));
  const maxSafePlayers=Math.min(1000,Math.max(30,Math.floor((safeRam-baseWsGb-(totBMax*0.0055))*40)));
  const multEl=document.getElementById("hwScaleMult");
  if(!fromSlider&&multEl){
    const autoMult=Math.max(1,Math.min(4,Math.ceil(Math.max(bMax/recMax,pCap/maxSafePlayers))));
    multEl.value=String(autoMult);
  }
  const mult=Math.max(1,Math.min(4,parseInt(multEl?.value||"1",10)));
  const scalePct=(pCap===30&&bMax===2000&&mult===1)?3.0:Math.max(1.0,Math.min(100,Math.round((pCap/(maxSafePlayers*mult))*1000)/10));
  const sld=document.getElementById("hwScaleSlider"),num=document.getElementById("hwScaleNumInp"),pctBadge=document.getElementById("hwScalePct"),plainTxt=document.getElementById("hwScalePlain");
  if(sld&&!fromSlider)sld.value=String(scalePct);
  if(num&&!fromSlider&&document.activeElement!==num)num.value=scalePct.toFixed(1);
  const dispPct=(sld?parseFloat(sld.value):scalePct).toFixed(1);
  const connSel=document.getElementById("netConnType");
  const connType=connSel?connSel.value:"coax_1g";
  const connMap={
    coax_300:{up:10,safe:80,name:"Coax 100–300 Mbps"},
    coax_500:{up:20,safe:160,name:"Coax 500 Mbps"},
    coax_1g:{up:35,safe:250,name:"Coax 1 Gig"},
    coax_2g:{up:40,safe:300,name:"Coax 1.2–2 Gig"},
    coax_hs:{up:200,safe:2000,name:"High-Split Coax 1–2 Gig"},
    fib_300:{up:300,safe:3000,name:"Fiber 300 Mbps"},
    fib_500:{up:500,safe:5000,name:"Fiber 500 Mbps"},
    fib_1g:{up:1000,safe:10000,name:"Fiber 1 Gig"},
    fib_2_5g:{up:2500,safe:10000,name:"Fiber 2.5 Gig"},
    fib_5g:{up:5000,safe:10000,name:"Fiber 5 Gig"},
    fib_10g:{up:10000,safe:10000,name:"Fiber 10 Gig"},
    dsl_cell:{up:10,safe:80,name:"DSL / Fixed Wireless"},
    sat_leo:{up:20,safe:140,name:"Starlink / Satellite"}
  };
  const ci=connMap[connType]||connMap.coax_1g;
  const upMbps=Math.max(2,Math.round(totPCap*0.07));
  const netOver=upMbps>ci.up;
  const netWarn=!netOver&&upMbps>(ci.up*0.65);
  const hwOver=peakGb>safeRam;
  const hwHeavy=totBMax>recMax||totPCap>maxSafePlayers;
  if(pctBadge){
    pctBadge.textContent=dispPct+"% ("+mult+"×)";
    pctBadge.className="badge "+((hwOver||netOver)?"b-ban":((hwHeavy||netWarn)?"b-gm":"b-on"));
  }
  if(plainTxt){
    const perLbl=(rCnt>=2)?"<strong>Per Realm:</strong> ":"";
    const splitNote=(rCnt>=2)?(" <span class=\"sub\">&rarr; <strong>"+totBMin.toLocaleString()+"–"+totBMax.toLocaleString()+" total bots</strong> &bull; <strong>"+totPCap.toLocaleString()+" total players</strong></span>"):"";
    plainTxt.innerHTML=dispPct+"% @ "+mult+"&times; &rarr; "+perLbl+"<strong>"+bMin.toLocaleString()+"–"+bMax.toLocaleString()+" AI bots</strong> &bull; <strong>"+pCap.toLocaleString()+" human players</strong> &bull; <strong>"+ahMax.toLocaleString()+" AH items</strong>"+splitNote;
  }
  const diskGb=(bKeep*0.0295).toFixed(1),retDays=Math.round((bKeep*bHrs)/24);
  const recPct=(Math.max(1.0,Math.min(100,Math.round((ci.safe/maxSafePlayers)*1000)/10))).toFixed(1);
  let color="#4ade80",label="Safe",msg="Hardware ("+peakGb.toFixed(1)+"/"+safeRam+" GB RAM, "+pctRam+"%) and "+ci.name+" (~"+upMbps+" of ~"+ci.up.toLocaleString()+" Mbps upload) both have plenty of headroom.";
  if(hwOver){
    color="#f87171"; label="Hardware Overload Risk"; msg="Needs ~"+peakGb.toFixed(1)+" GB RAM ("+pctRam+"%), exceeding your "+safeRam+" GB safe limit ("+ramGb+" GB total) &mdash; lower the multiplier or slider.";
  }else if(netOver){
    color="#f87171"; label="Upload Exceeds "+ci.name; msg="Hardware is safe (~"+peakGb.toFixed(1)+" GB RAM), but "+pCap.toLocaleString()+" players needs ~"+upMbps+" Mbps upload (exceeds "+ci.name+" ~"+ci.up+" Mbps max upload; slide to ~"+recPct+"% for ~"+ci.safe.toLocaleString()+" players or upgrade to High-Split Coax / Fiber).";
  }else if(hwHeavy&&netWarn){
    color="#fbbf24"; label="Heavy Hardware & Upload"; msg="Uses ~"+peakGb.toFixed(1)+" GB RAM ("+pctRam+"%) AND ~"+upMbps+" Mbps upload (nearing "+ci.name+" ~"+ci.safe.toLocaleString()+"-player ceiling).";
  }else if(netWarn){
    color="#fbbf24"; label="Upload Bottleneck on "+ci.name; msg="Your "+ramGb+" GB RAM is safe (~"+peakGb.toFixed(1)+" GB used), but "+pCap.toLocaleString()+" players needs ~"+upMbps+" Mbps upload ("+ci.name+" ~"+ci.up+" Mbps up safely handles ~"+ci.safe.toLocaleString()+" players; slide to ~"+recPct+"% or switch to High-Split Coax / Fiber).";
  }else if(hwHeavy){
    color="#fbbf24"; label="Heavy Hardware Load"; msg="Using ~"+peakGb.toFixed(1)+" GB of "+safeRam+" GB usable RAM ("+pctRam+"%) &mdash; above 100% (1&times;) safe ceiling (~"+recMax.toLocaleString()+" bots / ~"+maxSafePlayers.toLocaleString()+" players).";
  }
  box.innerHTML="<strong style=\"color:"+color+";\">"+label+" &mdash;</strong> "+msg+"<br><span class=\"sub\">What you get: "+totBMin.toLocaleString()+"–"+totBMax.toLocaleString()+" AI bots + "+totPCap.toLocaleString()+" human players + "+totAhMax.toLocaleString()+" AH items (~"+leftGb+" GB RAM headroom left &bull; ~"+upMbps+" Mbps upload) &bull; Backups: ~"+diskGb+" GB disk (~"+retDays+" days kept).</span>";
}
function toggleAhAuto(){
  const auto=document.getElementById('ahAutoChk')?.checked;
  const aMin=document.getElementById('ahMinInp'),aMax=document.getElementById('ahMaxInp');
  if(!aMin||!aMax)return;
  aMin.readOnly=!!auto;aMax.readOnly=!!auto;
  aMin.style.opacity=auto?'0.65':'1';aMax.style.opacity=auto?'0.65':'1';
  if(auto){
    const bMin=+document.getElementById('botMinInp')?.value||0,bMax=+document.getElementById('botMaxInp')?.value||0;
    aMin.value=Math.max(1000,bMin*15);aMax.value=Math.max(+aMin.value,bMax*15);
  }
  evalCapacityWarn();
}
document.addEventListener('DOMContentLoaded',()=>{try{const sc=localStorage.getItem('ac_net_conn');const el=document.getElementById('netConnType');if(sc&&el)el.value=sc;}catch(e){}
  document.getElementById('botMinInp')?.addEventListener('input',()=>{if(document.getElementById('ahAutoChk')?.checked)toggleAhAuto();});
  document.getElementById('botMaxInp')?.addEventListener('input',()=>{if(document.getElementById('ahAutoChk')?.checked)toggleAhAuto();});
  toggleAhAuto();
});</script>
    <div class="card" id="bkpCard" style="margin-top:18px;">
      <h2>Database Backups &amp; Atomic Restore (<?= number_format($totalBkpRows) ?>)</h2>
      <p class="sub" style="margin:-6px 0 12px;">Archives cover <code>acore_auth</code>, <code>acore_playerbots</code>, and all active realm character DBs (10 per page).</p>
      <table>
        <thead><tr><th>#</th><th>Archive File</th><th>Created</th><th>Size</th><th>Age</th><th>Restore</th></tr></thead>
        <tbody>
        <?php if (!count($pagedBackups)): ?>
          <tr><td colspan="6" class="sub">No backup archives found in <code>/ac_backups</code>.</td></tr>
        <?php else: ?>
          <?php foreach ($pagedBackups as $idx => $bf):
            $rowNum = ($bkpPage - 1) * $bkpPerPage + $idx + 1;
            $ageSec = max(0, time() - $bf['mtime']);
            $ageStr = number_format(floor($ageSec / 86400)) . 'd ' . floor(($ageSec % 86400) / 3600) . 'h ' . floor(($ageSec % 3600) / 60) . 'm ago';
            $fEsc = htmlspecialchars($bf['name'], ENT_QUOTES);
          ?>
          <tr>
            <td><?= number_format($rowNum) ?></td>
            <td><code><?= htmlspecialchars($bf['name']) ?></code></td>
            <td style="white-space:nowrap;"><?= $bf['mtime'] ? date('n/j/Y g:i:s A', $bf['mtime']) : 'Unknown' ?></td>
            <td><?= fmtBytes($bf['size']) ?></td>
            <td class="sub" style="white-space:nowrap;"><?= $ageStr ?></td>
            <td><button type="button" class="btn btn-sm btn-amber" onclick="openRestoreModal('<?= $fEsc ?>')">Restore</button></td>
          </tr>
          <?php endforeach; ?>
        <?php endif; ?>
        </tbody>
      </table>
      <?= renderPager($bkpPage, $bkpTotalPages, 'bkp_p', '', 0, $totalBkpRows, $bkpPerPage) ?>
    </div>
  </div>
  <?php endif; ?>

  <?php if ($curGm >= 1 || $isOwner): ?>
  <div id="gmqpModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
    <div class="ac-mbox" style="width:460px;max-width:95vw;position:relative;">
      <button type="button" onclick="document.getElementById('gmqpModal').classList.remove('open')" title="Close" style="position:absolute;top:14px;right:16px;background:none;border:none;color:#888;font-size:1.35rem;line-height:1;cursor:pointer;">&times;</button>
      <h3 style="margin:0 0 8px;color:#38bdf8;">GMQuickPad v1.0.2 — In-Game Admin Addon</h3>
      <p class="sub" style="margin:0 0 10px;line-height:1.45;">Zero-dependency floating GM console for <strong>WoW 3.3.5a (12340)</strong>. Automatically verifies your <code>GM 1+</code> level on login and remains completely hidden for regular players.</p>
      <ul style="margin:0 0 12px;padding-left:18px;font-size:.82rem;color:var(--text);line-height:1.55;">
        <li><strong>Travel &amp; QoL:</strong> Instant city teleports, <code>+1,000g</code>, <code>Set Lvl</code> (custom 1–80), <code>Learn Spells</code>, <code>Max Skills</code>, <code>Speed 3x/1x</code>, <code>Fly On/Off</code>, and <code>GM On/Off</code>.</li>
        <li><strong>AI Playerbots:</strong> Auto-routes <code>summon</code>, <code>follow</code>, <code>stay</code>, <code>attack</code>, <code>autogear</code>, and <code>nc +/-grind</code> to <code>/p</code> or <code>/ra</code>.</li>
        <li><strong>Moderation Suite:</strong> Target capture (<code>Use Target</code>) or manual input for <code>Appear</code>, <code>Summon</code>, <code>Add Bot</code>, <code>Kick</code>, <code>Ban Acct</code>, <code>Ban Char</code>, <code>Mute</code>, and smart <code>Unban</code>.</li>
      </ul>
      <div style="background:#101319;border:1px solid var(--border);border-radius:6px;padding:8px 10px;font-size:.78rem;color:var(--muted);margin-bottom:12px;">
        <strong>Install:</strong> Extract <code>GMQuickPad/</code> into <code>World of Warcraft/Interface/AddOns/</code>, restart WoW, then click the draggable <strong>GM</strong> minimap button (or type <code>/gmqp</code>).
      </div>
      <div class="ac-macts">
        <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('gmqpModal').classList.remove('open')">Cancel</button>
        <form method="post" action="/" style="display:inline-flex;margin:0;" onsubmit="document.getElementById('gmqpModal').classList.remove('open')">
          <input type="hidden" name="action" value="download_gmquickpad">
          <button type="submit" class="btn btn-sm btn-green">Download GMQuickPad.zip</button>
        </form>
      </div>
    </div>
  </div>
  <?php endif; ?>

  <?php if ($isOwner): ?>
  <div id="updModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <div class="ac-mbox" style="width:440px;max-width:95vw;position:relative;">
    <button type="button" onclick="document.getElementById('updModal').classList.remove('open')" title="Close" style="position:absolute;top:14px;right:16px;background:none;border:none;color:#888;font-size:1.35rem;line-height:1;cursor:pointer;">&times;</button>
    <h3 style="margin:0 0 10px;color:#38bdf8;">Portal Updates</h3>
    <div style="background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:10px 12px;font-size:.84rem;margin-bottom:12px;">
      <div>Installed: <strong><?= APP_VERSION ?></strong> &bull; Latest: <strong><?= htmlspecialchars($_updState['latest'] ?? APP_VERSION) ?></strong></div>
      <div class="sub" style="margin-top:4px;font-size:.76rem;">Last checked: <?= !empty($_updState['checked_at']) ? date('n/j/Y g:i A', intval($_updState['checked_at'])) : 'Never' ?></div>
    </div>
    <div style="display:flex;justify-content:flex-end;align-items:center;gap:8px;">
      <div style="display:flex;gap:8px;">
        <?php if ($isOwner && !empty($_updState['available'])): ?>
        <form method="post" style="margin:0;">
          <input type="hidden" name="action" value="apply_update">
          <button type="submit" class="btn btn-sm btn-green">Update Now</button>
        </form>
        <?php endif; ?>
        <button type="button" class="btn btn-sm" onclick="document.getElementById('updModal').classList.remove('open')">Close</button>
      </div>
    </div>
  </div>
  </div>
  <?php endif; ?>
</div>
<div id="clModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <div class="ac-mbox" style="width:580px;max-width:95vw;position:relative;">
    <button type="button" onclick="document.getElementById('clModal').classList.remove('open')" title="Close" style="position:absolute;top:14px;right:16px;background:none;border:none;color:#888;font-size:1.35rem;line-height:1;cursor:pointer;">&times;</button>
    <h3 style="margin:0 0 12px;color:#38bdf8;">Changelog</h3>
    <div id="cl-list" style="font-size:.84rem;line-height:1.55;color:#cbd5e1;max-height:68vh;overflow-y:auto;padding-right:6px;">
      <?php
        $clRaw = @file_get_contents(dirname(__DIR__) . '/CHANGELOG.md') ?: '';
        $clBlocks = preg_split('/^##\s+/m', $clRaw);
        array_shift($clBlocks);
        foreach ($clBlocks as $blk):
            $lines = preg_split('/\R/', trim($blk));
            $hdr = array_shift($lines);
            $verLbl = htmlspecialchars($hdr);
            $dateLbl = '';
            if (preg_match('/^\[?([^\]\s]+)\]?\s*-\s*(.+)$/', $hdr, $hm)) {
                $verLbl = htmlspecialchars($hm[1]);
                $rhs = trim($hm[2]);
                if (preg_match('/^(.+?)\s*\(([^)]+)\)$/', $rhs, $rm2)) {
                    $verLbl .= ' - ' . htmlspecialchars(trim($rm2[1]));
                    $dateLbl = ' <span class="sub" style="font-weight:400;">(' . htmlspecialchars(trim($rm2[2])) . ')</span>';
                } else {
                    $dateLbl = ' <span class="sub" style="font-weight:400;">(' . htmlspecialchars($rhs) . ')</span>';
                }
            }
            $items = [];
            foreach ($lines as $ln) {
                $ln = trim($ln);
                if (strpos($ln, '* ') === 0 || strpos($ln, '- ') === 0) {
                    $txt = htmlspecialchars(substr($ln, 2));
                    $txt = preg_replace('/\*\*(.+?)\*\*/', '<strong>$1</strong>', $txt);
                    $txt = preg_replace('/`([^`]+)`/', '<code>$1</code>', $txt);
                    $items[] = $txt;
                }
            }
            if (!$items) continue;
      ?>
      <div class="cl-entry">
        <div style="font-weight:700;color:#fff;margin-bottom:4px;"><?= $verLbl ?><?= $dateLbl ?></div>
        <ul style="margin:0;padding-left:18px;">
          <?php foreach ($items as $it): ?><li><?= $it ?></li><?php endforeach; ?>
        </ul>
      </div>
      <?php endforeach; ?>
    </div>
    <div id="cl-pager" style="display:none;justify-content:space-between;align-items:center;margin-top:14px;padding-top:10px;border-top:1px solid var(--border);">
      <button type="button" id="cl-prev" class="btn btn-sm btn-dark" onclick="renderClPage(window._clPg-1)">&larr; Prev</button>
      <span id="cl-info" class="sub" style="font-size:.8rem;">Page 1 of 1</span>
      <button type="button" id="cl-next" class="btn btn-sm btn-dark" onclick="renderClPage(window._clPg+1)">Next &rarr;</button>
    </div>
    <div class="ac-macts" style="margin-top:14px;">
      <button type="button" class="btn btn-sm" onclick="document.getElementById('clModal').classList.remove('open')">Close</button>
    </div>
  </div>
</div>
<div id="aboutModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <div class="ac-mbox" style="width:640px;max-width:95vw;">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
      <div style="display:flex;align-items:center;gap:8px;"><h3 id="aboutModalTitle" style="margin:0;">About AzerothCore Portal</h3><span class="badge b-off" style="font-size:.75rem;padding:2px 8px;"><?= APP_VERSION ?></span></div>
      <span class="badge b-off" id="aboutPageBadge">Page 1 / 3</span>
    </div>
    <div id="aboutPage1" style="min-height:285px;">
      <p class="sub" style="margin:0 0 10px;line-height:1.45;">Self-hosted Wrath of the Lich King (<?= htmlspecialchars($wowVer) ?>) multi-realm control, moderation, and live telemetry portal built for autonomous Docker deployments.</p>
      <div style="background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:10px 12px;font-size:.82rem;line-height:1.55;">
        <div style="font-weight:600;color:#fff;margin-bottom:6px;">Core Capabilities &amp; Automation</div>
        <ul style="margin:0;padding-left:18px;color:#cbd5e1;">
          <li><strong>Native SRP6 Auth &amp; 5-Tier RBAC:</strong> Enforces WoW <?= htmlspecialchars($wowVer) ?> SRP6 login verification with Owner, Admin (GM 3), Game Master (GM 2), Moderator (GM 1), and Player (0) isolation plus universal 20s outdoor logout parity.</li>
          <li><strong>1–5 Multi-Realm &amp; Autonomous World:</strong> Scales from 1 to 5 independent realms (<code>PvE</code>, <code>PvP</code>, <code>RP</code>, <code>RP-PvP</code>) with automatic free host port discovery, 1,500–2,000 AI Playerbots per realm, and a self-stocking 3-faction AH Bot.</li>
          <li><strong>Live Telemetry, Console &amp; Addon Suite:</strong> 15-second live pill/table auto-sync, 3-second folder-tabbed log streaming, multi-realm SOAP runner, <code>GMQuickPad</code> live MariaDB sync, and 42 login-page Player QoL Addons + Windows Addon Manager.</li>
          <li><strong>Hands-Off Maintenance &amp; Safe Folding:</strong> Hardware/ISP capacity scaling, per-realm reset/broadcast tabs, automated backups, collision-safe character folding on realm removal, and one-click GitHub updates.</li>
        </ul>
      </div>
    </div>
    <div id="aboutPage2" style="display:none;min-height:285px;">
      <p class="sub" style="margin:0 0 10px;line-height:1.45;">Zero-manual-config deployment from first boot to multi-realm live play:</p>
      <div style="background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:10px 12px;font-size:.82rem;line-height:1.6;">
        <ol style="margin:0;padding-left:18px;color:#cbd5e1;">
          <li style="margin-bottom:6px;"><strong>Create the Realm Owner Account:</strong> On first boot, open port <code>8088</code> to register the permanent <strong>Owner</strong> account (<code>gmlevel 3</code>, full portal control, immune to ban/demotion/deletion).</li>
          <li style="margin-bottom:6px;"><strong>Scale Realms &amp; Hardware Hands-Free:</strong> Use <strong>Maintenance</strong> to set <code>1–5</code> realms, per-realm rulesets (<code>PvE</code>/<code>PvP</code>/<code>RP</code>/<code>RP-PvP</code>), and ISP/RAM scale—<code>sync_realms.py</code> &amp; <code>auto_maintain.sh</code> auto-assign free ports and fold characters collision-free if a realm is removed.</li>
          <li style="margin-bottom:6px;"><strong>Connect &amp; Equip Players:</strong> Players grab <code>3.3.5a</code> QoL addons from the login screen or <code>AzerothCore-AddonManager.exe</code>, while <code>GM 1+</code> staff get <code>GMQuickPad</code> with live multi-realm MariaDB sync.</li>
          <li><strong>Manage &amp; Update Atomically:</strong> Use <strong>Dashboard &amp; Moderation</strong> for bulk account controls and multi-realm SOAP commands, <strong>Maintenance</strong> for atomic backup restores, and the header pill for one-click GitHub updates.</li>
        </ol>
      </div>
      <div style="margin-top:8px;padding:7px 10px;background:#161b22;border:1px solid var(--border);border-radius:6px;font-size:.78rem;color:#94a3b8;"><strong style="color:#e2e8f0;">First-Boot &amp; Port Note:</strong> Initial SQL import and 80-level bot cache generation takes ~30–40 minutes once on a fresh database (subsequent boots take ~2 minutes). Realm 1 uses <code>8085</code> and Realms 2–5 auto-bind the lowest unused host ports (<code>8086+</code>) synced directly to <code>realmlist.port</code>.</div>
    </div>
    <div id="aboutPage3" style="display:none;min-height:285px;">
      <p class="sub" style="margin:0 0 8px;">Web Portal &amp; In-Game 5-Tier Role Permissions Matrix (All staff tiers GM 1+ bypass the <?= number_format($playerLimit) ?>-player queue cap):</p>
      <div style="overflow-x:auto;border:1px solid var(--border);border-radius:6px;margin-bottom:10px;">
        <table style="margin:0;font-size:.74rem;">
          <thead>
            <tr>
              <th>Capability / Action</th>
              <th>Player (0)</th>
              <th>Mod (1)</th>
              <th>GM (2)</th>
              <th>Admin (3)</th>
              <th>Owner</th>
            </tr>
          </thead>
          <tbody>
            <tr><td>Login-Page Player QoL Addons &amp; Desktop Addon Manager</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>In-Game Queue Bypass (<?= number_format($playerLimit) ?> Cap)</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Web Portal Login &amp; Live Telemetry</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Create Player Accounts &amp; Reset Passwords</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Ban / Unban / IP Lock Player Accounts</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>In-Game <code>GMQuickPad</code> Addon &amp; <code>.zip</code> Download</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Live Worldserver SOAP Console</td><td>No</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Moderate Lower Staff Tiers (Self or Lower)</td><td>No</td><td>Yes</td><td>Yes</td><td>Yes</td><td>Yes</td></tr>
            <tr><td>Promote / Demote Staff (Non-Owner)</td><td>No</td><td>No</td><td>No</td><td>No</td><td>Yes</td></tr>
            <tr><td>Immune to Ban / Demote / Deletion</td><td>No</td><td>No</td><td>No</td><td>No</td><td>Yes</td></tr>
            <tr><td>Create Admin (GM 3) Bypass Accounts</td><td>No</td><td>No</td><td>No</td><td>No</td><td>Yes</td></tr>
            <tr><td>Delete Accounts &amp; Owner Maintenance Tab</td><td>No</td><td>No</td><td>No</td><td>No</td><td>Yes</td></tr>
            <tr><td>In-App GitHub Self-Updater</td><td>No</td><td>No</td><td>No</td><td>No</td><td>Yes</td></tr>
          </tbody>
        </table>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:8px 12px;font-size:.8rem;color:#94a3b8;">
        <span>Author: <strong style="color:#fff;">MoreBloodWine</strong></span>
        <span>Co-Engineered with <strong style="color:#38bdf8;">Gemini</strong></span>
      </div>
    </div>
    <div class="ac-macts" style="justify-content:space-between;margin-top:12px;">
      <div style="display:flex;gap:6px;">
        <button type="button" id="aboutPrevBtn" class="btn btn-sm btn-dark" onclick="openAboutModal(window._abPg-1)">&larr; Prev</button>
        <button type="button" id="aboutNextBtn" class="btn btn-sm btn-dark" onclick="openAboutModal(window._abPg+1)">Next &rarr;</button>
      </div>
      <button type="button" class="btn btn-sm" onclick="document.getElementById('aboutModal').classList.remove('open')">Close</button>
    </div>
  </div>
</div>
<div id="newAccModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form id="createAccForm" method="post" class="ac-mbox" style="width:360px;">
    <input type="hidden" name="action" value="create">
    <h3 style="margin-top:0;">Create New Account</h3>
    <label for="newAccUser">Username (A-Z, 0-9)</label>
    <input type="text" id="newAccUser" name="username" placeholder="Username (A-Z, 0-9)" autocomplete="off" required>
    <label for="newAccPass">Password</label>
    <input type="password" id="newAccPass" name="password" placeholder="Password" autocomplete="new-password" required>
    <?php if ($isOwner): ?>
      <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;margin-top:12px;">
        <label for="newAccAdminSel" style="margin:0;font-size:.82rem;color:#cbd5e1;white-space:nowrap;">Allow Player Queue Bypass (GM 3):</label>
        <select id="newAccAdminSel" name="is_admin" style="width:auto;min-width:74px;padding:4px 6px;font-size:.82rem;border-radius:6px;border:1px solid var(--border);background:var(--bg);color:var(--fg);">
          <option value="" selected>No</option>
          <option value="1">Yes</option>
        </select>
      </div>
    <?php endif; ?>
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('newAccModal').classList.remove('open')">Cancel</button>
      <button type="submit" class="btn btn-sm">Create Account</button>
    </div>
  </form>
</div>
<script>
function openNewAccModal(){
  const m=document.getElementById('newAccModal');
  if(!m) return;
  const f=document.getElementById('createAccForm');
  if(f) f.reset();
  m.classList.add('open');
  const u=document.getElementById('newAccUser');
  if(u) setTimeout(()=>u.focus(),30);
}
</script>
<?php if ($isOwner): ?>
<div id="restoreModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox" style="width:380px;">
    <input type="hidden" name="action" value="restore_backup">
    <input type="hidden" name="backup_file" id="restoreFileInput">
    <h3>Restore Database Backup</h3>
    <p class="sub" style="margin:0 0 10px;">This will overwrite <strong>acore_auth</strong>, <strong>acore_characters</strong>, and <strong>acore_playerbots</strong> with:</p>
    <div style="background:#0d1117;border:1px solid var(--border);border-radius:6px;padding:8px 10px;font-family:monospace;font-size:.82rem;" id="restoreFileLabel"></div>
    <label for="restoreConfirmInput">Type <strong>RESTORE</strong> to confirm</label>
    <input type="text" id="restoreConfirmInput" placeholder="RESTORE" autocomplete="off" oninput="document.getElementById('restoreSubmitBtn').disabled=(this.value.trim()!=='RESTORE')">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('restoreModal').classList.remove('open')">Cancel</button>
      <button type="submit" id="restoreSubmitBtn" class="btn btn-sm btn-red" disabled>Confirm Restore</button>
    </div>
  </form>
</div>
<?php endif; ?>
<div id="bulkBanModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox">
    <input type="hidden" name="action" value="bulk_action">
    <input type="hidden" name="bulk_type" value="ban">
    <input type="hidden" name="uids" id="bulkBanUids">
    <h3 id="bulkBanTitle">Ban Selected Accounts</h3>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;">
      <div><label>Days</label><input type="number" name="days" min="0" value="7"></div>
      <div><label>Hours</label><input type="number" name="hours" min="0" max="23" value="0"></div>
      <div><label>Minutes</label><input type="number" name="minutes" min="0" max="59" value="0"></div>
    </div>
    <p class="sub" style="margin:6px 0 0;font-size:.73rem;">Set all three to 0 for a permanent ban.</p>
    <label>Reason</label>
    <input type="text" name="reason" placeholder="Banned by admin">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('bulkBanModal').classList.remove('open')">Cancel</button>
      <button type="submit" class="btn btn-sm btn-red">Confirm Bulk Ban</button>
    </div>
  </form>
</div>
<div id="bulkDeleteModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox" style="width:360px;">
    <input type="hidden" name="action" value="bulk_action">
    <input type="hidden" name="bulk_type" value="delete">
    <input type="hidden" name="uids" id="bulkDelUids">
    <h3 id="bulkDelTitle">Delete Selected Accounts</h3>
    <p class="sub" style="margin:0 0 8px;">This permanently deletes all selected accounts and their characters.</p>
    <label for="bulkDelConfirm">Type <strong>DELETE</strong> to confirm</label>
    <input type="text" id="bulkDelConfirm" placeholder="DELETE" autocomplete="off" oninput="document.getElementById('bulkDelSubmit').disabled=(this.value.trim()!=='DELETE')">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('bulkDeleteModal').classList.remove('open')">Cancel</button>
      <button type="submit" id="bulkDelSubmit" class="btn btn-sm btn-red" disabled>Confirm Bulk Delete</button>
    </div>
  </form>
</div>
<div id="roleModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox" style="width:340px;">
    <input type="hidden" name="action" value="set_role">
    <input type="hidden" name="uid" id="roleUid">
    <h3 id="roleTitle">Promote / Demote Account</h3>
    <label for="roleSelect">Select Role</label>
    <select name="gmlevel" id="roleSelect" style="width:100%;background:#101319;border:1px solid var(--border);color:#fff;padding:7px 10px;border-radius:5px;font-size:.84rem;">
      <option value="0">Player (No Staff Access)</option>
      <option value="1">Moderator (Basic In-Game &amp; Portal Mod)</option>
      <option value="2">Game Master (Full Player Support)</option>
      <option value="3">Admin (GM — Full Server Access)</option>
    </select>
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('roleModal').classList.remove('open')">Cancel</button>
      <button type="submit" class="btn btn-sm btn-amber">Save Role</button>
    </div>
  </form>
</div>
<div id="delRealmModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox" style="width:390px;">
    <input type="hidden" name="action" value="delete_realm">
    <input type="hidden" name="del_realm_id" id="delRealmIdInp">
    <h3 id="delRealmTitle" style="color:#f87171;">Delete Realm</h3>
    <p class="sub" style="margin:0 0 8px;">Removes this realm and stops its container. Choose where to fold its human characters:</p>
    <label for="delRealmFoldSel">Fold Characters Into</label>
    <select name="fold_target" id="delRealmFoldSel" style="width:100%;background:#101319;border:1px solid var(--border);color:#fff;padding:7px 10px;border-radius:5px;font-size:.84rem;">
      <?php for ($_ft=1;$_ft<=$_rCountUi;$_ft++): ?><option value="<?= $_ft ?>">Realm <?= $_ft ?> (<?= htmlspecialchars($_rMetaUi[$_ft]['name']) ?>)</option><?php endfor; ?>
      <option value="0">Do Not Fold (Leave DB Archived)</option>
    </select>
    <label for="delRealmConfirmInp">Type <strong>DELETE</strong> (all caps) to confirm</label>
    <input type="text" id="delRealmConfirmInp" placeholder="DELETE" autocomplete="off" oninput="document.getElementById('delRealmSubmitBtn').disabled=(this.value!=='DELETE')">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('delRealmModal').classList.remove('open')">Cancel</button>
      <button type="submit" id="delRealmSubmitBtn" class="btn btn-sm btn-red" disabled>Delete Realm</button>
    </div>
  </form>
</div>
<script>
function openDelRealmModal(rid,rname){
  document.getElementById("delRealmIdInp").value=String(rid);
  document.getElementById("delRealmTitle").textContent="Delete Realm "+rid+": "+rname;
  const sel=document.getElementById("delRealmFoldSel");
  if(sel){Array.from(sel.options).forEach(o=>{const v=parseInt(o.value,10);o.disabled=(v===rid);o.style.display=(v===rid)?"none":"";});sel.value="1";}
  const inp=document.getElementById("delRealmConfirmInp");
  inp.value="";
  document.getElementById("delRealmSubmitBtn").disabled=true;
  document.getElementById("delRealmModal").classList.add("open");
  setTimeout(()=>inp.focus(),30);
}
</script>
<div id="deleteModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox" style="width:360px;">
    <input type="hidden" name="action" value="delete">
    <input type="hidden" name="uid" id="deleteUid">
    <h3 id="deleteTitle">Delete Account</h3>
    <p class="sub" style="margin:0 0 8px;">This permanently deletes the account and all of its characters from the server.</p>
    <label for="deleteConfirmInput">Type <strong>DELETE</strong> to confirm</label>
    <input type="text" id="deleteConfirmInput" placeholder="DELETE" autocomplete="off" oninput="document.getElementById('deleteSubmitBtn').disabled=(this.value.trim()!=='DELETE')">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('deleteModal').classList.remove('open')">Cancel</button>
      <button type="submit" id="deleteSubmitBtn" class="btn btn-sm btn-red" disabled>Confirm Delete</button>
    </div>
  </form>
</div>
<div id="banModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox">
    <input type="hidden" name="action" value="ban">
    <input type="hidden" name="uid" id="banUid">
    <h3 id="banTitle">Ban Account</h3>
    <label for="banDays">Days (0 = Permanent)</label>
    <input type="number" name="days" id="banDays" value="0" min="0" step="0.5" required>
    <label for="banReason">Ban Reason</label>
    <input type="text" name="reason" id="banReason" placeholder="Ban reason">
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('banModal').classList.remove('open')">Cancel</button>
      <button type="submit" class="btn btn-sm btn-red">Confirm Ban</button>
    </div>
  </form>
</div>
<div id="passModal" class="ac-modal" onclick="if(event.target===this)this.classList.remove('open')">
  <form method="post" class="ac-mbox">
    <input type="hidden" name="action" value="reset_pass">
    <input type="hidden" name="uid" id="passUid">
    <h3 id="passTitle">Set Password</h3>
    <label for="passInput">New Password</label>
    <input type="password" name="new_pass" id="passInput" minlength="3" placeholder="New password" required>
    <div class="ac-macts">
      <button type="button" class="btn btn-sm btn-dark" onclick="document.getElementById('passModal').classList.remove('open')">Cancel</button>
      <button type="submit" class="btn btn-sm">Save Password</button>
    </div>
  </form>
</div>
<script>
function openBanModal(id,user){
  document.getElementById("banUid").value=id;
  document.getElementById("banTitle").textContent="Ban "+user;
  document.getElementById("banDays").value="0";
  document.getElementById("banReason").value="";
  document.getElementById("banModal").classList.add("open");
  document.getElementById("banReason").focus();
}
function openPassModal(id,user){
  document.getElementById("passUid").value=id;
  document.getElementById("passTitle").textContent="Set Password: "+user;
  document.getElementById("passInput").value="";
  document.getElementById("passModal").classList.add("open");
  document.getElementById("passInput").focus();
}
document.addEventListener("click", async function(e) {
  const a = e.target.closest("#accCard a.pg-btn, #charCard a.pg-btn, #bkpCard a.pg-btn");
  if (!a || a.classList.contains("disabled")) return;
  e.preventDefault();
  const card = a.closest(".card");
  const url = a.getAttribute("href");
  try {
    const r = await fetch(url, { cache: "no-store" });
    const html = await r.text();
    const doc = new DOMParser().parseFromString(html, "text/html");
    const next = doc.getElementById(card.id);
    if (next) card.innerHTML = next.innerHTML;
    if (card.id === "accCard" || card.id === "charCard") window._tblRefreshUrl = url;
  } catch (err) {}
});
async function setCardSort(cardId,param,pageParam,val){
  const u=new URL(window._tblRefreshUrl||location.href,location.origin);
  u.searchParams.set(param,val);
  u.searchParams.delete(pageParam);
  const nextUrl=u.pathname+u.search;
  window._tblRefreshUrl=nextUrl;
  history.replaceState(null,"",nextUrl);
  try{
    const r=await fetch(nextUrl,{cache:"no-store"});
    if(r.ok){
      const doc=new DOMParser().parseFromString(await r.text(),"text/html");
      const card=document.getElementById(cardId),next=doc.getElementById(cardId);
      if(card&&next) card.innerHTML=next.innerHTML;
    }
  }catch(e){}
}
function switchTab(t){
  document.querySelectorAll(".nav-tab").forEach(b=>b.classList.toggle("active",b.dataset.tab===t));
  document.querySelectorAll(".tab-pane").forEach(p=>p.classList.toggle("active",p.id==="pane-"+t));
}
window._clPg=1;
function renderClPage(pg){
  const items=document.querySelectorAll("#cl-list .cl-entry"),per=5;
  const tot=Math.max(1,Math.ceil(items.length/per));
  window._clPg=Math.max(1,Math.min(pg,tot));
  const st=(window._clPg-1)*per,en=st+per,last=Math.min(en,items.length)-1;
  items.forEach((el,i)=>{
    const show=(i>=st&&i<en);
    el.style.display=show?"block":"none";
    if(show){
      el.style.borderBottom=(i===last)?"none":"1px solid var(--border)";
      el.style.marginBottom=(i===last)?"0":"12px";
      el.style.paddingBottom=(i===last)?"0":"10px";
    }
  });
  const pager=document.getElementById("cl-pager");
  if(tot>1){
    pager.style.display="flex";
    document.getElementById("cl-info").textContent="Page "+window._clPg.toLocaleString()+" of "+tot.toLocaleString();
    const b1=document.getElementById("cl-prev"),b2=document.getElementById("cl-next");
    b1.disabled=(window._clPg<=1);b1.style.opacity=(window._clPg<=1)?"0.4":"1";
    b2.disabled=(window._clPg>=tot);b2.style.opacity=(window._clPg>=tot)?"0.4":"1";
  }else{
    pager.style.display="none";
  }
}
function openClModal(){
  renderClPage(1);
  document.getElementById("clModal").classList.add("open");
}
window._abPg=1;
function openAboutModal(pg){
  if(pg<1||pg>3)return;
  window._abPg=pg;
  for(let i=1;i<=3;i++) document.getElementById("aboutPage"+i).style.display=(i===pg)?"block":"none";
  const b1=document.getElementById("aboutPrevBtn"),b2=document.getElementById("aboutNextBtn");
  b1.disabled=(pg<=1);b1.style.opacity=(pg<=1)?"0.4":"1";b1.style.cursor=(pg<=1)?"default":"pointer";
  b2.disabled=(pg>=3);b2.style.opacity=(pg>=3)?"0.4":"1";b2.style.cursor=(pg>=3)?"default":"pointer";
  document.getElementById("aboutPageBadge").textContent="Page "+pg+" / 3";
  const titles=["About AzerothCore Portal","Quick-Start & Setup Blueprint","Role Permissions Matrix"];
  document.getElementById("aboutModalTitle").textContent=titles[pg-1];
  document.getElementById("aboutModal").classList.add("open");
}
function openRestoreModal(f){
  document.getElementById("restoreFileInput").value=f;
  document.getElementById("restoreFileLabel").textContent=f;
  const inp=document.getElementById("restoreConfirmInput");
  inp.value="";
  document.getElementById("restoreSubmitBtn").disabled=true;
  document.getElementById("restoreModal").classList.add("open");
  inp.focus();
}
function openDeleteModal(id,user){
  document.getElementById("deleteUid").value=id;
  document.getElementById("deleteTitle").textContent="Delete Account: "+user;
  const inp=document.getElementById("deleteConfirmInput");
  inp.value="";
  document.getElementById("deleteSubmitBtn").disabled=true;
  document.getElementById("deleteModal").classList.add("open");
  inp.focus();
}
function getSelUids(){
  return Array.from(document.querySelectorAll(".acc-row-chk:checked")).map(c=>c.value);
}
function syncBulkBar(){
  const all=Array.from(document.querySelectorAll(".acc-row-chk"));
  const sel=all.filter(c=>c.checked);
  const bar=document.getElementById("bulkBar");
  const hdr=document.getElementById("accChkAll");
  const cf=document.getElementById("createAccForm");
  if(bar){
    document.getElementById("bulkCount").textContent=sel.length.toLocaleString();
    bar.classList.toggle("open",sel.length>0);
  }
  if(cf) cf.style.display=sel.length>0?"none":"flex";
  if(hdr){
    hdr.checked=all.length>0&&sel.length===all.length;
    hdr.indeterminate=sel.length>0&&sel.length<all.length;
  }
}
function toggleAllAcc(el){
  document.querySelectorAll(".acc-row-chk").forEach(c=>c.checked=el.checked);
  syncBulkBar();
}
function submitBulkSimple(f){
  const ids=getSelUids();
  if(!ids.length)return false;
  f.querySelector('input[name="uids"]').value=ids.join(",");
  return true;
}
function openBulkBanModal(){
  const ids=getSelUids();
  if(!ids.length)return;
  document.getElementById("bulkBanUids").value=ids.join(",");
  document.getElementById("bulkBanTitle").textContent="Ban "+ids.length.toLocaleString()+" Selected Account"+(ids.length===1?"":"s");
  document.getElementById("bulkBanModal").classList.add("open");
}
function openBulkDeleteModal(){
  const ids=getSelUids();
  if(!ids.length)return;
  document.getElementById("bulkDelUids").value=ids.join(",");
  document.getElementById("bulkDelTitle").textContent="Delete "+ids.length.toLocaleString()+" Selected Account"+(ids.length===1?"":"s");
  const inp=document.getElementById("bulkDelConfirm");
  inp.value="";
  document.getElementById("bulkDelSubmit").disabled=true;
  document.getElementById("bulkDeleteModal").classList.add("open");
  inp.focus();
}
function openRoleModal(id,user,curLvl){
  document.getElementById("roleUid").value=id;
  document.getElementById("roleTitle").textContent="Role: "+user;
  document.getElementById("roleSelect").value=String(Math.min(3,Math.max(0,curLvl)));
  document.getElementById("roleModal").classList.add("open");
}
function fillSoap(cmd){
  const el=document.getElementById("soapCmdInput");
  if(!el)return;
  el.value=cmd;
  el.focus();
  el.setSelectionRange(cmd.length,cmd.length);
}
</script>
</body>
</html>
