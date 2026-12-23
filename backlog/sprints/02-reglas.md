# 02 · Reglas de registro

## OM-06 | P1 | LISTA | OM-05 | Acordar qué significa cero

Comparar SDItem.validate, isValid, applyEdits, updateAmount y CreateItemUseCaseTests. Documentar la matriz vacío, cero, negativo y positivo para alta y edición simple y desglosada.
- Aceptación: Dennis confirma qué casos admitir. Preservar el test de cero y el comportamiento actual hasta decidir.
- iPhone: comparar vacío y cero al crear y editar.

## OM-07 | P1 | LISTA | OM-06 | Unificar la validación del importe

Aplicar la matriz aprobada con una regla compartida de dominio. Mantener el tipo persistido.
- Aceptación: tests de todos los casos de OM-06 y regresión de edición sin cambios parciales.
- iPhone: repetir la matriz y revisar mensajes.

## OM-08 | P1 | LISTA | OM-07 | Centralizar la interpretación decimal

Revisar priceAsDecimal, isPriceValid y el pegado de importes. Compartir la interpretación con el editor de artículos. Distinguir vacío de inválido y no convertir texto ambiguo en cero.
- Aceptación: pruebas con coma, punto, espacios, separadores ambiguos, sufijos inválidos y formato regional explícito. Mantener Decimal hasta la frontera de almacenamiento.
- iPhone: pegar 12,50 y 12.50 y verificar importe y total tras reabrir.

## OM-09 | P1 | LISTA | OM-08 | Extraer la regla de pago inicial

Mover la decisión de fecha futura de AddItemListViewModel a una regla comprobable con fecha de referencia y calendario inyectables. Mantener la edición independiente.
- Aceptación: ayer y hoy pagados, mañana pendiente, incluidos medianoche y cambio horario. Editar el concepto conserva el pago.
- iPhone: crear para hoy y mañana, alternar estado y editar.

## OM-10 | P1 | LISTA | OM-09 | Cerrar el sprint de reglas

Dennis verifica alta, edición y totales en ambos formatos. Registrar resultados y decisiones aquí. Reabrir cualquier regresión antes del siguiente sprint.
