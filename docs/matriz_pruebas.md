# Matriz de pruebas funcionales — Inventario (Flutter + SQLite)

| Dato | Valor |
|---|---|
| Estudiante | Oswaldo Enrique Guevara Berríos — Carné: 2946452022 |
| Asignatura | Técnicas de Calidad de Software |
| Fecha de ejecución | 01/12/2026 |
| Dispositivo | Emulador Android `Medium_Phone_API_36.1` (Android 16, x86_64) |
| Build | `flutter build apk --release --target-platform android-x64` (Flutter 3.47.5 / Dart 3.13.4) |
| Análisis estático | `flutter analyze` → *No issues found!* |
| Pruebas unitarias | `flutter test` → 2 pruebas aprobadas (validaciones y modelo `Producto`) |

Todas las pruebas se ejecutaron sobre la aplicación real instalada en el emulador, en el orden indicado.
Las capturas están en [`docs/evidencias/`](evidencias/).

> Nota: el producto «Lápiz» se registró como **«Lapiz»** (sin tilde) porque se capturó con
> `adb shell input text`, que no admite caracteres no ASCII. La app sí acepta tildes
> (p. ej. «Descripción», «Sin descripción»). No afecta el orden alfabético ni el resultado.

## Resultados

| ID | Prueba | Resultado obtenido | Estado | Observaciones / Evidencia |
|---|---|---|---|---|
| P01 | Consultar con BD vacía | En el primer arranque (datos de la app borrados) la lista muestra el ícono y el texto «No hay productos registrados». | Aprobada | La BD `inventario.db` y la tabla `productos` se crean en `onCreate` al primer acceso. [P01](evidencias/P01_lista_vacia.png), [E1](evidencias/E1_base_datos.png) |
| P02 | Crear registro (Cuaderno, Rayado, 3.50, 25) | Al pulsar **Guardar** se regresa al listado, aparece el producto y el SnackBar «Producto guardado». | Aprobada | [Formulario](evidencias/E2_registro_formulario.png), [SnackBar](evidencias/E2_registro.png) |
| P03 | Consultar registros | La tarjeta muestra nombre «Cuaderno», descripción «Rayado», precio $3.50 y cantidad 25. | Aprobada | [E2](evidencias/E2_registro.png) |
| P04 | Crear varios registros (Lápiz 0.50/100, Borrador 0.75/40, Regla 1.20/15) | Se listan 4 productos en orden: Borrador, Cuaderno, Lapiz, Regla. | Aprobada | Orden por `nombre COLLATE NOCASE ASC`. [E3](evidencias/E3_consulta.png) |
| P05 | Actualizar Cuaderno: precio 4.00, cantidad 20 | El formulario abre con los datos actuales y botón **Actualizar**; tras guardar, la tarjeta muestra $4.00 y cantidad 20, SnackBar «Producto actualizado». | Aprobada | UPDATE con `where: 'id = ?'`. [Antes](evidencias/E4_actualizacion_antes.png), [form](evidencias/E4_actualizacion_formulario_antes.png), [editado](evidencias/E4_actualizacion_formulario_editado.png), [después](evidencias/E4_actualizacion_despues.png) |
| P06 | Eliminar Regla y confirmar | Aparece el diálogo «¿Desea eliminar «Regla»?»; al confirmar desaparece de la lista y se muestra «Producto eliminado». | Aprobada | [Diálogo](evidencias/E5_eliminacion_dialogo.png), [después](evidencias/E5_eliminacion.png) |
| P07 | Eliminar Lápiz y cancelar | Se muestra el diálogo para «Lapiz»; al pulsar **Cancelar** el diálogo se cierra y el producto sigue en la lista. | Aprobada | [Diálogo](evidencias/P07_eliminar_cancelar_dialogo.png), [resultado](evidencias/P07_eliminar_cancelar_resultado.png) |
| P08 | Nombre vacío | Al pulsar **Guardar** aparece «El nombre es obligatorio.» bajo el campo; no se guarda. | Aprobada | [E6](evidencias/E6_validaciones.png) |
| P09 | Precio: abc | Aparece «Ingrese un precio numérico.»; no se guarda. | Aprobada | [E6](evidencias/E6_validaciones.png) |
| P10 | Precio: -5 | Aparece «El precio no puede ser negativo.»; no se guarda. | Aprobada | [E6 negativos](evidencias/E6_validaciones_negativos.png) |
| P11 | Cantidad: 2.5 y -1 | Con 2.5: «Ingrese una cantidad entera válida.». Con -1: «La cantidad no puede ser negativa.». Al volver, la lista sigue con 3 productos (no se guardó nada). | Aprobada | [2.5](evidencias/E6_validaciones.png), [-1](evidencias/E6_validaciones_negativos.png), [lista sin cambios](evidencias/P11_no_se_guarda.png) |
| P12 | Descripción vacía | Se registró «Tijeras» (2.25, 10) sin descripción; se guardó y la tarjeta muestra «Sin descripción». | Aprobada | [Formulario](evidencias/P12_descripcion_vacia_formulario.png), [listado](evidencias/P12_sin_descripcion.png) |
| P13 | Cerrar desde aplicaciones recientes | Se abrió Recientes y se deslizó la tarjeta de la app hacia arriba; desapareció y `adb shell pidof edu.curso.inventario_sqlite` devolvió vacío (proceso terminado). | Aprobada | [Recientes](evidencias/P13_aplicaciones_recientes.png), [cerrada](evidencias/P13_app_cerrada.png), [log de proceso](evidencias/P13_P14_proceso.txt) |
| P14 | Volver a abrir | La app se abrió de nuevo desde el launcher (nuevo PID 9349) y cargó los productos desde SQLite. | Aprobada | [E7](evidencias/E7_persistencia.png), [log](evidencias/P13_P14_proceso.txt) |
| P15 | Confirmar persistencia | Antes del cierre: Borrador 0.75/40, Cuaderno 4.00/20, Lapiz 0.50/100, Tijeras 2.25/10. Después de reabrir: los mismos 4 productos con los mismos datos. Regla (eliminada) no aparece y Cuaderno conserva la edición. | Aprobada | [Antes](evidencias/E7_persistencia_antes_cierre.png) vs [después](evidencias/E7_persistencia.png) |
| P16 | Vaciar lista y reabrir | Se eliminaron los 4 productos (mensaje de lista vacía), se cerró la app desde Recientes (`pidof` vacío) y al reabrir se muestra «No hay productos registrados». | Aprobada | [Vaciada](evidencias/P16_lista_vaciada.png), [reapertura](evidencias/P16_reapertura_lista_vacia.png) |

**Resumen:** 16 de 16 pruebas aprobadas. No se observaron fallos.

## Índice de evidencias E1–E8

| Código | Archivo(s) | Requisito / prueba |
|---|---|---|
| E1 | `E1_base_datos.png` + código `lib/database/database_helper.dart` (`_onCreate`) | RF1, P01 |
| E2 | `E2_registro_formulario.png`, `E2_registro.png` | RF2, RF8, P02 |
| E3 | `E3_consulta.png` | RF4, P03–P04 |
| E4 | `E4_actualizacion_antes.png`, `E4_actualizacion_despues.png` (+ formularios) | RF6, P05 |
| E5 | `E5_eliminacion_dialogo.png`, `E5_eliminacion.png` | RF7, RF8, P06 |
| E6 | `E6_validaciones.png`, `E6_validaciones_negativos.png` | RF3, P08–P11 |
| E7 | `E7_persistencia_antes_cierre.png`, `P13_*.png`, `E7_persistencia.png`, `P13_P14_proceso.txt` | RF9, P13–P15 |
| E8 | `E8_matriz_pruebas.png` (este archivo visto en GitHub) | Matriz documentada |

### RF10 — errores de base de datos

Todas las operaciones de `DatabaseHelper` están envueltas en `try/catch` y lanzan `DatabaseFailure` con un
mensaje comprensible. La pantalla de listado muestra un estado de error con botón **Reintentar**, y el
formulario y la eliminación muestran un SnackBar rojo con el mensaje. En las pruebas no ocurrió ningún error
real de SQLite, así que este comportamiento se verificó revisando el código y no tiene captura.
