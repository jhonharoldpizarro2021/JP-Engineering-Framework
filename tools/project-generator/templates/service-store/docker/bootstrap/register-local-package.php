<?php

declare(strict_types=1);

const APP_DIR = '/var/www/html';
const PACKAGE_NAMESPACE = 'JPEF\\ServiceStore\\';
const PACKAGE_PATH = 'packages/JPEF/ServiceStore/src/';
const PROVIDER_FQCN = 'JPEF\\ServiceStore\\Providers\\ServiceStoreServiceProvider';
const PROVIDER_SHORT_NAME = 'ServiceStoreServiceProvider';

/**
 * @return never
 */
function fail(string $message): void
{
    fwrite(STDERR, "[JP Service Store] ERROR: {$message}\n");
    exit(1);
}

function writeFileAtomically(string $path, string $contents): void
{
    $temporaryPath = $path.'.jpef.tmp';

    if (file_put_contents($temporaryPath, $contents, LOCK_EX) === false) {
        fail("No fue posible escribir {$temporaryPath}.");
    }

    if (! rename($temporaryPath, $path)) {
        @unlink($temporaryPath);
        fail("No fue posible reemplazar {$path}.");
    }
}

function registerAutoload(): void
{
    $composerPath = APP_DIR.'/composer.json';

    if (! is_file($composerPath)) {
        fail('composer.json no existe.');
    }

    $raw = file_get_contents($composerPath);

    if ($raw === false) {
        fail('No fue posible leer composer.json.');
    }

    try {
        /** @var array<string, mixed> $composer */
        $composer = json_decode(
            $raw,
            true,
            512,
            JSON_THROW_ON_ERROR,
        );
    } catch (JsonException $exception) {
        fail('composer.json no es JSON válido: '.$exception->getMessage());
    }

    $composer['autoload'] ??= [];
    $composer['autoload']['psr-4'] ??= [];
    $composer['autoload']['psr-4'][PACKAGE_NAMESPACE] = PACKAGE_PATH;

    $encoded = json_encode(
        $composer,
        JSON_PRETTY_PRINT
            | JSON_UNESCAPED_SLASHES
            | JSON_UNESCAPED_UNICODE
            | JSON_THROW_ON_ERROR,
    );

    writeFileAtomically($composerPath, $encoded.PHP_EOL);
}

function registerProvider(): void
{
    $providersPath = APP_DIR.'/bootstrap/providers.php';

    if (! is_file($providersPath)) {
        fail('bootstrap/providers.php no existe.');
    }

    $contents = file_get_contents($providersPath);

    if ($contents === false) {
        fail('No fue posible leer bootstrap/providers.php.');
    }

    $useLine = 'use '.PROVIDER_FQCN.';';

    if (! str_contains($contents, $useLine)) {
        $updated = preg_replace(
            '/(use App\\\\Providers\\\\AppServiceProvider;\R)/',
            '$1'.$useLine.PHP_EOL,
            $contents,
            1,
            $count,
        );

        if ($updated === null || $count !== 1) {
            fail('No fue posible insertar el import del Service Provider.');
        }

        $contents = $updated;
    }

    $providerEntry = '    '.PROVIDER_SHORT_NAME.'::class,';

    if (! preg_match(
        '/^\s*'.preg_quote(PROVIDER_SHORT_NAME, '/').'::class,\s*$/m',
        $contents,
    )) {
        $updated = preg_replace(
            '/(\s+AppServiceProvider::class,\R)/',
            '$1'.$providerEntry.PHP_EOL,
            $contents,
            1,
            $count,
        );

        if ($updated === null || $count !== 1) {
            fail('No fue posible registrar el Service Provider.');
        }

        $contents = $updated;
    }

    writeFileAtomically($providersPath, $contents);
}

function verifyPackageFiles(): void
{
    $requiredFiles = [
        APP_DIR.'/packages/JPEF/ServiceStore/src/Providers/ServiceStoreServiceProvider.php',
        APP_DIR.'/packages/JPEF/ServiceStore/src/Console/Commands/ServiceStoreCheckCommand.php',
        APP_DIR.'/packages/JPEF/ServiceStore/config/service-store.php',
        APP_DIR.'/packages/JPEF/ServiceStore/routes/web.php',
    ];

    foreach ($requiredFiles as $requiredFile) {
        if (! is_file($requiredFile)) {
            fail("Falta el archivo local {$requiredFile}.");
        }
    }
}

verifyPackageFiles();
registerAutoload();
registerProvider();

fwrite(
    STDOUT,
    "[JP Service Store] Paquete local registrado sin composer update.\n",
);
