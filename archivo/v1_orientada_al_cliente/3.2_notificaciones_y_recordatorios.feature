# language: es
@objetivo-3 @capacidad-3.2
Característica: Notificaciones y recordatorios
  Como cliente o especialista del salón
  Quiero recibir avisos de reservas, cambios, cancelaciones y recordatorios
  Para estar al tanto de mis citas y no faltar a ellas

  # Reglas: R16 se notifica al cliente y al especialista por correo; un rechazo no notifica
  #         R17 recordatorio 24 h antes, solo al cliente, una sola vez por cita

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

  # 3.2.1. Notificar reservas, cambios y cancelaciones
  @3.2.1
  Escenario: Notificar al cliente y al especialista al reservar
    Cuando "Marta" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el sistema envía a "Marta" una notificación de "confirmación" con el mensaje:
      """
      Su cita de Corte con Ana el 2026-12-07 a las 10:00 fue confirmada (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "confirmación" con el mensaje:
      """
      Nueva cita de Corte con Marta el 2026-12-07 a las 10:00 (R-0001)
      """

  @3.2.1
  Escenario: Notificar la reprogramación a ambos
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" reprograma su última reserva para el "2026-12-08" a las "11:00"
    Entonces el sistema envía a "Marta" una notificación de "reprogramación" con el mensaje:
      """
      Su cita de Corte con Ana fue reprogramada para el 2026-12-08 a las 11:00 (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "reprogramación" con el mensaje:
      """
      La cita de Marta (Corte) fue reprogramada para el 2026-12-08 a las 11:00 (R-0001)
      """

  @3.2.1
  Escenario: Notificar la cancelación a ambos
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cancela su última reserva
    Entonces el sistema envía a "Marta" una notificación de "cancelación" con el mensaje:
      """
      Su cita de Corte con Ana del 2026-12-07 a las 10:00 fue cancelada (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "cancelación" con el mensaje:
      """
      La cita de Marta (Corte) del 2026-12-07 a las 10:00 fue cancelada (R-0001)
      """

  @3.2.1
  Escenario: Notificar el cambio de duración
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Marta" cambia la duración de su última reserva a 60 minutos
    Entonces el sistema envía a "Marta" una notificación de "modificación" con el mensaje:
      """
      La duración de su cita de Corte del 2026-12-07 fue cambiada a 60 minutos (R-0001)
      """
    Y el sistema ha enviado 2 notificación(es) de "modificación"

  @3.2.1
  Escenario: Una reserva rechazada no genera notificaciones
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando "Pedro" intenta reservar "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la reserva es rechazada por "Horario ocupado"
    Y el sistema no ha enviado notificaciones a "Pedro"
    Y el sistema ha enviado 2 notificación(es) de "confirmación"

  @3.2.1
  Escenario: Una cancelación rechazada no genera notificaciones
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando "Marta" cancela su última reserva
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"
    Y el sistema ha enviado 0 notificación(es) de "cancelación"

  # 3.2.2. Enviar recordatorio de cita
  @3.2.2
  Escenario: Enviar el recordatorio 24 horas antes solo al cliente
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envía a "Marta" una notificación de "recordatorio" con el mensaje:
      """
      Recordatorio: tiene una cita de Corte con Ana el 2026-12-07 a las 10:00 (R-0001)
      """
    Y el sistema no ha enviado notificaciones de "recordatorio" a "Ana"

  @3.2.2
  Esquema del escenario: Momento del recordatorio para una cita del 2026-12-07 a las 10:00
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "<fecha>" a las "<hora>"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió <enviados> recordatorio(s)

    Ejemplos:
      | fecha      | hora  | enviados |
      | 2026-12-06 | 09:30 | 0        |
      | 2026-12-06 | 10:00 | 1        |
      | 2026-12-06 | 18:00 | 1        |
      | 2026-12-07 | 10:00 | 0        |
      | 2026-12-07 | 11:00 | 0        |

  @3.2.2
  Escenario: No repetir el recordatorio de una cita
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Y se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)
    Y el sistema ha enviado 1 notificación(es) de "recordatorio"

  @3.2.2
  Escenario: No recordar una cita cancelada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" canceló su última reserva
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)

  @3.2.2
  Escenario: El recordatorio sigue la nueva fecha de una cita reprogramada
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que "Marta" reprogramó su última reserva para el "2026-12-09" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)

  @3.2.2
  Escenario: Solo se recuerdan las citas dentro de las próximas 24 horas
    Dado que "Marta" reservó "Corte" con "Ana" el "2026-12-08" a las "10:00"
    Y que "Pedro" reservó "Corte" con "Luis" el "2026-12-07" a las "11:00"
    Y que la fecha y hora actual es "2026-12-06" a las "12:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 1 recordatorio(s)
    Y el sistema envía a "Pedro" una notificación de "recordatorio" con el mensaje:
      """
      Recordatorio: tiene una cita de Corte con Luis el 2026-12-07 a las 11:00 (R-0002)
      """
