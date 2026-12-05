library ieee;
use ieee.std_logic_1164.all;

entity pkt_rx is
  port (
    clk48  : in  std_logic;
    reset  : in  std_logic;

    rx_data   : in  std_logic_vector(7 downto 0);
    rx_valid  : in  std_logic;
    rx_active : in  std_logic;
    rx_err    : in  std_logic;

    data_o    : out std_logic_vector(7 downto 0);
    data_valid: out std_logic;

    tkn_sof   : out std_logic;
    tkn_in    : out std_logic;
    tkn_out   : out std_logic;
    tkn_setup : out std_logic;

    tkn_d0    : out std_logic;
    tkn_d1    : out std_logic;

    tkn_ack   : out std_logic;
    tkn_nak   : out std_logic;

    frame_num : out std_logic_vector(10 downto 0);
    rx_addr   : out std_logic_vector(6 downto 0);
    rx_endp   : out std_logic_vector(3 downto 0);

    pkt_err   : out std_logic);
end entity pkt_rx;

architecture rtl of pkt_rx is

  type pid4_t is array (3 downto 0) of std_logic;
  constant PID4_OUT   : pid4_t := "0001";
  constant PID4_IN    : pid4_t := "1001";
  constant PID4_SOF   : pid4_t := "0101";
  constant PID4_SETUP : pid4_t := "1101";
  constant PID4_DATA0 : pid4_t := "0011";
  constant PID4_DATA1 : pid4_t := "1011";
  constant PID4_ACK   : pid4_t := "0010";
  constant PID4_NAK   : pid4_t := "1010";
  constant PID4_STALL : pid4_t := "1110";

  type pkt_fsm_t is (idle_st
                     -- tkn0_st, tkn1_st, check5_st,
                     -- handshake_st,
                     -- data_st, check16_st,
                     -- err_st
                     );
  signal pkt_state : pkt_fsm_t;
  signal pkt_next  : pkt_fsm_t;

  -- signal save_b0 : std_logic;
  -- signal save_b1 : std_logic;
  signal byte0 : std_logic_vector(7 downto 0);
  signal byte1 : std_logic_vector(7 downto 0);

  signal save_f_num : std_logic;
  signal save_addr  : std_logic;

begin

  f_num_p: process(clk48, reset) is
  begin
    if reset = '1' then
      frame_num <= (others => '0');
    elsif rising_edge(clk48) then
      if save_f_num = '1' then
        frame_num <= byte1(2 downto 0) & byte0;
      end if;
    end if;
  end process;

  addr_ep_p: process(clk48, reset) is
  begin
    if reset = '1' then
      rx_addr <= (others => '0');
      rx_endp <= (others => '0');
    elsif rising_edge(clk48) then
      if save_addr = '1' then
        rx_addr <= byte0(6 downto 0);
        rx_endp <= byte1(2 downto 0) & byte0(7);
      end if;
    end if;
  end process;

  pkt_fsm_st_p: process(clk48, reset) is
  begin
    if reset = '1' then
      pkt_state <= idle_st;
    elsif rising_edge(clk48) then
      pkt_state <= pkt_next;
    end if;
  end process;

  pkt_fsm_p: process(all) is
  begin
    tkn_sof <= '0';
    tkn_in  <= '0';
    tkn_out <= '0';
    tkn_setup <= '0';
    tkn_d0  <= '0';
    tkn_d1  <= '0';
    tkn_ack <= '0';
    tkn_nak <= '0';
    pkt_err <= '0';

    case pkt_state is
      when idle_st =>
    end case;
  end process;

end architecture rtl;
