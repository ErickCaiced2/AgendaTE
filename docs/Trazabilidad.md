# Matriz de trazabilidad

> Generada por `tools/trazabilidad.py` a partir de `docs/Proyecto.md` y las etiquetas de `features/`. No editar a mano.

**6 objetivos · 17 capacidades · 43 características · 289 casos de prueba**

| Objetivo | Capacidad | Característica | Casos | Feature |
|---|---|---|---:|---|
| 1 | 1.1 Consulta de disponibilidad y alternativas | 1.1.1 Verificar disponibilidad de un especialista | 17 | 1.1_consulta_de_disponibilidad.feature |
| 1 | 1.1 Consulta de disponibilidad y alternativas | 1.1.2 Proponer horarios alternativos | 7 | 1.1_consulta_de_disponibilidad.feature |
| 1 | 1.1 Consulta de disponibilidad y alternativas | 1.1.3 Consultar horarios libres de varios especialistas | 7 | 1.1_consulta_de_disponibilidad.feature |
| 1 | 1.2 Registro de citas de clientes | 1.2.1 Registrar una cita | 19 | 1.2_registro_de_citas.feature |
| 1 | 1.2 Registro de citas de clientes | 1.2.2 Asignar un especialista disponible | 6 | 1.2_registro_de_citas.feature |
| 1 | 1.2 Registro de citas de clientes | 1.2.3 Evitar cruces de horario | 10 | 1.2_registro_de_citas.feature |
| 1 | 1.2 Registro de citas de clientes | 1.2.4 Emitir el comprobante de la cita | 7 | 1.2_registro_de_citas.feature |
| 2 | 2.1 Modificación de citas | 2.1.1 Reprogramar una cita | 0 | — |
| 2 | 2.1 Modificación de citas | 2.1.2 Cancelar una cita | 0 | — |
| 2 | 2.1 Modificación de citas | 2.1.3 Cambiar la duración de una cita | 0 | — |
| 2 | 2.1 Modificación de citas | 2.1.4 Reasignar una cita a otro especialista | 0 | — |
| 2 | 2.2 Notificaciones y recordatorios | 2.2.1 Notificar registros, cambios y cancelaciones | 0 | — |
| 2 | 2.2 Notificaciones y recordatorios | 2.2.2 Enviar recordatorio de cita | 0 | — |
| 2 | 2.3 Consulta de la agenda | 2.3.1 Consultar la agenda de un especialista | 0 | — |
| 2 | 2.3 Consulta de la agenda | 2.3.2 Consultar las citas de un cliente | 0 | — |
| 2 | 2.3 Consulta de la agenda | 2.3.3 Agregar notas a una cita | 0 | — |
| 3 | 3.1 Jornada y días laborables | 3.1.1 Definir la jornada de un especialista | 10 | 3.1_gestion_de_citas.feature |
| 3 | 3.1 Jornada y días laborables | 3.1.2 Programar los días laborables | 9 | 3.1_gestion_de_citas.feature |
| 3 | 3.2 Festivos y ausencias | 3.2.1 Declarar y quitar festivos | 6 | 3.2_notificaciones_y_recordatorios.feature |
| 3 | 3.2 Festivos y ausencias | 3.2.2 Registrar ausencias de un especialista | 10 | 3.2_notificaciones_y_recordatorios.feature |
| 3 | 3.3 Descansos y eventos recurrentes | 3.3.1 Crear un evento recurrente | 0 | — |
| 3 | 3.3 Descansos y eventos recurrentes | 3.3.2 Eliminar un evento recurrente | 0 | — |
| 4 | 4.1 Gestión de sedes | 4.1.1 Crear una sede | 7 | 4.1_agenda_del_personal.feature |
| 4 | 4.1 Gestión de sedes | 4.1.2 Cerrar una sede | 9 | 4.1_agenda_del_personal.feature |
| 4 | 4.1 Gestión de sedes | 4.1.3 Buscar sedes por ciudad o cercanía | 6 | 4.1_agenda_del_personal.feature |
| 4 | 4.2 Catálogo de servicios | 4.2.1 Crear un servicio | 26 | 4.2_calendario_laboral.feature |
| 4 | 4.2 Catálogo de servicios | 4.2.2 Modificar la duración de un servicio | 20 | 4.2_calendario_laboral.feature |
| 4 | 4.2 Catálogo de servicios | 4.2.3 Eliminar un servicio | 0 | 4.2_calendario_laboral.feature |
| 4 | 4.2 Catálogo de servicios | 4.2.4 Buscar servicios por tipo | 0 | 4.2_calendario_laboral.feature |
| 4 | 4.3 Gestión del personal | 4.3.1 Dar de alta a un especialista | 0 | — |
| 4 | 4.3 Gestión del personal | 4.3.2 Dar de baja a un especialista | 0 | — |
| 4 | 4.3 Gestión del personal | 4.3.3 Asignar los servicios que ofrece un especialista | 0 | — |
| 4 | 4.4 Roles y permisos | 4.4.1 Asignar un rol al personal | 0 | — |
| 4 | 4.4 Roles y permisos | 4.4.2 Restringir operaciones según el rol | 0 | — |
| 4 | 4.4 Roles y permisos | 4.4.3 Limitar el acceso del personal a su sede | 0 | — |
| 5 | 5.1 Ficha y preferencias del cliente | 5.1.1 Registrar preferencias del cliente | 14 | 5.1_ficha_del_cliente.feature |
| 5 | 5.1 Ficha y preferencias del cliente | 5.1.2 Consultar la ficha del cliente | 9 | 5.1_ficha_del_cliente.feature |
| 5 | 5.2 Historial de citas | 5.2.1 Consultar el historial de citas de un cliente | 0 | — |
| 6 | 6.1 Reporte de citas | 6.1.1 Generar el reporte de citas por rango de fechas | 19 | 6.1_catalogo_y_sedes.feature |
| 6 | 6.1 Reporte de citas | 6.1.2 Calcular la tasa de cancelación | 9 | 6.1_catalogo_y_sedes.feature |
| 6 | 6.2 Horas trabajadas del personal | 6.2.1 Calcular las horas programadas y atendidas | 17 | 6.2_administracion_del_personal.feature |
| 6 | 6.2 Horas trabajadas del personal | 6.2.2 Calcular la ocupación de un especialista | 11 | 6.2_administracion_del_personal.feature |
| 6 | 6.3 Ubicación del personal | 6.3.1 Ver quién está en turno y en qué sede | 11 | 6.3_reportes_de_gestion.feature |

## Verificación

- 3.1_gestion_de_citas.feature: característica 3.1.3 no existe en Proyecto.md
- 6.3_reportes_de_gestion.feature: característica 6.3.2 no existe en Proyecto.md
- Característica 2.1.1 (Reprogramar una cita) sin escenarios
- Característica 2.1.2 (Cancelar una cita) sin escenarios
- Característica 2.1.3 (Cambiar la duración de una cita) sin escenarios
- Característica 2.1.4 (Reasignar una cita a otro especialista) sin escenarios
- Característica 2.2.1 (Notificar registros, cambios y cancelaciones) sin escenarios
- Característica 2.2.2 (Enviar recordatorio de cita) sin escenarios
- Característica 2.3.1 (Consultar la agenda de un especialista) sin escenarios
- Característica 2.3.2 (Consultar las citas de un cliente) sin escenarios
- Característica 2.3.3 (Agregar notas a una cita) sin escenarios
- Característica 3.3.1 (Crear un evento recurrente) sin escenarios
- Característica 3.3.2 (Eliminar un evento recurrente) sin escenarios
- Característica 4.2.3 (Eliminar un servicio) sin escenarios
- Característica 4.2.4 (Buscar servicios por tipo) sin escenarios
- Característica 4.3.1 (Dar de alta a un especialista) sin escenarios
- Característica 4.3.2 (Dar de baja a un especialista) sin escenarios
- Característica 4.3.3 (Asignar los servicios que ofrece un especialista) sin escenarios
- Característica 4.4.1 (Asignar un rol al personal) sin escenarios
- Característica 4.4.2 (Restringir operaciones según el rol) sin escenarios
- Característica 4.4.3 (Limitar el acceso del personal a su sede) sin escenarios
- Característica 5.2.1 (Consultar el historial de citas de un cliente) sin escenarios
- Capacidad 2.1 (Modificación de citas) sin archivo .feature
- Capacidad 2.2 (Notificaciones y recordatorios) sin archivo .feature
- Capacidad 2.3 (Consulta de la agenda) sin archivo .feature
- Capacidad 3.3 (Descansos y eventos recurrentes) sin archivo .feature
- Capacidad 4.3 (Gestión del personal) sin archivo .feature
- Capacidad 4.4 (Roles y permisos) sin archivo .feature
- Capacidad 5.2 (Historial de citas) sin archivo .feature
