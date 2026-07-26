library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

package registers_multi_cycle is

  type register_t is record
    address_78678216318736 : unsigned(15 downto 0);
    data_76556731231356    : std_logic_vector(31 downto 0);
    valid                  : std_logic;

  end record;

  constant register_t_default : register_t := (
    address_78678216318736 => (others => '0'),
    data_76556731231356    => (others => '0'),
    valid                  => '0'
  );

  type ms_register_t is record
    reg_98789678768687698 : register_t;
    delay                 : std_logic_vector(2 downto 0);
  end record;

  constant ms_register_t_default : ms_register_t := (
    reg_98789678768687698 => register_t_default,
    delay                 => (others => '0')
  );

  type sl_register_t is record
    reg_12345678901234 : register_t;
  end record;

  constant sl_register_t_default : sl_register_t := (
    reg_12345678901234 => register_t_default
  );

  procedure pull(signal reg : inout ms_register_t);
  procedure connect(signal reg : in ms_register_t; signal reg_out : out register_t);

  function ready(reg : ms_register_t) return boolean;
  function is_address(reg : sl_register_t; address : unsigned) return boolean;
  function is_address(reg : sl_register_t; address : integer) return boolean;

  procedure write_register(
    signal reg     : inout ms_register_t;
           address : in    unsigned;
           data    : in    std_logic_vector

  );

  procedure write_register(
    signal reg     : inout ms_register_t;
           address : in    std_logic_vector;
           data    : in    std_logic_vector

  );

  procedure pull(signal reg     : inout sl_register_t;
                 signal reg_out : in    register_t);

  procedure read_register(
    signal reg     : inout sl_register_t;
           address : in    unsigned;
    signal data    : out   std_logic_vector
  );

  procedure read_register(
    signal reg     : inout sl_register_t;
           address : in    integer;
    signal data    : out   std_logic_vector
  );
  function get_address(reg : sl_register_t) return unsigned;

  function get_value(reg : sl_register_t) return std_logic_vector;
end package;

package body registers_multi_cycle is

  procedure pull(signal reg : inout ms_register_t) is
  begin
    reg.delay <= reg.delay(reg.delay'length - 2 downto 0) & '0';
    reg.reg_98789678768687698.valid <= reg.delay(reg.delay'length - 1);
  end procedure;

  procedure connect(signal reg : in ms_register_t; signal reg_out : out register_t) is
  begin
    reg_out <= reg.reg_98789678768687698;
  end procedure;

  function ready(reg : ms_register_t) return boolean is
  begin
    return unsigned(reg.delay) = 0;
  end function;

  procedure write_register(
      signal reg     : inout ms_register_t;
             address : in    unsigned;
             data    : in    std_logic_vector

    ) is
  begin
    reg.reg_98789678768687698 <= register_t_default;
    reg.reg_98789678768687698.address_78678216318736(address'range) <= address;
    reg.reg_98789678768687698.data_76556731231356(data'range) <= data;
    reg.delay(0) <= '1';
  end procedure;

  procedure write_register(
      signal reg     : inout ms_register_t;
             address : in    std_logic_vector;
             data    : in    std_logic_vector

    ) is
  begin
    reg.reg_98789678768687698 <= register_t_default;
    reg.reg_98789678768687698.address_78678216318736(address'range) <= unsigned(address);
    reg.reg_98789678768687698.data_76556731231356(data'range) <= data;
    reg.delay(0) <= '1';

  end procedure;

  function is_address(reg : sl_register_t; address : unsigned) return boolean is 
  begin
    return reg.reg_12345678901234.valid = '1'
       and
       address = reg.reg_12345678901234.address_78678216318736;
  end function;

  function is_address(reg : sl_register_t; address : integer) return boolean is
  begin
    return reg.reg_12345678901234.valid = '1'
       and
       address = to_integer(reg.reg_12345678901234.address_78678216318736);
  end function;

  procedure pull(signal reg     : inout sl_register_t;
                 signal reg_out : in    register_t) is
  begin
    reg.reg_12345678901234 <= reg_out;
  end procedure;

  procedure read_register(
      signal reg     : inout sl_register_t;
             address : in    unsigned;
      signal data    : out   std_logic_vector
    ) is
  begin
    read_register(reg, to_integer(address), data);
  end procedure;

  procedure read_register(
      signal reg     : inout sl_register_t;
             address : in    integer;
      signal data    : out   std_logic_vector
    ) is
  begin
    if reg.reg_12345678901234.valid = '1'
       and
       address = to_integer(reg.reg_12345678901234.address_78678216318736)
    then

      data <= reg.reg_12345678901234.data_76556731231356(data'range);
    end if;
  end procedure;

  function get_address(reg : sl_register_t) return unsigned is
    variable ret : unsigned(reg.reg_12345678901234.address_78678216318736'range) := (others => '0');
  begin
    if reg.reg_12345678901234.valid = '1' then
      ret := reg.reg_12345678901234.address_78678216318736;
    end if;
    return ret;
  end function;

  function get_value(reg : sl_register_t) return std_logic_vector is
    variable ret : std_logic_vector(31 downto 0) := (others => '0');
  begin
    if reg.reg_12345678901234.valid = '1' then
      ret := reg.reg_12345678901234.data_76556731231356;
    end if;
    return ret;
  end function;

end package body;
