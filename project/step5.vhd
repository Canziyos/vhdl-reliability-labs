library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

  ----------------------------------------------
  --     Sub-Components - FaultyALUTester     --
  ----------------------------------------------

entity LFSR is
  generic (
    size : positive
  );
  port (
    clk      : in  std_logic;
    reset    : in  std_logic;
    seed_in  : in  std_logic_vector(size - 1 downto 0);
    data_out : out std_logic_vector(size - 1 downto 0)
  );
end entity;

architecture Behavioral of LFSR is
  signal d    : std_logic_vector(size - 1 downto 0) := (others => '1');
  signal dXor : std_logic;

begin
  -- Proper LFSR feedback taps for randomness
  dXor <= d(size - 1) xor d(size - 2) xor d(size - 5) xor d(0);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        d <= seed_in; -- Reset reinitializes the LFSR
      else
        d <= d(size - 2 downto 0) & dXor; -- Left shift (LSB → MSB)
      end if;
    end if;
  end process;

  data_out <= d;

end architecture;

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

library IEEE;
  use IEEE.STD_LOGIC_1164.all;

entity Mux4Bit8To1 is
  port (
    i7   : in  std_logic_vector(3 downto 0);
    i6   : in  std_logic_vector(3 downto 0);
    i5   : in  std_logic_vector(3 downto 0);
    i4   : in  std_logic_vector(3 downto 0);
    i3   : in  std_logic_vector(3 downto 0);
    i2   : in  std_logic_vector(3 downto 0);
    i1   : in  std_logic_vector(3 downto 0);
    i0   : in  std_logic_vector(3 downto 0);
    sel  : in  std_logic_vector(2 downto 0);
    out0 : out std_logic_vector(3 downto 0)
  );
end entity;

architecture Behavioral of Mux4Bit8To1 is
begin
  with sel select
    out0 <= i0                  when "000",
            i1                  when "001",
            i2                  when "010",
            i3                  when "011",
            i4                  when "100",
            i5                  when "101",
            i6                  when "110",
            i7                  when "111",
                (others => '0') when others;
end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity ArithLogic is
  port (
    A, B                                                    : in  unsigned(3 downto 0); -- Two 4-bit inputs.

    -- Eight 4-bit outputs.
    AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero : out unsigned(3 downto 0)
  );
end entity;

architecture Behavioral of ArithLogic is
  -- Intermediate signal for 5-bit addition to handle overflow.
  signal temp_ApB : unsigned(4 downto 0);

begin
  -- A + B with overflow handling-
  temp_ApB <= resize(A, 5) + resize(B, 5);
  AplusB   <= temp_ApB(3 downto 0);

  -- Bitwise operations
  AandB  <= A and B;
  AxorB  <= A xor B;
  AnandB <= not(A and B);

  -- A + 1 operation
  AplusOne <= A + 1;

  -- Pass-through values.
  Ao <= A;
  Bo <= B;

  -- Check if both A and B are zero.
  AllZero <= "0000" when (A = to_unsigned(0, 4) and B = to_unsigned(0, 4)) else "1111";

end architecture;

library ieee;
  use ieee.std_logic_1164.all;

entity FaultInjector is
  port (
    A, B             : in  std_logic_vector(3 downto 0);
    Operation        : in  std_logic_vector(2 downto 0);
    FaultLocation    : in  std_logic_vector(3 downto 0);
    FaultyA, FaultyB : out std_logic_vector(3 downto 0);
    FaultyOp         : out std_logic_vector(2 downto 0)
  );
end entity;

architecture FaultInjector_arch of FaultInjector is
begin
  process (A, B, Operation, FaultLocation)
  begin
    case FaultLocation is
      when "0000" => FaultyA <= A xor "0001";
      when "0001" => FaultyA <= A xor "0010";
      when "0010" => FaultyA <= A xor "0100";
      when "0011" => FaultyA <= A xor "1000";
      when others => FaultyA <= A;
    end case;

    case FaultLocation is
      when "0100" => FaultyB <= B xor "0001";
      when "0101" => FaultyB <= B xor "0010";
      when "0110" => FaultyB <= B xor "0100";
      when "0111" => FaultyB <= B xor "1000";
      when others => FaultyB <= B;
    end case;

    case FaultLocation is
      when "1000" => FaultyOp <= Operation xor "001";
      when "1001" => FaultyOp <= Operation xor "010";
      when "1010" => FaultyOp <= Operation xor "100";
      when others => FaultyOp <= Operation;
    end case;
  end process;
end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity FaultyALU is
  port (
    A             : in  STD_LOGIC_VECTOR(3 downto 0);
    B             : in  STD_LOGIC_VECTOR(3 downto 0);
    Operation     : in  STD_LOGIC_VECTOR(2 downto 0);
    FaultLocation : in  STD_LOGIC_VECTOR(3 downto 0);
    Result        : out STD_LOGIC_VECTOR(3 downto 0)
  );
end entity;

architecture Behavioral of FaultyALU is

  -- Internal signals for interconnections.
  signal FaultyA, FaultyB                                        : STD_LOGIC_VECTOR(3 downto 0);
  signal FaultyOp                                                : STD_LOGIC_VECTOR(2 downto 0);
  signal AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero : unsigned(3 downto 0);

begin
  -- Instantiate the 8-to-1 multiplexer.
  MUX_inst: entity work.Mux4Bit8To1
    port map (
      i0   => std_logic_vector(AplusB),
      i1   => std_logic_vector(AandB),
      i2   => std_logic_vector(AxorB),
      i3   => std_logic_vector(AnandB),
      i4   => std_logic_vector(APlusOne),
      i5   => std_logic_vector(Ao),
      i6   => std_logic_vector(Bo),
      i7   => std_logic_vector(AllZero),
      sel  => FaultyOp,
      out0 => Result
    );

  -- Instantiate ArithLogic.
  ArithLogic_inst: entity work.ArithLogic
    port map (
      A        => unsigned(FaultyA), -- Convert FaultyA to unsigned.
      B        => unsigned(FaultyB), -- Convert FaultyB to unsigned.
      AplusB   => AplusB,
      AandB    => AandB,
      AxorB    => AxorB,
      AnandB   => AnandB,
      APlusOne => APlusOne,
      Ao       => Ao,
      Bo       => Bo,
      AllZero  => AllZero
    );

  -- Instantiate FaultInjector.
  FaultInjector_inst: entity work.FaultInjector
    port map (
      A             => A,
      B             => B,
      Operation     => Operation,
      FaultLocation => FaultLocation,
      FaultyA       => FaultyA,
      FaultyB       => FaultyB,
      FaultyOp      => FaultyOp
    );

end architecture;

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
  use IEEE.STD_LOGIC_1164.all;

entity Inequality_Counter is
  generic (
    n : natural := 4
  );
  port (
    clk, reset       : in  std_logic;
    in1, in2         : in  std_logic_vector(n - 1 downto 0);
    ineq_counter_out : out integer
  );
end entity;

architecture Behavioral of Inequality_Counter is

  -------------------
  -- Internal Signals
  -------------------
  signal cmp_out_sig : std_logic; -- Comparator output.

begin

  ----------------------
  -- Comparator Instance
  ----------------------
  comparator_inst: entity work.Comparator
    generic map (n => n)
    port map (
      cmp_in1 => in1,
      cmp_in2 => in2,
      cmp_out => cmp_out_sig
    );

  ------------------------
  -- Counter Instance
  ------------------------
  counter_inst: entity work.Counter
    port map (
      clk         => clk,
      reset       => reset,
      en          => cmp_out_sig,
      counter_out => ineq_counter_out
    );

end architecture;

-----------------------------------------------
--        FaultyALUTester Main Model         --
-----------------------------------------------
library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;
  use IEEE.MATH_REAL.all;

entity FaultyALUTester is
  generic (
    fault_probability : real
  );
  port (
    clk              : in  std_logic;
    reset            : in  std_logic;
    inequality_count : out integer
  );
end entity;

architecture Behavioral of FaultyALUTester is

  -- LFSR generates 11 bits.
  signal lfsr_out : std_logic_vector(10 downto 0);

  -- Split LFSR output into A, B, and Op.
  signal A_sig  : std_logic_vector(3 downto 0);
  signal B_sig  : std_logic_vector(3 downto 0);
  signal Op_sig : std_logic_vector(2 downto 0);

  -- FLG output for the first FaultyALU.
  signal FLG_out1 : std_logic_vector(3 downto 0);

  -- Results from each FaultyALU.
  signal ALU1_result, ALU2_result : std_logic_vector(3 downto 0);

begin

  -- LFSR to generate 11 bits.
  LFSR_inst: entity work.LFSR
    generic map (
      size => 11 -- LFSR width (matches FaultyALUTesterTMR).
    )
    port map (
      clk      => clk,
      seed_in  => (others => '1'),
      reset    => '0',
      data_out => lfsr_out
    );

  A_sig  <= lfsr_out(3 downto 0);
  B_sig  <= lfsr_out(7 downto 4);
  Op_sig <= lfsr_out(10 downto 8);

  -- FLG for the first FaultyALU.
  FLG1: entity work.fault_location_generator
    generic map (
      fault_probability => fault_probability,
      seed              => 123
    )
    port map (
      clk            => clk,
      fault_location => FLG_out1
    );

  -- First FaultyALU using FLG output.
  FaultyALU1: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => FLG_out1,
      Result        => ALU1_result
    );

  -- Second FaultyALU using constant "1111".
  FaultyALU2: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => "1111",
      Result        => ALU2_result
    );

  -- Init, count differences between ALU outputs.
  InequalityCounter_inst: entity work.Inequality_Counter
    generic map (n => 4)
    port map (
      clk              => clk,
      reset            => reset,
      in1              => ALU1_result,
      in2              => ALU2_result,
      ineq_counter_out => inequality_count
    );

end architecture;

--###############################################--
--             Testbench FaultyALUTester         --
--###############################################--
library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;
  use STD.TEXTIO.all;

entity tb_FaultyALUTester is
end entity;

architecture Behavioral of tb_FaultyALUTester is

  signal clk              : std_logic := '0';
  signal reset            : std_logic := '1';
  signal inequality_count : integer;

  constant clock_period    : time    := 4 ns;
  constant TOTAL_CYCLES    : integer := 100000;
  constant SAMPLE_INTERVAL : integer := 20000;

  -- File declaration for logging.
  file data_log : text open write_mode is "ineq_counter_data.txt";

begin

  -- Instantiate the DUT
  DUT: entity work.FaultyALUTester
    generic map (
      fault_probability => 0.2
    )
    port map (
      clk              => clk,
      reset            => reset,
      inequality_count => inequality_count
    );

  -- Clock Process

  clk_process: process
  begin
    for i in 0 to TOTAL_CYCLES - 1 loop
      clk <= '0';
      wait for clock_period / 2;
      clk <= '1';
      wait for clock_period / 2;
    end loop;
    wait;
  end process;

  -- Reset Process

  reset_process: process
  begin
    reset <= '1';
    wait for 20 ns;
    reset <= '0';
    wait;
  end process;

  process
    variable cycle_count : integer := 0;
  begin
    wait until rising_edge(clk);
    cycle_count := cycle_count + 1;

    -- Print every 20,000 cycles
    if (cycle_count mod 20000 = 0) then

        report "Cycle: " & integer'image(cycle_count) & "  Ineq_Counter: " & integer'image(inequality_count)
        severity note;
    end if;

    -- Stop after 100,000 cycles.
    if cycle_count >= 100000 then

        report "Simulation completed after 100,000 cycles. Final Inequality Count = " & integer'image(inequality_count)
        severity note;
      std.env.stop;
      wait;
    end if;
  end process;

  -- Stop Simulation.

  sim_stop: process
  begin
    wait for TOTAL_CYCLES * clock_period;

      report "Simulation completed after 100,000 cycles. Final Inequality Count = " & integer'image(inequality_count)
      severity note;
    std.env.stop;
    wait;
  end process;

end architecture;
