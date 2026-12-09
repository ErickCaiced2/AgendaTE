from datetime import date, time, timedelta

import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar
from src.entidades import Alternativa, Especialista, Sede, Servicio


@step('intento consultar la disponibilidad de "{especialista}" para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    context.consulta = ejecutar(context, _sede(context).consultar, especialista, servicio, _inicio(fecha, hora))


@step('intento consultar los horarios libres de "{nombres}" para "{servicio}" el "{fecha}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    :type fecha: str
    """
    lista = [n.strip() for n in nombres.split(",")]
    context.horarios = ejecutar(context, _sede(context).horarios_libres, lista, servicio,
                                date.fromisoformat(fecha))


@step('los horarios libres de "{especialista}" son "{horas}"')
def step_impl(context: behave.runner.Context, especialista: str, horas: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type horas: str
    """
    assert context.horarios[especialista] == [h.strip() for h in horas.split(",")], \
        context.horarios[especialista]


@step('los horarios libres de "{especialista}" están vacíos')
def step_impl(context: behave.runner.Context, especialista: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    """
    assert context.horarios[especialista] == [], context.horarios[especialista]


@step('consulto los horarios libres de "{nombres}" para "{servicio}" el "{fecha}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    :type fecha: str
    """
    lista = [n.strip() for n in nombres.split(",")]
    context.horarios = ejecutar(context, _sede(context).horarios_libres, lista, servicio,
                                date.fromisoformat(fecha))


@step('los horarios libres de "{especialista}" incluyen "{incluida}" y no incluyen "{excluida}"')
def step_impl(context: behave.runner.Context, especialista: str, incluida: str, excluida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type incluida: str
    :type excluida: str
    """
    horas = context.horarios[especialista]
    assert incluida in horas and excluida not in horas, horas


@step('los horarios libres de "{especialista}" terminan en "{ultima}"')
def step_impl(context: behave.runner.Context, especialista: str, ultima: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type ultima: str
    """
    horas = context.horarios[especialista]
    assert horas and horas[-1] == ultima, horas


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
    cliente = f"Cliente previo de {especialista}"
    sede = _sede(context)
    cita = sede.reservar(cliente, especialista, servicio, _inicio(fecha, hora))
    context.ultimas[cliente] = cita
    assert cita in sede.citas_de(especialista, date.fromisoformat(fecha)),         "La cita previa no quedó registrada en la agenda"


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


@step('que la fecha y hora actual es "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    :type hora: str
    """
    sede = _sede(context)
    sede.ahora = _inicio(fecha, hora)
    assert sede.ahora == _inicio(fecha, hora)
