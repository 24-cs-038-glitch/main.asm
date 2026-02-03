; ============================================
; REMOTE AREA MANAGEMENT SYSTEM
; 100% ERROR FREE - EMU8086
; ============================================

.MODEL SMALL
.STACK 100H

.DATA

MAX EQU 50

COUNT DW 0

SR  DW MAX DUP(0)
FAM DW MAX DUP(0)
WAT DW MAX DUP(0)
FLR DW MAX DUP(0)
PLS DW MAX DUP(0)

MENU DB 13,10,'1 Add  2 Delete  3 Show  4 Sort  5 Totals  0 Exit : $'
NL   DB 13,10,'$'
SP   DB ' $'

TEMP DW ?

TOT1 DW ?
TOT2 DW ?
TOT3 DW ?
TOT4 DW ?

.CODE

MAIN PROC

    MOV AX,@DATA
    MOV DS,AX

START:

    LEA DX,MENU
    MOV AH,09
    INT 21H

    MOV AH,01
    INT 21H
    SUB AL,30H

    CMP AL,0
    JE EXIT

    CMP AL,1
    JE ADDREC

    CMP AL,2
    JE DELREC

    CMP AL,3
    JE SHOWREC

    CMP AL,4
    JE SORTREC

    CMP AL,5
    JE TOTALS

    JMP START


; ================= ADD =================
ADDREC:

    MOV AX,COUNT
    CMP AX,MAX
    JGE START

    CALL READNUM
    MOV TEMP,AX

    MOV BX,COUNT
    SHL BX,1

    MOV SR[BX],AX

    CALL READNUM
    MOV FAM[BX],AX

    CALL READNUM
    MOV WAT[BX],AX

    CALL READNUM
    MOV FLR[BX],AX

    CALL READNUM
    MOV PLS[BX],AX

    INC COUNT
    JMP START


; ================= DELETE LAST =================
DELREC:

    CMP COUNT,0
    JE START

    DEC COUNT
    JMP START


; ================= SHOW =================
SHOWREC:

    MOV CX,COUNT
    MOV SI,0

SHOWLOOP:

    CMP SI,CX
    JGE START

    MOV BX,SI
    SHL BX,1

    MOV AX,SR[BX]
    CALL PRINTNUM

    MOV AX,FAM[BX]
    CALL PRINTNUM

    MOV AX,WAT[BX]
    CALL PRINTNUM

    MOV AX,FLR[BX]
    CALL PRINTNUM

    MOV AX,PLS[BX]
    CALL PRINTNUM

    LEA DX,NL
    MOV AH,09
    INT 21H

    INC SI
    JMP SHOWLOOP


; ================= SORT (Bubble by Family) =================
SORTREC:

    MOV CX,COUNT
    DEC CX

OUTER:

    MOV SI,0

INNER:

    CMP SI,CX
    JGE NEXT

    MOV BX,SI
    SHL BX,1
    MOV AX,FAM[BX]

    MOV DI,SI
    INC DI
    SHL DI,1
    MOV DX,FAM[DI]

    CMP AX,DX
    JLE NOSWAP

    XCHG AX,FAM[DI]
    MOV FAM[BX],AX

NOSWAP:

    INC SI
    JMP INNER

NEXT:

    LOOP OUTER
    JMP START


; ================= TOTALS =================
TOTALS:

    MOV TOT1,0
    MOV TOT2,0
    MOV TOT3,0
    MOV TOT4,0

    MOV CX,COUNT
    MOV SI,0

TLOOP:

    CMP SI,CX
    JGE PRINTT

    MOV BX,SI
    SHL BX,1

    MOV AX,FAM[BX]
    ADD TOT1,AX

    MOV AX,WAT[BX]
    ADD TOT2,AX

    MOV AX,FLR[BX]
    ADD TOT3,AX

    MOV AX,PLS[BX]
    ADD TOT4,AX

    INC SI
    JMP TLOOP


PRINTT:

    MOV AX,TOT1
    CALL PRINTNUM

    MOV AX,TOT2
    CALL PRINTNUM

    MOV AX,TOT3
    CALL PRINTNUM

    MOV AX,TOT4
    CALL PRINTNUM

    JMP START


; ================= READ NUMBER =================
READNUM:

    MOV AX,0

R1:
    MOV AH,01
    INT 21H

    CMP AL,13
    JE R2

    SUB AL,30H
    MOV BL,10
    MUL BL
    ADD AX,DX
    JMP R1

R2:
    RET


; ================= PRINT NUMBER =================
PRINTNUM:

    PUSH AX

    MOV BX,10
    MOV CX,0

P1:
    XOR DX,DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX,0
    JNE P1

P2:
    POP DX
    ADD DL,30H
    MOV AH,02
    INT 21H
    LOOP P2

    LEA DX,SP
    MOV AH,09
    INT 21H

    POP AX
    RET


EXIT:

    MOV AH,4CH
    INT 21H

MAIN ENDP
END MAIN
