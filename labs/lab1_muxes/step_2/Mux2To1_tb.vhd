library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2To1_tb is
-- No ports for the testbench.
end Mux2To1_tb;

architecture testbench of Mux2To1_tb is
    -- Component declaration of the multiplexer.
    component Mux2To1
        Port (
            i1    : in STD_LOGIC;
            i0    : in STD_LOGIC;
            s0    : in STD_LOGIC;
            out0  : out STD_LOGIC
        );
    end component;

    -- Signals for ports (wires)
    signal i1, i0, s0, out0 : std_logic;

begin
    -- Instantiate the 2-to-1 multiplexer.
    -- Unit Under Test.
    uut: Mux2To1
        port map (
            i1 => i1,
            i0 => i0,
            s0 => s0,
            out0 => out0
        );

    -- Test process.
    process
    begin
        -- Apply test cases.
        i1 <= '0'; i0 <= '0'; s0 <= '0'; wait for 10 ns;  -- Test 1: i0 should be selected
        i1 <= '0'; i0 <= '1'; s0 <= '0'; wait for 10 ns;  -- Test 2: i0 should be selected
        i1 <= '1'; i0 <= '0'; s0 <= '1'; wait for 10 ns;  -- Test 3: i1 should be selected
        i1 <= '1'; i0 <= '1'; s0 <= '1'; wait for 10 ns;  -- Test 4: i1 should be selected

        -- End simulation.
        wait;
    end process;

end testbench;
