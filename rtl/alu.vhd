library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity alu is
    port (
        a          : in  STD_LOGIC_VECTOR(31 downto 0);
        b          : in  STD_LOGIC_VECTOR(31 downto 0);
        ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
        Result     : out STD_LOGIC_VECTOR(31 downto 0);
        ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0)  -- N, Z, C, V
    );
end entity alu;

architecture behave of alu is
    signal condinvb : STD_LOGIC_VECTOR(31 downto 0);
    signal sum_ext  : unsigned(32 downto 0);
    signal sum      : STD_LOGIC_VECTOR(31 downto 0);
    signal res_i    : STD_LOGIC_VECTOR(31 downto 0);
    signal neg, zero, carry, overflow : STD_LOGIC;
begin
    condinvb <= not b when ALUControl(0) = '1' else b;
    sum_ext  <= ('0' & unsigned(a)) + ('0' & unsigned(condinvb)) + ("" & ALUControl(0));
    sum      <= STD_LOGIC_VECTOR(sum_ext(31 downto 0));

    process(a, b, sum, ALUControl)
    begin
        case ALUControl is
            when "00" | "01" => res_i <= sum;      -- ADD / SUB
            when "10"        => res_i <= a and b;  -- AND
            when "11"        => res_i <= a or b;   -- ORR
            when others      => res_i <= (others => '0');
        end case;
    end process;

    Result <= res_i;

    -- Flags: N (3), Z (2), C (1), V (0)
    neg      <= res_i(31);
    zero     <= '1' when res_i = x"00000000" else '0';
    carry    <= (not ALUControl(1)) and sum_ext(32);
    overflow <= (not ALUControl(1)) and
                (not (a(31) xor b(31) xor ALUControl(0))) and
                (a(31) xor sum(31));

    ALUFlags <= neg & zero & carry & overflow;
end architecture behave;
