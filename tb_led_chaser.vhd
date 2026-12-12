-- Testbench: uses a tiny divider (CLK_FREQ=8, STEP_FREQ=1 -> step every 8 clocks)
-- so all four patterns are visible in a short simulation.
library ieee;
use ieee.std_logic_1164.all;

entity tb_led_chaser is
end entity;

architecture sim of tb_led_chaser is
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal sw  : std_logic_vector(1 downto 0) := "00";
    signal led : std_logic_vector(7 downto 0);
begin
    uut: entity work.led_chaser
        generic map (CLK_FREQ => 8, STEP_FREQ => 1)
        port map (clk => clk, rst => rst, sw => sw, led => led);

    clk <= not clk after 5 ns;   -- 100 MHz sim clock

    process
    begin
        wait for 20 ns;  rst <= '0';
        sw <= "00"; wait for 800 ns;   -- left to right
        sw <= "01"; wait for 800 ns;   -- right to left
        sw <= "10"; wait for 400 ns;   -- alternate
        sw <= "11"; wait for 400 ns;   -- all ON/OFF
        report "Simulation done";
        wait;
    end process;
end architecture;
