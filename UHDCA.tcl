
################################################################
# This is a generated script based on design: design_1
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################

namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

################################################################
# Check if script is running in correct Vivado version.
################################################################
set scripts_vivado_version 2024.1
set current_vivado_version [version -short]

if { [string first $scripts_vivado_version $current_vivado_version] == -1 } {
   puts ""
   if { [string compare $scripts_vivado_version $current_vivado_version] > 0 } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2042 -severity "ERROR" " This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Sourcing the script failed since it was created with a future version of Vivado."}

   } else {
     catch {common::send_gid_msg -ssname BD::TCL -id 2041 -severity "ERROR" "This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Please run the script in Vivado <$scripts_vivado_version> then open the design in Vivado <$current_vivado_version>. Upgrade the design by running \"Tools => Report => Report IP Status...\", then run write_bd_tcl to create an updated script."}

   }

   return 1
}

################################################################
# START
################################################################

# To test this script, run the following commands from Vivado Tcl console:
# source design_1_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# XOR_PE, ROT_PE, PSUM_PE, MAJ_PE, binary_cache, stream_switch, bcache_In_MUX, control, int_ram

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xck26-sfvc784-2LV-c
   set_property BOARD_PART xilinx.com:kv260_som:part0:1.4 [current_project]
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name design_1

# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne $design_name } {
      common::send_gid_msg -ssname BD::TCL -id 2001 -severity "INFO" "Changing value of <design_name> from <$design_name> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_gid_msg -ssname BD::TCL -id 2002 -severity "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq $design_name } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_gid_msg -ssname BD::TCL -id 2003 -severity "INFO" "Currently there is no design <$design_name> in project, so creating one..."

   create_bd_design $design_name

   common::send_gid_msg -ssname BD::TCL -id 2004 -severity "INFO" "Making design <$design_name> as current_bd_design."
   current_bd_design $design_name

}

common::send_gid_msg -ssname BD::TCL -id 2005 -severity "INFO" "Currently the variable <design_name> is equal to \"$design_name\"."

if { $nRet != 0 } {
   catch {common::send_gid_msg -ssname BD::TCL -id 2006 -severity "ERROR" $errMsg}
   return $nRet
}

set bCheckIPsPassed 1
##################################################################
# CHECK IPs
##################################################################
set bCheckIPs 1
if { $bCheckIPs == 1 } {
   set list_check_ips "\ 
xilinx.com:ip:xlconcat:2.1\
xilinx.com:ip:xlconstant:1.1\
xilinx.com:ip:xlslice:1.0\
"

   set list_ips_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2011 -severity "INFO" "Checking if the following IPs exist in the project's IP catalog: $list_check_ips ."

   foreach ip_vlnv $list_check_ips {
      set ip_obj [get_ipdefs -all $ip_vlnv]
      if { $ip_obj eq "" } {
         lappend list_ips_missing $ip_vlnv
      }
   }

   if { $list_ips_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2012 -severity "ERROR" "The following IPs are not found in the IP Catalog:\n  $list_ips_missing\n\nResolution: Please add the repository containing the IP(s) to the project." }
      set bCheckIPsPassed 0
   }

}

##################################################################
# CHECK Modules
##################################################################
set bCheckModules 1
if { $bCheckModules == 1 } {
   set list_check_mods "\ 
XOR_PE\
ROT_PE\
PSUM_PE\
MAJ_PE\
binary_cache\
stream_switch\
bcache_In_MUX\
control\
int_ram\
"

   set list_mods_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2020 -severity "INFO" "Checking if the following modules exist in the project's sources: $list_check_mods ."

   foreach mod_vlnv $list_check_mods {
      if { [can_resolve_reference $mod_vlnv] == 0 } {
         lappend list_mods_missing $mod_vlnv
      }
   }

   if { $list_mods_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2021 -severity "ERROR" "The following module(s) are not found in the project: $list_mods_missing" }
      common::send_gid_msg -ssname BD::TCL -id 2022 -severity "INFO" "Please add source files for the missing module(s) above."
      set bCheckIPsPassed 0
   }
}

if { $bCheckIPsPassed != 1 } {
  common::send_gid_msg -ssname BD::TCL -id 2023 -severity "WARNING" "Will not continue with creation of design due to the error(s) above."
  return 3
}

##################################################################
# DESIGN PROCs
##################################################################



# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports
  set s_axis_input [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:axis_rtl:1.0 s_axis_input ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {99999001} \
   CONFIG.HAS_TKEEP {1} \
   CONFIG.HAS_TLAST {1} \
   CONFIG.HAS_TREADY {1} \
   CONFIG.HAS_TSTRB {0} \
   CONFIG.LAYERED_METADATA {undef} \
   CONFIG.TDATA_NUM_BYTES {4} \
   CONFIG.TDEST_WIDTH {0} \
   CONFIG.TID_WIDTH {0} \
   CONFIG.TUSER_WIDTH {0} \
   ] $s_axis_input

  set m_axis_output [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:axis_rtl:1.0 m_axis_output ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {99999001} \
   ] $m_axis_output


  # Create ports
  set reset [ create_bd_port -dir I -type rst reset ]
  set input_reg0 [ create_bd_port -dir I -from 31 -to 0 input_reg0 ]
  set clk [ create_bd_port -dir I -type clk -freq_hz 99999001 clk ]

  # Create instance: XOR_PE_0, and set properties
  set block_name XOR_PE
  set block_cell_name XOR_PE_0
  if { [catch {set XOR_PE_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $XOR_PE_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: ROT_PE_0, and set properties
  set block_name ROT_PE
  set block_cell_name ROT_PE_0
  if { [catch {set ROT_PE_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $ROT_PE_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: PSUM_PE_0, and set properties
  set block_name PSUM_PE
  set block_cell_name PSUM_PE_0
  if { [catch {set PSUM_PE_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $PSUM_PE_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
    set_property CONFIG.int_size {2} $PSUM_PE_0


  # Create instance: MAJ_PE_0, and set properties
  set block_name MAJ_PE
  set block_cell_name MAJ_PE_0
  if { [catch {set MAJ_PE_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $MAJ_PE_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
    set_property CONFIG.int_size {2} $MAJ_PE_0


  # Create instance: binary_cache_0, and set properties
  set block_name binary_cache
  set block_cell_name binary_cache_0
  if { [catch {set binary_cache_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $binary_cache_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: stream_switch_0, and set properties
  set block_name stream_switch
  set block_cell_name stream_switch_0
  if { [catch {set stream_switch_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $stream_switch_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
    set_property -dict [list \
    CONFIG.int_cache_depth {4} \
    CONFIG.max_cache_depth_clogb2 {10} \
  ] $stream_switch_0


  set_property -dict [ list \
   CONFIG.FREQ_HZ {99999001} \
 ] [get_bd_intf_pins /stream_switch_0/m_axis_output]

  set_property -dict [ list \
   CONFIG.FREQ_HZ {99999001} \
 ] [get_bd_pins /stream_switch_0/clk]

  # Create instance: bcache_In_MUX_0, and set properties
  set block_name bcache_In_MUX
  set block_cell_name bcache_In_MUX_0
  if { [catch {set bcache_In_MUX_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $bcache_In_MUX_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: xlconcat_0, and set properties
  set xlconcat_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_0 ]
  set_property CONFIG.NUM_PORTS {4} $xlconcat_0


  # Create instance: xlconstant_0, and set properties
  set xlconstant_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0 ]
  set_property -dict [list \
    CONFIG.CONST_VAL {0} \
    CONFIG.CONST_WIDTH {32} \
  ] $xlconstant_0


  # Create instance: bcache_wr, and set properties
  set bcache_wr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 bcache_wr ]
  set_property CONFIG.DIN_WIDTH {4} $bcache_wr


  # Create instance: intcache_wr, and set properties
  set intcache_wr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 intcache_wr ]
  set_property -dict [list \
    CONFIG.DIN_FROM {1} \
    CONFIG.DIN_TO {1} \
    CONFIG.DIN_WIDTH {4} \
  ] $intcache_wr


  # Create instance: bcache_rd, and set properties
  set bcache_rd [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 bcache_rd ]
  set_property CONFIG.DIN_WIDTH {4} $bcache_rd


  # Create instance: intcache_rd, and set properties
  set intcache_rd [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 intcache_rd ]
  set_property -dict [list \
    CONFIG.DIN_FROM {1} \
    CONFIG.DIN_TO {1} \
    CONFIG.DIN_WIDTH {4} \
  ] $intcache_rd


  # Create instance: control_0, and set properties
  set block_name control
  set block_cell_name control_0
  if { [catch {set control_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $control_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
    set_property -dict [list \
    CONFIG.int_cache_depth {4} \
    CONFIG.int_cache_depth_clogb2 {2} \
    CONFIG.int_size {2} \
  ] $control_0


  set_property -dict [ list \
   CONFIG.FREQ_HZ {99999001} \
 ] [get_bd_pins /control_0/clk]

  # Create instance: icache_rd, and set properties
  set icache_rd [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 icache_rd ]
  set_property -dict [list \
    CONFIG.DIN_FROM {2} \
    CONFIG.DIN_TO {2} \
    CONFIG.DIN_WIDTH {4} \
  ] $icache_rd


  # Create instance: icache_wr, and set properties
  set icache_wr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 icache_wr ]
  set_property -dict [list \
    CONFIG.DIN_FROM {2} \
    CONFIG.DIN_TO {2} \
    CONFIG.DIN_WIDTH {4} \
  ] $icache_wr


  # Create instance: xlconstant_1, and set properties
  set xlconstant_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_1 ]

  # Create instance: int_ram_0, and set properties
  set block_name int_ram
  set block_cell_name int_ram_0
  if { [catch {set int_ram_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $int_ram_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
    set_property -dict [list \
    CONFIG.RAM_DATA_SIZE {2} \
    CONFIG.RAM_DEPTH {4} \
    CONFIG.RAM_DEPTH_CLOG2 {2} \
  ] $int_ram_0


  # Create instance: xlslice_0, and set properties
  set xlslice_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_0 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {9} \
    CONFIG.DIN_TO {5} \
    CONFIG.DIN_WIDTH {10} \
  ] $xlslice_0


  # Create instance: xlslice_1, and set properties
  set xlslice_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_1 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {4} \
    CONFIG.DIN_WIDTH {10} \
  ] $xlslice_1


  # Create interface connections
  connect_bd_intf_net -intf_net s_axis_input_1 [get_bd_intf_pins stream_switch_0/s_axis_input] [get_bd_intf_ports s_axis_input]
  connect_bd_intf_net -intf_net stream_switch_0_m_axis_output [get_bd_intf_pins stream_switch_0/m_axis_output] [get_bd_intf_ports m_axis_output]

  # Create port connections
  connect_bd_net -net MAJ_PE_0_output [get_bd_pins MAJ_PE_0/output] [get_bd_pins xlconcat_0/In2]
  connect_bd_net -net Net [get_bd_ports clk] [get_bd_pins XOR_PE_0/clk] [get_bd_pins ROT_PE_0/clk] [get_bd_pins stream_switch_0/clk] [get_bd_pins stream_switch_0/s_axis_input_aclk] [get_bd_pins stream_switch_0/m_axis_output_aclk] [get_bd_pins binary_cache_0/clk] [get_bd_pins MAJ_PE_0/clk] [get_bd_pins PSUM_PE_0/clk] [get_bd_pins int_ram_0/clk] [get_bd_pins control_0/clk]
  connect_bd_net -net Net1 [get_bd_pins stream_switch_0/rd_en] [get_bd_pins bcache_rd/Din] [get_bd_pins intcache_rd/Din] [get_bd_pins icache_rd/Din]
  connect_bd_net -net PSUM_PE_0_output [get_bd_pins PSUM_PE_0/output] [get_bd_pins int_ram_0/din2]
  connect_bd_net -net ROT_PE_0_output [get_bd_pins ROT_PE_0/output] [get_bd_pins xlconcat_0/In1]
  connect_bd_net -net XOR_PE_0_output [get_bd_pins XOR_PE_0/output] [get_bd_pins xlconcat_0/In0]
  connect_bd_net -net bcache_In_MUX_0_output [get_bd_pins bcache_In_MUX_0/output] [get_bd_pins binary_cache_0/din2]
  connect_bd_net -net bcache_wr1_Dout [get_bd_pins bcache_rd/Dout] [get_bd_pins binary_cache_0/rd_en1]
  connect_bd_net -net bcache_wr_Dout [get_bd_pins bcache_wr/Dout] [get_bd_pins binary_cache_0/wr_en1]
  connect_bd_net -net binary_cache_0_dout1 [get_bd_pins binary_cache_0/dout1] [get_bd_pins stream_switch_0/data_in1]
  connect_bd_net -net binary_cache_0_dout2 [get_bd_pins binary_cache_0/dout2] [get_bd_pins ROT_PE_0/input] [get_bd_pins XOR_PE_0/input] [get_bd_pins PSUM_PE_0/input]
  connect_bd_net -net control_0_ctrl_addr1 [get_bd_pins control_0/ctrl_addr1] [get_bd_pins binary_cache_0/addr2]
  connect_bd_net -net control_0_ctrl_addr2 [get_bd_pins control_0/ctrl_addr2] [get_bd_pins int_ram_0/addr2]
  connect_bd_net -net control_0_ctrl_bcache_In_sels [get_bd_pins control_0/ctrl_bcache_In_sels] [get_bd_pins bcache_In_MUX_0/in_select]
  connect_bd_net -net control_0_ctrl_maj_T [get_bd_pins control_0/ctrl_maj_T] [get_bd_pins MAJ_PE_0/T]
  connect_bd_net -net control_0_ctrl_maj_in_valids [get_bd_pins control_0/ctrl_maj_in_valids] [get_bd_pins MAJ_PE_0/in_valid]
  connect_bd_net -net control_0_ctrl_maj_load_Ts [get_bd_pins control_0/ctrl_maj_load_Ts] [get_bd_pins MAJ_PE_0/load_T]
  connect_bd_net -net control_0_ctrl_psum_in_valids [get_bd_pins control_0/ctrl_psum_in_valids] [get_bd_pins PSUM_PE_0/in_valid]
  connect_bd_net -net control_0_ctrl_psum_reloads [get_bd_pins control_0/ctrl_psum_reloads] [get_bd_pins PSUM_PE_0/reload]
  connect_bd_net -net control_0_ctrl_rd_en_1 [get_bd_pins control_0/ctrl_rd_en_1] [get_bd_pins binary_cache_0/rd_en2]
  connect_bd_net -net control_0_ctrl_rd_en_2 [get_bd_pins control_0/ctrl_rd_en_2] [get_bd_pins int_ram_0/rd_en2]
  connect_bd_net -net control_0_ctrl_rot_amounts [get_bd_pins control_0/ctrl_rot_amounts] [get_bd_pins ROT_PE_0/rot_amount]
  connect_bd_net -net control_0_ctrl_rot_in_valids [get_bd_pins control_0/ctrl_rot_in_valids] [get_bd_pins ROT_PE_0/in_valid]
  connect_bd_net -net control_0_ctrl_rot_load_carry_in [get_bd_pins control_0/ctrl_rot_load_carry_in] [get_bd_pins ROT_PE_0/reload_carry_in]
  connect_bd_net -net control_0_ctrl_sw_cmd_valid [get_bd_pins control_0/ctrl_sw_cmd_valid] [get_bd_pins stream_switch_0/cmd_valid]
  connect_bd_net -net control_0_ctrl_sw_mem_select [get_bd_pins control_0/ctrl_sw_mem_select] [get_bd_pins stream_switch_0/mem_select]
  connect_bd_net -net control_0_ctrl_sw_wr_nrd [get_bd_pins control_0/ctrl_sw_wr_nrd] [get_bd_pins stream_switch_0/wr_nrd]
  connect_bd_net -net control_0_ctrl_wr_en_1 [get_bd_pins control_0/ctrl_wr_en_1] [get_bd_pins binary_cache_0/wr_en2]
  connect_bd_net -net control_0_ctrl_wr_en_2 [get_bd_pins control_0/ctrl_wr_en_2] [get_bd_pins int_ram_0/wr_en2]
  connect_bd_net -net control_0_ctrl_xor_Load_A_nBs [get_bd_pins control_0/ctrl_xor_Load_A_nBs] [get_bd_pins XOR_PE_0/load_A_nB]
  connect_bd_net -net control_0_ctrl_xor_in_valids [get_bd_pins control_0/ctrl_xor_in_valids] [get_bd_pins XOR_PE_0/in_valid]
  connect_bd_net -net control_0_dout1 [get_bd_pins control_0/dout1] [get_bd_pins stream_switch_0/data_in3]
  connect_bd_net -net control_0_rst [get_bd_pins control_0/rst] [get_bd_pins XOR_PE_0/rst] [get_bd_pins ROT_PE_0/rst] [get_bd_pins stream_switch_0/rst] [get_bd_pins stream_switch_0/s_axis_input_aresetn] [get_bd_pins stream_switch_0/m_axis_output_aresetn] [get_bd_pins binary_cache_0/rst] [get_bd_pins MAJ_PE_0/rst] [get_bd_pins PSUM_PE_0/rst] [get_bd_pins int_ram_0/rst]
  connect_bd_net -net icache_rd_Dout [get_bd_pins icache_rd/Dout] [get_bd_pins control_0/rd_en1]
  connect_bd_net -net icache_wr_Dout [get_bd_pins icache_wr/Dout] [get_bd_pins control_0/wr_en1]
  connect_bd_net -net input_reg0_1 [get_bd_ports input_reg0] [get_bd_pins control_0/input_reg0]
  connect_bd_net -net int_ram_0_dout1 [get_bd_pins int_ram_0/dout1] [get_bd_pins stream_switch_0/data_in2]
  connect_bd_net -net int_ram_0_dout2 [get_bd_pins int_ram_0/dout2] [get_bd_pins MAJ_PE_0/input]
  connect_bd_net -net intcache_wr1_Dout [get_bd_pins intcache_rd/Dout] [get_bd_pins int_ram_0/rd_en1]
  connect_bd_net -net intcache_wr_Dout [get_bd_pins intcache_wr/Dout] [get_bd_pins int_ram_0/wr_en1]
  connect_bd_net -net reset_1 [get_bd_ports reset] [get_bd_pins control_0/reset]
  connect_bd_net -net stream_switch_0_addr [get_bd_pins stream_switch_0/addr] [get_bd_pins binary_cache_0/addr1] [get_bd_pins xlslice_0/Din] [get_bd_pins xlslice_1/Din] [get_bd_pins control_0/addr1]
  connect_bd_net -net stream_switch_0_busy [get_bd_pins stream_switch_0/busy] [get_bd_pins control_0/ctrl_sw_busy]
  connect_bd_net -net stream_switch_0_data_out [get_bd_pins stream_switch_0/data_out] [get_bd_pins binary_cache_0/din1] [get_bd_pins int_ram_0/din1] [get_bd_pins control_0/din1]
  connect_bd_net -net stream_switch_0_wr_en [get_bd_pins stream_switch_0/wr_en] [get_bd_pins bcache_wr/Din] [get_bd_pins intcache_wr/Din] [get_bd_pins icache_wr/Din]
  connect_bd_net -net xlconcat_0_dout [get_bd_pins xlconcat_0/dout] [get_bd_pins bcache_In_MUX_0/inputs]
  connect_bd_net -net xlconstant_0_dout [get_bd_pins xlconstant_0/dout] [get_bd_pins xlconcat_0/In3]
  connect_bd_net -net xlconstant_1_dout [get_bd_pins xlconstant_1/dout] [get_bd_pins bcache_In_MUX_0/en]
  connect_bd_net -net xlslice_0_Dout [get_bd_pins xlslice_0/Dout] [get_bd_pins int_ram_0/addr1]
  connect_bd_net -net xlslice_1_Dout [get_bd_pins xlslice_1/Dout] [get_bd_pins int_ram_0/ram_sel]

  # Create address segments


  # Restore current instance
  current_bd_instance $oldCurInst

  validate_bd_design
  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


