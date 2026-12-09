# language: es
@objetivo-3 @capacidad-3.2
Característica: Festivos y ausencias
  Como administrador del salón
  Quiero declarar los días festivos de la sede y registrar las ausencias del personal
  Para que no se registren citas cuando el salón o el especialista no atienden

  # Reglas: R2 no se atiende en días festivos de la sede
  #         R20 una ausencia no se registra si el especialista tiene citas confirmadas en esas fechas
  #         R21 un festivo no se declara si hay citas confirmadas ese día
  #         R23 solo el administrador modifica el calendario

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

  # 3.2.1. Declarar y quitar festivos
  @3.2.1
  Escenario: Declarar un día festivo
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es aceptada
    Y el "2026-12-25" figura como festivo
    Y "Ana" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

  @3.2.1
  Escenario: Un festivo cierra la sede para todos los especialistas
    Cuando declaro festivo el "2026-12-25"
    Entonces "Luis" no está disponible para "Corte" el "2026-12-25" a las "10:00" por "Día festivo"

  @3.2.1
  Escenario: Un festivo no afecta a los días vecinos
    Cuando declaro festivo el "2026-12-25"
    Entonces "Ana" está disponible para "Corte" el "2026-12-24" a las "10:00"
    Y "Ana" está disponible para "Corte" el "2026-12-26" a las "10:00"

  @3.2.1
  Escenario: No se puede registrar una cita en un día festivo
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando registro una cita presencial para "Marta" de "Corte" con "Ana" el "2026-12-25" a las "10:00"
    Entonces el registro es rechazado por "Día festivo"

  @3.2.1
  Escenario: Las alternativas saltan el día festivo
    Dado que el "2026-12-24" es día festivo en la sede "Centro"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-24" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Ana          | 2026-12-25 | 09:00 |

  @3.2.1
  Escenario: Rechazar declarar festivo un día con citas confirmadas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es rechazada por "Hay citas confirmadas ese día"
    Y el "2026-12-25" no figura como festivo

  @3.2.1
  Escenario: Declarar festivo un día cuyas citas fueron canceladas
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-25" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es aceptada
    Y el "2026-12-25" figura como festivo

  @3.2.1
  Escenario: Las citas de otros días no impiden declarar un festivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-24" a las "10:00"
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es aceptada
    Y el "2026-12-25" figura como festivo

  @3.2.1
  Escenario: Rechazar declarar festivo un día que ya lo es
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es rechazada por "El día ya es festivo"

  @3.2.1
  Escenario: Quitar un festivo vuelve a abrir el día
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Cuando quito el festivo del "2026-12-25"
    Entonces la operación es aceptada
    Y el "2026-12-25" no figura como festivo
    Y "Ana" está disponible para "Corte" el "2026-12-25" a las "10:00"

  @3.2.1
  Escenario: Rechazar quitar un festivo que no existe
    Cuando quito el festivo del "2026-12-25"
    Entonces la operación es rechazada por "El día no es festivo"

  @3.2.1
  Escenario: Rechazar declarar un festivo sin ser administrador
    Dado que no soy un administrador
    Cuando declaro festivo el "2026-12-25"
    Entonces la operación es rechazada por "Acceso denegado"
    Y el "2026-12-25" no figura como festivo

  @3.2.1
  Escenario: Rechazar quitar un festivo sin ser administrador
    Dado que el "2026-12-25" es día festivo en la sede "Centro"
    Y que no soy un administrador
    Cuando quito el festivo del "2026-12-25"
    Entonces la operación es rechazada por "Acceso denegado"
    Y el "2026-12-25" figura como festivo

  # 3.2.2. Registrar ausencias de un especialista
  @3.2.2
  Esquema del escenario: Ausencia de Ana del 2026-12-14 al 2026-12-18
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "<fecha>" a las "10:00"
    Entonces la disponibilidad es "<resultado>" con motivo "<motivo>"

    Ejemplos:
      | fecha      | resultado     | motivo                       |
      | 2026-12-13 | disponible    | ninguno                      |
      | 2026-12-14 | no disponible | El especialista está ausente |
      | 2026-12-16 | no disponible | El especialista está ausente |
      | 2026-12-18 | no disponible | El especialista está ausente |
      | 2026-12-19 | disponible    | ninguno                      |

  @3.2.2
  Escenario: Registrar la ausencia de un especialista
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es aceptada
    Y "Ana" tiene 1 ausencia(s) registrada(s)
    Y "Ana" no está disponible para "Corte" el "2026-12-16" a las "10:00" por "El especialista está ausente"

  @3.2.2
  Escenario: Registrar la ausencia de un solo día
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-14"
    Entonces la operación es aceptada
    Y "Ana" no está disponible para "Corte" el "2026-12-14" a las "10:00" por "El especialista está ausente"
    Y "Ana" está disponible para "Corte" el "2026-12-15" a las "10:00"

  @3.2.2
  Escenario: La ausencia de un especialista no afecta a los demás
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
    Entonces "Luis" está disponible para "Corte" el "2026-12-16" a las "10:00"

  @3.2.2
  Escenario: Durante la ausencia las alternativas ofrecen a otro especialista
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-18"
    Cuando intento consultar la disponibilidad de "Ana" para "Corte" el "2026-12-16" a las "10:00"
    Entonces el sistema propone en este orden:
      | especialista | fecha      | hora  |
      | Luis         | 2026-12-16 | 10:00 |

  @3.2.2
  Escenario: Se pueden registrar varias ausencias
    Dado que "Ana" tiene una ausencia del "2026-12-14" al "2026-12-15"
    Cuando registro la ausencia de "Ana" del "2026-12-21" al "2026-12-22"
    Entonces "Ana" tiene 2 ausencia(s) registrada(s)

  @3.2.2
  Escenario: Rechazar una ausencia con rango de fechas invertido
    Cuando registro la ausencia de "Ana" del "2026-12-18" al "2026-12-14"
    Entonces la operación es rechazada por "Rango de fechas inválido"
    Y "Ana" tiene 0 ausencia(s) registrada(s)

  @3.2.2
  Esquema del escenario: Ausencia del 2026-12-14 al 2026-12-18 con una cita confirmada de Ana
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "<cita>" a las "10:00"
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es "<resultado>"

    Ejemplos:
      | cita       | resultado |
      | 2026-12-13 | aceptada  |
      | 2026-12-14 | rechazada |
      | 2026-12-18 | rechazada |
      | 2026-12-19 | aceptada  |

  @3.2.2
  Escenario: Rechazar una ausencia que cubre citas confirmadas indicando el motivo
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es rechazada por "El especialista tiene citas en esas fechas"
    Y "Ana" tiene 0 ausencia(s) registrada(s)

  @3.2.2
  Escenario: Una cita cancelada no impide registrar la ausencia
    Dado que "Marta" tiene registrada una cita de "Corte" con "Ana" el "2026-12-16" a las "10:00"
    Y que se canceló la cita de "Marta"
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es aceptada
    Y "Ana" tiene 1 ausencia(s) registrada(s)

  @3.2.2
  Escenario: Las citas de otro especialista no impiden registrar la ausencia
    Dado que "Marta" tiene registrada una cita de "Corte" con "Luis" el "2026-12-16" a las "10:00"
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es aceptada
    Y "Ana" tiene 1 ausencia(s) registrada(s)

  @3.2.2
  Escenario: Rechazar la ausencia de un especialista que no existe
    Cuando registro la ausencia de "Pedro" del "2026-12-14" al "2026-12-18"
    Entonces la operación es rechazada por "El especialista no existe"

  @3.2.2
  Escenario: Rechazar registrar una ausencia sin ser administrador
    Dado que no soy un administrador
    Cuando registro la ausencia de "Ana" del "2026-12-14" al "2026-12-18"
    Entonces la operación es rechazada por "Acceso denegado"
    Y "Ana" tiene 0 ausencia(s) registrada(s)
