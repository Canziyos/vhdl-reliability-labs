library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity reset_generator is
  Port (
    clk : in std_logic;
    reset_n : out std_logic
  );
end reset_generator;

architecture Behavioral of reset_generator is
  signal waiting_cycles : natural := 0;
  constant MAX_COUNT : natural := 100000;
  signal reset_n_reg : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if waiting_cycles < MAX_COUNT then
        reset_n_reg <= '0';
        waiting_cycles <= waiting_cycles + 1;
      else
        reset_n_reg <= '1';
      end if;
    end if;
  end process;

  reset_n <= reset_n_reg;
end Behavioral;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Debouncer component
entity btnC_debouncer is
  Port (
    clk, btnC, reset_n : in std_logic;
    result : out std_logic
  );
end btnC_debouncer;

architecture Behavioral of btnC_debouncer is
    constant CLK_FREQ : integer := 100000000; -- (for reference, not computed).
    constant STABLE_TIME : integer := 10;     -- (for reference, not computed).
    constant DEBOUNCE_COUNT : integer := 1000000; -- precomputed value.


    signal counter : integer range 0 to DEBOUNCE_COUNT := 0;
    signal btnC_stable : std_logic := '0';

begin
    process(clk, reset_n)
    begin
        if reset_n = '0' then
            counter <= 0;
            btnC_stable <= '0';
        elsif rising_edge(clk) then
            if btnC /= btnC_stable then
                if counter < DEBOUNCE_COUNT then
                    counter <= counter + 1;
                else
                    btnC_stable <= btnC;
                    counter <= 0;
                end if;
            else
                counter <= 0;
            end if;
        end if;
    end process;

    result <= btnC_stable;
end Behavioral;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Toggle Process
entity toggle_process is
  Port (
    clk    : in std_logic;
    result : in std_logic;
    led    : out std_logic_vector(15 downto 0)
  );
end toggle_process;

architecture Behavioral of toggle_process is
    signal led_state : std_logic_vector(15 downto 0) := (others => '0');
    signal prev_result : std_logic := '0';

begin
    process(clk)
    begin
        if rising_edge(clk) then
            if result = '1' and prev_result = '0' then
                led_state <= not led_state;
            end if;
            prev_result <= result;
        end if;
    end process;

    led <= led_state;
end Behavioral;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Top-level module (structural)
entity Task_1 is
    port (
        clk  : in std_logic;
        btnC : in std_logic;
        led  : out std_logic_vector(15 downto 0)
    );
end Task_1;

architecture Structural of Task_1 is
    signal reset_n_gen_to_deb    : std_logic;
    signal result_deb_to_toggle : std_logic;

begin
    Reset_Gen : entity work.reset_generator
        port map (
            clk     => clk,
            reset_n => reset_n_gen_to_deb
        );

    Btn_Debounce : entity work.btnC_debouncer
        port map (
            clk     => clk,
            btnC    => btnC,
            reset_n => reset_n_gen_to_deb,
            result  => result_deb_to_toggle
        );

    Toggle_Logic : entity work.toggle_process
        port map (
            clk    => clk,
            result  => result_deb_to_toggle,
            led     => led
        );

end Structural;


