# language: es
@objetivo-5 @capacidad-5.1
Característica: Ficha e historial del cliente
  Como cliente o empleado del salón
  Quiero guardar las preferencias del cliente y consultar su historial de citas
  Para ofrecer una atención personalizada

  # Reglas: R9 el especialista favorito se asigna primero si está disponible
  #         R22 el historial muestra citas realizadas y canceladas, de la más reciente a la más antigua
  #         R19 las notas de las citas solo las ve el personal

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

  # 5.1.1. Registrar preferencias del cliente
  @5.1.1
  Escenario: Registrar el especialista favorito
    Cuando "Marta" registra la preferencia "especialista favorito" con el valor "Luis"
    Entonces la operación es aceptada
    Y la ficha de "Marta" es:
      | preferencia           | valor |
      | especialista favorito | Luis  |

  @5.1.1
  Escenario: Registrar varias preferencias
    Dado que "Marta" registró la preferencia "alergias" con el valor "látex"
    Cuando "Marta" registra la preferencia "horario preferido" con el valor "tarde"
    Entonces la ficha de "Marta" es:
      | preferencia       | valor |
      | alergias          | látex |
      | horario preferido | tarde |

  @5.1.1
  Escenario: Actualizar una preferencia reemplaza el valor anterior
    Dado que "Marta" registró la preferencia "especialista favorito" con el valor "Luis"
    Cuando "Marta" registra la preferencia "especialista favorito" con el valor "Ana"
    Entonces la ficha de "Marta" es:
      | preferencia           | valor |
      | especialista favorito | Ana   |

  @5.1.1
  Escenario: Las preferencias son personales de cada cliente
    Dado que "Marta" registró la preferencia "alergias" con el valor "látex"
    Entonces la ficha de "Pedro" está vacía

  @5.1.1
  Esquema del escenario: Validación de las preferencias
    Cuando "Marta" registra la preferencia "<tipo>" con el valor "<valor>"
    Entonces la operación es "<resultado>"
    Y la operación termina con el motivo "<motivo>"

    Ejemplos:
      | tipo                  | valor | resultado | motivo                         |
      | especialista favorito | Ana   | aceptada  | ninguno                        |
      | especialista favorito | Pedro | rechazada | El especialista no existe      |
      | alergias              | látex | aceptada  | ninguno                        |
      | horario preferido     | tarde | aceptada  | ninguno                        |
      | horario preferido     | noche | rechazada | Horario preferido no válido    |
      | color favorito        | rojo  | rechazada | Preferencia no válida          |

  @5.1.1
  Escenario: Rechazar una preferencia sin valor
    Cuando "Marta" registra la preferencia "alergias" sin valor
    Entonces la operación es rechazada por "El valor de la preferencia no puede estar vacío"
    Y la ficha de "Marta" está vacía

  @5.1.1
  Escenario: Reservar sin elegir especialista asigna al favorito
    Dado que "Marta" registró la preferencia "especialista favorito" con el valor "Luis"
    Cuando "Marta" intenta reservar "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la cita queda asignada a "Luis"

  @5.1.1
  Escenario: Si el favorito está ocupado se asigna otro especialista disponible
    Dado que "Marta" registró la preferencia "especialista favorito" con el valor "Luis"
    Y que "Luis" tiene una cita de "Corte" el "2026-12-07" a las "10:00"
    Cuando "Marta" intenta reservar "Corte" sin elegir especialista el "2026-12-07" a las "10:00"
    Entonces la reserva es "aceptada"
    Y la cita queda asignada a "Ana"

  @5.1.1
  Escenario: El favorito no se aplica si el cliente elige a otro especialista
    Dado que "Marta" registró la preferencia "especialista favorito" con el valor "Luis"
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la cita queda asignada a "Ana"

  # 5.1.2. Consultar historial de citas
  @5.1.2
  Escenario: Ver el historial de citas realizadas de la más reciente a la más antigua
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Marta" reservó "Tinte" con "Ana" el "2026-12-04" a las "11:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-04 | 11:00 | Tinte    | Ana          | realizada |
      | 2026-12-03 | 10:00 | Corte    | Ana          | realizada |

  @5.1.2
  Escenario: El historial incluye las citas canceladas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-05" a las "10:00"
    Y que "Marta" canceló su última reserva
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-05 | 10:00 | Corte    | Ana          | cancelada |

  @5.1.2
  Escenario: El historial no incluye las citas futuras
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-15" a las "10:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.1.2
  Escenario: Una cita que aún no termina no está en el historial
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "11:00"
    Cuando consulto el historial de "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.1.2
  Escenario: Una cita que acaba de terminar ya está en el historial
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "11:30"
    Cuando consulto el historial de "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-07 | 10:00 | Tinte    | Ana          | realizada |

  @5.1.2
  Escenario: Cliente nuevo sin historial
    Cuando consulto el historial de "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.1.2
  Escenario: El historial no mezcla las citas de otros clientes
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Luis" el "2026-12-03" a las "11:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Pedro"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-03 | 11:00 | Corte    | Luis         | realizada |

  @5.1.2
  Escenario: El personal ve las notas de las citas en el historial
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la última reserva de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Marta" como personal del salón
    Entonces el historial muestra la nota "Prefiere agua fría"

  @5.1.2
  Escenario: El cliente no ve las notas internas en su historial
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la última reserva de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial de "Marta"
    Entonces el historial no muestra notas
