<?php
use App\Models\Product;

foreach(Product::all() as $p) {
    $p->total_units = ($p->stock_boxes * ($p->units_per_box ?: 1)) + ($p->stock_loose ?: 0);
    $p->stock_units = $p->total_units;
    $p->save();
    echo "Updated Product {$p->id}: {$p->total_units} units\n";
}
