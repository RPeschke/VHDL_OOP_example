library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.axi_stream_s32_base.all;
  use work.axi_stream_32.all;

package axi_stream_32_view is

  view axi_stream_32_master of axi_stream_32_m is
    m2s : out;
    s2m : in;
  end view;

  alias axi_stream_32_slave is axi_stream_32_master'converse;


end package;
