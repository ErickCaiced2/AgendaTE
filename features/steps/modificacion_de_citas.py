import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, ultima, instantanea


@step('que se canceló la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = ultima(context, cliente)
    _sede(context).cancelar(cita.codigo, context.personal)
    assert cita.estado == "cancelada"


@step('que se reprogramó la cita de "{cliente}" para el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type hora: str
    """
    cita = ultima(context, cliente)
    _sede(context).reprogramar(cita.codigo, _inicio(fecha, hora), context.personal)
    assert cita.inicio == _inicio(fecha, hora)


@step('que se reasignó la cita de "{cliente}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, cliente: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type nuevo: str
    """
    cita = ultima(context, cliente)
    _sede(context).reasignar(cita.codigo, nuevo, context.personal)
    assert cita.especialista == nuevo


@step('reprogramo la cita de "{cliente}" para el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, cliente: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type fecha: str
    :type hora: str
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).reprogramar, cita.codigo, _inicio(fecha, hora), context.personal)


@step('cancelo la cita de "{cliente}" a pedido del {origen}')
def step_impl(context: behave.runner.Context, cliente: str, origen: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type origen: str
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).cancelar, cita.codigo, context.personal, origen)


@step('cancelo la cita con código "{codigo}"')
def step_impl(context: behave.runner.Context, codigo: str):
    """
    :type context: behave.runner.Context
    :type codigo: str
    """
    ejecutar(context, _sede(context).cancelar, codigo, context.personal)


@step('cambio la duración de la cita de "{cliente}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, cliente: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type minutos: int
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).cambiar_duracion, cita.codigo, minutos, context.personal)


@step('cambio la duración de la cita con código "{codigo}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, codigo: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type codigo: str
    :type minutos: int
    """
    ejecutar(context, _sede(context).cambiar_duracion, codigo, minutos, context.personal)


@step('reasigno la cita de "{cliente}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, cliente: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type nuevo: str
    """
    cita = ultima(context, cliente)
    instantanea(context, cita)
    ejecutar(context, _sede(context).reasignar, cita.codigo, nuevo, context.personal)


@step('reasigno la cita con código "{codigo}" a "{nuevo}"')
def step_impl(context: behave.runner.Context, codigo: str, nuevo: str):
    """
    :type context: behave.runner.Context
    :type codigo: str
    :type nuevo: str
    """
    ejecutar(context, _sede(context).reasignar, codigo, nuevo, context.personal)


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


@step('la cita de "{cliente}" queda el "{fecha}" de "{inicio}" a "{fin}"')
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


@step('la cita de "{cliente}" queda en estado "{estado}"')
def step_impl(context: behave.runner.Context, cliente: str, estado: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type estado: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    assert cita.estado == estado, f"Estado {cita.estado!r} != {estado!r}"


@step('la cita de "{cliente}" queda asignada a "{especialista}"')
def step_impl(context: behave.runner.Context, cliente: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type especialista: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    assert cita.especialista == especialista, f"Asignada a {cita.especialista!r}"


@step('la cita de "{cliente}" conserva su código')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    assert ultima(context, cliente).codigo == context.antes[4]


@step('la cita de "{cliente}" no cambia')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = _sede(context).buscar_por_codigo(ultima(context, cliente).codigo)
    actual = (cita.inicio, cita.fin, cita.estado, cita.especialista, cita.codigo)
    assert actual == context.antes, f"{actual} != {context.antes}"
    assert cita.modificado_por == "", f"Modificada por {cita.modificado_por!r}"


@step('la cita de "{cliente}" figura modificada por "{personal}"')
def step_impl(context: behave.runner.Context, cliente: str, personal: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    :type personal: str
    """
    cita = ultima(context, cliente)
    comprobante = _sede(context).comprobante(cita)
    assert comprobante["modificado por"] == personal, comprobante["modificado por"]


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


@step('que el salón canceló la cita de "{cliente}"')
def step_impl(context: behave.runner.Context, cliente: str):
    """
    :type context: behave.runner.Context
    :type cliente: str
    """
    cita = ultima(context, cliente)
    _sede(context).cancelar(cita.codigo, context.personal, "salón")
    assert cita.estado == "cancelada" and cita.origen_cancelacion == "salón"
