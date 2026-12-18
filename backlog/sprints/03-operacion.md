# 03 · Operación y mantenimiento

## OM-11 | P1 | LISTA | OM-10 | Auditar la CI real

Consultar una ejecución de pr-checks.yml para develop. Comparar SHA, checks, duración y artefactos con .github/README.md. Consultar protección de rama si hay acceso. Sin cambiar permisos.
- Aceptación: enlaces y resultados verificables o bloqueo explícito. Dennis comprueba la misma ejecución en GitHub.

## OM-12 | P1 | LISTA | OM-11 | Corregir el filtro de SwiftLint

Revisar git diff del workflow para archivos eliminados, renombrados y rutas con espacios.
- Aceptación: probar alta, cambio, renombrado, eliminación y PR sin Swift en un entorno de prueba. Solo se pasan rutas existentes y se distingue omitido de ejecutado. Revisar el resumen de Actions.

## OM-13 | P2 | LISTA | OM-12 | Vigilar límites de arquitectura

Añadir un chequeo local acotado a Omoni/Presentation para acceso directo a ModelContext, creación de repositorios e imports CoreData. Separar hallazgos heredados de regresiones.
- Aceptación: ejemplos positivos y negativos, @Query permitido, sin inspeccionar documentación o DerivedData. Dennis revisa la salida.

## OM-14 | P2 | LISTA | OM-13 | Probar el relevo entre agentes

Simular con datos ficticios una tarea pendiente, una PR con CI fallida, otra en revisión y una integrada. Validar el selector y el procedimiento compartido por Codex y Claude.
- Aceptación: ambos reciben las mismas instrucciones, una sola tarea activa, evidencia por SHA y ningún segundo intento de publicación. Revisar los informes sin publicar.

## OM-15 | P2 | LISTA | OM-14 | Cerrar y extraer la plantilla

Dennis revisa tiempo real de revisión, tareas reabiertas y bloqueos. Ensayar el selector y el informe en una carpeta temporal con una ficha de otra Pocket Tool.
- Aceptación: documentar los ajustes necesarios y comprobar que la plantilla no arrastra nombres, credenciales ni datos de OMONI.
