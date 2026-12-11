import behave.runner
from behave import *

from datetime import date

from features.utilidades import sede as _sede, ejecutar, ultima


@step('consulto la agenda de "{especialista}" del "{fecha}"')
def step_impl(context: behave.runner.Context, especialista: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type fecha: str
    """
    agenda = ejecutar(context, _sede(context).agenda, especialista, date.fromisoformat(fecha))
    context.agenda = agenda
    context.mensaje = agenda.mensaje if agenda else None


@step('el sistema muestra la agenda en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    columnas = context.table.headings
    real = []
    for c in context.agenda.citas:
        valores = {
            "hora": c.inicio.strftime("%H:%M"), "fin": c.fin.strftime("%H:%M"),
            "cliente": c.cliente, "servicio": c.servicio, "canal": c.canal,
            "notas": "; ".join(texto for _, texto in c.notas),
        }
        real.append(tuple(valores[col] for col in columnas))
    esperado = [tuple(fila[col] for col in columnas) for fila in context.table]
    assert real == esperado, f"Agenda {real} != esperada {esperado}"


@step('consulto las citas del cliente "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    resultado = ejecutar(context, _sede(context).mis_citas, cliente)
    context.mis_citas = resultado
    context.mensaje = resultado.mensaje if resultado else None


@step('el sistema muestra las citas del cliente en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    columnas = context.table.headings
    real = []
    for c in context.mis_citas.citas:
        valores = {
            "fecha": c.inicio.date().isoformat(), "hora": c.inicio.strftime("%H:%M"),
            "servicio": c.servicio, "especialista": c.especialista, "canal": c.canal,
        }
        real.append(tuple(valores[col] for col in columnas))
    esperado = [tuple(fila[col] for col in columnas) for fila in context.table]
    assert real == esperado, f"Citas {real} != esperadas {esperado}"


@step('agrego la nota "{texto}" a la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, texto: str, cliente: str):
    """
    :type context: behave.runner.Context
    :type texto: str
    :type cliente: str
    """
    ejecutar(context, _sede(context).agregar_nota, context.personal, ultima(context, cliente).codigo, texto)


@step('agrego una nota de {largo:d} caracteres a la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, largo: int, cliente: str):
    """
    :type context: behave.runner.Context
    :type largo: int
    :type cliente: str
    """
    ejecutar(context, _sede(context).agregar_nota, context.personal, ultima(context, cliente).codigo, "x" * largo)


@step('agrego una nota vacía a la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    ejecutar(context, _sede(context).agregar_nota, context.personal, ultima(context, cliente).codigo, "  ")


@step('agrego la nota "{texto}" a la cita con código "{codigo}"')
def step_impl(context: behave.runner.Context, texto: str, codigo: str):
    """
    :type context: behave.runner.Context
    :type texto: str
    :type codigo: str
    """
    ejecutar(context, _sede(context).agregar_nota, context.personal, codigo, texto)


@step('que "{autor}" agregó la nota "{texto}" a la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, autor: str, texto: str, cliente: str):
    """
    :type context: behave.runner.Context
    :type autor: str
    :type texto: str
    :type cliente: str
    """
    cita = ultima(context, cliente)
    _sede(context).agregar_nota(autor, cita.codigo, texto)
    assert (autor, texto) in cita.notas


@step('la cita de "{cliente}" tiene {cantidad:d} nota(s)')
def step_impl(context: behave.runner.Context, cliente: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type cantidad: int
    """
    real = len(_sede(context).buscar_por_codigo(ultima(context, cliente).codigo).notas)
    assert real == cantidad, f"Notas: {real}, esperadas: {cantidad}"


@step('la cita de "{cliente}" tiene las notas:')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    esperado = [(f["autor"], f["nota"]) for f in context.table]
    assert cita.notas == esperado, f"Notas {cita.notas} != esperadas {esperado}"


@step('el comprobante de la cita de "{cliente}" no muestra las notas')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = ultima(context, cliente)
    assert cita.notas, "La cita no tiene notas que ocultar"
    comprobante = _sede(context).comprobante(cita)
    visible = " ".join(str(v) for v in comprobante.values())
    assert not any(texto in visible for _, texto in cita.notas), comprobante
    assert "notas" not in comprobante


@step('la lista no incluye citas de "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    ajenas = [c for c in context.mis_citas.citas if c.cliente == cliente]
    assert not ajenas, f"Se muestran citas ajenas: {ajenas}"


@step('el sistema informa "{mensaje}"')
def step_impl(context: behave.runner.Context, mensaje: str):
    """
    :type context: behave.runner.Context
    :type mensaje: str
    """
    assert context.mensaje == mensaje, f"Mensaje {context.mensaje!r} != {mensaje!r}"
