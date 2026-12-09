----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins
-- 
-- Create Date: 11/16/2017 02:28:23 AM
-- Design Name: 
-- Module Name: Seg_Driver - Behavioral
-- Project Name: Pong_Game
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Seg_Driver is
    Port ( D1 : in STD_LOGIC_VECTOR (3 downto 0);
           D10 : in STD_LOGIC_VECTOR (3 downto 0);
           D100 : in STD_LOGIC_VECTOR (3 downto 0);
           D1000: in STD_LOGIC_VECTOR (3 downto 0);
           Clk : in STD_LOGIC;
           Anodes : out STD_LOGIC_VECTOR (3 downto 0);
           Digit : out STD_LOGIC_VECTOR (3 downto 0));
end Seg_Driver;

architecture Behavioral of Seg_Driver is

begin

    -- Determines the correct outputs to send to the Segment_Handler and to the Anodes
    clocking: process (Clk)
        variable Seg : unsigned (1 downto 0) := "00"; -- Case / Control input
    begin
        if (rising_edge(Clk)) then -- It's Mux Time
            case (Seg) is
                when "00" =>
                    Digit <= D1;
                    Anodes <= "1110";
                when "01" =>
                    Digit <= D10;
                    Anodes <= "1101";
                when "10" =>
                    Digit <= D100;
                    Anodes <= "1011";
                when others =>
                    Digit <= D1000;
                    Anodes <= "0111";
            end case;
            Seg := Seg + 1;
        end if;
    end process;

end Behavioral;
