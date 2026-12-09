# language: es
@objetivo-3 @capacidad-3.1
Característica: Jornada y días laborables
  Como administrador del salón
  Quiero definir la jornada de cada especialista y los días de la semana en que trabaja
  Para que la agenda solo ofrezca horarios en los que realmente atiende

  # Reglas: R3 la cita debe empezar y terminar dentro de la jornada del especialista
  #         R20 la jornada y los días laborables no se pueden reducir si dejan citas confirmadas futuras fuera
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

  # 3.1.1. Definir la jornada de un especialista
  @3.1.1
  Escenario: Definir una nueva jornada
    Cuando defino la jornada de "Ana" de "10:00" a "16:00"
    Entonces la operación es aceptada
    Y la jornada de "Ana" es de "10:00" a "16:00"

  @3.1.1
  Esquema del escenario: Disponibilidad con la jornada de 10:00 a 16:00
    Dado que "Ana" tiene la jornada de "10:00" a "16:00"
    Cuando intento consultar la disponibilidad de "Ana" para "<servicio>" el "2026-12-07" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | servicio | hora  | resultado     | motivo                                      |
      | Corte    | 09:30 | no disponible | Fuera del horario laboral                   |
      | Corte    | 10:00 | disponible    | ninguno                                     |
      | Corte    | 15:30 | disponible    | ninguno                                     |
      | Corte    | 16:00 | no disponible | Fuera del horario laboral                   |
      | Tinte    | 14:30 | disponible    | ninguno                                     |
      | Tinte    | 15:00 | no disponible | El servicio no termina dentro de la jornada |

  @3.1.1
  Escenario: Los horarios libres siguen la nueva jornada
    Dado que "Ana" tiene la jornada de "10:00" a "11:30"
    Cuando intento consultar los horarios libres de "Ana" para "Corte" el "2026-12-07"
    Entonces los horarios libres de "Ana" son "10:00, 10:30, 11:00"

  @3.1.1
  Escenario: La jornada de un especialista no afecta a los demás
    Dado que "Ana" tiene la jornada de "10:00" a "16:00"
    Entonces la jornada de "Luis" es de "09:00" a "13:00"

  @3.1.1
  Esquema del escenario: Rechazar una jornada inválida
    Cuando defino la jornada de "Ana" de "<entrada>" a "<salida>"
    Entonces la operación es rechazada por "Jornada inválida"
    Y la jornada de "Ana" es de "09:00" a "18:00"

    Ejemplos:
      | entrada | salida |
      | 18:00   | 09:00  |
      | 09:00   | 09:00  |

  @3.1.1
  Esquema del escenario: Jornada nueva con una cita confirmada el 2026-12-07 de 10:00 a 10:30
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando defino la jornada de "Ana" de "<entrada>" a "<salida>"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | entrada | salida | resultado |
      | 10:00   | 18:00  | aceptada  |
      | 10:30   | 18:00  | rechazada |
      | 09:00   | 10:30  | aceptada  |
      | 09:00   | 10:15  | rechazada |

  @3.1.1
  Escenario: Rechazar una jornada que deja citas fuera indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando defino la jornada de "Ana" de "11:00" a "18:00"
    Entonces la operación es rechazada por "Hay citas futuras fuera de la nueva jornada"
    Y la jornada de "Ana" es de "09:00" a "18:00"

  @3.1.1
  Escenario: Una cita cancelada no impide cambiar la jornada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando defino la jornada de "Ana" de "11:00" a "18:00"
    Entonces la operación es aceptada
    Y la jornada de "Ana" es de "11:00" a "18:00"

  @3.1.1
  Escenario: Una cita que ya pasó no impide cambiar la jornada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-08" a las "09:00"
    Cuando defino la jornada de "Ana" de "11:00" a "18:00"
    Entonces la operación es aceptada
    Y la jornada de "Ana" es de "11:00" a "18:00"

  @3.1.1
  Escenario: Las alternativas respetan la nueva jornada
    Dado que "Luis" tiene la jornada de "09:00" a "10:30"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "09:00"
    Cuando intento consultar la disponibilidad de "Luis" para "Corte" el "2026-12-07" a las "09:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 09:00 |
      | Luis         | 2026-12-07 | 09:30 |
      | Luis         | 2026-12-07 | 10:00 |

  @3.1.1
  Escenario: Rechazar definir la jornada de un especialista que no existe
    Cuando defino la jornada de "Pedro" de "10:00" a "16:00"
    Entonces la operación es rechazada por "El especialista no existe"

  @3.1.1
  Escenario: Rechazar definir la jornada sin ser administrador
    Dado que no soy un administrador
    Cuando defino la jornada de "Ana" de "10:00" a "16:00"
    Entonces la operación es rechazada por "Acceso denegado"
    Y la jornada de "Ana" es de "09:00" a "18:00"

  # 3.1.2. Programar los días laborables
  @3.1.2
  Escenario: Programar los días laborables de un especialista
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"
    Y "Ana" está disponible para "Corte" el "2026-12-11" a las "10:00"

  @3.1.2
  Esquema del escenario: Disponibilidad según los días laborables lunes, miércoles y viernes
    Dado que "Ana" trabaja los días "lunes, miércoles, viernes"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "10:00"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | resultado     | motivo                             |
      | 2026-12-07 | disponible    | ninguno                            |
      | 2026-12-08 | no disponible | El especialista no trabaja ese día |
      | 2026-12-09 | disponible    | ninguno                            |
      | 2026-12-10 | no disponible | El especialista no trabaja ese día |
      | 2026-12-11 | disponible    | ninguno                            |
      | 2026-12-12 | no disponible | El especialista no trabaja ese día |

  @3.1.2
  Escenario: Volver a programar todos los días reabre los días quitados
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando programo los días laborables de "Ana" como "lunes a domingo"
    Entonces "Ana" está disponible para "Corte" el "2026-12-12" a las "10:00"

  @3.1.2
  Escenario: Los días laborables de un especialista no afectan a los demás
    Dado que "Ana" trabaja los días "lunes a viernes"
    Entonces "Luis" está disponible para "Corte" el "2026-12-12" a las "10:00"

  @3.1.2
  Escenario: Rechazar quitar un día laborable que tiene citas futuras
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es rechazada por "Hay citas futuras en los días que se quitan"
    Y "Ana" está disponible para "Corte" el "2026-12-12" a las "11:00"

  @3.1.2
  Escenario: Mantener un día laborable con citas futuras es válido
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es aceptada
    Y "Ana" está disponible para "Corte" el "2026-12-07" a las "11:00"
    Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"

  @3.1.2
  Escenario: Una cita cancelada no impide quitar un día laborable
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

  @3.1.2
  Escenario: Una cita que ya pasó no impide quitar un día laborable
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
    Y que la fecha y hora actual es "2026-12-13" a las "09:00"
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

  @3.1.2
  Escenario: Las alternativas respetan los días no laborables
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-12" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-12 | 10:00 |

  @3.1.2
  Escenario: Rechazar programar los días laborables de un especialista que no existe
    Cuando programo los días laborables de "Pedro" como "lunes a viernes"
    Entonces la operación es rechazada por "El especialista no existe"

  @3.1.2
  Escenario: Rechazar programar días laborables sin ser administrador
    Dado que no soy un administrador
    Cuando programo los días laborables de "Ana" como "lunes a viernes"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Ana" está disponible para "Corte" el "2026-12-12" a las "10:00"
