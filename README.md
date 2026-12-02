# Laboratorio: Aplicación móvil Inventario con Flutter y SQLite

| | |
|---|---|
| **Estudiante** | Oswaldo Enrique Guevara Berríos — Carné: 2946452022 |
| **Asignatura** | Técnicas de Calidad de Software |
| **Tecnología** | Flutter, Dart y SQLite (`sqflite`) |
| **Plataforma** | Android (probado en emulador API 36) |
| **Fecha** | 02/12/2026 |

## Objetivo

Desarrollar la aplicación móvil **Inventario** con almacenamiento local en SQLite. Debe aplicar buenas
prácticas de organización del código, validación de datos, manejo de errores, pruebas funcionales y
documentación técnica.

## Descripción

La app administra productos (entidad `Producto`) con operaciones CRUD. Los datos se guardan en la base local
`inventario.db`, tabla `productos`, y persisten aunque la aplicación se cierre por completo.

- **Listado** (`ListaProductosScreen`): AppBar «Inventario», tarjetas con nombre, descripción (o «Sin descripción»), precio y cantidad, botones editar/eliminar, FAB (+), mensaje de lista vacía, indicador de carga y estado de error con «Reintentar».
- **Formulario** (`FormularioProductoScreen`): la misma pantalla sirve para registrar (**Guardar**) y editar (**Actualizar**), con validaciones.
- **Diálogo de confirmación** antes de eliminar (Cancelar / Eliminar).
- **SnackBar** al guardar, actualizar y eliminar, y en rojo cuando falla una operación de BD.

## Tecnologías

| Tecnología | Versión |
|---|---|
| Flutter | 3.47.5 stable (referencia del laboratorio: 3.44.8) |
| Dart | 3.13.4 (referencia: 3.12.2) |
| sqflite | ^2.4.6 |
| path | ^1.9.1 |
| Base de datos | SQLite |
| IDE | Visual Studio Code / Android Studio |

## Requisitos para ejecutar

- Flutter SDK estable instalado (`flutter doctor` sin errores en Android toolchain).
- Android SDK con un emulador o un dispositivo Android físico (o Xcode + simulador para iOS).
- **No** usar Windows ni Web como destino: `sqflite` no los soporta sin configuración extra.

## Instalación

```bash
git clone https://github.com/OswaldoGB-INDUPAL/laboratorio-inventario-sqlite.git
cd laboratorio-inventario-sqlite
flutter pub get
```

## Ejecución

```bash
flutter devices        # verificar emulador/dispositivo
flutter analyze        # debe indicar: No issues found!
flutter test           # pruebas unitarias de validaciones y modelo
flutter run            # ejecutar en el dispositivo seleccionado
```

## Estructura de carpetas

```
lib/
├── main.dart                              # Configuración e inicio de la app
├── models/producto.dart                   # Modelo Producto: toMap, fromMap, copyWith
├── database/database_helper.dart          # Singleton SQLite: creación de BD/tabla y CRUD
├── screens/
│   ├── lista_productos_screen.dart        # Listado y administración
│   └── formulario_producto_screen.dart    # Registro/edición + validaciones
└── widgets/producto_card.dart             # Tarjeta reutilizable
test/validaciones_test.dart                # Pruebas unitarias
docs/
├── matriz_pruebas.md                      # Matriz P01–P16 con resultados
└── evidencias/                            # Capturas E1–E8 y de cada prueba
```

La interfaz no contiene SQL: las pantallas solo llaman a los métodos de `DatabaseHelper`.

## Base de datos

`DatabaseHelper` (Singleton) obtiene la ruta con `getDatabasesPath()` + `join()` y abre la BD con
`openDatabase()`. En `onCreate` crea la tabla:

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio REAL NOT NULL CHECK (precio >= 0),
  cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
)
```

## Operaciones CRUD

| Operación | Método | Detalle |
|---|---|---|
| Create | `insertarProducto(Producto)` | `toMap()` sin `id` (lo genera AUTOINCREMENT); devuelve el id nuevo. |
| Read | `obtenerProductos()` | `query` ordenado por `nombre COLLATE NOCASE ASC`; convierte con `Producto.fromMap`. |
| Update | `actualizarProducto(Producto)` | `where: 'id = ?'`, `whereArgs: [id]`; devuelve filas afectadas. |
| Delete | `eliminarProducto(int id)` | `where: 'id = ?'`, `whereArgs: [id]`; devuelve filas afectadas. |

Cada método usa `try/catch` y lanza `DatabaseFailure` con un mensaje comprensible, que la UI muestra al
usuario. Todas las consultas son parametrizadas y no concatenan valores del usuario. Después de cada
`await`, la UI verifica `mounted` antes de usar el `context`.

## Validaciones

| Campo | Regla | Mensaje |
|---|---|---|
| Nombre | Obligatorio | El nombre es obligatorio. |
| Precio | Numérico | Ingrese un precio numérico. |
| Precio | ≥ 0 | El precio no puede ser negativo. |
| Cantidad | Entero | Ingrese una cantidad entera válida. |
| Cantidad | ≥ 0 | La cantidad no puede ser negativa. |
| Descripción | Opcional | Si está vacía, se muestra «Sin descripción». |

Además, los `CHECK` de la tabla impiden almacenar valores negativos aunque fallara la validación de la UI.

## Pruebas y evidencias

- Matriz de pruebas funcionales (P01–P16, 16/16 aprobadas): [`docs/matriz_pruebas.md`](docs/matriz_pruebas.md)
- Evidencias (capturas reales del emulador): [`docs/evidencias/`](docs/evidencias/)

| E1 Inicio / BD | E2 Registro | E3 Consulta | E5 Eliminación |
|---|---|---|---|
| ![](docs/evidencias/E1_base_datos.png) | ![](docs/evidencias/E2_registro.png) | ![](docs/evidencias/E3_consulta.png) | ![](docs/evidencias/E5_eliminacion_dialogo.png) |

| E4 Antes | E4 Después | E6 Validaciones | E7 Tras reabrir |
|---|---|---|---|
| ![](docs/evidencias/E4_actualizacion_antes.png) | ![](docs/evidencias/E4_actualizacion_despues.png) | ![](docs/evidencias/E6_validaciones.png) | ![](docs/evidencias/E7_persistencia.png) |

## Conclusiones

- `sqflite` permite persistir datos localmente con muy poco código. La clave es centralizar el acceso en un único `DatabaseHelper` (Singleton) y que la interfaz nunca contenga SQL.
- Definir las restricciones (`NOT NULL`, `CHECK`) en la tabla da una segunda línea de defensa además de las validaciones del formulario.
- Las consultas parametrizadas (`whereArgs`) evitan la inyección SQL y aseguran que UPDATE y DELETE afecten solo al registro con ese `id`.
- Manejar errores con `try/catch` y comprobar `mounted` tras operaciones asíncronas hace que la app sea robusta y que los mensajes al usuario sean claros.
- La matriz de pruebas, con evidencias reales, comprobó los 10 requisitos funcionales, incluida la persistencia tras cerrar la app desde Recientes y volver a abrirla.
