library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity dmem is
    port (
        clk      : in  STD_LOGIC;
        we       : in  STD_LOGIC;
        a        : in  STD_LOGIC_VECTOR(31 downto 0);
        wd       : in  STD_LOGIC_VECTOR(31 downto 0);
        rd       : out STD_LOGIC_VECTOR(31 downto 0);
        -- Debug read port for ZedBoard LED inspection
        dbg_addr : in  STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
        dbg_data : out STD_LOGIC_VECTOR(31 downto 0)
    );
end entity dmem;

architecture behave of dmem is
    type ramtype is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : ramtype := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                mem(to_integer(unsigned(a(7 downto 2)))) <= wd;
            end if;
        end if;
    end process;

    -- Combinational read for single-cycle execution
    rd       <= mem(to_integer(unsigned(a(7 downto 2))));
    dbg_data <= mem(to_integer(unsigned(dbg_addr)));
end architecture behave;
