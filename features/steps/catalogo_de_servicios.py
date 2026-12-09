import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar
from src.entidades import ROL_ADMIN


@step('creo el servicio "{nombre}" de {minutos:d} minutos del tipo "{tipo}"')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int, tipo: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    :type tipo: str
    """
    ejecutar(context, _sede(context).crear_servicio, context.rol, nombre, minutos, tipo)


@step('cambio la duración del servicio "{nombre}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    """
    ejecutar(context, _sede(context).modificar_duracion_servicio, context.rol, nombre, minutos)


@step('que se cambió la duración del servicio "{nombre}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    """
    _sede(context).modificar_duracion_servicio(ROL_ADMIN, nombre, minutos)
    assert _sede(context).servicios[nombre].duracion_min == minutos


@step('elimino el servicio "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).eliminar_servicio, context.rol, nombre)


@step('el servicio "{nombre}" dura {minutos:d} minutos en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    :type sede: str
    """
    servicios = _sede(context, sede).servicios
    assert nombre in servicios, f"El servicio {nombre!r} no existe"
    assert servicios[nombre].duracion_min == minutos, f"Dura {servicios[nombre].duracion_min}"


@step('el servicio "{nombre}" es del tipo "{tipo}" en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, tipo: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type tipo: str
    :type sede: str
    """
    assert _sede(context, sede).servicios[nombre].tipo == tipo


@step('el servicio "{nombre}" no existe en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type sede: str
    """
    assert nombre not in _sede(context, sede).servicios


@step('"{especialista}" ya no ofrece "{servicio}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    """
    assert servicio not in _sede(context).especialistas[especialista].servicios


@step('busco servicios de tipo "{tipo}"')
def step_impl(context: behave.runner.Context, tipo: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    """
    context.resultados = context.cadena.buscar_servicios(tipo)
    context.mensaje = context.resultados.mensaje


@step('busco en la ciudad "{ciudad}" los servicios de tipo "{tipo}"')
def step_impl(context: behave.runner.Context, ciudad: str, tipo: str):
    """
    :type context: behave.runner.Context
    :type ciudad: str
    :type tipo: str
    """
    context.resultados = context.cadena.buscar_servicios(tipo, ciudad)
    context.mensaje = context.resultados.mensaje


@step('el sistema muestra los servicios en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = [(f["sede"], f["servicio"], int(f["duracion_min"])) for f in context.table]
    assert context.resultados.items == esperado, f"{context.resultados.items} != {esperado}"


@step('el sistema encuentra {cantidad:d} servicio(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.resultados.items) == cantidad, context.resultados.items
