library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Nbit_Counter is
    Generic ( N : integer := 2 );  -- Default counter size
    Port (
        clk      : in  STD_LOGIC;
        resetn   : in  STD_LOGIC;  -- Active-low reset
        LD_Cnt   : in  STD_LOGIC;  -- Load enable
        en       : in  STD_LOGIC;  -- Counter enable
        up_down  : in  STD_LOGIC;  -- Up/Down control
        syn_clr  : in  STD_LOGIC;  -- Synchronous clear
        D        : in  STD_LOGIC_VECTOR(N-1 downto 0);  -- Load value
        Q        : out STD_LOGIC_VECTOR(N-1 downto 0);  -- Counter output
        min_tick : out STD_LOGIC   -- Indicates when counter reaches zero
    );
end Nbit_Counter;

architecture Behavioral of Nbit_Counter is
    signal count : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
begin
    process (clk, resetn)
    begin
        if resetn = '0' then
            count <= (others => '0');  -- Reset counter to zero
        elsif rising_edge(clk) then
            if syn_clr = '1' then
                count <= (others => '0');  -- Synchronous clear
            elsif LD_Cnt = '1' then
                count <= D;  -- Load value
            elsif en = '1' then
                if up_down = '1' then
                    count <= count + 1;  -- Count up
                else
                    count <= count - 1;  -- Count down
                end if;
            end if;
        end if;
    end process;

    -- Output assignments
    Q <= count;
    min_tick <= '1' when count = "00" else '0';  -- Assert when count reaches zero

end Behavioral;
