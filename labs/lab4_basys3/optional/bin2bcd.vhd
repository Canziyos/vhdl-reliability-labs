library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity binary_to_bcd is
    Port (
        binary_in : in STD_LOGIC_VECTOR(7 downto 0); -- 8-bit binary input
        digit1    : out STD_LOGIC_VECTOR(3 downto 0); -- Ones place
        digit2    : out STD_LOGIC_VECTOR(3 downto 0); -- Tens place
        digit3    : out STD_LOGIC_VECTOR(3 downto 0); -- Hundreds place
        digit4    : out STD_LOGIC_VECTOR(3 downto 0)  -- Thousands place (always 0 for 8-bit input)
    );
end binary_to_bcd;

architecture Behavioral of binary_to_bcd is
begin
    process(binary_in)
        variable binary : unsigned(7 downto 0);
        variable bcd    : unsigned(15 downto 0); -- 16-bit BCD output (4 digits)
        variable i      : integer;
    begin
        binary := unsigned(binary_in);
        bcd := (others => '0');
        
        -- Double Dabble algorithm (Shift-and-Add-3)
        for i in 0 to 7 loop
            if bcd(15 downto 12) > "0100" then -- Thousands place
                bcd(15 downto 12) := bcd(15 downto 12) + "0011";
            end if;
            if bcd(11 downto 8) > "0100" then -- Hundreds place
                bcd(11 downto 8) := bcd(11 downto 8) + "0011";
            end if;
            if bcd(7 downto 4) > "0100" then -- Tens place
                bcd(7 downto 4) := bcd(7 downto 4) + "0011";
            end if;
            if bcd(3 downto 0) > "0100" then -- Ones place
                bcd(3 downto 0) := bcd(3 downto 0) + "0011";
            end if;
            
            -- Shift left
            bcd := bcd(14 downto 0) & binary(7);
            binary := binary(6 downto 0) & '0';
        end loop;
        
        -- Assign separate BCD digits
        digit1 <= std_logic_vector(bcd(3 downto 0));   -- Ones place
        digit2 <= std_logic_vector(bcd(7 downto 4));   -- Tens place
        digit3 <= std_logic_vector(bcd(11 downto 8));  -- Hundreds place
        digit4 <= std_logic_vector(bcd(15 downto 12)); -- Thousands place (Always 0 for 8-bit input)
    end process;
end Behavioral;
