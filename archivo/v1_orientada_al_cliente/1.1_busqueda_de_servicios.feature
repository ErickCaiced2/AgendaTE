# language: es
@objetivo-1 @capacidad-1.1
Característica: Búsqueda y selección de servicios
  Como cliente del salón
  Quiero buscar servicios por tipo, filtrar las sedes por ubicación y elegir a mi especialista
  Para encontrar rápidamente dónde y con quién reservar

  # Ubicación: ciudad y coordenadas (x, y) en kilómetros; la distancia es en línea recta.
  # Las sedes cerradas no aparecen en ninguna búsqueda.

  Antecedentes:
    Dado la cadena de salones con las sedes:
      | nombre | ciudad   | x  | y  |
      | Centro | Zúrich   | 0  | 0  |
      | Norte  | Zúrich   | 3  | 4  |
      | Lago   | Ginebra  | 30 | 40 |
    Y la sede "Centro" ofrece los servicios:
      | servicio | duracion_min | tipo    |
      | Corte    | 30           | Cabello |
      | Tinte    | 90           | Cabello |
      | Manicura | 60           | Uñas    |
    Y la sede "Norte" ofrece los servicios:
      | servicio  | duracion_min | tipo    |
      | Corte     | 30           | Cabello |
      | Pedicura  | 60           | Uñas    |
    Y la sede "Lago" ofrece los servicios:
      | servicio | duracion_min | tipo    |
      | Corte    | 30           | Cabello |
      | Masaje   | 60           | Spa     |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Eva    | Corte        | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"

  # 1.1.1. Buscar servicios por tipo
  @1.1.1
  Escenario: Buscar servicios por tipo en todas las sedes
    Cuando busco servicios de tipo "Cabello"
    Entonces el sistema muestra los servicios en este orden:
      | sede   | servicio | duracion_min |
      | Centro | Corte    | 30           |
      | Centro | Tinte    | 90           |
      | Lago   | Corte    | 30           |
      | Norte  | Corte    | 30           |

  @1.1.1
  Esquema del escenario: La búsqueda por tipo no distingue mayúsculas
    Cuando busco servicios de tipo "<tipo>"
    Entonces el sistema encuentra <cantidad> servicio(s)

    Ejemplos:
      | tipo    | cantidad |
      | Cabello | 4        |
      | cabello | 4        |
      | CABELLO | 4        |
      | Uñas    | 2        |
      | Spa     | 1        |

  @1.1.1
  Escenario: Buscar un tipo que ninguna sede ofrece
    Cuando busco servicios de tipo "Pestañas"
    Entonces el sistema encuentra 0 servicio(s)
    Y el sistema informa "No se encontraron servicios"

  @1.1.1
  Escenario: Buscar servicios por tipo y ciudad
    Cuando busco en la ciudad "Ginebra" los servicios de tipo "Cabello"
    Entonces el sistema muestra los servicios en este orden:
      | sede | servicio | duracion_min |
      | Lago | Corte    | 30           |

  @1.1.1
  Escenario: No mostrar servicios de una sede cerrada
    Dado que la sede "Norte" está cerrada
    Cuando busco servicios de tipo "Uñas"
    Entonces el sistema muestra los servicios en este orden:
      | sede   | servicio | duracion_min |
      | Centro | Manicura | 60           |

  # 1.1.2. Filtrar sedes por ubicación
  @1.1.2
  Escenario: Filtrar las sedes de una ciudad
    Cuando busco las sedes de la ciudad "Zúrich"
    Entonces el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |
      | Norte  |

  @1.1.2
  Escenario: Filtrar por ciudad sin distinguir mayúsculas
    Cuando busco las sedes de la ciudad "ginebra"
    Entonces el sistema muestra las sedes en este orden:
      | sede |
      | Lago |

  @1.1.2
  Escenario: Ciudad sin sedes
    Cuando busco las sedes de la ciudad "Basilea"
    Entonces el sistema informa "No hay sedes en esa ciudad"

  @1.1.2
  Escenario: Ordenar las sedes por cercanía a un punto
    Cuando busco las sedes cercanas al punto (0, 0)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 0.0          |
      | Norte  | 5.0          |
      | Lago   | 50.0         |

  @1.1.2
  Escenario: Limitar las sedes cercanas por radio
    Cuando busco las sedes a menos de 10 km del punto (0, 0)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 0.0          |
      | Norte  | 5.0          |

  @1.1.2
  Esquema del escenario: El radio incluye las sedes justo en el límite
    Cuando busco las sedes a menos de <radio> km del punto (0, 0)
    Entonces el sistema encuentra <cantidad> sede(s)

    Ejemplos:
      | radio | cantidad |
      | 4.9   | 1        |
      | 5     | 2        |
      | 49.9  | 2        |
      | 50    | 3        |

  @1.1.2
  Escenario: Ninguna sede dentro del radio
    Cuando busco las sedes a menos de 10 km del punto (100, 100)
    Entonces el sistema informa "No hay sedes en ese radio"

  @1.1.2
  Escenario: Una sede cerrada no aparece al filtrar por ubicación
    Dado que la sede "Norte" está cerrada
    Cuando busco las sedes de la ciudad "Zúrich"
    Entonces el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |

  # 1.1.3. Seleccionar especialista preferido
  @1.1.3
  Escenario: Listar los especialistas que ofrecen un servicio
    Cuando consulto los especialistas de "Centro" que ofrecen "Corte"
    Entonces el sistema lista a los especialistas "Ana, Eva, Luis"

  @1.1.3
  Escenario: Listar los especialistas de un servicio exclusivo
    Cuando consulto los especialistas de "Centro" que ofrecen "Tinte"
    Entonces el sistema lista a los especialistas "Ana"

  @1.1.3
  Escenario: Elegir un especialista que ofrece el servicio
    Cuando elijo a "Eva" para el servicio "Corte" en "Centro"
    Entonces la operación es aceptada

  @1.1.3
  Escenario: Elegir un especialista que no ofrece el servicio
    Cuando elijo a "Luis" para el servicio "Tinte" en "Centro"
    Entonces la operación es rechazada por "El especialista no ofrece el servicio"

  @1.1.3
  Escenario: Elegir un especialista que no existe
    Cuando elijo a "Pedro" para el servicio "Corte" en "Centro"
    Entonces la operación es rechazada por "El especialista no existe"

  @1.1.3
  Escenario: Ver los horarios libres de varios especialistas a la vez
    Dado que "Ana" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando consulto los horarios libres de "Ana, Luis" para "Corte" el "2026-12-07"
    Entonces los horarios libres de "Ana" incluyen "09:30" y no incluyen "10:00"
    Y los horarios libres de "Luis" incluyen "10:00" y no incluyen "13:00"
    Y los horarios libres de "Ana" terminan en "17:30"
    Y los horarios libres de "Luis" terminan en "12:30"
