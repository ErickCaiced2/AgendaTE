from datetime import date, datetime, time, timedelta

import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, intentar_reserva
from src.entidades import Alternativa, Especialista, Sede, Servicio


@step('la sede "{nombre}" con los servicios:')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = Sede(nombre)
    for fila in context.table:
        sede.agregar_servicio(Servicio(fila["servicio"], int(fila["duracion_min"])))
    context.sedes[nombre] = sede

    esperado = {f["servicio"]: int(f["duracion_min"]) for f in context.table}
    creado = {n: s.duracion_min for n, s in sede.servicios.items()}
    assert creado == esperado, f"Servicios creados {creado} != esperados {esperado}"


@step('la sede "{nombre}" tiene los especialistas:')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = _sede(context, nombre)
    for fila in context.table:
        servicios = frozenset(s.strip() for s in fila["servicios"].split(","))
        desconocidos = servicios - set(sede.servicios)
        assert not desconocidos, f"Servicios no definidos en la sede: {desconocidos}"
        sede.agregar_especialista(Especialista(
            fila["nombre"], servicios,
            time.fromisoformat(fila["entrada"]), time.fromisoformat(fila["salida"])))

    assert set(sede.especialistas) == {f["nombre"] for f in context.table}
    for fila in context.table:
        esp = sede.especialistas[fila["nombre"]]
        assert esp.servicios == frozenset(s.strip() for s in fila["servicios"].split(","))
        assert (esp.entrada, esp.salida) == (
            time.fromisoformat(fila["entrada"]), time.fromisoformat(fila["salida"]))


@step('que el "{fecha}" es día festivo en la sede "{nombre}"')
def step_impl(context: behave.runner.Context, fecha: str, nombre: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    :type nombre: str
    """
    sede = _sede(context, nombre)
    sede.agregar_festivo(date.fromisoformat(fecha))
    assert date.fromisoformat(fecha) in sede.festivos


@step('que son días festivos desde el "{desde}" hasta el "{hasta}" en la sede "{nombre}"')
def step_impl(context: behave.runner.Context, desde: str, hasta: str, nombre: str):
    """
    :type context: behave.runner.Context
    :type desde: str
    :type hasta: str
    :type nombre: str
    """
    sede = _sede(context, nombre)
    dia, fin = date.fromisoformat(desde), date.fromisoformat(hasta)
    esperados = set()
    while dia <= fin:
        sede.agregar_festivo(dia)
        esperados.add(dia)
        dia += timedelta(days=1)
    assert esperados <= sede.festivos and len(esperados) >= 1


@step('que "{especialista}" tiene una cita de "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    # Un cliente distinto por especialista, para no chocar con la regla R8.
    _reservar_previa(context, f"Cliente previo de {especialista}", especialista,
                     servicio, fecha, hora)


@step('que "{cliente}" reservó "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    _reservar_previa(context, cliente, especialista, servicio, fecha, hora)


def _reservar_previa(context, cliente, especialista, servicio, fecha, hora):
    sede = _sede(context)
    cita = sede.reservar(cliente, especialista, servicio, _inicio(fecha, hora))
    context.ultimas[cliente] = cita
    assert cita in sede.citas_de(especialista, date.fromisoformat(fecha)), \
        "La cita previa no quedó registrada en la agenda"


@step('consulto la disponibilidad de "{especialista}" para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    context.consulta = _sede(context).consultar(especialista, servicio, _inicio(fecha, hora))


@step('"{cliente}" intenta reservar "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    intentar_reserva(context, cliente, especialista, servicio, fecha, hora)


@step('el horario está disponible')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.consulta.disponible, f"No disponible: {context.consulta.motivo}"
    assert context.consulta.motivo is None


@step('el horario no está disponible')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert not context.consulta.disponible, "Se esperaba que NO estuviera disponible"


@step('el motivo es "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    assert context.consulta.motivo == motivo, \
        f"Motivo {context.consulta.motivo!r} != {motivo!r}"


@step('la disponibilidad es "{resultado}" con motivo "{motivo}"')
def step_impl(context: behave.runner.Context, resultado: str, motivo: str):
    """
    :type context: behave.runner.Context
    :type resultado: str
    :type motivo: str
    """
    assert resultado in ("disponible", "no disponible"), resultado
    assert context.consulta.disponible == (resultado == "disponible"), \
        f"Resultado real: disponible={context.consulta.disponible}"
    esperado = None if motivo == "ninguno" else motivo
    assert context.consulta.motivo == esperado, \
        f"Motivo {context.consulta.motivo!r} != {esperado!r}"


@step('el sistema propone en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = [Alternativa(f["especialista"], _inicio(f["fecha"], f["hora"]))
                for f in context.table]
    assert context.consulta.alternativas == esperado, \
        f"Alternativas {context.consulta.alternativas} != {esperado}"


@step('el sistema no propone alternativas')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.consulta.alternativas == [], context.consulta.alternativas


@step('el mensaje es "{mensaje}"')
def step_impl(context: behave.runner.Context, mensaje: str):
    """
    :type context: behave.runner.Context
    :type mensaje: str
    """
    assert context.consulta.mensaje == mensaje, \
        f"Mensaje {context.consulta.mensaje!r} != {mensaje!r}"


@step('la reserva es "{resultado}"')
def step_impl(context: behave.runner.Context, resultado: str):
    """
    :type context: behave.runner.Context
    :type resultado: str
    """
    assert resultado in ("aceptada", "rechazada"), resultado
    if resultado == "aceptada":
        assert context.reserva is not None, f"Rechazada: {context.rechazo}"
    else:
        assert context.reserva is None and context.rechazo, "Se esperaba un rechazo"


@step('la reserva es rechazada por "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    assert context.reserva is None, "La reserva fue aceptada"
    assert context.rechazo == motivo, f"Motivo {context.rechazo!r} != {motivo!r}"


@step('la agenda de "{especialista}" el "{fecha}" tiene {cantidad:d} cita(s)')
def step_impl(context: behave.runner.Context, especialista: str, fecha: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type fecha: str
    :type cantidad: int
    """
    citas = _sede(context).citas_de(especialista, date.fromisoformat(fecha))
    assert len(citas) == cantidad, f"Citas reales: {len(citas)}, esperadas: {cantidad}"


@step('la cita de las "{hora}" de "{especialista}" el "{fecha}" pertenece a "{cliente}"')
def step_impl(context: behave.runner.Context, hora: str, especialista: str, fecha: str, cliente: str):
    """
    :type context: behave.runner.Context
    :type hora: str
    :type especialista: str
    :type fecha: str
    :type cliente: str
    """
    inicio = _inicio(fecha, hora)
    citas = [c for c in _sede(context).citas_de(especialista, inicio.date())
             if c.inicio == inicio]
    assert len(citas) == 1, f"Citas a esa hora: {len(citas)}"
    assert citas[0].cliente == cliente, f"Pertenece a {citas[0].cliente!r}"
