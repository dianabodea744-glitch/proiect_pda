----------------------------------------------------------------------------------
-- Company: Cal Poly San Luis Obispo
-- Engineer: Chase Timmins / Shivani Ganti
--
-- Modified: Two vertical paddles (left X=1, right X=38)
-- Module Name: IMG_Process
-- Project Name: Pong_Game
--
-- Paddle 1 is at X = 1, paddle 2 at X = 38. Both move vertically.
-- P_X1/P_X2 and P2_X1/P2_X2 carry the upper and lower Y coordinates of each paddle.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity IMG_Process is
    Port (
        Bttn_L   : in  STD_LOGIC;                    -- Move paddle up
        Bttn_R   : in  STD_LOGIC;                    -- Move paddle down
        Bttn_L2  : in  STD_LOGIC;                    -- Player 2: move paddle up
        Bttn_R2  : in  STD_LOGIC;                    -- Player 2: move paddle down
        Bttn_RST : in  STD_LOGIC;                    -- Reset button
        Clk      : in  STD_LOGIC;                    -- Animation clock
        Clk_fast : in  STD_LOGIC;                    -- System clock, used only for the random start direction
        PS       : in  STD_LOGIC_VECTOR (2 downto 0);-- Present state of FSM
        B_X      : out STD_LOGIC_VECTOR (5 downto 0);-- Ball X position
        B_Y      : out STD_LOGIC_VECTOR (4 downto 0);-- Ball Y position
        P_X1     : out STD_LOGIC_VECTOR (5 downto 0);-- Paddle upper Y coordinate
        P_X2     : out STD_LOGIC_VECTOR (5 downto 0);-- Paddle lower Y coordinate
        P2_X1    : out STD_LOGIC_VECTOR (5 downto 0);-- Paddle 2 upper Y coordinate
        P2_X2    : out STD_LOGIC_VECTOR (5 downto 0);-- Paddle 2 lower Y coordinate
        Fail     : out STD_LOGIC
    );
end IMG_Process;

architecture Behavioral of IMG_Process is

    constant X_PADDLE  : unsigned(5 downto 0) := to_unsigned(1, 6);   -- paddle 1 column
    constant X_PADDLE2 : unsigned(5 downto 0) := to_unsigned(38, 6);  -- paddle 2 column
    constant X_MAX    : unsigned(5 downto 0) := to_unsigned(39, 6);
    constant Y_MAX    : unsigned(4 downto 0) := to_unsigned(28, 5);
    constant PADDLE_LENGTH_MINUS_ONE : unsigned(5 downto 0) := to_unsigned(4, 6);

    signal CEN    : STD_LOGIC;
    signal Ball_X : unsigned(5 downto 0) := (others => '0');
    signal Pad_X1 : unsigned(5 downto 0) := to_unsigned(12, 6);
    signal Pad_X2 : unsigned(5 downto 0) := to_unsigned(16, 6);
    signal Pad2_X1 : unsigned(5 downto 0) := to_unsigned(12, 6);
    signal Pad2_X2 : unsigned(5 downto 0) := to_unsigned(16, 6);
    signal Ball_Y : unsigned(4 downto 0) := to_unsigned(28, 5);
    signal Ball_V : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal Rnd_V   : STD_LOGIC_VECTOR(1 downto 0) := "00";  -- free-running counter
    signal Start_V : STD_LOGIC_VECTOR(1 downto 0) := "00";  -- start direction, frozen when reset is released
    signal Started : STD_LOGIC := '0';                      -- '0' until the ball takes its start direction

begin

    -- Random start direction: the counter runs on the fast clock and its value
    -- is sampled while the reset button is held, so it freezes on release.
    random_dir: process (Clk_fast)
    begin
        if rising_edge(Clk_fast) then
            Rnd_V <= std_logic_vector(unsigned(Rnd_V) + 1);
            if Bttn_RST = '1' then
                Start_V <= Rnd_V;
            end if;
        end if;
    end process;

    -- Stop animation in the relevant FSM states.
    state_logic: process (PS)
    begin
        case PS is
            when "000" =>
                CEN <= '0';
            when "110" =>
                CEN <= '0';
            when others =>
                CEN <= '1';
        end case;
    end process;

    -- Ball movement and collision detection.
    -- Ball_V:
    -- "00" = up-right, "01" = up-left,
    -- "10" = down-left, "11" = down-right.
    next_ball: process (Clk, Bttn_RST)
    begin
        if Bttn_RST = '1' then
            Ball_X  <= to_unsigned(19, 6);   -- start in the middle of the field
            Ball_Y  <= to_unsigned(14, 5);
            Ball_V  <= "00";
            Started <= '0';
            Fail    <= '0';

        elsif rising_edge(Clk) then
            if CEN = '1' then
                if Started = '0' then
                    -- First tick after reset: take the random direction.
                    Ball_V  <= Start_V;
                    Started <= '1';
                else
                    case Ball_V is

                        -- Moving up and right.
                        when "00" =>
                            if Ball_X = X_PADDLE2 then
                                -- Check whether the ball hits paddle 2.
                                if (Ball_Y >= Pad2_X1) and (Ball_Y <= Pad2_X2) then
                                    Fail <= '0';

                                    if Ball_Y = 0 then
                                        -- Paddle and top boundary at the same time.
                                        Ball_V <= "10";
                                        Ball_X <= Ball_X - 1;
                                        Ball_Y <= Ball_Y + 1;
                                    else
                                        -- Reflect horizontal direction: up-right -> up-left.
                                        Ball_V <= "01";
                                        Ball_X <= Ball_X - 1;
                                        Ball_Y <= Ball_Y - 1;
                                    end if;
                                else
                                    Fail <= '1';
                                end if;

                            elsif Ball_Y = 0 then
                                -- Top wall.
                                Fail <= '0';
                                Ball_V <= "11";
                                Ball_X <= Ball_X + 1;
                                Ball_Y <= Ball_Y + 1;

                            else
                                Fail <= '0';
                                Ball_X <= Ball_X + 1;
                                Ball_Y <= Ball_Y - 1;
                            end if;

                        -- Moving up and left.
                        when "01" =>
                            if Ball_X = X_PADDLE then
                                -- Check whether the ball hits the vertical paddle.
                                if (Ball_Y >= Pad_X1) and (Ball_Y <= Pad_X2) then
                                    Fail <= '0';

                                    if Ball_Y = 0 then
                                        -- Paddle and top boundary at the same time.
                                        Ball_V <= "11";
                                        Ball_X <= Ball_X + 1;
                                        Ball_Y <= Ball_Y + 1;
                                    else
                                        -- Reflect horizontal direction: up-left -> up-right.
                                        Ball_V <= "00";
                                        Ball_X <= Ball_X + 1;
                                        Ball_Y <= Ball_Y - 1;
                                    end if;
                                else
                                    Fail <= '1';
                                end if;

                            elsif Ball_Y = 0 then
                                -- Top wall.
                                Fail <= '0';
                                Ball_V <= "10";
                                Ball_X <= Ball_X - 1;
                                Ball_Y <= Ball_Y + 1;

                            else
                                Fail <= '0';
                                Ball_X <= Ball_X - 1;
                                Ball_Y <= Ball_Y - 1;
                            end if;

                        -- Moving down and left.
                        when "10" =>
                            if Ball_X = X_PADDLE then
                                -- Check whether the ball hits the vertical paddle.
                                if (Ball_Y >= Pad_X1) and (Ball_Y <= Pad_X2) then
                                    Fail <= '0';

                                    if Ball_Y = Y_MAX then
                                        -- Paddle and bottom boundary at the same time.
                                        Ball_V <= "00";
                                        Ball_X <= Ball_X + 1;
                                        Ball_Y <= Ball_Y - 1;
                                    else
                                        -- Reflect horizontal direction: down-left -> down-right.
                                        Ball_V <= "11";
                                        Ball_X <= Ball_X + 1;
                                        Ball_Y <= Ball_Y + 1;
                                    end if;
                                else
                                    Fail <= '1';
                                end if;

                            elsif Ball_Y = Y_MAX then
                                -- Bottom wall.
                                Fail <= '0';
                                Ball_V <= "01";
                                Ball_X <= Ball_X - 1;
                                Ball_Y <= Ball_Y - 1;

                            else
                                Fail <= '0';
                                Ball_X <= Ball_X - 1;
                                Ball_Y <= Ball_Y + 1;
                            end if;

                        -- Moving down and right.
                        when others =>
                            if Ball_X = X_PADDLE2 then
                                -- Check whether the ball hits paddle 2.
                                if (Ball_Y >= Pad2_X1) and (Ball_Y <= Pad2_X2) then
                                    Fail <= '0';

                                    if Ball_Y = Y_MAX then
                                        -- Paddle and bottom boundary at the same time.
                                        Ball_V <= "01";
                                        Ball_X <= Ball_X - 1;
                                        Ball_Y <= Ball_Y - 1;
                                    else
                                        -- Reflect horizontal direction: down-right -> down-left.
                                        Ball_V <= "10";
                                        Ball_X <= Ball_X - 1;
                                        Ball_Y <= Ball_Y + 1;
                                    end if;
                                else
                                    Fail <= '1';
                                end if;

                            elsif Ball_Y = Y_MAX then
                                -- Bottom wall.
                                Fail <= '0';
                                Ball_V <= "00";
                                Ball_X <= Ball_X + 1;
                                Ball_Y <= Ball_Y - 1;

                            else
                                Fail <= '0';
                                Ball_X <= Ball_X + 1;
                                Ball_Y <= Ball_Y + 1;
                            end if;

                    end case;
                end if;
            end if;
        end if;
    end process;

    -- Vertical paddle movement.
    -- Bttn_L moves the paddle up; Bttn_R moves it down.
    next_paddle: process (Clk, Bttn_RST)
    begin
        if Bttn_RST = '1' then
            Pad_X1  <= to_unsigned(12, 6);
            Pad_X2  <= to_unsigned(16, 6);
            Pad2_X1 <= to_unsigned(12, 6);
            Pad2_X2 <= to_unsigned(16, 6);

        elsif rising_edge(Clk) then
            if CEN = '1' then

                if (Bttn_L = '1') and (Bttn_R = '0') then
                    -- Move up, without crossing the top edge.
                    if Pad_X1 > 0 then
                        Pad_X1 <= Pad_X1 - 1;
                        Pad_X2 <= Pad_X2 - 1;
                    end if;

                elsif (Bttn_L = '0') and (Bttn_R = '1') then
                    -- Move down, without crossing the bottom edge.
                    if Pad_X2 < Y_MAX then
                        Pad_X1 <= Pad_X1 + 1;
                        Pad_X2 <= Pad_X2 + 1;
                    end if;
                end if;

                -- Paddle 2: Bttn_L2 moves up, Bttn_R2 moves down.
                if (Bttn_L2 = '1') and (Bttn_R2 = '0') then
                    if Pad2_X1 > 0 then
                        Pad2_X1 <= Pad2_X1 - 1;
                        Pad2_X2 <= Pad2_X2 - 1;
                    end if;

                elsif (Bttn_L2 = '0') and (Bttn_R2 = '1') then
                    if Pad2_X2 < Y_MAX then
                        Pad2_X1 <= Pad2_X1 + 1;
                        Pad2_X2 <= Pad2_X2 + 1;
                    end if;
                end if;

            end if;
        end if;
    end process;

    -- Connect internal signals to the module outputs.
    B_X  <= std_logic_vector(Ball_X);
    B_Y  <= std_logic_vector(Ball_Y);
    P_X1 <= std_logic_vector(Pad_X1);
    P_X2 <= std_logic_vector(Pad_X2);
    P2_X1 <= std_logic_vector(Pad2_X1);
    P2_X2 <= std_logic_vector(Pad2_X2);

end Behavioral;