# language: es
@objetivo-6 @capacidad-6.1
Característica: Reporte de citas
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

  # 6.1.1. Generar el reporte de citas por rango de fechas
  @6.1.1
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

  @6.1.1
  Escenario: El reporte cuenta las citas por canal de registro
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Y que registré una cita telefónica para "Lucía" de "Corte" con "Ana" el "2026-12-07" a las "12:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces el reporte por canal es:
      | canal      | citas |
      | presencial | 1     |
      | telefónica | 2     |

  @6.1.1
  Escenario: El reporte por canal incluye las citas canceladas
    Dado que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Y que se canceló la cita de "Pedro"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces el reporte por canal es:
      | canal      | citas |
      | telefónica | 1     |

  @6.1.1
  Escenario: Reporte de un rango sin citas
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el sistema informa "No hay citas en el periodo"

  @6.1.1
  Escenario: Las citas fuera del rango no se cuentan
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-14" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el sistema informa "No hay citas en el periodo"

  @6.1.1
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

  @6.1.1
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

  @6.1.1
  Escenario: Una cita reprogramada se cuenta en su nueva fecha
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-14" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el sistema informa "No hay citas en el periodo"

  @6.1.1
  Escenario: Rechazar un rango de fechas invertido
    Cuando consulto el reporte de citas del "2026-12-11" al "2026-12-07"
    Entonces la operación es rechazada por "Rango de fechas inválido"

  @6.1.1
  Escenario: Rechazar el reporte sin ser administrador
    Dado que no soy un administrador
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "Acceso denegado"

  # 6.1.2. Calcular la tasa de cancelación
  @6.1.2
  Escenario: Calcular la tasa de cancelación
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que "Lucía" tiene registrada una cita de "Corte" con "Luis" el "2026-12-09" a las "10:00"
    Y que "Mario" tiene registrada una cita de "Corte" con "Luis" el "2026-12-10" a las "10:00"
    Y que se canceló la cita de "Mario"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces la tasa de cancelación es 25%

  @6.1.2
  Escenario: Redondear la tasa de cancelación a un decimal
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Y que "Lucía" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "12:00"
    Y que se canceló la cita de "Lucía"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces la tasa de cancelación es 33.3%

  @6.1.2
  Escenario: Sin cancelaciones la tasa es cero
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces la tasa de cancelación es 0%

  @6.1.2
  Escenario: Si todas las citas se cancelan la tasa es del cien por ciento
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces la tasa de cancelación es 100%

  @6.1.2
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

  @6.1.2
  Escenario: Una cita reprogramada no cuenta como cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces la tasa de cancelación es 0%
