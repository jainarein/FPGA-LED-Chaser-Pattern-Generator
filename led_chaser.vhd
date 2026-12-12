----------------------------------------------------------------------------------
-- Project 5 : FPGA-Based LED Chaser and Pattern Generator
-- Concepts  : Clock divider (counter), FSM, shift register
--
-- sw(1:0) pattern select:
--   "00" -> Left-to-Right chaser   (10000000 -> 01000000 -> ... -> 00000001)
--   "01" -> Right-to-Left chaser   (00000001 -> 00000010 -> ... -> 10000000)
--   "10" -> Alternate blinking     (10101010 <-> 01010101)
--   "11" -> All LEDs ON/OFF        (11111111 <-> 00000000)
--
-- Set CLK_FREQ to your board clock (e.g. 100 MHz Basys3/Nexys, 50 MHz DE10/DE0).
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_chaser is
    generic (
        CLK_FREQ  : integer := 100_000_000;  -- board clock in Hz
        STEP_FREQ : integer := 4             -- pattern steps per second
    );
    port (
        clk  : in  std_logic;
        rst  : in  std_logic;                     -- active-high reset (push button)
        sw   : in  std_logic_vector(1 downto 0);  -- pattern select
        led  : out std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of led_chaser is

    ------------------------------------------------------------------
    -- 1. Clock divider: counter producing a 1-cycle "tick" enable
    --    (better practice than generating a new slow clock)
    ------------------------------------------------------------------
    constant DIV_MAX : integer := CLK_FREQ / STEP_FREQ - 1;
    signal div_cnt   : integer range 0 to DIV_MAX := 0;
    signal tick      : std_logic := '0';

    ------------------------------------------------------------------
    -- 2. FSM: one state per pattern
    ------------------------------------------------------------------
    type state_t is (S_LEFT_RIGHT, S_RIGHT_LEFT, S_ALTERNATE, S_ALL_BLINK);
    signal state, next_state : state_t := S_LEFT_RIGHT;

    ------------------------------------------------------------------
    -- 3. Shift register holding the LED pattern
    ------------------------------------------------------------------
    signal shreg : std_logic_vector(7 downto 0) := "10000000";

begin

    -- Clock divider ---------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                div_cnt <= 0;
                tick    <= '0';
            elsif div_cnt = DIV_MAX then
                div_cnt <= 0;
                tick    <= '1';
            else
                div_cnt <= div_cnt + 1;
                tick    <= '0';
            end if;
        end if;
    end process;

    -- FSM next-state logic (driven by switches) -----------------------
    process(sw)
    begin
        case sw is
            when "00"   => next_state <= S_LEFT_RIGHT;
            when "01"   => next_state <= S_RIGHT_LEFT;
            when "10"   => next_state <= S_ALTERNATE;
            when others => next_state <= S_ALL_BLINK;
        end case;
    end process;

    -- FSM state register + shift register update ----------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= S_LEFT_RIGHT;
                shreg <= "10000000";

            elsif next_state /= state then
                -- Pattern changed: load the starting value of the new pattern
                state <= next_state;
                case next_state is
                    when S_LEFT_RIGHT => shreg <= "10000000";
                    when S_RIGHT_LEFT => shreg <= "00000001";
                    when S_ALTERNATE  => shreg <= "10101010";
                    when S_ALL_BLINK  => shreg <= "11111111";
                end case;

            elsif tick = '1' then
                case state is
                    when S_LEFT_RIGHT =>      -- rotate right (LED moves left->right)
                        shreg <= shreg(0) & shreg(7 downto 1);
                    when S_RIGHT_LEFT =>      -- rotate left  (LED moves right->left)
                        shreg <= shreg(6 downto 0) & shreg(7);
                    when S_ALTERNATE =>       -- 10101010 <-> 01010101
                        shreg <= not shreg;
                    when S_ALL_BLINK =>       -- 11111111 <-> 00000000
                        shreg <= not shreg;
                end case;
            end if;
        end if;
    end process;

    led <= shreg;

end architecture;
