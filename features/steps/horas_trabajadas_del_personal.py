from datetime import date

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


@step('consulto las horas trabajadas de "{especialista}" del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    ejecutar(context, _sede(context).horas_trabajadas, context.rol, especialista,
             date.fromisoformat(desde), date.fromisoformat(hasta))


@step('el reporte de horas indica {citas:d} cita(s), {atendidas:g} horas atendidas y {programadas:g} horas programadas')
def step_impl(context: behave.runner.Context, citas: int, atendidas: float, programadas: float):
    """
    :type context: behave.runner.Context
    :type citas: int
    :type atendidas: float
    :type programadas: float
    """
    horas = context.resultado
    assert horas is not None, f"Rechazada: {context.rechazo}"
    assert (horas.citas, horas.atendidas, horas.programadas) == (citas, atendidas, programadas), horas


@step('la ocupación es {ocupacion:g}%')
def step_impl(context: behave.runner.Context, ocupacion: float):
    """
    :type context: behave.runner.Context
    :type ocupacion: float
    """
    assert context.resultado.ocupacion == ocupacion, context.resultado.ocupacion
