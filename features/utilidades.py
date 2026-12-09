"""Funciones compartidas por los módulos de steps (behave no permite importar
un módulo de steps desde otro, por eso viven aquí)."""
from datetime import date, datetime, time

from src.entidades import OperacionRechazada, Sede

SEDE = "Centro"
DIAS_SEMANA = {"lunes": 0, "martes": 1, "miércoles": 2, "jueves": 3,
               "viernes": 4, "sábado": 5, "domingo": 6}


def inicio(fecha: str, hora: str) -> datetime:
    return datetime.combine(date.fromisoformat(fecha), time.fromisoformat(hora))


def sede(context, nombre: str = SEDE) -> Sede:
    assert nombre in context.sedes, f"La sede {nombre!r} no existe en el escenario"
    return context.sedes[nombre]


def ultima(context, cliente: str):
    assert cliente in context.ultimas, f"{cliente} no tiene reservas en el escenario"
    return context.ultimas[cliente]


def instantanea(context, cita) -> None:
    context.antes = (cita.inicio, cita.fin, cita.estado, cita.especialista, cita.codigo)


def dias(texto: str) -> frozenset:
    """'lunes a viernes' -> {0..4}; 'lunes, miércoles' -> {0, 2}."""
    texto = texto.strip().lower()
    if " a " in texto:
        desde, hasta = (DIAS_SEMANA[d.strip()] for d in texto.split(" a "))
        return frozenset(range(desde, hasta + 1))
    return frozenset(DIAS_SEMANA[d.strip()] for d in texto.split(","))


def servicios(texto: str) -> frozenset:
    return frozenset(s.strip() for s in texto.split(",") if s.strip())


def ejecutar(context, operacion, *argumentos):
    """Ejecuta una operación y deja el resultado en context.resultado / context.rechazo."""
    context.resultado = context.rechazo = None
    try:
        context.resultado = operacion(*argumentos)
    except OperacionRechazada as error:
        context.rechazo = error.motivo
    return context.resultado


def intentar_reserva(context, cliente, especialista, servicio, fecha, hora, canal="presencial"):
    context.reserva = context.rechazo = None
    try:
        context.reserva = sede(context).reservar(
            cliente, especialista, servicio, inicio(fecha, hora), canal, context.personal)
        context.ultimas[cliente] = context.reserva
    except OperacionRechazada as error:
        context.rechazo = error.motivo
