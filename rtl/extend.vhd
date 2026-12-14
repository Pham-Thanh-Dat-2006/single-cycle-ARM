library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity extend is
    port (
        Instr  : in  STD_LOGIC_VECTOR(23 downto 0);
        ImmSrc : in  STD_LOGIC_VECTOR(1 downto 0);
        ExtImm : out STD_LOGIC_VECTOR(31 downto 0)
    );
end entity extend;

architecture behave of extend is
begin
    process(Instr, ImmSrc)
    begin
        case ImmSrc is
            -- 8-bit unsigned immediate (Data-processing)
            when "00" =>
                ExtImm <= (31 downto 8 => '0') & Instr(7 downto 0);
            -- 12-bit unsigned immediate (Memory LDR/STR positive offset)
            when "01" =>
                ExtImm <= (31 downto 12 => '0') & Instr(11 downto 0);
            -- 24-bit two's complement shifted branch offset
            when "10" =>
                ExtImm <= (31 downto 26 => Instr(23)) & Instr(23 downto 0) & "00";
            when others =>
                ExtImm <= (others => '0');
        end case;
    end process;
end architecture behave;
