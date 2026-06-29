library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux4To1Exp_tb is
-- No ports for the testbench.
end Mux4To1Exp_tb;

architecture testbench of Mux4To1Exp_tb is
    -- Component declaration.
    component Mux4To1Exp
        port (
            i0   : in std_logic;
            i1   : in std_logic;
            i2   : in std_logic;
            i3   : in std_logic;
            s0   : in std_logic;
            s1   : in std_logic;
            out0 : out std_logic
        );
    end component;

    -- Signals for testing
    signal i0, i1, i2, i3 : std_logic := '0';
    signal s0, s1         : std_logic := '0';
    signal out0           : std_logic;
    
begin
    -- Instantiate the 4-to-1.
    -- unit under test.
    uut: Mux4To1Exp
        port map (
            i0 => i0,
            i1 => i1,
            i2 => i2,
            i3 => i3,
            s0 => s0,
            s1 => s1,
            out0 => out0
        );

    -- Test process
    process
    begin
        -- Test 1: s1 = 0, s0 = 0, i0 = 1, others 0 => Expect out0 = i0 = 1
        i0 <= '1'; i1 <= '0'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '0';
        wait for 10 ns;

        -- Test 2: s1 = 0, s0 = 1, i1 = 1, others 0 => Expect out0 = i1 = 1
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '1';
        wait for 10 ns;

        -- Test 3: s1 = 1, s0 = 0, i2 = 1, others 0 => Expect out0 = i2 = 1
        i0 <= '0'; i1 <= '0'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '0';
        wait for 10 ns;

        -- Test 4: s1 = 1, s0 = 1, i3 = 1, others 0 => Expect out0 = i3 = 1
        i0 <= '0'; i1 <= '0'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '1';
        wait for 10 ns;

        -- Test 5: All inputs are 0, s1 = 0, s0 = 0 => Expect out0 = 0
        i0 <= '0'; i1 <= '0'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '0';
        wait for 10 ns;

        -- Test 6: All inputs are 1, s1 = 0, s0 = 0 => Expect out0 = 1
        i0 <= '1'; i1 <= '1'; i2 <= '1'; i3 <= '1'; s1 <= '0'; s0 <= '0';
        wait for 10 ns;

        -- Test 7: i0 = 0, i1 = 1, i2 = 0, i3 = 1, s1 = 0, s0 = 1 => Expect out0 = i1 = 1
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '1'; s1 <= '0'; s0 <= '1';
        wait for 10 ns;

        -- Test 8: i0 = 1, i1 = 1, i2 = 1, i3 = 0, s1 = 1, s0 = 0 => Expect out0 = i2 = 1
        i0 <= '1'; i1 <= '1'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '0';
        wait for 10 ns;

        -- Test 9: i0 = 0, i1 = 1, i2 = 1, i3 = 0, s1 = 1, s0 = 1 => Expect out0 = i3 = 0
        i0 <= '0'; i1 <= '1'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '1';
        wait for 10 ns;

        -- Test 10: i0 = 0, i1 = 1, i2 = 0, i3 = 1, s1 = 1, s0 = 1 => Expect out0 = i3 = 1
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '1';
        wait for 10 ns;

        -- Test 11: i0 = 1, i1 = 0, i2 = 1, i3 = 0, s1 = 1, s0 = 0 => Expect out0 = i2 = 1
        i0 <= '1'; i1 <= '0'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '0';
        wait for 10 ns;

        -- Test 12: i0 = 1, i1 = 1, i2 = 0, i3 = 1, s1 = 0, s0 = 1 => Expect out0 = i1 = 1
        i0 <= '1'; i1 <= '1'; i2 <= '0'; i3 <= '1'; s1 <= '0'; s0 <= '1';
        wait for 10 ns;

        -- Test 13: i0 = 1, i1 = 0, i2 = 0, i3 = 1, s1 = 1, s0 = 1 => Expect out0 = i3 = 1
        i0 <= '1'; i1 <= '0'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '1';
        wait for 10 ns;

        -- 14: Random: i0 = 0, i1 = 0, i2 = 1, i3 = 1, s1 = 1, s0 = 0 => Expect out0 = i2 = 1
        i0 <= '0'; i1 <= '0'; i2 <= '1'; i3 <= '1'; s1 <= '1'; s0 <= '0';
        wait for 10 ns;

        -- i0 = 0, i1 = 1, i2 = 1, i3 = 1, s1 = 0, s0 = 0 => Expect out0 = i0 = 0
        i0 <= '0'; i1 <= '1'; i2 <= '1'; i3 <= '1'; s1 <= '0'; s0 <= '0';
        wait for 10 ns;

        -- End of test
        wait;
    end process;
end testbench;
