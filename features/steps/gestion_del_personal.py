from datetime import time

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar, servicios as _servicios
from src.entidades import ROL_ADMIN


@step('doy de alta a "{nombre}" con los servicios "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).alta_especialista, context.rol, nombre, _servicios(servicios),
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('que se dio de alta a "{nombre}" con los servicios "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    _sede(context).alta_especialista(ROL_ADMIN, nombre, _servicios(servicios),
                                     time.fromisoformat(entrada), time.fromisoformat(salida))
    assert nombre in _sede(context).especialistas


@step('doy de baja a "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).baja_especialista, context.rol, nombre)


@step('asigno a "{nombre}" los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    ejecutar(context, _sede(context).asignar_servicios, context.rol, nombre, _servicios(servicios))


@step('"{nombre}" ofrece "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).especialistas[nombre]
    assert esp.servicios == _servicios(servicios), esp.servicios
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida))


@step('"{nombre}" ofrece los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    esp = _sede(context).especialistas[nombre]
    assert esp.servicios == _servicios(servicios), esp.servicios


@step('"{nombre}" forma parte del personal')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert nombre in _sede(context).especialistas


@step('"{nombre}" no forma parte del personal')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert nombre not in _sede(context).especialistas


@step('el sistema lista a los especialistas "{nombres}" para "{servicio}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    """
    assert ", ".join(_sede(context).especialistas_para(servicio)) == nombres, \
        _sede(context).especialistas_para(servicio)


@step('el sistema no lista especialistas para "{servicio}"')
def step_impl(context: behave.runner.Context, servicio: str):
    """
    :type context: behave.runner.Context
    :type servicio: str
    """
    assert _sede(context).especialistas_para(servicio) == []


@step('que se dio de baja a "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    _sede(context).baja_especialista(ROL_ADMIN, nombre)
    assert nombre not in _sede(context).especialistas


@step('que se asignó a "{nombre}" los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    _sede(context).asignar_servicios(ROL_ADMIN, nombre, _servicios(servicios))
    assert _sede(context).especialistas[nombre].servicios == _servicios(servicios)


@step('doy de alta a "{nombre}" sin servicios de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).alta_especialista, context.rol, nombre, frozenset(),
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('dejo a "{nombre}" sin servicios')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).asignar_servicios, context.rol, nombre, frozenset())
