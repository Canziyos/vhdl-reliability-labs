library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_double_mux_with_lfsr is
end entity;

architecture test of tb_double_mux_with_lfsr is

    constant CLK_Per : time := 10 ns;

    -- Signals for LFSR
    signal Clk     : std_logic := '0';
    signal seed_en : std_logic := '0';
    signal seed_in : std_logic := '0';
    signal data_out: std_logic_vector(5 downto 0); -- 6-bit LFSR output.

    -- Signals for double_mux
    signal s1, s0 : std_logic;
    signal i3, i2, i1, i0 : std_logic;
    signal out0, out1 : std_logic;

    -- A random seed pattern (not all zeros)
    signal random_seed: std_logic_vector(5 downto 0) := "101011";

begin

    -- Instantiate the 6-bit LFSR
    LFSR_UUT: entity work.lfsr_nbit(structural)
        generic map(n => 6)
        port map(
            Clk     => Clk,
            seed_en => seed_en,
            seed_in => seed_in,
            data_out=> data_out
        );

    -- Instantiate the double_mux
    MUX_UUT: entity work.double_mux(logical)
        port map(
            i3 => data_out(3),
            i2 => data_out(2),
            i1 => data_out(1),
            i0 => data_out(0),
            s1 => data_out(5),
            s0 => data_out(4),
            out0 => out0,
            out1 => out1
        );

    -- Clock process
    Clk_process: process
    begin
        for i in 0 to 99 loop  -- Generates 100 clock cycles.
            Clk <= '0';
            wait for CLK_Per/2;
            Clk <= '1';
            wait for CLK_Per/2;
        end loop;
        wait;  
    end process;

    -- Seeding and test process
    stim_proc: process
    begin
        -- Seeding Phase: Load 6-bit seed (LSB first)
        seed_en <= '1';
        for i in 5 downto 0 loop
            seed_in <= random_seed(i);
            wait until Clk = '1';
        end loop;

        -- End seeding, start LFSR operation
        seed_en <= '0';
        seed_in <= '0';

        -- Let LFSR generate outputs.
        wait for 500 ns; 

        -- End sim.
        report "Simulation finished" severity note;
        std.env.stop;
    end process;

end architecture;
