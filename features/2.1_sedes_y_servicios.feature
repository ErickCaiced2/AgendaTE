# language: es
@objetivo-2 @capacidad-2.1
Característica: Sedes y servicios
  Como administrador de la cadena
  Quiero mantener las sedes y los servicios que ofrece cada una
  Para que solo se den citas de lo que cada sede realmente atiende

  Regla: Gestión de sedes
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

    # 2.1.1. Crear una sede
    @2.1.1
    Escenario: Crear una sede nueva
      Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
      Entonces la operación es aceptada
      Y la cadena tiene 4 sede(s)
      Y la sede "Puerto" figura en "Basilea" en el punto (60, 80)
      Y la sede "Puerto" no tiene servicios ni especialistas

    @2.1.1
    Escenario: Una sede nueva aparece al buscar por su ciudad
      Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
      Y busco las sedes de la ciudad "Basilea"
      Entonces el sistema muestra las sedes en este orden:
        | sede   |
        | Puerto |

    @2.1.1
    Escenario: Una sede nueva aparece al buscar por cercanía
      Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
      Y busco las sedes cercanas al punto (60, 80)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Puerto | 0.0          |
        | Lago   | 50.0         |
        | Norte  | 95.0         |
        | Centro | 100.0        |

    @2.1.1
    Escenario: Rechazar una sede duplicada
      Cuando creo la sede "Centro" en la ciudad "Zúrich" en el punto (1, 1)
      Entonces la operación es rechazada por "La sede ya existe"
      Y la cadena tiene 3 sede(s)
      Y la sede "Centro" figura en "Zúrich" en el punto (0, 0)

    @2.1.1
    Escenario: Rechazar una sede sin ciudad
      Cuando creo la sede "Puerto" sin ciudad
      Entonces la operación es rechazada por "La ciudad es obligatoria"
      Y la cadena tiene 3 sede(s)

    @2.1.1
    Escenario: Rechazar una sede sin nombre
      Cuando creo la sede " " en la ciudad "Basilea" en el punto (60, 80)
      Entonces la operación es rechazada por "El nombre de la sede es obligatorio"
      Y la cadena tiene 3 sede(s)

    @2.1.1
    Escenario: Rechazar crear una sede sin ser administrador
      Dado que no soy un administrador
      Cuando creo la sede "Puerto" en la ciudad "Basilea" en el punto (60, 80)
      Entonces la operación es rechazada por "Acceso denegado"
      Y la cadena tiene 3 sede(s)

    # 2.1.2. Cerrar una sede
    @2.1.2
    Escenario: Cerrar una sede sin citas
      Cuando cierro la sede "Norte"
      Entonces la operación es aceptada
      Y la sede "Norte" está cerrada
      Y la cadena tiene 3 sede(s)

    @2.1.2
    Escenario: Una sede cerrada deja de aparecer en las búsquedas por ciudad
      Dado que la sede "Norte" está cerrada
      Cuando busco las sedes de la ciudad "Zúrich"
      Entonces el sistema muestra las sedes en este orden:
        | sede   |
        | Centro |

    @2.1.2
    Escenario: Una sede cerrada deja de aparecer en las búsquedas por cercanía
      Dado que la sede "Norte" está cerrada
      Cuando busco las sedes cercanas al punto (0, 0)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 0.0          |
        | Lago   | 50.0         |

    @2.1.2
    Escenario: Una sede cerrada no admite nuevas citas
      Dado que la sede "Centro" está cerrada
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "La sede está cerrada"

    @2.1.2
    Escenario: Rechazar cerrar una sede con citas futuras
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cierro la sede "Centro"
      Entonces la operación es rechazada por "La sede tiene citas futuras"
      Y la sede "Centro" sigue abierta

    @2.1.2
    Escenario: Cerrar una sede cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando cierro la sede "Centro"
      Entonces la operación es aceptada
      Y la sede "Centro" está cerrada

    @2.1.2
    Escenario: Cerrar una sede cuyas citas ya pasaron
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando cierro la sede "Centro"
      Entonces la operación es aceptada
      Y la sede "Centro" está cerrada

    @2.1.2
    Escenario: Rechazar cerrar una sede que ya está cerrada
      Dado que la sede "Norte" está cerrada
      Cuando cierro la sede "Norte"
      Entonces la operación es rechazada por "La sede ya está cerrada"

    @2.1.2
    Escenario: Rechazar cerrar una sede que no existe
      Cuando cierro la sede "Puerto"
      Entonces la operación es rechazada por "La sede no existe"

    @2.1.2
    Escenario: Rechazar cerrar una sede sin ser administrador
      Dado que no soy un administrador
      Cuando cierro la sede "Norte"
      Entonces la operación es rechazada por "Acceso denegado"
      Y la sede "Norte" sigue abierta

    # 2.1.3. Buscar sedes por ciudad o cercanía
    @2.1.3
    Escenario: Filtrar las sedes de una ciudad
      Cuando busco las sedes de la ciudad "Zúrich"
      Entonces el sistema muestra las sedes en este orden:
        | sede   |
        | Centro |
        | Norte  |

    @2.1.3
    Esquema del escenario: La búsqueda por ciudad no distingue mayúsculas
      Cuando busco las sedes de la ciudad "<ciudad>"
      Entonces el sistema encuentra <cantidad> sede(s)

      Ejemplos:
        | ciudad  | cantidad |
        | Ginebra | 1        |
        | ginebra | 1        |
        | GINEBRA | 1        |
        | Zúrich  | 2        |

    @2.1.3
    Escenario: Ciudad sin sedes
      Cuando busco las sedes de la ciudad "Basilea"
      Entonces el sistema informa "No hay sedes en esa ciudad"

    @2.1.3
    Escenario: Ordenar las sedes por cercanía a un punto
      Cuando busco las sedes cercanas al punto (0, 0)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 0.0          |
        | Norte  | 5.0          |
        | Lago   | 50.0         |

    @2.1.3
    Escenario: Las sedes a igual distancia se ordenan por nombre
      Cuando busco las sedes cercanas al punto (1.5, 2)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 2.5          |
        | Norte  | 2.5          |
        | Lago   | 47.5         |

    @2.1.3
    Escenario: Limitar las sedes cercanas por radio
      Cuando busco las sedes a menos de 10 km del punto (0, 0)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 0.0          |
        | Norte  | 5.0          |

    @2.1.3
    Esquema del escenario: El radio incluye las sedes justo en el límite
      Cuando busco las sedes a menos de <radio> km del punto (0, 0)
      Entonces el sistema encuentra <cantidad> sede(s)

      Ejemplos:
        | radio | cantidad |
        | 4.9   | 1        |
        | 5     | 2        |
        | 49.9  | 2        |
        | 50    | 3        |

    @2.1.3
    Escenario: Ninguna sede dentro del radio
      Cuando busco las sedes a menos de 10 km del punto (100, 100)
      Entonces el sistema informa "No hay sedes en ese radio"

  Regla: Catálogo de servicios
    Como administrador del salón
    Quiero crear, modificar y eliminar los servicios de una sede y buscarlos por tipo
    Para mantener actualizada la oferta con su duración real

    # Reglas: R15 duración múltiplo de 30 minutos, máximo 240
    #         R23 solo el administrador gestiona el catálogo
    #         R24 no se elimina un servicio con citas confirmadas futuras
    #         R25 cambiar la duración de un servicio no altera las citas ya registradas

    Antecedentes:
      Dado la cadena de salones con las sedes:
        | nombre | ciudad  | x  | y  |
        | Centro | Zúrich  | 0  | 0  |
        | Norte  | Zúrich  | 3  | 4  |
        | Lago   | Ginebra | 30 | 40 |
      Y la sede "Centro" ofrece los servicios:
        | servicio | duracion_min | tipo    |
        | Corte    | 30           | Cabello |
        | Tinte    | 90           | Cabello |
        | Manicura | 60           | Uñas    |
      Y la sede "Norte" ofrece los servicios:
        | servicio | duracion_min | tipo    |
        | Corte    | 30           | Cabello |
        | Pedicura | 60           | Uñas    |
      Y la sede "Lago" ofrece los servicios:
        | servicio | duracion_min | tipo    |
        | Corte    | 30           | Cabello |
        | Masaje   | 60           | Spa     |
      Y la sede "Centro" tiene los especialistas:
        | nombre | servicios    | entrada | salida |
        | Ana    | Corte, Tinte | 09:00   | 18:00  |
        | Luis   | Corte        | 09:00   | 13:00  |
      Y que la fecha y hora actual es "2026-12-02" a las "09:00"
      Y que soy un administrador

    # 2.1.4. Crear un servicio
    @2.1.4
    Escenario: Crear un servicio nuevo
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces la operación es aceptada
      Y el servicio "Peinado" dura 60 minutos en la sede "Centro"
      Y el servicio "Peinado" es del tipo "Cabello" en la sede "Centro"

    @2.1.4
    Escenario: Un servicio nuevo no lo ofrece ningún especialista hasta que se le asigne
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces el sistema no lista especialistas para "Peinado"

    @2.1.4
    Escenario: Un servicio nuevo no se crea en las otras sedes
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces el servicio "Peinado" no existe en la sede "Norte"

    @2.1.4
    Escenario: Rechazar un servicio duplicado
      Cuando creo el servicio "Corte" de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "El servicio ya existe"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    @2.1.4
    Escenario: Rechazar un servicio sin nombre
      Cuando creo el servicio " " de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "El nombre del servicio es obligatorio"

    @2.1.4
    Esquema del escenario: Duración permitida para un servicio nuevo
      Cuando creo el servicio "Prueba" de <minutos> minutos del tipo "Cabello"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | minutos | resultado |
        | 0       | rechazada |
        | 15      | rechazada |
        | 45      | rechazada |
        | 270     | rechazada |
        | 30      | aceptada  |
        | 240     | aceptada  |

    @2.1.4
    Escenario: Rechazar una duración inválida indicando el motivo
      Cuando creo el servicio "Prueba" de 45 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"
      Y el servicio "Prueba" no existe en la sede "Centro"

    @2.1.4
    Escenario: Rechazar crear un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Peinado" no existe en la sede "Centro"

    # 2.1.5. Modificar la duración de un servicio
    @2.1.5
    Escenario: Cambiar la duración de un servicio
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Entonces la operación es aceptada
      Y el servicio "Corte" dura 60 minutos en la sede "Centro"
      Y el servicio "Corte" dura 30 minutos en la sede "Norte"

    @2.1.5
    Escenario: Los nuevos registros usan la nueva duración y los anteriores se conservan
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Y registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Entonces la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
      Y el comprobante muestra:
        | campo  | valor |
        | inicio | 11:00 |
        | fin    | 12:00 |

    @2.1.5
    Escenario: La nueva duración se usa al consultar la disponibilidad
      Dado que "Ana" tiene la jornada de "09:00" a "10:00"
      Y que se cambió la duración del servicio "Corte" a 90 minutos
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "09:00"
      Entonces la disponibilidad es "no disponible" con motivo "El servicio no termina dentro de la jornada"

    @2.1.5
    Escenario: Rechazar una duración inválida al modificar un servicio
      Cuando cambio la duración del servicio "Corte" a 45 minutos
      Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    @2.1.5
    Escenario: Rechazar modificar un servicio que no existe
      Cuando cambio la duración del servicio "Peinado" a 60 minutos
      Entonces la operación es rechazada por "El servicio no existe"

    @2.1.5
    Escenario: Rechazar modificar un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    # 2.1.6. Eliminar un servicio
    @2.1.6
    Escenario: Eliminar un servicio sin citas
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.6
    Escenario: Eliminar un servicio lo quita de la oferta de los especialistas
      Cuando elimino el servicio "Tinte"
      Entonces "Ana" ya no ofrece "Tinte"
      Y "Ana" ofrece los servicios "Corte"

    @2.1.6
    Escenario: Eliminar un servicio en una sede no lo elimina en las otras
      Cuando elimino el servicio "Corte"
      Entonces el servicio "Corte" no existe en la sede "Centro"
      Y el servicio "Corte" dura 30 minutos en la sede "Norte"

    @2.1.6
    Escenario: Rechazar eliminar un servicio con citas futuras
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es rechazada por "El servicio tiene citas futuras"
      Y el servicio "Tinte" dura 90 minutos en la sede "Centro"

    @2.1.6
    Escenario: Eliminar un servicio cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.6
    Escenario: Eliminar un servicio cuyas citas ya pasaron
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.6
    Escenario: Eliminar un servicio no afecta las citas de otros servicios
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @2.1.6
    Escenario: Rechazar eliminar un servicio que no existe
      Cuando elimino el servicio "Peinado"
      Entonces la operación es rechazada por "El servicio no existe"

    @2.1.6
    Escenario: Rechazar eliminar un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando elimino el servicio "Tinte"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Tinte" dura 90 minutos en la sede "Centro"

    # 2.1.7. Buscar servicios por tipo
    @2.1.7
    Escenario: Buscar servicios por tipo en todas las sedes
      Cuando busco servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Corte    | 30           |
        | Centro | Tinte    | 90           |
        | Lago   | Corte    | 30           |
        | Norte  | Corte    | 30           |

    @2.1.7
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

    @2.1.7
    Escenario: Buscar un tipo que ninguna sede ofrece
      Cuando busco servicios de tipo "Pestañas"
      Entonces el sistema encuentra 0 servicio(s)
      Y el sistema informa "No se encontraron servicios"

    @2.1.7
    Escenario: Buscar servicios por tipo y ciudad
      Cuando busco en la ciudad "Ginebra" los servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede | servicio | duracion_min |
        | Lago | Corte    | 30           |

    @2.1.7
    Escenario: No mostrar servicios de una sede cerrada
      Dado que la sede "Norte" está cerrada
      Cuando busco servicios de tipo "Uñas"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Manicura | 60           |

    @2.1.7
    Escenario: Un servicio nuevo aparece en la búsqueda por tipo
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Y busco en la ciudad "Zúrich" los servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Corte    | 30           |
        | Centro | Peinado  | 60           |
        | Centro | Tinte    | 90           |
        | Norte  | Corte    | 30           |

    @2.1.7
    Escenario: Un servicio eliminado deja de aparecer en la búsqueda por tipo
      Cuando elimino el servicio "Tinte"
      Y busco en la ciudad "Zúrich" los servicios de tipo "Cabello"
      Entonces el sistema encuentra 2 servicio(s)

    @2.1.7
    Escenario: Buscar un tipo en una ciudad sin ese servicio
      Cuando busco en la ciudad "Ginebra" los servicios de tipo "Uñas"
      Entonces el sistema informa "No se encontraron servicios"
