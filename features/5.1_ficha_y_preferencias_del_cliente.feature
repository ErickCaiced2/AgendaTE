# language: es
@objetivo-5 @capacidad-5.1
Característica: Ficha y preferencias del cliente
  Como personal del salón
  Quiero registrar las preferencias de cada cliente y consultar su ficha
  Para ofrecerle una atención personalizada cada vez que vuelva

  # Reglas: R9 sin especialista elegido se asigna el favorito del cliente si está disponible
  #         R35 registrar una preferencia indica quién la registró; el contacto debe ser un correo
  #             válido; la ficha muestra quién la actualizó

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
    Y que soy el personal "Rosa"

  # 5.1.1. Registrar preferencias del cliente
  @5.1.1
  Escenario: Registrar el especialista favorito
    Cuando registro la preferencia "especialista favorito" de "Marta" con el valor "Luis"
    Entonces la operación es aceptada
    Y la ficha de "Marta" es:
      | preferencia           | valor |
      | especialista favorito | Luis  |

  @5.1.1
  Escenario: Registrar varias preferencias
    Dado que registré la preferencia "alergias" de "Marta" con el valor "látex"
    Cuando registro la preferencia "horario preferido" de "Marta" con el valor "tarde"
    Entonces la ficha de "Marta" es:
      | preferencia       | valor |
      | alergias          | látex |
      | horario preferido | tarde |

  @5.1.1
  Escenario: Actualizar una preferencia reemplaza el valor anterior
    Dado que registré la preferencia "especialista favorito" de "Marta" con el valor "Luis"
    Cuando registro la preferencia "especialista favorito" de "Marta" con el valor "Ana"
    Entonces la ficha de "Marta" es:
      | preferencia           | valor |
      | especialista favorito | Ana   |

  @5.1.1
  Escenario: Las preferencias son personales de cada cliente
    Dado que registré la preferencia "alergias" de "Marta" con el valor "látex"
    Entonces la ficha de "Pedro" está vacía

  @5.1.1
  Esquema del escenario: Validación de las preferencias
    Cuando registro la preferencia "<tipo>" de "Marta" con el valor "<valor>"
    Entonces la operación es "<resultado>"
    Y la operación termina con el motivo "<motivo>"

    Ejemplos:
      | tipo                  | valor | resultado | motivo                      |
      | especialista favorito | Ana   | aceptada  | ninguno                     |
      | especialista favorito | Pedro | rechazada | El especialista no existe   |
      | alergias              | látex | aceptada  | ninguno                     |
      | horario preferido     | tarde | aceptada  | ninguno                     |
      | horario preferido     | noche | rechazada | Horario preferido no válido |
      | color favorito        | rojo  | rechazada | Preferencia no válida       |

  @5.1.1
  Esquema del escenario: Validación del contacto del cliente
    Cuando registro la preferencia "contacto" de "Marta" con el valor "<valor>"
    Entonces la operación es "<resultado>"
    Y la operación termina con el motivo "<motivo>"

    Ejemplos:
      | valor           | resultado | motivo                                |
      | marta@correo.ch | aceptada  | ninguno                               |
      | marta@correo    | rechazada | El contacto debe ser un correo válido |
      | marta.correo.ch | rechazada | El contacto debe ser un correo válido |
      | @correo.ch      | rechazada | El contacto debe ser un correo válido |
      | marta @correo.ch | rechazada | El contacto debe ser un correo válido |

  @5.1.1
  Escenario: Rechazar una preferencia sin valor
    Cuando registro la preferencia "alergias" de "Marta" sin valor
    Entonces la operación es rechazada por "El valor de la preferencia no puede estar vacío"
    Y la ficha de "Marta" está vacía

  @5.1.1
  Escenario: Rechazar una preferencia sin nombre de cliente
    Cuando registro la preferencia "alergias" de " " con el valor "látex"
    Entonces la operación es rechazada por "El nombre del cliente es obligatorio"

  @5.1.1
  Escenario: Rechazar registrar una preferencia sin saber quién la registra
    Dado que soy el personal " "
    Cuando registro la preferencia "alergias" de "Marta" con el valor "látex"
    Entonces la operación es rechazada por "Debe indicar quién realiza el cambio"
    Y la ficha de "Marta" está vacía

  @5.1.1
  Escenario: Al registrar sin elegir especialista se asigna al favorito
    Dado que registré la preferencia "especialista favorito" de "Marta" con el valor "Luis"
    Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"
    Y la cita queda asignada a "Luis"

  @5.1.1
  Escenario: Si el favorito está ocupado se asigna otro especialista disponible
    Dado que registré la preferencia "especialista favorito" de "Marta" con el valor "Luis"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando registro una cita presencial para "Marta" de "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"
    Y la cita queda asignada a "Ana"

  @5.1.1
  Escenario: El favorito no se aplica si se elige a otro especialista
    Dado que registré la preferencia "especialista favorito" de "Marta" con el valor "Luis"
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la cita queda asignada a "Ana"

  # 5.1.2. Consultar la ficha del cliente
  @5.1.2
  Escenario: Ver la ficha de un cliente con sus preferencias
    Dado que registré la preferencia "alergias" de "Marta" con el valor "látex"
    Y que registré la preferencia "contacto" de "Marta" con el valor "marta@correo.ch"
    Cuando consulto la ficha del cliente "Marta"
    Entonces el sistema muestra la ficha con las preferencias:
      | preferencia | valor           |
      | alergias    | látex           |
      | contacto    | marta@correo.ch |

  @5.1.2
  Escenario: La ficha guarda el valor sin espacios sobrantes
    Dado que registré la preferencia "alergias" de "Marta" con el valor "  látex "
    Cuando consulto la ficha del cliente "Marta"
    Entonces el sistema muestra la ficha con las preferencias:
      | preferencia | valor |
      | alergias    | látex |

  @5.1.2
  Escenario: La ficha muestra quién la actualizó por última vez
    Dado que registré la preferencia "alergias" de "Marta" con el valor "látex"
    Y que soy el personal "Eva"
    Y que registré la preferencia "horario preferido" de "Marta" con el valor "tarde"
    Cuando consulto la ficha del cliente "Marta"
    Entonces la ficha figura actualizada por "Eva"

  @5.1.2
  Escenario: Cliente sin preferencias registradas
    Cuando consulto la ficha del cliente "Marta"
    Entonces el sistema informa "Sin preferencias registradas"

  @5.1.2
  Escenario: La ficha de un cliente no muestra las preferencias de otro
    Dado que registré la preferencia "alergias" de "Marta" con el valor "látex"
    Cuando consulto la ficha del cliente "Pedro"
    Entonces el sistema informa "Sin preferencias registradas"

  @5.1.2
  Escenario: La ficha refleja una preferencia actualizada
    Dado que registré la preferencia "horario preferido" de "Marta" con el valor "mañana"
    Y que registré la preferencia "horario preferido" de "Marta" con el valor "tarde"
    Cuando consulto la ficha del cliente "Marta"
    Entonces el sistema muestra la ficha con las preferencias:
      | preferencia       | valor |
      | horario preferido | tarde |

  @5.1.2
  Escenario: Rechazar consultar la ficha sin nombre de cliente
    Cuando consulto la ficha del cliente " "
    Entonces la operación es rechazada por "El nombre del cliente es obligatorio"
