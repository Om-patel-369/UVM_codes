// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_agt-config.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Configuration object for the axi_master agent (vif, active/passive, knobs).
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_AGT_CONFIG_SV
`define AXI_MASTER_AGT_CONFIG_SV

class axi_master_agt_config extends uvm_object;

  `uvm_object_utils(axi_master_agt_config)

  virtual axi_master_if vif;
  axi_version_e axi_version = AXI_4;
  uvm_active_passive_enum  is_active       = UVM_ACTIVE;
  bit                      enable_coverage = 0;
  bit assertion_enabled = 1'b0;
  bit drive_delays_enabled = 1'b0;
  bit pipeline_enabled = 1'b1;
  int unsigned max_pipelined_txn = 0;
  int unsigned num_of_mas_agents = 1;



  function new(string name = "axi_master_agt_config");
    super.new(name);
  endfunction : new

endclass : axi_master_agt_config

`endif // AXI_MASTER_AGT_CONFIG_SV
