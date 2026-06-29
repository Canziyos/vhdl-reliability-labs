library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FaultInjector is
    Port (
        A, B : in  STD_LOGIC_VECTOR (3 downto 0);
        Operation : in  STD_LOGIC_VECTOR (2 downto 0);
        FaultLocation : in  STD_LOGIC_VECTOR (3 downto 0);
        FaultyA, FaultyB : out STD_LOGIC_VECTOR (3 downto 0);
        FaultyOp : out STD_LOGIC_VECTOR (2 downto 0)
    );
end FaultInjector;

-- architecture Behavioral of FaultInjector is
-- begin
--     process (A, B, Operation, FaultLocation)
--         begin
--         -- Default assignments (no fault injection)
--         FaultyA <= A;
--         FaultyB <= B;
--         FaultyOp <= Operation;
    
--         -- Fault injection for A
--         if FaultLocation = "0000" then
--             FaultyA <= A xor "0001";  -- Flip A(0)
--         elsif FaultLocation = "0001" then
--             FaultyA <= A xor "0010";  -- Flip A(1)
--         elsif FaultLocation = "0010" then
--             FaultyA <= A xor "0100";  -- Flip A(2)
--         elsif FaultLocation = "0011" then
--             FaultyA <= A xor "1000";  -- Flip A(3)
    
--         -- Fault injection for B
--         elsif FaultLocation = "0100" then
--             FaultyB <= B xor "0001";  -- Flip B(0)
--         elsif FaultLocation = "0101" then
--             FaultyB <= B xor "0010";  -- Flip B(1)
--         elsif FaultLocation = "0110" then
--             FaultyB <= B xor "0100";  -- Flip B(2)
--         elsif FaultLocation = "0111" then
--             FaultyB <= B xor "1000";  -- Flip B(3)
    
--         -- Fault injection for Operation
--         elsif FaultLocation = "1000" then
--             FaultyOp <= Operation xor "001";  -- Flip Op(0)
--         elsif FaultLocation = "1001" then
--             FaultyOp <= Operation xor "010";  -- Flip Op(1)
--         elsif FaultLocation = "1010" then
--             FaultyOp <= Operation xor "100";  -- Flip Op(2)
--         end if;
--      end process;
-- end Behavioral;


architecture Behavioral of FaultInjector is

    -- Temporary signals for holding the faulty outputs in the original version
    -- signal tmp_A, tmp_B : STD_LOGIC_VECTOR(3 downto 0);
    -- signal tmp_Op : STD_LOGIC_VECTOR(2 downto 0);

begin
    -- Process to handle fault injection using XOR logic
    process(A, B, Operation, FaultLocation)
        -- Convert FaultLocation to an integer for range checking.
        variable FI : integer range 0 to 15;
        variable tmp_A, tmp_B : STD_LOGIC_VECTOR(3 downto 0);
        variable tmp_Op : STD_LOGIC_VECTOR(2 downto 0);
        variable flip_mask : STD_LOGIC_VECTOR(3 downto 0);  -- Used for XOR bit-flipping.
    begin
        -- Convert FaultLocation to an integer
        FI := to_integer(unsigned(FaultLocation));

        -- Initialize default values (no fault).
        tmp_A := A;
        tmp_B := B;
        tmp_Op := Operation;
        flip_mask := "0000";  -- No bit flipped by default

        -- Determine the bit-flip mask based on FaultLocation
        if FI < 11 then
            case FI is
                -- Flip corresponding bit of A
                when 0 => flip_mask := "0001";
                when 1 => flip_mask := "0010";
                when 2 => flip_mask := "0100";
                when 3 => flip_mask := "1000";
                
                -- Flip corresponding bit of B (FI - 4)
                when 4 => flip_mask := "0001";
                when 5 => flip_mask := "0010";
                when 6 => flip_mask := "0100";
                when 7 => flip_mask := "1000";
                
                -- Flip corresponding bit of Operation (FI - 8)
                when 8 => flip_mask(2 downto 0) := "001";
                when 9 => flip_mask(2 downto 0) := "010";
                when 10 => flip_mask(2 downto 0) := "100";
                
                when others => flip_mask := "0000";  -- No bit-flip
            end case;
            
            -- Apply XOR-based bit flipping.
            if FI < 4 then
                tmp_A := A XOR flip_mask;  -- Flip the corresponding bit of A.
            elsif FI < 8 then
                tmp_B := B XOR flip_mask;  -- Flip the corresponding bit of B.
            else
                tmp_Op := Operation XOR flip_mask(2 downto 0);  -- Flip the bit in Op.
            end if;
        end if;

        -- Assign the faulty outputs.
        FaultyA <= tmp_A;
        FaultyB <= tmp_B;
        FaultyOp <= tmp_Op;
    end process;

end Behavioral;

--architecture Behavioral of FaultInjector is
--begin
--    process(A, B, Operation, FaultLocation)
--        variable FI : integer range 0 to 15;
--        variable vA, vB : std_logic_vector(3 downto 0);
--        variable vOp    : std_logic_vector(2 downto 0);
--    begin
--        FI := to_integer(unsigned(FaultLocation));

        -- Default: no flip
--        vA := A;
--        vB := B;
--        vOp := Operation;

        -- If FI < 11, flip the appropriate bit.
--        if FI < 11 then
--            if FI < 4 then
--                vA(FI) := not vA(FI);
--            elsif FI < 8 then
--                vB(FI - 4) := not vB(FI - 4);
--            else
--                vOp(FI - 8) := not vOp(FI - 8);
--            end if;
--        end if;

        -- One signal assignment for each.
--        FaultyA <= vA;
--        FaultyB <= vB;
--        FaultyOp <= vOp;
--    end process;
--end Behavioral;
