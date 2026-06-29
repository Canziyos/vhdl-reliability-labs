library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2To1 is
    Port ( 
        i1    : in STD_LOGIC;
        i0    : in STD_LOGIC;
        s0    : in STD_LOGIC;
        out0  : out STD_LOGIC
    );
end Mux2To1;

architecture logical of Mux2To1 is
begin
    -- Concurrent signal assignment.
    out0 <= (not s0 and i0) or (s0 and i1);
end logical;
