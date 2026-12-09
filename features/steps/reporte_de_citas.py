from datetime import date

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


@step('consulto el reporte de citas del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type desde: str
    :type hasta: str
    """
    reporte = ejecutar(context, _sede(context).reporte_citas, context.rol,
                       date.fromisoformat(desde), date.fromisoformat(hasta))
    context.mensaje = reporte.mensaje if reporte else None


@step('el reporte indica {total:d} cita(s): {confirmadas:d} confirmada(s) y {canceladas:d} cancelada(s)')
def step_impl(context: behave.runner.Context, total: int, confirmadas: int, canceladas: int):
    """
    :type context: behave.runner.Context
    :type total: int
    :type confirmadas: int
    :type canceladas: int
    """
    reporte = context.resultado
    assert reporte is not None, f"Rechazada: {context.rechazo}"
    assert (reporte.total, reporte.confirmadas, reporte.canceladas) == (total, confirmadas, canceladas), reporte


@step('la tasa de cancelación es {tasa:g}%')
def step_impl(context: behave.runner.Context, tasa: float):
    """
    :type context: behave.runner.Context
    :type tasa: float
    """
    assert context.resultado.tasa_cancelacion == tasa, context.resultado.tasa_cancelacion


@step('el reporte por servicio es:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["servicio"]: int(f["citas"]) for f in context.table}
    assert context.resultado.por_servicio == esperado, context.resultado.por_servicio


@step('el reporte por especialista es:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["especialista"]: int(f["citas"]) for f in context.table}
    assert context.resultado.por_especialista == esperado, context.resultado.por_especialista


@step('el reporte por canal es:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["canal"]: int(f["citas"]) for f in context.table}
    assert context.resultado.por_canal == esperado, context.resultado.por_canal


@step('las cancelaciones del reporte por origen son:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["origen"]: int(f["citas"]) for f in context.table}
    assert context.resultado.canceladas_por_origen == esperado, context.resultado.canceladas_por_origen

