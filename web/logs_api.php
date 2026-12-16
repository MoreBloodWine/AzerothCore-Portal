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
    'Errors.log' => '[No errors logged yet — Errors.log is created automatically on first error]',
    'Playerbots.log' => '[No playerbot log entries yet — waiting for mod-playerbots output]',
    'Auth.log' => '[No auth log entries yet — waiting for login/authserver events]',
    'Server.log' => '[Waiting for Server.log output — worldserver may still be initializing]',
];
$emptyMsg = $emptyNotes[$target] ?? "[No entries in $target yet]";
if (!file_exists($logFile) || !is_readable($logFile)) {
    echo json_encode(['ok' => true, 'items' => [['id' => '0', 'ts' => '', 'text' => $emptyMsg]]]);
    exit;
}
clearstatcache(true, $logFile);
$size = filesize($logFile);
$inode = @fileinode($logFile) ?: 0;
if ($size <= 0) {
    echo json_encode(['ok' => true, 'items' => [['id' => '0', 'ts' => '', 'text' => $emptyMsg]]]);
    exit;
}
if (!is_dir(__DIR__ . '/state')) @mkdir(__DIR__ . '/state', 0775, true);
$stateFile = __DIR__ . '/state/.log_offset_' . preg_replace('/[^A-Za-z0-9_]/', '_', $target) . '.json';
$state = file_exists($stateFile) ? (@json_decode(@file_get_contents($stateFile), true) ?: []) : [];
$items = is_array($state['items'] ?? null) ? $state['items'] : [];
$lastOffset = intval($state['offset'] ?? 0);
$lastInode = intval($state['inode'] ?? 0);
$seq = intval($state['seq'] ?? 0);

if ($inode !== $lastInode || $size < $lastOffset) {
    $items = [];
    $lastOffset = 0;
}

if ($size > $lastOffset) {
    $fp = fopen($logFile, 'rb');
    if ($lastOffset === 0 && $size > 32768) {
        $lastOffset = $size - 32768;
        fseek($fp, $lastOffset, SEEK_SET);
        fgets($fp);
        $lastOffset = ftell($fp);
    } else {
        fseek($fp, $lastOffset, SEEK_SET);
    }
    $chunk = fread($fp, $size - $lastOffset);
    $newOffset = ftell($fp);
    fclose($fp);

    $fallbackTs = date('g:i:s A');
    $lines = explode("\n", str_replace("\r", "", (string)$chunk));
    if (end($lines) === '') array_pop($lines);
    foreach ($lines as $line) {
        if ($line === '') continue;
        $seq++;
        $ts = $fallbackTs;
        $cleanLine = $line;
        if (preg_match('/^(\d{4}-\d{2}-\d{2}[ _]\d{2}:\d{2}:\d{2})\s+(.*)$/', $line, $m)) {
            $parsed = strtotime(str_replace('_', ' ', $m[1]));
            if ($parsed !== false) $ts = date('g:i:s A', $parsed);
            $cleanLine = $m[2];
        }
        $items[] = ['id' => (string)$seq, 'ts' => $ts, 'text' => $cleanLine];
    }
    $items = array_slice($items, -120);
    @file_put_contents($stateFile, json_encode([
        'inode' => $inode,
        'offset' => $newOffset,
        'seq' => $seq,
        'items' => $items
    ]), LOCK_EX);
}

echo json_encode(['ok' => true, 'items' => $items]);
