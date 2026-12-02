import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


@step('se crea el servicio "{nombre}" de {minutos:d} minutos del tipo "{tipo}"')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int, tipo: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    :type tipo: str
    """
    ejecutar(context, _sede(context).crear_servicio, context.rol, nombre, minutos, tipo)


@step('se cambia la duración del servicio "{nombre}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    """
    ejecutar(context, _sede(context).modificar_duracion_servicio, context.rol, nombre, minutos)


@step('se elimina el servicio "{nombre}"')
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


@step('se crea la sede "{nombre}" en la ciudad "{ciudad}" en el punto ({x:g}, {y:g})')
def step_impl(context: behave.runner.Context, nombre: str, ciudad: str, x: float, y: float):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type ciudad: str
    :type x: float
    :type y: float
    """
    sede = ejecutar(context, context.cadena.crear_sede, context.rol, nombre, ciudad, (x, y))
    if sede is not None:
        context.sedes[nombre] = sede


@step('se crea la sede "{nombre}" sin ciudad')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, context.cadena.crear_sede, context.rol, nombre, "  ")


@step('se cierra la sede "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, context.cadena.cerrar_sede, context.rol, nombre)


@step('la cadena tiene {cantidad:d} sede(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.cadena.sedes) == cantidad, list(context.cadena.sedes)


@step('la sede "{nombre}" no tiene servicios ni especialistas')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = context.cadena.sedes[nombre]
    assert not sede.servicios and not sede.especialistas
