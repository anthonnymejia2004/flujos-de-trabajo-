<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreProductRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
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
        ];
    }
}
