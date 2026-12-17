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
.err{background:rgba(239,68,68,.15);border:1px solid #ef4444;color:#fca5a5;padding:8px 10px;border-radius:5px;font-size:.82rem;margin-bottom:12px}</style></head>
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
<h2>AzerothCore Portal</h2>
<div class="sub">Sign in with your Staff WoW account (Mod / GM / Admin)</div>
<?php if($loginErr) echo "<div class='err'>".htmlspecialchars($loginErr)."</div>"; ?>
<form method="post"><input type="hidden" name="portal_login" value="1">
<input type="text" name="p_user" placeholder="Staff Username" required autofocus>
<input type="password" name="p_pass" placeholder="Password" required>
<button type="submit" class="btn-login">Sign In</button></form>
<?php endif; ?>
</div></body></html>
<?php exit; } ?>
