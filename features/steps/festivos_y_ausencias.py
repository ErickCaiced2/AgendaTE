from datetime import date

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar
from src.entidades import ROL_ADMIN


@step('declaro festivo el "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).declarar_festivo, context.rol, date.fromisoformat(fecha))


@step('quito el festivo del "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).quitar_festivo, context.rol, date.fromisoformat(fecha))


@step('registro la ausencia de "{especialista}" del "{desde}" al "{hasta}"')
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


@step('el "{fecha}" figura como festivo')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    assert date.fromisoformat(fecha) in _sede(context).festivos


@step('el "{fecha}" no figura como festivo')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    assert date.fromisoformat(fecha) not in _sede(context).festivos


@step('"{especialista}" tiene {cantidad:d} ausencia(s) registrada(s)')
def step_impl(context: behave.runner.Context, especialista: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type cantidad: int
    """
    real = len(_sede(context).especialistas[especialista].ausencias)
    assert real == cantidad, f"Ausencias: {real}, esperadas: {cantidad}"
