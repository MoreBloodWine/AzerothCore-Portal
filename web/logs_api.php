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
$realmNum = max(1, intval($_GET['realm'] ?? 1));
if ($realmNum === 1) {
    $logDir = is_dir('/ac_env_dist/logs') ? '/ac_env_dist/logs' : '/ac_logs';
} elseif ($realmNum === 2) {
    $logDir = is_dir('/ac_env_dist/logs_pvp') ? '/ac_env_dist/logs_pvp' : (is_dir('/ac_env_dist/logs_2') ? '/ac_env_dist/logs_2' : '/ac_logs_2');
} else {
    $logDir = is_dir('/ac_env_dist/logs_' . $realmNum) ? ('/ac_env_dist/logs_' . $realmNum) : ('/ac_logs_' . $realmNum);
}
$logFile = ($target === 'Auth.log') ? '/ac_logs/Auth.log' : ($logDir . '/' . $target);
$cutoff = time() - 86400;
$maxItems = 10000;

$emptyNotes = [
    'Errors.log' => '[No errors logged in the last 24 hours]',
    'Playerbots.log' => '[No playerbot log entries in the last 24 hours]',
    'Auth.log' => '[No auth log entries in the last 24 hours]',
    'Server.log' => '[No server log entries in the last 24 hours]',
];
$emptyMsg = $emptyNotes[$target] ?? "[No entries in $target in the last 24 hours]";

function cap_24h_span(array $arr, int $max): array {
    $n = count($arr);
    if ($n <= $max) return $arr;
    $out = [];
    $step = ($n - 1) / ($max - 1);
    for ($i = 0; $i < $max; $i++) $out[] = $arr[(int)round($i * $step)];
    return $out;
}
function seek_24h_offset($fp, int $size, int $cutoff): int {
    if ($size <= 4194304) return 0;
    $lo = 0; $hi = $size;
    while ($hi - $lo > 65536) {
        $mid = intdiv($lo + $hi, 2);
        fseek($fp, $mid, SEEK_SET);
        if ($mid > 0) fgets($fp);
        $line = fgets($fp);
        if ($line === false) { $hi = $mid; continue; }
        if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})/', $line, $m)) {
            $t = strtotime(str_replace('_', ' ', $m[1]));
            if ($t !== false && $t < $cutoff) $lo = $mid;
            else $hi = $mid;
        } else {
            $lo = $mid;
        }
    }
    return $lo;
}

function read_24h_lines(string $file, int $cutoff): array {
    if (!is_file($file) || !is_readable($file)) return [];
    clearstatcache(true, $file);
    $sz = @filesize($file);
    if (!$sz || $sz <= 0) return [];
    $fp = @fopen($file, 'rb');
    if (!$fp) return [];
    $start = seek_24h_offset($fp, $sz, $cutoff);
    fseek($fp, $start, SEEK_SET);
    if ($start > 0) fgets($fp);
    $span = $sz - $start;
    $step = $span > 16777216 ? intdiv($span, 12000) : 0;
    $lines = [];
    while (!feof($fp)) {
        $line = fgets($fp);
        if ($line === false) break;
        $line = rtrim($line, "\r\n");
        if ($line !== '') $lines[] = $line;
        if ($step > 0) {
            $pos = ftell($fp);
            if ($pos + $step >= $sz) break;
            fseek($fp, $pos + $step, SEEK_SET);
            fgets($fp);
        }
    }
    fclose($fp);
    return $lines;
}

if ($target === 'Errors.log') {
    $errItems = [];
    $seen = [];
    $seq = 0;
    foreach ([$logDir . '/Errors.log', $logDir . '/Server.log', '/ac_logs/Auth.log'] as $src) {
        $isErrFile = (basename($src) === 'Errors.log');
        foreach (read_24h_lines($src, $cutoff) as $line) {
            if (!$isErrFile && !preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
            $ts = '';
            $clean = $line;
            if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
                $p = strtotime(str_replace('_', ' ', $m[1]));
                if ($p !== false) {
                    if ($p < $cutoff) continue;
                    $ts = date('M j g:i:s A', $p);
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
    echo json_encode(['ok' => true, 'items' => cap_24h_span($errItems, $maxItems)], JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

$items = [];
$seq = 0;
foreach (read_24h_lines($logFile, $cutoff) as $line) {
    if ($target === 'Server.log' && preg_match('/\b(error|fatal|failed|failure|invalid|not allowed|hacking|duplicate key|denied|exception|corrupt|crash|not recommended)\b/i', $line)) continue;
    if ($target === 'Playerbots.log' && stripos($line, 'is registered in sRandomPlayerbotMgr playerBots and has no bot AI!') !== false) continue;
    $ts = '';
    $cleanLine = $line;
    if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
        $parsed = strtotime(str_replace('_', ' ', $m[1]));
        if ($parsed !== false) {
            if ($parsed < $cutoff) continue;
            $ts = date('M j g:i:s A', $parsed);
        }
        $cleanLine = $m[2];
    }
    $seq++;
    $items[] = ['id' => $target . '_' . $seq, 'ts' => $ts, 'text' => $cleanLine];
}
if (!count($items)) {
    $items[] = ['id' => '0', 'ts' => '', 'text' => $emptyMsg];
}
echo json_encode(['ok' => true, 'items' => cap_24h_span($items, $maxItems)], JSON_INVALID_UTF8_SUBSTITUTE);
