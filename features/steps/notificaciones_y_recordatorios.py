import behave.runner
from behave import *

from features.utilidades import sede as _sede


@step('se envían los recordatorios pendientes')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    context.enviados = _sede(context).enviar_recordatorios()


@step('el sistema envía a "{destinatario}" una notificación de "{tipo}" con el mensaje:')
def step_impl(context: behave.runner.Context, destinatario: str, tipo: str):
    """
    :type context: behave.runner.Context
    :type destinatario: str
    :type tipo: str
    """
    recibidas = [n for n in _sede(context).notificaciones_de(destinatario) if n.tipo == tipo]
    assert recibidas, f"{destinatario} no recibió ninguna notificación de {tipo!r}"
    assert recibidas[-1].canal == "correo", recibidas[-1].canal
    assert recibidas[-1].mensaje == context.text.strip(), recibidas[-1].mensaje


@step('el sistema no ha enviado notificaciones a "{destinatario}"')
def step_impl(context: behave.runner.Context, destinatario: str):
    """
    :type context: behave.runner.Context
    :type destinatario: str
    """
    recibidas = _sede(context).notificaciones_de(destinatario)
    assert not recibidas, f"{destinatario} recibió {recibidas}"


@step('el sistema no ha enviado notificaciones de "{tipo}" a "{destinatario}"')
def step_impl(context: behave.runner.Context, tipo: str, destinatario: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    :type destinatario: str
    """
    recibidas = [n for n in _sede(context).notificaciones_de(destinatario) if n.tipo == tipo]
    assert not recibidas, f"{destinatario} recibió {recibidas}"


@step('el sistema ha enviado {cantidad:d} notificación(es) de "{tipo}"')
def step_impl(context: behave.runner.Context, cantidad: int, tipo: str):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    :type tipo: str
    """
    real = len([n for n in _sede(context).notificaciones if n.tipo == tipo])
    assert real == cantidad, f"Notificaciones de {tipo!r}: {real}, esperadas: {cantidad}"


@step('el sistema envió {cantidad:d} recordatorio(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert context.enviados == cantidad, f"Enviados: {context.enviados}, esperados: {cantidad}"


@step('la notificación de "{tipo}" a "{destinatario}" se envía por "{canal}"')
def step_impl(context: behave.runner.Context, tipo: str, destinatario: str, canal: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    :type destinatario: str
    :type canal: str
    """
    recibidas = [n for n in _sede(context).notificaciones_de(destinatario) if n.tipo == tipo]
    assert recibidas, f"{destinatario} no recibió ninguna notificación de {tipo!r}"
    assert recibidas[-1].canal == canal, recibidas[-1].canal
