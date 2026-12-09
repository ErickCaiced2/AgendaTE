# Proyecto Salón

## Visión
Para el personal de la cadena de salones de peluquería y belleza (estilistas, especialistas y administradores de sede),\
Que necesitan gestionar las citas y la información de sus clientes (historial, preferencias y contacto) y organizar los horarios del personal desde un solo calendario para todas las sedes,\
El sistema de gestión de agenda es una plataforma web y móvil de administración de horarios, citas y sedes,\
Que permite planificar la jornada del personal, controlar la agenda de cada sede y mantener el calendario laboral en un solo lugar\
A diferencia de las agendas en papel, las hojas de cálculo o la coordinación por teléfono,\
El sistema mantiene la agenda de todas las sedes al día y disponible las 24 horas del día, los 7 días de la semana.

## Objetivos del negocio

1. Registrar las citas de los clientes (en el local o por teléfono) solo cuando
haya disponibilidad real de sede, especialista y tiempo, para evitar cruces de
horarios y esperas.

2. Mantener la agenda al día ante los cambios (reprogramar, cancelar, reasignar
y ajustar la duración de las citas) y avisar a clientes y personal, para reducir
las inasistencias y los malentendidos.

3. Planificar el calendario laboral del personal (días laborables, festivos,
ausencias y descansos), para que la agenda solo ofrezca horarios en los que
realmente se trabaja.

4. Administrar las sedes, los servicios y el personal de cada salón, para que la
oferta y la capacidad de atención estén siempre actualizadas.

5. Conservar la ficha, las preferencias y el historial de cada cliente, para que
el personal ofrezca una atención personalizada.

6. Controlar la operación con reportes de citas, horas trabajadas y posición del
personal, para decidir con información confiable.

## Capacidades

1.1. Consulta de disponibilidad y alternativas\
1.2. Registro de citas de clientes\
2.1. Modificación de citas\
2.2. Notificaciones y recordatorios\
2.3. Consulta de la agenda\
3.1. Jornada y días laborables\
3.2. Festivos y ausencias\
3.3. Descansos y eventos recurrentes\
4.1. Gestión de sedes\
4.2. Catálogo de servicios\
4.3. Gestión del personal\
4.4. Roles y permisos\
5.1. Ficha y preferencias del cliente\
5.2. Historial de citas\
6.1. Reporte de citas\
6.2. Horas trabajadas del personal\
6.3. Ubicación del personal

## Características

1.1.1. Verificar disponibilidad de un especialista\
1.1.2. Proponer horarios alternativos\
1.1.3. Consultar horarios libres de varios especialistas

1.2.1. Registrar una cita\
1.2.2. Asignar un especialista disponible\
1.2.3. Evitar cruces de horario\
1.2.4. Emitir el comprobante de la cita

2.1.1. Reprogramar una cita\
2.1.2. Cancelar una cita\
2.1.3. Cambiar la duración de una cita\
2.1.4. Reasignar una cita a otro especialista

2.2.1. Notificar registros, cambios y cancelaciones\
2.2.2. Enviar recordatorio de cita

2.3.1. Consultar la agenda de un especialista\
2.3.2. Consultar las citas de un cliente\
2.3.3. Agregar notas a una cita

3.1.1. Definir la jornada de un especialista\
3.1.2. Programar los días laborables

3.2.1. Declarar y quitar festivos\
3.2.2. Registrar ausencias de un especialista

3.3.1. Crear un evento recurrente\
3.3.2. Eliminar un evento recurrente

4.1.1. Crear una sede\
4.1.2. Cerrar una sede\
4.1.3. Buscar sedes por ciudad o cercanía

4.2.1. Crear un servicio\
4.2.2. Modificar la duración de un servicio\
4.2.3. Eliminar un servicio\
4.2.4. Buscar servicios por tipo

4.3.1. Dar de alta a un especialista\
4.3.2. Dar de baja a un especialista\
4.3.3. Asignar los servicios que ofrece un especialista

4.4.1. Asignar un rol al personal\
4.4.2. Restringir operaciones según el rol\
4.4.3. Limitar el acceso del personal a su sede

5.1.1. Registrar preferencias del cliente\
5.1.2. Consultar la ficha del cliente

5.2.1. Consultar el historial de citas de un cliente

6.1.1. Generar el reporte de citas por rango de fechas\
6.1.2. Calcular la tasa de cancelación

6.2.1. Calcular las horas programadas y atendidas\
6.2.2. Calcular la ocupación de un especialista

6.3.1. Ver quién está en turno y en qué sede

## Criterios de calidad

Cada criterio se evalúa como **Cumple**, **Parcial** o **No cumple**. Medición al 2026-12-09 sobre la versión orientada al personal (17 features, 525 casos y 4077 pasos, todos en verde); los criterios 1 y 2 se reevalúan al rehacer los `.feature` (`python -m behave`); la matriz sale de `python tools/trazabilidad.py --check`.

### Especificación y trazabilidad
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 1 | Cadena Visión → Objetivo → Capacidad → Característica con IDs estables | Cumple | 6 objetivos, 17 capacidades, 43 características |
| 2 | Todo escenario etiquetado (`@objetivo-N @capacidad-N.M @N.M.K`) y matriz generada sin huecos | Cumple | `--check` sin problemas; `docs/Trazabilidad.md` |
| 3 | Cada característica con al menos 3 escenarios | Cumple | Mínimo 5 (6.2.2) |
| 4 | Cada característica con caso feliz y caso de rechazo o límite | Cumple | Verificado por característica con un script y revisión manual de los casos dudosos: las 43 tienen caso feliz y caso de rechazo o límite |
| 5 | Valores frontera con `Esquema del escenario` | Cumple | Duración, jornada, plazo de 24 h, recordatorios, radio de sedes, ausencias |
| 6 | Datos y mensajes concretos (literales, no "un monto") | Cumple | Mensajes de notificación y motivos de rechazo exactos |
| 7 | Objetivos con indicador medible | No cumple | Los objetivos no tienen meta (por ejemplo, % de inasistencias o tiempo de reserva) |
| 8 | Reglas de negocio escritas y confirmadas por el cliente | Parcial | R1–R36 documentadas en `src/entidades.py`; R7–R12 confirmadas, R13–R36 por confirmar |

### Verificación dentro de los pasos
| # | Criterio | Estado | Evidencia |
|---|---|---|---|
| 9 | Los pasos de preparación (`Dado`) se autoverifican con `assert` | Cumple | 35 de 35, todos con `assert` directo |
| 10 | Los pasos de resultado verifican el efecto observable (agenda, estado, notificaciones), no solo el retorno | Cumple | Los escenarios que antes terminaban solo en "la operación es aceptada" ahora comprueban el efecto (jornada, días laborables, festivo, ausencias, eventos, sede cerrada, servicio eliminado, baja, servicios del especialista); solo los de permisos de 4.4 terminan en "aceptada", porque ahí aceptar es el efecto |
| 11 | Escenarios independientes (mundo nuevo por escenario) | Cumple | `before_scenario` reinicia todo el contexto |
| 12 | Las pruebas detectan errores (mutación) | Cumple | Objetivo 2: 30 de 30 mutantes atrapados. Objetivos 1, 3–6: 71 mutantes; 2 sobrevivieron por falta de caso (horas de otro especialista, valor sin recortar) y se añadieron escenarios; los otros 2 provocan un error de ejecución, no un fallo. Cubre las reglas clave, no todas |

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

**Resumen:** 11 cumplen, 3 son parciales y 3 no cumplen. Con 1 punto por "Cumple" y medio por "Parcial" son 12.5 de 17 (74 %).

### Cómo cerrar las brechas
1. Confirmar R13–R36 con el cliente (criterio 8).
2. Definir indicadores para cada objetivo (criterio 7).
3. Mover el `Antecedentes` común a un paso único o a `environment.py` (criterio 14).
4. Crear `requirements.txt` y un flujo de integración continua que ejecute `behave` y `trazabilidad.py --check` (criterio 15).
5. Reservas simultáneas, 24/7 y la verificación contra un sistema real dependen de tener una implementación; hoy no existe (criterios 16 y 17).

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
