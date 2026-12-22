(*
=====================================================================
BLOQUE DE FUNCIÓN: FB_CONVEYOR
DESCRIPCIÓN: Control de un transportador de rodillos industrial.
=====================================================================

Este bloque integra los tres niveles de dificultad solicitados,
estructurados de forma modular:

[NIVEL BÁSICO] - Máquina de 5 estados y Handshake:
El transportador gestiona la recepción, transporte y entrega de
piezas comunicándose con las cintas anterior y siguiente.
- FREE : Cinta vacía. Esperando pieza de la cinta anterior.
- RECV : Recibiendo pieza. El motor se enciende.
- BUSY : Transportando pieza hacia la fotocélula de salida.
- SEND : Pieza retenida en la fotocélula. Motor parado.
Se activa "Listo para enviar" a la cinta siguiente.
- XFER : Transferencia en curso hacia la cinta siguiente. Motor ON.

[NIVEL INTERMEDIO] - Gestión de Fallos y Reset:
- Incluye una lógica de enclavamiento (Latch) de seguridad.
- Si hay un fallo de motor (I_XMOTOR_FAULT), falta de emergencia
(I_XEMERGENCY) o un atasco, el sistema pasa al estado ERROR (6)
y apaga todas las salidas inmediatamente.
- El sistema NO se reanuda automáticamente al desaparecer el fallo;
requiere un flanco de subida en el Reset (I_XRESET).

[NIVEL AVANZADO] - Modos de Operación, Atascos y Velocidad:
- Selector Auto/Manual (I_XAUTO): En Auto ejecuta la secuencia de
estados. En Manual permite control por botones (JOG) desde ST_MANUAL.
- Detección de Atascos (Jam Timeout): Un temporizador (S_RTJAM)
monitoriza el tiempo máximo que la pieza puede estar en BUSY o SEND
(configurable en ST_CONFIG.TJAMTIME). Si se excede, genera un ERROR.
- Control de Velocidad: Salida analógica O_RSPEED. En modo Auto
aplica la velocidad nominal (ST_CONFIG), en Manual aplica 25.0 (Jog).
- Diagnóstico SCADA: Vuelca el estado actual, velocidad y tiempo de
atasco a la estructura ST_STATUS.

SEGURIDAD ADICIONAL:
- Si falta habilitación (I_XENABLE) o marcha (I_XRUN), o si el sistema
entra en ERROR, las salidas de comunicación (O_XRDY_SND, O_XRDY_RCV)
se fuerzan a FALSE para evitar colisiones con las cintas vecinas.
=====================================================================
*)

// =====================================================================
// 1. FLANCOS Y TEMPORIZADORES
// =====================================================================
S_RTFAULT.CLK := I_XRESET ;
F_STOP.CLK := I_XFOTO_STP ;

S_RTDEBOUNCE ( IN := I_XFOTO_STP , PT := T#50MS ) ;

IS_XJAM := ( ST_INT = E_CONVEYORSTATE.BUSY ) OR ( ST_INT = E_CONVEYORSTATE.SEND ) ;
S_RTJAM ( IN := IS_XJAM , PT := ST_CONFIG.TJAMTIME ) ;

// =====================================================================
// 2. GESTIÓN DE ALARMAS Y SEGURIDAD (INTERMEDIO / AVANZADO)
// =====================================================================
{region "ALARMA ON/OFF"}
IF I_XMOTOR_FAULT OR NOT I_XEMERGENCY OR S_RTJAM.Q THEN
    O_XFAULT := TRUE ;
    ST_INT := E_CONVEYORSTATE.ERROR ;
END_IF
{endregion}

{region "ACCIÓN RESET"}
IF O_XFAULT AND S_RTFAULT.Q AND NOT I_XMOTOR_FAULT
    AND I_XEMERGENCY AND ( ST_INT = E_CONVEYORSTATE.ERROR ) THEN

    O_XFAULT := FALSE ;
    ST_INT := E_CONVEYORSTATE.FREE ;
END_IF
{endregion}

// =====================================================================
// 3. SEGURIDAD Y LÓGICA BÁSICA
// =====================================================================
{region "SEGURIDAD Y LÓGICA BÁSICA"}
IF NOT O_XFAULT AND ST_INT <> E_CONVEYORSTATE.ERROR THEN

    {region "HABILITADO"}
    IF I_XENABLE AND I_XRUN THEN

        IF I_XAUTO THEN
            {region "MÁQUINA DE ESTADOS BÁSICO"}
            CASE ST_INT OF
                E_CONVEYORSTATE.FREE :
                IF I_XRDY_SND THEN ST_INT := E_CONVEYORSTATE.RECV ; END_IF
                E_CONVEYORSTATE.RECV :
                IF NOT I_XRDY_SND THEN ST_INT := E_CONVEYORSTATE.BUSY ; END_IF
                E_CONVEYORSTATE.BUSY :
                IF S_RTDEBOUNCE.Q THEN ST_INT := E_CONVEYORSTATE.SEND ; END_IF
                E_CONVEYORSTATE.SEND :
                IF I_XRDY_RCV THEN ST_INT := E_CONVEYORSTATE.XFER ; END_IF
                E_CONVEYORSTATE.XFER :
                IF F_STOP.Q THEN ST_INT := E_CONVEYORSTATE.FREE ; END_IF
            END_CASE
            {endregion}
        ELSE
            {region "MANUAL"}
            IF ST_MANUAL.XJOGFORWARD THEN
                ST_INT := E_CONVEYORSTATE.XFER ;
            ELSIF ST_MANUAL.XJOGREVERSE THEN
                ST_INT := E_CONVEYORSTATE.RECV ;
            ELSE
                ST_INT := E_CONVEYORSTATE.FREE ;
            END_IF
            {endregion}
        END_IF

    ELSE
        ST_INT := E_CONVEYORSTATE.FREE ;
    END_IF
    {endregion}

    {region "ACTIVACIÓN DEL MOTOR Y VELOCIDAD"}
    IF ( I_XENABLE AND I_XRUN ) THEN
        CASE ST_INT OF
            E_CONVEYORSTATE.RECV , E_CONVEYORSTATE.BUSY , E_CONVEYORSTATE.XFER :
            O_ENGNE := TRUE ;
            IF I_XAUTO THEN
                O_RSPEED := ST_CONFIG.RSPEEDNOMINAL ;
            ELSE
                O_RSPEED := 25.0 ;
            END_IF
        ELSE
            O_ENGNE := FALSE ;
            O_RSPEED := 0.0 ;
        END_CASE
    ELSE
        O_ENGNE := FALSE ;
        O_RSPEED := 0.0 ;
    END_IF
    {endregion}

    {region "PARA RECIBIR"}
    CASE ST_INT OF
        E_CONVEYORSTATE.RECV : O_XRDY_RCV := TRUE ;
    ELSE O_XRDY_RCV := FALSE ;
END_CASE
{endregion}

{region "PARA ENVIAR"}
CASE ST_INT OF
    E_CONVEYORSTATE.SEND , E_CONVEYORSTATE.XFER : O_XRDY_SND := TRUE ;
ELSE O_XRDY_SND := FALSE ;
END_CASE
{endregion}

ELSE
    {region "HAY FALLO"}
    O_ENGNE := FALSE ;
    O_RSPEED := 0.0 ;
    O_XRDY_SND := FALSE ;
    O_XRDY_RCV := FALSE ;
    {endregion}
END_IF
{endregion}

// =====================================================================
// 4. ACTUALIZAR SCADA
// =====================================================================
{region "ACTUALIZAR SCADA"}
ST_STATUS.XFAULT := ( ST_INT = E_CONVEYORSTATE.ERROR ) ;
ST_STATUS.ESTATE := ST_INT ;
ST_STATUS.RCURRENTSPEED := O_RSPEED ;
ST_STATUS.TJAMTIMER := S_RTJAM.ET ;
{endregion}
