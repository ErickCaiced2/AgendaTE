# language: es
@objetivo-6 @capacidad-6.3
Característica: Ubicación del personal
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

  # 6.3.1. Ver la posición del personal en el mapa
  @6.3.1
  Escenario: Ver quién está en turno y dónde
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | estado   |
      | Centro | Ana          | en turno |
      | Centro | Luis         | en turno |
      | Norte  | Eva          | en turno |

  @6.3.1
  Escenario: El mapa incluye la ubicación de cada sede
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | x | y |
      | Centro | Ana          | 0 | 0 |
      | Centro | Luis         | 0 | 0 |
      | Norte  | Eva          | 3 | 4 |

  @6.3.1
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

  @6.3.1
  Escenario: Un especialista ausente figura fuera de turno
    Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-07"
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | especialista | estado         |
      | Ana          | fuera de turno |
      | Luis         | en turno       |
      | Eva          | en turno       |

  @6.3.1
  Escenario: Un día no laborable figura fuera de turno
    Dado que "Ana" trabaja los días "lunes a viernes"
    Cuando consulto el mapa del personal el "2026-12-13" a las "10:30"
    Entonces el mapa muestra:
      | especialista | estado         |
      | Ana          | fuera de turno |
      | Luis         | en turno       |

  @6.3.1
  Escenario: Un festivo de la sede deja a su personal fuera de turno
    Dado que el "2026-12-07" es día festivo en la sede "Centro"
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa muestra:
      | sede   | especialista | estado         |
      | Centro | Ana          | fuera de turno |
      | Centro | Luis         | fuera de turno |
      | Norte  | Eva          | en turno       |

  @6.3.1
  Escenario: Una sede cerrada no aparece en el mapa
    Dado que la sede "Norte" está cerrada
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces el mapa no muestra a "Eva"

  @6.3.1
  Escenario: Rechazar el mapa sin ser administrador
    Dado que no soy un administrador
    Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
    Entonces la operación es rechazada por "Acceso denegado"
