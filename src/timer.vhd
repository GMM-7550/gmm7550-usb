library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timer is
  generic (
    COUNTER_WIDTH : integer := 8);
  port (
    clk     : in  std_logic;
    reset   : in  std_logic;

    init    : in  std_logic_vector(COUNTER_WIDTH-1 downto 0);
    load    : in  std_logic;
    enable  : in  std_logic;
    expired : out std_logic);
end entity timer;

architecture rtl of timer is
  signal cnt : std_logic_vector(COUNTER_WIDTH downto 0); -- +1 bit
begin

  process(clk, reset) is
  begin
    if reset = '1' then
      cnt <= (others => '0');
    elsif rising_edge(clk) then
      if load = '1' then
        cnt <= "0" & init;
      else
        if cnt(cnt'left) = '0' and enable = '1' then
          cnt <= std_logic_vector(unsigned(cnt) - 1);
        end if;
      end if;
    end if;
  end process;

  expired <= cnt(cnt'left);

end architecture rtl;
