library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity adder is
    generic (
        WIDTH : integer := 32
    );
    port (
        a : in  STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        b : in  STD_LOGIC_VECTOR(WIDTH-1 downto 0);
        y : out STD_LOGIC_VECTOR(WIDTH-1 downto 0)
    );
end entity adder;

architecture behave of adder is
begin
    y <= STD_LOGIC_VECTOR(unsigned(a) + unsigned(b));
end architecture behave;
