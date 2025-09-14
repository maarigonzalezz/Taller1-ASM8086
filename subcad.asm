; Programa para verificar si una cade
; Estudiante: Mariana Gonzalez Sanabria

.MODEL SMALL
.STACK 100h

DATA_SEG    SEGMENT ; Inicia el segmento de datos, para almacenar mensajes estaticos y variables relacionadas a las operaciones

MSG1    DB  10,13,10,'Escriba su primer cadena $'
MSG2    DB  10,13,10,'Escriba su segunda cadena $'
MSG3    DB  10,13,10,'VERDADERO $'
MSG4    DB  10,13,10,'FALSO $'
MSG5    DB  10,13,10,'Digite 1 para volver a verificar cadenas o 2 para salir $'

;Buffers para cada cadena
CADENA1 DB 20,0,20 DUP(0)
CADENA2 DB 20,0,20 DUP(0)
CADENAS_ARR DB 2 DUP (20 DUP(0))
MAYOR DB 0
MENOR DB 0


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
            
            JMP COMP_TAMANO    ; Salta a hacer comparacion
            
    COMP_TAMANO:
            MOV CH, CADENA1 + 1   ;conseguimos el tama?o de la cadena1
            MOV CL, CADENA2 + 1   ;conseguimos el tama?o de la cadena2
            
            CMP CH, CL           ;comparamos a ver cual es mas grande
            JAE COMPC1           ; si c1 es igual o mas grande llamamos a compc1
            JB COMPC2            ; si c2 es mas grande llamamos a compc2

    ;guarda en el array c1 primero        
    COMPC1:
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            LEA SI, CADENA1 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA1 + 1      ;Cuenta cuantos carracteres hay
            MOV MAYOR, CL
            MOV CH, 0                ; Se mueve a CH 0 para utilizar correvtamente CX
            
            CALL GUARDAR             ; guarda en el array cadena 1
            
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            ADD DI, 20
            LEA SI, CADENA2 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA2 + 1      ;Cuenta cuantos carracteres hay
            MOV MENOR, CL            ; Guardamos el tama?o de la cadena menor
            MOV CH, 0
            
            CALL GUARDAR             ; guarda en el array la cadena 2
            
            CALL COMPARACION
            
            JMP CICLO

    ;guarda en el array c2 primero                    
    COMPC2:
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            LEA SI, CADENA2 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA2 + 1      ;Cuenta cuantos carracteres hay
            MOV MAYOR, CL            ;guardamos el tama?o de la cadena mayor
            MOV CH, 0                ; Se mueve a CH 0 para utilizar correvtamente CX
            
            CALL GUARDAR             ; guarda en el array cadena 2
            
            LEA DI, CADENAS_ARR      ;Se mueve a DI la direccion de memoria 0 del array
            ADD DI, 20
            LEA SI, CADENA1 + 2      ;Salta los bytes de control del buffer
            MOV CL, CADENA1 + 1      ;Cuenta cuantos carracteres hay
            MOV MENOR, CL            ; Guardamos el tama?o de la cadena menor
            MOV CH, 0
            
            CALL GUARDAR             ; guarda en el array la cadena 1
            
            CALL COMPARACION
            
            JMP CICLO
    
    CICLO:
            CALL LIMPIAR             ; limpia los buffers para evitar mal manejo
            
            LEA DX, MSG5       ; carga la direccion del mensaje 5 en DX
            MOV AH, 09H        ; prepara AH para la funci?n de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
                
            MOV AH, 01H        ; lee un caracter del teclado
            INT 21H            ; llama a la interrupcion 21H de DOS
            SUB AL, 30H        ; convierte el caracter ingresado por el usuario ASCII a su equivalente num?rico
                
            CMP AL, 1             ; compara el valor ingresado con 1
            JE MSGI    ; salta a MENSAJE_INICIAL si es igual a 1
            CMP AL, 2             ; compara el valor ingresado con 2
            JE SALIR              ; salta al SALIR si es 2        
        
        MSGI:
            JMP MENSAJE_INICIAL
            
            
        SALIR:
            JMP SALIRP
            
    COMPARACION PROC
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH SI
            PUSH DI
            
            ; DI = cadena grande (bloque 0)
            ; SI = cadena peque?a (bloque 20)
            LEA DI, CADENAS_ARR
            LEA SI, CADENAS_ARR + 20
            
            ; Obtener longitudes
            MOV CL, MAYOR      ; Longitud cadena grande
            MOV CH, MENOR      ; Longitud cadena peque?a
            MOV DH, 0          ; Contador de coincidencias

        COMPARAR_SUBSTRING:
            ; Verificar si queda espacio suficiente
            MOV AL, CL         ; Caracteres restantes en grande
            CMP AL, CH         ; Comparar con longitud de peque?a
            JB FALSO           ; Si no hay espacio, falso
            
            ; Comparar substring
            PUSH DI            ; Guardar posicion inicial
            PUSH SI
            MOV DL, CH         ; DL = longitud a comparar
            
        COMPARAR_CARACTERES:
            MOV AL, [DI]
            MOV BL, [SI]
            CMP AL, BL
            JNE NO_COINCIDEN   ; Si no coinciden, saltar
            
            INC DI
            INC SI
            DEC DL
            JNZ COMPARAR_CARACTERES
            
            ; Si lleg? aqu?, encontr? substring
            POP SI
            POP DI
            JMP VERDADERO

        NO_COINCIDEN:
            POP SI
            POP DI
            INC DI             ; Siguiente posici?n en cadena grande
            DEC CL             ; Decrementar contador grande
            JNZ COMPARAR_SUBSTRING
            
            ; Si termin? y no encontr?
            JMP FALSO

        VERDADERO:
            LEA DX, MSG3
            MOV AH, 09h
            INT 21h
            JMP FIN_COMP

        FALSO:
            LEA DX, MSG4
            MOV AH, 09h
            INT 21h

        FIN_COMP:
            POP DI
            POP SI
            POP DX
            POP CX
            POP BX
            POP AX
            RET
        COMPARACION ENDP
            
            
            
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
        
    SALIRP:
            MOV    AH,4CH
            MOV    AL,0
            INT    21H
            
CODE_SEG    ENDS
    END START  
