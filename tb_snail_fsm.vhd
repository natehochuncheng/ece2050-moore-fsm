library ieee;
use ieee.std_logic_1164.all;

entity tb_snail_fsm is
end entity tb_snail_fsm;

architecture sim of tb_snail_fsm is
    constant HALF_PERIOD : time := 2500 ms;
    constant FIGURE_END  : time := 50 sec;
    constant RESET_START : time := 3300 ms;
    constant RESET_END   : time := 5750 ms;
    constant SETTLE      : time := 1 ms;

    signal CLK     : std_logic := '1';
    signal Reset   : std_logic := '0';
    signal Crawled : std_logic := '0';
    signal Smile   : std_logic;
begin
    dut : entity work.snail_fsm(rtl)
        port map (CLK => CLK, Reset => Reset, Crawled => Crawled, Smile => Smile);

    clock_driver : process
    begin
        while now + HALF_PERIOD < FIGURE_END loop
            wait for HALF_PERIOD;
            CLK <= not CLK;
        end loop;
        wait;
    end process clock_driver;

    stimulus : process
    begin
        -- The reset times are estimated from the PDF's 5 s grid.
        Reset   <= '1' after RESET_START, '0' after RESET_END;
        Crawled <= '1' after 2500 ms, '0' after 17500 ms;

        -- After reset, the specified inputs never produce a sampled 01.
        wait for RESET_START + SETTLE;
        loop
            assert Smile = '0'
                report "Smile must stay low after reset for this stimulus"
                severity failure;
            exit when now = FIGURE_END;
            wait on Smile for FIGURE_END - now;
        end loop;
        report "Assignment waveform passed";
        wait;
    end process stimulus;
end architecture sim;
