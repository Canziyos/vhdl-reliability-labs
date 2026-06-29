library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ArithLogic_tb is
end ArithLogic_tb;

architecture Behavioral of ArithLogic_tb is
    component ArithLogic is
        Port (
            A, B: in unsigned(3 downto 0);
            AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero: out unsigned(3 downto 0)
        );
    end component;

    -- Signals to connect the testbench to the uut.
    signal A, B: unsigned(3 downto 0);
    signal AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero: unsigned(3 downto 0);

begin
    -- Instantiate the unit under test.
    uut: ArithLogic
        port map (
            A => A,
            B => B,
            AplusB => AplusB,
            AandB => AandB,
            AxorB => AxorB,
            AnandB => AnandB,
            APlusOne => APlusOne,
            Ao => Ao,
            Bo => Bo,
            AllZero => AllZero
        );

    process
    begin
        -- Test 1: Minimum values.
        A <= "0000"; B <= "0000"; wait for 10 ns;
    
        -- Test 2: Overflow case (A = 1111, B = 0001)
        A <= "1111"; B <= "0001"; wait for 10 ns;
    
        -- Test 3: Random.
        A <= "1010"; B <= "0101"; wait for 10 ns;
    
        -- Test 4: One input is zero (A = 0100, B = 0000).
        A <= "0100"; B <= "0000"; wait for 10 ns;
    
        -- Test 5: Random.
        A <= "0011"; B <= "0110"; wait for 10 ns;
    
        -- Test 6
        A <= "1111"; B <= "1111"; wait for 10 ns;
    
        wait;
    end process;
        
end Behavioral;
