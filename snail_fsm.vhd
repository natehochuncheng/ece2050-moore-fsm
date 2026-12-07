library ieee;
use ieee.std_logic_1164.all;

entity snail_fsm is
    port (
        CLK     : in  std_logic;
        Reset   : in  std_logic;
        Crawled : in  std_logic;
        Smile   : out std_logic
    );
end entity snail_fsm;

architecture rtl of snail_fsm is
    subtype state_code is std_logic_vector(1 downto 0);
    constant S0 : state_code := "00";  -- Last bit was 1, no smile.
    constant S1 : state_code := "01";  -- Last bit was 0, no smile.
    constant S2 : state_code := "10";  -- Just sampled 01, smile.
    signal state, next_state : state_code;

    -- Preserve the specified two-bit state register in Vivado synthesis.
    attribute fsm_encoding : string;
    attribute fsm_encoding of state : signal is "none";
begin
    -- Two state flip-flops with active-high asynchronous reset.
    state_register : process (CLK, Reset)
    begin
        if Reset = '1' then
            state <= S0;
        elsif rising_edge(CLK) then
            state <= next_state;
        end if;
    end process state_register;

    transition_logic : process (state, Crawled)
    begin
        next_state <= S0;
        case state is
            when S0 | S2 =>
                if Crawled = '0' then
                    next_state <= S1;
                end if;
            when S1 =>
                if Crawled = '0' then
                    next_state <= S1;
                elsif Crawled = '1' then
                    next_state <= S2;
                end if;
            when others =>
                next_state <= S0;  -- Recover from unused state 11.
        end case;
    end process transition_logic;

    -- Moore output: only S2 (10) produces a smile.
    Smile <= state(1) and not state(0);
end architecture rtl;
