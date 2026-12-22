// =====================================================================
// LLAMADA A LOS 3 FB EN UN ÚNICO BUCLE FOR
// =====================================================================
FOR I := 1 TO 3 DO

    // 1. Calcular el Handshake "Listo para Enviar" (SND)
    IF I = 1 THEN
        I_RDYSND_TEMP := XSIMULADORPIEZAENTRADA ; // Cinta 1 recibe del exterior
    ELSE
        I_RDYSND_TEMP := XRDYSND [ I - 1 ] ; // Las demás reciben de la anterior
    END_IF

    // 2. Calcular el Handshake "Listo para Recibir" (RCV)
    IF I = 3 THEN
        I_RDYRCV_TEMP := TRUE ; // Cinta 3 siempre tiene salida libre
    ELSE
        I_RDYRCV_TEMP := XRDYRCV [ I + 1 ] ; // Las demás reciben de la siguiente
    END_IF

    // 3. Llamada al Bloque de Función
    FBCINTA [ I ] (
    // --- ENTRADAS BÁSICAS E INTERMEDIO ---
    I_XENABLE := XENABLE [ I ] ,
    I_XRUN := XRUN [ I ] ,
    I_XRESET := XRESET ,
    I_XEMERGENCY := XEMERG ,
    I_XMOTOR_FAULT := XFAULT [ I ] ,

    // --- SENSORES Y HANDSHAKE ---
    I_XFOTO_STP := XFOTO [ I ] ,
    I_XRDY_SND := I_RDYSND_TEMP , // Usa la variable temporal calculada arriba
    I_XRDY_RCV := I_RDYRCV_TEMP , // Usa la variable temporal calculada arriba

    // --- ENTRADAS AVANZADO ---
    I_XAUTO := XAUTO [ I ] ,
    ST_CONFIG := CFG_CONV [ I ] ,
    ST_MANUAL := MAN_CONV [ I ] ,

    // --- ESTADO (IN_OUT) ---
    ST_INT := STCINTA [ I ] ,

    // --- SALIDAS ---
    O_ENGNE => QMOTOR [ I ] ,
    O_RSPEED => QSPEED [ I ] ,
    O_XRDY_SND => XRDYSND [ I ] , // Guardamos la salida para la siguiente cinta
    O_XRDY_RCV => XRDYRCV [ I ] , // Guardamos la salida para la anterior cinta

    // --- DIAGNÓSTICO AVANZADO ---
    ST_STATUS => STA_CONV [ I ]
    );

END_FOR
