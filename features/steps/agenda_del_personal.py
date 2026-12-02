from datetime import date

import behave.runner
from behave import *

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
            "cliente": c.cliente, "servicio": c.servicio,
            "notas": "; ".join(texto for _, texto in c.notas),
        }
        real.append(tuple(valores[col] for col in columnas))
    esperado = [tuple(fila[col] for col in columnas) for fila in context.table]
    assert real == esperado, f"Agenda {real} != esperada {esperado}"


@step('se reasigna la última reserva de "{titular}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, titular: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type titular: str
    :type nuevo: str
    """
    ejecutar(context, _sede(context).reasignar, ultima(context, titular).codigo, nuevo)


@step('se reasigna la reserva "{codigo}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, codigo: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type codigo: str
    :type nuevo: str
    """
    ejecutar(context, _sede(context).reasignar, codigo, nuevo)


@step('la reserva de "{cliente}" queda asignada a "{especialista}"')
def step_impl(context: behave.runner.Context, cliente: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type especialista: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    assert cita.especialista == especialista, f"Asignada a {cita.especialista!r}"


@step('que "{autor}" agregó la nota "{texto}" a la última reserva de "{titular}"')
def step_impl(context: behave.runner.Context, autor: str, texto: str, titular: str):
    """
    :type context: behave.runner.Context
    :type autor: str
    :type texto: str
    :type titular: str
    """
    cita = ultima(context, titular)
    _sede(context).agregar_nota(autor, cita.codigo, texto)
    assert (autor, texto) in cita.notas


@step('"{autor}" agrega la nota "{texto}" a la última reserva de "{titular}"')
def step_impl(context: behave.runner.Context, autor: str, texto: str, titular: str):
    """
    :type context: behave.runner.Context
    :type autor: str
    :type texto: str
    :type titular: str
    """
    ejecutar(context, _sede(context).agregar_nota, autor, ultima(context, titular).codigo, texto)


@step('"{autor}" agrega una nota vacía a la última reserva de "{titular}"')
def step_impl(context: behave.runner.Context, autor: str, titular: str):
    """
    :type context: behave.runner.Context
    :type autor: str
    :type titular: str
    """
    ejecutar(context, _sede(context).agregar_nota, autor, ultima(context, titular).codigo, "   ")


@step('la última reserva de "{titular}" tiene {cantidad:d} nota(s)')
def step_impl(context: behave.runner.Context, titular: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type titular: str
    :type cantidad: int
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, titular).codigo)
    assert len(cita.notas) == cantidad, f"Notas: {cita.notas}"


@step('la última reserva de "{titular}" tiene la nota "{texto}" de "{autor}"')
def step_impl(context: behave.runner.Context, titular: str, texto: str, autor: str):
    """
    :type context: behave.runner.Context
    :type titular: str
    :type texto: str
    :type autor: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, titular).codigo)
    assert (autor, texto) in cita.notas, f"Notas: {cita.notas}"
