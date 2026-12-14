library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity controller is
    port (
        clk        : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        Instr      : in  STD_LOGIC_VECTOR(31 downto 12);
        ALUFlags   : in  STD_LOGIC_VECTOR(3 downto 0);
        RegSrc     : out STD_LOGIC_VECTOR(1 downto 0);
        RegWrite   : out STD_LOGIC;
        ImmSrc     : out STD_LOGIC_VECTOR(1 downto 0);
        ALUSrc     : out STD_LOGIC;
        ALUControl : out STD_LOGIC_VECTOR(1 downto 0);
        MemWrite   : out STD_LOGIC;
        MemtoReg   : out STD_LOGIC;
        PCSrc      : out STD_LOGIC
    );
end entity controller;

architecture struct of controller is
    signal FlagW : STD_LOGIC_VECTOR(1 downto 0);
    signal PCS   : STD_LOGIC;
    signal RegW  : STD_LOGIC;
    signal MemW  : STD_LOGIC;
begin
    u_dec : entity work.decoder
        port map (
            Op         => Instr(27 downto 26),
            Funct      => Instr(25 downto 20),
            Rd         => Instr(15 downto 12),
            FlagW      => FlagW,
            PCS        => PCS,
            RegW       => RegW,
            MemW       => MemW,
            MemtoReg   => MemtoReg,
            ALUSrc     => ALUSrc,
            ImmSrc     => ImmSrc,
            RegSrc     => RegSrc,
            ALUControl => ALUControl
        );

    u_cl : entity work.condlogic
        port map (
            clk      => clk,
            reset    => reset,
            Cond     => Instr(31 downto 28),
            ALUFlags => ALUFlags,
            FlagW    => FlagW,
            PCS      => PCS,
            RegW     => RegW,
            MemW     => MemW,
            PCSrc    => PCSrc,
            RegWrite => RegWrite,
            MemWrite => MemWrite
        );
end architecture struct;
