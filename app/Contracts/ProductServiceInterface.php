<?php

namespace App\Contracts;

use App\Models\Product;

interface ProductServiceInterface
{
    /**
     * Crea un nuevo producto aplicando la lógica de negocio (cálculo de unidades, precios e IVA).
     */
    public function createProduct(array $data): Product;

    /**
     * Actualiza un producto existente aplicando la lógica de negocio subyacente.
     */
    public function updateProduct(Product $product, array $data): Product;

    /**
     * Elimina un producto por ID con el sistema de logging apropiado y validaciones de seguridad.
     * Retorna true si fue exitoso.
     */
    public function deleteProduct(int $id): bool;
}
