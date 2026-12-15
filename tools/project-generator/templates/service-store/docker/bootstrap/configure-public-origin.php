<?php

declare(strict_types=1);

$appDirectory = $argv[1] ?? '/var/www/html';
$configPath = rtrim($appDirectory, DIRECTORY_SEPARATOR).'/config/app.php';

if (! is_file($configPath)) {
    fwrite(STDERR, "Missing application config: {$configPath}\n");
    exit(2);
}

$appUrl = rtrim((string) getenv('APP_URL'), '/');
$assetUrl = rtrim((string) (getenv('ASSET_URL') ?: $appUrl), '/');

foreach (['APP_URL' => $appUrl, 'ASSET_URL' => $assetUrl] as $name => $url) {
    if ($url === '' || filter_var($url, FILTER_VALIDATE_URL) === false) {
        fwrite(STDERR, "Invalid {$name}: {$url}\n");
        exit(3);
    }
}

$contents = file_get_contents($configPath);

if ($contents === false) {
    fwrite(STDERR, "Unable to read application config: {$configPath}\n");
    exit(4);
}

if (! str_contains($contents, "'asset_url' =>")) {
    $needle = "    'url' => env('APP_URL', 'http://localhost'),";

    if (! str_contains($contents, $needle)) {
        fwrite(STDERR, "Unable to locate APP_URL configuration in {$configPath}\n");
        exit(5);
    }

    $replacement = $needle
        ."\n\n"
        ."    'asset_url' => env('ASSET_URL', env('APP_URL', 'http://localhost')),";

    $contents = str_replace($needle, $replacement, $contents, $count);

    if ($count !== 1) {
        fwrite(STDERR, "Unexpected APP_URL replacement count: {$count}\n");
        exit(6);
    }

    $temporaryPath = $configPath.'.jpef.tmp';

    if (file_put_contents($temporaryPath, $contents, LOCK_EX) === false) {
        fwrite(STDERR, "Unable to write temporary application config.\n");
        exit(7);
    }

    if (! rename($temporaryPath, $configPath)) {
        @unlink($temporaryPath);
        fwrite(STDERR, "Unable to replace application config atomically.\n");
        exit(8);
    }
}

echo "Public origin configured: {$appUrl}\n";
echo "Asset origin configured: {$assetUrl}\n";
