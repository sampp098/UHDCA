library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity int_ram is
    generic (
        N_Elements      : integer := 32;   -- Number of RAMs (vector width)
        RAM_DATA_SIZE   : integer := 32;   -- Data width per RAM (2,4,8,16, or 32)
        RAM_DEPTH       : integer := 128;  -- Depth of each RAM
        RAM_DEPTH_CLOG2 : integer := 7;    -- Address width for RAM_DEPTH
        RAM_SEL_WIDTH   : integer := 5     -- Address width for N_Elements (ceil(log2(N_Elements)))
    );
    port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        -- Port 1: Scalar access (fixed 32-bit)
        addr1  : in  std_logic_vector(RAM_DEPTH_CLOG2-1 downto 0);
        ram_sel: in  std_logic_vector(RAM_SEL_WIDTH-1 downto 0); -- Select which RAM for port 1
        wr_en1 : in  std_logic;
        rd_en1 : in  std_logic;
        din1   : in  std_logic_vector(31 downto 0);
        dout1  : out std_logic_vector(31 downto 0);
        -- Port 2: Vector access
        addr2  : in  std_logic_vector(RAM_DEPTH_CLOG2-1 downto 0);
        wr_en2 : in  std_logic;
        rd_en2 : in  std_logic;
        din2   : in  std_logic_vector(N_Elements*RAM_DATA_SIZE-1 downto 0);
        dout2  : out std_logic_vector(N_Elements*RAM_DATA_SIZE-1 downto 0)
    );
end int_ram;

architecture Behavioral of int_ram is

    -- RAM component
    component RAM is
        generic(
            ram_data_size    : integer := 32;
            ram_depth        : integer := 128;
            ram_depth_clogb2 : integer := 7
        );
        port(
            clk   : in  std_logic;
            rst   : in  std_logic;
            addr  : in  std_logic_vector(ram_depth_clogb2-1 downto 0);
            wr_en : in  std_logic;
            rd_en : in  std_logic;
            din   : in  std_logic_vector(ram_data_size-1 downto 0);
            dout  : out std_logic_vector(ram_data_size-1 downto 0)
        );
    end component;

    -- Signals for each RAM's I/O
 type ram_dout_array is array (0 to N_Elements-1) of std_logic_vector(RAM_DATA_SIZE-1 downto 0);
    signal ram_dout : ram_dout_array;

    type ram_din_array is array (0 to N_Elements-1) of std_logic_vector(RAM_DATA_SIZE-1 downto 0);
    signal ram_din  : ram_din_array;

    signal ram_addr  : std_logic_vector(RAM_DEPTH_CLOG2-1 downto 0);
    signal ram_wr_en : std_logic_vector(N_Elements-1 downto 0);
    signal ram_rd_en : std_logic_vector(N_Elements-1 downto 0);

    function slv32_to_lane(x : std_logic_vector(31 downto 0)) return std_logic_vector is
        variable y : std_logic_vector(RAM_DATA_SIZE-1 downto 0);
    begin
        y := x(RAM_DATA_SIZE-1 downto 0);  -- works for 2/4/8/16/32
        return y;
    end function;

    function lane_to_slv32(x : std_logic_vector) return std_logic_vector is
        variable y : std_logic_vector(31 downto 0);
    begin
        y := (others => '0');
        y(x'length-1 downto 0) := x;
        return y;
    end function;

begin

    -- Restrict allowed widths (generic-time check)
    assert (RAM_DATA_SIZE = 2) or (RAM_DATA_SIZE = 4) or (RAM_DATA_SIZE = 8) or
           (RAM_DATA_SIZE = 16) or (RAM_DATA_SIZE = 32)
        report "RAM_DATA_SIZE must be one of: 2,4,8,16,32"
        severity failure;

    -- Arbitration logic (Port 2 has priority) - explicit sensitivity list
    process(wr_en2, rd_en2, addr2, din2,
            addr1, wr_en1, rd_en1, din1,
            ram_sel)
        variable sel_i : integer;
    begin
        sel_i := to_integer(unsigned(ram_sel));

        -- defaults
        ram_addr  <= addr1;
        ram_wr_en <= (others => '0');
        ram_rd_en <= (others => '0');
        for i in 0 to N_Elements-1 loop
            ram_din(i) <= (others => '0');
        end loop;

        if (wr_en2 = '1') or (rd_en2 = '1') then
            ram_addr <= addr2;
            for i in 0 to N_Elements-1 loop
                ram_wr_en(i) <= wr_en2;
                ram_rd_en(i) <= rd_en2;
                ram_din(i)   <= din2((i+1)*RAM_DATA_SIZE-1 downto i*RAM_DATA_SIZE);
            end loop;
        else
            if (sel_i >= 0) and (sel_i < N_Elements) then
                ram_addr <= addr1;
                ram_wr_en(sel_i) <= wr_en1;
                ram_rd_en(sel_i) <= rd_en1;
                ram_din(sel_i)   <= slv32_to_lane(din1);
            end if;
        end if;
    end process;

    -- RAM instantiation
    geN_Elements: for i in 0 to N_Elements-1 generate
        RAM_inst: RAM
            generic map (
                ram_data_size    => RAM_DATA_SIZE,
                ram_depth        => RAM_DEPTH,
                ram_depth_clogb2 => RAM_DEPTH_CLOG2
            )
            port map (
                clk   => clk,
                rst   => rst,
                addr  => ram_addr,
                wr_en => ram_wr_en(i),
                rd_en => ram_rd_en(i),
                din   => ram_din(i),
                dout  => ram_dout(i)
            );
    end generate;

    -- Port 1 output: selected lane expanded to 32-bit - explicit sensitivity list
    process(ram_sel, ram_dout)
        variable sel_i : integer;
    begin
        sel_i := to_integer(unsigned(ram_sel));
        dout1 <= (others => '0');
        if (sel_i >= 0) and (sel_i < N_Elements) then
            dout1 <= lane_to_slv32(ram_dout(sel_i));
        end if;
    end process;

    -- Port 2 output: concatenated from all RAMs - explicit sensitivity list
    process(ram_dout)
    begin
        for i in 0 to N_Elements-1 loop
            dout2((i+1)*RAM_DATA_SIZE-1 downto i*RAM_DATA_SIZE) <= ram_dout(i);
        end loop;
    end process;

end Behavioral;