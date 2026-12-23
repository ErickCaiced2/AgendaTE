# language: es
@objetivo-1 @capacidad-1.1
Característica: Gestionar citas
  Como personal de la sede
  Quiero consultar la disponibilidad, registrar, modificar, cancelar y consultar las citas
  Para no perder horas pagadas por citas cruzadas o inasistencias

  Regla: Consulta de disponibilidad y alternativas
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

    # 1.1.1. Consultar la disponibilidad de un especialista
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

    @1.1.1
    Escenario: Proponer a otro especialista a la misma hora y horarios cercanos (máximo 3)
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-07 | 10:00 |
        | Ana          | 2026-12-07 | 09:30 |
        | Ana          | 2026-12-07 | 10:30 |

    @1.1.1
    Escenario: Proponer horarios del mismo especialista cuando nadie más ofrece el servicio
      Dado que "Ana" tiene una cita de "Tinte" el "2026-12-07" a las "10:00"
      Cuando consulto la disponibilidad de "Ana" para "Tinte" el "2026-12-07" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 11:30 |
        | Ana          | 2026-12-07 | 12:00 |
        | Ana          | 2026-12-07 | 12:30 |

    @1.1.1
    Escenario: No proponer a un especialista cuya jornada ya terminó
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "14:00"
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "14:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 13:30 |
        | Ana          | 2026-12-07 | 14:30 |
        | Ana          | 2026-12-07 | 13:00 |

    @1.1.1
    Escenario: No proponer horarios que ya pasaron
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "09:45"
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-07 | 10:00 |
        | Ana          | 2026-12-07 | 10:30 |
        | Ana          | 2026-12-07 | 11:00 |

    @1.1.1
    Escenario: Proponer el siguiente día cuando el día solicitado no tiene disponibilidad
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-26 | 09:00 |

    @1.1.1
    Escenario: Informar que no hay disponibilidad en los próximos 7 días
      Dado que son días festivos desde el "2026-12-25" hasta el "2027-01-01" en la sede "Centro"
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-25" a las "10:00"
      Entonces el sistema no propone alternativas
      Y el mensaje es "Sin disponibilidad en los próximos 7 días"

    @1.1.1
    Escenario: No proponer alternativas cuando el horario está disponible
      Cuando consulto la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "10:00"
      Entonces el horario está disponible
      Y el sistema no propone alternativas

    # 1.1.2. Consultar los horarios libres de varios especialistas
    @1.1.2
    Escenario: Ver los horarios libres de varios especialistas a la vez
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando consulto los horarios libres de "Ana, Luis" para "Corte" el "2026-12-07"
      Entonces los horarios libres de "Ana" incluyen "09:30" y no incluyen "10:00"
      Y los horarios libres de "Luis" incluyen "10:00" y no incluyen "13:00"
      Y los horarios libres de "Ana" terminan en "17:30"
      Y los horarios libres de "Luis" terminan en "12:30"

    @1.1.2
    Escenario: Los horarios libres excluyen exactamente el tramo ocupado
      Dado que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando consulto los horarios libres de "Luis" para "Corte" el "2026-12-07"
      Entonces los horarios libres de "Luis" son "09:00, 09:30, 10:30, 11:00, 11:30, 12:00, 12:30"

    @1.1.2
    Escenario: Un servicio más largo reduce los horarios y excluye a quien no lo ofrece
      Cuando consulto los horarios libres de "Ana, Luis" para "Tinte" el "2026-12-07"
      Entonces los horarios libres de "Ana" terminan en "16:30"
      Y los horarios libres de "Luis" están vacíos

    @1.1.2
    Escenario: Un día festivo no tiene horarios libres
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando consulto los horarios libres de "Ana, Luis" para "Corte" el "2026-12-25"
      Entonces los horarios libres de "Ana" están vacíos
      Y los horarios libres de "Luis" están vacíos

    @1.1.2
    Escenario: Los horarios libres no incluyen los que ya pasaron
      Dado que la fecha y hora actual es "2026-12-07" a las "11:00"
      Cuando consulto los horarios libres de "Luis" para "Corte" el "2026-12-07"
      Entonces los horarios libres de "Luis" son "11:00, 11:30, 12:00, 12:30"

    @1.1.2
    Escenario: Consultar los horarios de un especialista que no existe
      Cuando intento consultar los horarios libres de "Ana, Pedro" para "Corte" el "2026-12-07"
      Entonces la operación es rechazada por "El especialista no existe"

    @1.1.2
    Escenario: Consultar los horarios de un servicio que no existe
      Cuando intento consultar los horarios libres de "Ana" para "Masaje" el "2026-12-07"
      Entonces la operación es rechazada por "El servicio no existe"

  Regla: Registro de citas de clientes
    Como personal del salón
    Quiero registrar las citas que piden los clientes en el local o por teléfono
    Para que cada cita quede agendada sin cruces y con un comprobante que pueda entregar

    # Reglas: R7 no se registra en el pasado (empezar exactamente "ahora" sí)
    #         R8 un cliente no puede tener dos citas traslapadas (consecutivas sí)
    #         R9 sin especialista elegido se asigna el primero disponible en orden alfabético
    #         R10 el registro se confirma de inmediato con un código único "R-NNNN"
    #         R27 toda cita registra el canal (presencial o telefónica) y quién la registró
    #         R28 el cliente, el servicio y el especialista son obligatorios y deben existir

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
      Y que soy el personal "Rosa"

    # 1.1.3. Registrar una cita
    @1.1.3
    Escenario: Registrar la cita de un cliente que llegó al local
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

    @1.1.3
    Escenario: Registrar la cita de un cliente que llamó por teléfono
      Cuando registro una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y el comprobante muestra:
        | campo         | valor       |
        | canal         | telefónica  |
        | registrado por | Rosa       |

    @1.1.3
    Esquema del escenario: Canales de registro permitidos
      Cuando registro una cita <canal> para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "<resultado>"

      Ejemplos:
        | canal      | resultado |
        | presencial | aceptado  |
        | telefónica | aceptado  |
        | por correo | rechazado |
        | por fax    | rechazado |

    @1.1.3
    Escenario: Rechazar el canal no permitido indicando el motivo
      Cuando registro una cita por correo para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Canal no válido"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.3
    Escenario: Rechazar una cita sin nombre de cliente
      Cuando registro una cita presencial para " " de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El nombre del cliente es obligatorio"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.3
    Escenario: Rechazar el registro sin saber quién lo hace
      Dado que soy el personal " "
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Debe indicar quién registra la cita"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.3
    Escenario: Rechazar una cita con un servicio que no existe
      Cuando registro una cita presencial para "Marta" de "Masaje" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El servicio no existe"

    @1.1.3
    Escenario: Rechazar una cita con un especialista que no existe
      Cuando registro una cita presencial para "Marta" de "Corte" con "Pedro" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El especialista no existe"

    @1.1.3
    Esquema del escenario: Rechazar el registro cuando no hay disponibilidad
      Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Y que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando registro una cita presencial para "Marta" de "<servicio>" con "<especialista>" el "<fecha>" a las "<hora>"
      Entonces el registro es rechazado por "<motivo>"
      Y la agenda de "<especialista>" el "<fecha>" tiene <citas> cita(s)

      Ejemplos:
        | servicio | especialista | fecha      | hora  | motivo                                      | citas |
        | Tinte    | Luis         | 2026-12-07 | 10:00 | El especialista no ofrece el servicio       | 0     |
        | Corte    | Ana          | 2026-12-25 | 10:00 | Día festivo                                 | 0     |
        | Corte    | Luis         | 2026-12-07 | 13:00 | Fuera del horario laboral                   | 0     |
        | Tinte    | Ana          | 2026-12-07 | 17:30 | El servicio no termina dentro de la jornada | 1     |
        | Corte    | Ana          | 2026-12-07 | 11:00 | Horario ocupado                             | 1     |

    @1.1.3
    Esquema del escenario: Registrar en el pasado (hoy es 2026-12-07 a las 10:00)
      Dado que la fecha y hora actual es "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "<hora>"
      Entonces el registro es "<resultado>"
      Y la agenda de "Ana" el "2026-12-07" tiene <citas> cita(s)

      Ejemplos:
        | hora  | resultado | citas |
        | 09:30 | rechazado | 0     |
        | 10:00 | aceptado  | 1     |
        | 10:30 | aceptado  | 1     |

    @1.1.3
    Escenario: Sin elegir especialista se asigna el primero disponible
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Ana"

    @1.1.3
    Escenario: Sin elegir especialista se salta al que está ocupado
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Luis"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @1.1.3
    Escenario: Solo se asigna a quien ofrece el servicio
      Cuando registro una cita presencial para "Marta" de "Tinte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Ana"

    @1.1.3
    Escenario: No se asigna a un especialista fuera de su jornada
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "14:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "14:00"
      Entonces el registro es rechazado por "No hay especialistas disponibles"

    @1.1.3
    Escenario: Rechazar el registro cuando ningún especialista está disponible
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Y que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "No hay especialistas disponibles"

    @1.1.3
    Escenario: La cita asignada aparece en la agenda del especialista elegido por el sistema
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y la agenda de "Luis" el "2026-12-07" tiene 0 cita(s)

    # RN-1. Evitar cruces de horario
    @RN-1
    Esquema del escenario: Registrar frente a una cita existente de Tinte de 10:00 a 11:30
      Dado que "Ana" tiene una cita de "Tinte" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "<hora>"
      Entonces el registro es "<resultado>"
      Y la agenda de "Ana" el "2026-12-07" tiene <citas> cita(s)

      Ejemplos:
        | hora  | resultado | citas |
        | 09:30 | aceptado  | 2     |
        | 10:00 | rechazado | 1     |
        | 11:00 | rechazado | 1     |
        | 11:30 | aceptado  | 2     |

    @RN-1
    Escenario: Rechazar la cita de otro cliente a la misma hora con el mismo especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Horario ocupado"
      Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

    @RN-1
    Escenario: Aceptar citas consecutivas sin hueco
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:30"
      Entonces el registro es "aceptado"
      Y la agenda de "Ana" el "2026-12-07" tiene 2 cita(s)

    @RN-1
    Escenario: Permitir la misma hora con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)

    @RN-1
    Escenario: Rechazar dos citas traslapadas del mismo cliente con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El cliente ya tiene una cita en ese horario"
      Y la agenda de "Luis" el "2026-12-07" tiene 0 cita(s)

    @RN-1
    Escenario: Permitir dos citas consecutivas del mismo cliente con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:30"
      Entonces el registro es "aceptado"

    @RN-1
    Escenario: Un registro rechazado no deja rastro en la agenda
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Horario ocupado"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y no se genera ningún código de reserva

    # 1.1.3. Registrar una cita
    @1.1.3
    Escenario: Emitir el comprobante con el resumen de la cita
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el comprobante tiene un código con formato "R-NNNN"
      Y el comprobante muestra:
        | campo          | valor      |
        | sede           | Centro     |
        | servicio       | Corte      |
        | especialista   | Ana        |
        | fecha          | 2026-12-07 |
        | inicio         | 10:00      |
        | fin            | 10:30      |
        | estado         | confirmada |
        | canal          | presencial |
        | registrado por | Rosa       |

    @1.1.3
    Esquema del escenario: La hora de fin depende de la duración del servicio
      Cuando registro una cita presencial para "Marta" de "<servicio>" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el comprobante muestra:
        | campo | valor |
        | fin   | <fin> |

      Ejemplos:
        | servicio | fin   |
        | Corte    | 10:30 |
        | Tinte    | 11:30 |

    @1.1.3
    Escenario: Los códigos son consecutivos y distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el código de la cita de "Marta" es "R-0001"
      Y el código de la cita de "Pedro" es "R-0002"

    @1.1.3
    Escenario: Una cita rechazada no consume un código
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" intentó registrar una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Lucía" de "Corte" con "Ana" el "2026-12-07" a las "10:30"
      Entonces el comprobante tiene un código con formato "R-NNNN"
      Y el código de la cita de "Lucía" es "R-0002"

    @1.1.3
    Escenario: Consultar una cita con su código
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando consulto la cita "R-0001"
      Entonces el sistema muestra la cita de "Marta" el "2026-12-07" a las "10:00"

    @1.1.3
    Escenario: Consultar un código que no existe
      Cuando consulto la cita "R-9999"
      Entonces la operación es rechazada por "Código de reserva no encontrado"

  Regla: Cambios de citas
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

    # 1.1.4. Reprogramar una cita
    @1.1.4
    Escenario: Reprogramar a un horario libre
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
      Entonces la operación es aceptada
      Y la cita de "Marta" queda el "2026-12-08" de "11:00" a "11:30"
      Y la cita de "Marta" conserva su código
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
      Y la agenda de "Ana" el "2026-12-08" tiene 1 cita(s)
      Y la cita de "Marta" figura modificada por "Rosa"

    @1.1.4
    Escenario: Rechazar la reprogramación a un horario ocupado
      Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
      Entonces la operación es rechazada por "Horario ocupado"
      Y la cita de "Marta" no cambia

    @1.1.4
    Escenario: Mover una cita media hora aunque se traslape con su propio horario
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-07" a las "10:30"
      Entonces la operación es aceptada
      Y la cita de "Marta" queda el "2026-12-07" de "10:30" a "12:00"

    @1.1.4
    Escenario: Rechazar la reprogramación fuera de la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "18:00"
      Entonces la operación es rechazada por "Fuera del horario laboral"
      Y la cita de "Marta" no cambia

    @1.1.4
    Escenario: Rechazar la reprogramación a un día festivo
      Dado que el "2026-12-08" es día festivo en la sede "Centro"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
      Entonces la operación es rechazada por "Día festivo"
      Y la cita de "Marta" no cambia

    @1.1.4
    Escenario: Rechazar la reprogramación a una fecha que ya pasó
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-01" a las "11:00"
      Entonces la operación es rechazada por "La fecha ya pasó"
      Y la cita de "Marta" no cambia

    @1.1.4
    Escenario: Rechazar la reprogramación que se cruza con otra cita del mismo cliente
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "11:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reprogramo la cita de "Marta" para el "2026-12-07" a las "11:00"
      Entonces la operación es rechazada por "El cliente ya tiene una cita en ese horario"
      Y la cita de "Marta" no cambia

    @1.1.4
    Escenario: Rechazar la reprogramación de una cita cancelada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
      Entonces la operación es rechazada por "La cita ya está cancelada"

    @1.1.4
    Escenario: Rechazar la reprogramación sin saber quién la hace
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que soy el personal " "
      Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
      Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
      Y la cita de "Marta" no cambia

    @1.1.4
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

    # 1.1.7. Cancelar una cita
    @1.1.7
    Escenario: Cancelar una cita libera el horario
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cancelo la cita de "Marta" a pedido del cliente
      Entonces la operación es aceptada
      Y la cita de "Marta" queda en estado "cancelada"
      Y el horario de "Ana" el "2026-12-07" a las "10:00" queda disponible para "Corte"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
      Y la cita de "Marta" figura modificada por "Rosa"

    @1.1.7
    Escenario: Otro cliente puede quedar en el horario liberado
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @1.1.7
    Escenario: El cliente que canceló puede registrar otra cita en ese mismo horario
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando registro una cita telefónica para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @1.1.7
    Escenario: Rechazar la cancelación de una cita ya cancelada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando cancelo la cita de "Marta" a pedido del cliente
      Entonces la operación es rechazada por "La cita ya está cancelada"

    @1.1.7
    Escenario: Cancelar una cita que no existe
      Cuando cancelo la cita con código "R-9999"
      Entonces la operación es rechazada por "Código de reserva no encontrado"

    @1.1.7
    Escenario: Rechazar la cancelación sin saber quién la hace
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que soy el personal " "
      Cuando cancelo la cita de "Marta" a pedido del cliente
      Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
      Y la cita de "Marta" queda en estado "confirmada"

    @1.1.7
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

    @1.1.7
    Escenario: Rechazar la cancelación del cliente fuera de plazo indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "08:00"
      Cuando cancelo la cita de "Marta" a pedido del cliente
      Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"

    @1.1.7
    Escenario: El salón puede cancelar fuera del plazo de 24 horas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "08:00"
      Cuando cancelo la cita de "Marta" a pedido del salón
      Entonces la operación es aceptada
      Y la cita de "Marta" queda en estado "cancelada"

    @1.1.7
    Escenario: Rechazar un origen de cancelación que no existe
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cancelo la cita de "Marta" a pedido del vecino
      Entonces la operación es rechazada por "Origen de cancelación no válido"
      Y la cita de "Marta" queda en estado "confirmada"

    # 1.1.5. Cambiar la duración de una cita
    @1.1.5
    Escenario: Ampliar la duración de una cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es aceptada
      Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "11:00"
      Y la cita de "Marta" figura modificada por "Rosa"

    @1.1.5
    Escenario: Reducir la duración libera el tiempo sobrante
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración de la cita de "Marta" a 30 minutos
      Entonces la operación es aceptada
      Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
      Y el horario de "Ana" el "2026-12-07" a las "10:30" queda disponible para "Corte"

    @1.1.5
    Escenario: Rechazar ampliar la duración si choca con la siguiente cita
      Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:30"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "Horario ocupado"
      Y la cita de "Marta" no cambia

    @1.1.5
    Escenario: Rechazar ampliar la duración más allá de la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "17:30"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "El servicio no termina dentro de la jornada"
      Y la cita de "Marta" no cambia

    @1.1.5
    Escenario: Rechazar ampliar la duración si se cruza con otra cita del mismo cliente
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:30"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "El cliente ya tiene una cita en ese horario"
      Y la cita de "Marta" no cambia

    @1.1.5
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

    @1.1.5
    Escenario: Rechazar una duración inválida indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración de la cita de "Marta" a 45 minutos
      Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"

    @1.1.5
    Escenario: Rechazar cambiar la duración fuera de plazo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "08:00"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"

    @1.1.5
    Escenario: Rechazar cambiar la duración de una cita cancelada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "La cita ya está cancelada"

    @1.1.5
    Escenario: Cambiar la duración de una cita que no existe
      Cuando cambio la duración de la cita con código "R-9999" a 60 minutos
      Entonces la operación es rechazada por "Código de reserva no encontrado"

    @1.1.5
    Escenario: Rechazar cambiar la duración sin saber quién lo hace
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que soy el personal " "
      Cuando cambio la duración de la cita de "Marta" a 60 minutos
      Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
      Y la cita de "Marta" no cambia

    # 1.1.6. Reasignar una cita
    @1.1.6
    Escenario: Reasignar una cita a un compañero disponible
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es aceptada
      Y la cita de "Marta" queda asignada a "Luis"
      Y la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
      Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)
      Y la cita de "Marta" figura modificada por "Rosa"

    @1.1.6
    Escenario: El especialista anterior queda libre para otra cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reasignó la cita de "Marta" a "Luis"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @1.1.6
    Escenario: Rechazar la reasignación si el compañero no ofrece el servicio
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es rechazada por "El especialista no ofrece el servicio"
      Y la cita de "Marta" no cambia

    @1.1.6
    Escenario: Rechazar la reasignación si el compañero está ocupado
      Dado que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es rechazada por "Horario ocupado"
      Y la cita de "Marta" no cambia

    @1.1.6
    Escenario: Rechazar la reasignación si el compañero ya terminó su jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es rechazada por "Fuera del horario laboral"
      Y la cita de "Marta" no cambia

    @1.1.6
    Escenario: Rechazar reasignar la cita al mismo especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reasigno la cita de "Marta" a "Ana"
      Entonces la operación es rechazada por "La cita ya está asignada a ese especialista"

    @1.1.6
    Escenario: Rechazar la reasignación a un especialista que no existe
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando reasigno la cita de "Marta" a "Pedro"
      Entonces la operación es rechazada por "El especialista no existe"
      Y la cita de "Marta" no cambia

    @1.1.6
    Escenario: Rechazar la reasignación de una cita cancelada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es rechazada por "La cita ya está cancelada"

    @1.1.6
    Escenario: Reasignar una cita que no existe
      Cuando reasigno la cita con código "R-9999" a "Luis"
      Entonces la operación es rechazada por "Código de reserva no encontrado"

    @1.1.6
    Escenario: Rechazar la reasignación sin saber quién la hace
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que soy el personal " "
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
      Y la cita de "Marta" no cambia

  Regla: Agenda
    Como personal del salón
    Quiero ver la agenda de cada especialista, las citas de un cliente y dejar notas en las citas
    Para organizar la jornada y atender mejor a cada cliente

    # Reglas: R12 las citas de un cliente son las confirmadas desde "ahora", en orden cronológico
    #         R19 cualquier persona del personal agrega notas (máximo 200 caracteres); queda su nombre
    #             como autor y el cliente no las ve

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
      Y que soy el personal "Rosa"

    # 1.1.8. Consultar la agenda de un especialista
    @1.1.8
    Escenario: Ver la agenda del día en orden cronológico
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "14:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema muestra la agenda en este orden:
        | hora  | fin   | cliente | servicio |
        | 10:00 | 10:30 | Pedro   | Corte    |
        | 14:00 | 15:30 | Marta   | Tinte    |

    @1.1.8
    Escenario: La agenda indica el canal por el que se registró cada cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema muestra la agenda en este orden:
        | hora  | cliente | canal      |
        | 10:00 | Marta   | presencial |
        | 11:00 | Pedro   | telefónica |

    @1.1.8
    Escenario: Agenda de un día sin citas
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema informa "No tiene citas para esa fecha"

    @1.1.8
    Escenario: La agenda solo muestra las citas del día consultado
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "10:00"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema informa "No tiene citas para esa fecha"

    @1.1.8
    Escenario: La agenda no muestra las citas de otro especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema informa "No tiene citas para esa fecha"

    @1.1.8
    Escenario: La agenda no muestra las citas canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema informa "No tiene citas para esa fecha"

    @1.1.8
    Escenario: Una cita reprogramada aparece en su nuevo día
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "11:00"
      Cuando consulto la agenda de "Ana" del "2026-12-08"
      Entonces el sistema muestra la agenda en este orden:
        | hora  | fin   | cliente | servicio |
        | 11:00 | 11:30 | Marta   | Corte    |

    @1.1.8
    Escenario: Una cita reasignada aparece en la agenda del nuevo especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reasignó la cita de "Marta" a "Luis"
      Cuando consulto la agenda de "Luis" del "2026-12-07"
      Entonces el sistema muestra la agenda en este orden:
        | hora  | cliente | servicio |
        | 10:00 | Marta   | Corte    |

    @1.1.8
    Escenario: Consultar la agenda de un especialista que no existe
      Cuando consulto la agenda de "Pedro" del "2026-12-07"
      Entonces la operación es rechazada por "El especialista no existe"

    # 1.1.9. Consultar las citas de un cliente
    @1.1.9
    Escenario: Ver las citas futuras de un cliente en orden cronológico
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-09" a las "15:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que registré una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema muestra las citas del cliente en este orden:
        | fecha      | hora  | servicio | especialista | canal      |
        | 2026-12-07 | 10:00 | Corte    | Luis         | presencial |
        | 2026-12-08 | 11:00 | Corte    | Ana          | telefónica |
        | 2026-12-09 | 15:00 | Tinte    | Ana          | presencial |

    @1.1.9
    Escenario: Un cliente sin citas
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema informa "No tiene citas programadas"

    @1.1.9
    Escenario: Las citas de un cliente no incluyen las de otros
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Cuando consulto las citas del cliente "Marta"
      Entonces la lista no incluye citas de "Pedro"

    @1.1.9
    Escenario: Las citas canceladas no aparecen
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema informa "No tiene citas programadas"

    @1.1.9
    Escenario: Las citas que ya pasaron no aparecen
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema informa "No tiene citas programadas"

    @1.1.9
    Escenario: Una cita que empieza ahora todavía aparece
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "10:00"
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema muestra las citas del cliente en este orden:
        | fecha      | hora  | servicio | especialista |
        | 2026-12-07 | 10:00 | Corte    | Ana          |

    @1.1.9
    Escenario: Las citas del cliente reflejan una reprogramación y una reasignación
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "11:00"
      Y que se reasignó la cita de "Marta" a "Luis"
      Cuando consulto las citas del cliente "Marta"
      Entonces el sistema muestra las citas del cliente en este orden:
        | fecha      | hora  | servicio | especialista |
        | 2026-12-08 | 11:00 | Corte    | Luis         |

    @1.1.9
    Escenario: Rechazar la consulta sin nombre de cliente
      Cuando consulto las citas del cliente " "
      Entonces la operación es rechazada por "El nombre del cliente es obligatorio"

    # 1.1.10. Agregar una observación a una cita
    @1.1.10
    Escenario: El personal agrega una nota a una cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando agrego la nota "Prefiere agua fría" a la cita de "Marta"
      Entonces la operación es aceptada
      Y la cita de "Marta" tiene las notas:
        | autor | nota               |
        | Rosa  | Prefiere agua fría |

    @1.1.10
    Escenario: Las notas se acumulan en el orden en que se agregan y guardan su autor
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
      Cuando agrego la nota "Alérgica al amoníaco" a la cita de "Marta"
      Entonces la cita de "Marta" tiene las notas:
        | autor | nota                 |
        | Ana   | Prefiere agua fría   |
        | Rosa  | Alérgica al amoníaco |

    @1.1.10
    Escenario: Rechazar una nota vacía
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando agrego una nota vacía a la cita de "Marta"
      Entonces la operación es rechazada por "La nota no puede estar vacía"
      Y la cita de "Marta" tiene 0 nota(s)

    @1.1.10
    Escenario: Rechazar una nota sin saber quién la escribe
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que soy el personal " "
      Cuando agrego la nota "Llegó tarde" a la cita de "Marta"
      Entonces la operación es rechazada por "Debe indicar quién agrega la nota"
      Y la cita de "Marta" tiene 0 nota(s)

    @1.1.10
    Esquema del escenario: Largo máximo de una nota (200 caracteres)
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando agrego una nota de <caracteres> caracteres a la cita de "Marta"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | caracteres | resultado |
        | 1          | aceptada  |
        | 200        | aceptada  |
        | 201        | rechazada |

    @1.1.10
    Escenario: Rechazar una nota demasiado larga indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando agrego una nota de 201 caracteres a la cita de "Marta"
      Entonces la operación es rechazada por "La nota es demasiado larga (máximo 200 caracteres)"
      Y la cita de "Marta" tiene 0 nota(s)

    @1.1.10
    Escenario: Agregar una nota a una cita que no existe
      Cuando agrego la nota "Llegó tarde" a la cita con código "R-9999"
      Entonces la operación es rechazada por "Código de reserva no encontrado"

    @1.1.10
    Escenario: La agenda del especialista muestra las notas de cada cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
      Cuando consulto la agenda de "Ana" del "2026-12-07"
      Entonces el sistema muestra la agenda en este orden:
        | hora  | cliente | notas              |
        | 10:00 | Marta   | Prefiere agua fría |

    @1.1.10
    Escenario: Las notas se conservan al reasignar la cita
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
      Cuando reasigno la cita de "Marta" a "Luis"
      Entonces la cita de "Marta" tiene las notas:
        | autor | nota               |
        | Ana   | Prefiere agua fría |
      Y la cita de "Marta" queda asignada a "Luis"

    @1.1.10
    Escenario: El comprobante de la cita no muestra las notas internas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
      Entonces el comprobante de la cita de "Marta" no muestra las notas
