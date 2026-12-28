<?php
session_start();
if (isset($_GET['logout'])) {
    session_destroy();
    header('Location: /');
    exit;
}
function verifySrp6($user, $pass, $salt, $verifier) {
    $h1 = sha1(strtoupper($user) . ':' . strtoupper($pass), true);
    $h2 = sha1($salt . $h1, true);
    $g = gmp_init(7);
    $N = gmp_init('894B645E89E1535BBDAD5B8B290650530801B18EBFBF5E8FAB3C82872A3E9BB7', 16);
    $x = gmp_import(strrev($h2));
    $calc = str_pad(strrev(gmp_export(gmp_powm($g, $x, $N))), 32, "\0", STR_PAD_RIGHT);
    return hash_equals($verifier, $calc);
}
function gateMakeVerifier($user, $pass) {
    $salt = random_bytes(32);
    $h1 = sha1(strtoupper($user) . ':' . strtoupper($pass), true);
    $h2 = sha1($salt . $h1, true);
    $g = gmp_init(7);
    $N = gmp_init('894B645E89E1535BBDAD5B8B290650530801B18EBFBF5E8FAB3C82872A3E9BB7', 16);
    $x = gmp_import(strrev($h2));
    $verifier = str_pad(strrev(gmp_export(gmp_powm($g, $x, $N))), 32, "\0", STR_PAD_RIGHT);
    return [$salt, $verifier];
}
function scanPlayerAddons(string $wowVer = '3.3.5a', int $gameBuild = 12340): array {
    $base = __DIR__ . '/player_addons';
    if (!is_dir($base)) return [];
    $out = [];
    foreach (scandir($base) ?: [] as $dir) {
        if ($dir === '.' || $dir === '..' || !preg_match('/^[A-Za-z0-9_-]+$/', $dir)) continue;
        $full = $base . '/' . $dir;
        if (!is_dir($full)) continue;
        $isBundle = false;
        $toc = $full . '/' . $dir . '.toc';
        if (!is_file($toc)) {
            $subToc = $full . '/' . $dir . '/' . $dir . '.toc';
            if (!is_file($subToc)) {
                $cands = glob($full . '/*/*.toc') ?: [];
                usort($cands, fn($a,$b) => (preg_match('/(_|-)(Core|Advanced)\.toc$/i',$b)?1:0) <=> (preg_match('/(_|-)(Core|Advanced)\.toc$/i',$a)?1:0) ?: strlen(basename($a)) <=> strlen(basename($b)));
                $subToc = $cands[0] ?? '';
                if ($subToc === '' || !is_file($subToc)) continue;
            }
            $toc = $subToc;
            $isBundle = true;
        }
        $raw = (string)@file_get_contents($toc);
        $title = $dir; $notes = "WoW {$wowVer} ({$gameBuild}) Quality-of-Life Addon."; $ver = '1.0.0'; $author = 'Realm Staff'; $feats = [];
        if (preg_match('/^##\s*Title:\s*(.+)$/mi', $raw, $m)) $title = trim(preg_replace('/\|c[0-9A-Fa-f]{8}|\|r/', '', $m[1]));
        if (preg_match('/^##\s*Notes:\s*(.+)$/mi', $raw, $m)) $notes = str_replace(['3.3.5a (12340)', '3.3.5a'], ["{$wowVer} ({$gameBuild})", $wowVer], trim($m[1]));
        if (preg_match('/^##\s*Version:\s*(.+)$/mi', $raw, $m)) $ver = trim($m[1]);
        if (preg_match('/^##\s*Author:\s*(.+)$/mi', $raw, $m)) $author = trim($m[1]);
        if (preg_match('/^##\s*Features:\s*(.+)$/mi', $raw, $m)) $feats = array_values(array_filter(array_map(fn($x) => str_replace(['3.3.5a (12340)', '3.3.5a'], ["{$wowVer} ({$gameBuild})", $wowVer], trim($x)), explode('|', $m[1]))));
        $pkgFiles = [];
        $rit = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($full, FilesystemIterator::SKIP_DOTS)); foreach ($rit as $rf) { if ($rf->isFile()) { $rel = ltrim(str_replace($full, '', $rf->getPathname()), '/'); $pkgFiles[] = $isBundle ? $rel : ($dir . '/' . $rel); } }
        $out[$dir] = ['id' => $dir, 'title' => $title, 'notes' => $notes, 'version' => $ver, 'author' => $author, 'features' => $feats, 'files' => $pkgFiles, 'dir' => $full, 'bundle' => $isBundle];
    }
    ksort($out); return $out;
}
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['download_player_addon'])) {
    @ini_set('memory_limit', '512M');
    $addons = scanPlayerAddons(); $reqIds = []; if (!empty($_POST['addon_ids'])) { $dec = is_array($_POST['addon_ids']) ? $_POST['addon_ids'] : json_decode((string)$_POST['addon_ids'], true); if (is_array($dec)) foreach ($dec as $x) { $x = trim((string)$x); if (isset($addons[$x])) $reqIds[] = $x; } } else { $s1 = trim((string)($_POST['addon_id'] ?? '')); if (isset($addons[$s1])) $reqIds[] = $s1; } $reqIds = array_values(array_unique($reqIds));
    if (!empty($reqIds)) {
        $files = []; foreach ($reqIds as $slug) {
        $zit = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($addons[$slug]['dir'], FilesystemIterator::SKIP_DOTS));
        $hasLoginTag = false;
        $tQ = preg_quote($addons[$slug]['title'], '/');
        foreach ($zit as $zf) {
            if ($zf->isFile() && strtolower($zf->getExtension()) === 'lua' && strpos($zf->getPathname(), '/Libs/') === false) {
                $luaTxt = (string)file_get_contents($zf->getPathname());
                if (preg_match('/PLAYER_ENTERING_WORLD.*\[' . $tQ . '\]|\[' . $tQ . '\].*PLAYER_ENTERING_WORLD/s', $luaTxt)) {
                    $hasLoginTag = true; break;
                }
            }
        }
        $zit->rewind();
        $injectedTag = false;
        foreach ($zit as $zf) {
            if (!$zf->isFile()) continue;
            $relFn = ltrim(str_replace($addons[$slug]['dir'], '', $zf->getPathname()), '/');
            $rawF = (string)file_get_contents($zf->getPathname());
            if (strtolower($zf->getExtension()) === 'toc') { $rawF = preg_replace('/^##\s*Interface:\s*\d+/mi', '## Interface: 30300', $rawF); }
            $mainLua = !empty($addons[$slug]['bundle']) ? ($slug . '/' . $slug . '.lua') : ($slug . '.lua'); $hasMainLua = is_file($addons[$slug]['dir'] . '/' . $mainLua); if (!$hasLoginTag && !$injectedTag && strtolower($zf->getExtension()) === 'lua' && (!$hasMainLua || strcasecmp($relFn, $mainLua) === 0)) {
                $tEsc = addslashes($addons[$slug]['title']);
                $vEsc = addslashes($addons[$slug]['version']);
                $nEsc = addslashes($addons[$slug]['notes']);
                $rawF .= "\nlocal _lg=CreateFrame(\"Frame\");_lg:RegisterEvent(\"PLAYER_ENTERING_WORLD\");_lg:SetScript(\"OnEvent\",function() DEFAULT_CHAT_FRAME:AddMessage(\"|cff38bdf8[{$tEsc}]|r Loaded v{$vEsc} — {$nEsc}\") end)\n";
                $injectedTag = true;
            }
            $zipKey = !empty($addons[$slug]['bundle']) ? $relFn : ($slug . '/' . $relFn);
            $files[$zipKey] = $rawF;
        }
        }
        if (!empty($files)) {
            $zip = ''; $cd = ''; $off = 0; $cnt = 0;
            foreach ($files as $name => $data) {
                $crc = crc32($data); $len = strlen($data); $nlen = strlen($name);
                $lfh = "\x50\x4b\x03\x04\x0a\x00\x00\x00\x00\x00\x00\x00\x21\x00" . pack('VVVvv', $crc, $len, $len, $nlen, 0) . $name . $data;
                $cd .= "\x50\x4b\x01\x02\x14\x00\x0a\x00\x00\x00\x00\x00\x00\x00\x21\x00" . pack('VVVvvvvvVV', $crc, $len, $len, $nlen, 0, 0, 0, 0, 32, $off) . $name;
                $zip .= $lfh; $off += strlen($lfh); $cnt++;
            }
            $eocd = "\x50\x4b\x05\x06\x00\x00\x00\x00" . pack('vvVVv', $cnt, $cnt, strlen($cd), $off, 0);
            while (ob_get_level()) ob_end_clean();
            header('Content-Type: application/zip');
            header('Content-Disposition: attachment; filename="' . (count($reqIds) === 1 ? ($reqIds[0] . '.zip') : 'AzerothCore-QoL-Addons.zip') . '"');
            header('Content-Length: ' . (strlen($zip) + strlen($cd) + strlen($eocd)));
            echo $zip . $cd . $eocd; exit;
        }
    }
}
if (!empty($_SESSION['ac_admin'])) {
    $chkSt = $authDb->prepare("SELECT COALESCE(aa.gmlevel,0) gm, EXISTS(SELECT 1 FROM account_banned ab WHERE ab.id=a.id AND ab.active=1 AND (ab.unbandate<=ab.bandate OR ab.unbandate>UNIX_TIMESTAMP())) banned FROM account a LEFT JOIN account_access aa ON a.id=aa.id WHERE a.username=?");
    $chkU = strtoupper($_SESSION['ac_admin']);
    $chkSt->bind_param('s', $chkU);
    $chkSt->execute();
    $chkR = $chkSt->get_result()->fetch_assoc();
    if (!$chkR || intval($chkR['gm']) < 1 || intval($chkR['banned']) === 1) {
        unset($_SESSION['ac_admin']);
    }
}
if (empty($_SESSION['ac_admin'])) {
    $realmRow = $authDb->query("SELECT name, gamebuild FROM realmlist WHERE id = 1")->fetch_assoc();
    $gameBuild = intval($realmRow['gamebuild'] ?? 12340);
    $buildMap = [12340 => '3.3.5a', 15595 => '4.3.4', 18414 => '5.4.8'];
    $wowVer = $buildMap[$gameBuild] ?? ("Build " . number_format($gameBuild));
    $ownerCntRes = $authDb->query("SELECT COUNT(*) c FROM account a JOIN account_access aa ON a.id=aa.id WHERE aa.gmlevel>=3 AND a.username NOT LIKE 'RNDBOT%' AND a.username NOT LIKE 'ADDCLASS%'");
    $hasOwner = ($ownerCntRes && intval($ownerCntRes->fetch_assoc()['c'] ?? 0) > 0);
    $loginErr = '';
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['portal_setup']) && !$hasOwner) {
        $u = strtoupper(trim($_POST['p_user'] ?? ''));
        $p = trim($_POST['p_pass'] ?? '');
        $p2 = trim($_POST['p_pass2'] ?? '');
        if (strlen($u) < 3 || !ctype_alnum($u)) {
            $loginErr = 'Username must be 3+ alphanumeric characters.';
        } elseif (strlen($p) < 3) {
            $loginErr = 'Password must be at least 3 characters.';
        } elseif ($p !== $p2) {
            $loginErr = 'Passwords do not match.';
        } else {
            [$salt, $verifier] = gateMakeVerifier($u, $p);
            $stmt = $authDb->prepare("INSERT INTO account (username, salt, verifier) VALUES (?, ?, ?)");
            $stmt->bind_param('sss', $u, $salt, $verifier);
            if ($stmt->execute()) {
                $newOwnerId = $stmt->insert_id;
                $authDb->query("REPLACE INTO account_access (id, gmlevel, RealmID) VALUES ($newOwnerId, 3, -1)");
                $_SESSION['ac_admin'] = $u;
                header('Location: /');
                exit;
            } else {
                $loginErr = 'Could not create owner account (username may already exist).';
            }
        }
    } elseif ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['portal_login']) && $hasOwner) {
        $u = strtoupper(trim($_POST['p_user'] ?? ''));
        $p = trim($_POST['p_pass'] ?? '');
        $stmt = $authDb->prepare("SELECT a.id, a.username, a.salt, a.verifier, COALESCE(aa.gmlevel,0) gm FROM account a LEFT JOIN account_access aa ON a.id=aa.id WHERE a.username=?");
        $stmt->bind_param('s', $u);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        if ($row && intval($row['gm']) >= 1 && verifySrp6($row['username'], $p, $row['salt'], $row['verifier'])) {
            $_SESSION['ac_admin'] = $row['username'];
            header('Location: /');
            exit;
        }
        $loginErr = 'Invalid credentials or insufficient staff privileges.';
    }
?>
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title><?= $hasOwner ? 'AzerothCore Portal Login' : 'AzerothCore Portal — First-Time Owner Setup' ?></title>
<style>body{background:#0f1115;color:#e2e8f0;font-family:system-ui,sans-serif;display:flex;justify-content:center;align-items:center;height:100vh;margin:0}
.box{background:#181b22;border:1px solid #2a2f3d;padding:28px;border-radius:8px;width:340px}
h2{margin:0 0 6px;font-size:1.2rem} .sub{color:#94a3b8;font-size:.82rem;margin-bottom:18px}
input{width:100%;padding:9px 11px;margin:6px 0 14px;background:#101319;border:1px solid #2a2f3d;color:#fff;border-radius:5px;box-sizing:border-box}
button{width:100%;padding:9px;background:#238636;border:none;color:#fff;border-radius:5px;font-weight:600;cursor:pointer}
.btn-login{background:#334155}
.err{background:rgba(239,68,68,.15);border:1px solid #ef4444;color:#fca5a5;padding:8px 10px;border-radius:5px;font-size:.82rem;margin-bottom:12px}
.qol-wrap{margin-top:18px;padding-top:14px;border-top:1px solid #2a2f3d;position:relative}
.qol-lbl{font-size:.76rem;color:#94a3b8;margin-bottom:6px;display:flex;justify-content:space-between;align-items:center}
.qol-btn{width:100%;padding:8px 10px;background:#101319;border:1px solid #2a2f3d;color:#e2e8f0;border-radius:5px;font-size:.82rem;cursor:pointer;display:flex;justify-content:space-between;align-items:center;font-weight:400}
.qol-menu{display:none;position:absolute;left:0;right:0;top:100%;margin-top:4px;background:#101319;border:1px solid #334155;border-radius:6px;max-height:297px;overflow-y:auto;z-index:50;box-shadow:0 12px 28px rgba(0,0,0,.6)}
.qol-menu.open{display:block}
.qol-item{padding:7px 10px;font-size:.81rem;color:#e2e8f0;cursor:pointer;border-bottom:1px solid #1e2430;display:flex;justify-content:space-between;align-items:center}
.qol-item:last-child{border-bottom:none}
.qol-item:hover{background:#1e293b;color:#38bdf8}
.m-bg{display:none;position:fixed;inset:0;background:rgba(0,0,0,.7);z-index:99;align-items:center;justify-content:center}
.m-bg.open{display:flex}
.m-box{background:#181b22;border:1px solid #2a2f3d;border-radius:8px;padding:22px;width:410px;max-width:92vw;position:relative}
.m-x{position:absolute;top:12px;right:14px;background:none;border:none;color:#94a3b8;font-size:1.3rem;width:auto;padding:0;cursor:pointer}
.m-acts{display:flex;justify-content:flex-end;gap:8px;margin-top:16px}
.btn-sec{background:#2a2f3d;width:auto;padding:8px 14px}
.btn-dl{background:#238636;width:auto;padding:8px 14px}</style></head>
<body><div class="box">
<?php if (!$hasOwner): ?>
<h2>First-Time Owner Setup</h2>
<div class="sub">No Admin (GM 3) account exists yet. Create your Owner account to initialize the portal and in-game GM access.</div>
<?php if($loginErr) echo "<div class='err'>".htmlspecialchars($loginErr)."</div>"; ?>
<form method="post"><input type="hidden" name="portal_setup" value="1">
<input type="text" name="p_user" placeholder="Owner Username (3+ alphanumeric)" required autofocus>
<input type="password" name="p_pass" placeholder="Password (3+ chars)" required>
<input type="password" name="p_pass2" placeholder="Confirm Password" required>
<button type="submit">Create Owner Account</button></form>
<?php else: ?>
<?php
$portalVer = defined('APP_VERSION') ? APP_VERSION : '';
if ($portalVer === '' && preg_match("/define\(\s*'APP_VERSION'\s*,\s*'([^']+)'\s*\)/", (string)@file_get_contents(__DIR__ . '/index.php'), $vm)) {
    $portalVer = $vm[1];
}
?>
<h2 style="display:flex;align-items:center;gap:8px;">AzerothCore Portal<?php if ($portalVer !== ''): ?><span style="font-size:.7rem;font-weight:600;padding:2px 7px;border-radius:999px;background:#1e293b;border:1px solid #334155;color:#94a3b8;"><?= htmlspecialchars($portalVer) ?></span><?php endif; ?></h2>
<div class="sub">Sign in with your Staff WoW account (Mod / GM / Admin)</div>
<?php if($loginErr) echo "<div class='err'>".htmlspecialchars($loginErr)."</div>"; ?>
<form method="post"><input type="hidden" name="portal_login" value="1">
<input type="text" name="p_user" placeholder="Staff Username" required autofocus>
<input type="password" name="p_pass" placeholder="Password" required>
<button type="submit" class="btn-login">Sign In</button></form>
<?php endif; ?>
<?php $pAddons = scanPlayerAddons($wowVer, $gameBuild); if (!empty($pAddons)): ?>
<div class="qol-wrap" id="qolWrap">
  <div class="qol-lbl" style="margin-bottom:8px;"><span>WoW <?= htmlspecialchars($wowVer) ?> Game Client</span><a href="https://chromiecraft.com/en/downloads/" target="_blank" rel="noopener noreferrer" style="color:#38bdf8;text-decoration:none;font-weight:600;" onmouseover="this.style.textDecoration='underline'" onmouseout="this.style.textDecoration='none'">-&gt; ChromieCraft DL &lt;-</a></div>
<?php if (is_file(__DIR__ . "/dist/AzerothCore-AddonManager.exe")): ?>
  <div class="qol-lbl" style="margin-bottom:8px;"><span>Windows Addon Manager</span><a href="dist/AzerothCore-AddonManager.exe" download="AzerothCore-AddonManager.exe" style="color:#38bdf8;text-decoration:none;font-weight:600;" onmouseover="this.style.textDecoration='underline'" onmouseout="this.style.textDecoration='none'">-&gt; Desktop Client &lt;-</a></div>
<?php endif; ?>
  <div class="qol-lbl"><span>Player QoL Addons (WoW <?= htmlspecialchars($wowVer) ?>)</span><span style="color:#38bdf8;"><?= number_format(count($pAddons)) ?> available</span></div>
  <button type="button" class="qol-btn" onclick="openQolCatalog()">
    <span>Browse &amp; Download QoL Addons...</span><span style="color:#38bdf8;font-weight:700;">&#9776;</span>
  </button>
</div>
<div id="qolCatalogModal" class="m-bg" onclick="if(event.target===this)closeQolCatalog()">
  <div class="m-box" style="width:540px;max-width:94vw;">
    <button type="button" class="m-x" onclick="closeQolCatalog()" title="Close">&times;</button>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:8px;padding-right:24px;">
      <h3 style="margin:0;color:#38bdf8;font-size:1.06rem;">Browse &amp; Download QoL Addons</h3>
      <span id="qolSelBadge" style="background:rgba(56,189,248,.15);color:#38bdf8;font-size:.73rem;font-weight:700;padding:2px 8px;border-radius:999px;">0 selected</span>
    </div>
    <div style="display:flex;gap:6px;margin-bottom:10px;">
      <input type="text" id="qolSearch" placeholder="Search addons by name or feature..." oninput="qolPage=1;renderQolCatalog()" style="margin:0;flex:1;padding:7px 10px;font-size:.8rem;">
      <button type="button" class="btn-sec" style="padding:6px 10px;font-size:.76rem;white-space:nowrap;" onclick="toggleAllQol(true)">Select All</button>
      <button type="button" class="btn-sec" style="padding:6px 10px;font-size:.76rem;white-space:nowrap;" onclick="toggleAllQol(false)">Clear</button>
    </div>
    <div id="qolCatList" style="display:flex;flex-direction:column;gap:6px;min-height:245px;"></div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:10px;padding-top:8px;border-top:1px solid #262b38;font-size:.76rem;color:#94a3b8;">
      <span id="qolPageInfo">Page 1 of 1</span>
      <div style="display:flex;gap:6px;">
        <button type="button" id="qolPrevBtn" class="btn-sec" style="padding:4px 10px;font-size:.75rem;" onclick="if(qolPage>1){qolPage--;renderQolCatalog();}">Prev</button>
        <button type="button" id="qolNextBtn" class="btn-sec" style="padding:4px 10px;font-size:.75rem;" onclick="qolPage++;renderQolCatalog()">Next</button>
      </div>
    </div>
    <div id="qolBatchStatus" style="display:none;margin-top:8px;font-size:.77rem;color:#38bdf8;"></div>
    <div class="m-acts" style="margin-top:12px;">
      <button type="button" class="btn-sec" onclick="closeQolCatalog()">Close</button>
      <button type="button" id="qolBatchInstBtn" class="btn-dl" style="display:none;white-space:nowrap;" onclick="installQolBatch()">Direct Install Selected</button>
      <form method="post" action="/" id="qolBatchForm" style="margin:0;" onsubmit="return submitQolBatch()">
        <input type="hidden" name="download_player_addon" value="1">
        <input type="hidden" name="addon_ids" id="qolBatchIds" value="[]">
        <button type="submit" id="qolBatchDlBtn" class="btn-dl" disabled>Download Selected (.zip)</button>
      </form>
    </div>
  </div>
</div>
<div id="qolModal" class="m-bg" onclick="if(event.target===this)closeQolModal()">
  <div class="m-box" style="width:460px;">
    <button type="button" class="m-x" onclick="closeQolModal()" title="Close">&times;</button>
    <div style="display:flex;align-items:center;gap:8px;margin-bottom:4px;">
      <h3 id="qolTitle" style="margin:0;color:#38bdf8;font-size:1.08rem;"></h3>
      <span id="qolVer" style="background:rgba(56,189,248,.15);color:#38bdf8;font-size:.72rem;font-weight:700;padding:2px 7px;border-radius:4px;"></span>
    </div>
    <div id="qolMeta" style="font-size:.75rem;color:#94a3b8;margin-bottom:10px;"></div>
    <p id="qolNotes" style="margin:0 0 10px;font-size:.83rem;color:#e2e8f0;line-height:1.45;"></p>
    <ul id="qolFeats" style="margin:0 0 12px;padding-left:18px;font-size:.8rem;color:#cbd5e1;line-height:1.5;"></ul>
    <div style="background:#101319;border:1px solid #2a2f3d;border-radius:6px;padding:9px 11px;font-size:.77rem;color:#94a3b8;line-height:1.5;">
      <div><strong style="color:#e2e8f0;">1. Extract:</strong> Unzip and move <code id="qolFolder" style="color:#38bdf8;"></code> into <code>World of Warcraft/Interface/AddOns/</code>.</div>
      <div><strong style="color:#e2e8f0;">2. Enable:</strong> Restart WoW (or <code>/reload</code>) and confirm <span id="qolTocName" style="color:#e2e8f0;"></span> is checked in <em>AddOns</em> on character select.</div>
      <div style="margin-top:6px;color:#64748b;max-height:96px;overflow-y:auto;padding-right:4px;word-break:break-word;"><strong>Package Contents:</strong> <span id="qolFiles"></span></div>
    </div>
    <div id="qolInstStatus" style="display:none;margin-top:8px;font-size:.77rem;color:#38bdf8;"></div>
    <div class="m-acts">
      <button type="button" class="btn-sec" onclick="closeQolModal()">Cancel</button>
      <button type="button" id="qolInstBtn" class="btn-dl" style="display:none;white-space:nowrap;" onclick="installQolDirect()">Direct Install</button>
      <form method="post" action="/" style="margin:0;" onsubmit="closeQolModal()">
        <input type="hidden" name="download_player_addon" value="1">
        <input type="hidden" name="addon_id" id="qolInput" value="">
        <button type="submit" id="qolDlBtn" class="btn-dl">Download .zip</button>
      </form>
    </div>
  </div>
</div>
<script>
const QOL_DATA = <?= json_encode(array_values($pAddons), JSON_HEX_TAG | JSON_HEX_AMP | JSON_INVALID_UTF8_SUBSTITUTE) ?>;
const qolSelected=new Set();let qolPage=1;const QOL_PER_PAGE=5;
function openQolCatalog(){document.getElementById('qolBatchStatus').style.display='none';document.getElementById('qolBatchInstBtn').style.display=window.showDirectoryPicker?'inline-block':'none';renderQolCatalog();document.getElementById('qolCatalogModal').classList.add('open');}
function closeQolCatalog(){document.getElementById('qolCatalogModal').classList.remove('open');}
function toggleQolCheck(id,c){if(c)qolSelected.add(id);else qolSelected.delete(id);updateQolBatchBar();}
function toggleAllQol(st){const q=(document.getElementById('qolSearch').value||'').trim().toLowerCase();QOL_DATA.forEach(a=>{if(!q||a.title.toLowerCase().includes(q)||a.notes.toLowerCase().includes(q)||a.id.toLowerCase().includes(q)){if(st)qolSelected.add(a.id);else qolSelected.delete(a.id);}});renderQolCatalog();}
function updateQolBatchBar(){const n=qolSelected.size;document.getElementById('qolSelBadge').textContent=n+' selected';const d=document.getElementById('qolBatchDlBtn'),i=document.getElementById('qolBatchInstBtn');d.disabled=n===0;i.disabled=n===0;[d,i].forEach(b=>{b.style.opacity=n===0?'0.45':'1';b.style.cursor=n===0?'not-allowed':'pointer';});d.textContent=n===0?'Download QoL Addons (.zip)':(n===1?'Download 1 QoL Addon (.zip)':`Download ${n} QoL Addons (.zip)`);i.textContent=n===0?'Install QoL Addons':(n===1?'Install 1 QoL Addon':`Install ${n} QoL Addons`);}
function renderQolCatalog(){const q=(document.getElementById('qolSearch').value||'').trim().toLowerCase();const f=QOL_DATA.filter(a=>!q||a.title.toLowerCase().includes(q)||a.notes.toLowerCase().includes(q)||a.id.toLowerCase().includes(q));const tp=Math.max(1,Math.ceil(f.length/QOL_PER_PAGE));if(qolPage>tp)qolPage=tp;const st=(qolPage-1)*QOL_PER_PAGE,sl=f.slice(st,st+QOL_PER_PAGE),box=document.getElementById('qolCatList');box.innerHTML='';if(!sl.length){box.innerHTML='<div style="text-align:center;color:#64748b;padding:36px 12px;font-size:.82rem;">No matching addons found.</div>';}else{sl.forEach(a=>{const r=document.createElement('div');r.style.cssText='display:flex;align-items:center;gap:10px;background:#101319;border:1px solid #262b38;border-radius:6px;padding:8px 10px;';const chk=document.createElement('input');chk.type='checkbox';chk.checked=qolSelected.has(a.id);chk.style.cssText='width:16px;height:16px;margin:0;cursor:pointer;accent-color:#38bdf8;flex-shrink:0;';chk.onchange=()=>toggleQolCheck(a.id,chk.checked);const inf=document.createElement('div');inf.style.cssText='flex:1;min-width:0;cursor:pointer;';inf.onclick=()=>{chk.checked=!chk.checked;toggleQolCheck(a.id,chk.checked);};const top=document.createElement('div');top.style.cssText='display:flex;align-items:center;gap:6px;';const nm=document.createElement('strong');nm.style.cssText='color:#e2e8f0;font-size:.84rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;';nm.textContent=a.title;const vr=document.createElement('span');vr.style.cssText='font-size:.7rem;color:#38bdf8;background:rgba(56,189,248,.12);padding:1px 6px;border-radius:4px;flex-shrink:0;';vr.textContent='v'+a.version;top.appendChild(nm);top.appendChild(vr);const dsc=document.createElement('div');dsc.style.cssText='font-size:.75rem;color:#94a3b8;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;margin-top:2px;';dsc.textContent=a.notes;inf.appendChild(top);inf.appendChild(dsc);const btn=document.createElement('button');btn.type='button';btn.className='btn-sec';btn.style.cssText='padding:4px 9px;font-size:.74rem;flex-shrink:0;';btn.textContent='Info';btn.onclick=()=>openQolModal(a.id);r.appendChild(chk);r.appendChild(inf);r.appendChild(btn);box.appendChild(r);});}document.getElementById('qolPageInfo').textContent=`Page ${qolPage} of ${tp} (${f.length} addon${f.length===1?'':'s'})`;document.getElementById('qolPrevBtn').disabled=qolPage<=1;document.getElementById('qolNextBtn').disabled=qolPage>=tp;updateQolBatchBar();}
function submitQolBatch(){if(!qolSelected.size)return false;document.getElementById('qolBatchIds').value=JSON.stringify(Array.from(qolSelected));return true;}
async function installQolBatch(){const ids=Array.from(qolSelected);if(!ids.length)return;const st=document.getElementById('qolBatchStatus');if(!window.showDirectoryPicker){st.style.display='block';st.style.color='#fbbf24';st.textContent='Direct folder install requires Chrome or Edge.';return;}try{const rootDir=await window.showDirectoryPicker({mode:'readwrite'});st.style.display='block';st.style.color='#38bdf8';st.textContent='Downloading & unpacking '+ids.length+' addon(s)...';const fd=new FormData();fd.append('download_player_addon','1');fd.append('addon_ids',JSON.stringify(ids));const resp=await fetch('/',{method:'POST',body:fd});const buf=new Uint8Array(await resp.arrayBuffer()),dv=new DataView(buf.buffer);let eocd=-1;for(let i=buf.length-22;i>=0;i--){if(dv.getUint32(i,true)===0x06054b50){eocd=i;break;}}if(eocd<0)throw new Error('Invalid zip stream');const total=dv.getUint16(eocd+10,true);let ptr=dv.getUint32(eocd+16,true);const dec=new TextDecoder();for(let n=0;n<total;n++){if(dv.getUint32(ptr,true)!==0x02014b50)break;const cs=dv.getUint32(ptr+20,true),nl=dv.getUint16(ptr+28,true),el=dv.getUint16(ptr+30,true),cl=dv.getUint16(ptr+32,true),lo=dv.getUint32(ptr+42,true),rp=dec.decode(buf.subarray(ptr+46,ptr+46+nl));ptr+=46+nl+el+cl;if(rp.endsWith('/'))continue;const lnl=dv.getUint16(lo+26,true),lel=dv.getUint16(lo+28,true),ds=lo+30+lnl+lel,fb=buf.subarray(ds,ds+cs),pts=rp.split('/');let cur=rootDir;for(let k=0;k<pts.length-1;k++)cur=await cur.getDirectoryHandle(pts[k],{create:true});const fh=await cur.getFileHandle(pts[pts.length-1],{create:true}),wr=await fh.createWritable();await wr.write(fb);await wr.close();}st.style.color='#4ade80';st.textContent='Installed '+ids.length+' addon(s) into '+rootDir.name+'!';}catch(err){if(err&&err.name==='AbortError')return;st.style.display='block';st.style.color='#f87171';st.textContent='Install failed: '+(err.message||err);}}

async function installQolDirect() {
  const id = document.getElementById('qolInput').value;
  const st = document.getElementById('qolInstStatus');
  if (!window.showDirectoryPicker) {
    st.style.display = 'block';
    st.style.color = '#fbbf24';
    st.textContent = 'Direct folder install requires Chrome or Edge — use Download .zip instead.';
    return;
  }
  try {
    const rootDir = await window.showDirectoryPicker({ mode: 'readwrite' });
    st.style.display = 'block';
    st.style.color = '#38bdf8';
    st.textContent = 'Downloading & unpacking ' + id + '...';
    const fd = new FormData();
    fd.append('download_player_addon', '1');
    fd.append('addon_id', id);
    const resp = await fetch('/', { method: 'POST', body: fd });
    const buf = new Uint8Array(await resp.arrayBuffer());
    const dv = new DataView(buf.buffer);
    let eocd = -1;
    for (let i = buf.length - 22; i >= 0; i--) {
      if (dv.getUint32(i, true) === 0x06054b50) { eocd = i; break; }
    }
    if (eocd < 0) throw new Error('Invalid zip stream');
    const total = dv.getUint16(eocd + 10, true);
    let ptr = dv.getUint32(eocd + 16, true);
    const dec = new TextDecoder();
    for (let n = 0; n < total; n++) {
      if (dv.getUint32(ptr, true) !== 0x02014b50) break;
      const compSize = dv.getUint32(ptr + 20, true);
      const nameLen = dv.getUint16(ptr + 28, true);
      const extraLen = dv.getUint16(ptr + 30, true);
      const commLen = dv.getUint16(ptr + 32, true);
      const lfhOff = dv.getUint32(ptr + 42, true);
      const relPath = dec.decode(buf.subarray(ptr + 46, ptr + 46 + nameLen));
      ptr += 46 + nameLen + extraLen + commLen;
      if (relPath.endsWith('/')) continue;
      const lNameLen = dv.getUint16(lfhOff + 26, true);
      const lExtraLen = dv.getUint16(lfhOff + 28, true);
      const dataStart = lfhOff + 30 + lNameLen + lExtraLen;
      const fileBytes = buf.subarray(dataStart, dataStart + compSize);
      const parts = relPath.split('/');
      let cur = rootDir;
      for (let p = 0; p < parts.length - 1; p++) {
        cur = await cur.getDirectoryHandle(parts[p], { create: true });
      }
      const fh = await cur.getFileHandle(parts[parts.length - 1], { create: true });
      const wr = await fh.createWritable();
      await wr.write(fileBytes);
      await wr.close();
    }
    st.style.color = '#4ade80';
    st.textContent = 'Installed ' + id + '/ directly into ' + rootDir.name + '! Restart WoW (or /reload) and enable in AddOns.';
  } catch (err) {
    if (err && err.name === 'AbortError') return;
    st.style.display = 'block';
    st.style.color = '#f87171';
    st.textContent = 'Install failed: ' + (err.message || err);
  }
}

function openQolModal(id) {
  const a = QOL_DATA.find(x => x.id === id);
  if (!a) return;
  document.getElementById('qolTitle').textContent = a.title;
  document.getElementById('qolVer').textContent = 'v' + a.version;
  document.getElementById('qolMeta').textContent = 'Client: WoW <?= htmlspecialchars($wowVer) ?> (<?= $gameBuild ?>) • Author: ' + a.author;
  document.getElementById('qolNotes').textContent = a.notes;

  const ul = document.getElementById('qolFeats');
  ul.innerHTML = '';
  (a.features || []).forEach(f => { const li = document.createElement('li'); li.textContent = f; ul.appendChild(li); });
  ul.style.display = (a.features && a.features.length) ? 'block' : 'none';
  document.getElementById('qolFolder').textContent = a.id + '/';
  document.getElementById('qolTocName').textContent = a.title;
  document.getElementById('qolFiles').textContent = (a.files || []).join(', ');
  document.getElementById('qolInput').value = a.id;
  document.getElementById('qolDlBtn').textContent = 'Download ' + a.id + '.zip';
  document.getElementById('qolInstBtn').style.display = window.showDirectoryPicker ? 'inline-block' : 'none';
  document.getElementById('qolInstStatus').style.display = 'none';
  document.getElementById('qolModal').classList.add('open');
}
function closeQolModal() { document.getElementById('qolModal').classList.remove('open'); }
</script>
<?php endif; ?>
</div></body></html>
<?php exit; } ?>
