----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins / Shivani Ganti
-- 
-- Create Date: 11/15/2017 11:10:00 AM
-- Design Name: 
-- Module Name: Score_Handler - Behavioral
-- Project Name: Pong_Game
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Made PS a 3-bit Bus
-- Revision 0.03 - Added Signals Clk_1s and CEN
-- Revision 0.04 - Added Score_Counter 
-- Revision 0.05 - Added signal "Displayed"
-- Revision 0.06 - Made Clock Divider, Segment Driver, and Counters Modular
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

entity Score_Handler is
    Port ( PS : in STD_LOGIC_VECTOR (2 downto 0);
           Clk : in STD_LOGIC;
           RST : in STD_LOGIC;
           An : out STD_LOGIC_VECTOR (3 downto 0);
           Seg : out STD_LOGIC_VECTOR (6 downto 0));
end Score_Handler;

architecture Behavioral of Score_Handler is

    component Score_Counter is
        Port ( Clk : in STD_LOGIC;
               RST : in STD_LOGIC;
               Clk_Out : out STD_LOGIC;
               Q : out STD_LOGIC_VECTOR (3 downto 0));
    end component;
    
    component Clk_Div is
        Port ( Clk : in STD_LOGIC;
               CEN : in STD_LOGIC;
               Div : in STD_LOGIC_VECTOR (27 downto 0);
               Clk_Out : out STD_LOGIC);
    end component;
    
    component Seg_Driver is
        Port ( D1 : in STD_LOGIC_VECTOR (3 downto 0);
               D10 : in STD_LOGIC_VECTOR (3 downto 0);
               D100 : in STD_LOGIC_VECTOR (3 downto 0);
               D1000: in STD_LOGIC_VECTOR (3 downto 0);
               Clk : in STD_LOGIC;
               Anodes : out STD_LOGIC_VECTOR (3 downto 0);
               Digit : out STD_LOGIC_VECTOR (3 downto 0));
    end component;
    
    component Segment_Handler is
        Port ( Digit : in STD_LOGIC_VECTOR (3 downto 0);
               Cathodes : out STD_LOGIC_VECTOR (6 downto 0));
    end component;
    
    signal G_RST, Op_RST : std_logic := '0';
    signal CEN : std_logic;
    signal Clk_1s, Clk_500Hz : std_logic := '0';
    signal Ones, Tens, Hundreds, Thousands, temp : std_logic_vector (3 downto 0) := "0000";
    signal C0, C00, C000, C0000: std_logic;

begin

    -- Defining the operational reset
    Op_RST <= G_RST or RST;
    
    -- Defining the One Second Clock Divider
    Second_Div: Clk_Div port map (Clk => Clk, CEN => CEN, Div => X"2FAF080", Clk_Out => Clk_1s);
    
    -- Defining the 500Hz Clock Divider          -- We Always want the Display on
    Display_Clock: Clk_Div port map (Clk => Clk, CEN => '1', Div => X"00186A0", Clk_Out => Clk_500Hz);

    -- Defining Four Score counters, one per decminal place on the 7 Segment Display
    
    -- Counts by Ones
    count1: Score_Counter port map (Clk => Clk_1s, RST => Op_RST, Q => Ones, Clk_Out => C0);
    
    -- Counts by Tens
    count10: Score_Counter port map (Clk => C0, RST => Op_RST, Q => Tens, Clk_Out => C00);
    
    -- Counts by Hundreds
    count100: Score_Counter port map (Clk => C00, RST => Op_RST, Q => Hundreds, Clk_Out => C000);
    
    -- Counts by Thousands, as if anyone will get this far
    count1000: Score_Counter port map (Clk => C000, RST => Op_RST, Q => Thousands, Clk_Out => C0000);   
    
    -- Defining the Segment_Driver
    seg_drive: Seg_Driver port map (D1 => Ones, D10 => Tens, D100 => Hundreds, D1000 => Thousands, 
                                                     Clk => Clk_500Hz, Anodes => An, Digit => temp);
                                                                    
    -- Defining the Segment_Handler so that we get the correct Digit as output
    seg_hand: Segment_Handler port map (Digit => temp, Cathodes => Seg);

    -- State Process: Enabling and Disabling the counter based on the present state
    state: process (PS)
    begin
        case (PS) is
            when "000" =>
                CEN <= '0';
                G_RST <= '1';
            when "110" =>
                CEN <= '0';
                G_RST <= '0';
            when others =>
                CEN <= '1';
                G_RST <= '0';
        end case;
    end process;

    

end Behavioral;
