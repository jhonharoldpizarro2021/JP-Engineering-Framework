<?php

declare(strict_types=1);

namespace JPEF\ServiceStore\Console\Commands;

use Illuminate\Console\Command;

final class ServiceStoreCheckCommand extends Command
{
    protected $signature = 'service-store:check';

    protected $description = 'Validate JP Service Store package loading.';

    public function handle(): int
    {
        $this->components->info(
            'JPEF/ServiceStore loaded correctly.',
        );

        return self::SUCCESS;
    }
}
