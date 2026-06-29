library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Sequential_Multiplier is
    Generic ( N : integer := 4 );  -- Default to 4-bit multiplier
    Port (
        clk       : in  STD_LOGIC;
        resetn    : in  STD_LOGIC;
        start     : in  STD_LOGIC;
        A         : in  STD_LOGIC_VECTOR(N-1 downto 0);
        B         : in  STD_LOGIC_VECTOR(N-1 downto 0);
        P         : out STD_LOGIC_VECTOR(2*N-1 downto 0)
    );
end Sequential_Multiplier;

architecture Structural of Sequential_Multiplier is
    -- Internal signals
    signal load_B, load_PH, load_PL, load_E, load_Cnt : STD_LOGIC := '0';
    signal shift_Rt, dec_Cnt, clr_PH, zero_flag       : STD_LOGIC := '0';
    signal Cnt_out                                    : STD_LOGIC_VECTOR(1 downto 0);
    signal B_reg_out, Sum                        : STD_LOGIC_VECTOR(N-1 downto 0);
    signal Cout, shift_in                             : STD_LOGIC;
    signal shift_in_vector : STD_LOGIC_VECTOR(0 downto 0);
    signal Cout_vector : STD_LOGIC_VECTOR(0 downto 0);
    signal B_masked : STD_LOGIC_VECTOR(N-1 downto 0); -- AND result
    signal P_reg : STD_LOGIC_VECTOR(2*N-1 downto 0);

    -- FSM States
    type state_type is (S0, S1, S2);
    signal state, next_state : state_type;

    -- Component Declarations
    component Nbit_Register is
        Generic (N : integer := 4);
        Port (
            clk   : in  STD_LOGIC;
            LD_B  : in  STD_LOGIC;
            D     : in  STD_LOGIC_VECTOR(N-1 downto 0);
            Q     : out STD_LOGIC_VECTOR(N-1 downto 0)
        );
    end component;

    component P_Register is
        Generic (N : integer := 4);
        Port (
            clk     : in  STD_LOGIC;
            load_PH : in  STD_LOGIC;
            load_PL : in  STD_LOGIC;
            clear_PH: in  STD_LOGIC;
            shift   : in  STD_LOGIC;
            shift_in: in  STD_LOGIC;
            D_PH    : in  STD_LOGIC_VECTOR(N-1 downto 0);
            D_PL    : in  STD_LOGIC_VECTOR(N-1 downto 0);
            P       : out STD_LOGIC_VECTOR(2*N-1 downto 0)
        );
    end component;

    component E_Register is
        Generic (N : integer := 1);
        Port (
            clk      : in  STD_LOGIC;
            LD_E     : in  STD_LOGIC;
            Shft_Rt  : in  STD_LOGIC;
            D        : in  STD_LOGIC_VECTOR(N-1 downto 0);
            Q        : out STD_LOGIC_VECTOR(N-1 downto 0)
        );
    end component;

    component Nbit_Adder is
        Generic (N : integer := 4);
        Port (
            A     : in  STD_LOGIC_VECTOR(N-1 downto 0);
            B     : in  STD_LOGIC_VECTOR(N-1 downto 0);
            Cin   : in  STD_LOGIC;
            S     : out STD_LOGIC_VECTOR(N-1 downto 0);
            Cout  : out STD_LOGIC
        );
    end component;

    component Nbit_Counter is
        Generic (N : integer := 2);
        Port (
            clk      : in  STD_LOGIC;
            resetn   : in  STD_LOGIC;
            LD_Cnt   : in  STD_LOGIC;
            en       : in  STD_LOGIC;
            up_down  : in  STD_LOGIC;
            syn_clr  : in  STD_LOGIC;
            D        : in  STD_LOGIC_VECTOR(N-1 downto 0);
            Q        : out STD_LOGIC_VECTOR(N-1 downto 0);
            min_tick : out STD_LOGIC
        );
    end component;

begin
    -- Instantiate B Register
    B_Reg : Nbit_Register
        generic map (N => 4)
        port map (
            clk   => clk,
            LD_B  => load_B,
            D     => B,
            Q     => B_reg_out
        );

    -- Instantiate P Register
    P_Regg : P_Register
        generic map (N => 4)
        port map (
            clk     => clk,
            load_PH => load_PH,
            load_PL => load_PL,
            clear_PH=> clr_PH,
            shift   => shift_Rt,
            shift_in=> shift_in,
            D_PH    => Sum,
            D_PL    => A,
            P       => P_reg
        );
        P <= P_reg;

    -- Instantiate E Register
    E_Reg : E_Register
        generic map (N => 1)
        port map (
            clk     => clk,
            LD_E    => load_E,
            Shft_Rt => shift_Rt,
            D       => Cout_vector,  -- Convert Cout to a 1-bit vector
            Q       => shift_in_vector
        );
       shift_in <= shift_in_vector(0); -- Extract bit
       Cout_vector(0) <= Cout;

    -- Instantiate 4-bit Adder
    B_masked <= B_reg_out and (N-1 downto 0 => P_reg(0));
    
    Adder : Nbit_Adder
        generic map (N => 4)
        port map (
            A     => P_reg(7 downto 4),
            B     => B_masked,
            Cin   => '0',
            S     => Sum,
            Cout  => Cout
        );

    -- Instantiate Counter
    Counter : Nbit_Counter
        generic map (N => 2)
        port map (
            clk      => clk,
            resetn   => resetn,
            LD_Cnt   => load_Cnt,
            en       => dec_Cnt,
            up_down  => '0',
            syn_clr  => '0',
            D        => "11",
            Q        => Cnt_out,
            min_tick => zero_flag
        );

    -- FSM Process
    process (clk, resetn)
    begin
        if resetn = '0' then
            state <= S0;
        elsif rising_edge(clk) then
            state <= next_state;
        end if;
    end process;

    -- Next State Logic
    process (state, start, zero_flag)
    begin
        case state is
            when S0 =>
                if start = '1' then
                    next_state <= S1;
                else
                    next_state <= S0;
                end if;
                
            when S1 =>
                if start = '0' then
                    next_state <= S2;
                else
                    next_state <= S1;
                end if;

            when S2 =>
                if zero_flag = '0' then
                    next_state <= S1;
                else
                    next_state <= S0;
                end if;
                
            when others =>
                next_state <= S0;
        end case;
    end process;

    -- Output Logic
    process (state, start)
    begin
        -- Default values
        load_PH  <= '0'; load_PL  <= '0'; load_E   <= '0';
        load_Cnt <= '0'; shift_Rt <= '0'; clr_PH   <= '0';
        dec_Cnt  <= '0'; load_B   <= '0';

        case state is
            when S0 =>
                if start = '1' then
                    clr_PH   <= '1';
                    load_PL  <= '1';
                    load_B   <= '1';
                    load_Cnt <= '1';
                end if;

            when S1 =>
                if start = '0' then
                    load_PH <= '1';
                    load_E  <= '1';
                end if;

            when S2 =>
                shift_Rt <= '1';
                dec_Cnt  <= '1';
                
        end case;
    end process;
end Structural;
