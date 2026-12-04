// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_base-seq.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base sequence skeleton for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_BASE_SEQ_SV
`define AXI_SLAVE_BASE_SEQ_SV

class axi_slave_base_seq extends uvm_sequence #(axi_slave_seq_item);

  `uvm_object_utils(axi_slave_base_seq)
//  `uvm_declare_p_sequencer(axi_slave_sequencer)

  int unsigned num_items = 5;

  function new(string name = "axi_slave_base_seq");
    super.new(name);
  endfunction : new

  virtual task body();
    axi_slave_seq_item item;

    repeat (`num_of_txn) begin //also you can use num_items variable
      `uvm_create(item)
      if (!item.randomize()) begin
        `uvm_fatal("SLV_BASE_SEQ", "Randomization failed in axi_slave_base_seq")
      end
      `uvm_send(item)
    end
  endtask : body
endclass : axi_slave_base_seq

`endif // AXI_SLAVE_BASE_SEQ_SV
