library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity int_ram is
    generic (
        N_RAMS          : integer := 32;   -- Number of RAMs (vector width)
        RAM_DATA_SIZE   : integer := 32;   -- Data width per RAM (8, 16, or 32)
        RAM_DEPTH       : integer := 128;  -- Depth of each RAM
        RAM_DEPTH_CLOG2 : integer := 7;    -- Address width for RAM_DEPTH
        RAM_SEL_WIDTH   : integer := 5     -- Address width for N_RAMS (5 bits for 30 RAMs)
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
        din2   : in  std_logic_vector(N_RAMS*RAM_DATA_SIZE-1 downto 0);
        dout2  : out std_logic_vector(N_RAMS*RAM_DATA_SIZE-1 downto 0)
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
    type ram_dout_array is array (0 to N_RAMS-1) of std_logic_vector(RAM_DATA_SIZE-1 downto 0);
    signal ram_dout : ram_dout_array;

    signal ram_addr    : std_logic_vector(RAM_DEPTH_CLOG2-1 downto 0);
    signal ram_wr_en   : std_logic_vector(N_RAMS-1 downto 0);
    signal ram_rd_en   : std_logic_vector(N_RAMS-1 downto 0);
    type ram_din_array is array (0 to N_RAMS-1) of std_logic_vector(RAM_DATA_SIZE-1 downto 0);
    signal ram_din     : ram_din_array;

begin

    -- Arbitration logic: Port 2 has priority
    process(wr_en2, rd_en2, addr2, din2, addr1, wr_en1, rd_en1, din1, ram_sel)
    begin
        for i in 0 to N_RAMS-1 loop
            if wr_en2 = '1' or rd_en2 = '1' then
                ram_addr      <= addr2;
                ram_wr_en(i)  <= wr_en2;
                ram_rd_en(i)  <= rd_en2;
                ram_din(i)    <= din2((i+1)*RAM_DATA_SIZE-1 downto i*RAM_DATA_SIZE);
            elsif to_integer(unsigned(ram_sel)) = i then
                ram_addr      <= addr1;
                ram_wr_en(i)  <= wr_en1;
                ram_rd_en(i)  <= rd_en1;
                -- Extract the correct slice from din1
                if RAM_DATA_SIZE = 32 then
                    ram_din(i) <= din1;
                elsif RAM_DATA_SIZE = 16 then
                    ram_din(i) <= din1(15 downto 0);
                else
                    ram_din(i) <= din1(7 downto 0);
                end if;
            else
                ram_wr_en(i)  <= '0';
                ram_rd_en(i)  <= '0';
                ram_din(i)    <= (others => '0');
            end if;
        end loop;
    end process;

    -- RAM instantiation
    gen_rams: for i in 0 to N_RAMS-1 generate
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

    -- Port 1 output: only from selected RAM, padded/truncated to 32 bits
    process(ram_sel, ram_dout)
    begin
        --if rising_edge(clk) then
            if RAM_DATA_SIZE = 32 then
                dout1 <= ram_dout(to_integer(unsigned(ram_sel)));
            elsif RAM_DATA_SIZE = 16 then
                --dout1 <= (15 downto 0 => ram_dout(to_integer(unsigned(ram_sel)))(15 downto 0)) & X"0000";
                dout1 <= (31 downto 16 => '0') & ram_dout(to_integer(unsigned(ram_sel)))(15 downto 0);
            else
                --dout1 <= (7 downto 0 => ram_dout(to_integer(unsigned(ram_sel)))(7 downto 0)) & X"000000";
                dout1 <= (31 downto 8 => '0') & ram_dout(to_integer(unsigned(ram_sel)))(7 downto 0);
            end if;
        --end if;
    end process;

    -- Port 2 output: concatenated from all RAMs
    process(ram_dout)
    begin
        --if rising_edge(clk) then
            for i in 0 to N_RAMS-1 loop
                dout2((i+1)*RAM_DATA_SIZE-1 downto i*RAM_DATA_SIZE) <= ram_dout(i);
            end loop;
        --end if;
    end process;

end Behavioral;
