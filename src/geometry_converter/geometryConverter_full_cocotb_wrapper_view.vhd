library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

  use work.registers_multi_cycle.all;
  use work.hit1d_pack.all;

  use work.axi_stream_s32_base.all;
  use work.axi_stream_32_view.all;
  use work.axi_stream_32.all;

entity geometryConverter_full_cocotb_wrapper_view is
  port (
    clk               : in  std_logic;
    rst               : in  std_logic;

    -- reg : register_t
    reg_address       : in  std_logic_vector(15 downto 0) := (others => '0');
    reg_data          : in  std_logic_vector(31 downto 0) := (others => '0');
    reg_valid         : in  std_logic                     := '0';

    -- s_KLMDIGITS : KLMDIGIT_compact
    s_klmdigits_wen         : in std_logic                                   := '0';
    s_klmdigits_subdetector : in std_logic                                   := '0';
    s_klmdigits_sector      : in std_logic_vector(SECTOR_RANGE - 1 downto 0)  := (others => '0');
    s_klmdigits_layer       : in std_logic_vector(LAYER_RANGE - 1 downto 0)   := (others => '0');
    s_klmdigits_channel     : in std_logic_vector(CHANNEL_RANGE - 1 downto 0) := (others => '0');
    s_klmdigits_axis        : in std_logic_vector(AXIS_RANGE - 1 downto 0)    := (others => '0');

    -- m_geo_hit1d : hit1d
    m_geo_hit1d_x           : out std_logic_vector(12 downto 0);
    m_geo_hit1d_y           : out std_logic_vector(12 downto 0);
    m_geo_hit1d_subdetector : out std_logic;
    m_geo_hit1d_sector      : out std_logic_vector(SECTOR_RANGE - 1 downto 0);
    m_geo_hit1d_axis        : out std_logic_vector(AXIS_RANGE - 1 downto 0);
    m_geo_hit1d_valid       : out std_logic;

    m_geo_hit1d_ready       : in  std_logic := '0'
  );
end entity;

architecture rtl of geometryConverter_full_cocotb_wrapper_view is

  signal reg         : register_t         := register_t_default;
  signal s_KLMDIGITS : KLMDIGIT_compact   := KLMDIGIT_compact_null;
  signal m_geo_hit1d : hit1d              := hit1d_null;

  signal s00 :  axi_stream_32_m;
  signal m00 :  axi_stream_32_m;
begin

  reg.address_78678216318736 <= unsigned(reg_address);
  reg.data_76556731231356    <= reg_data;
  reg.valid                  <= reg_valid;

  s_KLMDIGITS.WEN         <= s_klmdigits_wen;
  s_KLMDIGITS.subdetector <= s_klmdigits_subdetector;
  s_KLMDIGITS.Sector      <= s_klmdigits_sector;
  s_KLMDIGITS.Layer       <= s_klmdigits_layer;
  s_KLMDIGITS.Channel     <= s_klmdigits_channel;
  s_KLMDIGITS.Axis        <= s_klmdigits_axis;

  m_geo_hit1d_x           <= std_logic_vector(m_geo_hit1d.x);
  m_geo_hit1d_y           <= std_logic_vector(m_geo_hit1d.y);
  m_geo_hit1d_subdetector <= m_geo_hit1d.Subdetector;
  m_geo_hit1d_sector      <= m_geo_hit1d.Sector;
  m_geo_hit1d_axis        <= m_geo_hit1d.Axis;
  m_geo_hit1d_valid       <= m_geo_hit1d.valid;

  u_geometryConverter_full: entity work.geometryConverter_full_view
    port map (
      clk               => clk,
      rst               => rst,
      reg               => reg,
      s_KLMDIGITS       => s_KLMDIGITS,
      m_geo_hit1d       => m_geo_hit1d,
      m_geo_hit1d_ready => m_geo_hit1d_ready
    );

end architecture;
