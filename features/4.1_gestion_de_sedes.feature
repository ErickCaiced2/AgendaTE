# language: es
@objetivo-4 @capacidad-4.1
Característica: Gestión de sedes
  Como administrador del salón
  Quiero crear y cerrar las sedes de la cadena y buscarlas por ciudad o cercanía
  Para mantener actualizada la red de sedes y ubicar rápidamente cuál atiende a cada cliente

  # Reglas: R23 solo el administrador gestiona las sedes
  #         R24 no se cierra una sede con citas confirmadas futuras
  #         R33 una sede cerrada no atiende: no aparece en las búsquedas ni admite citas
  # Ubicación: ciudad y coordenadas (x, y) en kilómetros; la distancia es en línea recta.

  Antecedentes:
    Dado la cadena de salones con las sedes:
      | nombre | ciudad  | x  | y  |
      | Centro | Zúrich  | 0  | 0  |
      | Norte  | Zúrich  | 3  | 4  |
      | Lago   | Ginebra | 30 | 40 |
    Y la sede "Centro" ofrece los servicios:
      | servicio | duracion_min | tipo    |
      | Corte    | 30           | Cabello |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios | entrada | salida |
      | Ana    | Corte     | 09:00   | 18:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"
    Y que soy un administrador

  # 4.1.1. Crear una sede
  @4.1.1
  Escenario: Crear una sede nueva
    Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
    Entonces la operación es aceptada
    Y la cadena tiene 4 sede(s)
    Y la sede "Puerto" figura en "Basilea" en el punto (60, 80)
    Y la sede "Puerto" no tiene servicios ni especialistas

  @4.1.1
  Escenario: Una sede nueva aparece al buscar por su ciudad
    Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
    Y busco las sedes de la ciudad "Basilea"
    Entonces el sistema muestra las sedes en este orden:
      | sede   |
      | Puerto |

  @4.1.1
  Escenario: Una sede nueva aparece al buscar por cercanía
    Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
    Y busco las sedes cercanas al punto (60, 80)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Puerto | 0.0          |
      | Lago   | 50.0         |
      | Norte  | 95.0         |
      | Centro | 100.0        |

  @4.1.1
  Escenario: Rechazar una sede duplicada
    Cuando creo la sede "Centro" en la ciudad "Zúrich" en el punto (1, 1)
    Entonces la operación es rechazada por "La sede ya existe"
    Y la cadena tiene 3 sede(s)
    Y la sede "Centro" figura en "Zúrich" en el punto (0, 0)

  @4.1.1
  Escenario: Rechazar una sede sin ciudad
    Cuando creo la sede "Puerto" sin ciudad
    Entonces la operación es rechazada por "La ciudad es obligatoria"
    Y la cadena tiene 3 sede(s)

  @4.1.1
  Escenario: Rechazar una sede sin nombre
    Cuando creo la sede " " en la ciudad "Basilea" en el punto (60, 80)
    Entonces la operación es rechazada por "El nombre de la sede es obligatorio"
    Y la cadena tiene 3 sede(s)

  @4.1.1
  Escenario: Rechazar crear una sede sin ser administrador
    Dado que no soy un administrador
    Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
    Entonces la operación es rechazada por "Acceso denegado"
    Y la cadena tiene 3 sede(s)

  # 4.1.2. Cerrar una sede
  @4.1.2
  Escenario: Cerrar una sede sin citas
    Cuando cierro la sede "Norte"
    Entonces la operación es aceptada
    Y la sede "Norte" está cerrada
    Y la cadena tiene 3 sede(s)

  @4.1.2
  Escenario: Una sede cerrada deja de aparecer en las búsquedas por ciudad
    Dado que la sede "Norte" está cerrada
    Cuando busco las sedes de la ciudad "Zúrich"
    Entonces el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |

  @4.1.2
  Escenario: Una sede cerrada deja de aparecer en las búsquedas por cercanía
    Dado que la sede "Norte" está cerrada
    Cuando busco las sedes cercanas al punto (0, 0)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 0.0          |
      | Lago   | 50.0         |

  @4.1.2
  Escenario: Una sede cerrada no admite nuevas citas
    Dado que la sede "Centro" está cerrada
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el registro es rechazado por "La sede está cerrada"

  @4.1.2
  Escenario: Rechazar cerrar una sede con citas futuras
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cierro la sede "Centro"
    Entonces la operación es rechazada por "La sede tiene citas futuras"
    Y la sede "Centro" sigue abierta

  @4.1.2
  Escenario: Cerrar una sede cuyas citas fueron canceladas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando cierro la sede "Centro"
    Entonces la operación es aceptada
    Y la sede "Centro" está cerrada

  @4.1.2
  Escenario: Cerrar una sede cuyas citas ya pasaron
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-08" a las "09:00"
    Cuando cierro la sede "Centro"
    Entonces la operación es aceptada
    Y la sede "Centro" está cerrada

  @4.1.2
  Escenario: Rechazar cerrar una sede que ya está cerrada
    Dado que la sede "Norte" está cerrada
    Cuando cierro la sede "Norte"
    Entonces la operación es rechazada por "La sede ya está cerrada"

  @4.1.2
  Escenario: Rechazar cerrar una sede que no existe
    Cuando cierro la sede "Puerto"
    Entonces la operación es rechazada por "La sede no existe"

  @4.1.2
  Escenario: Rechazar cerrar una sede sin ser administrador
    Dado que no soy un administrador
    Cuando cierro la sede "Norte"
    Entonces la operación es rechazada por "Acceso denegado"
    Y la sede "Norte" sigue abierta

  # 4.1.3. Buscar sedes por ciudad o cercanía
  @4.1.3
  Escenario: Filtrar las sedes de una ciudad
    Cuando busco las sedes de la ciudad "Zúrich"
    Entonces el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |
      | Norte  |

  @4.1.3
  Esquema del escenario: La búsqueda por ciudad no distingue mayúsculas
    Cuando busco las sedes de la ciudad "<ciudad>"
    Entonces el sistema encuentra <cantidad> sede(s)

    Ejemplos:
      | ciudad  | cantidad |
      | Ginebra | 1        |
      | ginebra | 1        |
      | GINEBRA | 1        |
      | Zúrich  | 2        |

  @4.1.3
  Escenario: Ciudad sin sedes
    Cuando busco las sedes de la ciudad "Basilea"
    Entonces el sistema informa "No hay sedes en esa ciudad"

  @4.1.3
  Escenario: Ordenar las sedes por cercanía a un punto
    Cuando busco las sedes cercanas al punto (0, 0)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 0.0          |
      | Norte  | 5.0          |
      | Lago   | 50.0         |

  @4.1.3
  Escenario: Las sedes a igual distancia se ordenan por nombre
    Cuando busco las sedes cercanas al punto (1.5, 2)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 2.5          |
      | Norte  | 2.5          |
      | Lago   | 47.5         |

  @4.1.3
  Escenario: Limitar las sedes cercanas por radio
    Cuando busco las sedes a menos de 10 km del punto (0, 0)
    Entonces el sistema muestra las sedes en este orden:
      | sede   | distancia_km |
      | Centro | 0.0          |
      | Norte  | 5.0          |

  @4.1.3
  Esquema del escenario: El radio incluye las sedes justo en el límite
    Cuando busco las sedes a menos de <radio> km del punto (0, 0)
    Entonces el sistema encuentra <cantidad> sede(s)

    Ejemplos:
      | radio | cantidad |
      | 4.9   | 1        |
      | 5     | 2        |
      | 49.9  | 2        |
      | 50    | 3        |

  @4.1.3
  Escenario: Ninguna sede dentro del radio
    Cuando busco las sedes a menos de 10 km del punto (100, 100)
    Entonces el sistema informa "No hay sedes en ese radio"
