// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_env-pkg.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Environment package: imports each UVC agent package and includes the env components.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
package axi_env_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  `include "axi_defines.sv"
  import axi_enum_pkg::*;
  
  import axi_master_agt_pkg::*;
  import axi_slave_agt_pkg::*;

  `include "axi_env-config.sv"
  //`include "axi_virtual-sequencer.sv"
  //`include "axi_base-virtual-seq.sv"
  //`include "axi_base-virtual-seqs.sv"
  `include "axi_sb.sv"
  `include "axi_env.sv"

endpackage : axi_env_pkg
