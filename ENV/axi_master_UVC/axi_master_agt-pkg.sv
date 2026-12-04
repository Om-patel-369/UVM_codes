// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_agt-pkg.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Agent package for the axi_master UVC. The interface is compiled outside this package.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
package axi_master_agt_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axi_enum_pkg::*;
  

  `include "axi_defines.sv"
  `include "axi_master_seq-item.sv"
  `include "axi_master_agt-config.sv"
  `include "axi_master_sequencer.sv"
  `include "axi_master_driver.sv"
  `include "axi_master_base-seq.sv"
  `include "axi_master_rw_seq.sv"
  `include "axi_master_same_id_seq.sv"
  `include "axi_master_narrow_seq.sv"
  `include "axi_master_max_burst_seq.sv"
  `include "axi_master_4kb_cross_seq.sv"
  `include "axi_master_sparse_seq.sv"
  `include "axi_master_monitor.sv"
  `include "axi_master_coverage.sv"
  `include "axi_master_agt.sv"
  `include "axi_master_uvc.sv"

endpackage : axi_master_agt_pkg
