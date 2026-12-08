-- ============================================================
-- workSpace name: twelve_pointed_star
-- design/entity name: starShape
-- architecture name: structural
-- testbench name: starShape_TB
-- ============================================================

-- ============================================================
-- Design code
-- ============================================================
-- Project: twelve_pointed_star (version 2, structural)
-- ============================================================

-- ------------------------------------------------------------
-- Block 1: star_geometry
-- ------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.MATH_REAL.ALL;

-- ------------------------------------------------------------
-- Entity: star_geometry
-- ------------------------------------------------------------
entity star_geometry is
port (
    pixel_x     : in  integer range 0 to 1023;
    pixel_y     : in  integer range 0 to 1023;
    center_x    : in  integer range 0 to 1023;
    center_y    : in  integer range 0 to 1023;
    inside_star : out std_logic
);
end star_geometry;

-- ------------------------------------------------------------
-- Architecture: Behavioral
-- ------------------------------------------------------------
architecture Behavioral of star_geometry is
    constant PI           : real := 3.14159265358979323846;
    constant OUTER_RADIUS : real := 100.0;
    constant INNER_RADIUS : real := 55.0;
begin
    process(pixel_x, pixel_y, center_x, center_y)
        variable dx, dy, radius, angle     : real;
        variable position, boundary_radius : real;
    begin
        dx := real(pixel_x - center_x);
        dy := real(center_y - pixel_y);
        radius := sqrt(dx * dx + dy * dy);

        if (dx = 0.0) and (dy = 0.0) then
            angle := 0.0;
        else
            angle := arctan(dy, dx);
        end if;

        if angle < 0.0 then
            angle := angle + 2.0 * PI;
        end if;

        -- position inside the 30-degree sector (0 = tip, 0.5 = valley)
        position := angle / (PI / 6.0);
        position := position - floor(position);
        if position > 0.5 then
            position := 1.0 - position;
        end if;

        boundary_radius := INNER_RADIUS
            + (OUTER_RADIUS - INNER_RADIUS) * (1.0 - position * 2.0);

        if radius <= boundary_radius then
            inside_star <= '1';
        else
            inside_star <= '0';
        end if;
    end process;
end Behavioral;

-- ------------------------------------------------------------
-- Block 2: star_color
-- ------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- ------------------------------------------------------------
-- Entity: star_color
-- ------------------------------------------------------------
entity star_color is
port (
    clk         : in  std_logic;
    reset       : in  std_logic;
    enable      : in  std_logic;
    inside_star : in  std_logic;
    pattern_on  : out std_logic;
    rgb_out     : out std_logic_vector(11 downto 0)
);
end star_color;

-- ------------------------------------------------------------
-- Architecture: Behavioral
-- ------------------------------------------------------------
architecture Behavioral of star_color is
    constant GOLDEN_COLOR     : std_logic_vector(11 downto 0) := "111110100000";
    constant BACKGROUND_COLOR : std_logic_vector(11 downto 0) := "000100010011";
begin
    process(clk, reset)
    begin
        if reset = '1' then
            pattern_on <= '0';
            rgb_out    <= (others => '0');
        elsif rising_edge(clk) then
            if (enable = '1') and (inside_star = '1') then
                pattern_on <= '1';
                rgb_out    <= GOLDEN_COLOR;
            else
                pattern_on <= '0';
                rgb_out    <= BACKGROUND_COLOR;
            end if;
        end if;
    end process;
end Behavioral;

-- ------------------------------------------------------------
-- Top level: starShape (port map)
-- ------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- ------------------------------------------------------------
-- Entity: starShape
-- ------------------------------------------------------------
entity starShape is
port (
    clk        : in  std_logic;
    reset      : in  std_logic;
    enable     : in  std_logic;
    pixel_x    : in  integer range 0 to 1023;
    pixel_y    : in  integer range 0 to 1023;
    center_x   : in  integer range 0 to 1023;
    center_y   : in  integer range 0 to 1023;
    pattern_on : out std_logic;
    rgb_out    : out std_logic_vector(11 downto 0)
);
end starShape;

-- ------------------------------------------------------------
-- Architecture: Structural
-- ------------------------------------------------------------
architecture Structural of starShape is

    component star_geometry
    port (
        pixel_x     : in  integer range 0 to 1023;
        pixel_y     : in  integer range 0 to 1023;
        center_x    : in  integer range 0 to 1023;
        center_y    : in  integer range 0 to 1023;
        inside_star : out std_logic
    );
    end component;

    component star_color
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        enable      : in  std_logic;
        inside_star : in  std_logic;
        pattern_on  : out std_logic;
        rgb_out     : out std_logic_vector(11 downto 0)
    );
    end component;

    signal inside_star : std_logic;

begin

    u_geometry : star_geometry
    port map (
        pixel_x     => pixel_x,
        pixel_y     => pixel_y,
        center_x    => center_x,
        center_y    => center_y,
        inside_star => inside_star
    );

    u_color : star_color
    port map (
        clk         => clk,
        reset       => reset,
        enable      => enable,
        inside_star => inside_star,
        pattern_on  => pattern_on,
        rgb_out     => rgb_out
    );

end Structural;
