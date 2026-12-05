library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fs_sie is
  port (
    clk48 : in  std_logic;
    reset : in  std_logic;

    -- ep_i
    -- ep_o
    debug     : out std_logic_vector(19 downto 0);
    d_gate    : out std_logic;

    bus_reset : out std_logic;

    -- I/O to ST micro STUSB03E transceiver
    fs_rcv  : in    std_logic;
    fs_dp   : inout std_logic;
    fs_dm   : inout std_logic;
    fs_oen  : out   std_logic;
    fs_con  : out   std_logic;
    fs_sus  : out   std_logic;
    fs_bdet : in    std_logic);
end entity fs_sie;

architecture rst of fs_sie is

  signal tx_en   : std_logic;
  signal tx_dp   : std_logic;
  signal tx_dn   : std_logic;
  signal rxd     : std_logic;
  signal rx_dp   : std_logic;
  signal rx_dn   : std_logic;
  signal connect : std_logic;
  signal suspend : std_logic;
  signal busdet  : std_logic;

  signal rx_data  : std_logic_vector(7 downto 0);
  signal rx_valid : std_logic;
  signal rx_se0   : std_logic;

  signal rx_active : std_logic;
  signal rx_err    : std_logic;
  signal bs_err    : std_logic;
  signal fr_err    : std_logic;

  signal one_us : std_logic;

begin

  bus_reset <= '0';
  -- connect <= '0';
  connect <= not reset;

  one_us_timer: entity work.timer
    generic map (COUNTER_WIDTH => 6)
    port map (
      clk   => clk48,
      reset => reset,
      init  => std_logic_vector(to_unsigned(48-2, 6)),

      load    => one_us,
      enable  => '1',
      expired => one_us);

  debug <= (
    0  => reset,
    1  => connect,
    2  => rxd,
    3  => bus_reset,
    4  => one_us,
    15 downto 8 => rx_data,
    16 => rx_valid,
    17 => rx_active,
    18 => rx_err,
    others => '0');

  d_gate <= rx_valid;

  fs_io_i: entity work.fs_io
    port map (
      clk48 => clk48,
      reset => reset,

      fs_rcv  => fs_rcv,
      fs_dp   => fs_dp,
      fs_dm   => fs_dm,
      fs_oen  => fs_oen,
      fs_con  => fs_con,
      fs_sus  => fs_sus,
      fs_bdet => fs_bdet,

      tx_en   => tx_en,
      tx_dp   => tx_dp,
      tx_dn   => tx_dn,
      rxd     => rxd,
      rx_dp   => rx_dp,
      rx_dn   => rx_dn,
      connect => connect,
      suspend => suspend,
      busdet  => busdet);

  suspend <= '0';

  tx_en <= '0';
  tx_dp <= '1';
  tx_dn <= '0';

  bs_nrzi_rx_i: entity work.bs_nrzi_rx
    port map (
      clk48 => clk48,
      reset => reset,

      rxd   => rxd,
      rx_dp => rx_dp,
      rx_dn => rx_dn,

      do    => rx_data,
      valid => rx_valid,
      rx_se0 => rx_se0,

      active => rx_active,
      rx_err => rx_err,
      bs_err => bs_err,
      fr_err => fr_err);

end architecture;
