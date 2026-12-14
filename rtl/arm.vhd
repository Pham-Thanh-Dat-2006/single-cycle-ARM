library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity arm is
    port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        PC        : out STD_LOGIC_VECTOR(31 downto 0);
        Instr     : in  STD_LOGIC_VECTOR(31 downto 0);
        MemWrite  : out STD_LOGIC;
        ALUResult : out STD_LOGIC_VECTOR(31 downto 0);
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        ReadData  : in  STD_LOGIC_VECTOR(31 downto 0)
    );
end entity arm;

architecture struct of arm is
    signal ALUFlags   : STD_LOGIC_VECTOR(3 downto 0);
    signal RegWrite   : STD_LOGIC;
    signal ALUSrc     : STD_LOGIC;
    signal MemtoReg   : STD_LOGIC;
    signal PCSrc      : STD_LOGIC;
    signal RegSrc     : STD_LOGIC_VECTOR(1 downto 0);
    signal ImmSrc     : STD_LOGIC_VECTOR(1 downto 0);
    signal ALUControl : STD_LOGIC_VECTOR(1 downto 0);
begin
    u_ctrl : entity work.controller
        port map (
            clk        => clk,
            reset      => reset,
            Instr      => Instr(31 downto 12),
            ALUFlags   => ALUFlags,
            RegSrc     => RegSrc,
            RegWrite   => RegWrite,
            ImmSrc     => ImmSrc,
            ALUSrc     => ALUSrc,
            ALUControl => ALUControl,
            MemWrite   => MemWrite,
            MemtoReg   => MemtoReg,
            PCSrc      => PCSrc
        );

    u_dp : entity work.datapath
        port map (
            clk        => clk,
            reset      => reset,
            RegSrc     => RegSrc,
            RegWrite   => RegWrite,
            ImmSrc     => ImmSrc,
            ALUSrc     => ALUSrc,
            ALUControl => ALUControl,
            MemtoReg   => MemtoReg,
            PCSrc      => PCSrc,
            ALUFlags   => ALUFlags,
            PC         => PC,
            Instr      => Instr,
            ALUResult  => ALUResult,
            WriteData  => WriteData,
            ReadData   => ReadData
        );
end architecture struct;
