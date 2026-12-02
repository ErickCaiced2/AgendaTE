import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, intentar_reserva
from src.entidades import ReservaNoEncontrada, Sede


@step('que la fecha y hora actual es "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    :type hora: str
    """
    sede = _sede(context)
    sede.ahora = _inicio(fecha, hora)
    assert sede.ahora == _inicio(fecha, hora)


@step('"{cliente}" intenta reservar "{servicio}" sin elegir especialista el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    intentar_reserva(context, cliente, None, servicio, fecha, hora)


@step('consulto mis citas como "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    resultado = _sede(context).mis_citas(cliente)
    context.mis_citas = resultado
    context.mensaje = resultado.mensaje


@step('consulto la reserva de "{cliente}" con su código')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    assert cliente in context.ultimas, f"{cliente} no tiene reservas en el escenario"
    context.consultada = _sede(context).buscar_por_codigo(context.ultimas[cliente].codigo)


@step('consulto la reserva con el código "{codigo}"')
def step_impl(context: behave.runner.Context, codigo: str):
    """
    :type context: behave.runner.Context
    :type codigo: str
    """
    context.mensaje = None
    try:
        _sede(context).buscar_por_codigo(codigo)
    except ReservaNoEncontrada as error:
        context.mensaje = error.mensaje


@step('la cita queda asignada a "{especialista}"')
def step_impl(context: behave.runner.Context, especialista: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    """
    assert context.reserva is not None, f"Rechazada: {context.rechazo}"
    assert context.reserva.especialista == especialista, \
        f"Asignada a {context.reserva.especialista!r}, se esperaba {especialista!r}"
    assert context.reserva in _sede(context).citas_de(
        especialista, context.reserva.inicio.date())


@step('el sistema muestra mis citas en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    real = [(c.servicio, c.especialista, c.inicio.date().isoformat(),
             c.inicio.strftime("%H:%M"), c.estado) for c in context.mis_citas.citas]
    esperado = [(f["servicio"], f["especialista"], f["fecha"], f["hora"], f["estado"])
                for f in context.table]
    assert real == esperado, f"Citas mostradas {real} != esperadas {esperado}"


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


@step('el sistema entrega un código de reserva')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is not None, f"Rechazada: {context.rechazo}"
    assert Sede.codigo_valido(context.reserva.codigo), \
        f"Código con formato inválido: {context.reserva.codigo!r}"


@step('la confirmación muestra:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is not None, f"Rechazada: {context.rechazo}"
    comprobante = _sede(context).comprobante(context.reserva)
    for fila in context.table:
        campo, valor = fila["campo"], fila["valor"]
        assert campo in comprobante, f"El comprobante no tiene el campo {campo!r}"
        assert comprobante[campo] == valor, \
            f"{campo}: {comprobante[campo]!r} != {valor!r}"


@step('las reservas de "{cliente_a}" y "{cliente_b}" tienen códigos distintos')
def step_impl(context: behave.runner.Context, cliente_a: str, cliente_b: str):
    """
    :type context: behave.runner.Context
    :type cliente_a: str
    :type cliente_b: str
    """
    a, b = context.ultimas[cliente_a].codigo, context.ultimas[cliente_b].codigo
    assert Sede.codigo_valido(a) and Sede.codigo_valido(b), (a, b)
    assert a != b, f"Ambas reservas tienen el código {a}"


@step('no se genera ningún código de reserva')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is None, f"Se generó {context.reserva.codigo}"


@step('el sistema muestra la misma reserva')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperada = next(iter(context.ultimas.values()))
    assert context.consultada == esperada, f"{context.consultada} != {esperada}"
