library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux4To1Inst is
    Port (
        i0   : in std_logic;
        i1   : in std_logic;
        i2   : in std_logic;
        i3   : in std_logic;
        s0   : in std_logic;
        s1   : in std_logic;
        out0 : out std_logic
    );
end Mux4To1Inst;

architecture Structural of Mux4To1Inst is
    -- Component declaration for the 2-to-1.
    component Mux2To1
        Port (
            i1   : in std_logic;
            i0   : in std_logic;
            s0   : in std_logic;
            out0 : out std_logic
        );
    end component;

    -- Internal signals to connect the multiplexers.
    signal mux1_out, mux2_out : std_logic;

begin
    -- Instantiate the first 2-to-1 multiplexer to select between i0 and i1.
    mux1: Mux2To1 port map(
        i1   => i1,
        i0   => i0,
        s0   => s0,
        out0 => mux1_out
    );

    -- Instantiate the second 2-to-1 multiplexer to select between i2 and i3.
    mux2: Mux2To1 port map(
        i1   => i3,
        i0   => i2,
        s0   => s0,
        out0 => mux2_out
    );

    -- The third one is to select between mux1_out and mux2_out.
    mux3: Mux2To1 port map(
        i1   => mux2_out,
        i0   => mux1_out,
        s0   => s1,
        out0 => out0
    );

end Structural;
