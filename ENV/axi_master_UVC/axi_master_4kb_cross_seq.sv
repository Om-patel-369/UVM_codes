// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_4kb_cross_seq.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base sequence skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_4kb_SEQ_SV
`define AXI_MASTER_4kb_SEQ_SV

class axi_master_4kb_cross_seq extends axi_master_base_seq;

  `uvm_object_utils(axi_master_4kb_cross_seq)
  `uvm_declare_p_sequencer(axi_master_sequencer)


  function new(string name = "axi_master_4kb_cross_seq");
    super.new(name);
  endfunction

  // Sequence Body

  virtual task body();
    axi_master_seq_item item,got_item;

    repeat (`num_of_txn) begin // WRITE
      `uvm_create(item)

      if (!item.randomize() with {w_r_bit==WRITE; awaddr==4084 ;awsize==2 ; awlen==3; awburst==INCR; axi_version == p_sequencer.cfg.axi_version;}) 
        `uvm_fatal("---> 4KB-CROSS-RNDFAIL <---", " SUCCESS: Randomization failed in axi_master_4kb_cross_burst_seq :: 4kb boundary crossing")
        else
          item.print_strb_calc();
      
      `uvm_send(item)
    end

   if(p_sequencer.cfg.pipeline_enabled)begin //response only required for pipeline, non pipeline has item_done approach
    repeat (`num_of_txn) begin // or can use num_items variable
      get_response(got_item);
      txn_resp_counter++;
      `uvm_info("4kb_SEQ", $sformatf("**********  Got [%0d] response item from driver  *************",txn_resp_counter),UVM_NONE)
    end
   end

  endtask

endclass

`endif 
