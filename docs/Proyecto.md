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

### Supuestos por confirmar con el dueño
- Canal de entrega de comprobantes y recordatorios al cliente (SMS, correo, WhatsApp o aviso manual en recepción), dado que los clientes no interactúan con el sistema.
- Plazo objetivo y línea base actual para la meta del 5% en horas pagadas perdidas, así como las metas numéricas y plazos para retención de clientes, reducción de horas sin asignar y reducción de visitas del dueño.
- Criterio de antelación para clasificar cancelaciones y campos obligatorios de alergias en la ficha del cliente.

### Qué no hacer
- No inventar reglas que el dueño no dijo: se proponen como supuestos por confirmar.
- No cambiar escenarios aprobados sin explicar el impacto y esperar aprobación.
- No borrar archivos sin preguntar.

## Visión

**Para** la cadena de salones de peluquería y belleza,\
**que necesita** aprovechar cada hora pagada de su personal, conocer la disponibilidad real de sus sedes y conservar el historial de sus clientes,\
**AgendaTE es un** sistema centralizado de gestión de citas\
**que permite** coordinar agendas, personal y fichas de clientes en tiempo real desde cualquier lugar.\
**A diferencia del** cuaderno físico de cada sede, que aísla la información y obliga a buscar horarios a mano,\
**este sistema** mantiene sincronizada la operación de todas las sedes y garantiza que cada cita sea atendible desde el momento en que se agenda.

| Necesidad | Problemas del dueño |
|---|---|
| Aprovechar cada hora pagada de su personal | 1, 2 |
| Conocer la disponibilidad real de sus sedes | 3, 4 |
| Conservar el historial de sus clientes | 5 |

## Objetivos del negocio

1. Disminuir las horas pagadas perdidas por citas cruzadas o inasistencias al 5%, mediante la gestión de citas con aviso al cliente y al especialista

2. Reducir las horas desperdicio de los especialistas, mediante la organización de sedes, servicios, roles y horarios.

3. Aumentar la retención de clientes atendiéndolos según sus alergias y gustos, mediante la conservación de su ficha.

4. Reducir las visitas que el dueño necesita para conocer el rendimiento de cada sede, mediante reportes de citas, cancelaciones, horas y cambios de cada sede.

| Necesidad de la visión | Problemas del dueño | Objetivo |
|---|---|---|
| Aprovechar cada hora pagada de su personal | 1, 2 | 1 |
| Conocer la disponibilidad real de sus sedes | 3, 4 | 2 |
| Conservar el historial de sus clientes | 5 | 3 |
| — (no figura en la visión) | 4, 6, 7 | 4 |

## Capacidades

1.1. Poder registrar citas solo donde el especialista está libre, para no perder horas pagadas\
1.2. Poder reprogramar, cancelar, cambiar la duración y reasignar citas sin crear cruces, para mantener la agenda atendible\
1.3. Poder avisar al cliente y al especialista de cada cita y sus cambios, para reducir las inasistencias\
1.4. Poder consultar la agenda de cada especialista y las citas de cada cliente, para atender sin buscar a mano\
2.1. Poder, como administrador, mantener las sedes y el catálogo de servicios de cada una, para que solo se agende lo que la sede ofrece\
2.2. Poder, como administrador, dar de alta al personal con sus servicios y su rol, para que cada quien atienda y opere solo lo que le corresponde\
2.3. Poder, como administrador, definir jornadas, festivos, ausencias y descansos, para que solo se agende cuando alguien trabaja\
3.1. Poder consultar desde cualquier sede la ficha del cliente con alergias, gustos e historial\
4.1. Poder, como dueño, ver el rendimiento de cada sede sin visitarla\
4.2. Poder, como dueño, saber quién cambió cada cita y cuándo

## Características

1.1.1. Verificar disponibilidad de un especialista [MVP - Release 1]\
1.1.2. Proponer horarios alternativos [MVP - Release 1]\
1.1.3. Consultar horarios libres de varios especialistas [MVP - Release 1]\
1.1.4. Registrar una cita [MVP - Release 1]\
1.1.5. Asignar un especialista disponible [MVP - Release 1]\
1.1.7. Emitir el comprobante de la cita [MVP - Release 1]

1.2.1. Reprogramar una cita [MVP - Release 1]\
1.2.2. Cancelar una cita [MVP - Release 1]\
1.2.3. Cambiar la duración de una cita [MVP - Release 1]\
1.2.4. Reasignar una cita a otro especialista [MVP - Release 1]

1.3.1. Notificar registros, cambios y cancelaciones [MVP - Release 1]\
1.3.2. Enviar recordatorio de cita [MVP - Release 1]

1.4.1. Consultar la agenda de un especialista [MVP - Release 1]\
1.4.2. Consultar las citas de un cliente [MVP - Release 1]\
1.4.3. Agregar notas a una cita [MVP - Release 1]

2.1.1. Crear una sede [Release 2 - Por validar]\
2.1.2. Cerrar una sede [Release 2 - Por validar]\
2.1.3. Buscar sedes por ciudad o cercanía [Release 2 - Por validar]\
2.1.4. Gestionar el catálogo de servicios de cada sede (crear, modificar duración, eliminar y buscar por tipo) [MVP - Release 1]

2.2.1. Dar de alta a un especialista [MVP - Release 1]\
2.2.2. Dar de baja a un especialista [MVP - Release 1]\
2.2.3. Asignar los servicios que ofrece un especialista [MVP - Release 1]\
2.2.4. Asignar un rol al personal [MVP - Release 1]

2.3.1. Definir la jornada de un especialista [MVP - Release 1]\
2.3.2. Programar los días laborables [MVP - Release 1]\
2.3.3. Declarar y quitar festivos [MVP - Release 1]\
2.3.4. Registrar ausencias de un especialista [MVP - Release 1]\
2.3.5. Gestionar eventos recurrentes (crear y eliminar) [MVP - Release 1]\
2.3.7. Ver quién está en turno y en qué sede [MVP - Release 1]

3.1.1. Registrar preferencias del cliente [MVP - Release 1]\
3.1.2. Consultar la ficha del cliente [MVP - Release 1]\
3.1.3. Consultar el historial de citas de un cliente [MVP - Release 1]

4.1.1. Generar el reporte de citas por rango de fechas [Release 2 - Por validar]\
4.1.2. Calcular la tasa de cancelación [Release 2 - Por validar]\
4.1.3. Calcular las horas programadas y atendidas [Release 2 - Por validar]\
4.1.4. Calcular la ocupación de un especialista [Release 2 - Por validar]

4.2.1. Registrar cada cambio de una cita (quién, cuándo y qué cambió) [MVP - Release 1]\
4.2.2. Consultar el historial de cambios de una cita [MVP - Release 1]

### Reglas de negocio transversales (Criterios de aceptación)
- **RN-1 (antes 1.1.6).** Evitar cruces de horario
- **RN-2 (antes 2.2.5).** Restringir operaciones según el rol
- **RN-3 (antes 2.2.6).** Limitar el acceso del personal a su sede
