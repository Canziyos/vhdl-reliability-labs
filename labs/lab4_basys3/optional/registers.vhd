library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Nbit_Register is
    Generic ( N : integer := 4 );  -- Default to 4-bit register
    Port (
        clk   : in  STD_LOGIC;
        LD_B  : in  STD_LOGIC;  -- Load enable
        D     : in  STD_LOGIC_VECTOR(N-1 downto 0);
        Q     : out STD_LOGIC_VECTOR(N-1 downto 0)
    );
end Nbit_Register;

architecture Behavioral of Nbit_Register is
    signal reg : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');  -- Register storage
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if LD_B = '1' then
                reg <= D;  -- Load data when LD_B is high
            end if;
        end if;
    end process;
    Q <= reg;  -- Output the register value
end Behavioral;

-----------E Shift Register---------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity E_Register is
    Generic ( N : integer := 1 );  -- Default to 1-bit
    Port (
        clk      : in  STD_LOGIC;
        LD_E     : in  STD_LOGIC;  -- Load enable for parallel load
        Shft_Rt  : in  STD_LOGIC;  -- Shift enable
        D        : in  STD_LOGIC_VECTOR(N-1 downto 0);  -- Parallel input
        Q        : out STD_LOGIC_VECTOR(N-1 downto 0)   -- Output register
    );
end E_Register;

architecture Behavioral of E_Register is
    signal reg : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');  -- Internal register
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if LD_E = '1' then
                reg <= D;  -- Load input D into the register
            elsif Shft_Rt = '1' then
                if N = 1 then
                    reg <= (others => '0');  -- If N=1, just set to 0
                else
                    reg <= '0' & reg(N-1 downto 1);  -- Shift right, insert 0 at MSB
                end if;
            end if;
        end if;
    end process;

    Q <= reg;  -- Output assignment
end Behavioral;

--------P Register------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity P_Register is
    Generic (N : integer := 4);
    Port (
        clk     : in  STD_LOGIC;
        load_PH : in  STD_LOGIC;  -- Load signal for PH
        load_PL : in  STD_LOGIC;  -- Load signal for PL
        clear_PH: in  STD_LOGIC;  -- Clear signal for PH
        shift   : in  STD_LOGIC;  -- Shift right control
        shift_in: in  STD_LOGIC;  -- Bit to shift into PH
        D_PH    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        D_PL    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        P       : out STD_LOGIC_VECTOR(2*N-1 downto 0)  -- Full P register output
    );
end P_Register;

architecture Behavioral of P_Register is
    signal PH : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
    signal PL : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            -- Clear PH
            if clear_PH = '1' then
                PH <= (others => '0');
            end if;

            -- Load PH
            if load_PH = '1' then
                PH <= D_PH;
            end if;

            -- Load PL
            if load_PL = '1' then
                PL <= D_PL;
            end if;

            -- Right Shift Operation with Shift-In for PH
            if shift = '1' then
                PL <= PH(0) & PL(N-1 downto 1);  -- Shift PL, MSB from PH LSB
                PH <= shift_in & PH(N-1 downto 1);  -- Shift PH, MSB from shift_in
            end if;
        end if;
    end process;

    P <= PH & PL;  -- Full product output (PH + PL )
end Behavioral;
