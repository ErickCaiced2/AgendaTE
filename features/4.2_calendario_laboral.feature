# language: es
@objetivo-4 @capacidad-4.2
Característica: Calendario laboral
  Como administrador del salón
  Quiero programar los días laborables, los festivos, las ausencias y los eventos recurrentes
  Para que el sistema solo ofrezca horarios en los que el personal realmente trabaja

  # Reglas: R20 días laborables, ausencias y eventos recurrentes bloquean horarios y no se
  #         pueden crear si hay citas confirmadas futuras en conflicto
  #         R21 un festivo no se declara si hay citas confirmadas ese día
  #         R23 solo el administrador modifica el calendario
  # Calendario de referencia: 2026-12-07 es lunes y 2026-12-12 es sábado.

  Antecedentes:
    Dado la sede "Centro" con los servicios:
      | servicio | duracion_min |
      | Corte    | 30           |
      | Tinte    | 90           |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"
    Y que soy un administrador

  # 4.2.1. Programar días laborables y festivos
  @4.2.1
  Escenario: Programar los días laborables de un especialista
    Cuando se programan los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"

  @4.2.1
  Esquema del escenario: Disponibilidad según los días laborables lunes, miércoles y viernes
    Dado que "Ana" trabaja los días "lunes, miércoles, viernes"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "10:00"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | resultado     | motivo                            |
      | 2026-12-07 | disponible    | ninguno                           |
      | 2026-12-08 | no disponible | El especialista no trabaja ese día |
      | 2026-12-09 | disponible    | ninguno                           |
      | 2026-12-10 | no disponible | El especialista no trabaja ese día |
      | 2026-12-11 | disponible    | ninguno                           |
      | 2026-12-12 | no disponible | El especialista no trabaja ese día |

  @4.2.1
  Escenario: Los días laborables de un especialista no afectan a los demás
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando consulto la disponibilidad de "Luis" para "Corte" el "2026-12-12" a las "10:00"
    Entonces el horario está disponible

  @4.2.1
  Escenario: Rechazar quitar un día laborable que tiene citas futuras
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-12" a las "10:00"
    Cuando se programan los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es rechazada por "Hay citas futuras en los días que se quitan"

  @4.2.1
  Escenario: Las alternativas respetan los días no laborables
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-12" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-12 | 10:00 |

  @4.2.1
  Escenario: Declarar un día festivo
    Cuando se declara festivo el "2026-12-25"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

  @4.2.1
  Escenario: Rechazar declarar festivo un día con citas confirmadas
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-25" a las "10:00"
    Cuando se declara festivo el "2026-12-25"
    Entonces la operación es rechazada por "Hay citas confirmadas ese día"

  @4.2.1
  Escenario: Declarar festivo un día cuyas citas fueron canceladas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-25" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando se declara festivo el "2026-12-25"
    Entonces la operación es aceptada

  @4.2.1
  Escenario: Rechazar declarar festivo un día que ya lo es
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando se declara festivo el "2026-12-25"
    Entonces la operación es rechazada por "El día ya es festivo"

  @4.2.1
  Escenario: Quitar un festivo vuelve a abrir el día
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando se quita el festivo del "2026-12-25"
    Entonces la operación es aceptada
    Y "Ana" está disponible para "Corte" el "2026-12-25" a las "10:00"

  @4.2.1
  Escenario: Rechazar quitar un festivo que no existe
    Cuando se quita el festivo del "2026-12-25"
    Entonces la operación es rechazada por "El día no es festivo"

  @4.2.1
  Esquema del escenario: Ausencia de Ana del 2026-12-14 al 2026-12-18
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "10:00"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | resultado     | motivo                       |
      | 2026-12-13 | disponible    | ninguno                      |
      | 2026-12-14 | no disponible | El especialista está ausente |
      | 2026-12-16 | no disponible | El especialista está ausente |
      | 2026-12-18 | no disponible | El especialista está ausente |
      | 2026-12-19 | disponible    | ninguno                      |

  @4.2.1
  Escenario: La ausencia de un especialista no afecta a los demás
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
    Cuando consulto la disponibilidad de "Luis" para "Corte" el "2026-12-16" a las "10:00"
    Entonces el horario está disponible

  @4.2.1
  Escenario: Rechazar una ausencia con rango de fechas invertido
    Cuando se registra la ausencia de "Ana" del "2026-12-18" al "2026-12-14"
    Entonces la operación es rechazada por "Rango de fechas inválido"

  @4.2.1
  Escenario: Rechazar una ausencia que cubre citas confirmadas
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-16" a las "10:00"
    Cuando se registra la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es rechazada por "El especialista tiene citas en esas fechas"

  @4.2.1
  Escenario: Rechazar modificar el calendario sin ser administrador
    Dado que no soy un administrador
    Cuando se declara festivo el "2026-12-25"
    Entonces la operación es rechazada por "Acceso denegado"

  @4.2.1
  Escenario: Rechazar programar días laborables sin ser administrador
    Dado que no soy un administrador
    Cuando se programan los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es rechazada por "Acceso denegado"

  # 4.2.2. Gestionar eventos recurrentes
  @4.2.2
  Esquema del escenario: Descanso diario de Ana de 13:00 a 14:00
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando consulto la disponibilidad de "Ana" para "<servicio>" el "2026-12-07" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | servicio | hora  | resultado     | motivo            |
      | Corte    | 12:30 | disponible    | ninguno           |
      | Corte    | 13:00 | no disponible | Horario bloqueado |
      | Corte    | 13:30 | no disponible | Horario bloqueado |
      | Corte    | 14:00 | disponible    | ninguno           |
      | Tinte    | 12:00 | no disponible | Horario bloqueado |
      | Tinte    | 14:00 | disponible    | ninguno           |

  @4.2.2
  Esquema del escenario: Reunión semanal de los lunes de 09:00 a 10:00
    Dado que "Ana" tiene el evento recurrente "Reunión" de "09:00" a "10:00" los días "lunes"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | hora  | resultado     | motivo            |
      | 2026-12-07 | 09:00 | no disponible | Horario bloqueado |
      | 2026-12-07 | 10:00 | disponible    | ninguno           |
      | 2026-12-08 | 09:00 | disponible    | ninguno           |
      | 2026-12-14 | 09:30 | no disponible | Horario bloqueado |

  @4.2.2
  Escenario: Crear un evento recurrente
    Cuando se crea el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "13:00" por "Horario bloqueado"

  @4.2.2
  Escenario: Un evento recurrente no afecta a los demás especialistas
    Dado que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
    Cuando consulto la disponibilidad de "Luis" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario está disponible

  @4.2.2
  Escenario: Eliminar un evento recurrente libera el horario
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando se elimina el evento recurrente "Almuerzo" de "Ana"
    Entonces la operación es aceptada
    Y "Ana" está disponible para "Corte" el "2026-12-07" a las "13:00"

  @4.2.2
  Escenario: Rechazar eliminar un evento que no existe
    Cuando se elimina el evento recurrente "Almuerzo" de "Ana"
    Entonces la operación es rechazada por "El evento no existe"

  @4.2.2
  Escenario: Rechazar un evento recurrente duplicado
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando se crea el evento recurrente "Almuerzo" de "Ana" de "15:00" a "16:00" todos los días
    Entonces la operación es rechazada por "El evento ya existe"

  @4.2.2
  Escenario: Rechazar un evento con horario inválido
    Cuando se crea el evento recurrente "Almuerzo" de "Ana" de "14:00" a "13:00" todos los días
    Entonces la operación es rechazada por "Horario del evento inválido"

  @4.2.2
  Escenario: Rechazar un evento que choca con una cita confirmada
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "13:00"
    Cuando se crea el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es rechazada por "Hay citas confirmadas en el horario del evento"

  @4.2.2
  Escenario: Un evento semanal no choca con citas de otros días
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-08" a las "09:00"
    Cuando se crea el evento recurrente "Reunión" de "Ana" de "09:00" a "10:00" los días "lunes"
    Entonces la operación es aceptada

  @4.2.2
  Escenario: Las alternativas respetan el descanso del especialista
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "13:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 12:30 |
      | Ana          | 2026-12-07 | 12:00 |
      | Ana          | 2026-12-07 | 14:00 |

  @4.2.2
  Escenario: Rechazar crear eventos sin ser administrador
    Dado que no soy un administrador
    Cuando se crea el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es rechazada por "Acceso denegado"
