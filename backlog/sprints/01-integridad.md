# 01 · Integridad del alta

## OM-01 | P0 | HECHA | - | Caracterizar el alta simple

Integrada en develop mediante [PR #39](https://github.com/omopockettool/omoni/pull/39) ([af5e77e](https://github.com/omopockettool/omoni/commit/af5e77e8333a613970dd8ba9c51975e149dacec8)). Cuatro pruebas de alta simple superadas.

Añadir pruebas de DefaultCreateSingleEntryUseCase en OmoniTests con SwiftDataTestContainer y repositorios reales. Sin tocar producción. Usar un grupo y relaciones válidas. Releer en un contexto nuevo del mismo contenedor.
- Aceptación: una lista simple y un único artículo de cantidad 1, concepto recortado, fecha, importe, relaciones y estado de pago correctos. Descripción vacía e importe negativo dejan ambas tablas sin altas.
- iPhone: registrar «Café» por 2,50, volver a abrir y comprobar un único cargo en el día elegido.

## OM-02 | P0 | HECHA | OM-01 | Guardar lista y artículo en una operación

Integrada en develop mediante [PR #40](https://github.com/omopockettool/omoni/pull/40) ([52d07ee](https://github.com/omopockettool/omoni/commit/52d07eed6916f84783f10f67006ec2964ae57fea)). Guardado único y pruebas de fallo, reintento y lista vacía. Build, SwiftLint y tests superados.

En ItemListRepository y su implementación, resolver referencias antes de mutar, insertar el conjunto y guardar una sola vez. Adaptar el caso de uso y DI. Conservar la creación de listas vacías intencionadas. Revisar el aislamiento del contexto para evitar revertir cambios ajenos.
- Aceptación: OM-01 sigue pasando. Probar un fallo después de preparar la lista y antes de confirmar mediante un punto de fallo controlado con SwiftData real. Otro contexto observa cero altas y un reintento crea exactamente una. Sin eliminar datos previos.
- iPhone: alta simple y lista vacía, añadir dos artículos a la segunda, cerrar y reabrir.

## OM-16 | P0 | REVISION | OM-02 | Mostrar en Xcode cómo se guarda un gasto

[Comparar codex/OM-16 con develop](https://github.com/omopockettool/omoni/compare/develop...codex/OM-16). Trazas y pruebas de ambas rutas añadidas. Selector y pruebas del tablero correctos. Pendiente de CI y [validación en iPhone con Xcode](../../docs/entry-traces.md).

Reutilizar Logger con el subsistema Omoni y categorías de alta y persistencia. En Debug registrar inicio, intento de guardado y resultado de altas simples y listas vacías. Diferenciar validación fallida, fallo previo al guardado y rollback. En Release limitarse a errores relevantes sin datos personales.
- Aceptación: emitir éxito solo después de guardar. Con el fallo inyectado de OM-02 comprobar rollback sin éxito y un único éxito al reintentar. No registrar conceptos, importes, identificadores, datos de pago ni errores sin filtrar. Mantener intactos el flujo y el esquema.
- Xcode: documentar cómo abrir la consola, filtrar por categoría y compartir una traza de prueba. Verificar un alta simple y una lista vacía con datos ficticios.

## OM-03 | P0 | LISTA | OM-16 | Impedir referencias de otro grupo

Revisar DefaultItemListRepository y CreateRepositoryIntegrityTests. Validar en las dos rutas de alta que categoría y método seleccionados pertenecen al grupo indicado. Mantener las relaciones opcionales admitidas y documentar el caso de grupo ausente.
- Aceptación: con grupos A y B, rechazar por separado categoría B y método B para A sin residuos. Aceptar referencias válidas y opcionales. No modificar backups.
- iPhone: cambiar de grupo durante el alta y comprobar que las opciones y el registro final pertenecen al destino.

## OM-04 | P1 | LISTA | OM-03 | Evitar el doble envío del formulario

Revisar los disparadores de AddItemListView y el estado de AddItemListViewModel. Serializar el envío antes del primer await y liberar el bloqueo también al fallar. No deduplicar por importe o descripción.
- Aceptación: dos envíos solapados solo producen un alta. Se puede reintentar tras un error y registrar dos compras iguales deliberadamente. Cubrir la regla fuera de la vista.
- iPhone: pulsar guardar dos veces rápidamente, verificar una entrada y repetir la compra en un formulario nuevo.

## OM-19 | P1 | LISTA | OM-02 | Auditar la identidad de modelos entre contextos SwiftData

Registro: [incidencia #43](https://github.com/omopockettool/omoni/issues/43). Hallazgo de la revisión humana de [PR #42 (OM-16)](https://github.com/omopockettool/omoni/pull/42), heredado de [PR #40 (OM-02)](https://github.com/omopockettool/omoni/pull/40). En `DefaultItemListRepository.saveList`, tras guardar en el contexto aislado, `context.model(for: itemList.persistentModelID) as? SDItemList ?? itemList` podría devolver un modelo asociado al contexto de escritura si falla la recuperación en el contexto del llamador. Las pruebas actuales del alta verifican que el modelo devuelto pertenece al contexto del llamador en los casos normales; no se ha confirmado un fallo del fallback.

- Investigar el contrato de identidad y ciclo de vida de ambos contextos, cuándo puede alcanzarse el fallback y cómo reaccionan las operaciones posteriores. Documentar la evidencia, incluidos los casos no reproducibles.
- Aceptación: con `SwiftDataTestContainer` y repositorios reales, comprobar el contexto e identidad persistente de las altas simple y de lista vacía, su edición y eliminación posteriores, y la relectura desde otro contexto. Si se confirma el riesgo, corregirlo sin inducir un reintento que duplique un alta ya guardada. Conservar datos previos, guardado atómico, rollback y trazas de OM-16. Sin cambios de esquema ni migraciones.
- iPhone: crear un gasto y una lista de prueba, editar ambos, cerrar y reabrir, comprobar las modificaciones, eliminar y confirmar que no quedan residuos.

## OM-17 | P1 | LISTA | OM-16 | Localizar y corregir dimensiones inválidas en SwiftUI

Se observaron cuatro avisos `Invalid frame dimension (negative or non-finite)` en el simulador. Uno apareció tras la carga inicial y tres tras mensajes del teclado. Aislar el recorrido y la vista responsable antes de atribuir la causa al foco o al teclado.
- Aceptación: documentar el disparador y el cálculo afectado. Si el origen está en OMONI, corregirlo y cubrir con pruebas los límites que produzcan dimensiones negativas o no finitas. Si no se reproduce, registrar qué se comprobó y qué evidencia falta.
- Validación: repetir arranque, apertura y cierre del formulario y cambios de foco. Verificar que el recorrido corregido no emite el aviso ni recorta contenido.

## OM-18 | P2 | LISTA | OM-16 | Auditar conflictos de teclado y foco en los formularios

Investigar los 16 conflictos entre `accessoryView.bottom` e `inputView.top` y los tres avisos de sesión de `RTIInputSystemClient`. Comparar simulador e iPhone físico con los mismos pasos. Revisar foco, accesorios y presentación del formulario.
- Aceptación: registrar dispositivos, versiones y pasos reproducibles. Corregir solo conflictos atribuibles a OMONI. Si el origen es UIKit, documentar la evidencia y el impacto sin ocultar avisos ni alterar restricciones internas.
- Validación: alternar entre importe y concepto, ocultar el teclado, guardar, cancelar y volver a abrir. Comprobar que el foco responde, los controles siguen accesibles y no se pierde texto durante la edición.

## OM-05 | P1 | LISTA | OM-04,OM-17,OM-18,OM-19 | Cerrar el sprint de integridad

Revisión de Dennis. Repetir los recorridos en iPhone y comprobar las trazas en Xcode. Anotar aquí los resultados, las referencias de integración y las incidencias pendientes. Si falla alguno, reabrirlo antes de avanzar. Sin PR de producto adicional.
