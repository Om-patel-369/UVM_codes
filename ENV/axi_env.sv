// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_env.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Top environment class encapsulating sub-UVCs, virtual sequencer, ref-model, and scoreboard.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_ENV_SV
`define AXI_ENV_SV

class axi_env extends uvm_env;
  `uvm_component_utils(axi_env)

  axi_env_config cfg;
  axi_sb sb;
  //axi_virtual_sequencer      vseqr;

  // Sub-UVC instances
  axi_master_uvc axi_master_uvc_h;
  axi_slave_uvc axi_slave_uvc_h;

  function new(string name = "axi_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

   // UVM Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(axi_env_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_env_config not found in config_db")
    end

    //for master
    axi_master_uvc_h = axi_master_uvc::type_id::create("axi_master_uvc_h", this);
    uvm_config_db#(axi_master_agt_config)::set(this, "axi_master_uvc_h*", "cfg", cfg.axi_master_cfg);

    //for slave
    uvm_config_db#(axi_slave_agt_config)::set(this, "axi_slave_uvc_h*", "cfg", cfg.axi_slave_cfg);
    axi_slave_uvc_h = axi_slave_uvc::type_id::create("axi_slave_uvc_h", this);

   sb = axi_sb::type_id::create("axi_scoreboard", this);

  //  vseqr = axi_virtual_sequencer::type_id::create("vseqr", this);

  endfunction : build_phase

  // UVM Connect Phase
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    foreach(cfg.axi_slave_cfg.num_of_slv_agents[i])
    axi_slave_uvc_h.agt[i].mon.ap_for_sb.connect(sb.a_imp);
/*
     //for master
    if (cfg.axi_master_cfg.is_active == UVM_ACTIVE) begin
      axi_master_uvc_h.agt.axi_master_sqr = axi_master_uvc_h.agt.sqr;
    end
    //for slave
    if (cfg.axi_slave_cfg.is_active == UVM_ACTIVE) begin
      axi_slave_uvc_h.axi_slave_sqr = axi_slave_uvc_h.agt.sqr;
    end
*/
  endfunction : connect_phase
endclass : axi_env

`endif // AXI_ENV_SV
