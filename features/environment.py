import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
if str(RAIZ) not in sys.path:
    sys.path.insert(0, str(RAIZ))


def before_scenario(context, scenario):
    context.sedes = {}
    context.consulta = None
    context.reserva = None
    context.rechazo = None
    context.ultimas = {}      # última reserva aceptada por cliente
    context.mis_citas = None
    context.mensaje = None
    context.resultado = None
    context.rol = "cliente"
    context.personal = "personal"
    context.cadena = None
