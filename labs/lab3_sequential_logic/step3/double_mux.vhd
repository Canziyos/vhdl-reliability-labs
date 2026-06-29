library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity double_mux is
    port (
        i3, i2, i1, i0 : in std_logic;
        s1, s0         : in std_logic;
        out1, out0     : out std_logic
    );
end double_mux;

architecture logical of double_mux is
    component Mux4To1Exp is
        port (
            i0, i1, i2, i3 : in std_logic;
            s0, s1         : in std_logic;
            out0           : out std_logic
        );
    end component;

    component Mux4To1Inst is
        port (
            i0, i1, i2, i3 : in std_logic;
            s0, s1         : in std_logic;
            out0           : out std_logic
        );
    end component;

begin
    Mux0: Mux4To1Exp
        port map (
            i0 => i0,
            i1 => i1,
            i2 => i2,
            i3 => i3,
            s0 => s0,
            s1 => s1,
            out0 => out0
        );

    Mux1: Mux4To1Inst
        port map (
            i0 => i0,
            i1 => i1,
            i2 => i2,
            i3 => i3,
            s0 => s0,
            s1 => s1,
            out0 => out1
        );

end logical;
