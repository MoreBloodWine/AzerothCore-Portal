<?php
header('Content-Type: application/json; charset=utf-8');
$base = __DIR__ . '/player_addons';
if (!is_dir($base)) { http_response_code(404); echo json_encode(['error' => 'No addons dir']); exit; }

function apiScanAddons(string $base): array {
    $list = [];
    foreach (scandir($base) as $entry) {
        if ($entry === '.' || $entry === '..' || $entry === 'GMQuickPad' || !is_dir($base . '/' . $entry)) continue;
        $dir = $base . '/' . $entry;
        $toc = $dir . '/' . $entry . '.toc';
        $bundle = false;
        if (!is_file($toc)) {
            $subToc = $dir . '/' . $entry . '/' . $entry . '.toc';
            if (is_file($subToc)) { $toc = $subToc; $bundle = true; }
            else {
                $found = glob($dir . '/*/*.toc');
                if (!empty($found)) { $toc = $found[0]; $bundle = true; }
            }
        }
        $title = $entry; $notes = ''; $ver = '1.0.0';
        if (is_file($toc)) {
            $txt = (string)file_get_contents($toc);
            if (preg_match('/^##\s*Title:\s*(.+)$/mi', $txt, $m)) $title = trim(preg_replace('/\|c[0-9a-fA-F]{8}|\|r/', '', $m[1]));
            if (preg_match('/^##\s*Notes:\s*(.+)$/mi', $txt, $m)) $notes = trim($m[1]);
            if (preg_match('/^##\s*Version:\s*(.+)$/mi', $txt, $m)) $ver = trim($m[1]);
        }
        $maxMtime = 0;
        $mit = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS));
        foreach ($mit as $mf) { if ($mf->isFile()) { $mt = (int)$mf->getMTime(); if ($mt > $maxMtime) $maxMtime = $mt; } }
        $mods = [];
        if ($bundle) {
            foreach (scandir($dir) as $sub) {
                if ($sub === '.' || $sub === '..' || strcasecmp($sub, $entry) === 0 || !is_dir($dir . '/' . $sub)) continue;
                $mods[] = $sub;
            }
            sort($mods, SORT_NATURAL | SORT_FLAG_CASE);
        }
        $list[$entry] = ['name' => $entry, 'title' => $title, 'notes' => $notes, 'version' => $ver, 'dir' => $dir, 'bundle' => $bundle, 'updated_at' => $maxMtime, 'modules' => $mods];
    }
    return $list;
}

$addons = apiScanAddons($base);

if (isset($_GET['download'])) {
    $slug = basename((string)$_GET['download']);
    if ($slug === '' || !isset($addons[$slug])) { http_response_code(404); exit; }
    $info = $addons[$slug];
    $zit = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($info['dir'], FilesystemIterator::SKIP_DOTS));
    $hasLoginTag = false;
    $tQ = preg_quote($info['title'], '/');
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
    $files = [];
    foreach ($zit as $zf) {
        if (!$zf->isFile()) continue;
        $relFn = ltrim(str_replace($info['dir'], '', $zf->getPathname()), '/');
        $rawF = (string)file_get_contents($zf->getPathname());
        if (strtolower($zf->getExtension()) === 'toc') {
            $rawF = preg_replace('/^##\s*Interface:\s*\d+/mi', '## Interface: 30300', $rawF);
        }
        $mainLua = $info['bundle'] ? ($slug . '/' . $slug . '.lua') : ($slug . '.lua');
        $hasMainLua = is_file($info['dir'] . '/' . $mainLua);
        if (!$hasLoginTag && !$injectedTag && strtolower($zf->getExtension()) === 'lua' && (!$hasMainLua || strcasecmp($relFn, $mainLua) === 0)) {
            $tEsc = addslashes($info['title']);
            $vEsc = addslashes($info['version']);
            $nEsc = addslashes($info['notes']);
            $rawF .= "\nlocal _lg=CreateFrame(\"Frame\");_lg:RegisterEvent(\"PLAYER_ENTERING_WORLD\");_lg:SetScript(\"OnEvent\",function() DEFAULT_CHAT_FRAME:AddMessage(\"|cff38bdf8[{$tEsc}]|r Loaded v{$vEsc} — {$nEsc}\") end)\n";
            $injectedTag = true;
        }
        $zipKey = $info['bundle'] ? $relFn : ($slug . '/' . $relFn);
        $files[$zipKey] = $rawF;
    }
    $zip = ''; $cd = ''; $off = 0; $cnt = 0;
    foreach ($files as $name => $data) {
        $crc = crc32($data); $len = strlen($data); $nlen = strlen($name);
        $lfh = "\x50\x4b\x03\x04\x14\x00\x00\x00\x00\x00\x00\x00\x00\x00" . pack('VVVvv', $crc, $len, $len, $nlen, 0) . $name . $data;
        $cdh = "\x50\x4b\x01\x02\x14\x00\x14\x00\x00\x00\x00\x00\x00\x00\x00\x00" . pack('VVVvvvvvVV', $crc, $len, $len, $nlen, 0, 0, 0, 0, 0, $off) . $name;
        $zip .= $lfh; $cd .= $cdh; $off += strlen($lfh); $cnt++;
    }
    $outZip = $zip . $cd . "\x50\x4b\x05\x06\x00\x00\x00\x00" . pack('vvVVv', $cnt, $cnt, strlen($cd), strlen($zip), 0);
    header('Content-Type: application/zip');
    header('Content-Disposition: attachment; filename="' . $slug . '.zip"');
    header('Content-Length: ' . strlen($outZip));
    echo $outZip;
    exit;
}

$out = [];
foreach ($addons as $a) {
    $out[] = ['name' => $a['name'], 'notes' => $a['notes'], 'updated_at' => $a['updated_at'], 'modules' => $a['modules']];
}
echo json_encode(['addons' => $out], JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE);
