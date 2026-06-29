library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity Counter is
  port (
    clk         : in  std_logic;
    reset       : in  std_logic;
    en          : in  std_logic;
    counter_out : out integer
  );
end entity;

architecture Behavioral of Counter is

  ---------------------------------
  -- Internal Signal Declaration --
  ---------------------------------
  signal count : integer := 0;

begin

  process (clk)
  begin
    if falling_edge(clk) then
      if reset = '1' then
        count <= 0;
      elsif en = '1' then
        count <= count + 1;
      end if;
    end if;
  end process;

  counter_out <= count;

end architecture;

-----------------------
-- Testbench Counter --
-----------------------

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity tb_Counter is
end entity;

architecture test of tb_Counter is

  ---------------------------
  -- Constants and Signals --
  ---------------------------
  constant PERIOD : time := 10 ns; -- Clock period.

  signal clk, reset, en : std_logic := '0';
  signal counter_out    : integer   := 0;

  -- Displays the expected value in the waveform window.
  signal expected_signal : integer := 0;

begin

  ----------------------
  -- Instance of Counter.
  ----------------------
  uut: entity work.Counter(Behavioral) port map (
    clk         => clk,
    reset       => reset,
    en          => en,
    counter_out => counter_out
  );

  ------------------------------------------
  -- Clock Process: Generates a 10 ns period.
  -------------------------------------------

  clk_proc: process
  begin
    while true loop
      clk <= '1';
      wait for PERIOD / 2;
      clk <= '0';
      wait for PERIOD / 2;
    end loop;
  end process;

  ----------------------------------------------------
  -- Process to Calculate and Update, expected_signal.
  ----------------------------------------------------

  expected_calc: process (clk)
    variable exp_val : integer := 0; -- Variable for internal calculation
  begin
    if falling_edge(clk) then
      if reset = '1' then
        exp_val := 0;
      elsif en = '1' then
        exp_val := exp_val + 1;
      end if;
      expected_signal <= exp_val;
    end if;
  end process;

  -------------------
  -- Process: Tests--
  -------------------

  stim_proc: process
  begin
    -------------------------------------------------
    -- Hold reset='1' for at least two falling edges.
    -------------------------------------------------
    reset <= '1';
    en <= '1';
    wait until falling_edge(clk); -- 1st falling edge with reset='1'
    wait until falling_edge(clk); -- 2nd falling edge
    assert (counter_out = expected_signal)
      report "1 failed: Counter should be 0 after reset."
      severity error;

    -------------------------------------------------------------
    -- Release reset, keep en='1', counter should start counting.
    -------------------------------------------------------------
    reset <= '0';
    wait until falling_edge(clk);
    assert (counter_out = expected_signal)
      report "2 failed: Counter mismatch."
      severity error;

    -----------------------------------
    -- Let the counter run for a while.
    -----------------------------------
    wait for 50 ns; -- Some extra clock cycles.
    wait until falling_edge(clk);
    assert (counter_out = expected_signal)
      report "3 failed: Counter mismatch after 50 ns."
      severity error;

    -------------------------------------------------
    -- Disable enable => counter should not increment
    -------------------------------------------------
    en <= '0';
    wait until falling_edge(clk);
    assert (counter_out = expected_signal)
      report "4 failed: Counter should not increment when en='0'."
      severity error;

    -------------------
    -- Set en='1' again
    -------------------
    en <= '1';
    wait until falling_edge(clk);
    assert (counter_out = expected_signal)
      report "5 failed: Counter mismatch after re-enable."
      severity error;

    -------------------
    -- Test reset again
    -------------------
    reset <= '1';
    wait until falling_edge(clk);
    wait until falling_edge(clk);
    assert (counter_out = expected_signal)
      report "6 failed: Counter should be 0 after second reset."
      severity error;

    reset <= '0';
    wait for 30 ns;

    report "All tests completed." severity note;

    ---------------------------------
    -- Allow simulation to run longer
    ---------------------------------
    wait for 1 us;
    report "Ending simulation." severity note;
    wait;
  end process;

end architecture;
