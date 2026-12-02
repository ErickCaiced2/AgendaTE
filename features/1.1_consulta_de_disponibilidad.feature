# language: es
@objetivo-1 @capacidad-1.1
Característica: Consulta de disponibilidad y alternativas
  Como personal del salón
  Quiero saber qué horarios están realmente disponibles y qué alternativas ofrecer al cliente
  Para registrar cada cita sin cruces de horario ni esperas

  # Reglas: R1 el especialista solo atiende los servicios que ofrece    R2 no se atiende en festivos
  #         R3 la cita debe empezar y terminar dentro de la jornada      R4 no se traslapan citas del especialista
  #         R5 alternativas (máx. 3): otro especialista a la misma hora, luego horarios cercanos del mismo día;
  #            si no hay nada, el primer horario libre de los próximos 7 días
  #         R6 horarios cada 30 minutos    R7 no se consulta el pasado    R28 el servicio y el especialista deben existir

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

  # 1.1.1. Verificar disponibilidad de un especialista
  @1.1.1
  Escenario: Horario libre dentro de la jornada
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario está disponible

  @1.1.1
  Escenario: El especialista no ofrece el servicio
    Cuando consulto la disponibilidad de "Luis" para "Tinte" el "2026-12-07" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "El especialista no ofrece el servicio"

  @1.1.1
  Escenario: Día festivo
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "Día festivo"

  @1.1.1
  Escenario: Horario ya ocupado por otra cita
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario no está disponible
    Y el motivo es "Horario ocupado"

  @1.1.1
  Escenario: Consultar la disponibilidad no modifica la agenda
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

  @1.1.1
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

  @1.1.1
  Esquema del escenario: Consultar el pasado (hoy es 2026-12-07 a las 10:00)
    Dado que la fecha y hora actual es "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "<hora>"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | hora  | resultado     | motivo           |
      | 09:30 | no disponible | La fecha ya pasó |
      | 10:00 | disponible    | ninguno          |
      | 10:30 | disponible    | ninguno          |

  @1.1.1
  Escenario: Consultar un especialista que no existe
    Cuando intento consultar la disponibilidad de "Pedro" para "Corte" el "2026-12-07" a las "10:00"
    Entonces la operación es rechazada por "El especialista no existe"

  @1.1.1
  Escenario: Consultar un servicio que no existe
    Cuando intento consultar la disponibilidad de "Ana" para "Masaje" el "2026-12-07" a las "10:00"
    Entonces la operación es rechazada por "El servicio no existe"

  # 1.1.2. Proponer horarios alternativos
  @1.1.2
  Escenario: Proponer a otro especialista a la misma hora y horarios cercanos (máximo 3)
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-07 | 10:00 |
      | Ana          | 2026-12-07 | 09:30 |
      | Ana          | 2026-12-07 | 10:30 |

  @1.1.2
  Escenario: Proponer horarios del mismo especialista cuando nadie más ofrece el servicio
    Dado que "Ana" tiene una cita de "Tinte" el "2026-12-07" a las "10:00"
    Cuando consulto la disponibilidad de "Ana" para "Tinte" el "2026-12-07" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 11:30 |
      | Ana          | 2026-12-07 | 12:00 |
      | Ana          | 2026-12-07 | 12:30 |

  @1.1.2
  Escenario: No proponer a un especialista cuya jornada ya terminó
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "14:00"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "14:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-07 | 13:30 |
      | Ana          | 2026-12-07 | 14:30 |
      | Ana          | 2026-12-07 | 13:00 |

  @1.1.2
  Escenario: No proponer horarios que ya pasaron
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "09:45"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-07 | 10:00 |
      | Ana          | 2026-12-07 | 10:30 |
      | Ana          | 2026-12-07 | 11:00 |

  @1.1.2
  Escenario: Proponer el siguiente día cuando el día solicitado no tiene disponibilidad
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-26 | 09:00 |

  @1.1.2
  Escenario: Informar que no hay disponibilidad en los próximos 7 días
    Dado que son días festivos desde el "2026-12-25" hasta el "2027-01-01" en la sede "Centro"
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
    Entonces el sistema no propone alternativas
    Y el mensaje es "Sin disponibilidad en los próximos 7 días"

  @1.1.2
  Escenario: No proponer alternativas cuando el horario está disponible
    Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
    Entonces el horario está disponible
    Y el sistema no propone alternativas

  # 1.1.3. Consultar horarios libres de varios especialistas
  @1.1.3
  Escenario: Ver los horarios libres de varios especialistas a la vez
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto los horarios libres de "Ana, Luis" para "Corte" el "2026-12-07"
    Entonces los horarios libres de "Ana" incluyen "09:30" y no incluyen "10:00"
    Y los horarios libres de "Luis" incluyen "10:00" y no incluyen "13:00"
    Y los horarios libres de "Ana" terminan en "17:30"
    Y los horarios libres de "Luis" terminan en "12:30"

  @1.1.3
  Escenario: Los horarios libres excluyen exactamente el tramo ocupado
    Dado que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto los horarios libres de "Luis" para "Corte" el "2026-12-07"
    Entonces los horarios libres de "Luis" son "09:00, 09:30, 10:30, 11:00, 11:30, 12:00, 12:30"

  @1.1.3
  Escenario: Un servicio más largo reduce los horarios y excluye a quien no lo ofrece
    Cuando consulto los horarios libres de "Ana, Luis" para "Tinte" el "2026-12-07"
    Entonces los horarios libres de "Ana" terminan en "16:30"
    Y los horarios libres de "Luis" están vacíos

  @1.1.3
  Escenario: Un día festivo no tiene horarios libres
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando consulto los horarios libres de "Ana, Luis" para "Corte" el "2026-12-25"
    Entonces los horarios libres de "Ana" están vacíos
    Y los horarios libres de "Luis" están vacíos

  @1.1.3
  Escenario: Los horarios libres no incluyen los que ya pasaron
    Dado que la fecha y hora actual es "2026-12-07" a las "11:00"
    Cuando consulto los horarios libres de "Luis" para "Corte" el "2026-12-07"
    Entonces los horarios libres de "Luis" son "11:00, 11:30, 12:00, 12:30"

  @1.1.3
  Escenario: Consultar los horarios de un especialista que no existe
    Cuando intento consultar los horarios libres de "Ana, Pedro" para "Corte" el "2026-12-07"
    Entonces la operación es rechazada por "El especialista no existe"

  @1.1.3
  Escenario: Consultar los horarios de un servicio que no existe
    Cuando intento consultar los horarios libres de "Ana" para "Masaje" el "2026-12-07"
    Entonces la operación es rechazada por "El servicio no existe"
