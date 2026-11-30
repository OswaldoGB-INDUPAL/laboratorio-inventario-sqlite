import 'package:flutter/material.dart';

import '../models/producto.dart';

/// Tarjeta reutilizable que muestra un producto y sus acciones.
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final descripcion =
        producto.descripcion.trim().isEmpty ? 'Sin descripción' : producto.descripcion;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: tema.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(descripcion, style: tema.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Precio: \$${producto.precio.toStringAsFixed(2)}   ·   Cantidad: ${producto.cantidad}',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: onEditar,
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: Icon(Icons.delete, color: tema.colorScheme.error),
              onPressed: onEliminar,
            ),
          ],
        ),
      ),
    );
  }
}
