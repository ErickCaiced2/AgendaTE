import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, ultima, instantanea


@step('que "{cliente}" canceló su última reserva')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = ultima(context, cliente)
    _sede(context).cancelar(cliente, cita.codigo)
    assert cita.estado == "cancelada"


@step('que "{cliente}" reprogramó su última reserva para el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type hora: str
    """
    cita = ultima(context, cliente)
    _sede(context).reprogramar(cliente, cita.codigo, _inicio(fecha, hora))
    assert cita.inicio == _inicio(fecha, hora)


@step('"{cliente}" reprograma su última reserva para el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type hora: str
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).reprogramar, cliente, cita.codigo, _inicio(fecha, hora))


@step('"{cliente}" reprograma la última reserva de "{titular}" para el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, titular: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type titular: str
    :type fecha: str
    :type hora: str
    """
    cita = ultima(context, titular)
    instantanea(context, cita)
    ejecutar(context, _sede(context).reprogramar, cliente, cita.codigo, _inicio(fecha, hora))


@step('"{cliente}" cancela su última reserva')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).cancelar, cliente, cita.codigo)


@step('"{cliente}" cancela la última reserva de "{titular}"')
def step_impl(context: behave.runner.Context, cliente: str, titular: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type titular: str
    """
    cita = ultima(context, titular)
    instantanea(context, cita)
    ejecutar(context, _sede(context).cancelar, cliente, cita.codigo)


@step('"{cliente}" cancela la reserva "{codigo}"')
def step_impl(context: behave.runner.Context, cliente: str, codigo: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type codigo: str
    """
    ejecutar(context, _sede(context).cancelar, cliente, codigo)


@step('"{cliente}" cambia la duración de su última reserva a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, cliente: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type minutos: int
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).cambiar_duracion, cliente, cita.codigo, minutos)


@step('la operación es aceptada')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.rechazo is None, f"Rechazada: {context.rechazo}"


@step('la operación es rechazada por "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    assert context.rechazo is not None, "La operación fue aceptada"
    assert context.rechazo == motivo, f"Motivo {context.rechazo!r} != {motivo!r}"


@step('la operación es "{resultado}"')
def step_impl(context: behave.runner.Context, resultado: str):
    """
    :type context: behave.runner.Context
    :type resultado: str
    """
    assert resultado in ("aceptada", "rechazada"), resultado
    assert (context.rechazo is None) == (resultado == "aceptada"), \
        f"Resultado real: rechazo={context.rechazo!r}"


@step('la reserva de "{cliente}" queda el "{fecha}" de "{inicio}" a "{fin}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, inicio: str, fin: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type inicio: str
    :type fin: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    assert (cita.inicio, cita.fin) == (_inicio(fecha, inicio), _inicio(fecha, fin)), \
        f"Cita en {cita.inicio} - {cita.fin}"


@step('la reserva de "{cliente}" queda en estado "{estado}"')
def step_impl(context: behave.runner.Context, cliente: str, estado: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type estado: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    assert cita.estado == estado, f"Estado {cita.estado!r} != {estado!r}"


@step('la reserva de "{cliente}" conserva su código')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    assert ultima(context, cliente).codigo == context.antes[4]


@step('la reserva de "{cliente}" no cambia')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    actual = (cita.inicio, cita.fin, cita.estado, cita.especialista, cita.codigo)
    assert actual == context.antes, f"{actual} != {context.antes}"


@step('el horario de "{especialista}" el "{fecha}" a las "{hora}" queda disponible para "{servicio}"')
def step_impl(context: behave.runner.Context, especialista: str, fecha: str, hora: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type fecha: str
    :type hora: str
    :type servicio: str
    """
    motivo = _sede(context).evaluar(especialista, servicio, _inicio(fecha, hora))
    assert motivo is None, f"No disponible: {motivo}"
