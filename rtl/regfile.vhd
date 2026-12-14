library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity regfile is
    port (
        clk : in  STD_LOGIC;
        we3 : in  STD_LOGIC;
        ra1 : in  STD_LOGIC_VECTOR(3 downto 0);
        ra2 : in  STD_LOGIC_VECTOR(3 downto 0);
        wa3 : in  STD_LOGIC_VECTOR(3 downto 0);
        wd3 : in  STD_LOGIC_VECTOR(31 downto 0);
        r15 : in  STD_LOGIC_VECTOR(31 downto 0);
        rd1 : out STD_LOGIC_VECTOR(31 downto 0);
        rd2 : out STD_LOGIC_VECTOR(31 downto 0)
    );
end entity regfile;

architecture behave of regfile is
    type ramtype is array (14 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : ramtype := (others => (others => '0'));
begin
    -- Three-ported register file:
    -- Read two ports combinationally; write third port on rising edge of clk.
    -- Register 15 reads PC+8 instead of the array.
    process(clk)
    begin
        if rising_edge(clk) then
            if we3 = '1' and wa3 /= "1111" then
                mem(to_integer(unsigned(wa3))) <= wd3;
            end if;
        end if;
    end process;

    process(ra1, ra2, r15, mem)
    begin
        if ra1 = "1111" then
            rd1 <= r15;
        else
            rd1 <= mem(to_integer(unsigned(ra1)));
        end if;

        if ra2 = "1111" then
            rd2 <= r15;
        else
            rd2 <= mem(to_integer(unsigned(ra2)));
        end if;
    end process;
end architecture behave;
