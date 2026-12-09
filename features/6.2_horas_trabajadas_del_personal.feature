# language: es
@objetivo-6 @capacidad-6.2
Característica: Horas trabajadas del personal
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

  # 6.2.1. Calcular las horas programadas y atendidas
  @6.2.1
  Escenario: Horas de una semana
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 3 cita(s), 2.5 horas atendidas y 45 horas programadas

  @6.2.1
  Escenario: Un festivo reduce las horas programadas
    Dado que el "2026-12-10" es día festivo en la sede "Centro"
    Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 1.5 horas atendidas y 36 horas programadas

  @6.2.1
  Escenario: Una ausencia reduce las horas programadas
    Dado que "Ana" tiene una ausencia del "2026-12-09" al "2026-12-10"
    Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 1.5 horas atendidas y 27 horas programadas

  @6.2.1
  Escenario: Los días no laborables no suman horas programadas
    Dado que "Ana" trabaja los días "lunes a viernes"
    Y que la fecha y hora actual es "2026-12-14" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-13"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

  @6.2.1
  Escenario: La jornada definida cambia las horas programadas
    Dado que "Ana" tiene la jornada de "10:00" a "16:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 30 horas programadas

  @6.2.1
  Escenario: Las citas canceladas no cuentan como horas atendidas
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

  @6.2.1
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

  @6.2.1
  Escenario: Las citas fuera del rango no cuentan
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-14" a las "10:00"
    Y que la fecha y hora actual es "2026-12-20" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

  @6.2.1
  Escenario: Las horas se calculan por cada especialista
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 0.5 horas atendidas y 20 horas programadas

  @6.2.1
  Escenario: Las citas de otros especialistas no suman horas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 0.5 horas atendidas y 20 horas programadas

  @6.2.1
  Escenario: Rechazar un rango de fechas invertido
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-11" al "2026-12-07"
    Entonces la operación es rechazada por "Rango de fechas inválido"

  @6.2.1
  Escenario: Rechazar las horas de un especialista que no existe
    Cuando consulto las horas trabajadas de "Eva" del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "El especialista no existe"

  @6.2.1
  Escenario: Rechazar consultar las horas sin ser administrador
    Dado que no soy un administrador
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "Acceso denegado"

  # 6.2.2. Calcular la ocupación de un especialista
  @6.2.2
  Escenario: Ocupación de una semana
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces la ocupación es 5.6%

  @6.2.2
  Escenario: Un festivo aumenta la ocupación
    Dado que el "2026-12-10" es día festivo en la sede "Centro"
    Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces la ocupación es 6.9%

  @6.2.2
  Escenario: Sin citas atendidas la ocupación es cero
    Dado que la fecha y hora actual es "2026-12-14" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces la ocupación es 0%

  @6.2.2
  Escenario: Sin horas programadas la ocupación es cero
    Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-11"
    Y que la fecha y hora actual es "2026-12-14" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 0 horas programadas
    Y la ocupación es 0%

  @6.2.2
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
