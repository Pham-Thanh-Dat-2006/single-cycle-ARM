; ============================================================================
; ARM Single-Cycle Processor - Comprehensive Assembly Test Program
; Covers: ADD (imm/reg), SUB/SUBS (imm/reg), AND (imm/reg), ORR (imm/reg),
;         LDR (positive imm offset), STR (positive imm offset), B, BNE, R15
; ============================================================================
; Addr | Machine  | Assembly              | Expected Result
; -----+----------+-----------------------+-----------------------------------
; 0x00 | E04F000F | SUB  R0, R15, R15     | R0 = 0 (tests R15 = PC+8 read)
; 0x04 | E2801005 | ADD  R1, R0, #5       | R1 = 5 (loop counter N = 5)
; 0x08 | E2802000 | ADD  R2, R0, #0       | R2 = 0 (accumulator sum = 0)
; LOOP:
; 0x0C | E0822001 | ADD  R2, R2, R1       | R2 = R2 + R1
; 0x10 | E2511001 | SUBS R1, R1, #1       | R1 = R1 - 1, update NZCV flags
; 0x14 | 1AFFFFFC | BNE  LOOP             | Loop until R1 == 0 -> R2 = 15 (0x0F)
;
; 0x18 | E5802000 | STR  R2, [R0, #0]     | DMEM[0] (addr 0x00) = 0x0000000F (15)
; 0x1C | E38230A0 | ORR  R3, R2, #0xA0    | R3 = 0x0F | 0xA0 = 0xAF
; 0x20 | E5803004 | STR  R3, [R0, #4]     | DMEM[1] (addr 0x04) = 0x000000AF (175)
; 0x24 | E203403C | AND  R4, R3, #0x3C    | R4 = 0xAF & 0x3C = 0x2C
; 0x28 | E5804008 | STR  R4, [R0, #8]     | DMEM[2] (addr 0x08) = 0x0000002C (44)
; 0x2C | E5905004 | LDR  R5, [R0, #4]     | R5 = DMEM[1] = 0xAF
; 0x30 | E5906008 | LDR  R6, [R0, #8]     | R6 = DMEM[2] = 0x2C
; 0x34 | E0057006 | AND  R7, R5, R6       | R7 = 0xAF & 0x2C = 0x2C
; 0x38 | E1858002 | ORR  R8, R5, R2       | R8 = 0xAF | 0x0F = 0xAF
; 0x3C | E0489007 | SUB  R9, R8, R7       | R9 = 0xAF - 0x2C = 0x83 (131)
; 0x40 | E580900C | STR  R9, [R0, #12]    | DMEM[3] (addr 0x0C) = 0x00000083 (131)
; DONE:
; 0x44 | EAFFFFFE | B    DONE             | Halt (infinite loop at PC = 0x44)
; ============================================================================
; ZedBoard Hardware Verification Table (SW(7) = '0'):
;   SW = 0x00 -> DMEM[0] -> LED = 0000_1111 (0x0F = 15)
;   SW = 0x01 -> DMEM[1] -> LED = 1010_1111 (0xAF = 175)
;   SW = 0x02 -> DMEM[2] -> LED = 0010_1100 (0x2C = 44)
;   SW = 0x03 -> DMEM[3] -> LED = 1000_0011 (0x83 = 131)
;   SW = 0x80 -> PC_out  -> LED = 0100_0100 (0x44)
;   SW = 0xC0 -> last_wd -> LED = 1000_0011 (0x83)
; ============================================================================
