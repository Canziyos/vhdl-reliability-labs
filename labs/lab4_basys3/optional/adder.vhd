library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Nbit_Adder is
    Generic ( N : integer := 4 );  -- Default to 4-bit
    Port (
        A     : in  STD_LOGIC_VECTOR(N-1 downto 0);
        B     : in  STD_LOGIC_VECTOR(N-1 downto 0);
        Cin   : in  STD_LOGIC;  -- Carry input
        S     : out STD_LOGIC_VECTOR(N-1 downto 0);  -- Sum output
        Cout  : out STD_LOGIC  -- Carry output
    );
end Nbit_Adder;

architecture Behavioral of Nbit_Adder is
    signal temp : STD_LOGIC_VECTOR(N downto 0);  -- Extra bit for carry
begin
    process (A, B, Cin)
    begin
        temp <= ('0' & A) + ('0' & B) + Cin;  -- Full addition
    end process;

    S <= temp(N-1 downto 0);  -- Assign sum
    Cout <= temp(N);  -- Assign carry-out

end Behavioral;
