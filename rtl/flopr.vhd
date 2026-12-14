library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity flopr is
    generic (
        WIDTH : integer := 32
    );
    port (
        clk   : in  STD_LOGIC;
        reset : in  STD_LOGIC;
        d     : in  STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        q     : out STD_LOGIC_VECTOR(WIDTH-1 downto 0)
    );
end entity flopr;

architecture asynchronous of flopr is
begin
    process(clk, reset)
    begin
        if reset = '1' then
            q <= (others => '0');
        elsif rising_edge(clk) then
            q <= d;
        end if;
    end process;
end architecture asynchronous;
