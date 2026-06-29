library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity lfsr_nbit is
    generic(
        n : natural := 8  -- Default width is 8 bits
    );
    port(
        Clk     : in  std_logic;
        seed_en : in  std_logic;  -- Seeding enable
        seed_in : in  std_logic;  -- Serial seed input
        data_out: out std_logic_vector(n-1 downto 0)  -- Output LFSR sequence
    );
end entity;

architecture structural of lfsr_nbit is

    signal data_array : std_logic_vector(n-1 downto 0) := (others => '1'); 
    signal feedback   : std_logic;
    signal next_data  : std_logic_vector(n-1 downto 0);

begin
    -- Proper feedback (for n=8, a maximal-length configuration)
    feedback <= data_array(7) xor data_array(5) xor data_array(4) xor data_array(3);

    -- Seeding logic using a simple assignment instead of a MUX
    next_data(n-1) <= seed_in when seed_en = '1' else feedback;

    -- Shift register behavior
    SHIFT_GEN: for i in 0 to n-2 generate
        next_data(i) <= data_array(i+1);
    end generate;

    -- Instantiate n D flip-flops
    DFF_GEN: for i in 0 to n-1 generate
        dff_i: entity work.D_FlipFlop(behavioral)
            port map(
                Clk => Clk,
                D   => next_data(i),
                Q   => data_array(i)
            );
    end generate;

    -- Assign LFSR output
    data_out <= data_array;

end structural;
