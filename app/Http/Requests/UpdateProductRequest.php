<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProductRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        // En update, el ID de la ruta usualmente se obtiene de `$this->route('product')->id` si el parámetro es `product`.
        $productId = $this->route('product') ? $this->route('product')->id : null;

        return [
            'name'                  => 'required|string|max:255',
            'code'                  => 'nullable|string|max:100|unique:products,code,' . $productId,
            'laboratory'            => 'nullable|string|max:255',
            'package_type'          => 'required|string|max:100',
            'presentation'          => 'nullable|string|max:255',
            'expiration_date'       => 'required|date',
            'stock_boxes'           => 'required|integer|min:0',
            'units_per_box'         => 'required|integer|min:1',
            'loose_stock'           => 'nullable|integer|min:0',
            'cost_price'            => 'required|numeric|min:0',
            'precio_venta'          => 'required|numeric|min:0',
            'precio_venta_unitario' => 'nullable|numeric|min:0',
            'iva'                   => 'nullable|numeric|min:0|max:100',
            'profit_margin'         => 'nullable|numeric|min:0',
        ];
    }
}
