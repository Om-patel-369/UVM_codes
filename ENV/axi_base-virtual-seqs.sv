// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_base-virtual-seqs.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Derived scenario virtual sequences.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_BASE_VIRTUAL_SEQS_SV
`define AXI_BASE_VIRTUAL_SEQS_SV

class axi_sanity_vseq extends axi_base_virtual_seq;

  // ---------------------------------------------------------------------------
  // UVM Factory Registration
  // ---------------------------------------------------------------------------
  `uvm_object_utils(axi_sanity_vseq)

  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------
  function new(string name = "axi_sanity_vseq");
    super.new(name);
  endfunction : new

  // ---------------------------------------------------------------------------
  // Sequence Body Task
  // ---------------------------------------------------------------------------
  virtual task body();
    `uvm_info(get_type_name(), "Executing virtual sequence: Virtual sequence sanity", UVM_LOW)

    // USER_CODE_BEGIN sanity_body
    // TODO: Coordinate sub-sequences on p_sequencer handles (e.g. p_sequencer.<uvc>_sqr)
    // USER_CODE_END sanity_body
  endtask : body

endclass : axi_sanity_vseq

// USER_CODE_BEGIN extra_vseqs
// USER_CODE_END extra_vseqs

`endif // AXI_BASE_VIRTUAL_SEQS_SV
