library ieee;
use ieee.std_logic_1164.all;

entity tb_D_FlipFlop is
end tb_D_FlipFlop;

architecture test of tb_D_FlipFlop is
    signal Clk : std_logic := '0';
    signal D   : std_logic := '0';
    signal Q   : std_logic;
begin

    ----------------------------------
    -- Instantiate the D flip-flop  --
    ----------------------------------
    Latch_Based: entity work.D_FlipFlop(structural)
        port map(
            Clk => Clk,
            D   => D,
            Q   => Q
        );
        
    ----------------------------------
    -- Instantiate the D flip-flop  --
    ----------------------------------
    Behavioral: entity work. d_flip_flop(Behavioral)
        port map(
            Clk => Clk,
            D   => D,
            Q   => Q
        );

    ------------------------------------------------------------
    -- Generate the clock (10 ns period => toggle every 5 ns) --
    ------------------------------------------------------------
    Clk_process: process
    begin
        Clk <= not Clk after 5 ns;
        wait for 5 ns;
    end process;

    ---------------------
    -- Stimulus for D  --
    ---------------------
    -- Our clock period is 10, rising edges at 5 , 15 ns, .. .
    -- If we set D <= '1' at time 2 ns, well before the rising edge at 5 ns,
    -- then Q should become '1' right at 5 ns.
    
    stim_proc: process
    begin
        -- Wait a little, then set D=1 right before the rising edge at 5 ns.
        wait for 2 ns;  
        D <= '1';
    
        wait for 10 ns;
        D <= '0';
        -- Now Q should become 0 at the 15 ns rising edge.
        
        
        -- 2nd cykle.
        -- Wait another 10 ns (this goes beyond the next edge at 25 ns)
        wait for 10 ns;
        D <= '1';  
        -- Q will become 1 at the 25 ns rising edge.

        -- Wait another 10 ns (this carries us to 35 ns)
           wait for 10 ns;  
        D <= '0';
        -- Q will become 0 at the 35 ns rising edge.
        
        --------
      --| done |
        --------
        wait;
    end process;
    

end test;
