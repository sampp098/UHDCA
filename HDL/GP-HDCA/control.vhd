----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/16/2023 09:40:31 PM
-- Design Name: 
-- Module Name: control - Behavioral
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

entity control is
    generic(
            C_S_AXIS_input_TDATA_WIDTH:   integer	:= 32;
            i_cache_port2_data_size:      integer := 32;
            i_cache_depth:                integer := 128;
            i_cache_depth_clogb2:         integer := 7;
            int_cache_depth:                integer := 32;
            int_cache_depth_clogb2:         integer := 5;
            binary_cache_depth:           integer := 128;
            binary_cache_depth_clogb2:    integer := 7;
            
            --No need! its always fix
            bcache_In_select_size:   integer := 2;  --clogb2(ROT_threads+XOR_threads+MAJ_threads); clogb2(1+1+1) = 2
            intcache_In_select_size: integer := 1; --clogb2(PSUM_threads);
            
            int_size:                     integer := 32;
            total_cache_count         :   integer   := 4;
            total_cache_count_clogb2  :   integer   := 2;
            
            ROT_amount_clog2:             integer := 3
    );
    port(
        clk     : in std_logic;
        reset   : in std_logic;
        --port1
        addr1   : in std_logic_vector((i_cache_depth_clogb2)-1 downto 0);
        wr_en1  : in std_logic;
        rd_en1  : in std_logic;
        din1    : in std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0);
        dout1   : out std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0); 
        
        ----------------------------------
        --------- Control registers ------
        
        input_reg0 : in std_logic_vector(31 downto 0);
        input_reg1 : in std_logic_vector(31 downto 0);
        input_reg2 : in std_logic_vector(31 downto 0);
        input_reg3 : in std_logic_vector(31 downto 0);
        output_reg4 : out std_logic_vector(31 downto 0);
        output_reg5 : out std_logic_vector(31 downto 0);
        output_reg6 : out std_logic_vector(31 downto 0);
        output_reg7 : out std_logic_vector(31 downto 0);
        
        ----------------------------------
        --------- Control signals   ------
        rst     : out std_logic;
        ctrl_sw_busy      : in std_logic;
        ctrl_sw_cmd_valid : out std_logic;
        ctrl_sw_wr_nrd    : out std_logic;
        ctrl_sw_mem_select: out std_logic_vector(total_cache_count_clogb2-1 downto 0) := (others => '0');
        
        --ctrl_wr_en_bus    : out std_logic_vector(total_cache_count-1 downto 0);
        --ctrl_rd_en_bus    : out std_logic_vector(total_cache_count-1 downto 0);
        ctrl_wr_en_1    : out std_logic; --binary cache
		ctrl_wr_en_2    : out std_logic; --integer cache
        ctrl_rd_en_1    : out std_logic; --binary cache
		ctrl_rd_en_2    : out std_logic; --integer cache
		
		--ctrl_addr_bus     : out std_logic_vector((total_cache_count*max_cache_depth_clogb2)-1 downto 0); --address_bus;
		ctrl_addr1     : out std_logic_vector(binary_cache_depth_clogb2-1 downto 0); --address_bus; binary cache
		ctrl_addr2     : out std_logic_vector(i_cache_depth_clogb2-1 downto 0); --address_bus; integer cache
        
        --ctrl_xor_cache_selects     : out binary_cache_select_array(1-1 downto 0);
        ctrl_xor_in_valids         : out std_logic_vector(1-1 downto 0);
        ctrl_xor_Load_A_nBs        : out std_logic_vector(1-1 downto 0);
        
        --ctrl_rot_cache_selects     : out binary_cache_select_array(1-1 downto 0);
        ctrl_rot_in_valids         : out std_logic_vector(1-1 downto 0);
        ctrl_rot_load_carry_in     : out std_logic_vector(1-1 downto 0);
        ctrl_rot_amounts           : out std_logic_vector(ROT_amount_clog2-1 downto 0);--ROT_amount_vector(ROT_threads-1 downto 0); 
        
        --ctrl_psum_cache_selects    : out binary_cache_select_array(PSUM_threads-1 downto 0);
        ctrl_psum_in_valids        : out std_logic_vector(1-1 downto 0);
        ctrl_psum_reloads          : out std_logic_vector(1-1 downto 0);
        
        --ctrl_maj_cache_selects     : out int_cache_select_array(1-1 downto 0);
        ctrl_maj_in_valids         : out std_logic_vector(1-1 downto 0);
        ctrl_maj_load_Ts           : out std_logic_vector(1-1 downto 0);
        ctrl_maj_T                 : out std_logic_vector(int_size-1 downto 0); --int_vector(MAJ_threads-1 downto 0);
        
        ctrl_bcache_In_sels        : out std_logic_vector(bcache_In_select_size-1 downto 0);    --bcache_In_selects := (others => (others =>'0'));
        ctrl_intcache_In_sels      : out std_logic_vector(intcache_In_select_size-1 downto 0)   --intcache_selects:= (others => (others =>'0')) 
        );
end control;

architecture Behavioral of control is

component inst_cache is
    generic(
            C_S_AXIS_input_TDATA_WIDTH:   integer	:= 32;
            i_cache_port2_data_size: integer := 32;
            i_cache_depth:           integer := 128;
            i_cache_depth_clogb2:    integer := 7
            --int_size:                     integer := 32
    );
    port(
        clk: in std_logic;
        rst: in std_logic;
        --port1
        addr1 : in  std_logic_vector(i_cache_depth_clogb2-1 downto 0);
        wr_en1: in  std_logic;
        rd_en1: in  std_logic;
        din1  : in  std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0);
        dout1 : out std_logic_vector(C_S_AXIS_input_TDATA_WIDTH-1 downto 0);
        
        --port2
        addr2 : in  std_logic_vector(i_cache_depth_clogb2-1 downto 0);
        --wr_en2: in  std_logic;
        rd_en2: in  std_logic;
        --din2  : in  std_logic_vector(i_cache_port2_data_size-1 downto 0);
        dout2 : out std_logic_vector(i_cache_port2_data_size-1 downto 0)
    );
end component;
signal rst_tmp : std_logic := '0';
signal start_ff : std_logic := '0';

signal PC      : std_logic_vector(i_cache_depth_clogb2-1 downto 0) := (others => '0');
signal opcode  : std_logic_vector(4 downto 0) := (others => '0');
--signal wr_en2  : std_logic := '0';
signal rd_en2  : std_logic := '0';
--signal din2    : std_logic_vector(i_cache_port2_data_size-1 downto 0) := (others => '0');
signal inst   : std_logic_vector(i_cache_port2_data_size-1 downto 0) := (others => '0');
--signal ctrl_sw_cmd_valid : std_logic := '0';
--signal ctrl_sw_wr_nrd    : std_logic := '0';
--signal ctrl_sw_mem_select:  std_logic_vector(clogb2(total_cache_count)-1 downto 0) := (others => '0');
signal ctrl_sw_busy_ff      : std_logic := '0';

signal inst_A   : std_logic_vector(12 downto 0) := (others => '0');
signal inst_B   : std_logic_vector(12 downto 0) := (others => '0');
signal inst_C   : std_logic_vector(12 downto 0) := (others => '0');
signal inst_D   : std_logic_vector(12 downto 0) := (others => '0');
signal LOOP_cnt : std_logic_vector(12 downto 0) := (others => '0');
signal src_tmp : std_logic_vector(12 downto 0) := (others => '0');
signal src_tmp2 : std_logic_vector(12 downto 0) := (others => '0');
signal dst_tmp : std_logic_vector(12 downto 0) := (others => '0');

type execute_states is ( 
						fetch,
						--fetch_simulation,
						decode,
						NOP_1,
						BLD_1,
						BLD_2,
						BSTR_1,  
						ILD_1,  
						ISTR_1, 
						XORLDA_1,
						XORLDB_1,
						XORSTR_1,
						ROTLDB_1,
						ROTLDS_1,
						ROTSTR_1,
						PSUMLDS_1,
						PSUMSTR_1,
						MAJLDL_1,
						MAJLDS_1,
						MAJSTR_1,
						
						
						XORLOOP_1,
						
						ROTLOOP_1,
						ROTLOOP_2,
						ROTLOOP_3,
						ROTLOOP_4,
						ROTLOOP_5,
						ROTLOOP_6,
						
						XORACC_1,
						XORACC_2,
						XORACC_3,
						XORACC_4,
						XORACC_5,
						XORACC_6,
						
						BINLOOP_1,
						BINLOOP_2,
						BINLOOP_3,
						
						PSUMLOOP_1,
						PSUMLOOP_2,
						PSUMLOOP_3
					   );
signal execute_state  : execute_states;


constant inst_NOP     : std_logic_vector(4 downto 0) := "00000";
constant inst_BLD     : std_logic_vector(4 downto 0) := "00001";
constant inst_BSTR    : std_logic_vector(4 downto 0) := "00010";
constant inst_ILD     : std_logic_vector(4 downto 0) := "00011";
constant inst_ISTR    : std_logic_vector(4 downto 0) := "00100";

constant inst_XORLDA  : std_logic_vector(4 downto 0) := "00101";
constant inst_XORLDB  : std_logic_vector(4 downto 0) := "00110";
constant inst_XORSTR  : std_logic_vector(4 downto 0) := "00111";

constant inst_ROTLDB  : std_logic_vector(4 downto 0) := "01000";
constant inst_ROTLDS  : std_logic_vector(4 downto 0) := "01001";
constant inst_ROTSTR  : std_logic_vector(4 downto 0) := "01010";

constant inst_PSUMLDS : std_logic_vector(4 downto 0) := "01011";
constant inst_PSUMSTR : std_logic_vector(4 downto 0) := "01100";

constant inst_MAJLDL  : std_logic_vector(4 downto 0) := "01101";
constant inst_MAJLDS  : std_logic_vector(4 downto 0) := "01110";
constant inst_MAJSTR  : std_logic_vector(4 downto 0) := "01111";

constant inst_XORLOOP : std_logic_vector(4 downto 0) := "10000";
constant inst_ROTLOOP : std_logic_vector(4 downto 0) := "10001";
constant inst_XORACC  : std_logic_vector(4 downto 0) := "10010";
constant inst_BINLOOP : std_logic_vector(4 downto 0) := "10011";
constant inst_PSUMLOOP: std_logic_vector(4 downto 0) := "10100";	 
    
    type control_states is (
					   idle,
					   inst_read,
					   execute,
					   finish);
	signal cstate : control_states := idle;
begin
    
-- add instruction cache here
   U_Icache: inst_cache
        port map(clk => clk,
                 rst => rst_tmp,
                 --port1
                 addr1  => addr1,
                 wr_en1 => wr_en1,
                 rd_en1 => rd_en1,
                 din1   => din1,
                 dout1  => dout1,
                 --port2
                 addr2 =>  PC,
                 --wr_en2 => wr_en2,
                 rd_en2 => rd_en2,
                 --din2   => din2,
                 dout2  => inst
                 );

-----------------------------------
-----------------------------------
---------- control      -----------
-----------------------------------
-----------------------------------
    status_process: process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                rst_tmp <= '1';
                start_ff <= '0';
                ctrl_sw_busy_ff <= '0';
            else
                ctrl_sw_busy_ff <= ctrl_sw_busy;
                
                rst_tmp  <=  input_reg0(0);
                start_ff <=  input_reg0(1);
            end if;
        end if;   
    end process;   
    

    execute_process: process(clk)
    variable value:        std_logic_vector(26 downto 0)  := (others => '0');
    variable cache_select: std_logic_vector(5 downto 0)  := (others => '0');
    variable row_select:   std_logic_vector(21 downto 0) := (others => '0');
    begin
        if rising_edge(clk) then
            if rst_tmp ='1' then
                cstate <= idle;
                
                ctrl_sw_cmd_valid <= '0';
                ctrl_sw_wr_nrd    <= '0';

                
                ctrl_xor_in_valids  <= (others => '0');
                ctrl_rot_in_valids  <= (others => '0');
                ctrl_maj_in_valids  <= (others => '0');
                ctrl_psum_in_valids <= (others => '0');
                
                --ctrl_rd_en_bus      <= (others => '0');
                --ctrl_wr_en_bus      <= (others => '0');
				ctrl_rd_en_1      <= '0';
				ctrl_rd_en_2      <= '0';
				ctrl_wr_en_1      <= '0';
				ctrl_wr_en_2      <= '0';
				
                --ctrl_addr_bus       <= (others =>  '0');
				ctrl_addr1			<= (others =>  '0');
				ctrl_addr2			<= (others =>  '0');
                                    
                rd_en2 <= '1';
                
                execute_state <= fetch;
                
                -------------------------
                -------------------------
                ctrl_rot_amounts <= (others =>  '0');
                ctrl_maj_T <= (others =>  '0');
                
            elsif cstate = idle then
                if input_reg0(1) = '1' and start_ff = '0' then
                    cstate <= inst_read;
                    ctrl_sw_cmd_valid <= '1';
                    ctrl_sw_wr_nrd    <= '0';
                    ctrl_sw_mem_select<= "10"; --i_cache std_logic_vector(to_unsigned(total_cache_count-1, ctrl_sw_mem_select'length));
                end if;
            elsif cstate = inst_read then
                ctrl_sw_cmd_valid <= '0';
                ctrl_sw_wr_nrd    <= '0';
                
                if ctrl_sw_busy_ff='1' and ctrl_sw_busy='0' then
                    cstate <= execute;
                end if;
            elsif cstate = execute and to_integer(unsigned(PC)) < i_cache_depth then
                case execute_state is
                    when fetch  =>
                        ctrl_bcache_In_sels    <= (others =>  '0');
                        ctrl_intcache_In_sels  <= (others => '0');
                        
                        --ctrl_rd_en_bus         <= (others=>'0');
                        --ctrl_wr_en_bus         <= (others=>'0');
                        ctrl_rd_en_1      <= '0';
                        ctrl_rd_en_2      <= '0';
                        ctrl_wr_en_1      <= '0';
                        ctrl_wr_en_2      <= '0';
                        
                        ctrl_xor_in_valids     <= (others => '0');
                        ctrl_xor_Load_A_nBs    <= (others => '0');
                        --ctrl_xor_cache_selects <= (others => (others => '0'));
                        
                        --ctrl_rot_cache_selects   <= (others => (others => '0'));
                        ctrl_rot_in_valids       <= (others => '0');
                        ctrl_rot_load_carry_in   <= (others => '0');
                        
                        --ctrl_psum_cache_selects  <= (others => (others => '0'));
                        ctrl_psum_in_valids      <= (others => '0');
                        ctrl_psum_reloads        <= (others => '0');
                        
                        --ctrl_maj_cache_selects   <= (others => (others => '0'));
                        ctrl_maj_in_valids       <= (others => '0');
                        ctrl_maj_load_Ts         <= (others => '0');
                        
                        rd_en2 <= '0';
                        --execute_state <= fetch_simulation;
                        execute_state <= decode;
                    --when fetch_simulation => --remove before synthesis 
                        --execute_state <= decode;
                    when decode =>
                        if opcode = inst_NOP     then
                            execute_state <= NOP_1;
                        elsif opcode = inst_BLD   then
                            execute_state <= BLD_1;
						elsif opcode = inst_BSTR   then
                            execute_state <= BSTR_1;
                        elsif opcode = inst_ILD   then
                            execute_state <= ILD_1;
                        elsif opcode = inst_ISTR  then
                            execute_state <= ISTR_1;
                        elsif opcode = inst_XORLDA  then
                            execute_state <= XORLDA_1;
                            ctrl_rd_en_1 <= '1';
                            ctrl_rd_en_2 <= '0';
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
                        elsif opcode = inst_XORLDB     then
                            execute_state <= XORLDB_1;
                            ctrl_rd_en_1 <= '1'; -- binary cache
                            ctrl_rd_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
						elsif opcode = inst_XORSTR     then
                            ctrl_bcache_In_sels<= "00"; -- read form XOR
                            ctrl_wr_en_1 <= '1'; -- binary cache
                            ctrl_wr_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        elsif opcode = inst_ROTLDB     then
                            value := inst(26 downto 0);
                            ctrl_rot_load_carry_in(0) <= '1';
                            ctrl_rot_amounts <= value((ROT_amount_clog2)-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
						elsif opcode = inst_ROTLDS     then
                            execute_state <= ROTLDS_1;
                            ctrl_rd_en_1 <= '1'; -- binary cache
                            ctrl_rd_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
						elsif opcode = inst_ROTSTR     then
                            ctrl_bcache_In_sels<= "01"; -- read form ROT
                            ctrl_wr_en_1 <= '1'; -- binary cache
                            ctrl_wr_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        elsif opcode = inst_PSUMLDS    then
                            execute_state <= PSUMLDS_1;
                            ctrl_rd_en_1 <= '1'; -- binary cache
                            ctrl_rd_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
                        elsif opcode = inst_PSUMSTR then
                            ctrl_psum_reloads(0) <= '1';
                            ctrl_wr_en_1 <= '0'; -- binary cache
                            ctrl_wr_en_2 <= '1'; -- integer cache
                            ctrl_addr2(i_cache_depth_clogb2-1 downto 0)  <= inst(i_cache_depth_clogb2-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        elsif opcode = inst_MAJLDL    then
                            value := inst(26 downto 0);
                            ctrl_maj_load_Ts(0) <= '1';
                            ctrl_maj_T(int_size-1 downto 0) <= value(int_size-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        elsif opcode = inst_MAJLDS     then
                            execute_state <= MAJLDS_1;
                            ctrl_rd_en_1 <= '0'; -- binary cache
                            ctrl_rd_en_2 <= '1'; -- integer cache
                            ctrl_addr2(i_cache_depth_clogb2-1 downto 0)  <= inst(i_cache_depth_clogb2-1 downto 0);
						elsif opcode = inst_MAJSTR     then
                            ctrl_bcache_In_sels<= "10"; -- read form MAJ
                            ctrl_wr_en_1 <= '1'; -- binary cache
                            ctrl_wr_en_2 <= '0'; -- integer cache
                            ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst(binary_cache_depth_clogb2-1 downto 0);
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                            
                        elsif opcode = inst_ROTLOOP     then
                            if inst(26) = '0' then
                                --Read current instruction contents
                                inst_A <= inst(25 downto 13);
                                inst_B <= inst(12 downto 0);
                                PC <= std_logic_vector(unsigned(PC)+1);
                                
                                -----------------------------
                                -- set the ROT
                                src_tmp <= inst(25 downto 13);--source address
                                -- set the loop counter to 0
                                LOOP_cnt <= (others=> '0');
                                
                                --ROT LOAD Bits
                                value := "0" & "0000000000000" & inst(12 downto 0);--This is B
                                ctrl_rot_load_carry_in(0) <= '1';
                                ctrl_rot_amounts <= value((ROT_amount_clog2)-1 downto 0);
                                
                                rd_en2 <= '1';--read cache
                                execute_state<= fetch;
                            else
                                
                                inst_C <= inst(25 downto 13);
                                inst_D <= inst(12 downto 0);
                                dst_tmp <= inst(12 downto 0);--inst_D
                                
                                execute_state<= ROTLOOP_1;
                                
                                ctrl_rot_load_carry_in(0) <= '0';
                            end if;
                        elsif opcode = inst_XORACC     then
                            if inst(26) = '0' then
                                --Read current instruction contents
                                inst_A <= inst(25 downto 13);
                                inst_B <= inst(12 downto 0);
                                PC <= std_logic_vector(unsigned(PC)+1);
                                
                                -----------------------------
                                -- set the XOR
                                src_tmp  <= inst(25 downto 13);--source address
                                src_tmp2 <= inst(12 downto  0);--source address
                                -- set the loop counter to 0
                                LOOP_cnt <= (others=> '0');
                                
                                rd_en2 <= '1';--read cache
                                execute_state<= fetch;
                            else
                                
                                inst_C <= inst(25 downto 13);
                                inst_D <= inst(12 downto 0);
                                dst_tmp <= inst(12 downto 0);--inst_D
                                
                                execute_state<= XORACC_1;
                                
                            end if;
                        elsif opcode = inst_BINLOOP     then
                            if inst(26) = '0' then
                                --Read current instruction contents
                                inst_A <= inst(25 downto 13);
                                inst_B <= inst(12 downto 0);--Level
                                PC <= std_logic_vector(unsigned(PC)+1);
                                
                                -----------------------------
                                -- set the XOR
                                src_tmp  <= inst(25 downto 13);--source address
                                ctrl_maj_load_Ts(0) <= '1';
                                if int_size < 13 then
                                    ctrl_maj_T(int_size-1 downto 0) <= inst(int_size-1 downto 0);
                                else
                                    ctrl_maj_T(12 downto 0) <= inst(12 downto 0);
                                end if;
                                -- set the loop counter to 0
                                LOOP_cnt <= (others=> '0');
                                
                                rd_en2 <= '1';--read cache
                                execute_state<= fetch;
                            else
                                
                                inst_C <= inst(25 downto 13);--Count
                                inst_D <= inst(12 downto 0);
                                dst_tmp <= inst(12 downto 0);--inst_D
                                
                                execute_state<= BINLOOP_1;
                                
                            end if;
                        elsif opcode = inst_PSUMLOOP     then
                            if inst(26) = '0' then
                                --Read current instruction contents
                                inst_A <= inst(25 downto 13);
                                inst_B <= inst(12 downto 0);
                                PC <= std_logic_vector(unsigned(PC)+1);
                                rd_en2 <= '1';--read cache
                                execute_state<= fetch;
                                -----------------------------
                                -- set the PSUM
                                src_tmp  <= inst(25 downto 13);--source address

                                -- set the loop counter to 0
                                LOOP_cnt <= (others=> '0');
                                
                                
                            else
                                
                                inst_C <= inst(25 downto 13);
                                inst_D <= inst(12 downto 0);
                                dst_tmp <= inst(12 downto 0);--inst_D
                                
                                execute_state<= BINLOOP_1;
                                
                            end if;
                        else
                            execute_state <= NOP_1;
                        end if;
                    when NOP_1 =>
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when BLD_1  =>
                        ctrl_sw_cmd_valid <= '1';
                        ctrl_sw_wr_nrd    <= '0';
                        ctrl_sw_mem_select<= "00"; -- std_logic_vector(to_unsigned(0, ctrl_sw_mem_select'length));
                        execute_state <= BLD_2;
                    when BLD_2  =>
                        ctrl_sw_cmd_valid <= '0';
                        ctrl_sw_wr_nrd    <= '0';
                        if ctrl_sw_busy_ff='1' and ctrl_sw_busy='0' then
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        end if;
                    when BSTR_1  =>
                    
                    when ILD_1 =>
                    
                    when ISTR_1 =>
                    
                    when XORLDA_1    =>
                        ctrl_rd_en_1 <= '0';
                        ctrl_rd_en_2 <= '0';
                        ctrl_xor_Load_A_nBs(0)    <=  '1';
                        ctrl_xor_in_valids (0)    <=  '1';
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when XORLDB_1    =>
                        ctrl_rd_en_1 <= '0';
                        ctrl_rd_en_2 <= '0';
                        ctrl_xor_Load_A_nBs(0)    <=  '0';
                        ctrl_xor_in_valids (0)    <=  '1';
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when XORSTR_1    =>
                        --OK
                    when ROTLDB_1    =>
                        --OK
                    when ROTLDS_1    =>
                        ctrl_rd_en_1 <= '0';
                        ctrl_rd_en_2 <= '0';
                        ctrl_rot_in_valids (0)    <=  '1';
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when ROTSTR_1    =>
                        --OK
                    when PSUMLDS_1   =>
                        ctrl_rd_en_1 <= '0';
                        ctrl_rd_en_2 <= '0';
                        ctrl_psum_in_valids (0)    <=  '1';
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when PSUMSTR_1=>
                        --OK
                    when MAJLDL_1   =>
                        --OK
                    when MAJLDS_1    =>
                        ctrl_rd_en_1 <= '0';
                        ctrl_rd_en_2 <= '0';
                        ctrl_maj_in_valids (0)    <=  '1';
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    when MAJSTR_1    =>
                    --OK
                    --------------------------------------
                    -------------        -----------------
                    -------------  MACRO -----------------
                    --------------------------------------
                    when ROTLOOP_1    =>
                        if LOOP_cnt = "0000000000000" then
                            --first condition
                            ctrl_rot_load_carry_in(0) <= '0';
                        else
                        --other conditions
                            dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        end if;
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= src_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_rot_in_valids (0)<=  '0';
                        
                        
                        
                        execute_state <= ROTLOOP_2;
                    when ROTLOOP_2 =>
                        src_tmp <= std_logic_vector(unsigned(src_tmp)+1);
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_rot_in_valids (0)<=  '1';
                        
                        --finish condition
                        --dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        --execute_state <= fetch;
                        --rd_en2 <= '1';
                        LOOP_cnt <= std_logic_vector(unsigned(LOOP_cnt)+1);
                        execute_state <= ROTLOOP_3;
                    when ROTLOOP_3 =>
                        if LOOP_cnt < inst_C then
                            execute_state <= ROTLOOP_1;
                        else
                            --Fix the first carry in
                            execute_state <= ROTLOOP_4;--fetch
                        end if;
                        ctrl_rot_in_valids (0)<=  '0';
                        -- Write the results into the cache
                        ctrl_bcache_In_sels<= "01"; -- read form ROT
                        ctrl_wr_en_1 <= '1'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= dst_tmp(binary_cache_depth_clogb2-1 downto 0);

                    when ROTLOOP_4 =>
                        --Finish and store
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst_A(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_rot_in_valids (0)<=  '0';
                        
                        execute_state <= ROTLOOP_5;
                    when ROTLOOP_5 =>
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_rot_in_valids (0)<=  '1';
                        
                        --finish condition
                        --dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        --execute_state <= fetch;
                        --rd_en2 <= '1';
                        --LOOP_cnt <= std_logic_vector(unsigned(LOOP_cnt)+1);
                        execute_state <= ROTLOOP_6;
                    when ROTLOOP_6 =>
                        ctrl_rot_in_valids (0)<=  '0';
                        -- Write the results into the cache
                        ctrl_bcache_In_sels<= "01"; -- read form ROT
                        ctrl_wr_en_1 <= '1'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= inst_D(binary_cache_depth_clogb2-1 downto 0);
                        
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    
                    --------------------------------------
                    --------------------------------------
                    when XORACC_1    =>
                        if LOOP_cnt = "0000000000000" then
                            --first condition
                        else
                        --other conditions
                            dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                            ctrl_psum_in_valids (0)    <=  '1';
                        end if;
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= src_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_xor_in_valids (0)<=  '0';
                        
                        
                        
                        execute_state <= XORACC_2;
                    when XORACC_2 => --LOAD A
                        src_tmp <= std_logic_vector(unsigned(src_tmp)+1);
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= src_tmp2(binary_cache_depth_clogb2-1 downto 0);
                        
                        ctrl_xor_Load_A_nBs(0)    <=  '1';
                        ctrl_xor_in_valids (0)    <=  '1';
                        
                        ctrl_psum_in_valids (0)    <=  '0';
                        --finish condition
                        --dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        --execute_state <= fetch;
                        --rd_en2 <= '1';
                        execute_state <= XORACC_3;
                    when XORACC_3 => -- Load B
                        src_tmp2 <= std_logic_vector(unsigned(src_tmp2)+1);
                        
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        
                        ctrl_xor_Load_A_nBs(0)    <=  '0';
                        ctrl_xor_in_valids (0)    <=  '1';
                        
                        ctrl_psum_in_valids (0)    <=  '0';
                        
                        LOOP_cnt <= std_logic_vector(unsigned(LOOP_cnt)+1);
                        execute_state <= XORACC_4;
                    when XORACC_4 => 
                        
                        ctrl_rot_in_valids (0)<=  '0';
                        -- Write the results into the cache
                        ctrl_bcache_In_sels<= "00"; -- read form XOR
                        ctrl_wr_en_1 <= '1'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= dst_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_psum_in_valids (0)    <=  '0';
                        ctrl_xor_in_valids (0)    <=  '0';
                        execute_state <= XORACC_5;
                    when XORACC_5 => -- Read for PSUM
                        if LOOP_cnt < inst_C then
                            execute_state <= XORACC_1;
                        else
                            --Fix the first carry in
                            execute_state <= XORACC_6;--fetch
                        end if;
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        -- Read for PSUM
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= dst_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_psum_in_valids (0)    <=  '0';
                        ctrl_xor_in_valids (0)    <=  '0';
                        
                    when XORACC_6 =>
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_psum_in_valids (0)    <=  '1';
                        ctrl_xor_in_valids (0)    <=  '0';
                        --finish condition
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                    --------------------------------------
                    --------------------------------------
                    when BINLOOP_1    =>
                        if LOOP_cnt = "0000000000000" then
                            --first condition
                        else
                        --other conditions
                            dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        end if;
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '1'; -- integer cache
                        
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= src_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_maj_in_valids (0)    <=  '0';
                        
                        execute_state <= BINLOOP_2;
                    when BINLOOP_2 => -- Load SRC
                        src_tmp <= std_logic_vector(unsigned(src_tmp)+1);
                        
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_maj_in_valids (0)    <=  '1';
                        
                        LOOP_cnt <= std_logic_vector(unsigned(LOOP_cnt)+1);
                        execute_state <= BINLOOP_3;
                    when BINLOOP_3 =>
                        if LOOP_cnt < inst_C then
                            execute_state <= BINLOOP_1;
                        else
                            --Fix the first carry in
                            execute_state <= fetch;--fetch
                            PC <= std_logic_vector(unsigned(PC)+1);
                            execute_state <= fetch;
                            rd_en2 <= '1';
                        end if;
                        
                        -- Write the results into the cache
                        ctrl_bcache_In_sels<= "10"; -- read form MAJ
                        ctrl_wr_en_1 <= '1'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= dst_tmp(binary_cache_depth_clogb2-1 downto 0);
                        
                        ctrl_maj_in_valids (0)    <=  '0';
                    --------------------------------------
                    --------------------------------------
                    when PSUMLOOP_1    =>
                        if LOOP_cnt = "0000000000000" then
                            --first condition
                            ctrl_psum_reloads(0) <= '1';
                        else
                        --other conditions
                            --dst_tmp <= std_logic_vector(unsigned(dst_tmp)+1);
                        end if;
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '1'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= src_tmp(binary_cache_depth_clogb2-1 downto 0);
                        ctrl_psum_in_valids (0)    <=  '0';
                        
                        execute_state <= PSUMLOOP_2;
                    when PSUMLOOP_2 => -- Load SRC
                        if LOOP_cnt < inst_C then
                            execute_state <= PSUMLOOP_1;
                        else
                            execute_state <= PSUMLOOP_3;
                        end if;
                        src_tmp <= std_logic_vector(unsigned(src_tmp)+1);
                        
                        --disable write
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '0'; -- integer cache
                        -- Start fetching data
                        ctrl_rd_en_1 <= '0'; -- binary cache
                        ctrl_rd_en_2 <= '0'; -- integer cache
                        ctrl_psum_in_valids (0)    <=  '1';
                        
                        LOOP_cnt <= std_logic_vector(unsigned(LOOP_cnt)+1);
                        
                    when PSUMLOOP_3 =>
                        execute_state <= fetch;--fetch
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                        
                        -- Write the results into the cache
                        ctrl_wr_en_1 <= '0'; -- binary cache
                        ctrl_wr_en_2 <= '1'; -- integer cache
                        ctrl_addr1(binary_cache_depth_clogb2-1 downto 0)  <= dst_tmp(binary_cache_depth_clogb2-1 downto 0);
                        
                        ctrl_psum_in_valids (0)    <=  '0';
                    --------------------------------------
                    --------------------------------------
                    when others =>
                        PC <= std_logic_vector(unsigned(PC)+1);
                        execute_state <= fetch;
                        rd_en2 <= '1';
                end case;
            elsif cstate = execute and to_integer(unsigned(PC)) >= i_cache_depth then
                cstate <= finish;
            end if;
        end if; 
    end process;
rst    <= rst_tmp;
opcode <= inst(31 downto 27);


--------------------------------------
--- Thread and  cache interconnect ---




end Behavioral;