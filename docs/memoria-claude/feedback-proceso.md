---
name: feedback-proceso
description: "Documentar en proceso/ en CADA commit, no al final; el autor lo reclamó cuatro veces"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-14T13:16:14.564Z
---

El autor pidió documentar el desarrollo paso a paso en `proceso/`, ordenado en carpetas por etapa, con capturas, videos y resultados de pruebas. Cada push actualiza la etapa en curso y el índice `proceso/README.md`. Cuando cambia el tipo de trabajo, se abre una carpeta nueva.

**Why:** lo reclamó cuatro veces (2026-11-13 y 2026-11-14). La última vez dijo: "Ive had to tell you this documenting stuff several times and you always do it wrong." Las fallas que se repitieron:
- todo se acumulaba en una sola carpeta;
- se avanzó horas sin escribir ni subir nada;
- `docs/09-estado.md` quedó desactualizado;
- un commit describió un cambio que no se había aplicado.

**How to apply (regla dura):**
- **Ningún commit sin su entrada en `proceso/`.** Cada commit que cambia código o datos suma en el mismo commit un paso al README de su etapa: qué se hizo, por qué, el resultado medido o la captura, y los tropiezos.
- **Al abrir una etapa** se crean su carpeta con README y su fila en el índice antes de empezar a trabajar. Al cerrarla se marca "Hecho" con fecha y hora.
- **`docs/09-estado.md`** se actualiza cada vez que cambia el estado de algo de la hoja de ruta.
- **Antes de commitear**, verificar con una lectura que los valores y archivos que describe el mensaje existen de verdad.
- **Al integrar el trabajo de agentes**, su `.md` de proceso entra en el mismo commit de la fusión.

Ver también [[user-perfil]] y [[feedback-observaciones]].
