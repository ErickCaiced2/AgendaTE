from datetime import date

import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar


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
