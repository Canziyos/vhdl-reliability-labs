library ieee;
use ieee.std_logic_1164.all;

entity D_Latch is
    port(
        En : in  std_logic;
        D  : in  std_logic;
        Q  : out std_logic
    );
end D_Latch;

architecture gate_level of D_Latch is
    -- Internal signals
    signal Q_int : std_logic;  -- The latch state.
    signal S     : std_logic;  -- active-low "set".
    signal R     : std_logic;  -- active-low "reset".
    signal Q_bar : std_logic;
begin
    --------------------------
    -- NAND-latch for D-latch: 
    -- S = NOT (En AND D)
    -- R = NOT (En AND NOT(D))
    --------------------------
    S <= not (En and D);
    R <= not (En and (not D));

    ----------------------------
    -- Cross-coupled NAND latch:
    -- Q_int = NOT (S AND Q_bar)
    -- Q_bar = NOT (R AND Q_int)
    ----------------------------
    Q_int <= not (S and Q_bar);
    Q_bar <= not (R and Q_int);

    ------------------------------
    -- Drive the output from Q_int
    ------------------------------
    Q <= Q_int;

end gate_level;
