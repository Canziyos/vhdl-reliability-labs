library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FaultyALU is
    Port (
        A : in STD_LOGIC_VECTOR(3 downto 0);
        B : in STD_LOGIC_VECTOR(3 downto 0);
        Operation : in STD_LOGIC_VECTOR(2 downto 0);
        FaultLocation : in STD_LOGIC_VECTOR(3 downto 0);
        Result : out STD_LOGIC_VECTOR(3 downto 0)
    );
end FaultyALU;

architecture Behavioral of FaultyALU is

    -- Internal signals for interconnections.
    signal FaultyA, FaultyB : STD_LOGIC_VECTOR(3 downto 0);
    signal FaultyOp : STD_LOGIC_VECTOR(2 downto 0);
    
    -- Signals for the 8 outputs of ArithLogic.
    signal AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero : unsigned(3 downto 0);

begin
    -- Instantiate the 8-to-1 multiplexer (step_1)
    MUX_inst: entity work.Max4Bit8To1
    port map (
         i0 => std_logic_vector(AplusB),
            i1 => std_logic_vector(AandB),
            i2 => std_logic_vector(AxorB),
            i3 => std_logic_vector(AnandB),
            i4 => std_logic_vector(APlusOne),
            i5 => std_logic_vector(Ao),
            i6 => std_logic_vector(Bo),
            i7 => std_logic_vector(AllZero),
            sel => FaultyOp,
            outcome => Result
        );
        
        -- Instantiate ArithLogic from step_2.
        ArithLogic_inst: entity work.ArithLogic
        port map (
            A => unsigned(FaultyA),  -- Convert FaultyA to unsigned
            B => unsigned(FaultyB),  -- Convert FaultyB to unsigned
            AplusB => AplusB,
            AandB => AandB,
            AxorB => AxorB,
            AnandB => AnandB,
            APlusOne => APlusOne,
            Ao => Ao,
            Bo => Bo,
            AllZero => AllZero
        );

      -- Instantiate FaultInjector (Module created in step_3).
        FaultInjector_inst: entity work.FaultInjector
        port map (
            A => A,
            B => B,
            Operation => Operation,
            FaultLocation => FaultLocation,
            FaultyA => FaultyA,
            FaultyB => FaultyB,
            FaultyOp => FaultyOp
        );
end Behavioral;
