<?php
$sysTz = trim(@file_get_contents('/etc/timezone') ?: (getenv('TZ') ?: 'UTC')); if (@date_default_timezone_set($sysTz) === false) date_default_timezone_set('UTC');
session_start();
header('Content-Type: application/json; charset=UTF-8');
if (empty($_SESSION['ac_admin'])) {
    http_response_code(403);
    echo json_encode(['ok' => false, 'items' => []]);
    exit;
}
$allowed = ['Server.log', 'Playerbots.log', 'Errors.log', 'Auth.log'];
$req = $_GET['file'] ?? 'Server.log';
$target = in_array($req, $allowed, true) ? $req : 'Server.log';
$logFile = '/ac_logs/' . $target;
$emptyNotes = [
    'Errors.log' => '[No errors logged yet — monitoring Server.log, Auth.log & Errors.log]',
    'Playerbots.log' => '[No playerbot log entries yet — waiting for mod-playerbots output]',
    'Auth.log' => '[No auth log entries yet — waiting for login/authserver events]',
    'Server.log' => '[Waiting for Server.log output — worldserver may still be initializing]',
];
$emptyMsg = $emptyNotes[$target] ?? "[No entries in $target yet]";

if ($target === 'Errors.log' && (!file_exists($logFile) || filesize($logFile) <= 0)) {
    $errItems = [];
    $seq = 0;
    foreach (['/ac_logs/Server.log', '/ac_logs/Auth.log'] as $src) {
        if (!is_file($src) || !is_readable($src)) continue;
        $sz = @filesize($src); $fpE = @fopen($src, 'rb'); if ($fpE && $sz > 524288) { fseek($fpE, $sz - 524288, SEEK_SET); fgets($fpE); } $raw = $fpE ? fread($fpE, 524288) : ''; if ($fpE) fclose($fpE);
        if (!is_string($raw) || $raw === '') continue;
        foreach (explode("\n", str_replace("\r", "", $raw)) as $line) {
            if ($line === '') continue;
            if (!preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
            $seq++;
            $ts = '';
            $clean = $line;
            if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
                $p = strtotime(str_replace('_', ' ', $m[1]));
                if ($p !== false) $ts = date('g:i:s A', $p);
                $clean = $m[2];
            }
            $errItems[] = ['id' => 'err_' . $seq, 'ts' => $ts, 'text' => $clean];
        }
    }
    if (count($errItems) > 0) {
        echo json_encode(['ok' => true, 'items' => array_slice($errItems, -2500)], JSON_INVALID_UTF8_SUBSTITUTE);
        exit;
    }
    echo json_encode(['ok' => true, 'items' => [['id' => '0', 'ts' => '', 'text' => $emptyMsg]]], JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

if (!file_exists($logFile) || !is_readable($logFile)) {
    echo json_encode(['ok' => true, 'items' => [['id' => '0', 'ts' => '', 'text' => $emptyMsg]]], JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}
clearstatcache(true, $logFile);
$size = filesize($logFile);
if ($size <= 0) {
    echo json_encode(['ok' => true, 'items' => [['id' => '0', 'ts' => '', 'text' => $emptyMsg]]], JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

$fp = fopen($logFile, 'rb');
if ($size > 524288) {
    fseek($fp, $size - 524288, SEEK_SET);
    fgets($fp);
}
$chunk = fread($fp, 524288);
fclose($fp);

$items = [];
$seq = 0;
foreach (explode("\n", str_replace("\r", "", (string)$chunk)) as $line) {
    if ($line === '') continue;
    if ($target === 'Server.log' && preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
    if ($target === 'Playerbots.log' && stripos($line, 'is registered in sRandomPlayerbotMgr playerBots and has no bot AI!') !== false) continue;
    $seq++;
    $ts = '';
    $cleanLine = $line;
    if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
        $parsed = strtotime(str_replace('_', ' ', $m[1]));
        if ($parsed !== false) $ts = date('g:i:s A', $parsed);
        $cleanLine = $m[2];
    }
    $items[] = ['id' => $target . '_' . $seq, 'ts' => $ts, 'text' => $cleanLine];
}
if (!count($items)) {
    $items[] = ['id' => '0', 'ts' => '', 'text' => $emptyMsg];
}
echo json_encode(['ok' => true, 'items' => array_slice($items, -2500)], JSON_INVALID_UTF8_SUBSTITUTE);