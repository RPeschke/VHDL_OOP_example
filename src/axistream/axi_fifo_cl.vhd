library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.axi_stream_s32_base.all;

entity axi_fifo_cl is
  generic (
    DATA_WIDTH : natural := 32;
    DEPTH      : natural := 16
  );

  port (
    clk          : in  std_logic;
    rst          : in  std_logic;

    s_m2s : in  axi_stream_32_m2s := axi_stream_32_m2s_null;
    s_s2m : out axi_stream_32_s2m := axi_stream_32_s2m_null;

    m_m2s : out  axi_stream_32_m2s := axi_stream_32_m2s_null;
    m_s2m : in   axi_stream_32_s2m := axi_stream_32_s2m_null
  );
end entity;


architecture rtl of axi_fifo_cl is

  
begin 

u_axi_fifo: entity work.axi_fifo
  generic  map (
    DATA_WIDTH => DATA_WIDTH,
    DEPTH      => DEPTH
  )
  port map (
    clk          => clk,
    rst          => rst,

    s_axis_tdata  => s_m2s.data(DATA_WIDTH - 1 downto 0),
    s_axis_tvalid => s_m2s.valid,
    s_axis_tlast  => s_m2s.last,
    s_axis_tready => s_s2m.ready,

    m_axis_tdata  => m_m2s.data(DATA_WIDTH - 1 downto 0),
    m_axis_tvalid => m_m2s.valid,
    m_axis_tlast  => m_m2s.last,
    m_axis_tready => m_s2m.ready,

    count        => open
  );


end architecture;