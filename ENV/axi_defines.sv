// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_defines.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Global macro and width definitions.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_DEFINES_SV
`define AXI_DEFINES_SV

`define ADDR_WIDTH 32
`define DATA_WIDTH 32
`define ID_WIDTH   4
`define STRB_WIDTH `DATA_WIDTH/8
`define MASTER_AGENTS 2
`define SLAVE_AGENTS 2
`define num_of_txn 1   
`define WR_RATIO 50  //constraint weight for write
`define RD_RATIO 50  //constraint weight for write
`define AXI_MODE AXI_4 //axi version applies to master+slave+base_test
//shifted it to another enum only package

/*typedef enum bit [1:0] {FIXED,INCR,WRAP}burst_t;
typedef enum bit [1:0] {OKAY,EXOKAY,SLVERR,DECERR}resp_t;
typedef enum bit [2:0] {
    S_1BYTE   = 3'b000,
    S_2BYTE   = 3'b001,
    S_4BYTE   = 3'b010,
    S_8BYTE   = 3'b011,
    S_16BYTE  = 3'b100,
    S_32BYTE  = 3'b101,
    S_64BYTE  = 3'b110,
    S_128BYTE = 3'b111
  }size_t;

typedef enum bit{
  AXI_3,
  AXI_4
} axi_version_e;

typedef enum bit {READ,WRITE}txn_t;*/

`endif // AXI_DEFINES_SV
