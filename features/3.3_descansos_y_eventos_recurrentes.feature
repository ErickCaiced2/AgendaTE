# language: es
@objetivo-3 @capacidad-3.3
Característica: Descansos y eventos recurrentes
  Como administrador del salón
  Quiero crear y eliminar descansos y reuniones que se repiten en la agenda de un especialista
  Para que esos horarios queden bloqueados y no se ofrezcan a los clientes

  # Reglas: R20 un evento recurrente bloquea horarios y no se crea si hay citas confirmadas futuras
  #             en conflicto; el nombre del evento es único por especialista
  #         R23 solo el administrador modifica el calendario
  # Calendario de referencia: 2026-12-07 es lunes.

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

  # 3.3.1. Crear un evento recurrente
  @3.3.1
  Esquema del escenario: Descanso diario de Ana de 13:00 a 14:00
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando intento consultar la disponibilidad de "Ana" para "<servicio>" el "2026-12-07" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | servicio | hora  | resultado     | motivo            |
      | Corte    | 12:30 | disponible    | ninguno           |
      | Corte    | 13:00 | no disponible | Horario bloqueado |
      | Corte    | 13:30 | no disponible | Horario bloqueado |
      | Corte    | 14:00 | disponible    | ninguno           |
      | Tinte    | 12:00 | no disponible | Horario bloqueado |
      | Tinte    | 14:00 | disponible    | ninguno           |

  @3.3.1
  Esquema del escenario: Reunión semanal de los lunes de 09:00 a 10:00
    Dado que "Ana" tiene el evento recurrente "Reunión" de "09:00" a "10:00" los días "lunes"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | hora  | resultado     | motivo            |
      | 2026-12-07 | 09:00 | no disponible | Horario bloqueado |
      | 2026-12-07 | 10:00 | disponible    | ninguno           |
      | 2026-12-08 | 09:00 | disponible    | ninguno           |
      | 2026-12-14 | 09:30 | no disponible | Horario bloqueado |

  @3.3.1
  Escenario: Crear un evento recurrente
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es aceptada
    Y "Ana" tiene 1 evento(s) recurrente(s)
    Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "13:00" por "Horario bloqueado"

  @3.3.1
  Escenario: No se puede registrar una cita en el horario de un descanso
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
    Entonces el registro es rechazado por "Horario bloqueado"

  @3.3.1
  Escenario: Un evento recurrente no afecta a los demás especialistas
    Dado que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
    Entonces "Luis" está disponible para "Corte" el "2026-12-07" a las "10:00"

  @3.3.1
  Escenario: Un especialista puede tener varios eventos con distinto nombre
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando creo el evento recurrente "Capacitación" de "Ana" de "10:00" a "11:00" todos los días
    Entonces "Ana" tiene 2 evento(s) recurrente(s)

  @3.3.1
  Escenario: Dos especialistas pueden tener un evento con el mismo nombre
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando creo el evento recurrente "Almuerzo" de "Luis" de "11:00" a "12:00" todos los días
    Entonces la operación es aceptada
    Y "Luis" tiene 1 evento(s) recurrente(s)
    Y "Ana" tiene 1 evento(s) recurrente(s)

  @3.3.1
  Escenario: Rechazar un evento recurrente duplicado
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "15:00" a "16:00" todos los días
    Entonces la operación es rechazada por "El evento ya existe"
    Y "Ana" tiene 1 evento(s) recurrente(s)

  @3.3.1
  Esquema del escenario: Rechazar un evento con horario inválido
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "<desde>" a "<hasta>" todos los días
    Entonces la operación es rechazada por "Horario del evento inválido"

    Ejemplos:
      | desde | hasta |
      | 14:00 | 13:00 |
      | 13:00 | 13:00 |

  @3.3.1
  Esquema del escenario: Evento de 13:00 a 14:00 con una cita confirmada de Ana el 2026-12-07
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "<cita>"
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es "<resultado>"

    Ejemplos:
      | cita  | resultado |
      | 12:30 | aceptada  |
      | 13:00 | rechazada |
      | 13:30 | rechazada |
      | 14:00 | aceptada  |

  @3.3.1
  Escenario: Rechazar un evento que choca con una cita confirmada indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es rechazada por "Hay citas confirmadas en el horario del evento"
    Y "Ana" tiene 0 evento(s) recurrente(s)

  @3.3.1
  Escenario: Un evento semanal no choca con citas de otros días
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "09:00"
    Cuando creo el evento recurrente "Reunión" de "Ana" de "09:00" a "10:00" los días "lunes"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "09:00" por "Horario bloqueado"
    Y "Ana" está disponible para "Corte" el "2026-12-14" a las "10:00"

  @3.3.1
  Escenario: Una cita cancelada no impide crear el evento
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
    Y que se canceló la cita de "Marta"
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es aceptada
    Y "Ana" tiene 1 evento(s) recurrente(s)

  @3.3.1
  Escenario: Una cita que ya pasó no impide crear el evento
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
    Y que la fecha y hora actual es "2026-12-08" a las "09:00"
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es aceptada
    Y "Ana" tiene 1 evento(s) recurrente(s)

  @3.3.1
  Escenario: Las alternativas respetan el descanso del especialista
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "13:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 12:30 |
      | Ana          | 2026-12-07 | 12:00 |
      | Ana          | 2026-12-07 | 14:00 |

  @3.3.1
  Escenario: Rechazar crear un evento para un especialista que no existe
    Cuando creo el evento recurrente "Almuerzo" de "Pedro" de "13:00" a "14:00" todos los días
    Entonces la operación es rechazada por "El especialista no existe"

  @3.3.1
  Escenario: Rechazar crear eventos sin ser administrador
    Dado que no soy un administrador
    Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Ana" tiene 0 evento(s) recurrente(s)

  # 3.3.2. Eliminar un evento recurrente
  @3.3.2
  Escenario: Eliminar un evento recurrente libera el horario
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Cuando elimino el evento recurrente "Almuerzo" de "Ana"
    Entonces la operación es aceptada
    Y "Ana" tiene 0 evento(s) recurrente(s)
    Y "Ana" está disponible para "Corte" el "2026-12-07" a las "13:00"

  @3.3.2
  Escenario: Después de eliminar el evento se puede registrar una cita en ese horario
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Y que se eliminó el evento recurrente "Almuerzo" de "Ana"
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
    Entonces el registro es "aceptado"

  @3.3.2
  Escenario: Eliminar un evento no afecta a los otros eventos del especialista
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Y que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
    Cuando elimino el evento recurrente "Almuerzo" de "Ana"
    Entonces "Ana" no está disponible para "Corte" el "2026-12-07" a las "10:00" por "Horario bloqueado"
    Y "Ana" tiene 1 evento(s) recurrente(s)

  @3.3.2
  Escenario: Eliminar un evento de un especialista no afecta al evento del mismo nombre de otro
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
    Y que "Luis" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
    Cuando elimino el evento recurrente "Almuerzo" de "Ana"
    Entonces "Luis" no está disponible para "Corte" el "2026-12-07" a las "11:00" por "Horario bloqueado"

  @3.3.2
  Escenario: Rechazar eliminar un evento que no existe
    Cuando elimino el evento recurrente "Almuerzo" de "Ana"
    Entonces la operación es rechazada por "El evento no existe"

  @3.3.2
  Escenario: Rechazar eliminar un evento de un especialista que no existe
    Cuando elimino el evento recurrente "Almuerzo" de "Pedro"
    Entonces la operación es rechazada por "El especialista no existe"

  @3.3.2
  Escenario: Rechazar eliminar eventos sin ser administrador
    Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
    Y que no soy un administrador
    Cuando elimino el evento recurrente "Almuerzo" de "Ana"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Ana" tiene 1 evento(s) recurrente(s)
