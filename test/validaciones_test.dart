import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/screens/formulario_producto_screen.dart';

void main() {
  test('validaciones de nombre, precio y cantidad (P08–P11)', () {
    expect(validarNombre(''), 'El nombre es obligatorio.');
    expect(validarNombre('Cuaderno'), isNull);
    expect(validarPrecio('abc'), 'Ingrese un precio numérico.');
    expect(validarPrecio('-5'), 'El precio no puede ser negativo.');
    expect(validarPrecio('3.50'), isNull);
    expect(validarCantidad('2.5'), 'Ingrese una cantidad entera válida.');
    expect(validarCantidad('-1'), 'La cantidad no puede ser negativa.');
    expect(validarCantidad('25'), isNull);
  });

  test('Producto toMap/fromMap/copyWith', () {
    const p = Producto(nombre: 'Lápiz', precio: 0.5, cantidad: 100);
    expect(p.toMap().containsKey('id'), isFalse);
    final r = Producto.fromMap({...p.toMap(), 'id': 1});
    expect(r.id, 1);
    expect(r.copyWith(cantidad: 5).cantidad, 5);
  });
}
