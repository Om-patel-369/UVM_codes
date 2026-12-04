// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_test-pkg.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Test package: imports env and agent packages, includes base and derived tests.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
package axi_test_pkg;

  import uvm_pkg::*;
//  import axi_enum_pkg::*;
  
  `include "uvm_macros.svh"
  `include "axi_defines.sv"

  import axi_enum_pkg::*;
  import axi_master_agt_pkg::*;
  import axi_slave_agt_pkg::*;
  import axi_env_pkg::*;

  // Base test
  `include "axi_base-test.sv"
 
  // Derived test cases
   `include "axi_read_after_write_test.sv"
   `include "axi_b2b_same_id_test.sv"
   `include "axi_narrow_txn_test.sv"
   `include "axi_max_burst_test.sv"
   `include "axi_4kb_cross_test.sv"
   `include "axi_sparse_test.sv"
 

endpackage : axi_test_pkg
