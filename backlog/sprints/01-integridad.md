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

## OM-16 | P0 | HECHA | OM-02 | Mostrar en Xcode cómo se guarda un gasto

Integrada en develop mediante [PR #42](https://github.com/omopockettool/omoni/pull/42) ([9f12e94](https://github.com/omopockettool/omoni/commit/9f12e942d9445b3a53fdc6c8a420658b3c10b206)). Dennis aceptó la validación en simulador el 21/12/2026 sin exigir iPhone físico para esta ficha. Trazas de creación y guardado correctas, persistencia tras recompilar y revisión Codex sin hallazgos. Las trazas de edición y eliminación quedan fuera del alcance.

Reutilizar Logger con el subsistema Omoni y categorías de alta y persistencia. En Debug registrar inicio, intento de guardado y resultado de altas simples y listas vacías. Diferenciar validación fallida, fallo previo al guardado y rollback. En Release limitarse a errores relevantes sin datos personales.
- Aceptación: emitir éxito solo después de guardar. Con el fallo inyectado de OM-02 comprobar rollback sin éxito y un único éxito al reintentar. No registrar conceptos, importes, identificadores, datos de pago ni errores sin filtrar. Mantener intactos el flujo y el esquema.
- Xcode: documentar cómo abrir la consola, filtrar por categoría y compartir una traza de prueba. Verificar un alta simple y una lista vacía con datos ficticios.

## OM-03 | P0 | HECHA | OM-16 | Impedir referencias de otro grupo

Integrada por Dennis en develop mediante [PR #47](https://github.com/omopockettool/omoni/pull/47) ([672e59b](https://github.com/omopockettool/omoni/commit/672e59b3eeb513ab23888a3f63be6b5337fab6d1)). [CI](https://github.com/omopockettool/omoni/actions/runs/50996847935) correcta con 86 pruebas. Sin grupo de destino solo se admiten referencias omitidas o sin grupo. Sin constancia de prueba física ni de revisión automática en esa PR.

Revisar DefaultItemListRepository y CreateRepositoryIntegrityTests. Validar en las dos rutas de alta que categoría y método seleccionados pertenecen al grupo indicado. Mantener las relaciones opcionales admitidas y documentar el caso de grupo ausente.
- Aceptación: con grupos A y B, rechazar por separado categoría B y método B para A sin residuos. Aceptar referencias válidas y opcionales. No modificar backups.
- iPhone: cambiar de grupo durante el alta y comprobar que las opciones y el registro final pertenecen al destino.

## OM-04 | P1 | HECHA | OM-03 | Evitar el doble envío del formulario

Integrada por Dennis en develop mediante [PR #49](https://github.com/omopockettool/omoni/pull/49) ([0ff0287](https://github.com/omopockettool/omoni/commit/0ff02870b5c248fb482a2289611f32491a6cf3c8)). Cada formulario admite un envío en curso, permite reintentar tras un fallo y queda bloqueado tras el éxito hasta el cierre. Cuatro pruebas con SwiftData cubren pulsaciones solapadas, lista vacía, reintento y compra idéntica en otro formulario. [CI](https://github.com/omopockettool/omoni/actions/runs/51271785152) correcta y [Codex Code Review](https://github.com/omopockettool/omoni/pull/49#issuecomment-7983159977) sin hallazgos en `52f963a`. Dennis validó en simulador altas, pulsaciones repetidas y creación de lista vacía con artículos posteriores. La validación en iPhone físico sigue pendiente para el checkpoint de producción.

Revisar los disparadores de AddItemListView y el estado de AddItemListViewModel. Serializar el envío antes del primer await y liberar el bloqueo también al fallar. No deduplicar por importe o descripción.
- Aceptación: dos envíos solapados solo producen un alta. Se puede reintentar tras un error y registrar dos compras iguales deliberadamente. Cubrir la regla fuera de la vista.
- iPhone: pulsar guardar dos veces rápidamente, verificar una entrada y repetir la compra en un formulario nuevo.

## OM-19 | P1 | REVISION | OM-02 | Auditar la identidad de modelos entre contextos SwiftData

[Cambios de codex/OM-19](https://github.com/omopockettool/omoni/compare/develop...codex/OM-19) sobre [570f5da](https://github.com/omopockettool/omoni/commit/570f5da1cbd87c08488553f44fef4cf4d224c483). Dos pruebas de ciclo completo en [ItemListContextIdentityTests](../../OmoniTests/Data/Repositories/ItemListContextIdentityTests.swift). Pendientes de CI, revisión e iPhone al abrir la PR.

**Resultado de la investigación.** En [saveList](../../Omoni/Data/Repositories/DefaultItemListRepository.swift), el escritor aislado comparte contenedor con el llamador. Tras `writer.save()` se usa el [identificador persistente asignado al guardar](https://developer.apple.com/documentation/swiftdata/modelcontext/insert%28_%3A%29) para obtener la lista en el contexto del llamador. [model(for:)](https://developer.apple.com/documentation/swiftdata/modelcontext/model%28for%3A%29) devuelve un modelo incluso si el contexto aún desconoce el identificador. Solo un fallo del cast a `SDItemList` activa `?? itemList`. No se ha identificado una ruta normal que produzca ese tipo incompatible con el ID recién guardado. Tampoco basta el cast para demostrar que la fila existe.

Si se alcanzara esa rama, la instancia del escritor podría quedar fuera del contexto que guarda las ediciones. El borrado vuelve a buscar por UUID. Las pruebas editan directamente el resultado de cada alta con autoguardado desactivado, contrastan la identidad y los datos mediante lecturas independientes y verifican el borrado en cascada y la conservación de registros previos. No fuerzan un ID de otro tipo ni prueban todos los fallos posibles del almacén. Se conserva el código de producción mientras no se reproduzca el problema. Lanzar un error de alta después del guardado podría provocar un reintento duplicado.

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

## OM-20 | P2 | LISTA | OM-04,OM-19 | Validar la PR histórica de estado del formulario

Trabajo previo de Dennis en [PR #36](https://github.com/omopockettool/omoni/pull/36), rama `fix/create-edit-new`, commit [4d61cd1](https://github.com/omopockettool/omoni/commit/4d61cd1876fa46ce0fd3ba17d0a057c2e2a5487b). A 21/12/2026 sigue abierta y no integrada. [CI histórica](https://github.com/omopockettool/omoni/actions/runs/43978358108): SwiftLint, Build y Unit Tests correctos. Propone 1.0.1 (build de la app 5) y modifica el changelog. No es una PR de mantenimiento activa; su turno empieza al seleccionar esta ficha.

- Contrastar el diff con develop actualizado y con OM-04. Revisar la identidad y el ciclo de vida del formulario de Dashboard al alternar creación y edición. Distinguir cambios ya presentes, obsoletos y todavía necesarios. No modificar la rama original ni arrastrar sus cambios de versión.
- Aceptación: verificar que crear tras editar no hereda estado de otra entrada y que editar refresca la entrada correcta sin duplicar registros. Si hace falta recuperar código, hacerlo en la rama propia de la ficha con cobertura de regresión y CI actual. Si no hace falta, documentar evidencia y proponer a Dennis cerrar o conservar la PR original. Auditar el impacto en CHANGELOG.md, MARKETING_VERSION y CURRENT_PROJECT_VERSION sin modificarlos; la versión final requiere decisión de Dennis.
- iPhone: crear un gasto de prueba, editar otro, volver a crear y comprobar que el formulario está limpio y que el gasto editado refleja los cambios al reabrir la app.

## OM-21 | P2 | LISTA | OM-20 | Validar la PR histórica del mes seleccionado en Dashboard

Trabajo previo de Dennis en [PR #37](https://github.com/omopockettool/omoni/pull/37), rama `feature/selected-month`, commit [485c0e1](https://github.com/omopockettool/omoni/commit/485c0e12d0d0ba56cb8740e73bf284efe53debc1). A 21/12/2026 sigue abierta y no integrada. [CI histórica](https://github.com/omopockettool/omoni/actions/runs/43978542638): Build y Unit Tests correctos; SwiftLint falló. Propone 1.0.2 (build de la app 6) e incluye entradas de changelog 1.0.1 y 1.0.2, pero no contiene el commit de PR #36. No es una PR de mantenimiento activa.

- Comparar con develop y el resultado de OM-20. Verificar que la pestaña del mes refleja el filtro seleccionado, revisar la separación entre View y ViewModel y diagnosticar el fallo histórico de SwiftLint. Evitar duplicar los cambios de la otra PR.
- Aceptación: verificar estado y etiqueta para mes actual y meses distintos, incluida la transición al mes actual; añadir pruebas de regresión si se recupera código en la rama propia de la ficha. Dejar CI actual satisfactoria para cualquier cambio y proponer a Dennis el destino de la PR original. Revisar coherencia y duplicidades del changelog y versiones Xcode, About OMO y metadatos de backup si procede; sin cambios de versión ni publicación de releases durante la auditoría.
- iPhone: seleccionar un mes anterior, comprobar etiqueta y gastos mostrados, volver al actual y verificar que ambos se actualizan de forma coherente.

## OM-05 | P1 | LISTA | OM-04,OM-17,OM-18,OM-19,OM-20,OM-21 | Cerrar el sprint de integridad

Revisión de Dennis. Repetir los recorridos en iPhone y comprobar las trazas en Xcode. Anotar aquí los resultados, las referencias de integración y las incidencias pendientes. Si falla alguno, reabrirlo antes de avanzar. Sin PR de producto adicional.
