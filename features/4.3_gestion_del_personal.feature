# language: es
@objetivo-4 @capacidad-4.3
Característica: Gestión del personal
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

  # 4.3.1. Dar de alta a un especialista
  @4.3.1
  Escenario: Dar de alta a un especialista
    Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es aceptada
    Y "Eva" ofrece "Corte" de "10:00" a "16:00"
    Y "Eva" está disponible para "Corte" el "2026-12-07" a las "10:00"

  @4.3.1
  Escenario: Un especialista nuevo solo atiende dentro de su jornada
    Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces "Eva" no está disponible para "Corte" el "2026-12-07" a las "09:30" por "Fuera del horario laboral"
    Y "Eva" no está disponible para "Corte" el "2026-12-07" a las "16:00" por "Fuera del horario laboral"

  @4.3.1
  Escenario: Un especialista nuevo aparece entre los que ofrecen el servicio
    Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces el sistema lista a los especialistas "Ana, Eva, Luis" para "Corte"

  @4.3.1
  Escenario: Se puede registrar una cita con un especialista nuevo
    Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Cuando registro una cita presencial para "Marta" de "Corte" con "Eva" el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"

  @4.3.1
  Escenario: Rechazar un especialista duplicado
    Cuando doy de alta a "Ana" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es rechazada por "El especialista ya existe"
    Y "Ana" ofrece "Corte, Tinte" de "09:00" a "18:00"

  @4.3.1
  Escenario: Rechazar un especialista sin nombre
    Cuando doy de alta a " " con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es rechazada por "El nombre del especialista es obligatorio"

  @4.3.1
  Escenario: Rechazar un especialista con un servicio que la sede no ofrece
    Cuando doy de alta a "Eva" con los servicios "Corte, Masaje" de "10:00" a "16:00"
    Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
    Y "Eva" no forma parte del personal

  @4.3.1
  Escenario: Rechazar un especialista sin servicios
    Cuando doy de alta a "Eva" sin servicios de "10:00" a "16:00"
    Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
    Y "Eva" no forma parte del personal

  @4.3.1
  Esquema del escenario: Validación de la jornada de un especialista nuevo
    Cuando doy de alta a "Eva" con los servicios "Corte" de "<entrada>" a "<salida>"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | entrada | salida | resultado |
      | 09:00   | 18:00  | aceptada  |
      | 09:00   | 09:30  | aceptada  |
      | 18:00   | 09:00  | rechazada |
      | 10:00   | 10:00  | rechazada |

  @4.3.1
  Escenario: Rechazar una jornada inválida indicando el motivo
    Cuando doy de alta a "Eva" con los servicios "Corte" de "18:00" a "09:00"
    Entonces la operación es rechazada por "Jornada inválida"
    Y "Eva" no forma parte del personal

  @4.3.1
  Escenario: Rechazar dar de alta sin ser administrador
    Dado que no soy un administrador
    Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Eva" no forma parte del personal

  # 4.3.2. Dar de baja a un especialista
  @4.3.2
  Escenario: Dar de baja a un especialista sin citas
    Cuando doy de baja a "Luis"
    Entonces la operación es aceptada
    Y "Luis" no forma parte del personal
    Y el sistema lista a los especialistas "Ana" para "Corte"

  @4.3.2
  Escenario: Un especialista dado de baja ya no admite citas
    Dado que se dio de baja a "Luis"
    Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces el registro es rechazado por "El especialista no existe"

  @4.3.2
  Escenario: Rechazar la baja de un especialista con citas futuras
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Cuando doy de baja a "Luis"
    Entonces la operación es rechazada por "El especialista tiene citas futuras; reasígnelas antes"
    Y "Luis" forma parte del personal

  @4.3.2
  Escenario: Dar de baja a un especialista después de reasignar sus citas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que se reasignó la cita de "Marta" a "Ana"
    Cuando doy de baja a "Luis"
    Entonces la operación es aceptada
    Y la cita de "Marta" queda asignada a "Ana"

  @4.3.2
  Escenario: Dar de baja a un especialista cuyas citas fueron canceladas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando doy de baja a "Luis"
    Entonces la operación es aceptada
    Y "Luis" no forma parte del personal

  @4.3.2
  Escenario: Dar de baja a un especialista cuyas citas ya pasaron
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
    Y que la fecha y hora actual es "2026-12-08" a las "09:00"
    Cuando doy de baja a "Luis"
    Entonces la operación es aceptada
    Y "Luis" no forma parte del personal

  @4.3.2
  Escenario: Las citas de otro especialista no impiden la baja
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando doy de baja a "Luis"
    Entonces la operación es aceptada
    Y "Luis" no forma parte del personal
    Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

  @4.3.2
  Escenario: Rechazar la baja de un especialista que no existe
    Cuando doy de baja a "Eva"
    Entonces la operación es rechazada por "El especialista no existe"

  @4.3.2
  Escenario: Rechazar dar de baja sin ser administrador
    Dado que no soy un administrador
    Cuando doy de baja a "Luis"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Luis" forma parte del personal

  # 4.3.3. Asignar los servicios que ofrece un especialista
  @4.3.3
  Escenario: Asignar servicios a un especialista
    Cuando asigno a "Luis" los servicios "Corte, Tinte"
    Entonces la operación es aceptada
    Y "Luis" ofrece los servicios "Corte, Tinte"
    Y el sistema lista a los especialistas "Ana, Luis" para "Tinte"

  @4.3.3
  Escenario: Con el nuevo servicio se pueden registrar citas
    Dado que se asignó a "Luis" los servicios "Corte, Tinte"
    Cuando registro una cita presencial para "Marta" de "Tinte" con "Luis" el "2026-12-07" a las "10:00"
    Entonces el registro es "aceptado"

  @4.3.3
  Escenario: Quitar un servicio que ya no ofrece
    Cuando asigno a "Ana" los servicios "Corte"
    Entonces la operación es aceptada
    Y "Ana" ofrece los servicios "Corte"
    Y "Ana" no está disponible para "Tinte" el "2026-12-07" a las "10:00" por "El especialista no ofrece el servicio"

  @4.3.3
  Escenario: Los servicios de un especialista no afectan a los demás
    Cuando asigno a "Luis" los servicios "Corte, Tinte"
    Entonces "Ana" ofrece los servicios "Corte, Tinte"

  @4.3.3
  Escenario: Rechazar quitar un servicio con citas futuras de ese servicio
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando asigno a "Ana" los servicios "Corte"
    Entonces la operación es rechazada por "El especialista tiene citas futuras de ese servicio"
    Y "Ana" ofrece los servicios "Corte, Tinte"

  @4.3.3
  Escenario: Quitar un servicio es válido si las citas futuras son de otro servicio
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
    Cuando asigno a "Ana" los servicios "Corte"
    Entonces la operación es aceptada
    Y "Ana" ofrece los servicios "Corte"

  @4.3.3
  Escenario: Quitar un servicio cuyas citas fueron canceladas
    Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando asigno a "Ana" los servicios "Corte"
    Entonces la operación es aceptada
    Y "Ana" ofrece los servicios "Corte"

  @4.3.3
  Escenario: Rechazar asignar un servicio que la sede no ofrece
    Cuando asigno a "Luis" los servicios "Corte, Masaje"
    Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
    Y "Luis" ofrece los servicios "Corte"

  @4.3.3
  Escenario: Rechazar dejar a un especialista sin servicios
    Cuando dejo a "Luis" sin servicios
    Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
    Y "Luis" ofrece los servicios "Corte"

  @4.3.3
  Escenario: Rechazar asignar servicios a un especialista que no existe
    Cuando asigno a "Eva" los servicios "Corte"
    Entonces la operación es rechazada por "El especialista no existe"

  @4.3.3
  Escenario: Rechazar asignar servicios sin ser administrador
    Dado que no soy un administrador
    Cuando asigno a "Luis" los servicios "Corte, Tinte"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Luis" ofrece los servicios "Corte"
