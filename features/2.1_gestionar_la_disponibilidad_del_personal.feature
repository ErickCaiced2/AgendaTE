# language: es
@objetivo-2 @capacidad-2.1
Característica: Gestionar la disponibilidad del personal
  Como administrador de la cadena
  Quiero mantener las sedes, los servicios, el personal y su horario
  Para que solo se den citas en horas en que alguien realmente trabaja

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

    # 2.1.3. Buscar sedes por ciudad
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

    # 2.1.4. Buscar sedes cercanas
    @2.1.4
    Escenario: Ordenar las sedes por cercanía a un punto
      Cuando busco las sedes cercanas al punto (0, 0)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 0.0          |
        | Norte  | 5.0          |
        | Lago   | 50.0         |

    @2.1.4
    Escenario: Las sedes a igual distancia se ordenan por nombre
      Cuando busco las sedes cercanas al punto (1.5, 2)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 2.5          |
        | Norte  | 2.5          |
        | Lago   | 47.5         |

    @2.1.4
    Escenario: Limitar las sedes cercanas por radio
      Cuando busco las sedes a menos de 10 km del punto (0, 0)
      Entonces el sistema muestra las sedes en este orden:
        | sede   | distancia_km |
        | Centro | 0.0          |
        | Norte  | 5.0          |

    @2.1.4
    Esquema del escenario: El radio incluye las sedes justo en el límite
      Cuando busco las sedes a menos de <radio> km del punto (0, 0)
      Entonces el sistema encuentra <cantidad> sede(s)

      Ejemplos:
        | radio | cantidad |
        | 4.9   | 1        |
        | 5     | 2        |
        | 49.9  | 2        |
        | 50    | 3        |

    @2.1.4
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

    # 2.1.5. Crear un servicio
    @2.1.5
    Escenario: Crear un servicio nuevo
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces la operación es aceptada
      Y el servicio "Peinado" dura 60 minutos en la sede "Centro"
      Y el servicio "Peinado" es del tipo "Cabello" en la sede "Centro"

    @2.1.5
    Escenario: Un servicio nuevo no lo ofrece ningún especialista hasta que se le asigne
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces el sistema no lista especialistas para "Peinado"

    @2.1.5
    Escenario: Un servicio nuevo no se crea en las otras sedes
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces el servicio "Peinado" no existe en la sede "Norte"

    @2.1.5
    Escenario: Rechazar un servicio duplicado
      Cuando creo el servicio "Corte" de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "El servicio ya existe"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    @2.1.5
    Escenario: Rechazar un servicio sin nombre
      Cuando creo el servicio " " de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "El nombre del servicio es obligatorio"

    @2.1.5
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

    @2.1.5
    Escenario: Rechazar una duración inválida indicando el motivo
      Cuando creo el servicio "Prueba" de 45 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"
      Y el servicio "Prueba" no existe en la sede "Centro"

    @2.1.5
    Escenario: Rechazar crear un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Peinado" no existe en la sede "Centro"

    # 2.1.6. Modificar la duración de un servicio
    @2.1.6
    Escenario: Cambiar la duración de un servicio
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Entonces la operación es aceptada
      Y el servicio "Corte" dura 60 minutos en la sede "Centro"
      Y el servicio "Corte" dura 30 minutos en la sede "Norte"

    @2.1.6
    Escenario: Los nuevos registros usan la nueva duración y los anteriores se conservan
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Y registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
      Entonces la cita de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
      Y el comprobante muestra:
        | campo  | valor |
        | inicio | 11:00 |
        | fin    | 12:00 |

    @2.1.6
    Escenario: La nueva duración se usa al consultar la disponibilidad
      Dado que "Ana" tiene la jornada de "09:00" a "10:00"
      Y que se cambió la duración del servicio "Corte" a 90 minutos
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "09:00"
      Entonces la disponibilidad es "no disponible" con motivo "El servicio no termina dentro de la jornada"

    @2.1.6
    Escenario: Rechazar una duración inválida al modificar un servicio
      Cuando cambio la duración del servicio "Corte" a 45 minutos
      Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    @2.1.6
    Escenario: Rechazar modificar un servicio que no existe
      Cuando cambio la duración del servicio "Peinado" a 60 minutos
      Entonces la operación es rechazada por "El servicio no existe"

    @2.1.6
    Escenario: Rechazar modificar un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando cambio la duración del servicio "Corte" a 60 minutos
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Corte" dura 30 minutos en la sede "Centro"

    # 2.1.7. Eliminar un servicio
    @2.1.7
    Escenario: Eliminar un servicio sin citas
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.7
    Escenario: Eliminar un servicio lo quita de la oferta de los especialistas
      Cuando elimino el servicio "Tinte"
      Entonces "Ana" ya no ofrece "Tinte"
      Y "Ana" ofrece los servicios "Corte"

    @2.1.7
    Escenario: Eliminar un servicio en una sede no lo elimina en las otras
      Cuando elimino el servicio "Corte"
      Entonces el servicio "Corte" no existe en la sede "Centro"
      Y el servicio "Corte" dura 30 minutos en la sede "Norte"

    @2.1.7
    Escenario: Rechazar eliminar un servicio con citas futuras
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es rechazada por "El servicio tiene citas futuras"
      Y el servicio "Tinte" dura 90 minutos en la sede "Centro"

    @2.1.7
    Escenario: Eliminar un servicio cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.7
    Escenario: Eliminar un servicio cuyas citas ya pasaron
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"

    @2.1.7
    Escenario: Eliminar un servicio no afecta las citas de otros servicios
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando elimino el servicio "Tinte"
      Entonces la operación es aceptada
      Y el servicio "Tinte" no existe en la sede "Centro"
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @2.1.7
    Escenario: Rechazar eliminar un servicio que no existe
      Cuando elimino el servicio "Peinado"
      Entonces la operación es rechazada por "El servicio no existe"

    @2.1.7
    Escenario: Rechazar eliminar un servicio sin ser administrador
      Dado que no soy un administrador
      Cuando elimino el servicio "Tinte"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el servicio "Tinte" dura 90 minutos en la sede "Centro"

    # 2.1.8. Buscar servicios por tipo
    @2.1.8
    Escenario: Buscar servicios por tipo en todas las sedes
      Cuando busco servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Corte    | 30           |
        | Centro | Tinte    | 90           |
        | Lago   | Corte    | 30           |
        | Norte  | Corte    | 30           |

    @2.1.8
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

    @2.1.8
    Escenario: Buscar un tipo que ninguna sede ofrece
      Cuando busco servicios de tipo "Pestañas"
      Entonces el sistema encuentra 0 servicio(s)
      Y el sistema informa "No se encontraron servicios"

    @2.1.8
    Escenario: Buscar servicios por tipo y ciudad
      Cuando busco en la ciudad "Ginebra" los servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede | servicio | duracion_min |
        | Lago | Corte    | 30           |

    @2.1.8
    Escenario: No mostrar servicios de una sede cerrada
      Dado que la sede "Norte" está cerrada
      Cuando busco servicios de tipo "Uñas"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Manicura | 60           |

    @2.1.8
    Escenario: Un servicio nuevo aparece en la búsqueda por tipo
      Cuando creo el servicio "Peinado" de 60 minutos del tipo "Cabello"
      Y busco en la ciudad "Zúrich" los servicios de tipo "Cabello"
      Entonces el sistema muestra los servicios en este orden:
        | sede   | servicio | duracion_min |
        | Centro | Corte    | 30           |
        | Centro | Peinado  | 60           |
        | Centro | Tinte    | 90           |
        | Norte  | Corte    | 30           |

    @2.1.8
    Escenario: Un servicio eliminado deja de aparecer en la búsqueda por tipo
      Cuando elimino el servicio "Tinte"
      Y busco en la ciudad "Zúrich" los servicios de tipo "Cabello"
      Entonces el sistema encuentra 2 servicio(s)

    @2.1.8
    Escenario: Buscar un tipo en una ciudad sin ese servicio
      Cuando busco en la ciudad "Ginebra" los servicios de tipo "Uñas"
      Entonces el sistema informa "No se encontraron servicios"

  Regla: Gestión del personal
    Como administrador del salón
    Quiero dar de alta y de baja a los especialistas y asignarles los servicios que ofrecen
    Para que la capacidad de atención de la sede esté siempre actualizada

    # Reglas: R3 un especialista solo atiende dentro de su jornada
    #         R23 solo el administrador gestiona el personal
    #         R24 no se da de baja a un especialista con citas confirmadas futuras
    #         R34 un especialista ofrece al menos un servicio; no se le quita un servicio con citas futuras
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

    # 2.1.9. Dar de alta a un especialista
    @2.1.9
    Escenario: Dar de alta a un especialista
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es aceptada
      Y "Eva" ofrece "Corte" de "10:00" a "16:00"
      Y "Eva" está disponible para "Corte" el "2026-12-07" a las "10:00"

    @2.1.9
    Escenario: Un especialista nuevo solo atiende dentro de su jornada
      Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces "Eva" no está disponible para "Corte" el "2026-12-07" a las "09:30" por "Fuera del horario laboral"
      Y "Eva" no está disponible para "Corte" el "2026-12-07" a las "16:00" por "Fuera del horario laboral"

    @2.1.9
    Escenario: Un especialista nuevo aparece entre los que ofrecen el servicio
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces el sistema lista a los especialistas "Ana, Eva, Luis" para "Corte"

    @2.1.9
    Escenario: Se puede registrar una cita con un especialista nuevo
      Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Eva" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @2.1.9
    Escenario: Rechazar un especialista duplicado
      Cuando doy de alta a "Ana" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El especialista ya existe"
      Y "Ana" ofrece "Corte, Tinte" de "09:00" a "18:00"

    @2.1.9
    Escenario: Rechazar un especialista sin nombre
      Cuando doy de alta a " " con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El nombre del especialista es obligatorio"

    @2.1.9
    Escenario: Rechazar un especialista con un servicio que la sede no ofrece
      Cuando doy de alta a "Eva" con los servicios "Corte, Masaje" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
      Y "Eva" no forma parte del personal

    @2.1.9
    Escenario: Rechazar un especialista sin servicios
      Cuando doy de alta a "Eva" sin servicios de "10:00" a "16:00"
      Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
      Y "Eva" no forma parte del personal

    @2.1.9
    Esquema del escenario: Validación de la jornada de un especialista nuevo
      Cuando doy de alta a "Eva" con los servicios "Corte" de "<entrada>" a "<salida>"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | entrada | salida | resultado |
        | 09:00   | 18:00  | aceptada  |
        | 09:00   | 09:30  | aceptada  |
        | 18:00   | 09:00  | rechazada |
        | 10:00   | 10:00  | rechazada |

    @2.1.9
    Escenario: Rechazar una jornada inválida indicando el motivo
      Cuando doy de alta a "Eva" con los servicios "Corte" de "18:00" a "09:00"
      Entonces la operación es rechazada por "Jornada inválida"
      Y "Eva" no forma parte del personal

    @2.1.9
    Escenario: Rechazar dar de alta sin ser administrador
      Dado que no soy un administrador
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Eva" no forma parte del personal

    # 2.1.10. Dar de baja a un especialista
    @2.1.10
    Escenario: Dar de baja a un especialista sin citas
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal
      Y el sistema lista a los especialistas "Ana" para "Corte"

    @2.1.10
    Escenario: Un especialista dado de baja ya no admite citas
      Dado que se dio de baja a "Luis"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El especialista no existe"

    @2.1.10
    Escenario: Rechazar la baja de un especialista con citas futuras
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es rechazada por "El especialista tiene citas futuras; reasígnelas antes"
      Y "Luis" forma parte del personal

    @2.1.10
    Escenario: Dar de baja a un especialista después de reasignar sus citas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que se reasignó la cita de "Marta" a "Ana"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y la cita de "Marta" queda asignada a "Ana"

    @2.1.10
    Escenario: Dar de baja a un especialista cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal

    @2.1.10
    Escenario: Dar de baja a un especialista cuyas citas ya pasaron
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal

    @2.1.10
    Escenario: Las citas de otro especialista no impiden la baja
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @2.1.10
    Escenario: Rechazar la baja de un especialista que no existe
      Cuando doy de baja a "Eva"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.10
    Escenario: Rechazar dar de baja sin ser administrador
      Dado que no soy un administrador
      Cuando doy de baja a "Luis"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Luis" forma parte del personal

    # 2.1.11. Asignar servicios a un especialista
    @2.1.11
    Escenario: Asignar servicios a un especialista
      Cuando asigno a "Luis" los servicios "Corte, Tinte"
      Entonces la operación es aceptada
      Y "Luis" ofrece los servicios "Corte, Tinte"
      Y el sistema lista a los especialistas "Ana, Luis" para "Tinte"

    @2.1.11
    Escenario: Con el nuevo servicio se pueden registrar citas
      Dado que se asignó a "Luis" los servicios "Corte, Tinte"
      Cuando registro una cita presencial para "Marta" de "Tinte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @2.1.11
    Escenario: Quitar un servicio que ya no ofrece
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"
      Y "Ana" no está disponible para "Tinte" el "2026-12-07" a las "10:00" por "El especialista no ofrece el servicio"

    @2.1.11
    Escenario: Los servicios de un especialista no afectan a los demás
      Cuando asigno a "Luis" los servicios "Corte, Tinte"
      Entonces "Ana" ofrece los servicios "Corte, Tinte"

    @2.1.11
    Escenario: Rechazar quitar un servicio con citas futuras de ese servicio
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es rechazada por "El especialista tiene citas futuras de ese servicio"
      Y "Ana" ofrece los servicios "Corte, Tinte"

    @2.1.11
    Escenario: Quitar un servicio es válido si las citas futuras son de otro servicio
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"

    @2.1.11
    Escenario: Quitar un servicio cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"

    @2.1.11
    Escenario: Rechazar asignar un servicio que la sede no ofrece
      Cuando asigno a "Luis" los servicios "Corte, Masaje"
      Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
      Y "Luis" ofrece los servicios "Corte"

    @2.1.11
    Escenario: Rechazar dejar a un especialista sin servicios
      Cuando dejo a "Luis" sin servicios
      Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
      Y "Luis" ofrece los servicios "Corte"

    @2.1.11
    Escenario: Rechazar asignar servicios a un especialista que no existe
      Cuando asigno a "Eva" los servicios "Corte"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.11
    Escenario: Rechazar asignar servicios sin ser administrador
      Dado que no soy un administrador
      Cuando asigno a "Luis" los servicios "Corte, Tinte"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Luis" ofrece los servicios "Corte"

  Regla: Roles y permisos
    Como administrador del salón
    Quiero asignar un rol a cada persona del personal y limitar lo que puede hacer y en qué sede
    Para que cada quien opere solo lo que le corresponde

    # Reglas: R30 administrador (todo) y estilista (registrar y modificar citas, consultar agenda
    #             y disponibilidad, agregar notas)
    #         R31 cada persona pertenece a una sede y solo opera en ella
    #         R32 solo un administrador de la sede asigna roles; una sede no puede quedarse sin administrador

    Antecedentes:
      Dado la cadena de salones con las sedes:
        | nombre | ciudad | x | y |
        | Centro | Zúrich | 0 | 0 |
        | Norte  | Zúrich | 3 | 4 |
      Y que "Rosa" es administrador de la sede "Centro"
      Y que "Ana" es estilista de la sede "Centro"
      Y que "Pedro" es administrador de la sede "Norte"

    # 2.1.12. Asignar un rol al personal
    @2.1.12
    Escenario: Asignar un rol a una persona nueva
      Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Eva" tiene el rol estilista en la sede "Centro"

    @2.1.12
    Escenario: Cambiar el rol de una persona
      Dado que "Luis" es administrador de la sede "Centro"
      Cuando "Rosa" asigna a "Luis" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Luis" tiene el rol estilista en la sede "Centro"

    @2.1.12
    Escenario: Asignar el rol de administrador
      Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
      Entonces "Ana" tiene el rol administrador en la sede "Centro"
      Y el sistema permite administrar sedes a "Ana" en la sede "Centro"

    @2.1.12
    Escenario: Una persona sin rol asignado no tiene permisos
      Entonces "Eva" no tiene rol asignado
      Cuando "Eva" intenta consultar agenda en la sede "Centro"
      Entonces la operación es rechazada por "La persona no tiene rol asignado"

    @2.1.12
    Escenario: Asignar un rol no cambia el de las demás personas
      Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces "Ana" tiene el rol estilista en la sede "Centro"
      Y "Pedro" tiene el rol administrador en la sede "Norte"

    @2.1.12
    Esquema del escenario: Rechazar un rol que no existe
      Cuando "Rosa" asigna a "Eva" el rol <rol> en la sede "Centro"
      Entonces la operación es rechazada por "Rol no válido"
      Y "Eva" no tiene rol asignado

      Ejemplos:
        | rol           |
        | gerente       |
        | recepcionista |

    @2.1.12
    Escenario: Rechazar asignar un rol a una persona sin nombre
      Cuando "Rosa" asigna a " " el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "El nombre de la persona es obligatorio"

    @2.1.12
    Escenario: Rechazar que una estilista asigne roles
      Cuando "Ana" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Eva" no tiene rol asignado

    @2.1.12
    Escenario: Rechazar que asigne roles quien no tiene rol
      Cuando "Eva" asigna a "Luis" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La persona no tiene rol asignado"

    @2.1.12
    Escenario: Rechazar quitar el rol al único administrador de la sede
      Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
      Y "Rosa" tiene el rol administrador en la sede "Centro"

    @2.1.12
    Escenario: Quitar el rol de administrador es válido si queda otro administrador
      Dado que "Marta" es administrador de la sede "Centro"
      Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Rosa" tiene el rol estilista en la sede "Centro"

    @2.1.12
    Escenario: Rechazar trasladar al único administrador a otra sede
      Cuando "Rosa" asigna a "Pedro" el rol administrador en la sede "Centro"
      Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
      Y "Pedro" tiene el rol administrador en la sede "Norte"

    # RN-2. Restringir operaciones según el rol
    @RN-2
    Esquema del escenario: Operaciones permitidas del administrador
      Cuando "Rosa" intenta <operacion> en la sede "Centro"
      Entonces la operación es "aceptada"

      Ejemplos:
        | operacion                 |
        | registrar cita            |
        | modificar cita            |
        | consultar agenda          |
        | consultar disponibilidad  |
        | agregar nota              |
        | administrar calendario    |
        | administrar servicios     |
        | administrar personal      |
        | administrar sedes         |
        | ver reportes              |

    @RN-2
    Esquema del escenario: Operaciones de la estilista
      Cuando "Ana" intenta <operacion> en la sede "Centro"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | operacion                 | resultado |
        | registrar cita            | aceptada  |
        | modificar cita            | aceptada  |
        | consultar agenda          | aceptada  |
        | consultar disponibilidad  | aceptada  |
        | agregar nota              | aceptada  |
        | administrar calendario    | rechazada |
        | administrar servicios     | rechazada |
        | administrar personal      | rechazada |
        | administrar sedes         | rechazada |
        | ver reportes              | rechazada |

    @RN-2
    Escenario: Rechazar una operación no permitida indicando el motivo
      Cuando "Ana" intenta ver reportes en la sede "Centro"
      Entonces la operación es rechazada por "Acceso denegado"

    @RN-2
    Escenario: Rechazar una operación que no existe
      Cuando "Rosa" intenta abrir la caja en la sede "Centro"
      Entonces la operación es rechazada por "Operación desconocida"

    @RN-2
    Escenario: Cada rol tiene su cantidad de operaciones permitidas
      Entonces el rol administrador tiene 10 operacion(es) permitida(s)
      Y el rol estilista tiene 5 operacion(es) permitida(s)

    @RN-2
    Escenario: Un cambio de rol cambia los permisos
      Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
      Y "Ana" intenta ver reportes en la sede "Centro"
      Entonces la operación es aceptada

    # RN-3. Limitar el acceso del personal a su sede
    @RN-3
    Esquema del escenario: Una persona solo opera en su sede
      Cuando "<persona>" intenta <operacion> en la sede "Norte"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"

      Ejemplos:
        | persona | operacion             |
        | Rosa    | administrar personal  |
        | Ana     | registrar cita        |
        | Ana     | consultar agenda      |

    @RN-3
    Escenario: El administrador de otra sede no puede asignar roles en esta
      Cuando "Pedro" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"
      Y "Eva" no tiene rol asignado

    @RN-3
    Escenario: Cada sede tiene su propio administrador
      Entonces el sistema permite administrar personal a "Pedro" en la sede "Norte"
      Y el sistema permite administrar personal a "Rosa" en la sede "Centro"

    @RN-3
    Escenario: La restricción de sede se revisa antes que la del rol
      Cuando "Ana" intenta administrar sedes en la sede "Norte"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"

    @RN-3
    Escenario: Rechazar operar en una sede que no existe
      Cuando "Rosa" intenta consultar agenda en la sede "Lago"
      Entonces la operación es rechazada por "La sede no existe"

    @RN-3
    Escenario: Al trasladar a una persona deja de operar en su sede anterior
      Cuando "Pedro" asigna a "Ana" el rol estilista en la sede "Norte"
      Entonces la operación es aceptada
      Y "Ana" tiene el rol estilista en la sede "Norte"
      Cuando "Ana" intenta consultar agenda en la sede "Centro"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"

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

    # 2.1.13. Definir la jornada de un especialista
    @2.1.13
    Escenario: Definir una nueva jornada
      Cuando defino la jornada de "Ana" de "10:00" a "16:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "10:00" a "16:00"

    @2.1.13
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

    @2.1.13
    Escenario: Los horarios libres siguen la nueva jornada
      Dado que "Ana" tiene la jornada de "10:00" a "11:30"
      Cuando intento consultar los horarios libres de "Ana" para "Corte" el "2026-12-07"
      Entonces los horarios libres de "Ana" son "10:00, 10:30, 11:00"

    @2.1.13
    Escenario: La jornada de un especialista no afecta a los demás
      Dado que "Ana" tiene la jornada de "10:00" a "16:00"
      Entonces la jornada de "Luis" es de "09:00" a "13:00"

    @2.1.13
    Esquema del escenario: Rechazar una jornada inválida
      Cuando defino la jornada de "Ana" de "<entrada>" a "<salida>"
      Entonces la operación es rechazada por "Jornada inválida"
      Y la jornada de "Ana" es de "09:00" a "18:00"

      Ejemplos:
        | entrada | salida |
        | 18:00   | 09:00  |
        | 09:00   | 09:00  |

    @2.1.13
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

    @2.1.13
    Escenario: Rechazar una jornada que deja citas fuera indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es rechazada por "Hay citas futuras fuera de la nueva jornada"
      Y la jornada de "Ana" es de "09:00" a "18:00"

    @2.1.13
    Escenario: Una cita cancelada no impide cambiar la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "11:00" a "18:00"

    @2.1.13
    Escenario: Una cita que ya pasó no impide cambiar la jornada
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando defino la jornada de "Ana" de "11:00" a "18:00"
      Entonces la operación es aceptada
      Y la jornada de "Ana" es de "11:00" a "18:00"

    @2.1.13
    Escenario: Las alternativas respetan la nueva jornada
      Dado que "Luis" tiene la jornada de "09:00" a "10:30"
      Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "09:00"
      Cuando intento consultar la disponibilidad de "Luis" para "Corte" el "2026-12-07" a las "09:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 09:00 |
        | Luis         | 2026-12-07 | 09:30 |
        | Luis         | 2026-12-07 | 10:00 |

    @2.1.13
    Escenario: Rechazar definir la jornada de un especialista que no existe
      Cuando defino la jornada de "Pedro" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.13
    Escenario: Rechazar definir la jornada sin ser administrador
      Dado que no soy un administrador
      Cuando defino la jornada de "Ana" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Acceso denegado"
      Y la jornada de "Ana" es de "09:00" a "18:00"

    # 2.1.14. Programar los días laborables
    @2.1.14
    Escenario: Programar los días laborables de un especialista
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"
      Y "Ana" está disponible para "Corte" el "2026-12-11" a las "10:00"

    @2.1.14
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

    @2.1.14
    Escenario: Volver a programar todos los días reabre los días quitados
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando programo los días laborables de "Ana" como "lunes a domingo"
      Entonces "Ana" está disponible para "Corte" el "2026-12-12" a las "10:00"

    @2.1.14
    Escenario: Los días laborables de un especialista no afectan a los demás
      Dado que "Ana" trabaja los días "lunes a viernes"
      Entonces "Luis" está disponible para "Corte" el "2026-12-12" a las "10:00"

    @2.1.14
    Escenario: Rechazar quitar un día laborable que tiene citas futuras
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es rechazada por "Hay citas futuras en los días que se quitan"
      Y "Ana" está disponible para "Corte" el "2026-12-12" a las "11:00"

    @2.1.14
    Escenario: Mantener un día laborable con citas futuras es válido
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" está disponible para "Corte" el "2026-12-07" a las "11:00"
      Y "Ana" no está disponible para "Corte" el "2026-12-12" a las "10:00" por "El especialista no trabaja ese día"

    @2.1.14
    Escenario: Una cita cancelada no impide quitar un día laborable
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

    @2.1.14
    Escenario: Una cita que ya pasó no impide quitar un día laborable
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-12" a las "10:00"
      Y que la fecha y hora actual es "2026-12-13" a las "09:00"
      Cuando programo los días laborables de "Ana" como "lunes a viernes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-19" a las "10:00" por "El especialista no trabaja ese día"

    @2.1.14
    Escenario: Las alternativas respetan los días no laborables
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-12" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-12 | 10:00 |

    @2.1.14
    Escenario: Rechazar programar los días laborables de un especialista que no existe
      Cuando programo los días laborables de "Pedro" como "lunes a viernes"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.14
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

    # 2.1.15. Declarar un día no laborable
    @2.1.15
    Escenario: Declarar un día festivo
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo
      Y "Ana" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

    @2.1.15
    Escenario: Un festivo cierra la sede para todos los especialistas
      Cuando declaro festivo el "2026-12-25"
      Entonces "Luis" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

    @2.1.15
    Escenario: Un festivo no afecta a los días vecinos
      Cuando declaro festivo el "2026-12-25"
      Entonces "Ana" está disponible para "Corte" el "2026-12-24" a las "10:00"
      Y "Ana" está disponible para "Corte" el "2026-12-26" a las "10:00"

    @2.1.15
    Escenario: No se puede registrar una cita en un día festivo
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Entonces el registro es rechazado por "Día festivo"

    @2.1.15
    Escenario: Las alternativas saltan el día festivo
      Dado que el "2026-12-24" es día festivo en la sede "Centro"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-24" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-25 | 09:00 |

    @2.1.15
    Escenario: Rechazar declarar festivo un día con citas confirmadas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "Hay citas confirmadas ese día"
      Y el "2026-12-25" no figura como festivo

    @2.1.15
    Escenario: Declarar festivo un día cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo

    @2.1.15
    Escenario: Las citas de otros días no impiden declarar un festivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-24" a las "10:00"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" figura como festivo

    @2.1.15
    Escenario: Rechazar declarar festivo un día que ya lo es
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "El día ya es festivo"

    # 2.1.16. Quitar un día no laborable
    @2.1.16
    Escenario: Quitar un festivo vuelve a abrir el día
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es aceptada
      Y el "2026-12-25" no figura como festivo
      Y "Ana" está disponible para "Corte" el "2026-12-25" a las "10:00"

    @2.1.16
    Escenario: Rechazar quitar un festivo que no existe
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es rechazada por "El día no es festivo"

    # 2.1.15. Declarar un día no laborable
    @2.1.15
    Escenario: Rechazar declarar un festivo sin ser administrador
      Dado que no soy un administrador
      Cuando declaro festivo el "2026-12-25"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el "2026-12-25" no figura como festivo

    # 2.1.16. Quitar un día no laborable
    @2.1.16
    Escenario: Rechazar quitar un festivo sin ser administrador
      Dado que el "2026-12-25" es día festivo en la sede "Centro"
      Y que no soy un administrador
      Cuando quito el festivo del "2026-12-25"
      Entonces la operación es rechazada por "Acceso denegado"
      Y el "2026-12-25" figura como festivo

    # 2.1.17. Registrar una ausencia
    @2.1.17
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

    @2.1.17
    Escenario: Registrar la ausencia de un especialista
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)
      Y "Ana" no está disponible para "Corte" el "2026-12-16" a las "10:00" por "El especialista está ausente"

    @2.1.17
    Escenario: Registrar la ausencia de un solo día
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-14"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-14" a las "10:00" por "El especialista está ausente"
      Y "Ana" está disponible para "Corte" el "2026-12-15" a las "10:00"

    @2.1.17
    Escenario: La ausencia de un especialista no afecta a los demás
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
      Entonces "Luis" está disponible para "Corte" el "2026-12-16" a las "10:00"

    @2.1.17
    Escenario: Durante la ausencia las alternativas ofrecen a otro especialista
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-16" a las "10:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Luis         | 2026-12-16 | 10:00 |

    @2.1.17
    Escenario: Se pueden registrar varias ausencias
      Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-15"
      Cuando registro la ausencia de "Ana" del "2026-12-21" al "2026-12-22"
      Entonces "Ana" tiene 2 ausencia(s) registrada(s)

    @2.1.17
    Escenario: Rechazar una ausencia con rango de fechas invertido
      Cuando registro la ausencia de "Ana" del "2026-12-18" al "2026-12-14"
      Entonces la operación es rechazada por "Rango de fechas inválido"
      Y "Ana" tiene 0 ausencia(s) registrada(s)

    @2.1.17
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

    @2.1.17
    Escenario: Rechazar una ausencia que cubre citas confirmadas indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es rechazada por "El especialista tiene citas en esas fechas"
      Y "Ana" tiene 0 ausencia(s) registrada(s)

    @2.1.17
    Escenario: Una cita cancelada no impide registrar la ausencia
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)

    @2.1.17
    Escenario: Las citas de otro especialista no impiden registrar la ausencia
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-16" a las "10:00"
      Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
      Entonces la operación es aceptada
      Y "Ana" tiene 1 ausencia(s) registrada(s)

    @2.1.17
    Escenario: Rechazar la ausencia de un especialista que no existe
      Cuando registro la ausencia de "Pedro" del "2026-12-14" al "2026-12-18"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.17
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

    # 2.1.18. Crear un evento recurrente
    @2.1.18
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

    @2.1.18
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

    @2.1.18
    Escenario: Crear un evento recurrente
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)
      Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "13:00" por "Horario bloqueado"

    @2.1.18
    Escenario: No se puede registrar una cita en el horario de un descanso
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Entonces el registro es rechazado por "Horario bloqueado"

    @2.1.18
    Escenario: Un evento recurrente no afecta a los demás especialistas
      Dado que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
      Entonces "Luis" está disponible para "Corte" el "2026-12-07" a las "10:00"

    @2.1.18
    Escenario: Un especialista puede tener varios eventos con distinto nombre
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Capacitación" de "Ana" de "10:00" a "11:00" todos los días
      Entonces "Ana" tiene 2 evento(s) recurrente(s)

    @2.1.18
    Escenario: Dos especialistas pueden tener un evento con el mismo nombre
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Almuerzo" de "Luis" de "11:00" a "12:00" todos los días
      Entonces la operación es aceptada
      Y "Luis" tiene 1 evento(s) recurrente(s)
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.1.18
    Escenario: Rechazar un evento recurrente duplicado
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "15:00" a "16:00" todos los días
      Entonces la operación es rechazada por "El evento ya existe"
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.1.18
    Esquema del escenario: Rechazar un evento con horario inválido
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "<desde>" a "<hasta>" todos los días
      Entonces la operación es rechazada por "Horario del evento inválido"

      Ejemplos:
        | desde | hasta |
        | 14:00 | 13:00 |
        | 13:00 | 13:00 |

    @2.1.18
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

    @2.1.18
    Escenario: Rechazar un evento que choca con una cita confirmada indicando el motivo
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "Hay citas confirmadas en el horario del evento"
      Y "Ana" tiene 0 evento(s) recurrente(s)

    @2.1.18
    Escenario: Un evento semanal no choca con citas de otros días
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "09:00"
      Cuando creo el evento recurrente "Reunión" de "Ana" de "09:00" a "10:00" los días "lunes"
      Entonces la operación es aceptada
      Y "Ana" no está disponible para "Corte" el "2026-12-07" a las "09:00" por "Horario bloqueado"
      Y "Ana" está disponible para "Corte" el "2026-12-14" a las "10:00"

    @2.1.18
    Escenario: Una cita cancelada no impide crear el evento
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Y que se canceló la cita de "Marta"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.1.18
    Escenario: Una cita que ya pasó no impide crear el evento
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es aceptada
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.1.18
    Escenario: Las alternativas respetan el descanso del especialista
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-07" a las "13:00"
      Entonces el sistema propone en este orden:
        | especialista | fecha      | hora  |
        | Ana          | 2026-12-07 | 12:30 |
        | Ana          | 2026-12-07 | 12:00 |
        | Ana          | 2026-12-07 | 14:00 |

    @2.1.18
    Escenario: Rechazar crear un evento para un especialista que no existe
      Cuando creo el evento recurrente "Almuerzo" de "Pedro" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.18
    Escenario: Rechazar crear eventos sin ser administrador
      Dado que no soy un administrador
      Cuando creo el evento recurrente "Almuerzo" de "Ana" de "13:00" a "14:00" todos los días
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Ana" tiene 0 evento(s) recurrente(s)

    # 2.1.19. Eliminar un evento recurrente
    @2.1.19
    Escenario: Eliminar un evento recurrente libera el horario
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces la operación es aceptada
      Y "Ana" tiene 0 evento(s) recurrente(s)
      Y "Ana" está disponible para "Corte" el "2026-12-07" a las "13:00"

    @2.1.19
    Escenario: Después de eliminar el evento se puede registrar una cita en ese horario
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Y que se eliminó el evento recurrente "Almuerzo" de "Ana"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "13:00"
      Entonces el registro es "aceptado"

    @2.1.19
    Escenario: Eliminar un evento no afecta a los otros eventos del especialista
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "13:00" a "14:00" todos los días
      Y que "Ana" tiene el evento recurrente "Capacitación" de "10:00" a "11:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces "Ana" no está disponible para "Corte" el "2026-12-07" a las "10:00" por "Horario bloqueado"
      Y "Ana" tiene 1 evento(s) recurrente(s)

    @2.1.19
    Escenario: Eliminar un evento de un especialista no afecta al evento del mismo nombre de otro
      Dado que "Ana" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
      Y que "Luis" tiene el evento recurrente "Almuerzo" de "11:00" a "12:00" todos los días
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces "Luis" no está disponible para "Corte" el "2026-12-07" a las "11:00" por "Horario bloqueado"

    @2.1.19
    Escenario: Rechazar eliminar un evento que no existe
      Cuando elimino el evento recurrente "Almuerzo" de "Ana"
      Entonces la operación es rechazada por "El evento no existe"

    @2.1.19
    Escenario: Rechazar eliminar un evento de un especialista que no existe
      Cuando elimino el evento recurrente "Almuerzo" de "Pedro"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.1.19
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

    # 2.1.20. Consultar el personal en turno por sede
    @2.1.20
    Escenario: Ver quién está en turno y dónde
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | estado   |
        | Centro | Ana          | en turno |
        | Centro | Luis         | en turno |
        | Norte  | Eva          | en turno |

    @2.1.20
    Escenario: El mapa incluye la ubicación de cada sede
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | x | y |
        | Centro | Ana          | 0 | 0 |
        | Centro | Luis         | 0 | 0 |
        | Norte  | Eva          | 3 | 4 |

    @2.1.20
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

    @2.1.20
    Escenario: Un especialista ausente figura fuera de turno
      Dado que "Ana" tiene una ausencia del "2026-12-07" al "2026-12-07"
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | especialista | estado         |
        | Ana          | fuera de turno |
        | Luis         | en turno       |
        | Eva          | en turno       |

    @2.1.20
    Escenario: Un día no laborable figura fuera de turno
      Dado que "Ana" trabaja los días "lunes a viernes"
      Cuando consulto el mapa del personal el "2026-12-13" a las "10:30"
      Entonces el mapa muestra:
        | especialista | estado         |
        | Ana          | fuera de turno |
        | Luis         | en turno       |

    @2.1.20
    Escenario: Un festivo de la sede deja a su personal fuera de turno
      Dado que el "2026-12-07" es día festivo en la sede "Centro"
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa muestra:
        | sede   | especialista | estado         |
        | Centro | Ana          | fuera de turno |
        | Centro | Luis         | fuera de turno |
        | Norte  | Eva          | en turno       |

    @2.1.20
    Escenario: Una sede cerrada no aparece en el mapa
      Dado que la sede "Norte" está cerrada
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces el mapa no muestra a "Eva"

    @2.1.20
    Escenario: Rechazar el mapa sin ser administrador
      Dado que no soy un administrador
      Cuando consulto el mapa del personal el "2026-12-07" a las "10:30"
      Entonces la operación es rechazada por "Acceso denegado"
