// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_base-test.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base test: builds configs, fetches virtual interfaces, and runs default virtual sequence.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_BASE_TEST_SV
`define AXI_BASE_TEST_SV


class axi_base_test extends uvm_test;
  `uvm_component_utils(axi_base_test)

  axi_env        env;
  axi_env_config env_cfg;
  axi_master_base_seq seq;
  

  function new(string name = "axi_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Build Phase
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env_cfg = axi_env_config::type_id::create("env_cfg");

    // axi_master configuration
    env_cfg.axi_master_cfg = axi_master_agt_config::type_id::create("axi_master_cfg");
    void'(uvm_config_db#(int)::get(this,"","num_of_agents",env_cfg.axi_master_cfg.num_of_mas_agents));

    env_cfg.axi_master_cfg.is_active       = UVM_ACTIVE;
    env_cfg.axi_master_cfg.enable_coverage = 0;
    env_cfg.axi_master_cfg.axi_version = `AXI_MODE;

   for(int i=0 ; i< env_cfg.axi_master_cfg.num_of_mas_agents ; i++)begin
    if (!uvm_config_db#(virtual axi_master_if)::get(this, "",$sformatf("axi_master_vif[%0d]",i), env_cfg.axi_master_cfg.vif))
      `uvm_fatal("NOVIF", "virtual interface 'axi_master_vif' not found in config_db (set it in axi_tb_top)")
    end

    // axi_slave configuration
    env_cfg.axi_slave_cfg = axi_slave_agt_config::type_id::create("axi_slave_cfg");
    void'(uvm_config_db#(int)::get(this,"","num_of_agents",env_cfg.axi_slave_cfg.num_of_slv_agents));

    env_cfg.axi_slave_cfg.is_active       = UVM_ACTIVE;
    env_cfg.axi_slave_cfg.enable_coverage = 0;
    env_cfg.axi_slave_cfg.axi_version = `AXI_MODE;

    for(int i=0 ; i< env_cfg.axi_slave_cfg.num_of_slv_agents; i++)begin
    if (!uvm_config_db#(virtual axi_slave_if)::get(this, "",$sformatf("axi_slave_vif[%0d]",i), env_cfg.axi_slave_cfg.vif))
      `uvm_fatal("NOVIF", "virtual interface 'axi_slave_vif' not found in config_db (set it in axi_tb_top)")
    end

    configure_test();   // Hook: derived tests customize config here

    uvm_config_db#(axi_env_config)::set(this, "env", "cfg", env_cfg);
    env = axi_env::type_id::create("env", this);
  endfunction : build_phase

  // ---------------------------------------------------------------------------
  // Configuration Hook
  // ---------------------------------------------------------------------------
  virtual function void configure_test();
// env_cfg.axi_master_cfg.num_of_mas_agents=2;  //-------------------------change here
 //env_cfg.axi_slave_cfg.num_of_slv_agents=2;   //--------------------------change here
env_cfg.axi_master_cfg.pipeline_enabled = 1;
env_cfg.axi_slave_cfg.pipeline_enabled = 1;
// env_cfg.axi_master_cfg.num_of_mas_agents=`MASTER_AGENTS;  //-------------------------change here
 //env_cfg.axi_slave_cfg.num_of_slv_agents=`SLAVE_AGENTS;   //--------------------------change here
  endfunction : configure_test

  // ---------------------------------------------------------------------------
  // UVM Elaboration Phase
  // ---------------------------------------------------------------------------
  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction : end_of_elaboration_phase

  // ---------------------------------------------------------------------------
  // UVM Run Phase
  // ---------------------------------------------------------------------------
  virtual task run_phase(uvm_phase phase);

    phase.phase_done.set_drain_time(this,30ns);
    phase.raise_objection(this);
    seq = axi_master_base_seq::type_id::create("master_base_seq");

   for(int i =0 ; i<env_cfg.axi_master_cfg.num_of_mas_agents ; i++)begin
       `uvm_info("BASE_TEST","seq starting on seqr",UVM_NONE)
        seq.start(env.axi_master_uvc_h.agt[i].sqr);
//        #1000;
        end
//        #1000;
`uvm_info("BASE_TEST"," >>>>>>>>>>>>>>  ST0PPING SIMULATION  <<<<<<<<<<<<",UVM_NONE)
    phase.drop_objection(this);
  endtask : run_phase
endclass : axi_base_test

`endif // AXI_BASE_TEST_SV
