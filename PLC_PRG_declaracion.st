PROGRAM PLC_PRG //PROGRAMA PRINCIPAL DE LAS CINTAS

VAR
    I : INT ; // Índice para el bucle FOR

    // --- INSTANCIAS Y ESTADOS ---
    FBCINTA : ARRAY [ 1 .. 3 ] OF FB_CONVEYOR ;
    STCINTA : ARRAY [ 1 .. 3 ] OF E_CONVEYORSTATE := [ E_CONVEYORSTATE.FREE , E_CONVEYORSTATE.FREE , E_CONVEYORSTATE.FREE ] ;

    // --- ESTRUCTURAS (AVANZADO) ---
    CFG_CONV : ARRAY [ 1 .. 3 ] OF ST_CONFIG := [
    ( TJAMTIME := T#5S , RSPEEDNOMINAL := 50.0 ) ,
    ( TJAMTIME := T#5S , RSPEEDNOMINAL := 50.0 ) ,
    ( TJAMTIME := T#5S , RSPEEDNOMINAL := 50.0 )
    ];
    MAN_CONV : ARRAY [ 1 .. 3 ] OF ST_MANUAL ;
    STA_CONV : ARRAY [ 1 .. 3 ] OF ST_STATUS ;

    // --- CONTROLES ---
    {region "CONTROLES"}
    XENABLE : ARRAY [ 1 .. 3 ] OF BOOL := [ TRUE , TRUE , TRUE ] ;
    XRUN : ARRAY [ 1 .. 3 ] OF BOOL := [ TRUE , TRUE , TRUE ] ;
    XAUTO : ARRAY [ 1 .. 3 ] OF BOOL := [ TRUE , TRUE , TRUE ] ; // AUTO,MAN
    XRESET : BOOL ;
    XEMERG : BOOL := TRUE ;
    XFOTO : ARRAY [ 1 .. 3 ] OF BOOL ;
    XFAULT : ARRAY [ 1 .. 3 ] OF BOOL ; // Fallo del motor simulado
    {endregion}

    // --- HANDSHAKE Y SALIDAS ---
    {region "SALIDAS SIMULADAS"}
    XRDYSND : ARRAY [ 1 .. 3 ] OF BOOL ; // Salida del FB (Listo para enviar)
    XRDYRCV : ARRAY [ 1 .. 3 ] OF BOOL ; // Salida del FB (Listo para recibir)

    QMOTOR : ARRAY [ 1 .. 3 ] OF BOOL ;
    QSPEED : ARRAY [ 1 .. 3 ] OF REAL ;
    {endregion}

    // --- VARIABLES TEMPORALES PARA EL CABLEADO DEL BUCLE FOR ---
    I_RDYSND_TEMP : BOOL ;
    I_RDYRCV_TEMP : BOOL ;

    // --- SIMULADOR EXTERNO ---
    XSIMULADORPIEZAENTRADA : BOOL := FALSE ;

END_VAR
