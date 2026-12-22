FUNCTION_BLOCK FB_CONVEYOR
(*
=====================================================================
DESCRIPCIÓN: Control de transportador (Básico + Intermedio + Avanzado)
=====================================================================
*)

VAR_INPUT
    {region "BÁSICO"}
    I_XENABLE : BOOL ; // HABILITACIÓN DE LA CINTA
    I_XRUN : BOOL ; // EN MARCHA
    I_XFOTO_STP : BOOL ; // FOTOCÉLULA
    I_XRDY_SND : BOOL ; // LISTO PARA ENVIAR
    I_XRDY_RCV : BOOL ; // LISTO PARA RECIBIR
    {endregion}

    {region "INTERMEDIO"}
    I_XRESET : BOOL ; // RESET MANUAL DE FALLO
    I_XMOTOR_FAULT : BOOL ; // SEÑAL DE FALLO DEL MOTOR
    {endregion}

    {region "AVANZADO"}
    I_XEMERGENCY : BOOL ; // PARO DE EMERGENCIA (TRUE = OK)
    I_XAUTO : BOOL ; // A(AUTOMÁTICO)/ M(MANUAL)
    ST_CONFIG : ST_Config ; // ESTRUCTURA DE CONFIGURACIÓN
    ST_MANUAL : ST_Manual ; // ESTRUCTURA DE CONTROL MANUAL
    {endregion}
END_VAR

VAR_OUTPUT
    {region "BÁSICO"}
    O_ENGNE : BOOL ; // MOTOR CINTAS ON/OFF
    O_XRDY_SND : BOOL ; // LISTO PARA ENVIAR
    O_XRDY_RCV : BOOL ; // LISTO PARA RECIBIR
    {endregion}

    {region "INTERMEDIO / AVANZADO"}
    O_XFAULT : BOOL ; // INDICADOR DE FALLO ACTIVO
    O_RSPEED : REAL ; // VALOR VELOCIDAD SALIDA (RPM)
    ST_STATUS : ST_Status ; // ESTRUCTURA DE ESTADO PARA SCADA
    {endregion}
END_VAR

VAR_IN_OUT
    ST_INT : E_CONVEYORSTATE ; // ESTADO DE LA CINTA
END_VAR

VAR
    {region "BÁSICO / INTERMEDIO"}
    F_STOP : F_TRIG ; // DETECTA BAJADA DE FOTOCÉLULA
    S_RTDEBOUNCE : TON ; // ANTIRREBOTE DE LA FOTOCÉLULA
    S_RTFAULT : R_TRIG ; // FLANCO PARA EL RESET
    {endregion}

    {region "AVANZADO"}
    S_RTJAM : TON ; // TEMPORIZAR FALLO
    IS_XJAM : BOOL ; // ¿HAY ATASCO?
    {endregion}
END_VAR
