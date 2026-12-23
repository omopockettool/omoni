# OMONI · Checkpoints de producción

Plan de calidad REL-01. En OMO priorizamos la excelencia, la estabilidad y la protección de los datos sobre la velocidad. Los checkpoints son oportunidades de revisión y publicación, nunca plazos ni compromisos de release. Se puede aplazar o agrupar una entrega sin acelerar el trabajo.

## Referencia inicial

Dennis confirma el 21/12/2026 que la versión subida a App Store Connect es **1.0.0 (build 4)** y que develop es la referencia válida de producto. Los ajustes del target de la app en develop coinciden. El estado de distribución en App Store y el SHA exacto de aquella compilación no se han verificado independientemente; confirmar ambos con Dennis antes de preparar la candidata y registrar su evidencia cuando esté disponible.

A esa fecha, main conserva 2.21.0 (build 10) y diverge de develop (171 commits propios de develop y 4 de main). Dennis considera que [PR #16](https://github.com/omopockettool/omoni/pull/16) de develop a main no es la vía adecuada. No usar main ni esa PR como base de versionado o destino automático de publicación. Resolver la política de ramas aparte, con Dennis, preservando el historial y cualquier cambio útil. No cerrar la PR, resetear, forzar push ni integrar ramas desde este plan.

La [ejecución histórica de CI de PR #16](https://github.com/omopockettool/omoni/actions/runs/50892651245) pasó Build y Unit Tests, pero falló SwiftLint en el diff de esa PR. Es evidencia a considerar en la auditoría de CI (OM-11), no un diagnóstico de la futura candidata ni una obligación de integrar PR #16.

## Checkpoints

| ID | Punto de revisión | Fichas necesarias (HECHA e integradas) | Alcance de validación |
|---|---|---|---|
| CP-01 | Integridad del alta | OM-01, OM-02, OM-16, OM-03, OM-04, OM-19 | Guardado atómico, grupo correcto, referencias válidas, ausencia de duplicados, identidad de SwiftData, persistencia y trazas. Primera oportunidad de publicación, sin esperar al cierre de todo el sprint. |
| CP-02 | Estabilidad de presentación | CP-01 como revisión de alcance (no exige publicarla); OM-17, OM-18, OM-20, OM-21 y cierre OM-05 | Dimensiones, teclado, foco, ciclos de crear/editar y mes seleccionado. Trabajo previo de PR #36 y #37 recuperado solo cuando proceda. |
| CP-03 | Reglas de registro | OM-10 (incluye OM-06 a OM-09 y los cierres previos) | Importes, decimales, estados de pago inicial y totales en alta y edición. |
| CP-04 | Madurez técnica | OM-15 (incluye OM-11 a OM-14, OM-22 y los cierres previos) | CI, filtro de SwiftLint, límites de arquitectura, continuidad y auditoría de preparación para otros puntos de entrada (OM-22). No exige implementar voz. Si no hay cambio de producto que justifique release, cerrar sin publicar. |

Estado inicial: los cuatro checkpoints están pendientes. El cumplimiento de sus fichas habilita una revisión, no declara una candidata apta. Las revisiones son acumulativas respecto a la última versión distribuida, aunque se hayan omitido publicaciones intermedias.

## Condiciones para preparar y publicar una candidata

- Identificar la última versión distribuida y su build, y acotar el diff completo desde su código de origen. Si falta el SHA de origen, explicitar qué evidencia de equivalencia existe y resolver la incertidumbre con Dennis; no inferirlo de main.
- Congelar como referencia el SHA exacto de develop elegido para la candidata. Registrar PR integradas, cambios heredados, incidencias abiertas y riesgos; no arrastrar cambios posteriores sin revisar de nuevo. Si una tarea está aceptada pero el tablero aún no refleja su merge, reconciliar según operacion.md.
- Comprobar GitHub Actions y Codex Code Review para los cambios realmente incluidos. Verificar Build, Unit Tests y SwiftLint con cobertura efectiva y evidencia del SHA pertinente; una ejecución histórica o un lint omitido no demuestra que la candidata esté validada. Si CI o revisión no se pueden verificar, advertirlo y no declarar lista la candidata.
- Valorar deuda conocida: cualquier posible pérdida de datos, corrupción, regresión funcional crítica o fallo relevante no resuelto bloquea la recomendación. Dennis decide sobre deuda no bloqueante documentada, con impacto y seguimiento. No ocultar avisos ni reducir la cobertura para aprobar.
- Dennis confirma si procede `fix`, `minor` o `major` según la política [release-versioning](../.codex-skill-staging/omoni-session/references/release-versioning.md). Durante el mantenimiento, registrar cambios relevantes en Unreleased. Solo con autorización separada se consolida esa sección en una versión de release y se cambia la versión en Xcode, se comprueba el identificador de aplicación, el build incremental y la identidad en About OMO y backups. No reservar números automáticamente ni copiar los de PR #36 y #37.
- Dennis prepara y valida la compilación real de distribución mediante TestFlight, en iPhone físico y con datos ficticios o copias de prueba. Verificar lanzamiento, creación, edición, eliminación, totales y reapertura según el alcance. Probar **actualización sobre la versión distribuida sin desinstalar**, comprobar que grupos, listas, artículos, relaciones y totales se conservan; exportar un backup previo y comprobar restauración en un entorno de prueba separado. No tocar los datos reales como prueba ni ejecutar migraciones desde este plan.
- Documentar el resultado y preparar un plan de respuesta a regresiones (conservar artefactos, respaldos de prueba y referencias, detener despliegue si procede, valorar corrección hacia delante). No confiar en que revertir Git o reinstalar una versión anterior restaure automáticamente datos del dispositivo.
- Dennis decide si publica, aplaza, agrupa con otro checkpoint o descarta la candidata. Solo Dennis autoriza y ejecuta la publicación; el plan no concede permisos de release, cambios de versión, migración, merge ni cambios de ramas.

La validación puede repartirse entre tantas revisiones de 30 minutos como haga falta. Antes de publicar, ninguna comprobación necesaria debe quedar pendiente. Después de publicar, Dennis confirma que la versión y build son los realmente distribuidos, revisa regresiones y registra incidencias sin datos personales.

## Registro de revisión y decisión

En una actualización documental autorizada, conservar una entrada por revisión (si se aplaza la publicación, anotar cuándo y por qué, sin imponer fecha):

- Checkpoint, fecha, fichas y referencias de integración.
- Versión/build distribuida de origen, SHA de origen (o evidencia pendiente) y SHA de candidata.
- CI, revisión, riesgos y deuda pendiente, con enlaces y resultados reales.
- iPhone, versión de iOS, actualización, persistencia, backup/restore y prueba TestFlight: evidencias y omisiones.
- Versión/build propuesta (solo tras decisión de categoría), resultado de la comprobación de metadatos.
- Decisión de Dennis: pendiente, publicar, aplazar, agrupar, descartar o cerrar sin publicación; fecha y referencia a la publicación si ocurre.
- Seguimiento y respuesta prevista ante incidencias.

## Uso en mantenimiento diario

Revisar este plan junto con el selector y reconciliar las fichas antes de evaluar checkpoints. Si se alcanza uno, incluir su ID y alcance en el informe y distinguir «fichas completas, revisión pendiente» de «candidata validada». Señalar la única decisión que se necesita de Dennis y la evidencia que falta. No abrir una PR de release, cambiar versión, publicar, ni alterar el orden del selector por alcanzarlo. Dennis decide si congelar la candidata o continuar con mantenimiento; si se aplaza, no insistir cada día salvo que cambie la evidencia o se alcance otro checkpoint.

No hay fechas objetivo de publicación: la calidad determina el momento.
