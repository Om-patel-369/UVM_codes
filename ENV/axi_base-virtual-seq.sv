// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_base-virtual-seq.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Base virtual sequence declaring p_sequencer reference to axi_virtual_sequencer.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_BASE_VIRTUAL_SEQ_SV
`define AXI_BASE_VIRTUAL_SEQ_SV

class axi_base_virtual_seq extends uvm_sequence;

  // ---------------------------------------------------------------------------
  // UVM Factory Registration & Sequencer Association
  // ---------------------------------------------------------------------------
  `uvm_object_utils(axi_base_virtual_seq)
  `uvm_declare_p_sequencer(axi_virtual_sequencer)

  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------
  function new(string name = "axi_base_virtual_seq");
    super.new(name);
  endfunction : new

  // ---------------------------------------------------------------------------
  // Sequence Body Task
  // ---------------------------------------------------------------------------
  virtual task body();
    `uvm_info(get_type_name(), "Base virtual sequence: override body() in derived classes", UVM_LOW)
  endtask : body

endclass : axi_base_virtual_seq

`endif // AXI_BASE_VIRTUAL_SEQ_SV
