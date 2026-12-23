# OMONI · Base técnica

Objetivo del primer ciclo: que un alta se guarde completa, en el grupo correcto y con un importe coherente. Quedan fuera las nuevas funciones, las migraciones, la ejecución de releases y el marketing. El [plan de checkpoints de producción](releases.md) permite identificar oportunidades de publicación incremental sin convertirlas en fechas límite ni conceder permisos de release.

| Orden | Sprint | Resultado esperado |
|---|---|---|
| 1 | [Integridad del alta](sprints/01-integridad.md) | Una entrada simple completa o ninguna |
| 2 | [Reglas de registro](sprints/02-reglas.md) | Reglas verificables fuera de SwiftUI |
| 3 | [Operación y mantenimiento](sprints/03-operacion.md) | CI comprobable, límites de arquitectura y preparación para otros puntos de entrada |

La previsión es de once, cinco y seis sesiones de revisión de 30 minutos para los sprints 1, 2 y 3 respectivamente. Es una previsión de dedicación de Dennis, no un plazo para el agente. Reservar la última para cerrar incidencias. Si una revisión supera el tiempo, continuar al día siguiente con la misma tarea. No acumular PR.

## Uso diario

Desde la raíz, ejecutar `python3 scripts/backlog.py`. Lee las fichas sin modificar archivos. El primer sprint sin cerrar es el activo. Primero se retoma la única tarea abierta, incluso si espera revisión o está bloqueada. Después se elige por prioridad P0, P1, P2 y orden de ficha entre las tareas con dependencias terminadas. Si no queda ninguna, parar. Una PR abierta en GitHub tiene precedencia sobre la copia local. Seguir el [procedimiento](operacion.md).

- **5 min** Leer el informe y verificar rama, alcance y CI del último cambio.
- **15 min** Probar el recorrido indicado en la ficha con datos de prueba en iPhone.
- **5 min** Revisar el diff y los casos límite.
- **5 min** Integrar personalmente o responder en el chat con lo esperado y lo observado.

## Estado y traspaso

La cabecera de cada ficha sigue el formato `## ID | prioridad | estado | dependencias | título`. Separar dependencias por comas o usar un guion. Estados: LISTA, EN_CURSO, REVISION, BLOQUEADA, HECHA. En el cuerpo añadir el enlace de PR o ruta del trabajo local, último resultado y siguiente paso cuando haya avances. Sin datos personales. Conservar los ID.

HECHA requiere aceptación de Dennis e integración en develop. Registrar el cierre en la siguiente actualización del tablero con referencia al merge. Si la PR se cerró sin integrar, pedir decisión. No abrir una PR solo para mover estados. Para sesiones locales sin publicación, mantener el traspaso junto al cambio y comunicar la ruta por chat.

Para reutilizar este sistema, copiar el selector y sus pruebas, las cabeceras de sprint y la plantilla de informe. Sustituir fichas, rama, comprobaciones, reglas de persistencia y prueba manual por las del nuevo proyecto.
