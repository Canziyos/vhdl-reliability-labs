library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RedundantALU_tb is
end RedundantALU_tb;

architecture Behavioral of RedundantALU_tb is

    component RedundantALU is
        Port (
            A : in  STD_LOGIC_VECTOR(3 downto 0);
            B : in  STD_LOGIC_VECTOR(3 downto 0);
            Operation : in  STD_LOGIC_VECTOR(2 downto 0);
            FaultLocation : in  STD_LOGIC_VECTOR(3 downto 0);
            FaultyResult : out STD_LOGIC_VECTOR(3 downto 0);
            NonFaultyResult : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    signal A, B : STD_LOGIC_VECTOR(3 downto 0);
    signal Operation : STD_LOGIC_VECTOR(2 downto 0);
    signal FaultLocation : STD_LOGIC_VECTOR(3 downto 0);
    signal FaultyResult, NonFaultyResult : STD_LOGIC_VECTOR(3 downto 0);

begin

    UUT: RedundantALU
        port map(
            A => A,
            B => B,
            Operation => Operation,
            FaultLocation => FaultLocation,
            FaultyResult => FaultyResult,
            NonFaultyResult => NonFaultyResult
        );

    -- Test process applying 20 vectors.
    process
    begin
        -------------------------
        -- First 10: from Step 3
        -------------------------
        -- 1) Flip 0th bit of A.
        A <= "0000"; B <= "0000"; Operation <= "000"; FaultLocation <= "0000";
        wait for 10 ns;

        -- 2) Flip 2nd bit of A.
        A <= "1110"; B <= "0000"; Operation <= "000"; FaultLocation <= "0010";
        wait for 10 ns;

        -- 3) Flip 1st bit of B.
        A <= "1010"; B <= "1110"; Operation <= "000"; FaultLocation <= "0101";
        wait for 10 ns;

        -- 4) Flip 3rd bit of B.
        A <= "0000"; B <= "1010"; Operation <= "000"; FaultLocation <= "0111";
        wait for 10 ns;

        -- 5) Flip 0th bit of Operation.
        A <= "0000"; B <= "0000"; Operation <= "101"; FaultLocation <= "1000";
        wait for 10 ns;

        -- 6) Flip 2nd bit of Operation.
        A <= "1100"; B <= "1010"; Operation <= "110"; FaultLocation <= "1010";
        wait for 10 ns;

        -- 7) No flip (FaultLocation >= 11 => 13 => "1101").
        A <= "1111"; B <= "1111"; Operation <= "111"; FaultLocation <= "1101";
        wait for 10 ns;

        -- 8) Flip 3rd bit of A.
        A <= "0111"; B <= "0000"; Operation <= "000"; FaultLocation <= "0011";
        wait for 10 ns;

        -- 9) Flip 0th bit of B.
        A <= "0000"; B <= "1111"; Operation <= "000"; FaultLocation <= "0100";
        wait for 10 ns;

        -- 10) Flip 1st bit of Operation.
        A <= "1010"; B <= "1100"; Operation <= "011"; FaultLocation <= "1001";
        wait for 10 ns;


        -------------------------------------------------------
        -- Second 10: chosen so outputs are the SAME.
        -------------------------------------------------------
        -- 11) FaultLocation="1111" => no flip.
        A <= "0011"; B <= "0110"; Operation <= "001"; FaultLocation <= "1111";
        wait for 10 ns;

        -- 12) Flip Op(1)? But if A=B=0 => "0000" anyway.
        A <= "0000"; B <= "0000"; Operation <= "000"; FaultLocation <= "1001";
        wait for 10 ns;

        -- 13) FaultLocation="1100" => no flip (>= 11).
        A <= "0001"; B <= "0001"; Operation <= "001"; FaultLocation <= "1100";
        wait for 10 ns;

        -- 14) Flip bit2 in A => but picking Operation="111" => MUX i7=AllZero.
        -- But, A="1111",B="0001" => not zero => AllZero= "1111".
        -- Even if we flip bit2 in A => "1011" => still not zero => "1111".
        A <= "1111"; B <= "0001"; Operation <= "111"; FaultLocation <= "0010";
        wait for 10 ns;

        -- 15) A xor B = "0000" => flipping bits in A will not matter if B matches.
        A <= "1010"; B <= "1010"; Operation <= "010"; FaultLocation <= "0011";
        wait for 10 ns;

        -- 16) FaultLocation="1100" => again no flip.
        A <= "1010"; B <= "0101"; Operation <= "010"; FaultLocation <= "1100";
        wait for 10 ns;

        -- 17) Operation="100" => i4 => APlusOne => flipping bits in A might or might not matter,
        -- but let us pick FaultLocation>10 => no flip.
        A <= "1111"; B <= "0000"; Operation <= "100"; FaultLocation <= "1110";
        wait for 10 ns;

        -- 18) Pick flipping bit3 in B => "0111" => "1111"? 
        -- Actually this might or might not match, but let us do >=11 => no flip:
        A <= "0101"; B <= "0101"; Operation <= "100"; FaultLocation <= "1111";
        wait for 10 ns;

        -- 19) Operation="111" => AllZero => "0000" if A=0 & B=0, else "1111".
        -- Let us pick A=B=0101 => not zero => "1111" => no matter flips or not. So we can do a small flip:
        A <= "0101"; B <= "0101"; Operation <= "111"; FaultLocation <= "0100"; -- flips B(0)? => "0100"? Still B≠0 => "1111"
        wait for 10 ns;

        -- 20) Another "111" => AllZero => "0000" if A=B=0. Let us do that:
        A <= "0000"; B <= "0000"; Operation <= "111"; FaultLocation <= "0010"; -- flips A(2)? => "0100"? Not zero => "1111" => oh let's fix that
        -- Actually let us do A="0000", B="0000", flipping bit2 => "0100"? That is not zero => "1111"? Then they would differ. 
        -- We want them the "same". So do "1111" for FL => no flip.
        A <= "0000"; B <= "0000"; Operation <= "111"; FaultLocation <= "1111";
        wait for 10 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;

-- -- the following part is another approach.


-- architecture Behavioral of RedundantALU_tb is

--     -- Component declaration
--     component RedundantALU is
--         Port (
--             A : in  STD_LOGIC_VECTOR(3 downto 0);
--             B : in  STD_LOGIC_VECTOR(3 downto 0);
--             Operation : in  STD_LOGIC_VECTOR(2 downto 0);
--             FaultLocation : in  STD_LOGIC_VECTOR(3 downto 0);
--             FaultyResult : out STD_LOGIC_VECTOR(3 downto 0);
--             NonFaultyResult : out STD_LOGIC_VECTOR(3 downto 0)
--         );
--     end component;

--     -- Signal declarations
--     signal A, B : STD_LOGIC_VECTOR(3 downto 0);
--     signal Operation : STD_LOGIC_VECTOR(2 downto 0);
--     signal FaultLocation : STD_LOGIC_VECTOR(3 downto 0);
--     signal FaultyResult, NonFaultyResult : STD_LOGIC_VECTOR(3 downto 0);

--     -- Test input arrays
--     type input_sequence_4bit is array (0 to 19) of std_logic_vector(3 downto 0);
--     type input_sequence_3bit is array (0 to 19) of std_logic_vector(2 downto 0);

--     constant A_values : input_sequence_4bit := (
--         "0000", "1110", "1010", "0000", "0000", "1100", "1111", "0111", "0000", "1010",
--         "0011", "0000", "0001", "1111", "1010", "1010", "1111", "0101", "0101", "0000"
--     );
    
--     constant B_values : input_sequence_4bit := (
--         "0000", "0000", "1110", "1010", "0000", "1010", "1111", "0000", "1111", "1100",
--         "0110", "0000", "0001", "0001", "1010", "0101", "0000", "0101", "0101", "0000"
--     );

--     constant Operation_values : input_sequence_3bit := (
--         "000", "000", "000", "000", "101", "110", "111", "000", "000", "011",
--         "001", "000", "001", "111", "010", "010", "100", "100", "111", "111"
--     );

--     constant FaultLocation_values : input_sequence_4bit := (
--         "0000", "0010", "0101", "0111", "1000", "1010", "1101", "0011", "0100", "1001",
--         "1111", "1001", "1100", "0010", "0011", "1100", "1110", "1111", "0100", "1111"
--     );

--     -- Time delay between inputs
--     constant delay : time := 10 ns;

-- begin

--     -- Instantiate the Unit Under Test (UUT)
--     UUT: RedundantALU
--         port map(
--             A => A,
--             B => B,
--             Operation => Operation,
--             FaultLocation => FaultLocation,
--             FaultyResult => FaultyResult,
--             NonFaultyResult => NonFaultyResult
--         );

--     -- Stimulus process to apply test vectors.
--     test_stimuli: process
--     begin
--         for i in 0 to 19 loop
--             -- Apply test inputs.
--             A <= A_values(i);
--             B <= B_values(i);
--             Operation <= Operation_values(i);
--             FaultLocation <= FaultLocation_values(i);
            
--             -- Wait for the specified delay.
--             wait for delay;
--         end loop;

--         -- End simulation
--         wait;
--     end process;

-- end Behavioral;
