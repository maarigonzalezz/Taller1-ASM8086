; Programa para verificar sumar dos cantidades
; Estudiante: Mariana Gonzalez Sanabria

.MODEL SMALL
.STACK 100h

DATA_SEG    SEGMENT ; Inicia el segmento de datos, para almacenar mensajes estaticos y variables relacionadas a las operaciones

MSG1    DB  10,13,10,'Digite el primer numero $'
MSG2    DB  10,13,10,'Digite el segundo numero $'
MSG3    DB  10,13,10,'La suma de los numeros es $'
MSG5    DB  10,13,10,'Digite 1 para volver a sumar o 2 para salir $'
MSG6    DB  10,13,10,'Ingrese un numero valido $'

;Buffers para cada cadena
NUM1    DW  0
NUM2    DW  0
MUL_FAC DB  10


DATA_SEG    ENDS

CODE_SEG    SEGMENT
   ASSUME CS: CODE_SEG, DS:DATA_SEG
    START:  MOV AX, DATA_SEG
            MOV DS, AX 
        
    MENSAJE_INICIAL:
            ; mensaje inicial pidiendo cadena 1
            LEA DX, MSG1       ; carga la direccion del mensaje 1 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
            
            MOV NUM1, 0
            
            JMP LEER_NUM1
            
    LEER_NUM1:
            
            MOV     AH, 01h              ; funcion para leer un caracter del teclado
            INT     21h                  ; Llama a la interrupcion 21H de DOS para leer el caracter
            CMP     AL, 13               ; Verifica si es el caracter de retorno (ASCII 13)
            JZ      PEDIR_NUM2         ; Si es retorno, salta a SECOND_MSG
            CMP     AL, '0'              ; Compara con el caracter '0'
            JL      INVALID_INPUTV  ; Salta a INVALID_INPUT si es menor que '0'
            CMP     AL, '9'              ; Compara con el caracter '9'
            JG      INVALID_INPUTV  ; Salta a INVALID_INPUT si es mayor que '9'

            ; Convertir ASCII a n?mero
            SUB AL, '0'
            MOV BL, AL
            MOV BH, 0          ; BX = digito (0-9)

            ; Verificar que no exceda FFFF al multiplicar por 10
            MOV AX, [NUM1]
            CMP AX, 6553       ; 6553 * 10 = 65530 
            JA INVALID_INPUT1  ; Si ya es muy grande da error

            ; Multiplicar por 10 y sumar nuevo d?gito
            MOV DX, 10
            MUL DX             ; AX = AX * 10
            ADD AX, BX         ; AX = AX + nuevo_digito
            JC INVALID_INPUT1  ; Si hay carry u overflow
            
            MOV [NUM1], AX
            JMP LEER_NUM1    
        
    INVALID_INPUTV:
            JMP INVALID_INPUT1
    MSJ:
            JMP MENSAJE_INICIAL
            
    PEDIR_NUM2:
            LEA DX, MSG2       ; carga la direccion del mensaje 2 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
            
            MOV NUM2, 0
            
            JMP LEER_NUM2
    
    LEER_NUM2:
            MOV AH, 01h
            INT 21h
            CMP AL, 13
            JZ SUMAR_NUMS
            CMP AL, '0'
            JB INVALID_INPUT2
            CMP AL, '9'
            JA INVALID_INPUT2

            ; Convertir ASCII a n?mero
            SUB AL, '0'
            MOV BL, AL
            MOV BH, 0          ; BX = nuevo d?gito (0-9)

            ; Verificar que no exceda FFFF al multiplicar por 10
            MOV AX, [NUM2]
            CMP AX, 6553       ; 6553 * 10 = 65530 
            JA INVALID_INPUT2  ; Si ya es muy grande da error

            ; Multiplicar por 10 y sumar nuevo d?gito
            MOV DX, 10
            MUL DX             ; AX = AX * 10
            ADD AX, BX         ; AX = AX + nuevo_digito
            JC INVALID_INPUT2  ; Si hay carry u overflow
            
            MOV [NUM2], AX
            JMP LEER_NUM2      
            
    SUMAR_NUMS:
            LEA DX, MSG3       ; carga la direccion del mensaje 3 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H 
            
            MOV AX, NUM1
            MOV BX, NUM2
                        
            CALL SUMAR
            
            JMP CICLO
   
    CICLO: 
            LEA DX, MSG5       ; carga la direccion del mensaje 5 en DX
            MOV AH, 09H        ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            INT 21H            ; llama a la interrupcion 21H de DOS
                
            MOV AH, 01H        ; lee un caracter del teclado
            INT 21H            ; llama a la interrupcion 21H de DOS
            SUB AL, 30H        ; convierte el caracter ingresado por el usuario ASCII a su equivalente num?rico
                
            CMP AL, 1             ; compara el valor ingresado con 1
            JE MSJ    ; salta a MENSAJE_INICIAL si es igual a 1
            CMP AL, 2             ; compara el valor ingresado con 2
            JE SALIR              ; salta al SALIR si es 2                
            
    
    INVALID_INPUT1:              ; Seccion para caracteres no validos
            MOV AH, 09           ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            MOV DX, OFFSET MSG6 ; Carga la direcci?n del mensaje MSG14 en DX
            INT 21H              ; Llama a la interrupcion 21H de DOS para imprimir el mensaje en pantalla
            
            JMP MENSAJE_INICIAL          ; Retornar a RESEST_STATE para regresar al bucle        
    
    INVALID_INPUT2:              ; Seccion para caracteres no validos
            MOV AH, 09           ; prepara AH para la funcion de servicio de DOS para imprimir una cadena de caracteres
            MOV DX, OFFSET MSG6 ; Carga la direcci?n del mensaje MSG14 en DX
            INT 21H              ; Llama a la interrupcion 21H de DOS para imprimir el mensaje en pantalla
            
            JMP PEDIR_NUM2          ; Retornar a RESEST_STATE para regresar al bucle
            
    SUMAR PROC
            ; AX = n?mero (0-65535)
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            
            ADD AX, BX             ; sumar num1 + num2
                        
            MOV CX, 0              ; Contador de digitos
            MOV BX, 10             ; Divisor base 10

            ; Caso especial para 0
            CMP AX, 0
            JNE CONVERTIR_DIGITOS
            MOV DL, '0'
            MOV AH, 02h
            INT 21h
            JMP FIN_MOSTRAR

        CONVERTIR_DIGITOS:
            ; Convertir n?mero a d?gitos ASCII (en pila)
            MOV DX, 0              ; Limpiar DX para divisi?n
            DIV BX                 ; AX = cociente, DX = residuo
            ADD DL, '0'            ; Convertir residuo a ASCII
            PUSH DX                ; Guardar d?gito en pila
            INC CX                 ; Incrementar contador de d?gitos
            
            CMP AX, 0              ; verificar si el cociente es 0
            JNE CONVERTIR_DIGITOS  ; Si no, continuar

        IMPRIMIR_DIGITOS:
            ; Sacar digitos de la pila e imprimirlos
            POP DX                 ; Obtener d?gito
            MOV AH, 02h            ; Funcion mostrar caracter
            INT 21h
            LOOP IMPRIMIR_DIGITOS

        FIN_MOSTRAR:
            POP DX
            POP CX
            POP BX
            POP AX
            RET
    SUMAR ENDP
    
    SALIR:
            MOV    AH,4CH
            MOV    AL,0
            INT    21H  
            
CODE_SEG    ENDS
    END START  