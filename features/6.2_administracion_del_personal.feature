# language: es
@objetivo-6 @capacidad-6.2
Característica: Administración del personal
  Como administrador del salón
  Quiero gestionar los datos del personal y consultar sus horas trabajadas
  Para planificar la operación y controlar la carga de cada especialista

  # Reglas: R23 solo el administrador gestiona el personal
  #         R24 no se da de baja a un especialista con citas confirmadas futuras
  #         R26 horas atendidas = citas ya terminadas; programadas = jornada de los días laborables
  #             sin festivos ni ausencias; ocupación = atendidas / programadas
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

  # 6.2.1. Gestionar datos del personal
  @6.2.1
  Escenario: Dar de alta a un especialista
    Cuando se da de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es aceptada
    Y "Eva" ofrece "Corte" de "10:00" a "16:00"
    Y "Eva" está disponible para "Corte" el "2026-12-07" a las "10:00"

  @6.2.1
  Escenario: Un especialista nuevo solo atiende dentro de su jornada
    Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Cuando consulto la disponibilidad de "Eva" para "Corte" el "2026-12-07" a las "09:30"
    Entonces el horario no está disponible
    Y el motivo es "Fuera del horario laboral"

  @6.2.1
  Escenario: Rechazar un especialista duplicado
    Cuando se da de alta a "Ana" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es rechazada por "El especialista ya existe"
    Y "Ana" ofrece "Corte, Tinte" de "09:00" a "18:00"

  @6.2.1
  Escenario: Rechazar un especialista con un servicio que la sede no ofrece
    Cuando se da de alta a "Eva" con los servicios "Corte, Masaje" de "10:00" a "16:00"
    Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
    Y "Eva" no forma parte del personal

  @6.2.1
  Esquema del escenario: Validación de la jornada de un especialista nuevo
    Cuando se da de alta a "Eva" con los servicios "Corte" de "<entrada>" a "<salida>"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | entrada | salida | resultado |
      | 09:00   | 18:00  | aceptada  |
      | 09:00   | 09:30  | aceptada  |
      | 18:00   | 09:00  | rechazada |
      | 10:00   | 10:00  | rechazada |

  @6.2.1
  Escenario: Cambiar la jornada de un especialista
    Cuando se cambia la jornada de "Ana" de "10:00" a "16:00"
    Entonces la operación es aceptada
    Y "Ana" ofrece "Corte, Tinte" de "10:00" a "16:00"
    Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "09:00" por "Fuera del horario laboral"

  @6.2.1
  Escenario: Rechazar una jornada que deja citas futuras fuera
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "17:00"
    Cuando se cambia la jornada de "Ana" de "09:00" a "16:00"
    Entonces la operación es rechazada por "Hay citas futuras fuera de la nueva jornada"
    Y "Ana" ofrece "Corte, Tinte" de "09:00" a "18:00"

  @6.2.1
  Escenario: Cambiar la jornada si las citas siguen dentro
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se cambia la jornada de "Ana" de "10:00" a "16:00"
    Entonces la operación es aceptada

  @6.2.1
  Escenario: Rechazar una jornada inválida al modificarla
    Cuando se cambia la jornada de "Ana" de "18:00" a "09:00"
    Entonces la operación es rechazada por "Jornada inválida"

  @6.2.1
  Escenario: Dar de baja a un especialista sin citas
    Cuando se da de baja a "Luis"
    Entonces la operación es aceptada
    Y "Luis" no forma parte del personal
    Y el sistema lista a los especialistas "Ana" para "Corte"

  @6.2.1
  Escenario: Rechazar la baja de un especialista con citas futuras
    Dado que "Marta" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando se da de baja a "Luis"
    Entonces la operación es rechazada por "El especialista tiene citas futuras; reasígnelas antes"
    Y "Luis" forma parte del personal

  @6.2.1
  Escenario: Dar de baja a un especialista después de reasignar sus citas
    Dado que "Marta" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que se reasignó la última reserva de "Marta" a "Ana"
    Cuando se da de baja a "Luis"
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda asignada a "Ana"

  @6.2.1
  Escenario: Rechazar la baja de un especialista que no existe
    Cuando se da de baja a "Eva"
    Entonces la operación es rechazada por "El especialista no existe"

  @6.2.1
  Escenario: Rechazar gestionar el personal sin ser administrador
    Dado que no soy un administrador
    Cuando se da de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Eva" no forma parte del personal

  # 6.2.2. Consultar horas trabajadas
  @6.2.2
  Escenario: Horas trabajadas de una semana
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Marta" reservó "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 3 cita(s), 2.5 horas atendidas y 45 horas programadas
    Y la ocupación es 5.6%

  @6.2.2
  Escenario: Un festivo reduce las horas programadas
    Dado que el "2026-12-10" es día festivo en la sede "Centro"
    Y que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Marta" reservó "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 3 cita(s), 2.5 horas atendidas y 36 horas programadas
    Y la ocupación es 6.9%

  @6.2.2
  Escenario: Una ausencia reduce las horas programadas
    Dado que "Ana" tiene una ausencia del "2026-12-09" al "2026-12-10"
    Y que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 1.5 horas atendidas y 27 horas programadas
    Y la ocupación es 5.6%

  @6.2.2
  Escenario: Los días no laborables no suman horas programadas
    Dado que "Ana" trabaja los días "lunes a viernes"
    Y que la fecha y hora actual es "2026-12-14" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-13"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas
    Y la ocupación es 0%

  @6.2.2
  Escenario: Las citas canceladas no cuentan como horas atendidas
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

  @6.2.2
  Escenario: Las citas que aún no terminan no cuentan como horas atendidas
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "11:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-07"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 9 horas programadas

  @6.2.2
  Escenario: Las citas fuera del rango no cuentan
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-14" a las "10:00"
    Y que la fecha y hora actual es "2026-12-20" a las "09:00"
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 0 cita(s), 0 horas atendidas y 45 horas programadas

  @6.2.2
  Escenario: Las horas se calculan por cada especialista
    Dado que "Marta" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-12" a las "09:00"
    Cuando consulto las horas trabajadas de "Luis" del "2026-12-07" al "2026-12-11"
    Entonces el reporte de horas indica 1 cita(s), 0.5 horas atendidas y 20 horas programadas
    Y la ocupación es 2.5%

  @6.2.2
  Escenario: Rechazar un rango de fechas invertido
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-11" al "2026-12-07"
    Entonces la operación es rechazada por "Rango de fechas inválido"

  @6.2.2
  Escenario: Rechazar horas trabajadas de un especialista que no existe
    Cuando consulto las horas trabajadas de "Eva" del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "El especialista no existe"

  @6.2.2
  Escenario: Rechazar consultar las horas trabajadas sin ser administrador
    Dado que no soy un administrador
    Cuando consulto las horas trabajadas de "Ana" del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "Acceso denegado"
