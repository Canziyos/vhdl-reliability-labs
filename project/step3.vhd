library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Counter is
  Port (
    clk : in  std_logic;
    reset : in std_logic;
    en : in std_logic;
    counter_out : out integer
  );
end Counter;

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

end Behavioral;


library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity Comparator is
  ----------------------------
  -- Generic n-bit Comparator
  ----------------------------
  generic (n : natural);
  port (
    cmp_in1 : in  std_logic_vector(n - 1 downto 0);
    cmp_in2 : in  std_logic_vector(n - 1 downto 0);
    cmp_out : out std_logic -- Output: 1 if inputs differ, 0 otherwise.
  );
end entity;

architecture Behavioral of Comparator is
begin
  -------------------
  -- Comparator Logic
  --------------------
  -- The comparison is performed on the entire vector at once using `/=`.  
  -- We could compare each bit individually, e.g., like this:  
  -- cmp_out <= '1' when (or_reduce(cmp_in1 xor cmp_in2)) = '1' else '0'; 

  -- Why not use the pre_exsisting method since it is available!?
  cmp_out <= '1' when cmp_in1 /= cmp_in2 else '0';
end architecture;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Inequality_Counter is
  generic (
    n : natural := 4
  );
  port (
    clk, reset : in std_logic;
    in1, in2   : in std_logic_vector(n-1 downto 0);
    ineq_counter_out : out integer
  );
end entity;

architecture Behavioral of Inequality_Counter is

  -------------------
  -- Internal Signals
  -------------------
  signal cmp_out_sig: std_logic;  -- Comparator output.

begin

  ----------------------
  -- Comparator Instance
  ----------------------
  comparator_inst : entity work.Comparator
    generic map ( n => n )
    port map(
      cmp_in1 => in1,
      cmp_in2 => in2,
      cmp_out => cmp_out_sig
    );

  ------------------------
  -- Counter Instance
  ------------------------
  counter_inst : entity work.Counter
    port map(
      clk => clk,
      reset => reset,
      en => cmp_out_sig,
      counter_out => ineq_counter_out
    );

end Behavioral;

--##############################--
-- Testbench Inequality_Counter --
--##############################--
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Inequality_Counter is
end tb_Inequality_Counter;

architecture Behavioral of tb_Inequality_Counter is

  -- Constant and signal declarations
  constant n : natural := 4;  -- Comparator bit-width.
  signal clk : std_logic := '0';
  signal reset : std_logic := '1'; -- Default reset state.
  signal in1, in2 : std_logic_vector(n-1 downto 0) := (others => '0');
  signal ineq_counter_out : natural;  -- Output count

begin

  -- Instantiate.
  uut : entity work.Inequality_Counter
    generic map ( n => n )
    port map (
      clk => clk,
      reset => reset,
      in1 => in1,
      in2 => in2,
      ineq_counter_out => ineq_counter_out
    );

  -- Clock generation process.
  process
  begin
    while now < 2 ms loop
      clk <= '0';
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;  
    end loop;
    wait;
  end process;
    
  -- Process for initial test cases.
  process
    variable cycle_count: integer := 0;
  begin
    -- Reset active.
    wait for 20 ns;
    reset <= '0';

    -- Fixed test cases to validate before dynamic simulation.
    report "Starting fixed test cases..." severity note;

    wait until rising_edge(clk);
    in1 <= "0001"; in2 <= "0001";  -- No increment expected.
    wait until rising_edge(clk);
    in1 <= "0010"; in2 <= "0001";  -- Counter should increment.
    wait until rising_edge(clk);
    in1 <= "0011"; in2 <= "0011";  -- No increment expected
    wait until rising_edge(clk);
    in1 <= "0100"; in2 <= "1100";  -- Counter should increment.
    wait until rising_edge(clk);
    in1 <= "0110"; in2 <= "0110";  -- No increment expected.
    wait until rising_edge(clk);
    in1 <= "1000"; in2 <= "1001";  -- Counter should increment

    report "Fixed test cases completed. Starting dynamic test..." severity note;
    
    while true loop
      wait until rising_edge(clk); 
      cycle_count := cycle_count + 1;

      -- Fast changes (counter should increase quickly)
      if cycle_count < 50000 then
        in1 <= std_logic_vector'("0101");
        in2 <= std_logic_vector'("1010");

      -- Phase 2: No changes (counter should not increase).
      elsif cycle_count < 100000 then
        in1 <= "1010";  
        in2 <= "1010";  

      -- Slow changes.
      elsif cycle_count < 150000 then
        if cycle_count mod 1000 = 0 then
          in1 <= std_logic_vector'("0111");
          in2 <= std_logic_vector'("1001");
        end if;

      -- Alternating between counting and idle.
      else
        if cycle_count mod 5000 < 2500 then
          in1 <= "0110";  
          in2 <= "1100";  
        else
          in1 <= "0011";  
          in2 <= "0011";  
        end if;
      end if;
    end loop;
  end process;

  -- Track inequality counter value over time.
  process
    variable cycle_count: integer := 0;
  begin
    wait until rising_edge(clk);
    cycle_count := cycle_count + 1;

    if (cycle_count mod 20000 = 0) then
      report "Cycle: " & integer'image(cycle_count)
             & "  Ineq_Counter: " & integer'image(ineq_counter_out);
    end if;

    if cycle_count > 200000 then
      report "Reached 200000 cycles. Stopping simulation." severity note;
      wait;
    end if;
  end process;

end Behavioral;

