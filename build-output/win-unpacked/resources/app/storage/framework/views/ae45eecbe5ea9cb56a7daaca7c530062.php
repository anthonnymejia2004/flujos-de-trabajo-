

<?php $__env->startSection('title'); ?>
    Dashboard - <?php echo e(\App\Models\UserSetting::get('empresa_nombre', 'Pharma-Sync')); ?>

<?php $__env->stopSection(); ?>

<?php $__env->startSection('content'); ?>
    <!-- Encabezado -->
    <div class="mb-8 fade-in">
        <h1 class="text-3xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">Dashboard</h1>
        <p class="text-slate-600 dark:text-slate-400 mt-1">Bienvenido a <?php echo e(\App\Models\UserSetting::get('empresa_nombre', 'Pharma-Sync')); ?> - <?php echo e(\App\Models\UserSetting::get('empresa_descripcion', 'Sistema de Farmacia')); ?></p>
    </div>

    <!-- GRID DE TARJETAS PRINCIPALES -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <!-- Tarjeta: Valor Total de Venta -->
        <a href="<?php echo e(route('inventario.index')); ?>" class="card-modern fade-in" style="animation-delay: 0.1s">
            <div class="flex items-center gap-4">
                <div class="card-icon gradient-success">
                    <i class="fas fa-dollar-sign"></i>
                </div>
                <div class="flex-1">
                    <h3 class="text-sm font-semibold text-slate-600 dark:text-slate-400 uppercase tracking-wide">Valor Total Venta</h3>
                    <p class="card-value text-2xl mt-1">$<?php echo e(number_format($totalVenta, 2)); ?></p>
                    <p class="text-xs text-slate-500 dark:text-slate-400 mt-1">Inventario total en venta</p>
                </div>
            </div>
        </a>

        <!-- Tarjeta: Valor Total de Costo -->
        <a href="<?php echo e(route('inventario.index')); ?>" class="card-modern fade-in" style="animation-delay: 0.2s">
            <div class="flex items-center gap-4">
                <div class="card-icon gradient-primary">
                    <i class="fas fa-cube"></i>
                </div>
                <div class="flex-1">
                    <h3 class="text-sm font-semibold text-slate-600 dark:text-slate-400 uppercase tracking-wide">Valor Total Costo</h3>
                    <p class="card-value text-2xl mt-1">$<?php echo e(number_format($products->sum(fn($p) => $p->cost_price * $p->stock_boxes), 2)); ?></p>
                    <p class="text-xs text-slate-500 dark:text-slate-400 mt-1">Costo del inventario</p>
                </div>
            </div>
        </a>

        <!-- Tarjeta: Stock Bajo -->
        <a href="<?php echo e(route('inventario.index', ['filter' => 'stock_bajo'])); ?>" class="card-modern fade-in" style="animation-delay: 0.3s">
            <div class="flex items-center gap-4">
                <div class="card-icon gradient-warning">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="flex-1">
                    <h3 class="text-sm font-semibold text-slate-600 dark:text-slate-400 uppercase tracking-wide">Stock Bajo</h3>
                    <p class="card-value text-2xl mt-1"><?php echo e($stockBajo->count()); ?></p>
                    <p class="text-xs text-slate-500 dark:text-slate-400 mt-1">Productos con stock bajo</p>
                </div>
            </div>
        </a>

        <!-- Tarjeta: Próximos a Vencer -->
        <a href="<?php echo e(route('inventario.index', ['filter' => 'proximos_vencer'])); ?>" class="card-modern fade-in" style="animation-delay: 0.4s">
            <div class="flex items-center gap-4">
                <div class="card-icon gradient-info">
                    <i class="fas fa-calendar-times"></i>
                </div>
                <div class="flex-1">
                    <h3 class="text-sm font-semibold text-slate-600 dark:text-slate-400 uppercase tracking-wide">Próximos a Vencer</h3>
                    <p class="card-value text-2xl mt-1"><?php echo e($proximosVencer->count()); ?></p>
                    <p class="text-xs text-slate-500 dark:text-slate-400 mt-1">En los próximos 30 días</p>
                </div>
            </div>
        </a>
    </div>

    <!-- GRID DE CONTENIDO SECUNDARIO -->
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <!-- Tarjeta: Comparativa Precio Costo vs Venta -->
        <div class="lg:col-span-2 card-modern fade-in" style="animation-delay: 0.5s">
            <h2 class="text-lg font-bold text-slate-900 dark:text-white mb-6 flex items-center gap-2">
                <i class="fas fa-chart-line text-blue-500"></i>
                Comparativa: Costo vs Venta
            </h2>
            <div class="space-y-4">
                <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if BLOCK]><![endif]--><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::openLoop(); ?><?php endif; ?><?php $__empty_1 = true; $__currentLoopData = $products->take(5); $__env->addLoop($__currentLoopData); foreach($__currentLoopData as $product): $__env->incrementLoopIndices(); $loop = $__env->getLastLoop(); $__empty_1 = false; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::startLoop($loop->index); ?><?php endif; ?>
                    <div class="flex items-center justify-between p-4 bg-slate-50 dark:bg-slate-700/50 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 transition-all transform hover:scale-[1.02]">
                        <div class="flex-1">
                            <p class="font-medium text-slate-900 dark:text-white"><?php echo e($product->name); ?></p>
                            <p class="text-xs text-slate-500 dark:text-slate-400"><?php echo e($product->laboratory); ?></p>
                        </div>
                        <div class="flex items-center gap-6">
                            <div class="text-right">
                                <p class="text-xs text-slate-500 dark:text-slate-400 uppercase">Costo</p>
                                <p class="text-sm font-semibold text-blue-600 dark:text-blue-400">$<?php echo e(number_format($product->cost_price, 2)); ?></p>
                            </div>
                            <div class="text-right">
                                <p class="text-xs text-slate-500 dark:text-slate-400 uppercase">Venta</p>
                                <p class="text-sm font-semibold text-green-600 dark:text-green-400">$<?php echo e(number_format($product->precio_venta, 2)); ?></p>
                            </div>
                            <div class="text-right">
                                <p class="text-xs text-slate-500 dark:text-slate-400 uppercase">Stock</p>
                                <span class="badge badge-info"><?php echo e($product->stock_boxes); ?> cajas</span>
                            </div>
                        </div>
                    </div>
                <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::endLoop(); ?><?php endif; ?><?php endforeach; $__env->popLoop(); $loop = $__env->getLastLoop(); if ($__empty_1): ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::closeLoop(); ?><?php endif; ?>
                    <p class="text-center text-slate-500 dark:text-slate-400 py-8">No hay productos disponibles</p>
                <?php endif; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if ENDBLOCK]><![endif]--><?php endif; ?>
            </div>
        </div>

        <!-- Tarjeta: Próximos a Vencer (Detalle) -->
        <div class="card-modern fade-in" style="animation-delay: 0.6s">
            <h2 class="text-lg font-bold text-slate-900 dark:text-white mb-6 flex items-center gap-2">
                <i class="fas fa-exclamation-triangle text-orange-500"></i>
                Próximos a Vencer
            </h2>
            <div class="space-y-3">
                <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if BLOCK]><![endif]--><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::openLoop(); ?><?php endif; ?><?php $__empty_1 = true; $__currentLoopData = $proximosVencer->take(6); $__env->addLoop($__currentLoopData); foreach($__currentLoopData as $product): $__env->incrementLoopIndices(); $loop = $__env->getLastLoop(); $__empty_1 = false; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::startLoop($loop->index); ?><?php endif; ?>
                    <?php
                        $daysUntilExpiry = \Carbon\Carbon::parse($product->expiration_date)->diffInDays(\Carbon\Carbon::now());
                        $badgeClass = $daysUntilExpiry <= 7 ? 'badge-error' : ($daysUntilExpiry <= 15 ? 'badge-warning' : 'badge-info');
                    ?>
                    <div class="flex items-center justify-between p-3 bg-slate-50 dark:bg-slate-700/50 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 transition-all">
                        <div class="flex-1">
                            <p class="text-sm font-medium text-slate-900 dark:text-white"><?php echo e($product->name); ?></p>
                            <p class="text-xs text-slate-500 dark:text-slate-400"><?php echo e(\Carbon\Carbon::parse($product->expiration_date)->format('d/m/Y')); ?></p>
                        </div>
                        <span class="badge <?php echo e($badgeClass); ?>">
                            <?php echo e($daysUntilExpiry); ?>d
                        </span>
                    </div>
                <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::endLoop(); ?><?php endif; ?><?php endforeach; $__env->popLoop(); $loop = $__env->getLastLoop(); if ($__empty_1): ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::closeLoop(); ?><?php endif; ?>
                    <p class="text-center text-slate-500 dark:text-slate-400 py-8">Sin productos próximos a vencer</p>
                <?php endif; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if ENDBLOCK]><![endif]--><?php endif; ?>
            </div>
        </div>
    </div>

    <!-- TARJETA: Stock Bajo (Detalle) -->
    <div class="mt-6 card-modern fade-in" style="animation-delay: 0.7s">
        <h2 class="text-lg font-bold text-slate-900 dark:text-white mb-6 flex items-center gap-2">
            <i class="fas fa-box text-red-500"></i>
            Productos con Stock Bajo
        </h2>
        <div class="overflow-x-auto">
            <table class="table-modern">
                <thead>
                    <tr>
                        <th>Producto</th>
                        <th>Laboratorio</th>
                        <th class="text-center">Stock (Cajas)</th>
                        <th class="text-center">Precio Costo</th>
                        <th class="text-center">Precio Venta</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if BLOCK]><![endif]--><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::openLoop(); ?><?php endif; ?><?php $__empty_1 = true; $__currentLoopData = $stockBajo; $__env->addLoop($__currentLoopData); foreach($__currentLoopData as $product): $__env->incrementLoopIndices(); $loop = $__env->getLastLoop(); $__empty_1 = false; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::startLoop($loop->index); ?><?php endif; ?>
                        <tr>
                            <td class="font-medium text-slate-900 dark:text-white"><?php echo e($product->name); ?></td>
                            <td class="text-slate-600 dark:text-slate-300"><?php echo e($product->laboratory); ?></td>
                            <td class="text-center">
                                <span class="badge badge-error">
                                    <?php echo e($product->stock_boxes); ?>

                                </span>
                            </td>
                            <td class="text-center text-blue-600 dark:text-blue-400 font-semibold">$<?php echo e(number_format($product->cost_price, 2)); ?></td>
                            <td class="text-center text-green-600 dark:text-green-400 font-semibold">$<?php echo e(number_format($product->precio_venta, 2)); ?></td>
                        </tr>
                    <?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::endLoop(); ?><?php endif; ?><?php endforeach; $__env->popLoop(); $loop = $__env->getLastLoop(); if ($__empty_1): ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><?php \Livewire\Features\SupportCompiledWireKeys\SupportCompiledWireKeys::closeLoop(); ?><?php endif; ?>
                        <tr>
                            <td colspan="5" class="py-8 text-center text-slate-500 dark:text-slate-400">No hay productos con stock bajo</td>
                        </tr>
                    <?php endif; ?><?php if(\Livewire\Mechanisms\ExtendBlade\ExtendBlade::isRenderingLivewireComponent()): ?><!--[if ENDBLOCK]><![endif]--><?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>
<?php $__env->stopSection(); ?>
<?php echo $__env->make('layouts.app', array_diff_key(get_defined_vars(), ['__data' => 1, '__path' => 1]))->render(); ?><?php /**PATH C:\Users\USUARIO\pharma-sync\resources\views/dashboard.blade.php ENDPATH**/ ?>