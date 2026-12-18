# 01 · Integridad del alta

## OM-01 | P0 | HECHA | - | Caracterizar el alta simple

Integrada en develop mediante [PR #39](https://github.com/omopockettool/omoni/pull/39) ([af5e77e](https://github.com/omopockettool/omoni/commit/af5e77e8333a613970dd8ba9c51975e149dacec8)). Cuatro pruebas de alta simple superadas.

Añadir pruebas de DefaultCreateSingleEntryUseCase en OmoniTests con SwiftDataTestContainer y repositorios reales. Sin tocar producción. Usar un grupo y relaciones válidas. Releer en un contexto nuevo del mismo contenedor.
- Aceptación: una lista simple y un único artículo de cantidad 1, concepto recortado, fecha, importe, relaciones y estado de pago correctos. Descripción vacía e importe negativo dejan ambas tablas sin altas.
- iPhone: registrar «Café» por 2,50, volver a abrir y comprobar un único cargo en el día elegido.

## OM-02 | P0 | REVISION | OM-01 | Guardar lista y artículo en una operación

Rama [codex/OM-02](https://github.com/omopockettool/omoni/compare/develop...codex/OM-02). Guardado único y pruebas de fallo, reintento y lista vacía. Selector y pruebas del tablero correctos. Pendiente de CI y validación de Dennis.

En ItemListRepository y su implementación, resolver referencias antes de mutar, insertar el conjunto y guardar una sola vez. Adaptar el caso de uso y DI. Conservar la creación de listas vacías intencionadas. Revisar el aislamiento del contexto para evitar revertir cambios ajenos.
- Aceptación: OM-01 sigue pasando. Probar un fallo después de preparar la lista y antes de confirmar mediante un punto de fallo controlado con SwiftData real. Otro contexto observa cero altas y un reintento crea exactamente una. Sin eliminar datos previos.
- iPhone: alta simple y lista vacía, añadir dos artículos a la segunda, cerrar y reabrir.

## OM-03 | P0 | LISTA | OM-02 | Impedir referencias de otro grupo

Revisar DefaultItemListRepository y CreateRepositoryIntegrityTests. Validar en las dos rutas de alta que categoría y método seleccionados pertenecen al grupo indicado. Mantener las relaciones opcionales admitidas y documentar el caso de grupo ausente.
- Aceptación: con grupos A y B, rechazar por separado categoría B y método B para A sin residuos. Aceptar referencias válidas y opcionales. No modificar backups.
- iPhone: cambiar de grupo durante el alta y comprobar que las opciones y el registro final pertenecen al destino.

## OM-04 | P1 | LISTA | OM-03 | Evitar el doble envío del formulario

Revisar los disparadores de AddItemListView y el estado de AddItemListViewModel. Serializar el envío antes del primer await y liberar el bloqueo también al fallar. No deduplicar por importe o descripción.
- Aceptación: dos envíos solapados solo producen un alta. Se puede reintentar tras un error y registrar dos compras iguales deliberadamente. Cubrir la regla fuera de la vista.
- iPhone: pulsar guardar dos veces rápidamente, verificar una entrada y repetir la compra en un formulario nuevo.

## OM-05 | P1 | LISTA | OM-04 | Cerrar el sprint de integridad

Revisión de Dennis. Repetir los cuatro recorridos en iPhone y anotar resultados, referencias de integración e incidencias pendientes aquí. Si falla alguno, reabrirlo antes de avanzar. Sin PR de producto adicional.
