library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Task_1_tb is
end Task_1_tb;

architecture Behavioral of Task_1_tb is
    signal t_clk  : std_logic := '0';
    signal t_btnC : std_logic := '0';
    signal t_led  : std_logic_vector(15 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instantiate top-level design.
    UUT: entity work.Task_1
        port map (
            clk  => t_clk,
            btnC => t_btnC,
            led  => t_led
        );

    -- Clock generation
    clk_gen : process
    begin
        while true loop
            t_clk <= '0'; wait for CLK_PERIOD / 2;
            t_clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Button stimulus
    btn_sim : process
    begin
        wait for 1 ms;
        t_btnC <= '1';
        wait for 15 ms;
        t_btnC <= '0';
        wait for 20 ms;

        t_btnC <= '1';
        wait for 5 ms;
        t_btnC <= '0';
        wait for 20 ms;

        t_btnC <= '1';
        wait for 15 ms;
        t_btnC <= '0';

        wait;
    end process;

end Behavioral;