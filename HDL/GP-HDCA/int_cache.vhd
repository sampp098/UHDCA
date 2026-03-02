----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/04/2025 02:21:53 PM
-- Design Name: 
-- Module Name: int_cache - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library xil_defaultlib;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity int_cache is

    generic(
            C_S_AXIS_input_TDATA_WIDTH:   integer	:= 32;
            binary_cache_port2_data_size: integer := 32;
            int_cache_depth:              integer := 32;
            int_cache_depth_clogb2:       integer := 5;
            int_cache_bytes_clogb2:       integer := 12;--int_cache_depth*(int_size*binary_cache_port2_data_size)/8
            int_size:                     integer := 32
    );
    port(
        clk: in std_logic;
        rst: in std_logic;
        --port1
        addr1 : in  std_logic_vector(int_cache_bytes_clogb2-3 downto 0); --two bit from LSB are dropped
        wr_en1: in  std_logic;
        rd_en1: in  std_logic;
        din1  : in  std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0);
        dout1 : out std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0);
        
        --port2
        addr2 : in  std_logic_vector(int_cache_depth_clogb2-1 downto 0);
        wr_en2: in  std_logic;
        rd_en2: in  std_logic;
        din2  : in  std_logic_vector((binary_cache_port2_data_size * int_size) - 1 downto 0); --int_vector(int_cache_port2_data_size-1 downto 0);
        dout2 : out std_logic_vector((binary_cache_port2_data_size * int_size) - 1 downto 0)  --int_vector(int_cache_port2_data_size-1 downto 0)
    );
end int_cache;

architecture Behavioral of int_cache is

function clogb2(bit_depth : integer) return integer is
    variable depth : integer := bit_depth;
    variable count : integer := 1;
begin
    for i in 1 to bit_depth loop  -- Renamed loop variable
        if (bit_depth <= 2) then
            count := 1;
        else
            if depth <= 1 then
                count := count;
            else
                depth := depth / 2;
                count := count + 1;
            end if;
        end if;
    end loop;
    return count;
end function;

constant int_bytes : integer := (int_size/8);
constant line_bytes: integer := (int_size/8)*binary_cache_port2_data_size;
constant int_cache_bytes : integer := line_bytes*int_cache_depth;
constant zeroes: std_logic_vector(clogb2(line_bytes-1)-1 downto 0):= (others => '0');


type byte_array is array(natural range <>) of std_logic_vector(7 downto 0);
signal mem : byte_array(0 to int_cache_bytes-1);--(int_cache_bytes-1 downto 0);
--signal mem: memory := (others => (others => '0'));

signal address_2 : std_logic_vector(int_cache_depth_clogb2+clogb2(line_bytes-1)-1 downto 0);
signal address_1 : std_logic_vector((int_cache_bytes_clogb2)-1 downto 0);   -- byte counter
begin
    write_process:process(clk)
--        variable address_2 : std_logic_vector(int_cache_depth_clogb2+clogb2(line_bytes-1)-1 downto 0);
--        variable address_1 : std_logic_vector(int_cache_bytes_clogb2-1 downto 0);
    begin
--        address_2 := addr2 & zeroes;
--        address_1 := addr1 & "00";
        if rising_edge (clk) then
            if rst ='1' then
                mem <= (others => (others => '0'));
            else
                if    wr_en1 = '1' and wr_en2='0' then
                    mem(to_integer(unsigned(address_1)))   <= din1(7 downto 0);
                    mem(to_integer(unsigned(address_1)+1)) <= din1(15 downto 8);
                    mem(to_integer(unsigned(address_1)+2)) <= din1(23 downto 16);
                    mem(to_integer(unsigned(address_1)+3)) <= din1(31 downto 24);
                    
                elsif wr_en1 = '0' and wr_en2='1' then
--                    for i in 0 to binary_cache_port2_data_size-1 loop
--                        mem(to_integer(unsigned(address_2)+i)) <= din2(((i+1)*int_size)-1 downto i*int_size); --din2(i);
--                    end loop;
                    for i in 0 to binary_cache_port2_data_size-1 loop
                        for j in 0 to int_bytes-1 loop
                            mem(to_integer(unsigned(address_2)+(i*int_bytes)+j)) <= din2((((j+1)*8)+(i*int_size))-1 downto (j*8)+(i*int_size)); --din2(i);
                        end loop;
                    end loop;
                end if;
            end if;
        end if;  
    end process;
    
    read_process:process(clk)
        
    begin
--        address_2 := addr2 & zeroes;
--        address_1 := addr1 & "00";
        if rising_edge (clk) then
            if rst ='1' then
                dout1 <= (others => '0');
                dout2 <= (others =>  '0');
            else
                if    rd_en1 = '1' then
                    dout1(7 downto 0)   <= mem(to_integer(unsigned(address_1)));
                    dout1(15 downto 8)  <= mem(to_integer(unsigned(address_1)+1));
                    dout1(23 downto 16) <= mem(to_integer(unsigned(address_1)+2));
                    dout1(31 downto 24) <= mem(to_integer(unsigned(address_1)+3));
                else
                    dout1 <= (others => '0');
                end if;   
                
                if    rd_en2 = '1' then
                    for i in 0 to binary_cache_port2_data_size-1 loop
                        for j in 0 to int_bytes-1 loop
                            dout2((((j+1)*8)+(i*int_size))-1 downto (j*8)+(i*int_size))<= mem(to_integer(unsigned(address_2)+(i*int_bytes)+j)); --dout2(i) <= mem(to_integer(unsigned(address_2)+i)); 
                        end loop;
                    end loop;
                else
                    dout2 <= (others => '0');
                end if;   
            end if;
        end if;  
    end process;
    address_2 <= addr2 & zeroes;
    address_1 <= addr1 & "00";
end Behavioral;
