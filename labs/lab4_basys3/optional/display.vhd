library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Display_Driver is
    Port (
        clk      : in std_logic;
        reset_n  : in std_logic;
        digit1   : in std_logic_vector(3 downto 0);
        digit2   : in std_logic_vector(3 downto 0);
        digit3   : in std_logic_vector(3 downto 0);
        digit4   : in std_logic_vector(3 downto 0);
        an       : out std_logic_vector(3 downto 0);
        seg     : out std_logic_vector(6 downto 0)
    );
end Display_Driver;

architecture Behavioral of Display_Driver is

  signal refresh_count : unsigned(16 downto 0) := (others => '0'); -- Increased size
  signal current_digit : unsigned(1 downto 0) := (others => '0'); -- 2-bit counter
  signal bcd_in        : std_logic_vector(3 downto 0);

begin
    -- Display Refresh Frequency Calculations.
    -- 1. Digit Switching Frequency:
    -- -- 32768 = 2^17.
    --   f_switch = clk_frequency / refresh_threshold.
    --   f_switch = 100000000 / 32768
    --   f_switch = 3051 Hz
    --
    -- 2. Time Each Digit is ON:
    --    T_digit = 1 / f_switch
    --    T_digit = 1 / 3051 = 0.000327 seconds = 327 microseconds.
    --
    -- 3. Full Display Refresh Frequency:
    --    f_refresh = f_switch / num_digits
    --    f_refresh = 3051 / 4 = 762 Hz
    --
    -- Each digit is displayed for approximately 327 microseconds.
    -- The full display refreshes 762 times per second.
    -- No flickering above ~60 Hz,

  process(clk, reset_n)
  begin
    if reset_n = '0' then
      refresh_count <= (others => '0');
      current_digit <= (others => '0');
    elsif rising_edge(clk) then
      refresh_count <= refresh_count + 1;
      if refresh_count = x"8000" then
        refresh_count <= (others => '0');
        current_digit <= current_digit + 1;
      end if;
    end if;
  end process;

  -----------------------------------------------------------
  -- Select which BCD digit to display based on current digit
  -----------------------------------------------------------
  with current_digit select
    bcd_in <= digit1 when "00",
              digit2 when "01",
              digit3 when "10",
              digit4 when "11",
              digit1 when others;

  --------------------------------------------------
  -- Decode selected BCD digit into 7-segment format
  -- Active-low segment control
  ------------------------------------------------
  process(bcd_in)
  begin
    case bcd_in is
      when "0000" => seg(6 downto 0) <= "1000000"; -- 0
      when "0001" => seg(6 downto 0) <= "1111001"; -- 1
      when "0010" => seg(6 downto 0) <= "0100100"; -- 2
      when "0011" => seg(6 downto 0) <= "0110000"; -- 3
      when "0100" => seg(6 downto 0) <= "0011001"; -- 4
      when "0101" => seg(6 downto 0) <= "0010010"; -- 5
      when "0110" => seg(6 downto 0) <= "0000010"; -- 6
      when "0111" => seg(6 downto 0) <= "1111000"; -- 7
      when "1000" => seg(6 downto 0) <= "0000000"; -- 8
      when "1001" => seg(6 downto 0) <= "0010000"; -- 9
      when others => seg(6 downto 0) <= "1111111"; -- Blank
    end case;
  end process;

  --------------------------------------------
  -- Activate one anode at a time (active low)
  --------------------------------------------
  an <= "1110" when current_digit = "00" else
        "1101" when current_digit = "01" else
        "1011" when current_digit = "10" else
        "0111";  -- Each digit turns ON sequentially

end Behavioral;
