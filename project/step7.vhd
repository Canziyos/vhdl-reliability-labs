library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

  --     Sub-Components --
  ------------------------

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
  -- LFSR feedback taps for randomness.
  dXor <= d(size - 1) xor d(size - 2) xor d(size - 5) xor d(0);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        d <= seed_in; -- Reset reinitializes the LFSR.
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

  --------------------
  -- Counter Instance.
  --------------------
  counter_inst: entity work.Counter
    port map (
      clk         => clk,
      reset       => reset,
      en          => cmp_out_sig,
      counter_out => ineq_counter_out
    );

end architecture;

-------------------
-- TMR from step 6.
-------------------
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

------------
-- Step 7 --
------------
library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity FaultyALUTesterTMR is
  generic (
    probability : real
  );
  port (
    clk        : in  std_logic;
    reset      : in  std_logic;
    ineq_count : out integer
  );
end entity;

architecture Behavioral of FaultyALUTesterTMR is

  -- Internal signals for LFSR outputs
  signal lfsr_out     : std_logic_vector(10 downto 0);
  signal A_sig, B_sig : std_logic_vector(3 downto 0);
  signal Op_sig       : std_logic_vector(2 downto 0);

  -- Three fault-location signals from three FLGs
  signal flg1_loc, flg2_loc, flg3_loc : std_logic_vector(3 downto 0);

  -- Outputs from the three FaultyALUs, plus TMR result.
  signal alu1_out, alu2_out, alu3_out : std_logic_vector(3 downto 0);
  signal tmr_out                      : std_logic_vector(3 downto 0);

  -- Reference ALU output (no faults, default value "1111").
  signal ref_out : std_logic_vector(3 downto 0);

begin

  -- LFSR instance to generate A, B, and Op.
  LFSR_inst: entity work.LFSR
    generic map (
      size => 11
    )
    port map (
      clk      => clk,
      reset    => reset,
      seed_in  => (others => '1'),
      data_out => lfsr_out
    );

  -- Assign parts of LFSR output to signals
  A_sig  <= lfsr_out(3 downto 0);
  B_sig  <= lfsr_out(7 downto 4);
  Op_sig <= lfsr_out(10 downto 8);

  -- Three instances of the fault location generator
  FLG_inst1: entity work.Fault_Location_Generator
    generic map (
      fault_probability => probability,
      seed              => 123
    )
    port map (
      clk            => clk,
      fault_location => flg1_loc
    );

  FLG_inst2: entity work.Fault_Location_Generator
    generic map (
      fault_probability => probability,
      seed              => 123
    )
    port map (
      clk            => clk,
      fault_location => flg2_loc
    );

  FLG_inst3: entity work.Fault_Location_Generator
    generic map (
      fault_probability => probability,
      seed              => 123
    )
    port map (
      clk            => clk,
      fault_location => flg3_loc
    );

  -- Three instances of the Faulty ALU
  FaultyALU_1: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => flg1_loc,
      Result        => alu1_out
    );

  FaultyALU_2: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => flg2_loc,
      Result        => alu2_out
    );

  FaultyALU_3: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => flg3_loc,
      Result        => alu3_out
    );

  -- TMR instance to take the majority of the three ALUs.
  TMR_inst: entity work.TMR
    generic map (N => 4)
    port map (
      in1          => alu1_out,
      in2          => alu2_out,
      in3          => alu3_out,
      out_majority => tmr_out
    );

  -- Reference ALU without faults (always "1111" as fault location).
  ReferenceALU: entity work.FaultyALU
    port map (
      A             => A_sig,
      B             => B_sig,
      Operation     => Op_sig,
      FaultLocation => "1111",
      Result        => ref_out
    );

  -- Inequality Counter to compare TMR output with Reference ALU output
  InequalityCounter_inst: entity work.Inequality_Counter
    generic map (n => 4)
    port map (
      clk              => clk,
      reset            => reset,
      in1              => tmr_out,
      in2              => ref_out,
      ineq_counter_out => ineq_count
    );

end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;
  -------------------------------------
  -- 2) TESTBENCH 1: Probability = 0.2.
  -------------------------------------

entity tb_FaultyALUTesterTMR_0_2 is
end entity;

architecture test_0_2 of tb_FaultyALUTesterTMR_0_2 is
  -- Declare the main module as a component
  component FaultyALUTesterTMR is
    generic (
      probability : real
    );
    port (
      clk        : in  std_logic;
      reset      : in  std_logic;
      ineq_count : out integer
    );
  end component;

  constant CLK_PERIOD      : time    := 4 ns;
  constant NUM_CYCLES      : integer := 100000;
  constant SAMPLE_INTERVAL : integer := 10000;

  signal clk      : std_logic := '0';
  signal reset    : std_logic := '1';
  signal ineq_TMR : integer   := 0;

begin

  ----------------------------------------
  -- The main module with probability=0.2.
  ----------------------------------------
  UUT: component FaultyALUTesterTMR
    generic map (
      probability => 0.2
    )
    port map (
      clk        => clk,
      reset      => reset,
      ineq_count => ineq_TMR
    );

  -----------------
  -- Clock Process.
  -----------------

  clock_proc: process
  begin
    for i in 1 to NUM_CYCLES loop
      clk <= '1';
      wait for CLK_PERIOD / 2;
      clk <= '0';
      wait for CLK_PERIOD / 2;

      if i mod SAMPLE_INTERVAL = 0 then

          report "Cycle: " & integer'image(i) & ", Inequality Count: " & integer'image(ineq_TMR)
          severity note;
      end if;
    end loop;


      report "Simulation finished (prob=0.2) after " & integer'image(NUM_CYCLES) & " cycles."
      severity note;

      report "Final Inequality Count (prob=0.2) = " & integer'image(ineq_TMR)
      severity note;

    std.env.stop;
    wait;
  end process;

  ----------------
  -- Reset Process
  ----------------

  reset_proc: process
  begin
    reset <= '1';
    wait for 20 ns;
    reset <= '0';
    wait;
  end process;

end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;
  --------------------------------------
  -- 3) TESTBENCH 2: Probability = 0.5.
  --------------------------------------

entity tb_FaultyALUTesterTMR_0_5 is
end entity;

architecture test_0_5 of tb_FaultyALUTesterTMR_0_5 is
  component FaultyALUTesterTMR is
    generic (
      probability : real
    );
    port (
      clk        : in  std_logic;
      reset      : in  std_logic;
      ineq_count : out integer
    );
  end component;

  constant CLK_PERIOD      : time    := 4 ns;
  constant NUM_CYCLES      : integer := 100000;
  constant SAMPLE_INTERVAL : integer := 10000;

  signal clk      : std_logic := '0';
  signal reset    : std_logic := '1';
  signal ineq_TMR : integer   := 0;

begin

  UUT: component FaultyALUTesterTMR
    generic map (
      probability => 0.5
    )
    port map (
      clk        => clk,
      reset      => reset,
      ineq_count => ineq_TMR
    );

  clock_proc: process
  begin
    for i in 1 to NUM_CYCLES loop
      clk <= '1';
      wait for CLK_PERIOD / 2;
      clk <= '0';
      wait for CLK_PERIOD / 2;

      if i mod SAMPLE_INTERVAL = 0 then

          report "Cycle: " & integer'image(i) & ", Inequality Count: " & integer'image(ineq_TMR)
          severity note;
      end if;
    end loop;


      report "Simulation finished (prob=0.5) after " & integer'image(NUM_CYCLES) & " cycles."
      severity note;

      report "Final Inequality Count (prob=0.5) = " & integer'image(ineq_TMR)
      severity note;

    std.env.stop;
    wait;
  end process;

  reset_proc: process
  begin
    reset <= '1';
    wait for 20 ns;
    reset <= '0';
    wait;
  end process;

end architecture;

library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;
  --------------------------------------
  -- 4) TESTBENCH 3: Probability = 1.0.
  --------------------------------------

entity tb_FaultyALUTesterTMR_1_0 is
end entity;

architecture test_1_0 of tb_FaultyALUTesterTMR_1_0 is
  component FaultyALUTesterTMR is
    generic (
      probability : real
    );
    port (
      clk        : in  std_logic;
      reset      : in  std_logic;
      ineq_count : out integer
    );
  end component;

  constant CLK_PERIOD      : time    := 4 ns;
  constant NUM_CYCLES      : integer := 100000;
  constant SAMPLE_INTERVAL : integer := 10000;

  signal clk      : std_logic := '0';
  signal reset    : std_logic := '1';
  signal ineq_TMR : integer   := 0;

begin

  UUT: component FaultyALUTesterTMR
    generic map (
      probability => 1.0
    )
    port map (
      clk        => clk,
      reset      => reset,
      ineq_count => ineq_TMR
    );

  clock_proc: process
  begin
    for i in 1 to NUM_CYCLES loop
      clk <= '1';
      wait for CLK_PERIOD / 2;
      clk <= '0';
      wait for CLK_PERIOD / 2;

      if i mod SAMPLE_INTERVAL = 0 then

          report "Cycle: " & integer'image(i) & ", Inequality Count: " & integer'image(ineq_TMR)
          severity note;
      end if;
    end loop;


      report "Simulation finished (prob=1.0) after " & integer'image(NUM_CYCLES) & " cycles."
      severity note;

      report "Final Inequality Count (prob=1.0) = " & integer'image(ineq_TMR)
      severity note;

    std.env.stop;
    wait;
  end process;

  reset_proc: process
  begin
    reset <= '1';
    wait for 20 ns;
    reset <= '0';
    wait;
  end process;

end architecture;
