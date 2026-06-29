-- Library declaration
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_double_mux is
end tb_double_mux;

architecture Behavioral of tb_double_mux is
    -- Declare the component for the Device Under Test (DUT)
    component double_mux is
        port (
            i3, i2, i1, i0 : in std_logic;  -- Inputs
            s1, s0         : in std_logic;  -- Control inputs
            out1, out0     : out std_logic  -- Outputs
        );
    end component;

    -- Declare signals to connect to the DUT
    signal i3, i2, i1, i0 : std_logic;  -- Inputs
    signal s1, s0         : std_logic;  -- Control signals
    signal out1, out0     : std_logic;  -- Outputs

begin
    -- Instantiate the DUT
    DUT: double_mux
        port map (
            i3 => i3,
            i2 => i2,
            i1 => i1,
            i0 => i0,
            s1 => s1,
            s0 => s0,
            out1 => out1,
            out0 => out0
        );

    -- Test process to apply stimulus and verify outputs
    process is
    begin

        -- Case 1: S1 = 0, S0 = 0, out0 = I0, out1 = I0.
        i0 <= '1'; i1 <= '0'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '0'; 
        wait for 10 ns;
        assert (out0 = out1) report "Mismatch: out0 /= out1" severity failure;

        -- Case 2: S1 = 0, S0 = 1, out0 = I1, out1 = I1.
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '1'; 
        wait for 10 ns;

        -- Case 3: S1 = 1, S0 = 0, out0 = I2, out1 = I2
        i0 <= '0'; i1 <= '0'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '0'; 
        wait for 10 ns;
        -- assert (out0 = out1) report "Mismatch: out0 /= out1" severity failure;

        -- Case 4: S1 = 1, S0 = 1, out0 = I3, out1 = I3
        i0 <= '0'; i1 <= '0'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '1'; 
        wait for 10 ns;

        -- Case 5: S1 = 0, S0 = 0
        i0 <= '1'; i1 <= '1'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '0'; 
        wait for 10 ns;

        -- Case 6: S1 = 0, S0 = 1
        i0 <= '0'; i1 <= '1'; i2 <= '1'; i3 <= '0'; s1 <= '0'; s0 <= '1'; 
        wait for 10 ns;

        -- Case 7: S1 = 1, S0 = 0
        i0 <= '1'; i1 <= '0'; i2 <= '1'; i3 <= '1'; s1 <= '1'; s0 <= '0'; 
        wait for 10 ns;

        -- Case 8: S1 = 1, S0 = 1
        i0 <= '1'; i1 <= '1'; i2 <= '1'; i3 <= '1'; s1 <= '1'; s0 <= '1'; 
        wait for 10 ns;

        -- Case 9: All inputs low.
        i0 <= '0'; i1 <= '0'; i2 <= '0'; i3 <= '0'; s1 <= '0'; s0 <= '0'; 
        wait for 10 ns;

        -- Case 10.
        i0 <= '1'; i1 <= '0'; i2 <= '1'; i3 <= '0'; s1 <= '0'; s0 <= '1'; 
        wait for 10 ns;

        -- Case 11
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '0'; 
        wait for 10 ns;

        -- Case 12
        i0 <= '1'; i1 <= '0'; i2 <= '0'; i3 <= '1'; s1 <= '1'; s0 <= '1'; 
        wait for 10 ns;
        assert (out0 = out1) report "Mismatch: out0 /= out1" severity failure;

        -- Case 13
        i0 <= '0'; i1 <= '0'; i2 <= '1'; i3 <= '1'; s1 <= '1'; s0 <= '0'; 
        wait for 10 ns;
        assert (out0 = out1) report "Mismatch: out0 /= out1" severity failure;

        -- 14
        i0 <= '0'; i1 <= '1'; i2 <= '0'; i3 <= '1'; s1 <= '0'; s0 <= '0'; 
        wait for 10 ns;
        assert (out0 = out1) report "Mismatch: out0 /= out1" severity failure;

        -- 15
        i0 <= '1'; i1 <= '1'; i2 <= '1'; i3 <= '0'; s1 <= '1'; s0 <= '1'; 
        wait for 10 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;
