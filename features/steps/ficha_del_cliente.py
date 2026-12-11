import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


@step('registro la preferencia "{tipo}" de "{cliente}" con el valor "{valor}"')
def step_impl(context: behave.runner.Context, tipo: str, cliente: str, valor: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    :type cliente: str
    :type valor: str
    """
    ejecutar(context, _sede(context).registrar_preferencia, cliente, tipo, valor, context.personal)


@step('registro la preferencia "{tipo}" de "{cliente}" sin valor')
def step_impl(context: behave.runner.Context, tipo: str, cliente: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    :type cliente: str
    """
    ejecutar(context, _sede(context).registrar_preferencia, cliente, tipo, "  ", context.personal)


@step('que registré la preferencia "{tipo}" de "{cliente}" con el valor "{valor}"')
def step_impl(context: behave.runner.Context, tipo: str, cliente: str, valor: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    :type cliente: str
    :type valor: str
    """
    _sede(context).registrar_preferencia(cliente, tipo, valor, context.personal)
    assert _sede(context).ficha(cliente)[tipo] == valor.strip()


@step('consulto la ficha del cliente "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    context.ficha = ejecutar(context, _sede(context).consultar_ficha, cliente)
    context.mensaje = context.ficha.mensaje if context.ficha else None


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


@step('el sistema muestra la ficha con las preferencias:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.ficha is not None, f"Rechazada: {context.rechazo}"
    esperado = {f["preferencia"]: f["valor"] for f in context.table}
    assert context.ficha.preferencias == esperado, f"{context.ficha.preferencias} != {esperado}"


@step('la ficha figura actualizada por "{personal}"')
def step_impl(context: behave.runner.Context, personal: str):
    """
    :type context: behave.runner.Context
    :type personal: str
    """
    assert context.ficha is not None, f"Rechazada: {context.rechazo}"
    assert context.ficha.actualizada_por == personal, context.ficha.actualizada_por


@step('la operación termina con el motivo "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    esperado = None if motivo == "ninguno" else motivo
    assert context.rechazo == esperado, f"Motivo {context.rechazo!r} != {esperado!r}"


@step('consulto el historial del cliente "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    context.historial = ejecutar(context, _sede(context).historial, cliente)
    context.mensaje = context.historial.mensaje if context.historial else None


@step('el sistema muestra el historial en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    columnas = context.table.headings
    real = []
    for r in context.historial.registros:
        valores = {"fecha": r.fecha, "hora": r.hora, "servicio": r.servicio,
                   "especialista": r.especialista, "estado": r.estado, "canal": r.canal,
                   "notas": "; ".join(r.notas)}
        real.append(tuple(valores[col] for col in columnas))
    esperado = [tuple(fila[col] for col in columnas) for fila in context.table]
    assert real == esperado, f"Historial {real} != esperado {esperado}"


@step('el sistema encuentra {cantidad:d} registro(s) en el historial')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.historial.registros) == cantidad, context.historial.registros
