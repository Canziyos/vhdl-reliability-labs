library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Max4Bit8To1 is
    Port (
        i7, i6, i5, i4, i3, i2, i1, i0: in std_logic_vector(3 downto 0);
        sel: in std_logic_vector(2 downto 0);
        outcome: out std_logic_vector(3 downto 0)
        );
end Max4Bit8To1;

architecture Behavioral of Max4Bit8To1 is

begin
with sel select
    outcome <= i0 when "000",
               i1 when "001",
               i2 when "010",
               i3 when "011",
               i4 when "100",
               i5 when "101",
               i6 when "110",
               i7 when "111",
               (others => '0') when others;  -- Handle unexpected values of sel
end Behavioral;
