---
name: feedback-tokens
description: "Ritmo de uso del límite: repartir el saldo en la ventana hasta el reinicio, aprovecharlo casi entero, sin quemarlo antes"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-12-10T03:07:29.588Z
---

Cambió con el tiempo:
- 2026-11-17: el autor estaba al límite y pidió cuidar mucho los tokens (un agente a la vez, informes cortos).
- 2026-12-10 (tarde): con 22 % restante y reinicio en ~3 h, pidió ir a fondo hasta el reinicio, paralelizar al máximo (8 agentes) y medir el uso después.
- 2026-12-10: con 33 % usado y reinicio en 24 h, pidió **aprovechar casi todo el saldo y que dure las 24 h**, paralelizando pero cuidando la PC.

**Why:** el límite se renueva; lo que no se usa se pierde, pero quedarse sin saldo a mitad de la ventana deja el trabajo parado y sin informe.

**How to apply:**
- Preguntar o deducir el saldo y la hora de reinicio; repartir el gasto parejo en la ventana. Por ejemplo, 67 % en 24 h son unos 2,8 % por hora.
- Tener siempre una cola de trabajo lista y 3–4 agentes corriendo, respetando la RAM ([[feedback-memoria-generacion]], [[feedback-cerrar-instancias]]).
- Pedidos acotados e informes cortos; leer salidas con tail/grep.
- Torneos solo al cerrar un hito ([[feedback-torneos]]).
- Ante un aviso de límite, frenar los agentes y dejar el estado anotado en proceso/.
