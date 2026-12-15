<?php

declare(strict_types=1);

use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\DB;

require '/var/www/html/vendor/autoload.php';

$app = require '/var/www/html/bootstrap/app.php';

$app->make(Kernel::class)->bootstrap();

$name = getenv('ADMIN_NAME') ?: 'JP Service Store Admin';
$email = getenv('ADMIN_EMAIL') ?: 'admin@example.test';
$password = getenv('ADMIN_PASSWORD');
if ($password === false || strlen($password) < 12) {
    throw new RuntimeException('ADMIN_PASSWORD must contain at least 12 characters.');
}

DB::table('admins')->updateOrInsert(
    ['id' => 1],
    [
        'name' => $name,
        'email' => $email,
        'password' => password_hash(
            $password,
            PASSWORD_BCRYPT,
            ['cost' => 10],
        ),
        'role_id' => 1,
        'status' => 1,
    ],
);

fwrite(
    STDOUT,
    "Administrador local creado o actualizado: {$email}\n",
);
