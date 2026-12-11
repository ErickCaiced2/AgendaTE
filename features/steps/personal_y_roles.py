import behave.runner
from behave import *

from datetime import time

from features.utilidades import sede as _sede, ejecutar, servicios as _servicios
from src.entidades import ROL_ADMIN, PERMISOS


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


@step('que "{nombre}" es {rol} de la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    context.cadena.agregar_personal(nombre, rol, sede)
    assert (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre)) == (rol, sede)


@step('"{actor}" asigna a "{nombre}" el rol {rol} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, actor: str, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type actor: str
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    ejecutar(context, context.cadena.asignar_rol, actor, nombre, rol, sede)


@step('"{nombre}" tiene el rol {rol} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    assert (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre)) == (rol, sede), \
        (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre))


@step('"{nombre}" no tiene rol asignado')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert context.cadena.rol_de(nombre) is None


@step('"{nombre}" intenta {operacion} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, operacion: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type operacion: str
    :type sede: str
    """
    ejecutar(context, context.cadena.autorizar, nombre, operacion, sede)


@step('el sistema permite {operacion} a "{nombre}" en la sede "{sede}"')
def step_impl(context: behave.runner.Context, operacion: str, nombre: str, sede: str):
    """
    :type context: behave.runner.Context
    :type operacion: str
    :type nombre: str
    :type sede: str
    """
    ejecutar(context, context.cadena.autorizar, nombre, operacion, sede)
    assert context.rechazo is None, f"Rechazada: {context.rechazo}"


@step('el rol {rol} tiene {cantidad:d} operacion(es) permitida(s)')
def step_impl(context: behave.runner.Context, rol: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type rol: str
    :type cantidad: int
    """
    assert len(PERMISOS[rol]) == cantidad, sorted(PERMISOS[rol])
