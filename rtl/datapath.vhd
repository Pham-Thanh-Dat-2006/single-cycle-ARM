library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity datapath is
    port (
        clk        : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        RegSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
        RegWrite   : in  STD_LOGIC;
        ImmSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
        ALUSrc     : in  STD_LOGIC;
        ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
        MemtoReg   : in  STD_LOGIC;
        PCSrc      : in  STD_LOGIC;
        ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0);
        PC         : out STD_LOGIC_VECTOR(31 downto 0);
        Instr      : in  STD_LOGIC_VECTOR(31 downto 0);
        ALUResult  : out STD_LOGIC_VECTOR(31 downto 0);
        WriteData  : out STD_LOGIC_VECTOR(31 downto 0);
        ReadData   : in  STD_LOGIC_VECTOR(31 downto 0)
    );
end entity datapath;

architecture struct of datapath is
    signal PCNext    : STD_LOGIC_VECTOR(31 downto 0);
    signal PC_i      : STD_LOGIC_VECTOR(31 downto 0);
    signal PCPlus4   : STD_LOGIC_VECTOR(31 downto 0);
    signal PCPlus8   : STD_LOGIC_VECTOR(31 downto 0);
    signal ExtImm    : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcA      : STD_LOGIC_VECTOR(31 downto 0);
    signal SrcB      : STD_LOGIC_VECTOR(31 downto 0);
    signal Result    : STD_LOGIC_VECTOR(31 downto 0);
    signal ALURes_i  : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteD_i  : STD_LOGIC_VECTOR(31 downto 0);
    signal RA1       : STD_LOGIC_VECTOR(3 downto 0);
    signal RA2       : STD_LOGIC_VECTOR(3 downto 0);
begin
    PC        <= PC_i;
    ALUResult <= ALURes_i;
    WriteData <= WriteD_i;

    -- Next PC logic
    u_pcmux : entity work.mux2
        generic map (WIDTH => 32)
        port map (d0 => PCPlus4, d1 => Result, s => PCSrc, y => PCNext);

    u_pcreg : entity work.flopr
        generic map (WIDTH => 32)
        port map (clk => clk, reset => reset, d => PCNext, q => PC_i);

    u_pcadd1 : entity work.adder
        generic map (WIDTH => 32)
        port map (a => PC_i, b => x"00000004", y => PCPlus4);

    u_pcadd2 : entity work.adder
        generic map (WIDTH => 32)
        port map (a => PCPlus4, b => x"00000004", y => PCPlus8);

    -- Register file logic
    u_ra1mux : entity work.mux2
        generic map (WIDTH => 4)
        port map (d0 => Instr(19 downto 16), d1 => "1111", s => RegSrc(0), y => RA1);

    u_ra2mux : entity work.mux2
        generic map (WIDTH => 4)
        port map (d0 => Instr(3 downto 0), d1 => Instr(15 downto 12), s => RegSrc(1), y => RA2);

    u_rf : entity work.regfile
        port map (
            clk => clk,
            we3 => RegWrite,
            ra1 => RA1,
            ra2 => RA2,
            wa3 => Instr(15 downto 12),
            wd3 => Result,
            r15 => PCPlus8,
            rd1 => SrcA,
            rd2 => WriteD_i
        );

    u_resmux : entity work.mux2
        generic map (WIDTH => 32)
        port map (d0 => ALURes_i, d1 => ReadData, s => MemtoReg, y => Result);

    u_ext : entity work.extend
        port map (Instr => Instr(23 downto 0), ImmSrc => ImmSrc, ExtImm => ExtImm);

    -- ALU logic
    u_srcbmux : entity work.mux2
        generic map (WIDTH => 32)
        port map (d0 => WriteD_i, d1 => ExtImm, s => ALUSrc, y => SrcB);

    u_alu : entity work.alu
        port map (
            a          => SrcA,
            b          => SrcB,
            ALUControl => ALUControl,
            Result     => ALURes_i,
            ALUFlags   => ALUFlags
        );
end architecture struct;
