# language: es
@objetivo-4 @capacidad-4.1
Característica: Reportes por sede
  Como administrador de la cadena
  Quiero obtener el reporte de citas y las horas del personal
  Para ver cuánto rinde cada sede sin estar en ella

  Regla: Reporte de citas
    Como administrador del salón
    Quiero un reporte de las citas de un periodo, con su tasa de cancelación
    Para saber cuánto se atiende, por qué canal llegan las citas y cuántas se pierden

    # Reglas: R23 solo el administrador consulta los reportes
    #         R36 el reporte cuenta todas las citas del rango por canal y separa las canceladas según
    #             su origen (cliente o salón); por servicio y por especialista cuenta solo las confirmadas
    #         La tasa de cancelación = canceladas / total de citas del rango, con un decimal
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
      Y que soy el personal "Rosa"

    # 4.1.1. Generar el reporte de citas por rango de fechas
    @4.1.1
    Escenario: Reporte de citas de un rango de fechas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que "Lucía" tiene registrada una cita de "Corte" con "Luis" el "2026-12-09" a las "10:00"
      Y que "Mario" tiene registrada una cita de "Corte" con "Luis" el "2026-12-10" a las "10:00"
      Y que se canceló la cita de "Mario"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces el reporte indica 4 cita(s): 3 confirmada(s) y 1 cancelada(s)
      Y el reporte por servicio es:
        | servicio | citas |
        | Corte    | 2     |
        | Tinte    | 1     |
      Y el reporte por especialista es:
        | especialista | citas |
        | Ana          | 2     |
        | Luis         | 1     |

    @4.1.1
    Escenario: El reporte cuenta las citas por canal de registro
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Y que registré una cita telefónica para "Lucía" de "Corte" con "Ana" el "2026-12-07" a las "12:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces el reporte por canal es:
        | canal      | citas |
        | presencial | 1     |
        | telefónica | 2     |

    @4.1.1
    Escenario: El reporte por canal incluye las citas canceladas
      Dado que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Y que se canceló la cita de "Pedro"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces el reporte por canal es:
        | canal      | citas |
        | telefónica | 1     |

    @4.1.1
    Escenario: Reporte de un rango sin citas
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces el sistema informa "No hay citas en el periodo"

    @4.1.1
    Escenario: Las citas fuera del rango no se cuentan
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-14" a las "10:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces el sistema informa "No hay citas en el periodo"

    @4.1.1
    Esquema del escenario: El rango incluye los días de inicio y fin
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-11" a las "10:00"
      Cuando consulto el reporte de citas del "<desde>" al "<hasta>"
      Entonces el reporte indica <total> cita(s): <total> confirmada(s) y 0 cancelada(s)

      Ejemplos:
        | desde      | hasta      | total |
        | 2026-12-07 | 2026-12-07 | 1     |
        | 2026-12-11 | 2026-12-11 | 1     |
        | 2026-12-07 | 2026-12-11 | 2     |
        | 2026-12-08 | 2026-12-10 | 0     |

    @4.1.1
    Escenario: Las citas canceladas no cuentan por servicio ni por especialista
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces el reporte por servicio es:
        | servicio | citas |
        | Corte    | 1     |
      Y el reporte por especialista es:
        | especialista | citas |
        | Luis         | 1     |

    @4.1.1
    Escenario: Una cita reprogramada se cuenta en su nueva fecha
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reprogramó la cita de "Marta" para el "2026-12-14" a las "10:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces el sistema informa "No hay citas en el periodo"

    @4.1.1
    Escenario: Rechazar un rango de fechas invertido
      Cuando consulto el reporte de citas del "2026-12-11" al "2026-12-07"
      Entonces la operación es rechazada por "Rango de fechas inválido"

    @4.1.1
    Escenario: Rechazar el reporte sin ser administrador
      Dado que no soy un administrador
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces la operación es rechazada por "Acceso denegado"

    # 4.1.2. Calcular la tasa de cancelación
    @4.1.2
    Escenario: Calcular la tasa de cancelación
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que "Lucía" tiene registrada una cita de "Corte" con "Luis" el "2026-12-09" a las "10:00"
      Y que "Mario" tiene registrada una cita de "Corte" con "Luis" el "2026-12-10" a las "10:00"
      Y que se canceló la cita de "Mario"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces la tasa de cancelación es 25%

    @4.1.2
    Escenario: Redondear la tasa de cancelación a un decimal
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Y que "Lucía" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "12:00"
      Y que se canceló la cita de "Lucía"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces la tasa de cancelación es 33.3%

    @4.1.2
    Escenario: Sin cancelaciones la tasa es cero
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces la tasa de cancelación es 0%

    @4.1.2
    Escenario: Si todas las citas se cancelan la tasa es del cien por ciento
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces la tasa de cancelación es 100%

    @4.1.2
    Escenario: La tasa separa las cancelaciones del cliente y las del salón
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Y que "Lucía" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "12:00"
      Y que se canceló la cita de "Marta"
      Y que el salón canceló la cita de "Pedro"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
      Entonces las cancelaciones del reporte por origen son:
        | origen  | citas |
        | cliente | 1     |
        | salón   | 1     |
      Y la tasa de cancelación es 66.7%

    @4.1.2
    Escenario: Una cita reprogramada no cuenta como cancelada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "10:00"
      Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
      Entonces la tasa de cancelación es 0%

  Regla: Horas trabajadas del personal
    Como administrador del salón
    Quiero conocer las horas programadas y atendidas de cada especialista y su ocupación
    Para planificar la operación y repartir mejor la carga de trabajo

    # Reglas: R23 solo el administrador consulta las horas trabajadas
    #         R26 horas atendidas = citas confirmadas ya terminadas; horas programadas = jornada de
    #             los días laborables sin festivos ni ausencias; ocupación = atendidas / programadas,
    #             con un decimal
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

    # 4.1.3. Calcular las horas programadas y atendidas
    @4.1.3
    Escenario: Horas de una semana
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 3 cita(s), 2.5 horas atendidas y 45 horas programadas

    @4.1.3
    Escenario: Un festivo reduce las horas programadas
      Dado que el "2026-12-10" es día festivo en la sede "Centro"
      Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 1 cita(s), 1.5 horas atendidas y 36 horas programadas

    @4.1.3
    Escenario: Una ausencia reduce las horas programadas
      Dado que "Ana" tiene una ausencia del "2026-12-09" al "2026-12-10"
      Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 1 cita(s), 1.5 horas atendidas y 27 horas programadas

    @4.1.3
    Escenario: Los días no laborables no suman horas programadas
      Dado que "Ana" trabaja los días "lunes a viernes"
      Y que la fecha y hora actual es "2026-12-14" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-13"
      Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

    @4.1.3
    Escenario: La jornada definida cambia las horas programadas
      Dado que "Ana" tiene la jornada de "10:00" a "16:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 30 horas programadas

    @4.1.3
    Escenario: Las citas canceladas no cuentan como horas atendidas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

    @4.1.3
    Esquema del escenario: Una cita del 2026-12-07 de 10:00 a 11:30 cuenta como atendida al terminar
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-07" a las "<hora>"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-07"
      Entonces el reporte de horas indica <citas> cita(s), <atendidas> horas atendidas y 9 horas programadas

      Ejemplos:
        | hora  | citas | atendidas |
        | 11:00 | 0     | 0         |
        | 11:29 | 0     | 0         |
        | 11:30 | 1     | 1.5       |

    @4.1.3
    Escenario: Las citas fuera del rango no cuentan
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-14" a las "10:00"
      Y que la fecha y hora actual es "2026-12-20" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

    @4.1.3
    Escenario: Las horas se calculan por cada especialista
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 1 cita(s), 0.5 horas atendidas y 20 horas programadas

    @4.1.3
    Escenario: Las citas de otros especialistas no suman horas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 1 cita(s), 0.5 horas atendidas y 20 horas programadas

    @4.1.3
    Escenario: Rechazar un rango de fechas invertido
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-11" al "2026-12-07"
      Entonces la operación es rechazada por "Rango de fechas inválido"

    @4.1.3
    Escenario: Rechazar las horas de un especialista que no existe
      Cuando consulto las horas trabajadas de "Eva" del "2026-12-07" al "2026-12-11"
      Entonces la operación es rechazada por "El especialista no existe"

    @4.1.3
    Escenario: Rechazar consultar las horas sin ser administrador
      Dado que no soy un administrador
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces la operación es rechazada por "Acceso denegado"

    # 4.1.4. Calcular la ocupación de un especialista
    @4.1.4
    Escenario: Ocupación de una semana
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces la ocupación es 5.6%

    @4.1.4
    Escenario: Un festivo aumenta la ocupación
      Dado que el "2026-12-10" es día festivo en la sede "Centro"
      Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
      Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces la ocupación es 6.9%

    @4.1.4
    Escenario: Sin citas atendidas la ocupación es cero
      Dado que la fecha y hora actual es "2026-12-14" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces la ocupación es 0%

    @4.1.4
    Escenario: Sin horas programadas la ocupación es cero
      Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-11"
      Y que la fecha y hora actual es "2026-12-14" a las "09:00"
      Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
      Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 0 horas programadas
      Y la ocupación es 0%

    @4.1.4
    Escenario: Ocupación completa de un día
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "09:00"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "09:30"
      Y que "Lucía" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que "Mario" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:30"
      Y que "Rosa" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "11:00"
      Y que "Eva" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "11:30"
      Y que "Juan" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "12:00"
      Y que "Ines" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "12:30"
      Y que la fecha y hora actual es "2026-12-12" a las "09:00"
      Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-07"
      Entonces la ocupación es 100%
