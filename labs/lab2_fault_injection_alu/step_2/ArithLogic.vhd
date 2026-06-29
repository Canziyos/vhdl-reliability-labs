library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ArithLogic is
  Port (
    A, B: in unsigned(3 downto 0);  -- Two 4-bit inputs.
    
    -- Eight 4-bit outputs.
    AplusB, AandB, AxorB, AnandB, APlusOne, Ao, Bo, AllZero: out unsigned(3 downto 0)
  );  
end ArithLogic;

architecture Behavioral of ArithLogic is
    -- Intermediate signals for 5-bit addition to handle overflow.
    signal temp_ApB : unsigned(4 downto 0);
    signal temp_Ap1 : unsigned(4 downto 0);
    
begin
    -- A + B with overflow handled using a 5-bit result.
    -- Ignore the overflow by slicing the lower 4 bits.
    temp_ApB <= resize(A, 5) + resize(B, 5);
    AplusB <= temp_ApB(3 downto 0);
    
    -- Bitwise ops between A and B.
    AandB <= A and B;
    AxorB <= A xor B;
    AnandB <= A nand B;
    
    -- A + 1 using a 5-bit addition to account for overflow.
    temp_Ap1 <= resize(A, 5) + "0001";
    AplusOne <= temp_Ap1(3 downto 0);
    
    -- Pass-through values of A and B.
    Ao <= A;
    Bo <= B;
    
    -- If both A and B are zeros, set AllZero to "0000"; otherwise, "1111".
    AllZero <= "0000" when (A = "0000" and B = "0000") else "0000";

end Behavioral;
