<?php
header('Content-Type: application/json; charset=utf-8');
$base = __DIR__ . '/player_addons';
if (!is_dir($base)) { http_response_code(404); echo json_encode(['error' => 'No addons dir']); exit; }

if (isset($_GET['download'])) {
    $name = basename((string)$_GET['download']);
    $dir = $base . '/' . $name;
    if ($name === '' || $name === 'GMQuickPad' || !is_dir($dir)) { http_response_code(404); exit; }
    $tmp = sys_get_temp_dir() . '/addon_' . uniqid() . '.zip';
    $phar = new PharData($tmp);
    $phar->buildFromDirectory($base, '#^' . preg_quote($base . '/' . $name, '#') . '(/|$)#');
    unset($phar);
    header('Content-Type: application/zip');
    header('Content-Disposition: attachment; filename="' . $name . '.zip"');
    header('Content-Length: ' . filesize($tmp));
    readfile($tmp);
    @unlink($tmp);
    exit;
}

$out = [];
foreach (scandir($base) as $entry) {
    if ($entry === '.' || $entry === '..' || $entry === 'GMQuickPad' || !is_dir($base . '/' . $entry)) continue;
    $notes = '';
    $toc = $base . '/' . $entry . '/' . $entry . '.toc';
    if (is_file($toc) && preg_match('/^##\s*Notes:\s*(.+)$/mi', file_get_contents($toc), $m)) $notes = trim($m[1]);
    $out[] = ['name' => $entry, 'notes' => $notes];
}
echo json_encode(['addons' => $out], JSON_UNESCAPED_SLASHES);
