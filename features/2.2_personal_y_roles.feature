# language: es
@objetivo-2 @capacidad-2.2
Característica: Personal y roles
  Como administrador de la cadena
  Quiero dar de alta al personal, asignarle sus servicios y su rol
  Para que cada quien atienda sus servicios y opere solo lo que le corresponde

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

    # 2.2.1. Dar de alta a un especialista
    @2.2.1
    Escenario: Dar de alta a un especialista
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es aceptada
      Y "Eva" ofrece "Corte" de "10:00" a "16:00"
      Y "Eva" está disponible para "Corte" el "2026-12-07" a las "10:00"

    @2.2.1
    Escenario: Un especialista nuevo solo atiende dentro de su jornada
      Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces "Eva" no está disponible para "Corte" el "2026-12-07" a las "09:30" por "Fuera del horario laboral"
      Y "Eva" no está disponible para "Corte" el "2026-12-07" a las "16:00" por "Fuera del horario laboral"

    @2.2.1
    Escenario: Un especialista nuevo aparece entre los que ofrecen el servicio
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces el sistema lista a los especialistas "Ana, Eva, Luis" para "Corte"

    @2.2.1
    Escenario: Se puede registrar una cita con un especialista nuevo
      Dado que se dio de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Eva" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @2.2.1
    Escenario: Rechazar un especialista duplicado
      Cuando doy de alta a "Ana" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El especialista ya existe"
      Y "Ana" ofrece "Corte, Tinte" de "09:00" a "18:00"

    @2.2.1
    Escenario: Rechazar un especialista sin nombre
      Cuando doy de alta a " " con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "El nombre del especialista es obligatorio"

    @2.2.1
    Escenario: Rechazar un especialista con un servicio que la sede no ofrece
      Cuando doy de alta a "Eva" con los servicios "Corte, Masaje" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
      Y "Eva" no forma parte del personal

    @2.2.1
    Escenario: Rechazar un especialista sin servicios
      Cuando doy de alta a "Eva" sin servicios de "10:00" a "16:00"
      Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
      Y "Eva" no forma parte del personal

    @2.2.1
    Esquema del escenario: Validación de la jornada de un especialista nuevo
      Cuando doy de alta a "Eva" con los servicios "Corte" de "<entrada>" a "<salida>"
      Entonces la operación es "<resultado>"

      Ejemplos:
        | entrada | salida | resultado |
        | 09:00   | 18:00  | aceptada  |
        | 09:00   | 09:30  | aceptada  |
        | 18:00   | 09:00  | rechazada |
        | 10:00   | 10:00  | rechazada |

    @2.2.1
    Escenario: Rechazar una jornada inválida indicando el motivo
      Cuando doy de alta a "Eva" con los servicios "Corte" de "18:00" a "09:00"
      Entonces la operación es rechazada por "Jornada inválida"
      Y "Eva" no forma parte del personal

    @2.2.1
    Escenario: Rechazar dar de alta sin ser administrador
      Dado que no soy un administrador
      Cuando doy de alta a "Eva" con los servicios "Corte" de "10:00" a "16:00"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Eva" no forma parte del personal

    # 2.2.2. Dar de baja a un especialista
    @2.2.2
    Escenario: Dar de baja a un especialista sin citas
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal
      Y el sistema lista a los especialistas "Ana" para "Corte"

    @2.2.2
    Escenario: Un especialista dado de baja ya no admite citas
      Dado que se dio de baja a "Luis"
      Cuando registro una cita presencial para "Marta" de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es rechazado por "El especialista no existe"

    @2.2.2
    Escenario: Rechazar la baja de un especialista con citas futuras
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es rechazada por "El especialista tiene citas futuras; reasígnelas antes"
      Y "Luis" forma parte del personal

    @2.2.2
    Escenario: Dar de baja a un especialista después de reasignar sus citas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que se reasignó la cita de "Marta" a "Ana"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y la cita de "Marta" queda asignada a "Ana"

    @2.2.2
    Escenario: Dar de baja a un especialista cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal

    @2.2.2
    Escenario: Dar de baja a un especialista cuyas citas ya pasaron
      Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-07" a las "10:00"
      Y que la fecha y hora actual es "2026-12-08" a las "09:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal

    @2.2.2
    Escenario: Las citas de otro especialista no impiden la baja
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando doy de baja a "Luis"
      Entonces la operación es aceptada
      Y "Luis" no forma parte del personal
      Y la agenda de "Ana" el "2026-12-07" tiene 1 cita(s)

    @2.2.2
    Escenario: Rechazar la baja de un especialista que no existe
      Cuando doy de baja a "Eva"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.2.2
    Escenario: Rechazar dar de baja sin ser administrador
      Dado que no soy un administrador
      Cuando doy de baja a "Luis"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Luis" forma parte del personal

    # 2.2.3. Asignar los servicios que ofrece un especialista
    @2.2.3
    Escenario: Asignar servicios a un especialista
      Cuando asigno a "Luis" los servicios "Corte, Tinte"
      Entonces la operación es aceptada
      Y "Luis" ofrece los servicios "Corte, Tinte"
      Y el sistema lista a los especialistas "Ana, Luis" para "Tinte"

    @2.2.3
    Escenario: Con el nuevo servicio se pueden registrar citas
      Dado que se asignó a "Luis" los servicios "Corte, Tinte"
      Cuando registro una cita presencial para "Marta" de "Tinte" con "Luis" el "2026-12-07" a las "10:00"
      Entonces el registro es "aceptado"

    @2.2.3
    Escenario: Quitar un servicio que ya no ofrece
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"
      Y "Ana" no está disponible para "Tinte" el "2026-12-07" a las "10:00" por "El especialista no ofrece el servicio"

    @2.2.3
    Escenario: Los servicios de un especialista no afectan a los demás
      Cuando asigno a "Luis" los servicios "Corte, Tinte"
      Entonces "Ana" ofrece los servicios "Corte, Tinte"

    @2.2.3
    Escenario: Rechazar quitar un servicio con citas futuras de ese servicio
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es rechazada por "El especialista tiene citas futuras de ese servicio"
      Y "Ana" ofrece los servicios "Corte, Tinte"

    @2.2.3
    Escenario: Quitar un servicio es válido si las citas futuras son de otro servicio
      Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-07" a las "10:00"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"

    @2.2.3
    Escenario: Quitar un servicio cuyas citas fueron canceladas
      Dado que "Marta" tiene registrada una cita de "Tinte" con "Ana" el "2026-12-07" a las "10:00"
      Y que se canceló la cita de "Marta"
      Cuando asigno a "Ana" los servicios "Corte"
      Entonces la operación es aceptada
      Y "Ana" ofrece los servicios "Corte"

    @2.2.3
    Escenario: Rechazar asignar un servicio que la sede no ofrece
      Cuando asigno a "Luis" los servicios "Corte, Masaje"
      Entonces la operación es rechazada por "Servicio no definido en la sede: Masaje"
      Y "Luis" ofrece los servicios "Corte"

    @2.2.3
    Escenario: Rechazar dejar a un especialista sin servicios
      Cuando dejo a "Luis" sin servicios
      Entonces la operación es rechazada por "Debe ofrecer al menos un servicio"
      Y "Luis" ofrece los servicios "Corte"

    @2.2.3
    Escenario: Rechazar asignar servicios a un especialista que no existe
      Cuando asigno a "Eva" los servicios "Corte"
      Entonces la operación es rechazada por "El especialista no existe"

    @2.2.3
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

    # 2.2.4. Asignar un rol al personal
    @2.2.4
    Escenario: Asignar un rol a una persona nueva
      Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Eva" tiene el rol estilista en la sede "Centro"

    @2.2.4
    Escenario: Cambiar el rol de una persona
      Dado que "Luis" es administrador de la sede "Centro"
      Cuando "Rosa" asigna a "Luis" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Luis" tiene el rol estilista en la sede "Centro"

    @2.2.4
    Escenario: Asignar el rol de administrador
      Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
      Entonces "Ana" tiene el rol administrador en la sede "Centro"
      Y el sistema permite administrar sedes a "Ana" en la sede "Centro"

    @2.2.4
    Escenario: Una persona sin rol asignado no tiene permisos
      Entonces "Eva" no tiene rol asignado
      Cuando "Eva" intenta consultar agenda en la sede "Centro"
      Entonces la operación es rechazada por "La persona no tiene rol asignado"

    @2.2.4
    Escenario: Asignar un rol no cambia el de las demás personas
      Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces "Ana" tiene el rol estilista en la sede "Centro"
      Y "Pedro" tiene el rol administrador en la sede "Norte"

    @2.2.4
    Esquema del escenario: Rechazar un rol que no existe
      Cuando "Rosa" asigna a "Eva" el rol <rol> en la sede "Centro"
      Entonces la operación es rechazada por "Rol no válido"
      Y "Eva" no tiene rol asignado

      Ejemplos:
        | rol           |
        | gerente       |
        | recepcionista |

    @2.2.4
    Escenario: Rechazar asignar un rol a una persona sin nombre
      Cuando "Rosa" asigna a " " el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "El nombre de la persona es obligatorio"

    @2.2.4
    Escenario: Rechazar que una estilista asigne roles
      Cuando "Ana" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "Acceso denegado"
      Y "Eva" no tiene rol asignado

    @2.2.4
    Escenario: Rechazar que asigne roles quien no tiene rol
      Cuando "Eva" asigna a "Luis" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La persona no tiene rol asignado"

    @2.2.4
    Escenario: Rechazar quitar el rol al único administrador de la sede
      Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
      Y "Rosa" tiene el rol administrador en la sede "Centro"

    @2.2.4
    Escenario: Quitar el rol de administrador es válido si queda otro administrador
      Dado que "Marta" es administrador de la sede "Centro"
      Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
      Entonces la operación es aceptada
      Y "Rosa" tiene el rol estilista en la sede "Centro"

    @2.2.4
    Escenario: Rechazar trasladar al único administrador a otra sede
      Cuando "Rosa" asigna a "Pedro" el rol administrador en la sede "Centro"
      Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
      Y "Pedro" tiene el rol administrador en la sede "Norte"

    # 2.2.5. Restringir operaciones según el rol
    @2.2.5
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

    @2.2.5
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

    @2.2.5
    Escenario: Rechazar una operación no permitida indicando el motivo
      Cuando "Ana" intenta ver reportes en la sede "Centro"
      Entonces la operación es rechazada por "Acceso denegado"

    @2.2.5
    Escenario: Rechazar una operación que no existe
      Cuando "Rosa" intenta abrir la caja en la sede "Centro"
      Entonces la operación es rechazada por "Operación desconocida"

    @2.2.5
    Escenario: Cada rol tiene su cantidad de operaciones permitidas
      Entonces el rol administrador tiene 10 operacion(es) permitida(s)
      Y el rol estilista tiene 5 operacion(es) permitida(s)

    @2.2.5
    Escenario: Un cambio de rol cambia los permisos
      Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
      Y "Ana" intenta ver reportes en la sede "Centro"
      Entonces la operación es aceptada

    # 2.2.6. Limitar el acceso del personal a su sede
    @2.2.6
    Esquema del escenario: Una persona solo opera en su sede
      Cuando "<persona>" intenta <operacion> en la sede "Norte"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"

      Ejemplos:
        | persona | operacion             |
        | Rosa    | administrar personal  |
        | Ana     | registrar cita        |
        | Ana     | consultar agenda      |

    @2.2.6
    Escenario: El administrador de otra sede no puede asignar roles en esta
      Cuando "Pedro" asigna a "Eva" el rol estilista en la sede "Centro"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"
      Y "Eva" no tiene rol asignado

    @2.2.6
    Escenario: Cada sede tiene su propio administrador
      Entonces el sistema permite administrar personal a "Pedro" en la sede "Norte"
      Y el sistema permite administrar personal a "Rosa" en la sede "Centro"

    @2.2.6
    Escenario: La restricción de sede se revisa antes que la del rol
      Cuando "Ana" intenta administrar sedes en la sede "Norte"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"

    @2.2.6
    Escenario: Rechazar operar en una sede que no existe
      Cuando "Rosa" intenta consultar agenda en la sede "Lago"
      Entonces la operación es rechazada por "La sede no existe"

    @2.2.6
    Escenario: Al trasladar a una persona deja de operar en su sede anterior
      Cuando "Pedro" asigna a "Ana" el rol estilista en la sede "Norte"
      Entonces la operación es aceptada
      Y "Ana" tiene el rol estilista en la sede "Norte"
      Cuando "Ana" intenta consultar agenda en la sede "Centro"
      Entonces la operación es rechazada por "La persona no pertenece a esa sede"
