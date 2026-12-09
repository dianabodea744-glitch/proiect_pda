----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins / Shivani Ganti
-- 
-- Create Date: 11/16/2017 01:31:17 AM
-- Design Name: 
-- Module Name: Clk_Div - Behavioral
-- Project Name: Pong_Game
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Added input signal CEN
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

entity Clk_Div is
    Port ( Clk : in STD_LOGIC;
           CEN : in STD_LOGIC;
           Div : in STD_LOGIC_VECTOR (27 downto 0);
           Clk_Out : out STD_LOGIC);
end Clk_Div;

architecture Behavioral of Clk_Div is

    signal Tog: std_logic := '0';

begin

    process (Clk)
        variable count : unsigned (27 downto 0) := X"0000000";
    begin
        if (CEN = '1') then
                if (rising_edge(Clk)) then
                    count := count  + 1;
                    if (count = unsigned(Div)) then
                        Tog <= not Tog;
                        count := X"0000000";
                    end if;
                end if;
--        elsif (CEN = '0')
--            count := X"0000000";
        end if;
    end process;
    
    Clk_Out <= Tog;

end Behavioral;
