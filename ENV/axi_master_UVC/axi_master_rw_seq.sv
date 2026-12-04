// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_read_after_write_seq.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base sequence skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_rw_SEQ_SV
`define AXI_MASTER_rw_SEQ_SV

class axi_master_rw_seq extends axi_master_base_seq;

  `uvm_object_utils(axi_master_rw_seq)
  `uvm_declare_p_sequencer(axi_master_sequencer)


  function new(string name = "axi_master_read_after_write_seq");
    super.new(name);
  endfunction

  // Sequence Body

  virtual task body();
    axi_master_seq_item item,got_item;
//fork //remove
    repeat (`num_of_txn) begin // WRITE
      `uvm_create(item)

      if (!item.randomize() with {w_r_bit==WRITE; awaddr == 'h201; awlen==0; awsize==0; awburst==INCR; axi_version == p_sequencer.cfg.axi_version;}) //in POST RAND-SET WSTRB 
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
//join //remove

//fork //remove
     repeat (`num_of_txn) begin // READ
      `uvm_create(item)

      if (!item.randomize() with {w_r_bit==READ; araddr == 'h201; arlen==0; arsize==1; arburst==INCR; axi_version == p_sequencer.cfg.axi_version;})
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
//join //remove
  endtask

endclass

`endif // AXI_MASTER_rw_SEQ_SV
