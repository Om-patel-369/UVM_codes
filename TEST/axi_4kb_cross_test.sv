// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_4kb_cross_test.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base test: builds configs, fetches virtual interfaces, and runs default virtual sequence.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_4kb_TEST_SV
`define AXI_4kb_TEST_SV


class axi_4kb_cross_test extends axi_base_test;
 `uvm_component_utils(axi_4kb_cross_test)

 axi_master_4kb_cross_seq seq;//change seq

  function new(string name = "axi_4kb_cross_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // UVM Build Phase
    function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    endfunction


  // Configuration Hook ,change here any configs if req.
  function void configure_test();
//  env_cfg.axi_master_cfg.pipeline_enabled =1;
//  env_cfg.axi_slave_cfg.pipeline_enabled  = 1;

  endfunction : configure_test

  // UVM Run Phase
   virtual task run_phase(uvm_phase phase);

    phase.phase_done.set_drain_time(this,30ns);
    phase.raise_objection(this);
    seq = axi_master_4kb_cross_seq::type_id::create("4kb_cross_seq");

     for(int i =0 ; i<env_cfg.axi_master_cfg.num_of_mas_agents ; i++)begin //to run 1 seq on all agents
       `uvm_info("BASE_TEST","seq starting on seqr",UVM_NONE)  
        seq.start(env.axi_master_uvc_h.agt[i].sqr);
     end

    `uvm_info("BASE_TEST"," >>>>>>>>>>>>>>  ST0PPING SIMULATION  <<<<<<<<<<<<",UVM_NONE)
    phase.drop_objection(this);
    
  endtask
endclass

`endif 
