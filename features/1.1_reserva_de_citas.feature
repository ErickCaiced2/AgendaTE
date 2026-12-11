# language: es
@objetivo-1 @capacidad-1.1
Característica: Reserva de citas
  Como personal del salón
  Quiero consultar la disponibilidad y registrar las citas de los clientes
  Para que cada cita quede agendada sin cruces de horario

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

    # 1.1.4. Registrar una cita
    @1.1.4
    Escenario: Registrar la cita de un cliente que llegó al local
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

    @1.1.4
    Escenario: Registrar la cita de un cliente que llamó por teléfono
      Cuando registro una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y el comprobante muestra:
        | campo         | valor       |
        | canal         | telefónica  |
        | registrado por | Rosa       |

    @1.1.4
    Esquema del escenario: Canales de registro permitidos
      Cuando registro una cita <canal> para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es "<resultado>"

      Ejemplos:
        | canal      | resultado |
        | presencial | aceptado  |
        | telefónica | aceptado  |
        | por correo | rechazado |
        | por fax    | rechazado |

    @1.1.4
    Escenario: Rechazar el canal no permitido indicando el motivo
      Cuando registro una cita por correo para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Canal no válido"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.4
    Escenario: Rechazar una cita sin nombre de cliente
      Cuando registro una cita presencial para " " de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El nombre del cliente es obligatorio"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.4
    Escenario: Rechazar el registro sin saber quién lo hace
      Dado que soy el personal " "
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Debe indicar quién registra la cita"
      Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)

    @1.1.4
    Escenario: Rechazar una cita con un servicio que no existe
      Cuando registro una cita presencial para "Marta" de "Masaje" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El servicio no existe"

    @1.1.4
    Escenario: Rechazar una cita con un especialista que no existe
      Cuando registro una cita presencial para "Marta" de "Corte" con "Pedro" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El especialista no existe"

    @1.1.4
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

    @1.1.4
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

    # 1.1.5. Asignar un especialista disponible
    @1.1.5
    Escenario: Sin elegir especialista se asigna el primero disponible
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Ana"

    @1.1.5
    Escenario: Sin elegir especialista se salta al que está ocupado
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Luis"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @1.1.5
    Escenario: Solo se asigna a quien ofrece el servicio
      Cuando registro una cita presencial para "Marta" de "Tinte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la cita queda asignada a "Ana"

    @1.1.5
    Escenario: No se asigna a un especialista fuera de su jornada
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "14:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "14:00"
      Entonces el registro es rechazado por "No hay especialistas disponibles"

    @1.1.5
    Escenario: Rechazar el registro cuando ningún especialista está disponible
      Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Y que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "No hay especialistas disponibles"

    @1.1.5
    Escenario: La cita asignada aparece en la agenda del especialista elegido por el sistema
      Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
      Entonces la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y la agenda de "Luis" el "2026-12-07" tiene 0 cita(s)

    # 1.1.6. Evitar cruces de horario
    @1.1.6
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

    @1.1.6
    Escenario: Rechazar la cita de otro cliente a la misma hora con el mismo especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Horario ocupado"
      Y la cita de las "10:00" de "Ana" el "2026-12-07" pertenece a "Marta"

    @1.1.6
    Escenario: Aceptar citas consecutivas sin hueco
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:30"
      Entonces el registro es "aceptado"
      Y la agenda de "Ana" el "2026-12-07" tiene 2 cita(s)

    @1.1.6
    Escenario: Permitir la misma hora con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"
      Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)

    @1.1.6
    Escenario: Rechazar dos citas traslapadas del mismo cliente con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El cliente ya tiene una cita en ese horario"
      Y la agenda de "Luis" el "2026-12-07" tiene 0 cita(s)

    @1.1.6
    Escenario: Permitir dos citas consecutivas del mismo cliente con especialistas distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:30"
      Entonces el registro es "aceptado"

    @1.1.6
    Escenario: Un registro rechazado no deja rastro en la agenda
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "Horario ocupado"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)
      Y no se genera ningún código de reserva

    # 1.1.7. Emitir el comprobante de la cita
    @1.1.7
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

    @1.1.7
    Esquema del escenario: La hora de fin depende de la duración del servicio
      Cuando registro una cita presencial para "Marta" de "<servicio>" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el comprobante muestra:
        | campo | valor |
        | fin   | <fin> |

      Ejemplos:
        | servicio | fin   |
        | Corte    | 10:30 |
        | Tinte    | 11:30 |

    @1.1.7
    Escenario: Los códigos son consecutivos y distintos
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el código de la cita de "Marta" es "R-0001"
      Y el código de la cita de "Pedro" es "R-0002"

    @1.1.7
    Escenario: Una cita rechazada no consume un código
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" intentó registrar una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando registro una cita presencial para "Lucía" de "Corte" con "Ana" el "2026-12-07" a las "10:30"
      Entonces el comprobante tiene un código con formato "R-NNNN"
      Y el código de la cita de "Lucía" es "R-0002"

    @1.1.7
    Escenario: Consultar una cita con su código
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando consulto la cita "R-0001"
      Entonces el sistema muestra la cita de "Marta" el "2026-12-07" a las "10:00"

    @1.1.7
    Escenario: Consultar un código que no existe
      Cuando consulto la cita "R-9999"
      Entonces la operación es rechazada por "Código de reserva no encontrado"
