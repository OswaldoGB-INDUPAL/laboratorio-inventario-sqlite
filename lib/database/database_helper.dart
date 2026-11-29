import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

/// Excepción con un mensaje comprensible para el usuario.
class DatabaseFailure implements Exception {
  final String mensaje;
  DatabaseFailure(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Administrador de la base de datos (Singleton).
class DatabaseHelper {
  static const nombreBD = 'inventario.db';
  static const tabla = 'productos';

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async => _database ??= await _abrirBaseDatos();

  Future<Database> _abrirBaseDatos() async {
    final ruta = join(await getDatabasesPath(), nombreBD);
    return openDatabase(ruta, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabla (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        precio REAL NOT NULL CHECK (precio >= 0),
        cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
      )
    ''');
  }

  /// Inserta un producto nuevo (sin id) y devuelve el id generado.
  Future<int> insertarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.insert(tabla, producto.toMap());
    } catch (e) {
      throw DatabaseFailure('No se pudo guardar el producto.');
    }
  }

  /// Devuelve todos los productos ordenados alfabéticamente por nombre.
  Future<List<Producto>> obtenerProductos() async {
    try {
      final db = await database;
      final filas = await db.query(tabla, orderBy: 'nombre COLLATE NOCASE ASC');
      return filas.map(Producto.fromMap).toList();
    } catch (e) {
      throw DatabaseFailure('No se pudieron consultar los productos.');
    }
  }

  /// Actualiza el registro identificado por su id. Devuelve filas afectadas.
  Future<int> actualizarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.update(
        tabla,
        producto.toMap(),
        where: 'id = ?',
        whereArgs: [producto.id],
      );
    } catch (e) {
      throw DatabaseFailure('No se pudo actualizar el producto.');
    }
  }

  /// Elimina únicamente el registro con ese id. Devuelve filas afectadas.
  Future<int> eliminarProducto(int id) async {
    try {
      final db = await database;
      return await db.delete(tabla, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseFailure('No se pudo eliminar el producto.');
    }
  }
}
