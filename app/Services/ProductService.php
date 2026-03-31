<?php

namespace App\Services;

use App\Contracts\ProductServiceInterface;
use App\Models\Product;
use App\Models\UserSetting;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use InvalidArgumentException;
use Exception;

class ProductService implements ProductServiceInterface
{
    public function createProduct(array $data): Product
    {
        $stockBoxes  = $data['stock_boxes'];
        $unitsPerBox = $data['units_per_box'];
        $stockLoose  = $data['loose_stock'] ?? 0;

        $totalUnits = ($stockBoxes * $unitsPerBox) + $stockLoose;
        $barcode = $data['barcode'] ?? 'PROD-' . time() . '-' . rand(1000, 9999);
        
        // Llamada estática al helper de Product.
        $presentation = Product::generatePresentation($data['name'], 'Caja', $unitsPerBox);

        $precioVenta   = $data['precio_venta'];
        $costPrice     = $data['cost_price'];
        
        // Manejando el caso de UserSetting que puede no existir temporalmente
        $ivaPercentage = $data['iva'] ?? (class_exists(UserSetting::class) ? UserSetting::get('iva_global', 0) : 0);
        $precioUnitario = $data['precio_venta_unitario'] ?? ($unitsPerBox > 0 ? round($precioVenta / $unitsPerBox, 4) : 0);
        $profitAmount  = round($precioVenta - $costPrice, 2);

        return Product::create([
            'barcode'               => $barcode,
            'name'                  => $data['name'],
            'laboratory'            => $data['laboratory'] ?? null,
            'package_type'          => 'Caja',
            'presentation'          => $presentation,
            'expiration_date'       => $data['expiration_date'],
            'stock_boxes'           => $stockBoxes,
            'units_per_box'         => $unitsPerBox,
            'stock_loose'           => $stockLoose,
            'stock_units'           => $totalUnits,
            'total_units'           => $totalUnits,
            'cost_price'            => $costPrice,
            'iva_percentage'        => $ivaPercentage,
            'profit_amount'         => $profitAmount,
            'sale_price_box'        => $precioVenta,
            'sale_price_unit'       => $precioUnitario,
            'precio_venta'          => $precioVenta,
            'precio_venta_unitario' => $precioUnitario,
            'profit_margin'         => $costPrice > 0 ? round(($profitAmount / $costPrice) * 100, 2) : 0,
            'profit_amount_total'   => $profitAmount * $stockBoxes,
        ]);
    }

    public function updateProduct(Product $product, array $data): Product
    {
        $stockBoxes = $data['stock_boxes'];
        $unitsPerBox = $data['units_per_box'];
        $looseStock = $data['loose_stock'] ?? 0;
        
        $totalUnits = ($stockBoxes * $unitsPerBox) + $looseStock;
        $iva = $data['iva'] ?? (class_exists(UserSetting::class) ? UserSetting::get('iva_global', 15) : 15);

        $presentation = $data['presentation'] ?? Product::generatePresentation(
            $data['name'],
            $data['package_type'],
            $unitsPerBox
        );

        $precioVentaUnitario = $data['precio_venta_unitario'] ?? 0;
        $ganancia = $data['precio_venta'] - $data['cost_price'];
        $gananciaTotal = $ganancia * $stockBoxes;

        $product->update([
            'name' => $data['name'],
            'code' => $data['code'] ?? $product->code,
            'laboratory' => $data['laboratory'] ?? null,
            'package_type' => $data['package_type'],
            'presentation' => $presentation,
            'expiration_date' => $data['expiration_date'],
            'stock_boxes' => $stockBoxes,
            'units_per_box' => $unitsPerBox,
            'stock_loose' => $looseStock,
            'stock_units' => $totalUnits,
            'total_units' => $totalUnits,
            'cost_price' => $data['cost_price'],
            'precio_venta' => $data['precio_venta'],
            'precio_venta_unitario' => round($precioVentaUnitario, 4),
            'iva_percentage' => $iva,
            'profit_margin' => $data['profit_margin'] ?? 30,
            'profit_amount' => round($ganancia, 2),
            'profit_amount_total' => round($gananciaTotal, 2),
        ]);

        return $product;
    }

    public function deleteProduct(int $id): bool
    {
        Log::info("=== INICIO DESTROY ===");
        Log::info("ID recibido: " . $id);
        
        if (!is_numeric($id) || $id <= 0) {
            Log::error("ID inválido: {$id}");
            throw new InvalidArgumentException('ID de producto inválido');
        }
        
        $product = Product::find($id);
        
        if (!$product) {
            Log::error("Producto con ID {$id} no encontrado en la base de datos");
            throw new Exception("No se encontró el producto con ID {$id}");
        }
        
        Log::info("Nombre del producto: {$product->name}");
        
        // Uso directo de DB Builder para eliminación física según código original
        $deleted = DB::table('products')->where('id', $id)->delete();
        
        if ($deleted > 0) {
            Log::info("=== ELIMINACIÓN EXITOSA ===");
            return true;
        }

        Log::error("=== ELIMINACIÓN FALLÓ ===");
        return false;
    }
}
