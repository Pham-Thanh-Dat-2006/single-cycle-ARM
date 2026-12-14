library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

-- Top-level wrapper for ZedBoard (XC7Z020CLG484-1)
-- GCLK  : Y9 (100 MHz)
-- BTNC  : P16 (Active-high Reset)
-- SW(7 downto 0):
--   SW(7) = '0' -> Display DMEM[SW(5 downto 0)] low 8 bits on LED(7 downto 0)
--   SW(7) = '1' -> Display PC(7 downto 0) on LED(7 downto 0) (when SW(6)='0')
--                  or last WriteData(7 downto 0) (when SW(6)='1')
-- LED(7 downto 0): T22, T21, U22, U21, V22, W22, U19, U14
entity zedboard_top is
    port (
        clk  : in  STD_LOGIC;
        btnc : in  STD_LOGIC;
        sw   : in  STD_LOGIC_VECTOR(7 downto 0);
        led  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end entity zedboard_top;

architecture struct of zedboard_top is
    -- Clock divider for observable execution if needed, or direct 100 MHz/divided clock
    -- Using a 2-bit divider (25 MHz) guarantees clean timing margin on Zynq-7000
    -- while still executing the test program in < 1 microsecond.
    signal clk_div   : unsigned(1 downto 0) := (others => '0');
    signal cpu_clk   : STD_LOGIC;
    signal WriteData : STD_LOGIC_VECTOR(31 downto 0);
    signal DataAdr   : STD_LOGIC_VECTOR(31 downto 0);
    signal MemWrite  : STD_LOGIC;
    signal PC_out    : STD_LOGIC_VECTOR(31 downto 0);
    signal Instr_out : STD_LOGIC_VECTOR(31 downto 0);
    signal dbg_data  : STD_LOGIC_VECTOR(31 downto 0);
    signal last_wd   : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
begin
    process(clk, btnc)
    begin
        if btnc = '1' then
            clk_div <= (others => '0');
        elsif rising_edge(clk) then
            clk_div <= clk_div + 1;
        end if;
    end process;

    cpu_clk <= clk_div(1);

    u_cpu_sys : entity work.top
        generic map (
            MEM_FILE => "memfile.dat"
        )
        port map (
            clk       => cpu_clk,
            reset     => btnc,
            WriteData => WriteData,
            DataAdr   => DataAdr,
            MemWrite  => MemWrite,
            PC_out    => PC_out,
            Instr_out => Instr_out,
            dbg_addr  => sw(5 downto 0),
            dbg_data  => dbg_data
        );

    -- Latch last written byte for quick observation
    process(cpu_clk, btnc)
    begin
        if btnc = '1' then
            last_wd <= (others => '0');
        elsif rising_edge(cpu_clk) then
            if MemWrite = '1' then
                last_wd <= WriteData(7 downto 0);
            end if;
        end if;
    end process;

    -- LED output multiplexer controlled by SW(7 downto 6)
    process(sw, dbg_data, PC_out, last_wd)
    begin
        if sw(7) = '0' then
            led <= dbg_data(7 downto 0);
        elsif sw(6) = '0' then
            led <= PC_out(7 downto 0);
        else
            led <= last_wd;
        end if;
    end process;
end architecture struct;
