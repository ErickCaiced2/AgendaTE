# language: es
@objetivo-6 @capacidad-6.3
Característica: Reportes de gestión
  Como administrador del salón
  Quiero un reporte de citas y un mapa con la posición del personal
  Para tomar decisiones con información confiable

  # Reglas: R23 solo el administrador consulta los reportes
  #         La tasa de cancelación = canceladas / total de citas del rango (un decimal)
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

  # 6.3.1. Generar reporte de citas
  @6.3.1
  Escenario: Reporte de citas de un rango de fechas
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que "Lucía" reservó "Corte" con "Luis" el "2026-12-09" a las "10:00"
    Y que "Mario" reservó "Corte" con "Luis" el "2026-12-10" a las "10:00"
    Y que "Mario" canceló su última reserva
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el reporte indica 4 cita(s): 3 confirmada(s) y 1 cancelada(s)
    Y la tasa de cancelación es 25%
    Y el reporte por servicio es:
      | servicio | citas |
      | Corte    | 2     |
      | Tinte    | 1     |
    Y el reporte por especialista es:
      | especialista | citas |
      | Ana          | 2     |
      | Luis         | 1     |

  @6.3.1
  Escenario: Reporte de un rango sin citas
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el sistema informa "No hay citas en el periodo"

  @6.3.1
  Escenario: Las citas fuera del rango no se cuentan
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-14" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces el sistema informa "No hay citas en el periodo"

  @6.3.1
  Esquema del escenario: El rango incluye los días de inicio y fin
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-11" a las "10:00"
    Cuando consulto el reporte de citas del "<desde>" al "<hasta>"
    Entonces el reporte indica <total> cita(s): <total> confirmada(s) y 0 cancelada(s)

    Ejemplos:
      | desde      | hasta      | total |
      | 2026-12-07 | 2026-12-07 | 1     |
      | 2026-12-11 | 2026-12-11 | 1     |
      | 2026-12-07 | 2026-12-11 | 2     |

  @6.3.1
  Escenario: Redondear la tasa de cancelación a un decimal
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Y que "Lucía" reservó "Corte" con "Ana" el "2026-12-07" a las "12:00"
    Y que "Lucía" canceló su última reserva
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces la tasa de cancelación es 33.3%

  @6.3.1
  Escenario: Sin cancelaciones la tasa es cero
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces la tasa de cancelación es 0%

  @6.3.1
  Escenario: Las citas canceladas no cuentan por servicio ni por especialista
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Y que "Pedro" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-07"
    Entonces el reporte por servicio es:
      | servicio | citas |
      | Corte    | 1     |
    Y el reporte por especialista es:
      | especialista | citas |
      | Luis         | 1     |

  @6.3.1
  Escenario: Rechazar un rango de fechas invertido
    Cuando consulto el reporte de citas del "2026-12-11" al "2026-12-07"
    Entonces la operación es rechazada por "Rango de fechas inválido"

  @6.3.1
  Escenario: Rechazar el reporte sin ser administrador
    Dado que no soy un administrador
    Cuando consulto el reporte de citas del "2026-12-07" al "2026-12-11"
    Entonces la operación es rechazada por "Acceso denegado"

  # 6.3.2. Ver mapa de posiciones del personal
  @6.3.2
  Escenario: Ver quién está en turno y dónde
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | estado   |
      | Centro | Ana          | en turno |
      | Centro | Luis         | en turno |
      | Norte  | Eva          | en turno |

  @6.3.2
  Escenario: El mapa incluye la ubicación de cada sede
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | x | y |
      | Centro | Ana          | 0 | 0 |
      | Centro | Luis         | 0 | 0 |
      | Norte  | Eva          | 3 | 4 |

  @6.3.2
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

  @6.3.2
  Escenario: Un especialista ausente figura fuera de turno
    Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-07"
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | especialista | estado         |
      | Ana          | fuera de turno |
      | Luis         | en turno       |
      | Eva          | en turno       |

  @6.3.2
  Escenario: Un día no laborable figura fuera de turno
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando consulto el mapa del personal el "2026-12-13" a las "10:30"
    Entonces el mapa muestra:
      | especialista | estado         |
      | Ana          | fuera de turno |
      | Luis         | en turno       |

  @6.3.2
  Escenario: Un festivo de la sede deja a su personal fuera de turno
    Dado que el "2026-12-07" es día festivo en la sede "Centro"
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | estado         |
      | Centro | Ana          | fuera de turno |
      | Centro | Luis         | fuera de turno |
      | Norte  | Eva          | en turno       |

  @6.3.2
  Escenario: Una sede cerrada no aparece en el mapa
    Dado que la sede "Norte" está cerrada
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa no muestra a "Eva"

  @6.3.2
  Escenario: Rechazar el mapa sin ser administrador
    Dado que no soy un administrador
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces la operación es rechazada por "Acceso denegado"
