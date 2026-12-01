import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';

// Validaciones (funciones puras, probadas en test/validaciones_test.dart).
String? validarNombre(String? v) =>
    (v == null || v.trim().isEmpty) ? 'El nombre es obligatorio.' : null;

String? validarPrecio(String? v) {
  final precio = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
  if (precio == null) return 'Ingrese un precio numérico.';
  if (precio < 0) return 'El precio no puede ser negativo.';
  return null;
}

String? validarCantidad(String? v) {
  final cantidad = int.tryParse((v ?? '').trim());
  if (cantidad == null) return 'Ingrese una cantidad entera válida.';
  if (cantidad < 0) return 'La cantidad no puede ser negativa.';
  return null;
}

/// Formulario usado tanto para registrar (producto == null) como para editar.
class FormularioProductoScreen extends StatefulWidget {
  final Producto? producto;

  const FormularioProductoScreen({super.key, this.producto});

  @override
  State<FormularioProductoScreen> createState() => _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.producto?.nombre);
  late final _descripcion = TextEditingController(text: widget.producto?.descripcion);
  late final _precio = TextEditingController(text: widget.producto?.precio.toString());
  late final _cantidad = TextEditingController(text: widget.producto?.cantidad.toString());
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precio.dispose();
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final datos = Producto(
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      precio: double.parse(_precio.text.trim().replaceAll(',', '.')),
      cantidad: int.parse(_cantidad.text.trim()),
    );

    try {
      if (_esEdicion) {
        await DatabaseHelper.instance
            .actualizarProducto(datos.copyWith(id: widget.producto!.id));
      } else {
        await DatabaseHelper.instance.insertarProducto(datos);
      }
      if (!mounted) return;
      Navigator.pop(context, _esEdicion ? 'Producto actualizado' : 'Producto guardado');
    } on DatabaseFailure catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.mensaje), backgroundColor: Theme.of(context).colorScheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.sentences,
              validator: validarNombre,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcion,
              decoration:
                  const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _precio,
              decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
              validator: validarPrecio,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cantidad,
              decoration:
                  const InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder()),
              validator: validarCantidad,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: Icon(_esEdicion ? Icons.save_as : Icons.save),
              label: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
