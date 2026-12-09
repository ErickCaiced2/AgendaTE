import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, intentar_reserva
from src.entidades import Sede


@step('que soy el personal "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    context.personal = nombre
    assert context.personal == nombre


@step('que "{cliente}" tiene registrada una cita de "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    sede = _sede(context)
    cita = sede.reservar(cliente, especialista, servicio, _inicio(fecha, hora), "presencial", context.personal)
    context.ultimas[cliente] = cita
    assert cita in sede.citas_de(especialista, cita.inicio.date())


@step('que registré una cita {canal} para "{cliente}" de "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, canal: str, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type canal: str
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    sede = _sede(context)
    cita = sede.reservar(cliente, especialista, servicio, _inicio(fecha, hora), canal, context.personal)
    context.ultimas[cliente] = cita
    assert cita in sede.citas_de(especialista, cita.inicio.date())
    assert sede.comprobante(cita)["canal"] == canal


@step('que "{cliente}" intentó registrar una cita de "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    intentar_reserva(context, cliente, especialista, servicio, fecha, hora)
    assert context.reserva is None and context.rechazo, "Se esperaba un rechazo en la preparación"


@step('registro una cita {canal} para "{cliente}" de "{servicio}" con "{especialista}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, canal: str, cliente: str, servicio: str, especialista: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type canal: str
    :type cliente: str
    :type servicio: str
    :type especialista: str
    :type fecha: str
    :type hora: str
    """
    intentar_reserva(context, cliente, especialista, servicio, fecha, hora, canal)


@step('registro una cita {canal} para "{cliente}" de "{servicio}" sin elegir especialista el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, canal: str, cliente: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type canal: str
    :type cliente: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    intentar_reserva(context, cliente, None, servicio, fecha, hora, canal)


@step('el registro es "{resultado}"')
def step_impl(context: behave.runner.Context, resultado: str):
    """
    :type context: behave.runner.Context
    :type resultado: str
    """
    assert resultado in ("aceptado", "rechazado"), resultado
    if resultado == "aceptado":
        assert context.reserva is not None, f"Rechazado: {context.rechazo}"
    else:
        assert context.reserva is None and context.rechazo, "Se esperaba un rechazo"


@step('el registro es rechazado por "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    assert context.reserva is None, "El registro fue aceptado"
    assert context.rechazo == motivo, f"Motivo {context.rechazo!r} != {motivo!r}"


@step('el comprobante tiene un código con formato "R-NNNN"')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is not None, f"Rechazado: {context.rechazo}"
    assert Sede.codigo_valido(context.reserva.codigo), context.reserva.codigo


@step('el comprobante muestra:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is not None, f"Rechazado: {context.rechazo}"
    comprobante = _sede(context).comprobante(context.reserva)
    for fila in context.table:
        campo, valor = fila["campo"].strip(), fila["valor"].strip()
        assert campo in comprobante, f"El comprobante no tiene el campo {campo!r}"
        assert comprobante[campo] == valor, f"{campo}: {comprobante[campo]!r} != {valor!r}"


@step('el código de la cita de "{cliente}" es "{codigo}"')
def step_impl(context: behave.runner.Context, cliente: str, codigo: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type codigo: str
    """
    real = context.ultimas[cliente].codigo
    assert real == codigo, f"Código {real!r} != {codigo!r}"


@step('consulto la cita "{codigo}"')
def step_impl(context: behave.runner.Context, codigo: str):
    """
    :type context: behave.runner.Context
    :type codigo: str
    """
    ejecutar(context, _sede(context).buscar_por_codigo, codigo)


@step('el sistema muestra la cita de "{cliente}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type hora: str
    """
    cita = context.resultado
    assert cita is not None, f"Rechazada: {context.rechazo}"
    assert (cita.cliente, cita.inicio) == (cliente, _inicio(fecha, hora)), cita


@step('la cita de las "{hora}" de "{especialista}" el "{fecha}" pertenece a "{cliente}"')
def step_impl(context: behave.runner.Context, hora: str, especialista: str, fecha: str, cliente: str):
    """
    :type context: behave.runner.Context
    :type hora: str
    :type especialista: str
    :type fecha: str
    :type cliente: str
    """
    inicio = _inicio(fecha, hora)
    citas = [c for c in _sede(context).citas_de(especialista, inicio.date())
             if c.inicio == inicio]
    assert len(citas) == 1, f"Citas a esa hora: {len(citas)}"
    assert citas[0].cliente == cliente, f"Pertenece a {citas[0].cliente!r}"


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


@step('no se genera ningún código de reserva')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.reserva is None, f"Se generó {context.reserva.codigo}"
