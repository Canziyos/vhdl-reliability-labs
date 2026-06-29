library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity d_flip_flop is
    port (
        Clk : in  std_logic;
        D   : in  std_logic;
        Q   : out std_logic
    );
end entity;

architecture Behavioral of d_flip_flop is
    signal Q_int : std_logic := '0'; -- Internal signal to store Q state
begin
    process(Clk)
    begin
        -- Detect positive edge.
        if (Clk'event and Clk = '1') then
            Q_int <= D; -- Update internal signal with D.
        end if;
    end process;

    -- Assign internal signal to output Q.
    Q <= Q_int;

end architecture;
