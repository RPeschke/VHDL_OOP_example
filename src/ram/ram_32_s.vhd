library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ram_32_pac.all;

package ram_32_s_pkg is



  constant ram_32_s2m_t_z : ram_32_s2m_t := (
    addrb_out => (others => 'Z'),
    doutb     => (others => 'Z')
  );
  procedure pull_s(signal self : inout ram_32_m_t);
  function is_requested_addr_s(self : ram_32_m_t; addr : std_logic_vector) return boolean;
  procedure request_addr_s(signal  self : inout ram_32_m_t ;   read_addr : in  std_logic_vector ) ;
  procedure read_data_s( signal  self : inout ram_32_m_t ;   data : inout signed );
procedure write_data_s(signal self : inout ram_32_m_t ;  addr : in std_logic_vector ;  data : in std_logic_vector ) ;
end package;

package body ram_32_s_pkg is

  procedure pull_s(signal self : inout ram_32_m_t) is
  begin
    self.s2m <= ram_32_s2m_t_z;
    self.m2s.addra <= (others => '0');
    self.m2s.wea <= '0';
    self.m2s.dina <= (others => '0');
  end procedure;

  function is_requested_addr_s(self : ram_32_m_t; addr : std_logic_vector) return boolean is
  begin
    return self.s2m.addrb_out(addr'range) = addr;
  end function;

    procedure request_addr_s(signal self : inout ram_32_m_t ;   read_addr : in  std_logic_vector ) is
    begin
        self.s2m <= ram_32_s2m_t_z;
        self.m2s.addrb(read_addr'range) <= read_addr;
    end procedure;

    procedure read_data_s( signal  self : inout ram_32_m_t ;   data : inout signed )  is 
    begin 
        self.s2m <= ram_32_s2m_t_z;
        data := signed(  self.s2m.doutb(data'range)  );
    end procedure;

    procedure write_data_s(signal self : inout ram_32_m_t ;  addr : in std_logic_vector ;  data : in std_logic_vector )  is
    begin 
        self.m2s.wea <= '1';
        self.m2s.addra(addr'range) <= addr;
        self.m2s.dina(data'range)  <= data;
    end procedure;

end package body;
