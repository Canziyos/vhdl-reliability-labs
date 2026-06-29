library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity Comparator is
  ----------------------------
  -- Generic n-bit Comparator.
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
  --------------------
  -- Comparator Logic.
  --------------------
  cmp_out <= '1' when cmp_in1 /= cmp_in2 else '0';
end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity tb_Comparator is
end entity;

architecture Behavioral of tb_Comparator is

  ---------------------------
  -- Constants and Signals --
  ---------------------------
  constant n : natural := 4;
  signal cmp_in1, cmp_in2   : std_logic_vector(n - 1 downto 0);
  signal cmp_out_behavioral : std_logic;
  signal expected_value     : std_logic;

begin

  -----------------------
  -- Testbench Counter --
  --------------------#--
  uut_behavioral: entity work.Comparator(Behavioral) generic map (n => n) port map (
    cmp_in1 => cmp_in1,
    cmp_in2 => cmp_in2,
    cmp_out => cmp_out_behavioral
  );

  -----------------
  -- Process: Tests
  -----------------
  process
  begin

    -- 1.
    cmp_in1 <= "0000";
    cmp_in2 <= "0000";
    expected_value <= '0';
    wait for 10 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 1 failed"
      severity error;

    -- 2.
    cmp_in1 <= "0110";
    cmp_in2 <= "1100";
    expected_value <= '1';
    wait for 10 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 2 failed"
      severity error;

    -- 3.
    cmp_in1 <= "1010";
    cmp_in2 <= "1010";
    expected_value <= '0';
    wait for 10 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 3 failed"
      severity error;

    -- 4.
    cmp_in1 <= "1111";
    cmp_in2 <= "0000";
    expected_value <= '1';
    wait for 10 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 4 failed"
      severity error;

    -- 5.
    cmp_in1 <= "0110";
    cmp_in2 <= "0110";
    expected_value <= '0';
    wait for 10 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 5 failed"
      severity error;

    -- 6.
    cmp_in1 <= "0010";
    cmp_in2 <= "0100";
    expected_value <= '1';
    wait for 20 ns;
    assert cmp_out_behavioral = expected_value
      report "Test 6 failed"
      severity error;

    -----------------------
    -- Simulation Complete.
    -----------------------
    report "All passed." severity note;
    wait;
  end process;

end architecture;
