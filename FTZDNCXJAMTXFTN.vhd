----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins / Shivani Ganti
-- 
-- Create Date: 11/15/2017 10:52:58 PM
-- Design Name: 
-- Module Name: Score_Counter - Behavioral
-- Project Name: Pong_Game
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Added input signal RST
-- Revision 0.03 - Added output signal Clk_Out
-- Revision 0.04 - Added Arb_Clk signal
-- Revision 0.05 - Removed input Signal Div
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

entity Score_Counter is
    Port ( Clk : in STD_LOGIC;
           RST : in STD_LOGIC;
           Clk_Out : out STD_LOGIC; 
           Q : out STD_LOGIC_VECTOR (3 downto 0));
end Score_Counter;

architecture Behavioral of Score_Counter is

    signal Arb_Count : unsigned (3 downto 0) := X"0"; -- Stored as our output Digit
    signal Arb_Clk : std_logic := '1';                -- Stored as our output Clock

begin

    counting: process (Clk, RST)
        variable count : unsigned (3 downto 0) := X"0";
    begin
    
        if (RST = '1') then
            Arb_Count <= X"0";
            count := X"0";
            Arb_Clk <= '1';
        elsif (rising_edge(Clk)) then
            count := count + 1;
            if (count = X"1") then
                count := X"0";
                if (Arb_Count = X"9") then
                    Arb_Count <= X"0";
                    Arb_Clk <= not Arb_Clk;
                elsif (Arb_Count = X"5") then
                    Arb_Clk <= not Arb_Clk;
                    Arb_Count <= Arb_Count + 1;
                else
                    Arb_Count <= Arb_Count + 1;
                end if;
            end if;
        end if;
    
    end process;
    
    Q <= std_logic_vector(Arb_Count);
    Clk_Out <= Arb_Clk;

end Behavioral;
