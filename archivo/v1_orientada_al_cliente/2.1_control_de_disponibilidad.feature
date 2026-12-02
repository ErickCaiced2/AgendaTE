# language: es
@objetivo-2 @capacidad-2.1
Característica: Control de disponibilidad y alternativas
  Como cliente del salón
  Quiero que el sistema solo me ofrezca horarios realmente disponibles
  Para reservar sin cruces de horario ni esperas

  # Reglas (supuestos v0.1, definidas en src/entidades.py):
  #  R1 el especialista solo atiende los servicios que ofrece
  #  R2 no se atiende en días festivos
  #  R3 la cita debe empezar y terminar dentro de la jornada
  #  R4 no se traslapan citas del mismo especialista (consecutivas sí)
  #  R5 alternativas (máx. 3): otro especialista a la misma hora, luego horarios
  #     cercanos del mismo día; si no hay nada, el primer horario de los próximos 7 días
  #  R6 horarios cada 30 minutos

  Antecedentes:
    Dado la sede "Centro" con los servicios:
      | servicio | duracion_min |
      | Corte    | 30           |
      | Tinte    | 90           |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |

  # 2.1.1. Verificar disponibilidad
  @2.1.1
  Escenario: Horario libre dentro de la jornada
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario está disponible

  @2.1.1
  Escenario: El especialista no ofrece el servicio
    Cuando consulto la disponibilidad de "Luis" para "Tinte" el "2026-12-07" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "El especialista no ofrece el servicio"

  @2.1.1
  Escenario: Día festivo
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "Día festivo"

  @2.1.1
  Escenario: Horario ya ocupado por otra cita
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "Horario ocupado"

  @2.1.1
  Escenario: Consultar la disponibilidad no modifica la agenda
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

  @2.1.1
  Esquema del escenario: Límites de la jornada de Ana (09:00 a 18:00)
    Cuando consulto la disponibilidad de "Ana" para "<servicio>" el "2026-12-07" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | servicio | hora  | resultado     | motivo                                      |
      | Corte    | 08:30 | no disponible | Fuera del horario laboral                   |
      | Corte    | 09:00 | disponible    | ninguno                                     |
      | Corte    | 17:30 | disponible    | ninguno                                     |
      | Corte    | 17:45 | no disponible | El servicio no termina dentro de la jornada |
      | Corte    | 18:00 | no disponible | Fuera del horario laboral                   |
      | Tinte    | 16:30 | disponible    | ninguno                                     |
      | Tinte    | 17:00 | no disponible | El servicio no termina dentro de la jornada |

  # 2.1.2. Proponer horarios alternativos
  @2.1.2
  Escenario: Proponer a otro especialista a la misma hora y horarios cercanos (máximo 3)
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-07 | 10:00 |
      | Ana          | 2026-12-07 | 09:30 |
      | Ana          | 2026-12-07 | 10:30 |

  @2.1.2
  Escenario: Proponer horarios del mismo especialista cuando nadie más ofrece el servicio
    Dado que "Ana" tiene una cita de "Tinte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Tinte" el "2026-12-07" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 11:30 |
      | Ana          | 2026-12-07 | 12:00 |
      | Ana          | 2026-12-07 | 12:30 |

  @2.1.2
  Escenario: Proponer el siguiente día cuando el día solicitado no tiene disponibilidad
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-26 | 09:00 |

  @2.1.2
  Escenario: Informar que no hay disponibilidad en los próximos 7 días
    Dado que son días festivos desde el "2026-12-25" hasta el "2027-01-01" en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el sistema no propone alternativas
    Y el mensaje es "Sin disponibilidad en los próximos 7 días"

  @2.1.2
  Escenario: No proponer alternativas cuando el horario está disponible
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario está disponible
    Y el sistema no propone alternativas

  # 2.1.3. Evitar cruces de horario
  @2.1.3
  Esquema del escenario: Reservar frente a una cita existente de Tinte de 10:00 a 11:30
    Dado que "Ana" tiene una cita de "Tinte" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "<hora>"
    Entonces la reserva es "<resultado>"
    Y la agenda de "Ana" el "2026-12-07" tiene <citas> cita(s)

    Ejemplos:
      | hora  | resultado | citas |
      | 09:30 | aceptada  | 2     |
      | 10:00 | rechazada | 1     |
      | 11:00 | rechazada | 1     |
      | 11:30 | aceptada  | 2     |

  @2.1.3
  Escenario: Rechazar una reserva que se cruza con otra cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es rechazada por "Horario ocupado"
    Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

  @2.1.3
  Escenario: Aceptar citas consecutivas sin hueco
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:30"
    Entonces la reserva es "aceptada"
    Y la agenda de "Ana" el "2026-12-07" tiene 2 cita(s)

  @2.1.3
  Escenario: Permitir la misma hora con especialistas distintos
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" intenta reservar "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)
