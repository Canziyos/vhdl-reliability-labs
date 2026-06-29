library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RedundantALU is
    Port (
        A : in  STD_LOGIC_VECTOR(3 downto 0);
        B : in  STD_LOGIC_VECTOR(3 downto 0);
        Operation : in  STD_LOGIC_VECTOR(2 downto 0);
        FaultLocation : in  STD_LOGIC_VECTOR(3 downto 0);
        
        -- Two outputs:
        FaultyResult : out STD_LOGIC_VECTOR(3 downto 0);
        NonFaultyResult : out STD_LOGIC_VECTOR(3 downto 0)
    );
end RedundantALU;

architecture Behavioral of RedundantALU is

    -- We need two FaultyALU instances:
    component FaultyALU is
        Port (
            A : in  STD_LOGIC_VECTOR(3 downto 0);
            B : in  STD_LOGIC_VECTOR(3 downto 0);
            Operation : in  STD_LOGIC_VECTOR(2 downto 0);
            FaultLocation : in  STD_LOGIC_VECTOR(3 downto 0);
            Result : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    -- Internal signals for each ALU's outputs.
    signal sig_Faulty, sig_NonFaulty : STD_LOGIC_VECTOR(3 downto 0);

begin
    -- Faulty ALU: uses the actual FaultLocation.
    FaultyALU_Inst : FaultyALU
        port map (
            A => A,
            B => B,
            Operation => Operation,
            FaultLocation => FaultLocation,
            Result => sig_Faulty
        );

    -- Non-faulty ALU: feed "1111" as FaultLocation so it never flips bits.
    NonFaultyALU_Inst : FaultyALU
        port map (
            A => A,
            B => B,
            Operation => Operation,
            FaultLocation => "1111",  -- no fault
            Result => sig_NonFaulty
        );

    -- Drive the outputs
    FaultyResult <= sig_Faulty;
    NonFaultyResult <= sig_NonFaulty;

end Behavioral;
