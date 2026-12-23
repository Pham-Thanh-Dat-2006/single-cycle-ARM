library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity imem is
    generic (
        MEM_FILE : string := "memfile.dat"
    );
    port (
        a  : in  STD_LOGIC_VECTOR(31 downto 0);
        rd : out STD_LOGIC_VECTOR(31 downto 0)
    );
end entity imem;

architecture behave of imem is
    type ramtype is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    -- Program ROM loaded directly from asm/test_program.s (identical to sim/memfile.dat)
    constant mem : ramtype := (
        0  => x"E04F000F", -- 0x00: SUB  R0, R15, R15
        1  => x"E2801005", -- 0x04: ADD  R1, R0, #5
        2  => x"E2802000", -- 0x08: ADD  R2, R0, #0
        3  => x"E0822001", -- 0x0C: ADD  R2, R2, R1      (LOOP)
        4  => x"E2511001", -- 0x10: SUBS R1, R1, #1
        5  => x"1AFFFFFC", -- 0x14: BNE  LOOP
        6  => x"E5802000", -- 0x18: STR  R2, [R0, #0]    -> DMEM[0] = 0x0F
        7  => x"E38230A0", -- 0x1C: ORR  R3, R2, #0xA0
        8  => x"E5803004", -- 0x20: STR  R3, [R0, #4]    -> DMEM[1] = 0xAF
        9  => x"E203403C", -- 0x24: AND  R4, R3, #0x3C
        10 => x"E5804008", -- 0x28: STR  R4, [R0, #8]    -> DMEM[2] = 0x2C
        11 => x"E5905004", -- 0x2C: LDR  R5, [R0, #4]
        12 => x"E5906008", -- 0x30: LDR  R6, [R0, #8]
        13 => x"E0057006", -- 0x34: AND  R7, R5, R6
        14 => x"E1858002", -- 0x38: ORR  R8, R5, R2
        15 => x"E0489007", -- 0x3C: SUB  R9, R8, R7
        16 => x"E580900C", -- 0x40: STR  R9, [R0, #12]   -> DMEM[3] = 0x83
        17 => x"EAFFFFFE", -- 0x44: B    DONE
        others => x"00000000"
    );
begin
    -- Word-aligned address: a(7 downto 2) selects 64 instructions
    rd <= mem(to_integer(unsigned(a(7 downto 2))));
end architecture behave;
