import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


@step('"{cliente}" registra la preferencia "{tipo}" con el valor "{valor}"')
def step_impl(context: behave.runner.Context, cliente: str, tipo: str, valor: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type tipo: str
    :type valor: str
    """
    ejecutar(context, _sede(context).registrar_preferencia, cliente, tipo, valor)


@step('"{cliente}" registra la preferencia "{tipo}" sin valor')
def step_impl(context: behave.runner.Context, cliente: str, tipo: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type tipo: str
    """
    ejecutar(context, _sede(context).registrar_preferencia, cliente, tipo, "  ")


@step('que "{cliente}" registró la preferencia "{tipo}" con el valor "{valor}"')
def step_impl(context: behave.runner.Context, cliente: str, tipo: str, valor: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type tipo: str
    :type valor: str
    """
    _sede(context).registrar_preferencia(cliente, tipo, valor)
    assert _sede(context).ficha(cliente)[tipo] == valor


@step('la ficha de "{cliente}" es:')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    esperado = {f["preferencia"]: f["valor"] for f in context.table}
    assert _sede(context).ficha(cliente) == esperado, f"{_sede(context).ficha(cliente)} != {esperado}"


@step('la ficha de "{cliente}" está vacía')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    assert _sede(context).ficha(cliente) == {}, _sede(context).ficha(cliente)


@step('la operación termina con el motivo "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    esperado = None if motivo == "ninguno" else motivo
    assert context.rechazo == esperado, f"Motivo {context.rechazo!r} != {esperado!r}"


@step('consulto el historial de "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    context.historial = _sede(context).historial(cliente)
    context.mensaje = context.historial.mensaje


@step('consulto el historial de "{cliente}" como personal del salón')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    context.historial = _sede(context).historial(cliente, personal=True)
    context.mensaje = context.historial.mensaje


@step('el sistema muestra el historial en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    real = [(r.fecha, r.hora, r.servicio, r.especialista, r.estado) for r in context.historial.registros]
    esperado = [(f["fecha"], f["hora"], f["servicio"], f["especialista"], f["estado"])
                for f in context.table]
    assert real == esperado, f"Historial {real} != esperado {esperado}"


@step('el historial muestra la nota "{texto}"')
def step_impl(context: behave.runner.Context, texto: str):
    """
    :type context: behave.runner.Context
    :type texto: str
    """
    assert context.historial.registros[0].notas == (texto,), context.historial.registros[0].notas


@step('el historial no muestra notas')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.historial.registros, "El historial está vacío"
    assert all(r.notas == () for r in context.historial.registros)
