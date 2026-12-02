from datetime import date, time

import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar, ultima
from src.entidades import ROL_ADMIN


def _servicios(texto: str) -> frozenset:
    return frozenset(s.strip() for s in texto.split(","))


@step('se da de alta a "{nombre}" con los servicios "{servicios}" de "{entrada}" a "{salida}"')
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


@step('se cambia la jornada de "{nombre}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).modificar_jornada, context.rol, nombre,
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('se da de baja a "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).baja_especialista, context.rol, nombre)


@step('que se reasignó la última reserva de "{titular}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, titular: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type titular: str
    :type nuevo: str
    """
    cita = ultima(context, titular)
    _sede(context).reasignar(cita.codigo, nuevo)
    assert cita.especialista == nuevo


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
    assert ", ".join(_sede(context).especialistas_para(servicio)) == nombres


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
