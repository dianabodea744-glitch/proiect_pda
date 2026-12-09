----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins
-- 
-- Create Date: 11/27/2017 01:32:42 AM
-- Design Name: 
-- Module Name: Play_Counter - Behavioral
-- Project Name: Pong_Game
-- Description: 
-- 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Added RST input signal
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

entity Play_Counter is
    Port ( Clk : in STD_LOGIC;                      -- Clk: System Clock Signal
         CEN : in STD_LOGIC;                      -- CEN: Count Enable 
         RST : in STD_LOGIC;                      -- RST: Reset Signal
         B_X : in STD_LOGIC_VECTOR (5 DOWNTO 0);  -- B_X: The X-position of the ball
         B_Y : in STD_LOGIC_VECTOR (4 DOWNTO 0);  -- B_Y: The Y-position of the ball
         P_L : in STD_LOGIC_VECTOR (5 DOWNTO 0);  -- P_L: The left X-coordinate of the paddle
         P_R : in STD_LOGIC_VECTOR (5 DOWNTO 0);  -- P_R: The right X-coordinate of the paddle
         P2_L : in STD_LOGIC_VECTOR (5 DOWNTO 0); -- P2_L: Upper Y-coordinate of paddle 2
         P2_R : in STD_LOGIC_VECTOR (5 DOWNTO 0); -- P2_R: Lower Y-coordinate of paddle 2
         WA : out STD_LOGIC_VECTOR (10 DOWNTO 0); -- WA:  The Address where we are writing a color to
         WD : out STD_LOGIC_VECTOR (7 DOWNTO 0)); -- WD:  The Color that we are writing at the determined address
end Play_Counter;

architecture Behavioral of Play_Counter is

    signal Arb_Count : std_logic_vector (10 downto 0) := "00000000000";
begin

    -- Counting: Simple counting process that acts as the control input for the mux
    counting: process (Clk,CEN,RST)
        variable col : unsigned (5 downto 0) := "000000";
        variable row : unsigned (4 downto 0) := "00000";
    begin
        if (RST = '1') then
            col := "000000";
            row := "00000";
        elsif (rising_edge(Clk)) then
            if (CEN = '1') then
                if ((col = "101000") and not (row = "11110")) then
                    col := "000000";
                    row := row + 1;
                elsif ((col = "101000") and (row = "11110")) then
                    col := "000000";
                    row := "00000";
                else
                    col := col + 1;
                end if;
            end if;
            -- This Conversion is used in order to obtain the correct address
            Arb_Count <= std_logic_vector(to_unsigned(to_integer(col) + to_integer(row)*64,Arb_Count'length));
        end if;

    end process;

    -- Draw: address = col + 64*row, so col = Arb_Count(5 downto 0) and row = Arb_Count(10 downto 6).
    -- We always write to the pixel currently being scanned; only the colour changes.
    draw: process (Arb_Count, B_X, B_Y, P_L, P_R, P2_L, P2_R)
        variable col : unsigned (5 downto 0);
        variable row : unsigned (4 downto 0);
    begin
        col := unsigned(Arb_Count(5 downto 0));
        row := unsigned(Arb_Count(10 downto 6));

        WA <= Arb_Count;
        WD <= X"00";                                                            -- default: black

        if col = 19 then                                                        -- middle line
            WD <= X"FF";
        elsif (col = unsigned(B_X)) and (row = unsigned(B_Y)) then              -- ball
            WD <= X"FF";
        elsif (col = 1) and (row >= unsigned(P_L)) and (row <= unsigned(P_R)) then      -- paddle 1 (left)
            WD <= X"FF";
        elsif (col = 38) and (row >= unsigned(P2_L)) and (row <= unsigned(P2_R)) then   -- paddle 2 (right)
            WD <= X"FF";
        end if;
    end process;

end Behavioral;