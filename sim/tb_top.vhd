library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_top is
end entity tb_top;

architecture test of tb_top is
    signal clk       : STD_LOGIC := '0';
    signal reset     : STD_LOGIC := '1';
    signal WriteData : STD_LOGIC_VECTOR(31 downto 0);
    signal DataAdr   : STD_LOGIC_VECTOR(31 downto 0);
    signal MemWrite  : STD_LOGIC;
    signal PC_out    : STD_LOGIC_VECTOR(31 downto 0);
    signal Instr_out : STD_LOGIC_VECTOR(31 downto 0);
    signal dbg_addr  : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal dbg_data  : STD_LOGIC_VECTOR(31 downto 0);

    constant CLK_PERIOD : time := 20 ns; -- 50 MHz simulation clock
    signal sim_done : boolean := false;
begin
    dut : entity work.top
        generic map (
            MEM_FILE => "memfile.dat"
        )
        port map (
            clk       => clk,
            reset     => reset,
            WriteData => WriteData,
            DataAdr   => DataAdr,
            MemWrite  => MemWrite,
            PC_out    => PC_out,
            Instr_out => Instr_out,
            dbg_addr  => dbg_addr,
            dbg_data  => dbg_data
        );

    -- Clock generator
    clk_proc : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Reset stimulus
    rst_proc : process
    begin
        reset <= '1';
        wait for CLK_PERIOD * 2;
        reset <= '0';
        wait;
    end process;

    -- Self-checking monitor on DMEM writes
    check_proc : process
        variable write_count : integer := 0;
    begin
        wait until reset = '0';

        for cycle in 1 to 60 loop
            wait until falling_edge(clk);
            if MemWrite = '1' then
                write_count := write_count + 1;
                if DataAdr = x"00000000" then
                    assert WriteData = x"0000000F"
                        report "FAIL: DMEM[0] expected 0x0000000F" severity failure;
                    report "PASS: DMEM[0] (addr 0x00) = 0x0000000F (15)" severity note;
                elsif DataAdr = x"00000004" then
                    assert WriteData = x"000000AF"
                        report "FAIL: DMEM[1] expected 0x000000AF" severity failure;
                    report "PASS: DMEM[1] (addr 0x04) = 0x000000AF (175)" severity note;
                elsif DataAdr = x"00000008" then
                    assert WriteData = x"0000002C"
                        report "FAIL: DMEM[2] expected 0x0000002C" severity failure;
                    report "PASS: DMEM[2] (addr 0x08) = 0x0000002C (44)" severity note;
                elsif DataAdr = x"0000000C" then
                    assert WriteData = x"00000083"
                        report "FAIL: DMEM[3] expected 0x00000083" severity failure;
                    report "PASS: DMEM[3] (addr 0x0C) = 0x00000083 (131)" severity note;
                else
                    report "FAIL: Unexpected write address!" severity failure;
                end if;
            end if;

            if write_count = 4 and PC_out = x"00000044" then
                report "ALL TESTS PASSED SUCCESSFULLY! CPU halted cleanly at PC = 0x44." severity note;
                sim_done <= true;
                wait;
            end if;
        end loop;

        assert false report "TIMEOUT: Simulation did not reach expected completion state." severity failure;
        sim_done <= true;
        wait;
    end process;
end architecture test;
