# language: es
@objetivo-6 @capacidad-6.1
Característica: Catálogo de servicios y sedes
  Como administrador del salón
  Quiero gestionar los servicios con su duración y las sedes de la cadena
  Para mantener actualizada la oferta que ven los clientes

  # Reglas: R15 duración múltiplo de 30 minutos, máximo 240
  #         R23 solo el administrador gestiona el catálogo
  #         R24 no se elimina un servicio ni se cierra una sede con citas confirmadas futuras
  #         R25 cambiar la duración de un servicio no altera las citas ya reservadas

  Antecedentes:
    Dado la cadena de salones con las sedes:
      | nombre | ciudad | x | y |
      | Centro | Zúrich | 0 | 0 |
      | Norte  | Zúrich | 3 | 4 |
    Y la sede "Centro" ofrece los servicios:
      | servicio | duracion_min | tipo    |
      | Corte    | 30           | Cabello |
      | Tinte    | 90           | Cabello |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"
    Y que soy un administrador

  # 6.1.1. Gestionar servicios y su duración
  @6.1.1
  Escenario: Crear un servicio nuevo
    Cuando se crea el servicio "Peinado" de 60 minutos del tipo "Cabello"
    Entonces la operación es aceptada
    Y el servicio "Peinado" dura 60 minutos en la sede "Centro"

  @6.1.1
  Escenario: Un servicio nuevo aparece en la búsqueda por tipo
    Cuando se crea el servicio "Peinado" de 60 minutos del tipo "Cabello"
    Y busco servicios de tipo "Cabello"
    Entonces el sistema muestra los servicios en este orden:
      | sede   | servicio | duracion_min |
      | Centro | Corte    | 30           |
      | Centro | Peinado  | 60           |
      | Centro | Tinte    | 90           |

  @6.1.1
  Escenario: Rechazar un servicio duplicado
    Cuando se crea el servicio "Corte" de 60 minutos del tipo "Cabello"
    Entonces la operación es rechazada por "El servicio ya existe"
    Y el servicio "Corte" dura 30 minutos en la sede "Centro"

  @6.1.1
  Esquema del escenario: Duración permitida para un servicio nuevo
    Cuando se crea el servicio "Prueba" de <minutos> minutos del tipo "Cabello"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | minutos | resultado |
      | 0       | rechazada |
      | 15      | rechazada |
      | 45      | rechazada |
      | 270     | rechazada |
      | 30      | aceptada  |
      | 240     | aceptada  |

  @6.1.1
  Escenario: Cambiar la duración de un servicio
    Cuando se cambia la duración del servicio "Corte" a 60 minutos
    Entonces la operación es aceptada
    Y el servicio "Corte" dura 60 minutos en la sede "Centro"

  @6.1.1
  Escenario: Las nuevas reservas usan la nueva duración y las anteriores se conservan
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se cambia la duración del servicio "Corte" a 60 minutos
    Y "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Entonces la reserva de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
    Y la confirmación muestra:
      | campo  | valor |
      | inicio | 11:00 |
      | fin    | 12:00 |

  @6.1.1
  Escenario: Rechazar una duración inválida al modificar un servicio
    Cuando se cambia la duración del servicio "Corte" a 45 minutos
    Entonces la operación es rechazada por "Duración inválida (múltiplos de 30 minutos, máximo 240)"
    Y el servicio "Corte" dura 30 minutos en la sede "Centro"

  @6.1.1
  Escenario: Rechazar modificar un servicio que no existe
    Cuando se cambia la duración del servicio "Masaje" a 60 minutos
    Entonces la operación es rechazada por "El servicio no existe"

  @6.1.1
  Escenario: Eliminar un servicio sin citas
    Cuando se elimina el servicio "Tinte"
    Entonces la operación es aceptada
    Y el servicio "Tinte" no existe en la sede "Centro"
    Y "Ana" ya no ofrece "Tinte"

  @6.1.1
  Escenario: Rechazar eliminar un servicio con citas futuras
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se elimina el servicio "Tinte"
    Entonces la operación es rechazada por "El servicio tiene citas futuras"
    Y el servicio "Tinte" dura 90 minutos en la sede "Centro"

  @6.1.1
  Escenario: Eliminar un servicio cuyas citas fueron canceladas
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando se elimina el servicio "Tinte"
    Entonces la operación es aceptada

  @6.1.1
  Escenario: Rechazar eliminar un servicio que no existe
    Cuando se elimina el servicio "Masaje"
    Entonces la operación es rechazada por "El servicio no existe"

  @6.1.1
  Escenario: Rechazar crear un servicio sin ser administrador
    Dado que no soy un administrador
    Cuando se crea el servicio "Peinado" de 60 minutos del tipo "Cabello"
    Entonces la operación es rechazada por "Acceso denegado"
    Y el servicio "Peinado" no existe en la sede "Centro"

  @6.1.1
  Escenario: Rechazar modificar o eliminar un servicio sin ser administrador
    Dado que no soy un administrador
    Cuando se cambia la duración del servicio "Corte" a 60 minutos
    Entonces la operación es rechazada por "Acceso denegado"
    Y el servicio "Corte" dura 30 minutos en la sede "Centro"

  # 6.1.2. Gestionar sedes
  @6.1.2
  Escenario: Crear una sede nueva
    Cuando se crea la sede "Lago" en la ciudad "Ginebra" en el punto (30, 40)
    Entonces la operación es aceptada
    Y la cadena tiene 3 sede(s)
    Y la sede "Lago" no tiene servicios ni especialistas

  @6.1.2
  Escenario: Una sede nueva aparece al filtrar por ciudad
    Cuando se crea la sede "Lago" en la ciudad "Ginebra" en el punto (30, 40)
    Y busco las sedes de la ciudad "Ginebra"
    Entonces el sistema muestra las sedes en este orden:
      | sede |
      | Lago |

  @6.1.2
  Escenario: Rechazar una sede duplicada
    Cuando se crea la sede "Centro" en la ciudad "Zúrich" en el punto (1, 1)
    Entonces la operación es rechazada por "La sede ya existe"
    Y la cadena tiene 2 sede(s)

  @6.1.2
  Escenario: Rechazar una sede sin ciudad
    Cuando se crea la sede "Lago" sin ciudad
    Entonces la operación es rechazada por "La ciudad es obligatoria"
    Y la cadena tiene 2 sede(s)

  @6.1.2
  Escenario: Cerrar una sede sin citas
    Cuando se cierra la sede "Norte"
    Entonces la operación es aceptada
    Y busco las sedes de la ciudad "Zúrich"
    Y el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |

  @6.1.2
  Escenario: Rechazar cerrar una sede con citas futuras
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se cierra la sede "Centro"
    Entonces la operación es rechazada por "La sede tiene citas futuras"

  @6.1.2
  Escenario: Cerrar una sede cuyas citas fueron canceladas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando se cierra la sede "Centro"
    Entonces la operación es aceptada

  @6.1.2
  Escenario: Rechazar cerrar una sede que no existe
    Cuando se cierra la sede "Lago"
    Entonces la operación es rechazada por "La sede no existe"

  @6.1.2
  Escenario: Rechazar gestionar sedes sin ser administrador
    Dado que no soy un administrador
    Cuando se cierra la sede "Norte"
    Entonces la operación es rechazada por "Acceso denegado"
    Y busco las sedes de la ciudad "Zúrich"
    Y el sistema muestra las sedes en este orden:
      | sede   |
      | Centro |
      | Norte  |
