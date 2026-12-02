from datetime import date, time

import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, dias
from src.entidades import ROL_ADMIN


@step('que soy un administrador')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    context.rol = ROL_ADMIN
    assert context.rol == ROL_ADMIN


@step('que no soy un administrador')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    context.rol = "cliente"
    assert context.rol != ROL_ADMIN


@step('se programan los días laborables de "{especialista}" como "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type texto: str
    """
    ejecutar(context, _sede(context).programar_dias, context.rol, especialista, dias(texto))


@step('que "{especialista}" trabaja los días "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type texto: str
    """
    _sede(context).programar_dias(ROL_ADMIN, especialista, dias(texto))
    assert _sede(context).especialistas[especialista].dias == dias(texto)


@step('se declara festivo el "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).declarar_festivo, context.rol, date.fromisoformat(fecha))


@step('se quita el festivo del "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).quitar_festivo, context.rol, date.fromisoformat(fecha))


@step('se registra la ausencia de "{especialista}" del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    ejecutar(context, _sede(context).registrar_ausencia, context.rol, especialista,
             date.fromisoformat(desde), date.fromisoformat(hasta))


@step('que "{especialista}" tiene una ausencia del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    _sede(context).registrar_ausencia(ROL_ADMIN, especialista,
                                      date.fromisoformat(desde), date.fromisoformat(hasta))
    assert (date.fromisoformat(desde), date.fromisoformat(hasta)) in \
        _sede(context).especialistas[especialista].ausencias


@step('se crea el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" todos los días')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    ejecutar(context, _sede(context).crear_evento_recurrente, context.rol, especialista, nombre,
             time.fromisoformat(desde), time.fromisoformat(hasta), None)


@step('se crea el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" los días "{texto}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str, desde: str, hasta: str, texto: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    :type desde: str
    :type hasta: str
    :type texto: str
    """
    ejecutar(context, _sede(context).crear_evento_recurrente, context.rol, especialista, nombre,
             time.fromisoformat(desde), time.fromisoformat(hasta), dias(texto))


@step('que "{especialista}" tiene el evento recurrente "{nombre}" de "{desde}" a "{hasta}" todos los días')
def step_impl(context: behave.runner.Context, especialista: str, nombre: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type nombre: str
    :type desde: str
    :type hasta: str
    """
    _sede(context).crear_evento_recurrente(ROL_ADMIN, especialista, nombre,
                                           time.fromisoformat(desde), time.fromisoformat(hasta), None)
    assert nombre in [b.nombre for b in _sede(context).especialistas[especialista].bloqueos]


@step('que "{especialista}" tiene el evento recurrente "{nombre}" de "{desde}" a "{hasta}" los días "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, nombre: str, desde: str, hasta: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type nombre: str
    :type desde: str
    :type hasta: str
    :type texto: str
    """
    _sede(context).crear_evento_recurrente(ROL_ADMIN, especialista, nombre,
                                           time.fromisoformat(desde), time.fromisoformat(hasta), dias(texto))
    bloqueos = {b.nombre: b for b in _sede(context).especialistas[especialista].bloqueos}
    assert bloqueos[nombre].dias == dias(texto)


@step('se elimina el evento recurrente "{nombre}" de "{especialista}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    """
    ejecutar(context, _sede(context).eliminar_evento_recurrente, context.rol, especialista, nombre)


@step('"{especialista}" no está disponible para "{servicio}" el "{fecha}" a las "{hora}" por "{motivo}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str, motivo: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    :type motivo: str
    """
    real = _sede(context).evaluar(especialista, servicio, _inicio(fecha, hora))
    assert real == motivo, f"Motivo {real!r} != {motivo!r}"


@step('"{especialista}" está disponible para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    real = _sede(context).evaluar(especialista, servicio, _inicio(fecha, hora))
    assert real is None, f"No disponible: {real}"
