library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use STD.TEXTIO.all;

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

    function hex_char_to_slv(c : character) return STD_LOGIC_VECTOR is
    begin
        case c is
            when '0' => return "0000";
            when '1' => return "0001";
            when '2' => return "0010";
            when '3' => return "0011";
            when '4' => return "0100";
            when '5' => return "0101";
            when '6' => return "0110";
            when '7' => return "0111";
            when '8' => return "1000";
            when '9' => return "1001";
            when 'a' | 'A' => return "1010";
            when 'b' | 'B' => return "1011";
            when 'c' | 'C' => return "1100";
            when 'd' | 'D' => return "1101";
            when 'e' | 'E' => return "1110";
            when 'f' | 'F' => return "1111";
            when others => return "0000";
        end case;
    end function;

    impure function init_mem(filename : string) return ramtype is
        file f       : text open read_mode is filename;
        variable l   : line;
        variable c   : character;
        variable res : ramtype := (others => (others => '0'));
        variable idx : integer := 0;
        variable word : STD_LOGIC_VECTOR(31 downto 0);
    begin
        while not endfile(f) and idx < 64 loop
            readline(f, l);
            if l'length >= 8 then
                for i in 0 to 7 loop
                    read(l, c);
                    word(31 - i*4 downto 28 - i*4) := hex_char_to_slv(c);
                end loop;
                res(idx) := word;
                idx := idx + 1;
            end if;
        end loop;
        return res;
    end function;

    constant mem : ramtype := init_mem(MEM_FILE);
begin
    -- Word-aligned address: a(7 downto 2) selects 64 instructions
    rd <= mem(to_integer(unsigned(a(7 downto 2))));
end architecture behave;
