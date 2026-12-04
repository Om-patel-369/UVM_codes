// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_base-seq.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base sequence skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_BASE_SEQ_SV
`define AXI_MASTER_BASE_SEQ_SV

class axi_master_base_seq extends uvm_sequence #(axi_master_seq_item);

  `uvm_object_utils(axi_master_base_seq)
  `uvm_declare_p_sequencer(axi_master_sequencer)

  int unsigned num_items = 2;
  int unsigned txn_resp_counter =0;
  axi_master_agt_config cfg;


  function new(string name = "axi_master_base_seq");
    super.new(name);
  endfunction : new

  // ---------------------------------------------------------------------------
  // Sequence Body Task
  // ---------------------------------------------------------------------------


  virtual task body();
    axi_master_seq_item item,got_item;

    repeat (`num_of_txn) begin // or can use num_items variable
      `uvm_create(item)

      if (!item.randomize() with {axi_version == p_sequencer.cfg.axi_version;})
        `uvm_fatal("RNDFAIL", "Randomization failed in axi_master_base_seq")
        else
          item.print_strb_calc();
      
      `uvm_send(item)
    end

   if(p_sequencer.cfg.pipeline_enabled)begin //response only required for pipeline, non pipeline has item_done approach
    repeat (`num_of_txn) begin // or can use num_items variable
      get_response(got_item);
      txn_resp_counter++;
      `uvm_info("BASE_SEQ", $sformatf("**********  Got [%0d] response item from driver  *************",txn_resp_counter),UVM_NONE)
    end
   end

  endtask : body

endclass : axi_master_base_seq

`endif // AXI_MASTER_BASE_SEQ_SV
