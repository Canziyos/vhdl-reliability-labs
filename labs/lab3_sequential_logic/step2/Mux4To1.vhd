library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux4To1 is
    port(
        i0, i1, i2, i3: in std_logic;  -- Inputs
        s0, s1: in std_logic;          -- Select lines.
        out0: out std_logic            -- Output.
    );
end Mux4To1;

architecture logical of Mux4To1 is
begin
    out0 <= (i0 AND NOT s1 AND NOT s0) OR  -- Select i0 when s1=0, s0=0.
            (i1 AND NOT s1 AND s0) OR      -- Select i1 when s1=0, s0=1.
            (i2 AND s1 AND NOT s0) OR      -- Select i2 when s1=1, s0=0.
            (i3 AND s1 AND s0);            -- Select i3 when s1=1, s0=1
end logical;
