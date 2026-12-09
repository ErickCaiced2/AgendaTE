import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar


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
