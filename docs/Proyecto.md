# Proyecto Salón

## Constitución

### Problemas del dueño (enunciado)
El dueño de una cadena de tres salones de peluquería y belleza (Centro y Norte en Zúrich, uno en Ginebra; unas quince personas) describe:
1. Citas cruzadas: a un especialista le dan dos clientes a la misma hora, o una cita que no cabe en su jornada; el cliente espera y a veces no vuelve.
2. Inasistencias: los clientes olvidan sus citas y esa hora se paga sin atender; no se distingue si canceló el cliente o el salón.
3. No se sabe quién trabaja cada día: se dan citas con personal de vacaciones, en festivos de la sede o en sus descansos.
4. Cada sede es una isla: abrir o cerrar sedes y cambiar servicios no llega a tiempo al resto, y el dueño no ve ninguna sede desde fuera.
5. Se pierde la información del cliente: alergias, gustos e historial se van con la estilista que se retira.
6. No se sabe cuánto rinde el negocio: cancelaciones, citas por canal (teléfono o local) y horas atendidas frente a horas pagadas.
7. Nadie sabe quién cambió una cita.

### Actores
| Rol | Quién |
|---|---|
| Tiene el problema y paga (customer) | La cadena de salones, representada por su dueño |
| Opera el sistema | Estilistas, otros especialistas y administradores de sede |
| Recibe el servicio (client) | Los clientes del salón, que piden citas en el local o por teléfono |

### Glosario
| Término | Significado |
|---|---|
| Sede | Cada salón de la cadena, con su ciudad, servicios y personal. El dueño también les dice "agencias"; en el proyecto se usa solo "sede" |
| Especialista | Quien realiza un servicio (estilista, manicurista, etc.) |
| Cita | Un servicio, para un cliente, con un especialista, en una sede, fecha y hora |
| Canal | Cómo llegó la cita: presencial o telefónica |
| Cancelación | Del cliente o del salón; el dueño quiere distinguirlas |
| Ficha del cliente | Alergias, preferencias, contacto e historial de citas |

### Restricciones
- Tres sedes en dos ciudades (Zúrich y Ginebra).
- Sin pagos ni cobros por el sistema.
- Los clientes no usan el sistema: llaman o van al local.
- Consulta web y móvil, también desde fuera de la sede.

### Qué no hacer
- No inventar reglas que el dueño no dijo: se proponen como supuestos por confirmar.
- No cambiar escenarios aprobados sin explicar el impacto y esperar aprobación.
- No borrar archivos sin preguntar.

## Visión
*Aprobada el 2026-12-11.*

**Para** la cadena de salones de peluquería y belleza,\
**que necesita** no perder horas pagadas por citas cruzadas o inasistencias, saber quién trabaja cada día en cada sede, conservar la ficha de sus clientes y ver cuánto rinde cada sede y quién cambia cada cita,\
**AgendaTE es un** sistema de gestión de citas\
**que permite** ocupar cada hora pagada del personal con citas seguidas que sí se pueden atender.\
**A diferencia del** cuaderno de cada sede, donde se busca a mano un horario libre,\
**este sistema** revisa el horario y las citas de cada especialista antes de registrar o cambiar una cita.

| Necesidad | Problemas del dueño |
|---|---|
| No perder horas pagadas por citas cruzadas o inasistencias | 1, 2 |
| Saber quién trabaja cada día en cada sede | 3 |
| Conservar la ficha de sus clientes | 5 |
| Ver cuánto rinde cada sede y quién cambia cada cita | 4, 6, 7 |

## Objetivos del negocio

*Aprobados el 2026-12-11.*

1. **Registrar y mantener al día** las citas de cada sede, avisando al cliente y al especialista, **para no perder** horas pagadas por citas cruzadas o inasistencias.

2. **Organizar** las sedes, los servicios, los roles del personal y su horario, **para que** solo se den citas en horas en que alguien realmente trabaja y se sepa quién está en cada sede.

3. **Conservar** la ficha de cada cliente (alergias, gustos e historial), **para que** cualquier especialista de cualquier sede lo atienda conociendo sus alergias y gustos.

4. **Medir** las citas por canal, las cancelaciones, las horas atendidas frente a las pagadas y quién cambió cada cita en cada sede, **para que** el dueño vea cuánto rinde cada sede sin estar en ella.

| Necesidad de la visión | Problemas del dueño | Objetivo |
|---|---|---|
| No perder horas pagadas por citas cruzadas o inasistencias | 1, 2 | 1 |
| Saber quién trabaja cada día en cada sede | 3, 4 (sedes y servicios) | 2 |
| Conservar la ficha de sus clientes | 5 | 3 |
| Ver cuánto rinde cada sede y quién cambia cada cita | 4 (ver desde fuera), 6, 7 | 4 |

## Capacidades

*Aprobadas el 2026-12-11.*

1.1. Reserva de citas\
1.2. Cambios de citas\
1.3. Avisos de citas\
1.4. Agenda\
2.1. Sedes y servicios\
2.2. Personal y roles\
2.3. Horario del personal\
3.1. Ficha del cliente\
4.1. Reportes por sede\
4.2. Registro de cambios de citas

## Características

*Aprobadas el 2026-12-11. Las de 1.1 a 4.1 se renumeraron al fusionar capacidades; 4.2.1 y 4.2.2 son nuevas y esperan escenarios (fase 5).*

1.1.1. Verificar disponibilidad de un especialista\
1.1.2. Proponer horarios alternativos\
1.1.3. Consultar horarios libres de varios especialistas\
1.1.4. Registrar una cita\
1.1.5. Asignar un especialista disponible\
1.1.6. Evitar cruces de horario\
1.1.7. Emitir el comprobante de la cita

1.2.1. Reprogramar una cita\
1.2.2. Cancelar una cita\
1.2.3. Cambiar la duración de una cita\
1.2.4. Reasignar una cita a otro especialista

1.3.1. Notificar registros, cambios y cancelaciones\
1.3.2. Enviar recordatorio de cita

1.4.1. Consultar la agenda de un especialista\
1.4.2. Consultar las citas de un cliente\
1.4.3. Agregar notas a una cita

2.1.1. Crear una sede\
2.1.2. Cerrar una sede\
2.1.3. Buscar sedes por ciudad o cercanía\
2.1.4. Crear un servicio\
2.1.5. Modificar la duración de un servicio\
2.1.6. Eliminar un servicio\
2.1.7. Buscar servicios por tipo

2.2.1. Dar de alta a un especialista\
2.2.2. Dar de baja a un especialista\
2.2.3. Asignar los servicios que ofrece un especialista\
2.2.4. Asignar un rol al personal\
2.2.5. Restringir operaciones según el rol\
2.2.6. Limitar el acceso del personal a su sede

2.3.1. Definir la jornada de un especialista\
2.3.2. Programar los días laborables\
2.3.3. Declarar y quitar festivos\
2.3.4. Registrar ausencias de un especialista\
2.3.5. Crear un evento recurrente\
2.3.6. Eliminar un evento recurrente\
2.3.7. Ver quién está en turno y en qué sede

3.1.1. Registrar preferencias del cliente\
3.1.2. Consultar la ficha del cliente\
3.1.3. Consultar el historial de citas de un cliente

4.1.1. Generar el reporte de citas por rango de fechas\
4.1.2. Calcular la tasa de cancelación\
4.1.3. Calcular las horas programadas y atendidas\
4.1.4. Calcular la ocupación de un especialista

4.2.1. Registrar cada cambio de una cita (quién, cuándo y qué cambió)\
4.2.2. Consultar el historial de cambios de una cita

## Métricas de V&V

Medición al 2026-12-11, tras aprobar las capacidades. Umbrales por defecto de la skill `tutor-bdd-behave`; cambiarlos se anota en la bitácora. Una métrica bajo su umbral bloquea la puerta de su fase, salvo excepción escrita en la bitácora.

**Verificación (¿construimos bien el producto?)**

| # | Métrica | Valor | Umbral | Estado |
|---|---|---|---|---|
| V1 | Escenarios en verde | 525 / 525 (100 %) | 100 % | Cumple |
| V2 | Cobertura de características | 43 / 43 (100 %) | 100 % | Cumple |
| V3 | Características con ≥ 3 escenarios, feliz y rechazo o límite | 43 / 43 (100 %) | 100 % | Cumple |
| V4 | `Dado` autoverificados | 35 / 35 (100 %) | 100 % | Cumple |
| V5 | Steps sin uso o indefinidos | 0 (behave marca 3 por error: no cuenta los Antecedentes de una `Regla`) | 0 | Cumple |
| V6 | Cobertura de sentencias de `src/entidades.py` | 440 / 440 (100 %) | ≥ 95 % | Cumple |
| V7 | Puntaje de mutación | 126 / 126 (100 %): mutantes de frontera y de reglas, corridos con `python -B`; cuenta failed y error | ≥ 90 % | Cumple |
| V8 | Reglas con escenario | 35 / 36 (97 %): R11 "una cita = un solo servicio" no tiene escenario | 100 % | No cumple |

**Validación (¿construimos el producto correcto?)**

| # | Métrica | Valor | Umbral | Estado |
|---|---|---|---|---|
| A1 | Problemas del dueño cubiertos por características | 6 / 7 (86 %): el problema 7 solo guarda el último que cambió la cita | 100 % | No cumple (se cierra con la capacidad 4.2) |
| A2 | Necesidades de la visión con objetivo | 4 / 4 (100 %) | 100 % | Cumple |
| A3 | Características que se trazan a un problema del dueño | 43 / 43 (100 %) | 100 % | Cumple |
| A4 | Reglas confirmadas por el dueño | 6 / 36 (17 %): R7–R12; R1–R6 sin estado registrado | 100 % para entregar | No cumple |
| A5 | Supuestos abiertos | 30 reglas (R1–R6 sin estado, R13–R36) y 9 supuestos listados abajo | 0 para entregar | No cumple |
| A6 | Objetivos con indicador medible | 0 / 4 | 100 % para entregar | No cumple |
| A7 | Fases aprobadas con `APROBADO: <fase>` | 4 / 4 (constitución, visión, objetivos, capacidades) | 100 % | Cumple |
| A8 | Cambios a artefactos ya aprobados | 0 desde que rige el protocolo de puertas | Informativo | — |

Lectura: la verificación está casi completa, pero la validación no. Los tests prueban bien unas reglas que el dueño en su mayoría todavía no confirmó.

## Criterios de calidad

Cada criterio se evalúa como **Cumple**, **Parcial** o **No cumple**. Medición al 2026-12-11, tras fusionar las capacidades (9 features con 14 reglas, 525 casos y 4077 pasos, todos en verde); los criterios 1 y 2 se reevalúan al completar la capacidad 4.2 (`python -m behave`); la matriz sale de `python tools/trazabilidad.py --check`.

### Especificación y trazabilidad
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Cadena Visión → Objetivo → Capacidad → Característica con IDs estables | Parcial | 4 objetivos, 10 capacidades, 43 características; la capacidad 4.2 aún no tiene características |
| 2 | Todo escenario etiquetado (`@objetivo-N @capacidad-N.M @N.M.K`) y matriz generada sin huecos | Parcial | `--check` solo marca la capacidad 4.2 sin archivo `.feature`; `docs/Trazabilidad.md` |
| 3 | Cada característica con al menos 3 escenarios | Cumple | Mínimo 5 (4.1.4) |
| 4 | Cada característica con caso feliz y caso de rechazo o límite | Cumple | Verificado por característica con un script y revisión manual de los casos dudosos: las 43 tienen caso feliz y caso de rechazo o límite |
| 5 | Valores frontera con `Esquema del escenario` | Cumple | Duración, jornada, plazo de 24 h, recordatorios, radio de sedes, ausencias |
| 6 | Datos y mensajes concretos (literales, no "un monto") | Cumple | Mensajes de notificación y motivos de rechazo exactos |
| 7 | Objetivos con indicador medible | No cumple | Los objetivos no tienen meta (por ejemplo, % de inasistencias o tiempo de reserva) |
| 8 | Reglas de negocio escritas y confirmadas por el cliente | Parcial | R1–R36 documentadas en `src/entidades.py`; R7–R12 confirmadas, R13–R36 por confirmar |

### Verificación dentro de los pasos
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 9 | Los pasos de preparación (`Dado`) se autoverifican con `assert` | Cumple | 35 de 35, todos con `assert` directo |
| 10 | Los pasos de resultado verifican el efecto observable (agenda, estado, notificaciones), no solo el retorno | Cumple | Los escenarios que antes terminaban solo en "la operación es aceptada" ahora comprueban el efecto (jornada, días laborables, festivo, ausencias, eventos, sede cerrada, servicio eliminado, baja, servicios del especialista); solo los de permisos de la regla "Roles y permisos" (2.2) terminan en "aceptada", porque ahí aceptar es el efecto |
| 11 | Escenarios independientes (mundo nuevo por escenario) | Cumple | `before_scenario` reinicia todo el contexto |
| 12 | Las pruebas detectan errores (mutación) | Cumple | 126 de 126 mutantes caídos (2026-12-11, tras fusionar las capacidades); ver métrica V7

### Código y mantenimiento
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 13 | Pasos al estilo del ATM (`@step`, `step_impl`, tipado, docstring) y sin comentarios innecesarios | Cumple | 177 pasos, un archivo por feature con su mismo nombre, sin pasos sin uso ni comentarios |
| 14 | Sin duplicación entre features | Parcial | Los 17 `.feature` repiten su `Antecedentes` (sede, servicios, especialistas) |
| 15 | Ejecución reproducible | Parcial | Sin `requirements.txt` ni integración continua; se ejecutó con el entorno del ATM |

### Alcance de la verificación
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 16 | Se verifica contra el sistema real (base de datos, API o interfaz) | No cumple | Todo corre sobre el modelo en memoria de `src/entidades.py` |
| 17 | Requisitos no funcionales de la visión (24/7, tiempo real, reservas simultáneas) | No cumple | No hay pruebas de concurrencia, disponibilidad ni rendimiento |

**Resumen:** 9 cumplen, 5 son parciales y 3 no cumplen. Con 1 punto por "Cumple" y medio por "Parcial" son 11.5 de 17 (68 %).

### Cómo cerrar las brechas
1. Escribir las características y escenarios de la capacidad 4.2, registro de cambios de citas (criterios 1 y 2).
2. Confirmar R13–R36 con el cliente (criterio 8).
3. Definir indicadores para cada objetivo (criterio 7).
4. Mover el `Antecedentes` común a un paso único o a `environment.py` (criterio 14).
5. Crear `requirements.txt` y un flujo de integración continua que ejecute `behave` y `trazabilidad.py --check` (criterio 15).
6. Reservas simultáneas, 24/7 y la verificación contra un sistema real dependen de tener una implementación; hoy no existe (criterios 16 y 17).

## Supuestos adoptados (por confirmar)
Las preguntas abiertas se resolvieron con supuestos que viven como reglas R1 a R36 en `src/entidades.py` y como comentarios en cada `.feature`:
- Plazo para reprogramar, cancelar a pedido del cliente o cambiar la duración: 24 horas de anticipación (exactamente 24 h sí se permite). Si el salón cancela, no rige el plazo.
- Toda modificación registra quién la hizo; las notas de una cita las puede agregar cualquier persona del personal (máximo 200 caracteres) y el cliente no las ve.
- Recordatorio: 24 horas antes, solo al cliente, por correo, una vez por cita.
- Una cita equivale a un solo servicio; la reserva se confirma de inmediato.
- No hay pagos ni depósitos (fuera de alcance de esta versión).
- Roles por sede: administrador (10 operaciones) y estilista (5: registrar y modificar citas, consultar agenda y disponibilidad, agregar notas); no hay rol de recepcionista; cada persona pertenece a una sede y no puede operar en otra; una sede no puede quedarse sin administrador.
- Una sede cerrada no acepta citas ni aparece en el mapa; las preferencias del cliente registran quién las cargó y el contacto debe ser un correo válido.
- Los reportes cuentan las citas por canal (presencial, telefónica) y separan las cancelaciones del cliente y las del salón.
- Contexto geográfico: ciudades de ejemplo Zúrich y Ginebra; sin moneda, porque aún no hay precios.

## Pendientes
- Consultar los cambios de citas de una sede por rango de fechas (problema 7; queda fuera de la capacidad 4.2 por decisión del usuario, 2026-12-11).
- Reorientar de arriba hacia abajo: la visión, los objetivos, las capacidades y las características ya están dirigidos al personal, que registra las citas de los clientes. Los seis objetivos están rehechos (17 features, 525 casos, todos en verde) y `tools/trazabilidad.py --check` no reporta huecos.

| Objetivo | Estado de los `.feature` | Casos |
|---|---|---|
| 1. Registrar citas con disponibilidad real | Rehecho: `1.1_consulta_de_disponibilidad` y `1.2_registro_de_citas` | 73 |
| 2. Mantener la agenda al día | Rehecho: `2.1_modificacion_de_citas`, `2.2_notificaciones_y_recordatorios` y `2.3_consulta_de_la_agenda` | 100 |
| 3. Planificar el calendario laboral | Rehecho: `3.1_jornada_y_dias_laborables`, `3.2_festivos_y_ausencias` y `3.3_descansos_y_eventos_recurrentes` | 106 |
| 4. Administrar sedes, servicios y personal | Rehecho: `4.1_gestion_de_sedes`, `4.2_catalogo_de_servicios`, `4.3_gestion_del_personal` y `4.4_roles_y_permisos` | 150 |
| 5. Conservar al cliente | Rehecho: `5.1_ficha_y_preferencias_del_cliente` y `5.2_historial_de_citas` | 44 |
| 6. Controlar la operación | Rehecho: `6.1_reporte_de_citas`, `6.2_horas_trabajadas_del_personal` y `6.3_ubicacion_del_personal` | 52 |

Los `.feature` de la versión orientada al cliente que ya fueron reemplazados están en `archivo/v1_orientada_al_cliente/`.
- Varios servicios en una misma cita.
- Pagos, depósitos y política de penalidad por cancelación tardía o inasistencia.
- Aplicar los roles (administrador y estilista) a las operaciones sobre citas: hoy `Cadena.autorizar` los verifica por separado y solo las operaciones de administración exigen el rol.
