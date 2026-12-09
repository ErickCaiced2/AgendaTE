# language: es
@objetivo-2 @capacidad-2.3
Característica: Consulta de la agenda
  Como personal del salón
  Quiero ver la agenda de cada especialista, las citas de un cliente y dejar notas en las citas
  Para organizar la jornada y atender mejor a cada cliente

  # Reglas: R12 las citas de un cliente son las confirmadas desde "ahora", en orden cronológico
  #         R19 cualquier persona del personal agrega notas (máximo 200 caracteres); queda su nombre
  #             como autor y el cliente no las ve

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

  # 2.3.1. Consultar la agenda de un especialista
  @2.3.1
  Escenario: Ver la agenda del día en orden cronológico
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | fin   | cliente | servicio |
      | 10:00 | 10:30 | Pedro   | Corte    |
      | 14:00 | 15:30 | Marta   | Tinte    |

  @2.3.1
  Escenario: La agenda indica el canal por el que se registró cada cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que registré una cita telefónica para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | cliente | canal      |
      | 10:00 | Marta   | presencial |
      | 11:00 | Pedro   | telefónica |

  @2.3.1
  Escenario: Agenda de un día sin citas
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @2.3.1
  Escenario: La agenda solo muestra las citas del día consultado
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @2.3.1
  Escenario: La agenda no muestra las citas de otro especialista
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @2.3.1
  Escenario: La agenda no muestra las citas canceladas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @2.3.1
  Escenario: Una cita reprogramada aparece en su nuevo día
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "11:00"
    Cuando consulto la agenda de "Ana" del "2026-12-08"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | fin   | cliente | servicio |
      | 11:00 | 11:30 | Marta   | Corte    |

  @2.3.1
  Escenario: Una cita reasignada aparece en la agenda del nuevo especialista
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reasignó la cita de "Marta" a "Luis"
    Cuando consulto la agenda de "Luis" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | cliente | servicio |
      | 10:00 | Marta   | Corte    |

  @2.3.1
  Escenario: Consultar la agenda de un especialista que no existe
    Cuando consulto la agenda de "Pedro" del "2026-12-07"
    Entonces la operación es rechazada por "El especialista no existe"

  # 2.3.2. Consultar las citas de un cliente
  @2.3.2
  Escenario: Ver las citas futuras de un cliente en orden cronológico
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-09" a las "15:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que registré una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema muestra las citas del cliente en este orden:
      | fecha      | hora  | servicio | especialista | canal      |
      | 2026-12-07 | 10:00 | Corte    | Luis         | presencial |
      | 2026-12-08 | 11:00 | Corte    | Ana          | telefónica |
      | 2026-12-09 | 15:00 | Tinte    | Ana          | presencial |

  @2.3.2
  Escenario: Un cliente sin citas
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  @2.3.2
  Escenario: Las citas de un cliente no incluyen las de otros
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "11:00"
    Cuando consulto las citas del cliente "Marta"
    Entonces la lista no incluye citas de "Pedro"

  @2.3.2
  Escenario: Las citas canceladas no aparecen
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  @2.3.2
  Escenario: Las citas que ya pasaron no aparecen
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-08" a las "09:00"
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema informa "No tiene citas programadas"

  @2.3.2
  Escenario: Una cita que empieza ahora todavía aparece
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "10:00"
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema muestra las citas del cliente en este orden:
      | fecha      | hora  | servicio | especialista |
      | 2026-12-07 | 10:00 | Corte    | Ana          |

  @2.3.2
  Escenario: Las citas del cliente reflejan una reprogramación y una reasignación
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-08" a las "11:00"
    Y que se reasignó la cita de "Marta" a "Luis"
    Cuando consulto las citas del cliente "Marta"
    Entonces el sistema muestra las citas del cliente en este orden:
      | fecha      | hora  | servicio | especialista |
      | 2026-12-08 | 11:00 | Corte    | Luis         |

  @2.3.2
  Escenario: Rechazar la consulta sin nombre de cliente
    Cuando consulto las citas del cliente " "
    Entonces la operación es rechazada por "El nombre del cliente es obligatorio"

  # 2.3.3. Agregar notas a una cita
  @2.3.3
  Escenario: El personal agrega una nota a una cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando agrego la nota "Prefiere agua fría" a la cita de "Marta"
    Entonces la operación es aceptada
    Y la cita de "Marta" tiene las notas:
      | autor | nota               |
      | Rosa  | Prefiere agua fría |

  @2.3.3
  Escenario: Las notas se acumulan en el orden en que se agregan y guardan su autor
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
    Cuando agrego la nota "Alérgica al amoníaco" a la cita de "Marta"
    Entonces la cita de "Marta" tiene las notas:
      | autor | nota                 |
      | Ana   | Prefiere agua fría   |
      | Rosa  | Alérgica al amoníaco |

  @2.3.3
  Escenario: Rechazar una nota vacía
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando agrego una nota vacía a la cita de "Marta"
    Entonces la operación es rechazada por "La nota no puede estar vacía"
    Y la cita de "Marta" tiene 0 nota(s)

  @2.3.3
  Escenario: Rechazar una nota sin saber quién la escribe
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que soy el personal " "
    Cuando agrego la nota "Llegó tarde" a la cita de "Marta"
    Entonces la operación es rechazada por "Debe indicar quién agrega la nota"
    Y la cita de "Marta" tiene 0 nota(s)

  @2.3.3
  Esquema del escenario: Largo máximo de una nota (200 caracteres)
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando agrego una nota de <caracteres> caracteres a la cita de "Marta"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | caracteres | resultado |
      | 1          | aceptada  |
      | 200        | aceptada  |
      | 201        | rechazada |

  @2.3.3
  Escenario: Rechazar una nota demasiado larga indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando agrego una nota de 201 caracteres a la cita de "Marta"
    Entonces la operación es rechazada por "La nota es demasiado larga (máximo 200 caracteres)"
    Y la cita de "Marta" tiene 0 nota(s)

  @2.3.3
  Escenario: Agregar una nota a una cita que no existe
    Cuando agrego la nota "Llegó tarde" a la cita con código "R-9999"
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  @2.3.3
  Escenario: La agenda del especialista muestra las notas de cada cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | cliente | notas              |
      | 10:00 | Marta   | Prefiere agua fría |

  @2.3.3
  Escenario: Las notas se conservan al reasignar la cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la cita de "Marta" tiene las notas:
      | autor | nota               |
      | Ana   | Prefiere agua fría |
    Y la cita de "Marta" queda asignada a "Luis"

  @2.3.3
  Escenario: El comprobante de la cita no muestra las notas internas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la cita de "Marta"
    Entonces el comprobante de la cita de "Marta" no muestra las notas
