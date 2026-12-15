<?php

declare(strict_types=1);

namespace JPEF\ServiceStore\Providers;

use Illuminate\Support\ServiceProvider;
use JPEF\ServiceStore\Console\Commands\ServiceStoreCheckCommand;

final class ServiceStoreServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->mergeConfigFrom(
            __DIR__.'/../../config/service-store.php',
            'service-store',
        );
    }

    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__.'/../../routes/web.php');

        if ($this->app->runningInConsole()) {
            $this->commands([
                ServiceStoreCheckCommand::class,
            ]);
        }
    }
}
