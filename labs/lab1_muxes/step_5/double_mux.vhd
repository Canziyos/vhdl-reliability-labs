library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity double_mux is
    port (
        i3, i2, i1, i0 : in std_logic;  -- Inputs for both multiplexers.
        s1, s0         : in std_logic;  -- Select lines (both multiplexers)
        out1, out0     : out std_logic  -- Outputs for Mux1 and Mux0.
    );
end double_mux;

architecture logical of double_mux is
    -- Declaration of the Mux4To1Exp (from Step 3).
    component Mux4To1Exp is
        port (
            i0, i1, i2, i3 : in std_logic;  
            s0, s1         : in std_logic;
            out0           : out std_logic
        );
    end component;

    -- Declare the Mux4To1Inst (from Step 4).
    component Mux4To1Inst is
        port (
            i0, i1, i2, i3 : in std_logic;  -- Inputs
            s0, s1         : in std_logic;  -- Select lines
            out0           : out std_logic  -- Output
        );
    end component;

begin
    -- Instantiate the multiplexer from Step 3 as Mux0.
    Mux0: Mux4To1Exp
        port map (
            i0 => i0,      -- Connect i0 to Mux0's i0
            i1 => i1,      -- i1 to Mux0's i1.
            i2 => i2,      -- i2 to Mux0's i2.
            i3 => i3,      -- i3 to Mux0's i3.
            s0 => s0,      -- s0 to Mux0's s0.
            s1 => s1,      -- s1 to Mux0's s1.
            out0 => out0   -- Connect Mux0's output to out0.
        );

    -- Instantiate the multiplexer from Step 4 as Mux1.
    Mux1: Mux4To1Inst
        port map (
            i0 => i0,      -- Connect i0 to Mux1's i0.
            i1 => i1,      -- Connect i1 to Mux1's i1.
            i2 => i2,      -- Connect i2 to Mux1's i2.
            i3 => i3,      -- Connect i3 to Mux1's i3.
            s0 => s0,      -- Connect s0 to Mux1's s0.
            s1 => s1,      -- Connect s1 to Mux1's s1.
            out0 => out1   -- Mux1's output to out1.
        );

end logical;
