// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_env-config.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Environment configuration containing sub-agent configs and top-level knobs.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_ENV_CONFIG_SV
`define AXI_ENV_CONFIG_SV

class axi_env_config extends uvm_object; 
  `uvm_object_utils(axi_env_config)

  axi_master_agt_config axi_master_cfg;
  axi_slave_agt_config axi_slave_cfg;

 // bit has_scoreboard = 0;
 // bit has_ref_model  = 0;

  function new(string name = "axi_env_config");
    super.new(name);
  endfunction : new

endclass : axi_env_config

`endif // AXI_ENV_CONFIG_SV
