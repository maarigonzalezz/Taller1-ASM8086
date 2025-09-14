; Programa para verificar si dos cadenas son iguales
; Estudiante: Mariana Gonzalez Sanabria

.MODEL SMALL
.STACK 100h

DATA_SEG    SEGMENT ; Inicia el segmento de datos, para almacenar mensajes estaticos y variables relacionadas a las operaciones

MSG1    DB  10,13,10,'Escriba su primer cadena $'
MSG2    DB  10,13,10,'Escriba su segunda cadena $'
MSG3    DB  10,13,10,'Las cadenas son iguales. $'
MSG4    DB  10,13,10,'Las cadenas son diferentes. $'
MSG5    DB  10,13,10,'Digite 1 para volver a verificar cadenas o 2 para salir $'

;Buffers para cada cadena
CADENA1 DB 20,0,20 DUP(0)
CADENA2 DB 20,0,20 DUP(0)
CADENAS_ARR DB 2 DUP (20 DUP(0))

DATA_SEG    ENDS

CODE_SEG    SEGMENT
   ASSUME CS: CODE_SEG, DS:DATA_SEG
    START:  MOV     AX, DATA_SEG
            MOV     DS, AX
    
    MENSAJE_INICIAL:
            
            ; mensaje inicial pidiendo cadena 1
            LEA DX, MSG1       ; carga la direccion del mensaje 1 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
            
            LEA DX, CADENA1    ; leer cadena (buffer estilo 0Ah)
            MOV AH, 0Ah
            INT 21H
            
            ;mensaje para pedir cadena 2
            LEA DX, MSG2       ; carga la direccion del mensaje 2 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
            
            LEA DX, CADENA2    ; leer cadena (buffer estilo 0Ah)
            MOV AH, 0Ah
            INT 21H
            
            JMP COMPARACION    ; Salta a hacer comparaci?n
        
        
    COMPARACION:
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            LEA SI, CADENA1 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA1 + 1      ;Cuenta cuantos carracteres hay
            MOV CH, 0                ; Se mueve a CH 0 para utilizar correvtamente CX
            MOV BX, CX
            
            CALL GUARDAR             ; guarda en el array cadena 1
            
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            ADD DI, 20
            LEA SI, CADENA2 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA2 + 1      ;Cuenta cuantos carracteres hay
            MOV CH, 0
            
            CMP BX, CX               ; compara los tama?os de las dos cadenas
            JNE DIFERENTES           ; si son de tama?os diferentes, automaticamente son distintas
            
            CALL GUARDAR             ; guarda en el array la cadena 2

            LEA DI, CADENAS_ARR      ; guarda en di la memoria del inicio del array
            MOV CX, BX               ; se mueve a cx el valor de bx para usarlo como contador del loop
            
        COMP_LOOP:
            MOV AL, [DI]             ; mueve a al el valor que hay en di, que es de la primera cadena
            MOV BL, [DI + 20]        ; mueve a bl el valor que hay en di + 20, que corresponde al valor de la cadena 2
            CMP AL, BL               ; compara si son iguales
            JNE DIFERENTES           ; si son diferentes sale del loop
            INC DI                   ; si no se incrementa di para pasar al siguiente valor
            LOOP COMP_LOOP           ; se repite el loop
            
        IGUALES:
            LEA DX, MSG3             ; si las cadenas son iguales, se pasa a esta parte del codigo
            MOV AH, 09H              ; se imprime el mensaje de que son iguales
            INT 21H
            
            JMP CICLO                ; salta a ciclo
        
            
        DIFERENTES:
            LEA DX, MSG4             ; si son diferentes muestra mensaje 
            MOV AH, 09H
            INT 21H
            
            JMP CICLO                ; salta a ciclo
            
        CICLO:
            CALL LIMPIAR             ; limpia los buffers para evitar mal manejo
            
            LEA DX, MSG5       ; carga la direccion del mensaje 5 en DX
            MOV AH, 09H        ; prepara AH para la funci?n de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
                
            MOV AH, 01H        ; lee un caracter del teclado
            INT 21H            ; llama a la interrupcion 21H de DOS
            SUB AL, 30H        ; convierte el caracter ingresado por el usuario ASCII a su equivalente num?rico
                
            CMP AL, 1             ; compara el valor ingresado con 1
            JE MENSAJE_INICIAL    ; salta a MENSAJE_INICIAL si es igual a 1
            CMP AL, 2             ; compara el valor ingresado con 2
            JE SALIR              ; salta al SALIR si es 2
            
        GUARDAR PROC
            PUSH DI
            PUSH SI
            PUSH AX
            PUSH CX
            
            COPIAR:
            MOV AL, [SI]        ;Movemos a AL el primer valor de la cadena
            MOV [DI], AL        ;Este valor se guarda en la posicion del arr por medio de dx
            INC SI              ;Incrementamos SI y DI para que vayan al sig byte
            INC DI
            LOOP COPIAR         ;Salta el loop
            
            MOV BYTE PTR [DI], '$' ;ayuda a evitar mal manejo de memoria
            
            POP DI
            POP SI
            POP AX
            POP CX
            RET
        GUARDAR ENDP
        
        LIMPIAR PROC
            PUSH DI
            PUSH SI
            PUSH AX
            PUSH CX
            
            LEA DI, CADENA1    ; DI apunta al buffer
            MOV byte ptr [DI], 20    ; Tamano maximo (20)
            MOV byte ptr [DI+1], 0   ; Caracteres usados (0)
            ADD DI, 2           ; Apuntar al area de datos
            
            ; Limpiar los 20 bytes de datos (llenar con 0's)
            MOV CX, 20          ; 20 bytes a limpiar
            MOV AL, 0           ; Valor para limpiar (0)
            REP STOSB           ; Llenar con ceros
            
            LEA DI, CADENA2    ; DI apunta al buffer
            MOV byte ptr [DI], 20    ; Tamano maximo (20)
            MOV byte ptr [DI+1], 0   ; Caracteres usados (0)
            ADD DI, 2           ; Apuntar al area de datos
            
            ; Limpiar los 20 bytes de datos (llenar con 0's)
            MOV CX, 20          ; 20 bytes a limpiar
            MOV AL, 0           ; Valor para limpiar (0)
            REP STOSB           ; Llenar con ceros
             
            POP DI
            POP SI
            POP AX
            POP CX
            RET
        LIMPIAR ENDP
        
        SALIR:
            MOV    AH,4CH
            MOV    AL,0
            INT    21H        
            
CODE_SEG    ENDS
    END START  
