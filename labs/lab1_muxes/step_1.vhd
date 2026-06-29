library ieee;
use ieee.std_logic_1164.all;

entity hello_and is
    port (
        in1    : in  std_logic;
        in2    : in  std_logic;
        result : out std_logic
    );
end hello_and;

architecture rtl of hello_and is
    signal temp : std_logic; -- Internal wire
begin
    temp <= in1 AND in2;  -- AND operation assigned to temp
    result <= temp;       -- Assign temp to result
end rtl;

library ieee;
use ieee.std_logic_1164.all;

entity tb is end tb;

architecture tb_arc of tb is
    -- Component declaration for DUT
    component hello_and
        port (
            in1    : in  std_logic;
            in2    : in  std_logic;
            result : out std_logic
        );
    end component;

    -- Internal wires for connecting to DUT
    signal in1    : std_logic;
    signal in2    : std_logic;
    signal result : std_logic;

begin
    -- Instantiate DUT
    entity_instance_1: hello_and
        port map (in1 => in1, in2 => in2, result => result);

    -- Test process
    process is
    begin
        -- Apply test cases
        in1 <= '0'; in2 <= '0'; wait for 10 ns;
        in1 <= '0'; in2 <= '1'; wait for 10 ns;
        in1 <= '1'; in2 <= '0'; wait for 10 ns;
        in1 <= '1'; in2 <= '1'; wait;
    end process;

end tb_arc;

library ieee;
use ieee.std_logic_1164.all;

entity hello_and is
    port (
        in1    : in  std_logic;
        in2    : in  std_logic;
        result : out std_logic
    );
end hello_and;

architecture rtl of hello_and is
    signal temp : std_logic; -- Internal wire
begin
    temp <= in1 AND in2;  -- AND operation assigned to temp.
    result <= temp;       -- Assign temp to result.
end rtl;

library ieee;
use ieee.std_logic_1164.all;

entity tb is end tb;

architecture tb_arc of tb is
    -- Component declaration for DUT
    component hello_and
        port (
            in1    : in  std_logic;
            in2    : in  std_logic;
            result : out std_logic
        );
    end component;

    -- Internal wires.
    signal in1    : std_logic;
    signal in2    : std_logic;
    signal result : std_logic;

begin
    -- Instantiate.
    entity_instance_1: hello_and
        port map (in1 => in1, in2 => in2, result => result);

    -- Test process.
    process is
    begin
        -- Apply test cases
        in1 <= '0'; in2 <= '0'; wait for 10 ns;
        in1 <= '0'; in2 <= '1'; wait for 10 ns;
        in1 <= '1'; in2 <= '0'; wait for 10 ns;
        in1 <= '1'; in2 <= '1'; wait;
    end process;

end tb_arc;
