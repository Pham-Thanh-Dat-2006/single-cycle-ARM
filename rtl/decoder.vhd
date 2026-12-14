library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity decoder is
    port (
        Op         : in  STD_LOGIC_VECTOR(1 downto 0);
        Funct      : in  STD_LOGIC_VECTOR(5 downto 0);
        Rd         : in  STD_LOGIC_VECTOR(3 downto 0);
        FlagW      : out STD_LOGIC_VECTOR(1 downto 0);
        PCS        : out STD_LOGIC;
        RegW       : out STD_LOGIC;
        MemW       : out STD_LOGIC;
        MemtoReg   : out STD_LOGIC;
        ALUSrc     : out STD_LOGIC;
        ImmSrc     : out STD_LOGIC_VECTOR(1 downto 0);
        RegSrc     : out STD_LOGIC_VECTOR(1 downto 0);
        ALUControl : out STD_LOGIC_VECTOR(1 downto 0)
    );
end entity decoder;

architecture behave of decoder is
    signal controls : STD_LOGIC_VECTOR(9 downto 0);
    signal Branch   : STD_LOGIC;
    signal ALUOp    : STD_LOGIC;
    signal RegW_i   : STD_LOGIC;
begin
    -- Main Decoder
    -- controls = Branch & MemtoReg & MemW & ALUSrc & ImmSrc(1:0) & RegW & RegSrc(1:0) & ALUOp
    process(Op, Funct)
    begin
        case Op is
            when "00" =>
                if Funct(5) = '1' then
                    controls <= "0001001001"; -- Data-processing immediate
                else
                    controls <= "0000001001"; -- Data-processing register
                end if;
            when "01" =>
                if Funct(0) = '1' then
                    controls <= "0101011000"; -- LDR
                else
                    controls <= "0011010100"; -- STR
                end if;
            when "10" =>
                controls <= "1001100010";     -- B (Branch)
            when others =>
                controls <= "0000000000";
        end case;
    end process;

    Branch   <= controls(9);
    MemtoReg <= controls(8);
    MemW     <= controls(7);
    ALUSrc   <= controls(6);
    ImmSrc   <= controls(5 downto 4);
    RegW_i   <= controls(3);
    RegSrc   <= controls(2 downto 1);
    ALUOp    <= controls(0);

    RegW <= RegW_i;

    -- ALU Decoder
    process(ALUOp, Funct)
    begin
        if ALUOp = '1' then
            case Funct(4 downto 1) is
                when "0100" => ALUControl <= "00"; -- ADD
                when "0010" => ALUControl <= "01"; -- SUB
                when "0000" => ALUControl <= "10"; -- AND
                when "1100" => ALUControl <= "11"; -- ORR
                when others => ALUControl <= "00";
            end case;
            -- Update flags if S bit (Funct(0)) is set
            FlagW(1) <= Funct(0);
            if (Funct(4 downto 1) = "0100" or Funct(4 downto 1) = "0010") then
                FlagW(0) <= Funct(0); -- C & V only updated for ADD/SUB
            else
                FlagW(0) <= '0';
            end if;
        else
            ALUControl <= "00"; -- ADD for non-DP instructions (LDR/STR/B)
            FlagW      <= "00";
        end if;
    end process;

    -- PC Logic
    PCS <= '1' when ((Rd = "1111" and RegW_i = '1') or Branch = '1') else '0';
end architecture behave;
