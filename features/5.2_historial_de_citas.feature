# language: es
@objetivo-5 @capacidad-5.2
Característica: Historial de citas
  Como personal del salón
  Quiero consultar las citas pasadas y canceladas de un cliente con las notas del personal
  Para recordar qué se le hizo y atenderlo mejor

  # Reglas: R22 el historial muestra las citas realizadas (ya terminaron) y las canceladas,
  #             de la más reciente a la más antigua
  #         R19 las notas de las citas las ve el personal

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

  # 5.2.1. Consultar el historial de citas de un cliente
  @5.2.1
  Escenario: Ver las citas realizadas de la más reciente a la más antigua
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-04" a las "11:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-04 | 11:00 | Tinte    | Ana          | realizada |
      | 2026-12-03 | 10:00 | Corte    | Ana          | realizada |

  @5.2.1
  Escenario: El historial indica el canal por el que se registró cada cita
    Dado que registré una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | canal      |
      | 2026-12-03 | 10:00 | telefónica |

  @5.2.1
  Escenario: El historial incluye las citas canceladas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-05" a las "10:00"
    Y que se canceló la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-05 | 10:00 | Corte    | Ana          | cancelada |

  @5.2.1
  Escenario: Una cita cancelada que era futura también está en el historial
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-15" a las "10:00"
    Y que se canceló la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | estado    |
      | 2026-12-15 | 10:00 | Corte    | cancelada |

  @5.2.1
  Escenario: Las citas realizadas y canceladas se ordenan juntas por fecha
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-05" a las "10:00"
    Y que se canceló la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | servicio | estado    |
      | 2026-12-05 | Tinte    | cancelada |
      | 2026-12-03 | Corte    | realizada |

  @5.2.1
  Escenario: El historial no incluye las citas futuras confirmadas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-15" a las "10:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.2.1
  Escenario: Una cita que aún no termina no está en el historial
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "11:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.2.1
  Esquema del escenario: Una cita del 2026-12-07 de 10:00 a 11:30 entra al historial al terminar
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "<hora>"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema encuentra <cantidad> registro(s) en el historial

    Ejemplos:
      | hora  | cantidad |
      | 11:29 | 0        |
      | 11:30 | 1        |
      | 11:31 | 1        |

  @5.2.1
  Escenario: Cliente nuevo sin historial
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema informa "Sin historial de citas"

  @5.2.1
  Escenario: El historial no mezcla las citas de otros clientes
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-03" a las "11:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Pedro"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-03 | 11:00 | Corte    | Luis         | realizada |

  @5.2.1
  Escenario: Una cita reprogramada aparece una sola vez en su nueva fecha
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-04" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-05" a las "11:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | hora  | servicio | especialista | estado    |
      | 2026-12-05 | 11:00 | Corte    | Ana          | realizada |

  @5.2.1
  Escenario: El personal ve las notas de las citas en el historial
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | notas              |
      | 2026-12-03 | Prefiere agua fría |

  @5.2.1
  Escenario: Una cita sin notas se muestra sin notas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-03" a las "10:00"
    Y que la fecha y hora actual es "2026-12-10" a las "09:00"
    Cuando consulto el historial del cliente "Marta"
    Entonces el sistema muestra el historial en este orden:
      | fecha      | notas |
      | 2026-12-03 |       |

  @5.2.1
  Escenario: Rechazar consultar el historial sin nombre de cliente
    Cuando consulto el historial del cliente " "
    Entonces la operación es rechazada por "El nombre del cliente es obligatorio"
