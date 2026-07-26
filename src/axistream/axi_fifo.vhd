library ieee;
use ieee.std_logic_1164.all;

entity axi_fifo is
  generic (
    DATA_WIDTH : positive := 32;
    DEPTH      : positive := 16
  );
  port (
    clk           : in  std_logic;
    rst           : in  std_logic;

    s_axis_tdata  : in  std_logic_vector(DATA_WIDTH - 1 downto 0);
    s_axis_tvalid : in  std_logic;
    s_axis_tlast  : in  std_logic;
    s_axis_tready : out std_logic;

    m_axis_tdata  : out std_logic_vector(DATA_WIDTH - 1 downto 0);
    m_axis_tvalid : out std_logic;
    m_axis_tlast  : out std_logic;
    m_axis_tready : in  std_logic;

    count         : out natural range 0 to DEPTH
  );
end entity;

architecture rtl of axi_fifo is

  type mem_data_t is array (0 to DEPTH - 1) of
    std_logic_vector(DATA_WIDTH - 1 downto 0);

  type mem_last_t is array (0 to DEPTH - 1) of std_logic;

  signal mem_data : mem_data_t := (others => (others => '0'));
  signal mem_last : mem_last_t := (others => '0');

  signal wr_ptr   : natural range 0 to DEPTH - 1 := 0;
  signal rd_ptr   : natural range 0 to DEPTH - 1 := 0;
  signal fill_cnt : natural range 0 to DEPTH := 0;

begin

  s_axis_tready <= '1' when fill_cnt < DEPTH else '0';

  m_axis_tvalid <= '1' when fill_cnt > 0 else '0';

  m_axis_tdata <= mem_data(rd_ptr)
    when fill_cnt > 0
    else (others => '0');

  m_axis_tlast <= mem_last(rd_ptr)
    when fill_cnt > 0
    else '0';

  count <= fill_cnt;

  process(clk)
    variable write_transfer : boolean;
    variable read_transfer  : boolean;
  begin
    if rising_edge(clk) then
      if rst = '1' then
        wr_ptr   <= 0;
        rd_ptr   <= 0;
        fill_cnt <= 0;

      else
        write_transfer :=
          s_axis_tvalid = '1' and fill_cnt < DEPTH;

        read_transfer :=
          fill_cnt > 0 and m_axis_tready = '1';

        if write_transfer then
          mem_data(wr_ptr) <= s_axis_tdata;
          mem_last(wr_ptr) <= s_axis_tlast;

          if wr_ptr = DEPTH - 1 then
            wr_ptr <= 0;
          else
            wr_ptr <= wr_ptr + 1;
          end if;
        end if;

        if read_transfer then
          if rd_ptr = DEPTH - 1 then
            rd_ptr <= 0;
          else
            rd_ptr <= rd_ptr + 1;
          end if;
        end if;

        if write_transfer and not read_transfer then
          fill_cnt <= fill_cnt + 1;

        elsif read_transfer and not write_transfer then
          fill_cnt <= fill_cnt - 1;
        end if;
      end if;
    end if;
  end process;

end architecture ;