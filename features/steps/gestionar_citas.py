import behave.runner
from behave import *

from datetime import date, time, timedelta

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, intentar_reserva, ultima, instantanea
from src.entidades import Alternativa, Especialista, Sede, Servicio


@step('intento consultar la disponibilidad de "{especialista}" para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    context.consulta = ejecutar(context, _sede(context).consultar, especialista, servicio, _inicio(fecha, hora))


@step('intento consultar los horarios libres de "{nombres}" para "{servicio}" el "{fecha}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    :type fecha: str
    """
    lista = [n.strip() for n in nombres.split(",")]
    context.horarios = ejecutar(context, _sede(context).horarios_libres, lista, servicio,
                                date.fromisoformat(fecha))


@step('los horarios libres de "{especialista}" son "{horas}"')
def step_impl(context: behave.runner.Context, especialista: str, horas: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type horas: str
    """
    assert context.horarios[especialista] == [h.strip() for h in horas.split(",")], \
        context.horarios[especialista]


@step('los horarios libres de "{especialista}" están vacíos')
def step_impl(context: behave.runner.Context, especialista: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    """
    assert context.horarios[especialista] == [], context.horarios[especialista]


@step('consulto los horarios libres de "{nombres}" para "{servicio}" el "{fecha}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    :type fecha: str
    """
    lista = [n.strip() for n in nombres.split(",")]
    context.horarios = ejecutar(context, _sede(context).horarios_libres, lista, servicio,
                                date.fromisoformat(fecha))


@step('los horarios libres de "{especialista}" incluyen "{incluida}" y no incluyen "{excluida}"')
def step_impl(context: behave.runner.Context, especialista: str, incluida: str, excluida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type incluida: str
    :type excluida: str
    """
    horas = context.horarios[especialista]
    assert incluida in horas and excluida not in horas, horas


@step('los horarios libres de "{especialista}" terminan en "{ultima}"')
def step_impl(context: behave.runner.Context, especialista: str, ultima: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type ultima: str
    """
    horas = context.horarios[especialista]
    assert horas and horas[-1] == ultima, horas


@step('la sede "{nombre}" con los servicios:')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = Sede(nombre)
    for fila in context.table:
        sede.agregar_servicio(Servicio(fila["servicio"], int(fila["duracion_min"])))
    context.sedes[nombre] = sede

    esperado = {f["servicio"]: int(f["duracion_min"]) for f in context.table}
    creado = {n: s.duracion_min for n, s in sede.servicios.items()}
    assert creado == esperado, f"Servicios creados {creado} != esperados {esperado}"


@step('la sede "{nombre}" tiene los especialistas:')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = _sede(context, nombre)
    for fila in context.table:
        servicios = frozenset(s.strip() for s in fila["servicios"].split(","))
        desconocidos = servicios - set(sede.servicios)
        assert not desconocidos, f"Servicios no definidos en la sede: {desconocidos}"
        sede.agregar_especialista(Especialista(
            fila["nombre"], servicios,
            time.fromisoformat(fila["entrada"]), time.fromisoformat(fila["salida"])))

    assert set(sede.especialistas) == {f["nombre"] for f in context.table}
    for fila in context.table:
        esp = sede.especialistas[fila["nombre"]]
        assert esp.servicios == frozenset(s.strip() for s in fila["servicios"].split(","))
        assert (esp.entrada, esp.salida) == (
            time.fromisoformat(fila["entrada"]), time.fromisoformat(fila["salida"]))


@step('que el "{fecha}" es día festivo en la sede "{nombre}"')
def step_impl(context: behave.runner.Context, fecha: str, nombre: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    :type nombre: str
    """
    sede = _sede(context, nombre)
    sede.agregar_festivo(date.fromisoformat(fecha))
    assert date.fromisoformat(fecha) in sede.festivos


@step('que son días festivos desde el "{desde}" hasta el "{hasta}" en la sede "{nombre}"')
def step_impl(context: behave.runner.Context, desde: str, hasta: str, nombre: str):
    """
    :type context: behave.runner.Context
    :type desde: str
    :type hasta: str
    :type nombre: str
    """
    sede = _sede(context, nombre)
    dia, fin = date.fromisoformat(desde), date.fromisoformat(hasta)
    esperados = set()
    while dia <= fin:
        sede.agregar_festivo(dia)
        esperados.add(dia)
        dia += timedelta(days=1)
    assert esperados <= sede.festivos and len(esperados) >= 1


@step('que "{especialista}" tiene una cita de "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    cliente = f"Cliente previo de {especialista}"
    sede = _sede(context)
    cita = sede.reservar(cliente, especialista, servicio, _inicio(fecha, hora))
    context.ultimas[cliente] = cita
    assert cita in sede.citas_de(especialista, date.fromisoformat(fecha)),         "La cita previa no quedó registrada en la agenda"


@step('consulto la disponibilidad de "{especialista}" para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    context.consulta = _sede(context).consultar(especialista, servicio, _inicio(fecha, hora))


@step('el horario está disponible')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.consulta.disponible, f"No disponible: {context.consulta.motivo}"
    assert context.consulta.motivo is None


@step('el horario no está disponible')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert not context.consulta.disponible, "Se esperaba que NO estuviera disponible"


@step('el motivo es "{motivo}"')
def step_impl(context: behave.runner.Context, motivo: str):
    """
    :type context: behave.runner.Context
    :type motivo: str
    """
    assert context.consulta.motivo == motivo, \
        f"Motivo {context.consulta.motivo!r} != {motivo!r}"


@step('la disponibilidad es "{resultado}" con motivo "{motivo}"')
def step_impl(context: behave.runner.Context, resultado: str, motivo: str):
    """
    :type context: behave.runner.Context
    :type resultado: str
    :type motivo: str
    """
    assert resultado in ("disponible", "no disponible"), resultado
    assert context.consulta.disponible == (resultado == "disponible"), \
        f"Resultado real: disponible={context.consulta.disponible}"
    esperado = None if motivo == "ninguno" else motivo
    assert context.consulta.motivo == esperado, \
        f"Motivo {context.consulta.motivo!r} != {esperado!r}"


@step('el sistema propone en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = [Alternativa(f["especialista"], _inicio(f["fecha"], f["hora"]))
                for f in context.table]
    assert context.consulta.alternativas == esperado, \
        f"Alternativas {context.consulta.alternativas} != {esperado}"


@step('el sistema no propone alternativas')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.consulta.alternativas == [], context.consulta.alternativas


@step('el mensaje es "{mensaje}"')
def step_impl(context: behave.runner.Context, mensaje: str):
    """
    :type context: behave.runner.Context
    :type mensaje: str
    """
    assert context.consulta.mensaje == mensaje, \
        f"Mensaje {context.consulta.mensaje!r} != {mensaje!r}"


@step('la agenda de "{especialista}" el "{fecha}" tiene {cantidad:d} cita(s)')
def step_impl(context: behave.runner.Context, especialista: str, fecha: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type fecha: str
    :type cantidad: int
    """
    citas = _sede(context).citas_de(especialista, date.fromisoformat(fecha))
    assert len(citas) == cantidad, f"Citas reales: {len(citas)}, esperadas: {cantidad}"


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
