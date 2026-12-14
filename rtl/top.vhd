library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity top is
    generic (
        MEM_FILE : string := "memfile.dat"
    );
    port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        DataAdr   : out STD_LOGIC_VECTOR(31 downto 0);
        MemWrite  : out STD_LOGIC;
        PC_out    : out STD_LOGIC_VECTOR(31 downto 0);
        Instr_out : out STD_LOGIC_VECTOR(31 downto 0);
        dbg_addr  : in  STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
        dbg_data  : out STD_LOGIC_VECTOR(31 downto 0)
    );
end entity top;

architecture struct of top is
    signal PC        : STD_LOGIC_VECTOR(31 downto 0);
    signal Instr     : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadData  : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteD_i  : STD_LOGIC_VECTOR(31 downto 0);
    signal DataAdr_i : STD_LOGIC_VECTOR(31 downto 0);
    signal MemW_i    : STD_LOGIC;
begin
    WriteData <= WriteD_i;
    DataAdr   <= DataAdr_i;
    MemWrite  <= MemW_i;
    PC_out    <= PC;
    Instr_out <= Instr;

    u_arm : entity work.arm
        port map (
            clk       => clk,
            reset     => reset,
            PC        => PC,
            Instr     => Instr,
            MemWrite  => MemW_i,
            ALUResult => DataAdr_i,
            WriteData => WriteD_i,
            ReadData  => ReadData
        );

    u_imem : entity work.imem
        generic map (
            MEM_FILE => MEM_FILE
        )
        port map (
            a  => PC,
            rd => Instr
        );

    u_dmem : entity work.dmem
        port map (
            clk      => clk,
            we       => MemW_i,
            a        => DataAdr_i,
            wd       => WriteD_i,
            rd       => ReadData,
            dbg_addr => dbg_addr,
            dbg_data => dbg_data
        );
end architecture struct;
