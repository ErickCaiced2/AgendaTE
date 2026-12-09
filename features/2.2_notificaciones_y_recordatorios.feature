# language: es
@objetivo-2 @capacidad-2.2
Característica: Notificaciones y recordatorios
  Como personal del salón
  Quiero que el sistema avise al cliente y al especialista de cada registro, cambio o cancelación y recuerde las citas
  Para que nadie se entere tarde de un cambio y se reduzcan las inasistencias

  # Reglas: R16 se notifica al cliente y al especialista por correo; un rechazo no notifica
  #         R17 recordatorio 24 h antes, solo al cliente, una sola vez por cita
  #         R29 si el salón cancela, el aviso al cliente lo dice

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

  # 2.2.1. Notificar registros, cambios y cancelaciones
  @2.2.1
  Escenario: Notificar al cliente y al especialista al registrar una cita
    Cuando registro una cita telefónica para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el sistema envía a "Marta" una notificación de "confirmación" con el mensaje:
      """
      Su cita de Corte con Ana el 2026-12-07 a las 10:00 fue confirmada (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "confirmación" con el mensaje:
      """
      Nueva cita de Corte con Marta el 2026-12-07 a las 10:00 (R-0001)
      """

  @2.2.1
  Escenario: Los avisos se envían por correo
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces la notificación de "confirmación" a "Marta" se envía por "correo"
    Y la notificación de "confirmación" a "Ana" se envía por "correo"

  @2.2.1
  Escenario: Notificar la reprogramación a ambos
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces el sistema envía a "Marta" una notificación de "reprogramación" con el mensaje:
      """
      Su cita de Corte con Ana fue reprogramada para el 2026-12-08 a las 11:00 (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "reprogramación" con el mensaje:
      """
      La cita de Marta (Corte) fue reprogramada para el 2026-12-08 a las 11:00 (R-0001)
      """

  @2.2.1
  Escenario: Notificar la cancelación pedida por el cliente
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces el sistema envía a "Marta" una notificación de "cancelación" con el mensaje:
      """
      Su cita de Corte con Ana del 2026-12-07 a las 10:00 fue cancelada (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "cancelación" con el mensaje:
      """
      La cita de Marta (Corte) del 2026-12-07 a las 10:00 fue cancelada (R-0001)
      """

  @2.2.1
  Escenario: Notificar la cancelación hecha por el salón
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cancelo la cita de "Marta" a pedido del salón
    Entonces el sistema envía a "Marta" una notificación de "cancelación" con el mensaje:
      """
      El salón canceló su cita de Corte con Ana del 2026-12-07 a las 10:00 (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "cancelación" con el mensaje:
      """
      La cita de Marta (Corte) del 2026-12-07 a las 10:00 fue cancelada (R-0001)
      """

  @2.2.1
  Escenario: Notificar el cambio de duración
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando cambio la duración de la cita de "Marta" a 60 minutos
    Entonces el sistema envía a "Marta" una notificación de "modificación" con el mensaje:
      """
      La duración de su cita de Corte del 2026-12-07 fue cambiada a 60 minutos (R-0001)
      """
    Y el sistema envía a "Ana" una notificación de "modificación" con el mensaje:
      """
      La duración de la cita de Marta (Corte) del 2026-12-07 fue cambiada a 60 minutos (R-0001)
      """
    Y el sistema ha enviado 2 notificación(es) de "modificación"

  @2.2.1
  Escenario: Notificar la reasignación al cliente y a ambos especialistas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Luis"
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
    Y el sistema ha enviado 3 notificación(es) de "reasignación"

  @2.2.1
  Escenario: Un registro rechazado no genera notificaciones
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando registro una cita presencial para "Pedro" de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Entonces el registro es rechazado por "Horario ocupado"
    Y el sistema no ha enviado notificaciones a "Pedro"
    Y el sistema ha enviado 2 notificación(es) de "confirmación"

  @2.2.1
  Escenario: Una cancelación rechazada no genera notificaciones
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-07" a las "08:00"
    Cuando cancelo la cita de "Marta" a pedido del cliente
    Entonces la operación es rechazada por "Fuera del plazo permitido (mínimo 24 horas de anticipación)"
    Y el sistema ha enviado 0 notificación(es) de "cancelación"

  @2.2.1
  Escenario: Una reprogramación rechazada no genera notificaciones
    Dado que "Pedro" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "11:00"
    Y que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reprogramo la cita de "Marta" para el "2026-12-08" a las "11:00"
    Entonces la operación es rechazada por "Horario ocupado"
    Y el sistema ha enviado 0 notificación(es) de "reprogramación"

  @2.2.1
  Escenario: Una reasignación rechazada no genera notificaciones
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando reasigno la cita de "Marta" a "Luis"
    Entonces la operación es rechazada por "El especialista no ofrece el servicio"
    Y el sistema ha enviado 0 notificación(es) de "reasignación"

  # 2.2.2. Enviar recordatorio de cita
  @2.2.2
  Escenario: Enviar el recordatorio 24 horas antes solo al cliente
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envía a "Marta" una notificación de "recordatorio" con el mensaje:
      """
      Recordatorio: tiene una cita de Corte con Ana el 2026-12-07 a las 10:00 (R-0001)
      """
    Y el sistema no ha enviado notificaciones de "recordatorio" a "Ana"

  @2.2.2
  Esquema del escenario: Momento del recordatorio para una cita del 2026-12-07 a las 10:00
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "<fecha>" a las "<hora>"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió <enviados> recordatorio(s)

    Ejemplos:
      | fecha      | hora  | enviados |
      | 2026-12-06 | 09:30 | 0        |
      | 2026-12-06 | 10:00 | 1        |
      | 2026-12-06 | 18:00 | 1        |
      | 2026-12-07 | 09:59 | 1        |
      | 2026-12-07 | 10:00 | 0        |
      | 2026-12-07 | 11:00 | 0        |

  @2.2.2
  Escenario: No repetir el recordatorio de una cita
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Y se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)
    Y el sistema ha enviado 1 notificación(es) de "recordatorio"

  @2.2.2
  Escenario: No recordar una cita cancelada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)

  @2.2.2
  Escenario: El recordatorio sigue la nueva fecha de una cita reprogramada
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reprogramó la cita de "Marta" para el "2026-12-09" a las "10:00"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 0 recordatorio(s)

  @2.2.2
  Escenario: El recordatorio nombra al especialista que quedó asignado
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se reasignó la cita de "Marta" a "Luis"
    Y que la fecha y hora actual es "2026-12-06" a las "10:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envía a "Marta" una notificación de "recordatorio" con el mensaje:
      """
      Recordatorio: tiene una cita de Corte con Luis el 2026-12-07 a las 10:00 (R-0001)
      """

  @2.2.2
  Escenario: Solo se recuerdan las citas dentro de las próximas 24 horas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-08" a las "10:00"
    Y que "Pedro" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "11:00"
    Y que la fecha y hora actual es "2026-12-06" a las "12:00"
    Cuando se envían los recordatorios pendientes
    Entonces el sistema envió 1 recordatorio(s)
    Y el sistema envía a "Pedro" una notificación de "recordatorio" con el mensaje:
      """
      Recordatorio: tiene una cita de Corte con Luis el 2026-12-07 a las 11:00 (R-0002)
      """
    Y el sistema no ha enviado notificaciones de "recordatorio" a "Marta"
