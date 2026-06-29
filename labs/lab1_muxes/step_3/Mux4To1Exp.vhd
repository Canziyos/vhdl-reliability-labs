library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux4To1Exp is
    port(
        i0, i1, i2, i3 : in std_logic;  -- Inputs (i3 is MSB, i0 is LSB)
        s0, s1         : in std_logic;  -- Select lines
        out0           : out std_logic  -- Output
    );
end Mux4To1Exp;

architecture logical of Mux4To1Exp is
    -- Internal signals to store intermediate values.
    signal temp0, temp1, temp2, temp3 : std_logic; -- For each input condition
begin
    -- Logic breakdown according to select lines
    temp0 <= i0 AND NOT s1 AND NOT s0; -- i0 when s1=0, s0=0
    temp1 <= i1 AND NOT s1 AND s0;     -- i1 when s1=0, s0=1
    temp2 <= i2 AND s1 AND NOT s0;     -- i2 when s1=1, s0=0
    temp3 <= i3 AND s1 AND s0;         -- i3 when s1=1, s0=1

    -- Combine all results.
    out0 <= temp0 OR temp1 OR temp2 OR temp3;
end logical;
