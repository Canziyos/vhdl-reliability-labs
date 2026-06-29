library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.math_real.all;
  use IEEE.numeric_std.all;

entity fault_location_generator is
  generic (
    fault_probability : real;
    seed              : positive
  );
  port (
    clk            : in  std_logic;
    fault_location : out std_logic_vector(3 downto 0)
  );
end entity;

architecture Behavioral of fault_location_generator is

begin
  process (clk)
    variable seed1, seed2 : positive;
    variable rand         : real;
  begin
    if rising_edge(clk) then
      seed1 := seed1 + seed;
      seed2 := seed2 + 2 * seed + 1;
      uniform(seed1, seed2, rand);
      if (rand < fault_probability) then
        seed1 := seed1 + seed;
        seed2 := seed2 + 2 * seed + 1;
        uniform(seed1, seed2, rand);
        fault_location <= std_logic_vector(to_unsigned(integer(floor(rand * real(11.0))), 4));
      else
        fault_location <= "1111";
      end if;
    end if;
  end process;
end architecture;
library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.math_real.all;

entity tb is
end entity;

architecture tb_arch of tb is
  component fault_location_generator is
    generic (
      fault_probability : real;
      seed              : positive
    );
    port (
      clk            : in  std_logic;
      fault_location : out std_logic_vector(3 downto 0)
    );
  end component;

  signal clk                                               : std_logic := '0';
  signal fault_location1, fault_location2, fault_location3 : std_logic_vector(3 downto 0);
begin
  clk <= not clk after 10 ps;

  INST1: fault_location_generator generic map (0.5, 1) port map (clk, fault_location1);
  INST2: fault_location_generator generic map (0.5, 2) port map (clk, fault_location2);
  INST3: fault_location_generator generic map (0.5, 3) port map (clk, fault_location3);
end architecture;
