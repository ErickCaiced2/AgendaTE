# language: es
@objetivo-4 @capacidad-4.1
Característica: Agenda del personal
  Como empleado del salón
  Quiero ver mi agenda, reasignar citas a mis compañeros y dejar notas en las citas
  Para organizar mi jornada y atender mejor a cada cliente

  # Reglas: R18 reasignar exige que el nuevo especialista ofrezca el servicio y esté libre
  #         R19 solo el especialista asignado agrega notas; el cliente no las ve

  Antecedentes:
    Dado la sede "Centro" con los servicios:
      | servicio | duracion_min |
      | Corte    | 30           |
      | Tinte    | 90           |
    Y la sede "Centro" tiene los especialistas:
      | nombre | servicios    | entrada | salida |
      | Ana    | Corte, Tinte | 09:00   | 18:00  |
      | Luis   | Corte        | 09:00   | 13:00  |
      | Eva    | Corte        | 09:00   | 18:00  |
    Y que la fecha y hora actual es "2026-12-02" a las "09:00"

  # 4.1.1. Consultar agenda del empleado
  @4.1.1
  Escenario: Ver la agenda del día en orden cronológico
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "14:00"
    Y que "Pedro" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | fin   | cliente | servicio |
      | 10:00 | 10:30 | Pedro   | Corte    |
      | 14:00 | 15:30 | Marta   | Tinte    |

  @4.1.1
  Escenario: Agenda de un día sin citas
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @4.1.1
  Escenario: La agenda solo muestra las citas del día consultado
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-08" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @4.1.1
  Escenario: La agenda no muestra las citas de otro especialista
    Dado que "Marta" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @4.1.1
  Escenario: La agenda no muestra las citas canceladas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema informa "No tiene citas para esa fecha"

  @4.1.1
  Escenario: Una cita reprogramada aparece en su nuevo día
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" reprogramó su última reserva para el "2026-12-08" a las "11:00"
    Cuando consulto la agenda de "Ana" del "2026-12-08"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | fin   | cliente | servicio |
      | 11:00 | 11:30 | Marta   | Corte    |

  @4.1.1
  Escenario: Consultar la agenda de un especialista que no existe
    Cuando consulto la agenda de "Pedro" del "2026-12-07"
    Entonces la operación es rechazada por "El especialista no existe"

  # 4.1.2. Reasignar una cita a otro empleado
  @4.1.2
  Escenario: Reasignar una cita a un compañero disponible
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la operación es aceptada
    Y la reserva de "Marta" queda asignada a "Luis"
    Y la reserva de "Marta" queda el "2026-12-07" de "10:00" a "10:30"
    Y la agenda de "Ana" el "2026-12-07" tiene 0 cita(s)
    Y la agenda de "Luis" el "2026-12-07" tiene 1 cita(s)

  @4.1.2
  Escenario: Notificar la reasignación al cliente y a ambos especialistas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces el sistema envía a "Marta" una notificación de "reasignación" con el mensaje:
      """
      Su cita de Corte del 2026-12-07 a las 10:00 ahora será atendida por Luis (R-0001)
      """
    Y el sistema envía a "Luis" una notificación de "reasignación" con el mensaje:
      """
      Se le asignó la cita de Marta (Corte) el 2026-12-07 a las 10:00 (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "reasignación" con el mensaje:
      """
      Se retiró de su agenda la cita de Marta (Corte) del 2026-12-07 a las 10:00 (R-0001)
      """

  @4.1.2
  Escenario: Rechazar la reasignación si el compañero no ofrece el servicio
    Dado que "Marta" reservó "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la operación es rechazada por "El especialista no ofrece el servicio"
    Y la reserva de "Marta" queda asignada a "Ana"

  @4.1.2
  Escenario: Rechazar la reasignación si el compañero está ocupado
    Dado que "Pedro" reservó "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la operación es rechazada por "Horario ocupado"
    Y la reserva de "Marta" queda asignada a "Ana"

  @4.1.2
  Escenario: Rechazar la reasignación si el compañero ya terminó su jornada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "14:00"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la operación es rechazada por "Fuera del horario laboral"

  @4.1.2
  Escenario: Rechazar reasignar la cita al mismo especialista
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Ana"
    Entonces la operación es rechazada por "La cita ya está asignada a ese especialista"

  @4.1.2
  Escenario: Rechazar la reasignación a un especialista que no existe
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando se reasigna la última reserva de "Marta" a "Pedro"
    Entonces la operación es rechazada por "El especialista no existe"

  @4.1.2
  Escenario: Rechazar la reasignación de una cita cancelada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la operación es rechazada por "La cita ya está cancelada"

  @4.1.2
  Escenario: Reasignar una reserva inexistente
    Cuando se reasigna la reserva "R-9999" a "Luis"
    Entonces la operación es rechazada por "Código de reserva no encontrado"

  # 4.1.3. Agregar notas y comentarios a una cita
  @4.1.3
  Escenario: El especialista asignado agrega una nota
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Ana" agrega la nota "Prefiere agua fría" a la última reserva de "Marta"
    Entonces la operación es aceptada
    Y la última reserva de "Marta" tiene 1 nota(s)
    Y la última reserva de "Marta" tiene la nota "Prefiere agua fría" de "Ana"

  @4.1.3
  Escenario: Las notas se acumulan en el orden en que se agregan
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la última reserva de "Marta"
    Cuando "Ana" agrega la nota "Alérgica al amoníaco" a la última reserva de "Marta"
    Entonces la última reserva de "Marta" tiene 2 nota(s)

  @4.1.3
  Escenario: Rechazar una nota vacía
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Ana" agrega una nota vacía a la última reserva de "Marta"
    Entonces la operación es rechazada por "La nota no puede estar vacía"
    Y la última reserva de "Marta" tiene 0 nota(s)

  @4.1.3
  Escenario: Rechazar la nota de un especialista que no atiende la cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Luis" agrega la nota "Llegó tarde" a la última reserva de "Marta"
    Entonces la operación es rechazada por "Solo el especialista asignado puede agregar notas"
    Y la última reserva de "Marta" tiene 0 nota(s)

  @4.1.3
  Escenario: La agenda del especialista muestra las notas de cada cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la última reserva de "Marta"
    Cuando consulto la agenda de "Ana" del "2026-12-07"
    Entonces el sistema muestra la agenda en este orden:
      | hora  | cliente | notas              |
      | 10:00 | Marta   | Prefiere agua fría |

  @4.1.3
  Escenario: Las notas se conservan al reasignar la cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Ana" agregó la nota "Prefiere agua fría" a la última reserva de "Marta"
    Cuando se reasigna la última reserva de "Marta" a "Luis"
    Entonces la última reserva de "Marta" tiene la nota "Prefiere agua fría" de "Ana"
    Y la reserva de "Marta" queda asignada a "Luis"
