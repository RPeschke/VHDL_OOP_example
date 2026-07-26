
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.registers_multi_cycle.all;
  use work.ram_32_pac.all;
  use WORK.hit1d_pack.all;

  use work.ram_32_s_pkg.all;

package geometryConverter_full_register_pkg is

  constant addr_width : integer := KLMDIGIT_compact_null.Sector'length + KLMDIGIT_compact_null.Axis'length + KLMDIGIT_compact_null.Layer'length;

  constant DATA_WIDTH        : integer                                   := 16;
  constant reg_geometry_mask : std_logic_vector(DATA_WIDTH - 1 downto 0) := x"F000";
  constant reg_geometry_addr : std_logic_vector(DATA_WIDTH - 1 downto 0) := x"3000";

  type c_integer_array is array (integer range <>) of integer;
  constant layer_positions_reg_addresses : c_integer_array(0 to 15) := (100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115);

  pure function is_slope_register(self : sl_register_t) return boolean;

  pure function is_offset_register(self : sl_register_t) return boolean;

  pure function convert_ram_addr(self : std_logic_vector) return std_logic_vector;

  procedure handle_register_updates(
    signal reg             : in    sl_register_t;
    signal layer_positions : inout x_t_a;
           v_reg_read      : inout signed;
           v_ram_slope     : inout ram_32_m_t;
           v_ram_offset    : inout ram_32_m_t
  );

  procedure handle_register_updates_s(
    signal   reg             : in    sl_register_t;
    signal   layer_positions : inout x_t_a;
    variable v_reg_read      : inout signed;
    signal   ram_slope       : inout ram_32_m_t;
    signal   ram_offset      : inout ram_32_m_t
  );

  function get_reg_address_straightline(sector : std_logic_vector; plane : std_logic_vector; layer : std_logic_vector) return std_logic_vector;

  pure function convert_ram_addr(self : KLMDIGIT_compact) return std_logic_vector;

  function Channel_to_y(Channel : std_logic_vector; y_slope : signed; y_offset : signed) return y_t;

end package;

package body geometryConverter_full_register_pkg is

  pure function is_slope_register(self : sl_register_t) return boolean is
    variable v_addr : unsigned(self.reg_12345678901234.address_78678216318736'length - 1 downto 0) := (others => '0');
  begin
    v_addr := get_address(self);
    return (v_addr and unsigned(reg_geometry_mask)) = unsigned(reg_geometry_addr) and v_addr(0) = '0';
  end function;

  pure function is_offset_register(self : sl_register_t) return boolean is
    variable v_addr : unsigned(self.reg_12345678901234.address_78678216318736'length - 1 downto 0) := (others => '0');
  begin
    v_addr := get_address(self);
    return (v_addr and unsigned(reg_geometry_mask)) = unsigned(reg_geometry_addr) and v_addr(0) = '1';
  end function;

  procedure handle_register_updates(
      signal reg             : in    sl_register_t;
      signal layer_positions : inout x_t_a;
             v_reg_read      : inout signed;
             v_ram_slope     : inout ram_32_m_t;
             v_ram_offset    : inout ram_32_m_t
    ) is
  begin
    for i in layer_positions'range loop
      if is_address(reg, layer_positions_reg_addresses(i)) then
        layer_positions(i) <= resize(signed(get_value(reg)), layer_positions(i)'length);
      end if;
    end loop;

    if is_slope_register(reg) then
      v_reg_read := resize(signed(get_value(reg)), v_reg_read'length);
      write_data(v_ram_slope, convert_ram_addr(std_logic_vector(get_address(reg))), std_logic_vector(v_reg_read));
    elsif is_offset_register(reg) then
      v_reg_read := resize(signed(get_value(reg)), v_reg_read'length);
      write_data(v_ram_offset, convert_ram_addr(std_logic_vector(get_address(reg))), std_logic_vector(v_reg_read));
    end if;
  end procedure;

  procedure handle_register_updates_s(
      signal   reg             : in    sl_register_t;
      signal   layer_positions : inout x_t_a;
      variable v_reg_read      : inout signed;
      signal   ram_slope       : inout ram_32_m_t;
      signal   ram_offset      : inout ram_32_m_t
    ) is
  begin
    for i in layer_positions'range loop
      if is_address(reg, layer_positions_reg_addresses(i)) then
        layer_positions(i) <= resize(signed(get_value(reg)), layer_positions(i)'length);
      end if;
    end loop;

    if is_slope_register(reg) then
      v_reg_read := resize(signed(get_value(reg)), v_reg_read'length);
      write_data_s(ram_slope, convert_ram_addr(std_logic_vector(get_address(reg))), std_logic_vector(v_reg_read));
    elsif is_offset_register(reg) then
      v_reg_read := resize(signed(get_value(reg)), v_reg_read'length);
      write_data_s(ram_offset, convert_ram_addr(std_logic_vector(get_address(reg))), std_logic_vector(v_reg_read));
    end if;
  end procedure;

  pure function convert_ram_addr(self : std_logic_vector) return std_logic_vector is
    variable v_addr : unsigned(15 downto 0) := (others => '0');
  begin
    v_addr := resize(unsigned(self) and not unsigned(reg_geometry_mask), v_addr'length);
    v_addr := '0' & v_addr(v_addr'length - 1 downto 1);

    return std_logic_vector(v_addr);
  end function;

  function get_reg_address_straightline(sector : std_logic_vector; plane : std_logic_vector; layer : std_logic_vector) return std_logic_vector is
    variable v_ret : std_logic_vector(sector'length + plane'length + layer'length - 1 downto 0);
  begin

    v_ret := sector & plane & layer;
    return v_ret;
  end function;

  pure function convert_ram_addr(self : KLMDIGIT_compact) return std_logic_vector is
    variable ret_addr : std_logic_vector(addr_width - 1 downto 0);
  begin
    ret_addr := get_reg_address_straightline(
      sector => self.Sector,
      plane  => self.Axis,
      layer  => self.Layer
    );

    return ret_addr;
  end function;

  function Channel_to_y(Channel : std_logic_vector; y_slope : signed; y_offset : signed) return y_t is
    variable v_Channel : signed(CHANNEL_RANGE downto 0) := (others => '0');
    variable ret       : y_t                            := (others => '0');
  begin
    v_Channel := signed('0' & Channel);
    ret := resize(v_Channel * y_slope + y_offset, ret'length);
    return ret;

  end function;

end package body;
