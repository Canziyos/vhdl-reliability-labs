library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Max4Bit8To1_tb is
end Max4Bit8To1_tb;

architecture Behavioral of Max4Bit8To1_tb is
component Max4Bit8To1 is
port (
i0, i1, i2, i3, i4, i5, i6, i7: in std_logic_vector(3 downto 0);
sel: in std_logic_vector(2 downto 0);
outcome: out std_logic_vector(3 downto 0)
);
end component;
    -- Signals for connecting to the DUT (Device Under Test)
    signal i0, i1, i2, i3, i4, i5, i6, i7: std_logic_vector(3 downto 0);
    signal sel: std_logic_vector(2 downto 0);
    signal outcome: std_logic_vector(3 downto 0);

begin
    -- Instantiate the 8-to-1 multiplexer
    uut:Max4Bit8To1
        port map (
            i0 => i0, i1 => i1, i2 => i2, i3 => i3,
            i4 => i4, i5 => i5, i6 => i6, i7 => i7,
            sel => sel,
            outcome => outcome
        );

    -- Test process to apply test stimuli
    process
    begin
        -- Test Case 1: sel = "000" -> Select i0
        i0 <= "0001"; i1 <= "0010"; i2 <= "0100"; i3 <= "1000"; 
        i4 <= "1111"; i5 <= "1010"; i6 <= "0110"; i7 <= "1100"; 
        sel <= "000";  
        wait for 10 ns;
        
        -- Test Case 2: sel = "001" -> Select i1
        sel <= "001";  
        wait for 10 ns;

        -- Test Case 3: sel = "010" -> Select i2
        sel <= "010";  
        wait for 10 ns;

        -- Test Case 4: sel = "011" -> Select i3
        sel <= "011";  
        wait for 10 ns;

        -- Test Case 5: sel = "100" -> Select i4
        sel <= "100";  
        wait for 10 ns;

        -- Test Case 6: sel = "101" -> Select i5
        sel <= "101";  
        wait for 10 ns;

        -- Test Case 7: sel = "110" -> Select i6
        sel <= "110";  
        wait for 10 ns;

        -- Test Case 8: sel = "111" -> Select i7
        sel <= "111";  
        wait for 10 ns;

        -- Test Case 9: sel with an invalid input (others) -> Output should be "0000"
        sel <= "010";  
        
        wait;
        end process;
end behavioral;