library ieee;
use ieee.std_logic_1164.all;

entity D_FlipFlop is
    port(
        Clk : in  std_logic;
        D   : in  std_logic;
        Q   : out std_logic
    );
end D_FlipFlop;

architecture structural of D_FlipFlop is

    signal master_out : std_logic;  -- Master latch output.

begin
    --------------------------------------
    -- Latch1: open when the clock is LOW
    --------------------------------------
    master_latch: entity work.D_Latch(gate_level)
        port map(
            En => not Clk,
            D  => D,
            Q  => master_out
        );

    ----------------------------------------
    -- Latch 2: open when the clock is HIGH
    ----------------------------------------
    slave_latch: entity work.D_Latch(gate_level)
        port map(
            En => Clk,
            D  => master_out,
            Q  => Q
        );

end structural;
