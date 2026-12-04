// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_agt-pkg.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Agent package for the axi_slave UVC. The interface is compiled outside this package.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
package axi_slave_agt_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "axi_defines.sv"
  import axi_enum_pkg::*;
  
  `include "axi_slave_seq-item.sv"
  `include "axi_slave_agt-config.sv"
  `include "axi_slave_sequencer.sv"
  `include "axi_slave_driver.sv"
  `include "axi_slave_base-seq.sv"
  `include "axi_slave_monitor.sv"
  `include "axi_slave_coverage.sv"
  `include "axi_slave_agt.sv"
  `include "axi_slave_uvc.sv"

endpackage : axi_slave_agt_pkg
