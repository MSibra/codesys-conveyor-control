# Control de tres transportadores

**Structured Text · IEC 61131-3 · CODESYS** · Manuel Sieira Bravo

Three linked conveyor sections exchange ready-to-send and ready-to-receive signals. The offline checks read the transition rules directly from the Structured Text listing.

## Cómo se transfiere una pieza

La práctica personal modela tres tramos con una instancia de [FB_CONVEYOR](st/FB_CONVEYOR_cuerpo.st) por cinta. [PLC_PRG](st/PLC_PRG_cuerpo.st) los recorre de izquierda a derecha. En cada ciclo, la cinta intermedia puede leer el envío que acaba de actualizar la primera y el permiso de recepción que dejó la tercera en el ciclo anterior.

```mermaid
flowchart TD
    A["FREE · libre"] -->|Oferta de entrada| B["RECV · recibe"]
    B -->|Cesa la oferta| C["BUSY · transporta"]
    C -->|Fotocélula estable| D["SEND · espera permiso"]
    D -->|Destino listo| E["XFER · transfiere"]
    E -->|Flanco de bajada| A
    C -->|Tiempo agotado| F["ERROR · fallo"]
    D -->|Tiempo agotado| F
```

El temporizador de atasco acumula tiempo tanto en BUSY como en SEND. Una pieza que circula durante cuatro segundos y espera dos más puede superar el límite configurado de cinco segundos. El diagrama se centra en la transferencia automática y ese caso de fallo.

## Revisar la simulación

```bash
python tests/secuencia.py
```

Con Python 3.10+ se comprueban cuatro aspectos del listado. La prueba extrae las cinco transiciones automáticas, reproduce el recorrido y las esperas, revisa el cableado de vecinos en el bucle y contrasta el identificador de ERROR. Los valores de flanco y temporización se suministran como entradas de prueba.

| Archivo | Qué revisar |
|---|---|
| [Declaración del bloque](st/FB_CONVEYOR_declaracion.st) | Entradas, salidas, estado compartido y temporizadores. |
| [Configuración del programa](st/PLC_PRG_declaracion.st) | Tres instancias, parámetros y señales simuladas. |
| [Enumeración](st/E_CONVEYORSTATE.st) | Cinco estados normales y ERROR con valor 5, aunque el comentario del bloque dice 6. |
| [Diagnóstico](st/ST_STATUS.st) | Estado, fallo, velocidad y tiempo de atasco. |

**Alcance.** Estos nueve archivos son transcripciones de una exportación de CODESYS. No se incluye un proyecto binario importable. En el listado se asigna `.CLK` a los bloques de flanco, pero faltan las llamadas cíclicas que actualizan `.Q`. Quedan por validar la salida de XFER, el rearme y las unidades de velocidad, indicadas como Hz y rpm en distintos comentarios. Las pruebas estáticas no ejecutan el PLC. Uso exclusivo para estudio y simulación.

---

La documentación y las pruebas de escritorio se prepararon con ayuda de IA para esta edición del portafolio. El historial Git refleja la preparación de la muestra.
