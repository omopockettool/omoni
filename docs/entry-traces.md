# Comprobar un alta en Xcode

## Prueba en iPhone con datos ficticios

1. Ejecuta el esquema Omoni en Debug con el iPhone conectado. Abre el área de depuración de Xcode (⇧⌘Y) y muestra la consola. Activa los mensajes de nivel Debug y los metadatos **Subsystem** y **Category**.
2. En la barra de filtros, elige el subsistema `Omoni`. Crea un gasto simple de prueba y después una lista vacía. Para aislar cada etapa, filtra por la categoría `Entry.Creation` o `Entry.Persistence`. Quita el filtro de categoría para comprobar la secuencia completa.
3. Comprueba en la app que aparecen un gasto y una lista vacía. Para compartir el resultado, copia solo la categoría y el mensaje de estas dos altas, en orden. Omite las demás líneas, las rutas locales, los identificadores y las capturas de la consola completa.

## Secuencia esperada en Debug

| Categoría | Gasto simple | Lista vacía |
|---|---|---|
| Entry.Creation | `single started` | `emptyList started` |
| Entry.Persistence | `single saveAttempt` | `emptyList saveAttempt` |
| Entry.Persistence | `single saved` | `emptyList saved` |

Cada alta correcta termina con un solo `saved`, después de que SwiftData confirme el guardado. Para aislar un problema, reproduce una operación cada vez. Las trazas no incluyen identificadores de correlación.

- `validationFailed` termina el alta antes de llamar al repositorio.
- `preSaveFailed` indica un fallo de preparación. Una referencia inexistente no deja cambios que revertir. Si la escritura ya estaba preparada, aparece también `rolledBack`.
- `saveAttempt` seguido de `rolledBack` indica que SwiftData no pudo guardar. No debe aparecer `saved` en ese intento.

La prueba `testFailureBeforeSaveLeavesNoEntryAndRetrySavesExactlyOne` inyecta el fallo antes de guardar en un contenedor en memoria. Comprueba que se revierte la operación y que el reintento persiste una sola entrada. No hace falta provocar fallos en el iPhone.

En Release estas categorías solo emiten `preSaveFailed` y `rolledBack` como errores. Los mensajes se construyen exclusivamente con etiquetas fijas.

[Guía de Apple sobre filtros y metadatos de la consola](https://developer.apple.com/videos/play/wwdc2023/10226/?time=44)
