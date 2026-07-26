
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

  use work.serialize_pac.all;

package hit1d_pack is

  constant CHANNEL_RANGE : integer := 7;
  constant AXIS_RANGE    : integer := 1;
  constant SECTOR_RANGE  : integer := 4;
  constant LAYER_RANGE   : integer := 4;

  constant phi_axis : STD_LOGIC_VECTOR(AXIS_RANGE - 1 downto 0) := "0";
  constant z_axis   : STD_LOGIC_VECTOR(AXIS_RANGE - 1 downto 0) := "1";

  subtype x_t is signed(13 - 1 downto 0);
  subtype y_t is signed(13 - 1 downto 0);

  type x_t_a is array (INTEGER range <>) of x_t;
  type y_t_a is array (INTEGER range <>) of y_t;

  type hit1d is record
    x           : x_t;
    y           : y_t;
    Subdetector : std_logic;
    Sector      : STD_LOGIC_VECTOR(SECTOR_RANGE - 1 downto 0);
    Axis        : STD_LOGIC_VECTOR(AXIS_RANGE - 1 downto 0);
    valid       : STD_LOGIC;
  end record;

  constant hit1d_null : hit1d := (
    x           => (others => '0'),
    y           => (others => '0'),
    Subdetector => '0',
    Sector      => (others => '0'),
    Axis        => (others => '0'),
    valid       => '0'
  );

  type hit1d_a is array (INTEGER range <>) of hit1d;

  function hit1d_serialize(self : hit1d) return STD_LOGIC_VECTOR;

  function hit1d_deserialize(self : STD_LOGIC_VECTOR) return hit1d;

  type KLMDIGIT_compact is record
    WEN         : std_logic;
    subdetector : std_logic;                                    -- 0 == eklm ; 1 == bklm
    Sector      : std_logic_vector(SECTOR_RANGE - 1 downto 0);  -- section &&  sector 
    Layer       : std_logic_vector(LAYER_RANGE - 1 downto 0);   -- layer
    Channel     : std_logic_vector(CHANNEL_RANGE - 1 downto 0); -- strip 
    Axis        : std_logic_vector(AXIS_RANGE - 1 downto 0);    -- plane 
  end record;

  constant KLMDIGIT_compact_null : KLMDIGIT_compact := (

    WEN         => '0',
    subdetector => '0',
    Sector      => (others => '0'),
    Layer       => (others => '0'),
    Channel     => (others => '0'),
    Axis        => (others => '0')
  );

  type KLMDIGITS_compact_a is array (natural range <>) of KLMDIGIT_compact;

  procedure serialize(self : inout std_logic_vector; index : inout integer; data_in : in KLMDIGIT_compact);
  procedure deserialize(self : in std_logic_vector; index : inout integer; data_in : inout KLMDIGIT_compact);
  function len(self : KLMDIGIT_compact) return integer;
  function serialize(data_in : in KLMDIGIT_compact) return std_logic_vector;
  function KLMDIGITS_compact_deserialize(data_in : in std_logic_vector) return KLMDIGIT_compact;

  function create_hit(self : KLMDIGIT_compact) return hit1d;

end package;

package body hit1d_pack is

  function hit1d_serialize(self : hit1d) return STD_LOGIC_VECTOR is
    variable ret   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    variable index : integer                       := 0;
  begin

    serialize(ret, index, self.subdetector);
    serialize(ret, index, self.Sector);
    serialize(ret, index, self.Axis);
    serialize(ret, index, self.x);
    serialize(ret, index, self.y);
    return ret;
  end function;

  function hit1d_deserialize(self : STD_LOGIC_VECTOR) return hit1d is
    variable ret   : hit1d;
    variable index : integer := 0;
  begin
    ret.valid := '1';
    deserialize(self, index, ret.subdetector);
    deserialize(self, index, ret.Sector);
    deserialize(self, index, ret.Axis);
    deserialize(self, index, ret.x);
    deserialize(self, index, ret.y);
    return ret;
  end function;

  procedure serialize(self : inout std_logic_vector; index : inout integer; data_in : in KLMDIGIT_compact) is
  begin
    serialize(self, index, data_in.WEN);
    serialize(self, index, data_in.subdetector);
    serialize(self, index, data_in.Sector);
    serialize(self, index, data_in.Layer);
    serialize(self, index, data_in.Channel);
    serialize(self, index, data_in.Axis);
  end procedure;

  procedure deserialize(self : in std_logic_vector; index : inout integer; data_in : inout KLMDIGIT_compact) is
  begin
    deserialize(self, index, data_in.WEN);
    deserialize(self, index, data_in.subdetector);
    deserialize(self, index, data_in.Sector);
    deserialize(self, index, data_in.Layer);
    deserialize(self, index, data_in.Channel);
    deserialize(self, index, data_in.Axis);
  end procedure;

  function len(self : KLMDIGIT_compact) return integer is
  begin
    return len(self.WEN) + len(self.subdetector) + len(self.Sector) + len(self.Layer) + len(self.Channel) + len(self.Axis);

  end function;

  function serialize(data_in : in KLMDIGIT_compact) return std_logic_vector is
    variable ret   : std_logic_vector(31 downto 0) := (others => '0');
    variable index : integer                       := 0;
  begin
    serialize(ret, index, data_in);
    return ret;
  end function;

  function KLMDIGITS_compact_deserialize(data_in : in std_logic_vector) return KLMDIGIT_compact is
    variable ret   : KLMDIGIT_compact;
    variable index : integer := 0;
  begin
    deserialize(data_in, index, ret);
    return ret;

  end function;

  function create_hit(self : KLMDIGIT_compact) return hit1d is
    variable ret : hit1d := hit1d_null;
  begin
    ret.subdetector := self.subdetector;
    ret.Sector := self.Sector;
    ret.Axis := self.Axis;
    ret.valid := self.WEN;
    return ret;
  end function;

end package body;
