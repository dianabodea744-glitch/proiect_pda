----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins / Shivani Ganti
-- 
-- Create Date: 11/29/2017 10:22:38 AM
-- Design Name: 
-- Module Name: Flow_FSM - Behavioral
-- Project Name: Pong_Game
-- Description: 
-- 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Flow_FSM is
    Port ( Clk : in STD_LOGIC;                          --  Clk: Refresh rate of the FSM
         Fail : in STD_LOGIC;                         --  Fail: Input from the image processor determining if the game should end
         Timer : in STD_LOGIC;                        --  Timer: Input from the timer telling if the FSM needs to advance to the next level
         --Bttn_S : in STD_LOGIC;                       --  Bttn_S: Start button input
         Bttn_RST : in STD_LOGIC;                     --  Bttn_RST: Reset button input
         Pres_S : out STD_LOGIC_VECTOR (2 downto 0)); --  Pres_S: Present State output to other devices
end Flow_FSM;

architecture Behavioral of Flow_FSM is

    -- Signals
    signal NS,                                          --  NS: Next state of the device
    PS : STD_LOGIC_VECTOR (2 DOWNTO 0) := "000"; --  PS: Present State of the device

begin

    Pres_S <= PS;

    -- Update: updates the present state to the next state when the clock ticks
   update: process (Clk)
begin
    if rising_edge(Clk) then
        PS <= NS;
    end if;
end process;

next_state: process (PS, Fail, Timer, Bttn_RST)
begin
    NS <= PS;

    case PS is

        when "000" => -- Start Screen
            if Bttn_RST = '1' then
                NS <= "001";
            end if;

        when "001" => -- Level 1
            if Fail = '1' then
                NS <= "110";
            elsif Timer = '1' then
                NS <= "010";
            end if;

        when "010" => -- Level 2
            if Fail = '1' then
                NS <= "110";
            elsif Timer = '1' then
                NS <= "011";
            end if;

        when "011" => -- Level 3
            if Fail = '1' then
                NS <= "110";
            end if;

        when "100" => -- Level 4
            if Fail = '1' then
                NS <= "110";
            elsif Timer = '1' then
                NS <= "101";
            end if;

        when "101" => -- Level 5
            if Fail = '1' then
                NS <= "110";
            end if;

        when "110" => -- Game Over
            if Bttn_RST = '1' then
                NS <= "000";
            end if;

        when others =>
            NS <= "000";

    end case;
end process;
end Behavioral;
