<?php
$sysTz = trim(@file_get_contents('/etc/timezone') ?: (getenv('TZ') ?: 'UTC'));
if (@date_default_timezone_set($sysTz) === false) date_default_timezone_set('UTC');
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
$cutoff = time() - 86400;
$maxBytes = 8388608;
$maxItems = 10000;

$emptyNotes = [
    'Errors.log' => '[No errors logged in the last 24 hours]',
    'Playerbots.log' => '[No playerbot log entries in the last 24 hours]',
    'Auth.log' => '[No auth log entries in the last 24 hours]',
    'Server.log' => '[No server log entries in the last 24 hours]',
];
$emptyMsg = $emptyNotes[$target] ?? "[No entries in $target in the last 24 hours]";

function read_tail_lines(string $file, int $maxBytes): array {
    if (!is_file($file) || !is_readable($file)) return [];
    clearstatcache(true, $file);
    $sz = @filesize($file);
    if (!$sz || $sz <= 0) return [];
    $fp = @fopen($file, 'rb');
    if (!$fp) return [];
    if ($sz > $maxBytes) {
        fseek($fp, $sz - $maxBytes, SEEK_SET);
        fgets($fp);
    }
    $raw = fread($fp, $maxBytes);
    fclose($fp);
    if (!is_string($raw) || $raw === '') return [];
    return explode("\n", str_replace("\r", "", $raw));
}

if ($target === 'Errors.log') {
    $errItems = [];
    $seen = [];
    $seq = 0;
    foreach (['/ac_logs/Errors.log', '/ac_logs/Server.log', '/ac_logs/Auth.log'] as $src) {
        $isErrFile = (basename($src) === 'Errors.log');
        foreach (read_tail_lines($src, $maxBytes) as $line) {
            if ($line === '') continue;
            if (!$isErrFile && !preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
            $ts = '';
            $clean = $line;
            if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
                $p = strtotime(str_replace('_', ' ', $m[1]));
                if ($p !== false) {
                    if ($p < $cutoff) continue;
                    $ts = date('g:i:s A', $p);
                }
                $clean = $m[2];
            }
            $sig = $ts . '|' . $clean;
            if (isset($seen[$sig])) continue;
            $seen[$sig] = true;
            $seq++;
            $errItems[] = ['id' => 'err_' . $seq, 'ts' => $ts, 'text' => $clean];
        }
    }
    if (!count($errItems)) {
        $errItems[] = ['id' => '0', 'ts' => '', 'text' => $emptyMsg];
    }
    echo json_encode(['ok' => true, 'items' => array_slice($errItems, -$maxItems)], JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

$items = [];
$seq = 0;
foreach (read_tail_lines($logFile, $maxBytes) as $line) {
    if ($line === '') continue;
    if ($target === 'Server.log' && preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
    if ($target === 'Playerbots.log' && stripos($line, 'is registered in sRandomPlayerbotMgr playerBots and has no bot AI!') !== false) continue;
    $ts = '';
    $cleanLine = $line;
    if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
        $parsed = strtotime(str_replace('_', ' ', $m[1]));
        if ($parsed !== false) {
            if ($parsed < $cutoff) continue;
            $ts = date('g:i:s A', $parsed);
        }
        $cleanLine = $m[2];
    }
    $seq++;
    $items[] = ['id' => $target . '_' . $seq, 'ts' => $ts, 'text' => $cleanLine];
}
if (!count($items)) {
    $items[] = ['id' => '0', 'ts' => '', 'text' => $emptyMsg];
}
echo json_encode(['ok' => true, 'items' => array_slice($items, -$maxItems)], JSON_INVALID_UTF8_SUBSTITUTE);
