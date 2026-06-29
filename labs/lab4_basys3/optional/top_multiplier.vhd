library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Top_Multiplier is
    Port (
        clk    : in  STD_LOGIC;  -- System clock (100 MHz)
        btnC   : in  STD_LOGIC;  -- Start button
        sw     : in  STD_LOGIC_VECTOR(7 downto 0); -- Input switches
        led    : out STD_LOGIC_VECTOR(7 downto 0); -- LEDs to show switch state
        an     : out STD_LOGIC_VECTOR(3 downto 0); -- 7-segment anodes
        seg    : out STD_LOGIC_VECTOR(6 downto 0)  -- 7-segment segments
    );
end Top_Multiplier;

architecture Structural of Top_Multiplier is
    -- Signals for internal connections
    signal reset_n  : STD_LOGIC;
    signal A, B     : STD_LOGIC_VECTOR(3 downto 0);
    signal P        : STD_LOGIC_VECTOR(7 downto 0);
    signal bcd1, bcd2, bcd3, bcd4 : STD_LOGIC_VECTOR(3 downto 0);
    signal switch_state : STD_LOGIC_VECTOR(7 downto 0);


    -- Components Declaration
    component Sequential_Multiplier
        Generic (N : integer := 4);
        Port (
            clk     : in  STD_LOGIC;
            resetn  : in  STD_LOGIC;
            start   : in  STD_LOGIC;
            A       : in  STD_LOGIC_VECTOR(N-1 downto 0);
            B       : in  STD_LOGIC_VECTOR(N-1 downto 0);
            P       : out STD_LOGIC_VECTOR(2*N-1 downto 0)
        );
    end component;

    component binary_to_bcd
        Port (
            binary_in : in  STD_LOGIC_VECTOR(7 downto 0);
            digit1    : out STD_LOGIC_VECTOR(3 downto 0);
            digit2    : out STD_LOGIC_VECTOR(3 downto 0);
            digit3    : out STD_LOGIC_VECTOR(3 downto 0);
            digit4    : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    component Display_Driver
        Port (
            clk      : in std_logic;
            reset_n  : in std_logic;
            digit1   : in std_logic_vector(3 downto 0);
            digit2   : in std_logic_vector(3 downto 0);
            digit3   : in std_logic_vector(3 downto 0);
            digit4   : in std_logic_vector(3 downto 0);
            an       : out std_logic_vector(3 downto 0);
            sseg     : out std_logic_vector(6 downto 0)
        );
    end component;

    component reset_gen
        generic (
            clk_freq  : INTEGER := 100_000_000; -- 100 MHz clock
            delay_time : INTEGER := 10          -- 10 ms reset pulse
        );
        Port (
            clk      : in  STD_LOGIC;
            reset_n  : out STD_LOGIC
        );
    end component;

begin
    -- Assign switch states to LEDs
    process(clk)
    begin
        if rising_edge(clk) then
            switch_state <= sw;  -- Buffer switch values
        end if;
    end process;
    
    led <= switch_state; -- Assign the buffered values to LEDs



    -- Extract A and B from switches
    A <= sw(3 downto 0);  -- Lower 4 switches as A
    B <= sw(7 downto 4);  -- Upper 4 switches as B

    -- Reset Generation
    rst_gen_inst : reset_gen
        generic map (
            clk_freq  => 100_000_000,
            delay_time => 10
        )
        port map (
            clk      => clk,
            reset_n  => reset_n
        );

    -- Multiplication Module
    multiplier_inst : Sequential_Multiplier
        generic map (N => 4)
        port map (
            clk    => clk,
            resetn => reset_n,
            start  => btnC,  -- Start triggered by btnC
            A      => A,
            B      => B,
            P      => P
        );

    -- Binary to BCD Conversion
    bcd_converter_inst : binary_to_bcd
        port map (
            binary_in => P,   -- 8-bit product
            digit1    => bcd1, -- Ones
            digit2    => bcd2, -- Tens
            digit3    => bcd3, -- Hundreds
            digit4    => bcd4  -- Thousands (always 0)
        );

    -- 7-Segment Display Driver
    display_driver_inst : Display_Driver
        port map (
            clk      => clk,
            reset_n  => reset_n,
            digit1   => bcd1,
            digit2   => bcd2,
            digit3   => bcd3,
            digit4   => bcd4,
            an       => an,
            sseg     => seg
        );

end Structural;
