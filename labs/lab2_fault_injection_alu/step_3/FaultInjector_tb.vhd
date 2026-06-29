library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity FaultInjector_tb is 
end FaultInjector_tb;

architecture Behavioral of FaultInjector_tb is

    -- Declare the FaultInjector component.
    component FaultInjector is
        Port (
            A, B : in  STD_LOGIC_VECTOR (3 downto 0);
            Operation : in  STD_LOGIC_VECTOR (2 downto 0);
            FaultLocation : in  STD_LOGIC_VECTOR (3 downto 0);
            FaultyA, FaultyB : out STD_LOGIC_VECTOR (3 downto 0);
            FaultyOp : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;
    
    -- Signals for connecting to the component.
    signal A, B : STD_LOGIC_VECTOR (3 downto 0);
    signal Operation : STD_LOGIC_VECTOR (2 downto 0);
    signal FaultLocation : STD_LOGIC_VECTOR (3 downto 0);
    signal FaultyA, FaultyB : STD_LOGIC_VECTOR (3 downto 0);
    signal FaultyOp : STD_LOGIC_VECTOR (2 downto 0);

begin
    -- Instantiate the FaultInjector as unit under test.
    uut: FaultInjector
        port map (
            A => A, 
            B => B, 
            Operation => Operation,
            FaultLocation => FaultLocation, 
            FaultyA => FaultyA,
            FaultyB => FaultyB, 
            FaultyOp => FaultyOp
        );

    -- Process to apply stimuli.
    process
    begin
        -- Test 1: Flip 0th bit of A.
        A <= "0000"; B <= "0000"; Operation <= "000"; FaultLocation <= "0000";  -- Flip A(0)
        wait for 10 ns;

        -- Test 2: Flip 2nd bit of A.
        A <= "1110"; B <= "0000"; Operation <= "000"; FaultLocation <= "0010";  -- Flip A(2)
        wait for 10 ns;

        -- Test 3: Flip 1st bit of B.
        A <= "1010"; B <= "1110"; Operation <= "000"; FaultLocation <= "0101";  -- Flip B(1)
        wait for 10 ns;

        -- Test 4: Flip 3rd bit of B.
        A <= "0000"; B <= "1010"; Operation <= "000"; FaultLocation <= "0111";  -- Flip B(3)
        wait for 10 ns;

        -- Test 5: Flip 0th bit of Operation
        A <= "0000"; B <= "0000"; Operation <= "101"; FaultLocation <= "1000";  -- Flip Operation(0)
        wait for 10 ns;

        -- Test 6: Flip 2nd bit of Operation
        A <= "1100"; B <= "1010"; Operation <= "110"; FaultLocation <= "1010";  -- Flip Operation(2)
        wait for 10 ns;

        -- Test 7: No bit-flip (FaultLocation >= 11)
        A <= "1111"; B <= "1111"; Operation <= "111"; FaultLocation <= "1101";  -- No flip
        wait for 10 ns;

        -- Test 8: Flip 3rd bit of A
        A <= "0111"; B <= "0000"; Operation <= "000"; FaultLocation <= "0011";  -- Flip A(3)
        wait for 10 ns;

        -- Test 9: Flip 0th bit of B
        A <= "0000"; B <= "1111"; Operation <= "000"; FaultLocation <= "0100";  -- Flip B(0)
        wait for 10 ns;

        -- Test 10: Flip 1st bit of Operation.
        A <= "1010"; B <= "1100"; Operation <= "011"; FaultLocation <= "1001";  -- Flip Operation(1)
        wait for 10 ns;

        -- Simulation done.
        wait;
    end process;
end Behavioral;
