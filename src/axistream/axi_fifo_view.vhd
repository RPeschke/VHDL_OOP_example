library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.axi_stream_s32_base.all;
  use work.axi_stream_32_view.all;
  use work.axi_stream_32.all;

entity axi_fifo_view is
  generic (
    DATA_WIDTH : natural := 32;
    DEPTH      : natural := 16
  );

  port (
    clk          : in  std_logic;
    rst          : in  std_logic;
    s00   : view   axi_stream_32_slave ;
   
    m00   : view   axi_stream_32_master 
    
  );
end entity;


architecture rtl of axi_fifo_view is
  signal i_s00 :  axi_stream_32_m;
  signal i_m00 :  axi_stream_32_m;
  
begin 
i_s00.m2s <= s00.m2s;
s00.s2m <= i_s00.s2m;

i_m00.s2m <= m00.s2m;
m00.m2s <= i_m00.m2s;


u_axi_fifo: entity work.axi_fifo
  generic  map (
    DATA_WIDTH => DATA_WIDTH,
    DEPTH      => DEPTH
  )
  port map (
    clk          => clk,
    rst          => rst,

    s_axis_tdata  => i_s00.m2s.data(DATA_WIDTH - 1 downto 0),
    s_axis_tvalid => i_s00.m2s.valid,
    s_axis_tlast  => i_s00.m2s.last,
    s_axis_tready => i_s00.s2m.ready,


    m_axis_tdata  => i_m00.m2s.data(DATA_WIDTH - 1 downto 0),
    m_axis_tvalid => i_m00.m2s.valid,
    m_axis_tlast  => i_m00.m2s.last,
    m_axis_tready => i_m00.s2m.ready,
    count        => open
  );


end architecture;