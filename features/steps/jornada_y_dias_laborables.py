from datetime import time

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
    context.rol = "estilista"
    assert context.rol != ROL_ADMIN


@step('defino la jornada de "{especialista}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).modificar_jornada, context.rol, especialista,
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('que "{especialista}" tiene la jornada de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).modificar_jornada(ROL_ADMIN, especialista,
                                           time.fromisoformat(entrada), time.fromisoformat(salida))
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida))


@step('la jornada de "{especialista}" es de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).especialistas[especialista]
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida)), \
        f"Jornada {esp.entrada}-{esp.salida}"


@step('programo los días laborables de "{especialista}" como "{texto}"')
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
