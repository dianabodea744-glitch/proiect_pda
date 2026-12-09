----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins
-- 
-- Create Date: 11/30/2017 02:54:05 PM
-- Design Name: 
-- Module Name: Start_Debounce - Behavioral
-- Project Name: Pong_Game
-- Description: Debouncer for the start button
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

entity Start_Debounce is
    Port ( S_in : in STD_LOGIC;
           Clk : in STD_LOGIC;
           S_out : out STD_LOGIC);
end Start_Debounce;

architecture Behavioral of Start_Debounce is

    signal S_last : std_logic := '0';

begin

    d_bounce: process (S_in,Clk)
    begin
        if (rising_edge(Clk)) then
            if (S_in = S_last) then
                S_out <= '0';
            else
                S_out <= S_in;
            end if;
            S_last <= S_in;
        end if;
    end process;

end Behavioral;
