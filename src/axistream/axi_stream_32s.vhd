library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.axi_stream_s32_base.all;
  use work.axi_stream_32.all;

package axi_stream_32s is
  procedure pull_s(signal self : inout axi_stream_32_m);
  function ready_s(self : axi_stream_32_m) return boolean;
  procedure send_data_s(signal self : inout axi_stream_32_m; data : std_logic_vector);
  procedure send_end_of_stream_s(signal self : inout axi_stream_32_m);

  procedure pull_s(self : inout axi_stream_32_s; signal DataIn : inout axi_stream_32_m);
  procedure push_s(self : inout axi_stream_32_s; signal DataOut : inout axi_stream_32_m);
end package;

package body axi_stream_32s is

  procedure pull_s(signal self : inout axi_stream_32_m) is
  begin
    self.s2m.ready <= 'Z';
    if self.s2m.ready = '1' then
      self.m2s <= axi_stream_32_m_null.m2s;
    end if;
  end procedure;

  function ready_s(self : axi_stream_32_m) return boolean is
  begin
    return self.s2m.ready = '1' or self.m2s.valid = '0';
  end function;

  procedure send_data_s(signal self : inout axi_stream_32_m; data : std_logic_vector) is
  begin
    self.s2m.ready <= 'Z';
    self.m2s.data <= data;
    self.m2s.valid <= '1';
  end procedure;

  procedure send_end_of_stream_s(signal self : inout axi_stream_32_m) is
  begin
    self.s2m.ready <= 'Z';
    self.m2s.last <= '1';
  end procedure;

  procedure pull_s(self : inout axi_stream_32_s; signal DataIn : inout axi_stream_32_m) is
  begin

    DataIn.m2s <= axi_stream_32_m2s_Z;
    pull(self, DataIn.m2s);

  end procedure;
  procedure push_s(self : inout axi_stream_32_s; signal DataOut : inout axi_stream_32_m) is
  begin
    DataOut.m2s <= axi_stream_32_m2s_Z;
    push(self, DataOut.s2m);
  end procedure;

end package body;
