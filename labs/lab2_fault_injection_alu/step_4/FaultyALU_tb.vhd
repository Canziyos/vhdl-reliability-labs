library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FaultyALU_tb is
end FaultyALU_tb;

architecture Behavioral of FaultyALU_tb is

    -- Signals to connect to the FaultyALU module
    signal A, B : STD_LOGIC_VECTOR(3 downto 0);
    signal Operation : STD_LOGIC_VECTOR(2 downto 0);
    signal FaultLocation : STD_LOGIC_VECTOR(3 downto 0);
    signal Result : STD_LOGIC_VECTOR(3 downto 0);

begin

    -- Instantiate the FaultyALU under test
    uut: entity work.FaultyALU
        port map (
            A => A,
            B => B,
            Operation => Operation,
            FaultLocation => FaultLocation,
            Result => Result
        );

    -- Test process to apply input stimuli
    process
    begin
        -- Tests:
        -- 1: Flip the 0th bit of A.
        A <= "0000"; B <= "0000"; Operation <= "000"; FaultLocation <= "0000";  -- Flip A(0)
        wait for 10 ns;

        -- 2: Flip the 2nd bit of A.
        A <= "1110"; B <= "0000"; Operation <= "000"; FaultLocation <= "0010";  -- Flip A(2)
        wait for 10 ns;

        -- 3: Flip the 1st bit of B.
        A <= "1010"; B <= "1110"; Operation <= "000"; FaultLocation <= "0101";  -- Flip B(1)
        wait for 10 ns;

        -- 4: Flip the 3rd bit of B.
        A <= "0000"; B <= "1010"; Operation <= "000"; FaultLocation <= "0111";  -- Flip B(3)
        wait for 10 ns;

        -- 5: Flip the 0th bit of Operation.
        A <= "0000"; B <= "0000"; Operation <= "101"; FaultLocation <= "1000";  -- Flip Operation(0)
        wait for 10 ns;

        -- 6: Flip the 2nd bit of Operation.
        A <= "1100"; B <= "1010"; Operation <= "110"; FaultLocation <= "1010";  -- Flip Operation(2)
        wait for 10 ns;

        -- 7: No bit-flip (FaultLocation >= 11)
        A <= "1111"; B <= "1111"; Operation <= "111"; FaultLocation <= "1101";  -- No fault injected
        wait for 10 ns;

        -- 8: Flip the 3rd bit of A
        A <= "0111"; B <= "0000"; Operation <= "000"; FaultLocation <= "0011";  -- Flip A(3)
        wait for 10 ns;

        -- 9: Flip the 0th bit of B.
        A <= "0000"; B <= "1111"; Operation <= "000"; FaultLocation <= "0100";  -- Flip B(0)
        wait for 10 ns;

        -- 10: Flip the 1st bit of Operation.
        A <= "1010"; B <= "1100"; Operation <= "011"; FaultLocation <= "1001";  -- Flip Operation(1)
        wait for 10 ns;

        -- Stop simulation.
        wait;
    end process;

end Behavioral;
