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

1.1. Gestionar citas\
1.2. Notificar al cliente\
2.1. Gestionar la disponibilidad del personal\
3.1. Gestionar preferencias del cliente\
4.1. Analizar el rendimiento de las sedes

## Características

1.1.1. Consultar la disponibilidad de un especialista [MVP - Release 1]\
1.1.2. Consultar los horarios libres de varios especialistas [MVP - Release 1]\
1.1.3. Registrar una cita [MVP - Release 1]\
1.1.4. Reprogramar una cita [MVP - Release 1]\
1.1.5. Cambiar la duración de una cita [MVP - Release 1]\
1.1.6. Reasignar una cita [MVP - Release 1]\
1.1.7. Cancelar una cita [MVP - Release 1]\
1.1.8. Consultar la agenda de un especialista [MVP - Release 1]\
1.1.9. Consultar las citas de un cliente [MVP - Release 1]\
1.1.10. Agregar una observación a una cita [MVP - Release 1]

1.2.1. Notificar los cambios de una cita [MVP - Release 1]\
1.2.2. Enviar recordatorios de citas [MVP - Release 1]

2.1.1. Crear una sede [Release 2 - Por validar]\
2.1.2. Cerrar una sede [Release 2 - Por validar]\
2.1.3. Buscar sedes por ciudad [Release 2 - Por validar]\
2.1.4. Buscar sedes cercanas [Release 2 - Por validar]\
2.1.5. Crear un servicio [MVP - Release 1]\
2.1.6. Modificar la duración de un servicio [MVP - Release 1]\
2.1.7. Eliminar un servicio [MVP - Release 1]\
2.1.8. Buscar servicios por tipo [MVP - Release 1]\
2.1.9. Dar de alta a un especialista [MVP - Release 1]\
2.1.10. Dar de baja a un especialista [MVP - Release 1]\
2.1.11. Asignar servicios a un especialista [MVP - Release 1]\
2.1.12. Asignar un rol al personal [MVP - Release 1]\
2.1.13. Definir la jornada de un especialista [MVP - Release 1]\
2.1.14. Programar los días laborables [MVP - Release 1]\
2.1.15. Declarar un día no laborable [MVP - Release 1]\
2.1.16. Quitar un día no laborable [MVP - Release 1]\
2.1.17. Registrar una ausencia [MVP - Release 1]\
2.1.18. Crear un evento recurrente [MVP - Release 1]\
2.1.19. Eliminar un evento recurrente [MVP - Release 1]\
2.1.20. Consultar el personal en turno por sede [MVP - Release 1]

3.1.1. Registrar las preferencias del cliente [MVP - Release 1]\
3.1.2. Consultar la ficha del cliente [MVP - Release 1]\
3.1.3. Consultar el historial de citas del cliente [MVP - Release 1]

4.1.1. Generar el reporte de citas por rango de fechas [Release 2 - Por validar]\
4.1.2. Calcular las horas trabajadas del personal [Release 2 - Por validar]\
4.1.3. Consultar el historial de cambios de una cita [MVP - Release 1]

### Reglas de negocio transversales (Criterios de aceptación)
- **RN-1.** Evitar cruces de horario
- **RN-2.** Restringir operaciones según el rol
- **RN-3.** Limitar el acceso del personal a su sede
