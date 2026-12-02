# language: es
@objetivo-1 @capacidad-1.2
Característica: Reserva de citas en línea
  Como cliente del salón
  Quiero reservar una cita, ver mis citas y recibir la confirmación
  Para agendar mi servicio sin llamar ni acudir al local

  # Reglas (supuestos v0.1, definidas en src/entidades.py):
  #  R7  no se reserva en el pasado (empezar exactamente "ahora" sí)
  #  R8  un cliente no puede tener dos citas traslapadas (consecutivas sí)
  #  R9  sin especialista elegido se asigna el primero disponible (orden alfabético)
  #  R10 la reserva se confirma de inmediato, con código único "R-NNNN"
  #  R11 una cita equivale a un solo servicio
  #  R12 "mis citas" muestra solo citas confirmadas y futuras, en orden cronológico
  # La notificación de la confirmación por correo/SMS pertenece a la 3.2.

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

  # 1.2.1. Reservar una cita
  @1.2.1
  Escenario: Reservar una cita con el especialista elegido
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
    Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

  @1.2.1
  Escenario: Reservar sin elegir especialista asigna al primero disponible
    Cuando "Marta" intenta reservar "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la cita queda asignada a "Ana"

  @1.2.1
  Escenario: Reservar sin elegir especialista salta al que está ocupado
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la cita queda asignada a "Luis"
    Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

  @1.2.1
  Escenario: Rechazar la reserva cuando ningún especialista está disponible
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Y que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces la reserva es rechazada por "No hay especialistas disponibles"

  @1.2.1
  Esquema del escenario: Reservar en el pasado (hoy es 2026-12-07 a las 10:00)
    Dado que la fecha y hora actual es "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "<hora>"
    Entonces la reserva es "<resultado>"
    Y la agenda de "Ana" el "2026-12-07" tiene <citas> cita(s)

    Ejemplos:
      | hora  | resultado | citas |
      | 09:30 | rechazada | 0     |
      | 10:00 | aceptada  | 1     |
      | 10:30 | aceptada  | 1     |

  @1.2.1
  Escenario: Rechazar una cita que se traslapa con otra del mismo cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces la reserva es rechazada por "El cliente ya tiene una cita en ese horario"
    Y la agenda de "Luis" el "2026-12-07" tiene 0 cita(s)

  @1.2.1
  Escenario: Permitir dos citas consecutivas del mismo cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" con "Luis" el "2026-12-07" a las "10:30"
    Entonces la reserva es "aceptada"
    Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)

  # 1.2.2. Consultar mis citas
  @1.2.2
  Escenario: Ver mis citas próximas en orden cronológico
    # Se reservan en orden inverso al cronológico y el orden alfabético
    # tampoco coincide, para que solo una ordenación por fecha pase.
    Dado que "Marta" reservó "Corte" con "Luis" el "2026-12-09" a las "11:00"
    Y que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "14:00"
    Cuando consulto mis citas como "Marta"
    Entonces el sistema muestra mis citas en este orden:
      | servicio | especialista | fecha      | hora  | estado     |
      | Tinte    | Ana          | 2026-12-07 | 14:00 | confirmada |
      | Corte    | Luis         | 2026-12-09 | 11:00 | confirmada |

  @1.2.2
  Escenario: No mostrar las citas de otros clientes
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Luis" el "2026-12-07" a las "11:00"
    Cuando consulto mis citas como "Marta"
    Entonces la lista no incluye citas de "Pedro"
    Y el sistema muestra mis citas en este orden:
      | servicio | especialista | fecha      | hora  | estado     |
      | Corte    | Ana          | 2026-12-07 | 10:00 | confirmada |

  @1.2.2
  Escenario: Cliente sin citas programadas
    Cuando consulto mis citas como "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  @1.2.2
  Escenario: Las citas ya pasadas no se muestran
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que la fecha y hora actual es "2026-12-04" a las "09:00"
    Cuando consulto mis citas como "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  # 1.2.3. Confirmar la reserva
  @1.2.3
  Escenario: Confirmar la reserva de inmediato con su resumen
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y el sistema entrega un código de reserva
    Y la confirmación muestra:
      | campo        | valor      |
      | sede         | Centro     |
      | servicio     | Corte      |
      | especialista | Ana        |
      | fecha        | 2026-12-07 |
      | inicio       | 10:00      |
      | fin          | 10:30      |
      | estado       | confirmada |

  @1.2.3
  Esquema del escenario: La hora de fin depende de la duración del servicio
    Cuando "Marta" intenta reservar "<servicio>" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la confirmación muestra:
      | campo | valor   |
      | fin   | <fin>   |

    Ejemplos:
      | servicio | fin   |
      | Corte    | 10:30 |
      | Tinte    | 11:30 |

  @1.2.3
  Escenario: Cada reserva recibe un código distinto
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces las reservas de "Marta" y "Pedro" tienen códigos distintos

  @1.2.3
  Escenario: Una reserva rechazada no genera código ni cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es rechazada por "Horario ocupado"
    Y no se genera ningún código de reserva
    Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

  @1.2.3
  Escenario: Consultar una reserva con su código
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando consulto la reserva de "Marta" con su código
    Entonces el sistema muestra la misma reserva

  @1.2.3
  Escenario: Consultar un código inexistente
    Cuando consulto la reserva con el código "R-9999"
    Entonces el sistema informa "Código de reserva no encontrado"
