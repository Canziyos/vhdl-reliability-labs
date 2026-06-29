library ieee;
use ieee.std_logic_1164.all;

entity tb_lfsr_nbit is
end entity;

architecture test of tb_lfsr_nbit is

    constant CLK_Per : time := 10 ns;

    -- Signals to drive
    signal Clk     : std_logic := '0';
    signal seed_en : std_logic := '0';
    signal seed_in : std_logic := '0';

    -- Output from LFSR
    signal data_out: std_logic_vector(7 downto 0);
    
    -- A random seed pattern (not all zeros):
    signal random_seed: std_logic_vector(7 downto 0) := "11010101";

begin

    -- Instantiate our 8-bit LFSR
    UUT: entity work.lfsr_nbit(structural)
        generic map(
            n => 8
        )
        port map(
            Clk     => Clk,
            seed_en => seed_en,
            seed_in => seed_in,
            data_out=> data_out
        );
        
    -- Clock generation
    process
    begin
        while true loop
            Clk <= '0';
            wait for CLK_PER/2;
            Clk <= '1';
            wait for CLK_PER/2;
        end loop;
    end process;

    -- Test stimulus
    stim_proc: process
    begin
        --------------------------------------------------
        -- Seeding phase: set seed_en='1' (8 cycles),
        -- and feed each bit of random_seed (defined earlier).
        --------------------------------------------------
        -- Seeding phase: Load bits from MSB to LSB
        seed_en <= '1';
        for i in 7 downto 0 loop
            seed_in <= random_seed(i);
            wait for CLK_Per;
        end loop;

        ------------------------------------------------------
        -- End seeding: set seed_en='0'.
        -- Now the LFSR runs in pseudo-random mode (hopefully).
        ------------------------------------------------------
        seed_en <= '0';
        seed_in <= '0';  -- doesn't matter anymore
        wait for 200 ns; -- let LFSR generate.

        -- End sim
        wait;
    end process;

end architecture;
