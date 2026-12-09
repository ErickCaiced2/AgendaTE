from datetime import time

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar, dias
from src.entidades import ROL_ADMIN


@step('creo el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" todos los días')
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


@step('creo el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" los días "{texto}"')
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


@step('elimino el evento recurrente "{nombre}" de "{especialista}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    """
    ejecutar(context, _sede(context).eliminar_evento_recurrente, context.rol, especialista, nombre)


@step('"{especialista}" tiene {cantidad:d} evento(s) recurrente(s)')
def step_impl(context: behave.runner.Context, especialista: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type cantidad: int
    """
    real = len(_sede(context).especialistas[especialista].bloqueos)
    assert real == cantidad, f"Eventos: {real}, esperados: {cantidad}"


@step('que se eliminó el evento recurrente "{nombre}" de "{especialista}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    """
    _sede(context).eliminar_evento_recurrente(ROL_ADMIN, especialista, nombre)
    assert nombre not in [b.nombre for b in _sede(context).especialistas[especialista].bloqueos]
