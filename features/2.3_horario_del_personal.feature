# language: es
@objetivo-2 @capacidad-2.3
Característica: Horario del personal
  Como administrador de la cadena
  Quiero definir jornadas, días laborables, festivos, ausencias y descansos del personal
  Para que solo se den citas en horas en que alguien realmente trabaja y se sepa quién está en cada sede

  Regla: Jornada y días laborables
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

    # 2.3.1. Definir la jornada de un especialista
    @2.3.1
    Escenario: Definir una nueva jornada
      Cuando defino la jornada de "Ana" de "10:00" a "16:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "10:00" a "16:00"

    @2.3.1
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

    @2.3.1
    Escenario: Los horarios libres siguen la nueva jornada
      Dado que "Ana" tiene la jornada de "10:00" a "11:30"
      Cuando intento consultar los horarios libres de "Ana" para "Corte" el "2026-12-07"
      Entonces los horarios libres de "Ana" son "10:00, 10:30, 11:00"

    @2.3.1
    Escenario: La jornada de un especialista no afecta a los demás
      Dado que "Ana" tiene la jornada de "10:00" a "16:00"
      Entonces la jornada de "Luis" es de "09:00" a "13:00"

    @2.3.1
    Esquema del escenario: Rechazar una jornada inválida
      Cuando defino la jornada de "Ana" de "<entrada>" a "<salida>"
      Entonces la operación es rechazada por "Jornada inválida"
      Y la jornada de "Ana" es de "09:00" a "18:00"

      Ejemplos:
        | entrada | salida |
        | 18:00   | 09:00  |
        | 09:00   | 09:00  |

    @2.3.1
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

    @2.3.1
    Escenario: Rechazar una jornada que deja citas fuera indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es rechazada por "Hay citas futuras fuera de la nueva jornada"
      Y la jornada de "Ana" es de "09:00" a "18:00"

    @2.3.1
    Escenario: Una cita cancelada no impide cambiar la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "11:00" a "18:00"

    @2.3.1
    Escenario: Una cita que ya pasó no impide cambiar la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "11:00" a "18:00"

    @2.3.1
    Escenario: Las alternativas respetan la nueva jornada
      Dado que "Luis" tiene la jornada de "09:00" a "10:30"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "09:00"
      Cuando intento consultar la disponibilidad de "Luis" para "Corte" el "2026-12-07" a las "09:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 09:00 |
        | Luis         | 2026-12-07 | 09:30 |
        | Luis         | 2026-12-07 | 10:00 |

    @2.3.1
    Escenario: Rechazar definir la jornada de un especialista que no existe
      Cuando defino la jornada de "Pedro" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.3.1
    Escenario: Rechazar definir la jornada sin ser administrador
      Dado que no soy un administrador
      Cuando defino la jornada de "Ana" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Acceso denegado"
      Y la jornada de "Ana" es de "09:00" a "18:00"

    # 2.3.2. Programar los días laborables
    @2.3.2
    Escenario: Programar los días laborables de un especialista
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"
      Y "Ana" está disponible para "Corte" el "2026-12-11" a las "10:00"

    @2.3.2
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

    @2.3.2
    Escenario: Volver a programar todos los días reabre los días quitados
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando programo los días laborables de "Ana" como "lunes a domingo"
      Entonces "Ana" está disponible para "Corte" el "2026-12-12" a las "10:00"

    @2.3.2
    Escenario: Los días laborables de un especialista no afectan a los demás
      Dado que "Ana" trabaja los días "lunes a viernes"
      Entonces "Luis" está disponible para "Corte" el "2026-12-12" a las "10:00"

    @2.3.2
    Escenario: Rechazar quitar un día laborable que tiene citas futuras
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es rechazada por "Hay citas futuras en los días que se quitan"
      Y "Ana" está disponible para "Corte" el "2026-12-12" a las "11:00"

    @2.3.2
    Escenario: Mantener un día laborable con citas futuras es válido
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" está disponible para "Corte" el "2026-12-07" a las "11:00"
      Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"

    @2.3.2
    Escenario: Una cita cancelada no impide quitar un día laborable
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

    @2.3.2
    Escenario: Una cita que ya pasó no impide quitar un día laborable
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Y que la fecha y hora actual es "2026-12-13" a las "09:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

    @2.3.2
    Escenario: Las alternativas respetan los días no laborables
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-12" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-12 | 10:00 |

    @2.3.2
    Escenario: Rechazar programar los días laborables de un especialista que no existe
      Cuando programo los días laborables de "Pedro" como "lunes a viernes"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.3.2
    Escenario: Rechazar programar días laborables sin ser administrador
      Dado que no soy un administrador
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Ana" está disponible para "Corte" el "2026-12-12" a las "10:00"

  Regla: Festivos y ausencias
    Como administrador del salón
    Quiero declarar los días festivos de la sede y registrar las ausencias del personal
    Para que no se registren citas cuando el salón o el especialista no atienden

    # Reglas: R2 no se atiende en días festivos de la sede
    #         R20 una ausencia no se registra si el especialista tiene citas confirmadas en esas fechas
    #         R21 un festivo no se declara si hay citas confirmadas ese día
    #         R23 solo el administrador modifica el calendario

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

    # 2.3.3. Declarar y quitar festivos
    @2.3.3
    Escenario: Declarar un día festivo
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo
      Y "Ana" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

    @2.3.3
    Escenario: Un festivo cierra la sede para todos los especialistas
      Cuando declaro festivo el "2026-12-25"
      Entonces "Luis" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

    @2.3.3
    Escenario: Un festivo no afecta a los días vecinos
      Cuando declaro festivo el "2026-12-25"
      Entonces "Ana" está disponible para "Corte" el "2026-12-24" a las "10:00"
      Y "Ana" está disponible para "Corte" el "2026-12-26" a las "10:00"

    @2.3.3
    Escenario: No se puede registrar una cita en un día festivo
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Entonces el registro es rechazado por "Día festivo"

    @2.3.3
    Escenario: Las alternativas saltan el día festivo
      Dado que el "2026-12-24" es día festivo en la sede "Centro"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-24" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-25 | 09:00 |

    @2.3.3
    Escenario: Rechazar declarar festivo un día con citas confirmadas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "Hay citas confirmadas ese día"
      Y el "2026-12-25" no figura como festivo

    @2.3.3
    Escenario: Declarar festivo un día cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo

    @2.3.3
    Escenario: Las citas de otros días no impiden declarar un festivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-24" a las "10:00"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo

    @2.3.3
    Escenario: Rechazar declarar festivo un día que ya lo es
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "El día ya es festivo"

    @2.3.3
    Escenario: Quitar un festivo vuelve a abrir el día
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" no figura como festivo
      Y "Ana" está disponible para "Corte" el "2026-12-25" a las "10:00"

    @2.3.3
    Escenario: Rechazar quitar un festivo que no existe
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es rechazada por "El día no es festivo"

    @2.3.3
    Escenario: Rechazar declarar un festivo sin ser administrador
      Dado que no soy un administrador
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el "2026-12-25" no figura como festivo

    @2.3.3
    Escenario: Rechazar quitar un festivo sin ser administrador
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Y que no soy un administrador
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el "2026-12-25" figura como festivo

    # 2.3.4. Registrar ausencias de un especialista
    @2.3.4
    Esquema del escenario: Ausencia de Ana del 2026-12-14 al 2026-12-18
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "10:00"
      Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

      Ejemplos:
        | fecha      | resultado     | motivo                       |
        | 2026-12-13 | disponible    | ninguno                      |
        | 2026-12-14 | no disponible | El especialista está ausente |
        | 2026-12-16 | no disponible | El especialista está ausente |
        | 2026-12-18 | no disponible | El especialista está ausente |
        | 2026-12-19 | disponible    | ninguno                      |

    @2.3.4
    Escenario: Registrar la ausencia de un especialista
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)
      Y "Ana" no está disponible para "Corte" el "2026-12-16" a las "10:00" por "El especialista está ausente"

    @2.3.4
    Escenario: Registrar la ausencia de un solo día
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-14"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-14" a las "10:00" por "El especialista está ausente"
      Y "Ana" está disponible para "Corte" el "2026-12-15" a las "10:00"

    @2.3.4
    Escenario: La ausencia de un especialista no afecta a los demás
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
      Entonces "Luis" está disponible para "Corte" el "2026-12-16" a las "10:00"

    @2.3.4
    Escenario: Durante la ausencia las alternativas ofrecen a otro especialista
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-16" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-16 | 10:00 |

    @2.3.4
    Escenario: Se pueden registrar varias ausencias
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-15"
      Cuando registro la ausencia de "Ana" del "2026-12-21" al "2026-12-22"
      Entonces "Ana" tiene 2 ausencia(s) registrada(s)

    @2.3.4
    Escenario: Rechazar una ausencia con rango de fechas invertido
      Cuando registro la ausencia de "Ana" del "2026-12-18" al "2026-12-14"
      Entonces la operación es rechazada por "Rango de fechas inválido"
      Y "Ana" tiene 0 ausencia(s) registrada(s)

    @2.3.4
    Esquema del escenario: Ausencia del 2026-12-14 al 2026-12-18 con una cita confirmada de Ana
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "<cita>" a las "10:00"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | cita       | resultado |
        | 2026-12-13 | aceptada  |
        | 2026-12-14 | rechazada |
        | 2026-12-18 | rechazada |
        | 2026-12-19 | aceptada  |

    @2.3.4
    Escenario: Rechazar una ausencia que cubre citas confirmadas indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es rechazada por "El especialista tiene citas en esas fechas"
      Y "Ana" tiene 0 ausencia(s) registrada(s)

    @2.3.4
    Escenario: Una cita cancelada no impide registrar la ausencia
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)

    @2.3.4
    Escenario: Las citas de otro especialista no impiden registrar la ausencia
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-16" a las "10:00"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)

    @2.3.4
    Escenario: Rechazar la ausencia de un especialista que no existe
      Cuando registro la ausencia de "Pedro" del "2026-12-14" al "2026-12-18"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.3.4
    Escenario: Rechazar registrar una ausencia sin ser administrador
      Dado que no soy un administrador
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Ana" tiene 0 ausencia(s) registrada(s)

  Regla: Descansos y eventos recurrentes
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

    # 2.3.5. Crear un evento recurrente
    @2.3.5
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

    @2.3.5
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

    @2.3.5
    Escenario: Crear un evento recurrente
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)
      Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "13:00" por "Horario bloqueado"

    @2.3.5
    Escenario: No se puede registrar una cita en el horario de un descanso
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Entonces el registro es rechazado por "Horario bloqueado"

    @2.3.5
    Escenario: Un evento recurrente no afecta a los demás especialistas
      Dado que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
      Entonces "Luis" está disponible para "Corte" el "2026-12-07" a las "10:00"

    @2.3.5
    Escenario: Un especialista puede tener varios eventos con distinto nombre
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Capacitación" de "Ana" de "10:00" a "11:00" todos los días
      Entonces "Ana" tiene 2 evento(s) recurrente(s)

    @2.3.5
    Escenario: Dos especialistas pueden tener un evento con el mismo nombre
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Almuerzo" de "Luis" de "11:00" a "12:00" todos los días
      Entonces la operación es aceptada
      Y "Luis" tiene 1 evento(s) recurrente(s)
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.3.5
    Escenario: Rechazar un evento recurrente duplicado
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "15:00" a "16:00" todos los días
      Entonces la operación es rechazada por "El evento ya existe"
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.3.5
    Esquema del escenario: Rechazar un evento con horario inválido
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "<desde>" a "<hasta>" todos los días
      Entonces la operación es rechazada por "Horario del evento inválido"

      Ejemplos:
        | desde | hasta |
        | 14:00 | 13:00 |
        | 13:00 | 13:00 |

    @2.3.5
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

    @2.3.5
    Escenario: Rechazar un evento que choca con una cita confirmada indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "Hay citas confirmadas en el horario del evento"
      Y "Ana" tiene 0 evento(s) recurrente(s)

    @2.3.5
    Escenario: Un evento semanal no choca con citas de otros días
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "09:00"
      Cuando creo el evento recurrente "Reunión" de "Ana" de "09:00" a "10:00" los días "lunes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "09:00" por "Horario bloqueado"
      Y "Ana" está disponible para "Corte" el "2026-12-14" a las "10:00"

    @2.3.5
    Escenario: Una cita cancelada no impide crear el evento
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Y que se canceló la cita de "Marta"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.3.5
    Escenario: Una cita que ya pasó no impide crear el evento
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.3.5
    Escenario: Las alternativas respetan el descanso del especialista
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "13:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 12:30 |
        | Ana          | 2026-12-07 | 12:00 |
        | Ana          | 2026-12-07 | 14:00 |

    @2.3.5
    Escenario: Rechazar crear un evento para un especialista que no existe
      Cuando creo el evento recurrente "Almuerzo" de "Pedro" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "El especialista no existe"

    @2.3.5
    Escenario: Rechazar crear eventos sin ser administrador
      Dado que no soy un administrador
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Ana" tiene 0 evento(s) recurrente(s)

    # 2.3.6. Eliminar un evento recurrente
    @2.3.6
    Escenario: Eliminar un evento recurrente libera el horario
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces la operación es aceptada
      Y "Ana" tiene 0 evento(s) recurrente(s)
      Y "Ana" está disponible para "Corte" el "2026-12-07" a las "13:00"

    @2.3.6
    Escenario: Después de eliminar el evento se puede registrar una cita en ese horario
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Y que se eliminó el evento recurrente "Almuerzo" de "Ana"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Entonces el registro es "aceptado"

    @2.3.6
    Escenario: Eliminar un evento no afecta a los otros eventos del especialista
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Y que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces "Ana" no está disponible para "Corte" el "2026-12-07" a las "10:00" por "Horario bloqueado"
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.3.6
    Escenario: Eliminar un evento de un especialista no afecta al evento del mismo nombre de otro
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
      Y que "Luis" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces "Luis" no está disponible para "Corte" el "2026-12-07" a las "11:00" por "Horario bloqueado"

    @2.3.6
    Escenario: Rechazar eliminar un evento que no existe
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces la operación es rechazada por "El evento no existe"

    @2.3.6
    Escenario: Rechazar eliminar un evento de un especialista que no existe
      Cuando elimino el evento recurrente "Almuerzo" de "Pedro"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.3.6
    Escenario: Rechazar eliminar eventos sin ser administrador
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Y que no soy un administrador
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Ana" tiene 1 evento(s) recurrente(s)

  Regla: Ubicación del personal
    Como administrador del salón
    Quiero ver quién está en turno y en qué sede se encuentra cada especialista
    Para saber en cada momento dónde está el personal de la cadena

    # Reglas: R23 solo el administrador consulta el mapa del personal
    #         El mapa muestra a cada especialista "en turno" o "fuera de turno" en un momento dado:
    #         está en turno si ese día trabaja (no es festivo, ni ausencia, ni día no laborable)
    #         y el momento cae dentro de su jornada; las sedes cerradas no aparecen.
    # Calendario de referencia: 2026-12-07 es lunes y 2026-12-13 es domingo.

    Antecedentes:
      Dado la cadena de salones con las sedes:
        | nombre | ciudad | x | y |
        | Centro | Zúrich | 0 | 0 |
        | Norte  | Zúrich | 3 | 4 |
      Y la sede "Centro" ofrece los servicios:
        | servicio | duracion_min | tipo    |
        | Corte    | 30           | Cabello |
        | Tinte    | 90           | Cabello |
      Y la sede "Norte" ofrece los servicios:
        | servicio | duracion_min | tipo    |
        | Corte    | 30           | Cabello |
      Y la sede "Centro" tiene los especialistas:
        | nombre | servicios    | entrada | salida |
        | Ana    | Corte, Tinte | 09:00   | 18:00  |
        | Luis   | Corte        | 09:00   | 13:00  |
      Y la sede "Norte" tiene los especialistas:
        | nombre | servicios | entrada | salida |
        | Eva    | Corte     | 10:00   | 16:00  |
      Y que la fecha y hora actual es "2026-12-02" a las "09:00"
      Y que soy un administrador

    # 2.3.7. Ver la posición del personal en el mapa
    @2.3.7
    Escenario: Ver quién está en turno y dónde
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | estado   |
        | Centro | Ana          | en turno |
        | Centro | Luis         | en turno |
        | Norte  | Eva          | en turno |

    @2.3.7
    Escenario: El mapa incluye la ubicación de cada sede
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | x | y |
        | Centro | Ana          | 0 | 0 |
        | Centro | Luis         | 0 | 0 |
        | Norte  | Eva          | 3 | 4 |

    @2.3.7
    Esquema del escenario: Turnos a lo largo del día
      Cuando consulto el mapa del personal el "2026-12-07" a las "<hora>"
      Entonces el mapa muestra:
        | especialista | estado   |
        | Ana          | <ana>    |
        | Eva          | <eva>    |
        | Luis         | <luis>   |

      Ejemplos:
        | hora  | ana            | eva            | luis           |
        | 08:59 | fuera de turno | fuera de turno | fuera de turno |
        | 09:00 | en turno       | fuera de turno | en turno       |
        | 10:00 | en turno       | en turno       | en turno       |
        | 13:00 | en turno       | en turno       | fuera de turno |
        | 16:00 | en turno       | fuera de turno | fuera de turno |
        | 18:00 | fuera de turno | fuera de turno | fuera de turno |

    @2.3.7
    Escenario: Un especialista ausente figura fuera de turno
      Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-07"
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | especialista | estado         |
        | Ana          | fuera de turno |
        | Luis         | en turno       |
        | Eva          | en turno       |

    @2.3.7
    Escenario: Un día no laborable figura fuera de turno
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando consulto el mapa del personal el "2026-12-13" a las "10:30"
      Entonces el mapa muestra:
        | especialista | estado         |
        | Ana          | fuera de turno |
        | Luis         | en turno       |

    @2.3.7
    Escenario: Un festivo de la sede deja a su personal fuera de turno
      Dado que el "2026-12-07" es día festivo en la sede "Centro"
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | estado         |
        | Centro | Ana          | fuera de turno |
        | Centro | Luis         | fuera de turno |
        | Norte  | Eva          | en turno       |

    @2.3.7
    Escenario: Una sede cerrada no aparece en el mapa
      Dado que la sede "Norte" está cerrada
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa no muestra a "Eva"

    @2.3.7
    Escenario: Rechazar el mapa sin ser administrador
      Dado que no soy un administrador
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces la operación es rechazada por "Acceso denegado"
