# language: es
@objetivo-4 @capacidad-4.4
Característica: Roles y permisos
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

  # 4.4.1. Asignar un rol al personal
  @4.4.1
  Escenario: Asignar un rol a una persona nueva
    Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
    Entonces la operación es aceptada
    Y "Eva" tiene el rol estilista en la sede "Centro"

  @4.4.1
  Escenario: Cambiar el rol de una persona
    Dado que "Luis" es administrador de la sede "Centro"
    Cuando "Rosa" asigna a "Luis" el rol estilista en la sede "Centro"
    Entonces la operación es aceptada
    Y "Luis" tiene el rol estilista en la sede "Centro"

  @4.4.1
  Escenario: Asignar el rol de administrador
    Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
    Entonces "Ana" tiene el rol administrador en la sede "Centro"
    Y el sistema permite administrar sedes a "Ana" en la sede "Centro"

  @4.4.1
  Escenario: Una persona sin rol asignado no tiene permisos
    Entonces "Eva" no tiene rol asignado
    Cuando "Eva" intenta consultar agenda en la sede "Centro"
    Entonces la operación es rechazada por "La persona no tiene rol asignado"

  @4.4.1
  Escenario: Asignar un rol no cambia el de las demás personas
    Cuando "Rosa" asigna a "Eva" el rol estilista en la sede "Centro"
    Entonces "Ana" tiene el rol estilista en la sede "Centro"
    Y "Pedro" tiene el rol administrador en la sede "Norte"

  @4.4.1
  Esquema del escenario: Rechazar un rol que no existe
    Cuando "Rosa" asigna a "Eva" el rol <rol> en la sede "Centro"
    Entonces la operación es rechazada por "Rol no válido"
    Y "Eva" no tiene rol asignado

    Ejemplos:
      | rol           |
      | gerente       |
      | recepcionista |

  @4.4.1
  Escenario: Rechazar asignar un rol a una persona sin nombre
    Cuando "Rosa" asigna a " " el rol estilista en la sede "Centro"
    Entonces la operación es rechazada por "El nombre de la persona es obligatorio"

  @4.4.1
  Escenario: Rechazar que una estilista asigne roles
    Cuando "Ana" asigna a "Eva" el rol estilista en la sede "Centro"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Eva" no tiene rol asignado

  @4.4.1
  Escenario: Rechazar que asigne roles quien no tiene rol
    Cuando "Eva" asigna a "Luis" el rol estilista en la sede "Centro"
    Entonces la operación es rechazada por "La persona no tiene rol asignado"

  @4.4.1
  Escenario: Rechazar quitar el rol al único administrador de la sede
    Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
    Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
    Y "Rosa" tiene el rol administrador en la sede "Centro"

  @4.4.1
  Escenario: Quitar el rol de administrador es válido si queda otro administrador
    Dado que "Marta" es administrador de la sede "Centro"
    Cuando "Rosa" asigna a "Rosa" el rol estilista en la sede "Centro"
    Entonces la operación es aceptada
    Y "Rosa" tiene el rol estilista en la sede "Centro"

  @4.4.1
  Escenario: Rechazar trasladar al único administrador a otra sede
    Cuando "Rosa" asigna a "Pedro" el rol administrador en la sede "Centro"
    Entonces la operación es rechazada por "La sede no puede quedarse sin administrador"
    Y "Pedro" tiene el rol administrador en la sede "Norte"

  # 4.4.2. Restringir operaciones según el rol
  @4.4.2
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

  @4.4.2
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

  @4.4.2
  Escenario: Rechazar una operación no permitida indicando el motivo
    Cuando "Ana" intenta ver reportes en la sede "Centro"
    Entonces la operación es rechazada por "Acceso denegado"

  @4.4.2
  Escenario: Rechazar una operación que no existe
    Cuando "Rosa" intenta abrir la caja en la sede "Centro"
    Entonces la operación es rechazada por "Operación desconocida"

  @4.4.2
  Escenario: Cada rol tiene su cantidad de operaciones permitidas
    Entonces el rol administrador tiene 10 operacion(es) permitida(s)
    Y el rol estilista tiene 5 operacion(es) permitida(s)

  @4.4.2
  Escenario: Un cambio de rol cambia los permisos
    Cuando "Rosa" asigna a "Ana" el rol administrador en la sede "Centro"
    Y "Ana" intenta ver reportes en la sede "Centro"
    Entonces la operación es aceptada

  # 4.4.3. Limitar el acceso del personal a su sede
  @4.4.3
  Esquema del escenario: Una persona solo opera en su sede
    Cuando "<persona>" intenta <operacion> en la sede "Norte"
    Entonces la operación es rechazada por "La persona no pertenece a esa sede"

    Ejemplos:
      | persona | operacion             |
      | Rosa    | administrar personal  |
      | Ana     | registrar cita        |
      | Ana     | consultar agenda      |

  @4.4.3
  Escenario: El administrador de otra sede no puede asignar roles en esta
    Cuando "Pedro" asigna a "Eva" el rol estilista en la sede "Centro"
    Entonces la operación es rechazada por "La persona no pertenece a esa sede"
    Y "Eva" no tiene rol asignado

  @4.4.3
  Escenario: Cada sede tiene su propio administrador
    Entonces el sistema permite administrar personal a "Pedro" en la sede "Norte"
    Y el sistema permite administrar personal a "Rosa" en la sede "Centro"

  @4.4.3
  Escenario: La restricción de sede se revisa antes que la del rol
    Cuando "Ana" intenta administrar sedes en la sede "Norte"
    Entonces la operación es rechazada por "La persona no pertenece a esa sede"

  @4.4.3
  Escenario: Rechazar operar en una sede que no existe
    Cuando "Rosa" intenta consultar agenda en la sede "Lago"
    Entonces la operación es rechazada por "La sede no existe"

  @4.4.3
  Escenario: Al trasladar a una persona deja de operar en su sede anterior
    Cuando "Pedro" asigna a "Ana" el rol estilista en la sede "Norte"
    Entonces la operación es aceptada
    Y "Ana" tiene el rol estilista en la sede "Norte"
    Cuando "Ana" intenta consultar agenda en la sede "Centro"
    Entonces la operación es rechazada por "La persona no pertenece a esa sede"
