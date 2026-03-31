<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class InventarioController extends Controller
{
    public function index(Request $request)
    {
        $query = Product::query();
        $filter = $request->get('filter');
        $filterTitle = 'Todos los Productos';

        // Aplicar filtros según el parámetro
        if ($filter === 'stock_bajo') {
            $query->where('stock_boxes', '<', 5);
            $filterTitle = 'Productos con Stock Bajo';
        } elseif ($filter === 'proximos_vencer') {
            $query->where('expiration_date', '<=', now()->addDays(30))
                  ->where('expiration_date', '>=', now())
                  ->orderBy('expiration_date', 'asc');
            $filterTitle = 'Productos Próximos a Vencer';
        } else {
            $query->orderBy('name', 'asc');
        }

        $products = $query->get();
        
        return view('inventario.index', compact('products', 'filterTitle', 'filter'));
    }

    public function create()
    {
        return view('inventario.create-responsive');
    }

    public function store(Request $request)
    {
        try {
            // Validar datos — los nombres coinciden con los campos del formulario
            $validated = $request->validate([
                'barcode'              => 'nullable|string|max:100|unique:products',
                'name'                 => 'required|string|max:255',
                'laboratory'           => 'nullable|string|max:255',
                'stock_boxes'          => 'required|integer|min:0',
                'units_per_box'        => 'required|integer|min:1',
                'loose_stock'          => 'nullable|integer|min:0',
                'cost_price'           => 'required|numeric|min:0',
                'precio_venta'         => 'required|numeric|min:0',
                'precio_venta_unitario'=> 'nullable|numeric|min:0',
                'iva'                  => 'nullable|numeric|min:0|max:100',
                'profit_margin'        => 'nullable|numeric|min:0',
                'expiration_date'      => 'required|date',
            ]);

            // Calcular totales de inventario
            $stockBoxes  = $validated['stock_boxes'];
            $unitsPerBox = $validated['units_per_box'];
            $stockLoose  = $validated['loose_stock'] ?? 0;

            // Total de unidades: (Cajas × Unidades Por Caja) + Stock Suelto
            $totalUnits = ($stockBoxes * $unitsPerBox) + $stockLoose;

            // Generar barcode si no fue proporcionado
            $barcode = $validated['barcode'] ?? 'PROD-' . time() . '-' . rand(1000, 9999);

            // Generar presentación automática
            $presentation = Product::generatePresentation(
                $validated['name'],
                'Caja',
                $unitsPerBox
            );

            // Calcular valores derivados
            $precioVenta   = $validated['precio_venta'];
            $costPrice     = $validated['cost_price'];
            $ivaPercentage = $validated['iva'] ?? \App\Models\UserSetting::get('iva_global', 0);
            $precioUnitario = $validated['precio_venta_unitario'] ?? ($unitsPerBox > 0 ? round($precioVenta / $unitsPerBox, 4) : 0);
            $profitAmount  = round($precioVenta - $costPrice, 2);

            // Crear producto
            $product = Product::create([
                'barcode'               => $barcode,
                'name'                  => $validated['name'],
                'laboratory'            => $validated['laboratory'],
                'package_type'          => 'Caja',
                'presentation'          => $presentation,
                'expiration_date'       => $validated['expiration_date'],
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
                // Campos de compatibilidad
                'precio_venta'          => $precioVenta,
                'precio_venta_unitario' => $precioUnitario,
                'profit_margin'         => $costPrice > 0 ? round(($profitAmount / $costPrice) * 100, 2) : 0,
                'profit_amount_total'   => $profitAmount * $stockBoxes,
            ]);

            return redirect()
                ->route('inventario.index')
                ->with('success', "Producto '{$product->name}' agregado exitosamente");
        } catch (\Exception $e) {
            \Log::error('Error al guardar producto: ' . $e->getMessage());
            return redirect()->back()
                ->withInput()
                ->with('error', 'Error al guardar el producto: ' . $e->getMessage());
        }
    }

    public function edit(Product $inventario)
    {
        return view('inventario.edit', ['product' => $inventario]);
    }

    public function update(Request $request, Product $inventario)
    {
        try {
            $validated = $request->validate([
                'barcode' => 'nullable|string|max:100|unique:products,barcode,' . $inventario->id,
                'name' => 'required|string|max:255',
                'code' => 'nullable|string|max:100|unique:products,code,' . $inventario->id,
                'laboratory' => 'nullable|string|max:255',
                'package_type' => 'required|string|max:100',
                'presentation' => 'nullable|string|max:255',
                'expiration_date' => 'required|date',
                'stock_boxes' => 'required|integer|min:0',
                'units_per_box' => 'required|integer|min:1',
                'loose_stock' => 'nullable|integer|min:0',
                'cost_price' => 'required|numeric|min:0',
                'precio_venta' => 'required|numeric|min:0',
                'precio_venta_unitario' => 'nullable|numeric|min:0',
                'iva' => 'nullable|numeric|min:0|max:100',
                'profit_margin' => 'nullable|numeric|min:0',
            ]);

            // Calcular totales
            $stockBoxes = $validated['stock_boxes'];
            $unitsPerBox = $validated['units_per_box'];
            $looseStock = $validated['loose_stock'] ?? 0;
            
            // Total de unidades: (Cajas × Unidades Por Caja) + Stock Suelto
            $totalUnits = ($stockBoxes * $unitsPerBox) + $looseStock;

            // Obtener IVA global del sistema si no se proporciona
            $iva = $validated['iva'] ?? \App\Models\UserSetting::get('iva_global', 15);

            // Generar presentación si no fue proporcionada
            $presentation = $validated['presentation'] ?? Product::generatePresentation(
                $validated['name'],
                $validated['package_type'],
                $unitsPerBox
            );

            // Calcular precio unitario
            $precioVenta = $validated['precio_venta'] ?? 0;
            $unitsPerBox = $validated['units_per_box'] ?? 1;
            
            // Si el usuario no proporcionó precio unitario, lo calculamos
            $precioVentaUnitario = $validated['precio_venta_unitario'] ?? 0;
            if ($precioVentaUnitario <= 0 && $unitsPerBox > 0) {
                $precioVentaUnitario = $precioVenta / $unitsPerBox;
            }

            // Calcular ganancia
            $ganancia = $precioVenta - $validated['cost_price'];
            $gananciaTotal = $ganancia * $stockBoxes;

            // Actualizar producto
            $inventario->update([
                'barcode' => $validated['barcode'] ?? $inventario->barcode,
                'name' => $validated['name'],
                'code' => $validated['code'],
                'laboratory' => $validated['laboratory'],
                'package_type' => $validated['package_type'],
                'presentation' => $presentation,
                'expiration_date' => $validated['expiration_date'],
                'stock_boxes' => $stockBoxes,
                'units_per_box' => $unitsPerBox,
                'stock_loose' => $looseStock,
                'stock_units' => $totalUnits,
                'total_units' => $totalUnits,
                'cost_price' => $validated['cost_price'],
                'precio_venta' => $validated['precio_venta'],
                'precio_venta_unitario' => round($precioVentaUnitario, 4),
                'iva_percentage' => $iva,
                'profit_margin' => $validated['profit_margin'] ?? 30,
                'profit_amount' => round($ganancia, 2),
                'profit_amount_total' => round($gananciaTotal, 2),
            ]);

            return redirect()
                ->route('inventario.index')
                ->with('success', "Producto '{$inventario->name}' actualizado exitosamente");
        } catch (\Exception $e) {
            \Log::error('Error al actualizar producto: ' . $e->getMessage());
            return redirect()->back()
                ->withInput()
                ->with('error', 'Error al actualizar el producto: ' . $e->getMessage());
        }
    }

    public function destroy(Product $inventario)
    {
        try {
            $productName = $inventario->name;
            $deleted = $inventario->delete();
            
            if ($deleted) {
                if (request()->expectsJson()) {
                    return response()->json([
                        'success' => true, 
                        'message' => "Producto '{$productName}' eliminado exitosamente"
                    ]);
                }
                
                return redirect()->route('inventario.index')
                    ->with('success', "Producto '{$productName}' eliminado exitosamente");
            } else {
                if (request()->expectsJson()) {
                    return response()->json(['success' => false, 'message' => 'No se pudo eliminar el producto'], 500);
                }
                
                return redirect()->route('inventario.index')
                    ->with('error', 'No se pudo eliminar el producto');
            }
            
        } catch (\Exception $e) {
            \Log::error("Error en destroy: " . $e->getMessage());
            
            if (request()->expectsJson()) {
                return response()->json(['success' => false, 'message' => 'Error interno: ' . $e->getMessage()], 500);
            }
            
            return redirect()->route('inventario.index')
                ->with('error', 'Error interno: ' . $e->getMessage());
        }
    }
}
