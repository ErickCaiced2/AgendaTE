# language: es
@objetivo-3 @capacidad-3.1
Característica: Gestión de citas por el cliente
  Como cliente del salón
  Quiero reprogramar, cancelar o cambiar la duración de mi cita
  Para adaptarla a mis necesidades sin llamar al salón

  # Reglas: R13 plazo de 24 horas (exactamente 24 h sí) y la cita debe ser del cliente
  #         R14 cancelar libera el horario   R15 duración múltiplo de 30, máximo 240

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

  # 3.1.1. Reprogramar una cita
  @3.1.1
  Escenario: Reprogramar a un horario libre
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "11:00"
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda el "2026-12-08" de "11:00" a "11:30"
    Y la reserva de "Marta" conserva su código
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
    Y la agenda de "Ana" el "2026-12-08" tiene 1 cita(s)

  @3.1.1
  Escenario: Rechazar la reprogramación a un horario ocupado
    Dado que "Pedro" reservó "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "Horario ocupado"
    Y la reserva de "Marta" no cambia

  @3.1.1
  Escenario: Mover una cita media hora aunque se traslape con su propio horario
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-07" a las "10:30"
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda el "2026-12-07" de "10:30" a "12:00"

  @3.1.1
  Escenario: Rechazar la reprogramación fuera de la jornada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "18:00"
    Entonces la operación es rechazada por "Fuera del horario laboral"
    Y la reserva de "Marta" no cambia

  @3.1.1
  Escenario: Rechazar la reprogramación que se cruza con otra cita del mismo cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" reservó "Corte" con "Luis" el "2026-12-07" a las "11:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-07" a las "10:00"
    Entonces la operación es rechazada por "El cliente ya tiene una cita en ese horario"
    Y la reserva de "Marta" no cambia

  @3.1.1
  Escenario: Rechazar la reprogramación de la cita de otro cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" reprograma la última reserva de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "La cita pertenece a otro cliente"
    Y la reserva de "Marta" no cambia

  @3.1.1
  Escenario: Rechazar la reprogramación de una cita cancelada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @3.1.1
  Esquema del escenario: Plazo de 24 horas para reprogramar una cita del 2026-12-07 a las 10:00
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "<ahora>"
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "11:00"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | ahora | resultado |
      | 09:00 | aceptada  |
      | 10:00 | aceptada  |
      | 10:30 | rechazada |

  # 3.1.2. Cancelar una cita
  @3.1.2
  Escenario: Cancelar una cita libera el horario
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cancela su última reserva
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda en estado "cancelada"
    Y el horario de "Ana" el "2026-12-07" a las "10:00" queda disponible para "Corte"
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

  @3.1.2
  Escenario: La cita cancelada deja de aparecer en mis citas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando consulto mis citas como "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  @3.1.2
  Escenario: Otro cliente puede reservar el horario liberado
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"

  @3.1.2
  Escenario: Rechazar la cancelación de la cita de otro cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" cancela la última reserva de "Marta"
    Entonces la operación es rechazada por "La cita pertenece a otro cliente"
    Y la reserva de "Marta" queda en estado "confirmada"

  @3.1.2
  Escenario: Rechazar la cancelación de una cita ya cancelada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando "Marta" cancela su última reserva
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @3.1.2
  Escenario: Cancelar una reserva inexistente
    Cuando "Marta" cancela la reserva "R-9999"
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  @3.1.2
  Esquema del escenario: Plazo de 24 horas para cancelar una cita del 2026-12-07 a las 10:00
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "<ahora>"
    Cuando "Marta" cancela su última reserva
    Entonces la operación es "<resultado>"
    Y la reserva de "Marta" queda en estado "<estado>"

    Ejemplos:
      | ahora | resultado | estado     |
      | 10:00 | aceptada  | cancelada  |
      | 10:30 | rechazada | confirmada |

  @3.1.2
  Escenario: Rechazar la cancelación fuera de plazo indicando el motivo
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando "Marta" cancela su última reserva
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"

  # 3.1.3. Cambiar la duración de una cita
  @3.1.3
  Escenario: Ampliar la duración de una cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cambia la duración de su última reserva a 60 minutos
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda el "2026-12-07" de "10:00" a "11:00"

  @3.1.3
  Escenario: Reducir la duración libera el tiempo sobrante
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cambia la duración de su última reserva a 30 minutos
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
    Y el horario de "Ana" el "2026-12-07" a las "10:30" queda disponible para "Corte"

  @3.1.3
  Escenario: Rechazar ampliar la duración si choca con la siguiente cita
    Dado que "Pedro" reservó "Corte" con "Ana" el "2026-12-07" a las "10:30"
    Y que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cambia la duración de su última reserva a 60 minutos
    Entonces la operación es rechazada por "Horario ocupado"
    Y la reserva de "Marta" no cambia

  @3.1.3
  Escenario: Rechazar ampliar la duración más allá de la jornada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "17:30"
    Cuando "Marta" cambia la duración de su última reserva a 60 minutos
    Entonces la operación es rechazada por "El servicio no termina dentro de la jornada"
    Y la reserva de "Marta" no cambia

  @3.1.3
  Esquema del escenario: Duraciones permitidas (múltiplos de 30 minutos, máximo 240)
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cambia la duración de su última reserva a <minutos> minutos
    Entonces la operación es "<resultado>"

    Ejemplos:
      | minutos | resultado |
      | 0       | rechazada |
      | 45      | rechazada |
      | 270     | rechazada |
      | 30      | aceptada  |
      | 240     | aceptada  |

  @3.1.3
  Escenario: Rechazar cambiar la duración fuera de plazo
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando "Marta" cambia la duración de su última reserva a 60 minutos
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"
