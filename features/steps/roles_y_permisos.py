import behave.runner
from behave import *

from features.utilidades import ejecutar
from src.entidades import PERMISOS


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
