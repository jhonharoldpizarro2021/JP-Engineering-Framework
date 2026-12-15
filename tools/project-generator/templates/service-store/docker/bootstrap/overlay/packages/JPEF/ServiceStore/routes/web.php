<?php

declare(strict_types=1);

use Illuminate\Support\Facades\Route;

Route::get(
    '/service-store/health',
    static fn (): array => [
        'status' => 'ok',
        'package' => 'jpef/service-store',
    ],
)->name('service-store.health');
