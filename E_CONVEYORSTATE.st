{attribute 'qualified_only'}
TYPE E_CONVEYORSTATE :
(
FREE := 0 , // Libre
BUSY := 1 , // Ocupado
XFER := 2 , // Transferencia en curso
RECV := 3 , // Recibiendo
SEND := 4 , // Enviando
//-------------------------
ERROR := 5 // Error
);
END_TYPE
