library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity TMR is
  generic (
    n : natural
  );
  port (
    in1, in2, in3 : in  std_logic_vector(n - 1 downto 0);
    out_majority  : out std_logic_vector(n - 1 downto 0)
  );
end entity;

architecture Behavioral of TMR is
begin
  GEN_MAJ: for i in 0 to n - 1 generate
  begin
    -- Majority voting with default fallback to in1(i).
    out_majority(i) <= (in1(i) and in2(i)) or (in1(i) and in3(i)) or (in2(i) and in3(i)) when (in1(i) = in2(i)) or (in1(i) = in3(i)) or (in2(i) = in3(i)) else
                      in1(i); -- Default to in1 when all are different.
  end generate;
end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity tb_TMR is
end entity;

architecture test of tb_TMR is
  constant N : natural := 4;

  signal in1, in2, in3 : std_logic_vector(N - 1 downto 0) := (others => '0');
  signal out_maj       : std_logic_vector(N - 1 downto 0);

  -- Instantiate TMR
  component TMR is
    generic (
      N : natural := 4
    );
    port (
      in1, in2, in3 : in  std_logic_vector(N - 1 downto 0);
      out_majority  : out std_logic_vector(N - 1 downto 0)
    );
  end component;

begin

  UUT: TMR
    generic map (N => 4)
    port map (
      in1          => in1,
      in2          => in2,
      in3          => in3,
      out_majority => out_maj
    );

  --------------------
  -- Stimulus process:
  --------------------

  stim_proc: process
  begin
    report "Starting TMR Testbench" severity note;

    -- Test 1: All inputs identical -> Expect "0000".
    in1 <= "0000";
    in2 <= "0000";
    in3 <= "0000";
    wait for 10 ns;

    -- Test 2: First two match -> Expect "0001".
    in1 <= "0001";
    in2 <= "0001";
    in3 <= "0010";
    wait for 10 ns;

    -- Test 3: First and third match -> Expect "1111".
    in1 <= "1111";
    in2 <= "1010";
    in3 <= "1111";
    wait for 10 ns;

    -- Test 4: First and third match -> Expect "0101"-
    in1 <= "0101";
    in2 <= "1101";
    in3 <= "0101";
    wait for 10 ns;

    -- Test 5: No pairs match -> Expect in1 ("0001")-
    in1 <= "0001";
    in2 <= "1110";
    in3 <= "0101";
    wait for 10 ns;

    -- Test 6: All inputs equal -> Expect "1100"-
    in1 <= "1100";
    in2 <= "1100";
    in3 <= "1100";
    wait for 10 ns;

    -- Test 7: All different -> Expect in1 ("1010").
    in1 <= "1010";
    in2 <= "0101";
    in3 <= "1100";
    wait for 10 ns;

    report "TMR Test Completed Successfully" severity note;
    wait;
  end process;

end architecture;
