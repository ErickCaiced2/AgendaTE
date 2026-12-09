# language: es
@objetivo-2 @capacidad-2.1
Característica: Modificación de citas
  Como personal del salón
  Quiero reprogramar, cancelar, cambiar la duración y reasignar las citas cuando el cliente o el salón lo piden
  Para mantener la agenda al día sin cruces y dejar constancia de quién hizo cada cambio

  # Reglas: R13 reprogramar, cambiar la duración y cancelar a pedido del cliente exigen 24 horas
  #             de anticipación (exactamente 24 h sí); toda modificación indica quién la hizo
  #         R14 cancelar libera el horario
  #         R15 duración múltiplo de 30, máximo 240
  #         R18 reasignar exige que el nuevo especialista ofrezca el servicio y esté libre
  #         R29 si el salón cancela no rige el plazo; el origen es "cliente" o "salón"

  Antecedentes:
    Dado la sede "Centro" con los servicios:
      | servicio | duracion_min |
      | Corte    | 30           |
      | Tinte    | 90           |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |
      | Eva    | Corte        | 09:00   | 18:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"
    Y que soy el personal "Rosa"

  # 2.1.1. Reprogramar una cita
  @2.1.1
  Escenario: Reprogramar a un horario libre
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es aceptada
    Y la cita de "Marta" queda el "2026-12-08" de "11:00" a "11:30"
    Y la cita de "Marta" conserva su código
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
    Y la agenda de "Ana" el "2026-12-08" tiene 1 cita(s)
    Y la cita de "Marta" figura modificada por "Rosa"

  @2.1.1
  Escenario: Rechazar la reprogramación a un horario ocupado
    Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "Horario ocupado"
    Y la cita de "Marta" no cambia

  @2.1.1
  Escenario: Mover una cita media hora aunque se traslape con su propio horario
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-07" a las "10:30"
    Entonces la operación es aceptada
    Y la cita de "Marta" queda el "2026-12-07" de "10:30" a "12:00"

  @2.1.1
  Escenario: Rechazar la reprogramación fuera de la jornada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "18:00"
    Entonces la operación es rechazada por "Fuera del horario laboral"
    Y la cita de "Marta" no cambia

  @2.1.1
  Escenario: Rechazar la reprogramación a un día festivo
    Dado que el "2026-12-08" es día festivo en la sede "Centro"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "Día festivo"
    Y la cita de "Marta" no cambia

  @2.1.1
  Escenario: Rechazar la reprogramación a una fecha que ya pasó
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-01" a las "11:00"
    Entonces la operación es rechazada por "La fecha ya pasó"
    Y la cita de "Marta" no cambia

  @2.1.1
  Escenario: Rechazar la reprogramación que se cruza con otra cita del mismo cliente
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "11:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-07" a las "11:00"
    Entonces la operación es rechazada por "El cliente ya tiene una cita en ese horario"
    Y la cita de "Marta" no cambia

  @2.1.1
  Escenario: Rechazar la reprogramación de una cita cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @2.1.1
  Escenario: Rechazar la reprogramación sin saber quién la hace
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que soy el personal " "
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
    Y la cita de "Marta" no cambia

  @2.1.1
  Esquema del escenario: Plazo de 24 horas para reprogramar una cita del 2026-12-07 a las 10:00
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "<ahora>"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | ahora | resultado |
      | 09:00 | aceptada  |
      | 10:00 | aceptada  |
      | 10:30 | rechazada |

  # 2.1.2. Cancelar una cita
  @2.1.2
  Escenario: Cancelar una cita libera el horario
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es aceptada
    Y la cita de "Marta" queda en estado "cancelada"
    Y el horario de "Ana" el "2026-12-07" a las "10:00" queda disponible para "Corte"
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
    Y la cita de "Marta" figura modificada por "Rosa"

  @2.1.2
  Escenario: Otro cliente puede quedar en el horario liberado
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"

  @2.1.2
  Escenario: El cliente que canceló puede registrar otra cita en ese mismo horario
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando registro una cita telefónica para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"

  @2.1.2
  Escenario: Rechazar la cancelación de una cita ya cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @2.1.2
  Escenario: Cancelar una cita que no existe
    Cuando cancelo la cita con código "R-9999"
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  @2.1.2
  Escenario: Rechazar la cancelación sin saber quién la hace
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que soy el personal " "
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
    Y la cita de "Marta" queda en estado "confirmada"

  @2.1.2
  Esquema del escenario: Plazo de 24 horas para cancelar a pedido del cliente una cita del 2026-12-07 a las 10:00
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "<ahora>"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es "<resultado>"
    Y la cita de "Marta" queda en estado "<estado>"

    Ejemplos:
      | ahora | resultado | estado     |
      | 10:00 | aceptada  | cancelada  |
      | 10:30 | rechazada | confirmada |

  @2.1.2
  Escenario: Rechazar la cancelación del cliente fuera de plazo indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"

  @2.1.2
  Escenario: El salón puede cancelar fuera del plazo de 24 horas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando cancelo la cita de "Marta" a pedido del salón
    Entonces la operación es aceptada
    Y la cita de "Marta" queda en estado "cancelada"

  @2.1.2
  Escenario: Rechazar un origen de cancelación que no existe
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cancelo la cita de "Marta" a pedido del vecino
    Entonces la operación es rechazada por "Origen de cancelación no válido"
    Y la cita de "Marta" queda en estado "confirmada"

  # 2.1.3. Cambiar la duración de una cita
  @2.1.3
  Escenario: Ampliar la duración de una cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es aceptada
    Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "11:00"
    Y la cita de "Marta" figura modificada por "Rosa"

  @2.1.3
  Escenario: Reducir la duración libera el tiempo sobrante
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 30 minutos
    Entonces la operación es aceptada
    Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
    Y el horario de "Ana" el "2026-12-07" a las "10:30" queda disponible para "Corte"

  @2.1.3
  Escenario: Rechazar ampliar la duración si choca con la siguiente cita
    Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:30"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "Horario ocupado"
    Y la cita de "Marta" no cambia

  @2.1.3
  Escenario: Rechazar ampliar la duración más allá de la jornada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "17:30"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "El servicio no termina dentro de la jornada"
    Y la cita de "Marta" no cambia

  @2.1.3
  Escenario: Rechazar ampliar la duración si se cruza con otra cita del mismo cliente
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:30"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "El cliente ya tiene una cita en ese horario"
    Y la cita de "Marta" no cambia

  @2.1.3
  Esquema del escenario: Duraciones permitidas (múltiplos de 30 minutos, máximo 240)
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a <minutos> minutos
    Entonces la operación es "<resultado>"

    Ejemplos:
      | minutos | resultado |
      | 0       | rechazada |
      | 45      | rechazada |
      | 270     | rechazada |
      | 30      | aceptada  |
      | 240     | aceptada  |

  @2.1.3
  Escenario: Rechazar una duración inválida indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 45 minutos
    Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"

  @2.1.3
  Escenario: Rechazar cambiar la duración fuera de plazo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"

  @2.1.3
  Escenario: Rechazar cambiar la duración de una cita cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @2.1.3
  Escenario: Cambiar la duración de una cita que no existe
    Cuando cambio la duración de la cita con código "R-9999" a 60 minutos
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  @2.1.3
  Escenario: Rechazar cambiar la duración sin saber quién lo hace
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que soy el personal " "
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
    Y la cita de "Marta" no cambia

  # 2.1.4. Reasignar una cita a otro especialista
  @2.1.4
  Escenario: Reasignar una cita a un compañero disponible
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es aceptada
    Y la cita de "Marta" queda asignada a "Luis"
    Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
    Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)
    Y la cita de "Marta" figura modificada por "Rosa"

  @2.1.4
  Escenario: El especialista anterior queda libre para otra cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reasignó la cita de "Marta" a "Luis"
    Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"

  @2.1.4
  Escenario: Rechazar la reasignación si el compañero no ofrece el servicio
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "El especialista no ofrece el servicio"
    Y la cita de "Marta" no cambia

  @2.1.4
  Escenario: Rechazar la reasignación si el compañero está ocupado
    Dado que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "Horario ocupado"
    Y la cita de "Marta" no cambia

  @2.1.4
  Escenario: Rechazar la reasignación si el compañero ya terminó su jornada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "Fuera del horario laboral"
    Y la cita de "Marta" no cambia

  @2.1.4
  Escenario: Rechazar reasignar la cita al mismo especialista
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Ana"
    Entonces la operación es rechazada por "La cita ya está asignada a ese especialista"

  @2.1.4
  Escenario: Rechazar la reasignación a un especialista que no existe
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Pedro"
    Entonces la operación es rechazada por "El especialista no existe"
    Y la cita de "Marta" no cambia

  @2.1.4
  Escenario: Rechazar la reasignación de una cita cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @2.1.4
  Escenario: Reasignar una cita que no existe
    Cuando reasigno la cita con código "R-9999" a "Luis"
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  @2.1.4
  Escenario: Rechazar la reasignación sin saber quién la hace
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que soy el personal " "
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
    Y la cita de "Marta" no cambia
