class async_fifo_transaction #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_sequence_item;
    rand txn_type_e             txn_type;
    rand logic [DATA_WIDTH-1:0] wr_data;
    rand int unsigned           wr_idle_cycles;
    rand int unsigned           rd_idle_cycles;
    logic [DATA_WIDTH-1:0] rd_data;
    logic                  wfull;
    logic                  rempty;
    logic                  walmost_full;
    logic                  ralmost_empty;
    logic                  overflow_error;
    logic                  underflow_error;
    longint unsigned       wr_time;
    longint unsigned       rd_time;
    constraint c_type {
      txn_type dist {
        FIFO_WRITE    := 45,
        FIFO_READ     := 45,
        FIFO_WR_RESET := 5,
        FIFO_RD_RESET := 5
      };
    }
    constraint c_wr_idle { wr_idle_cycles dist {0:=60,[1:3]:=30,[4:10]:=10}; }
    constraint c_rd_idle { rd_idle_cycles dist {0:=60,[1:3]:=30,[4:10]:=10}; }
    constraint c_data    { wr_data inside {[0:{DATA_WIDTH{1'b1}}]}; }
    function new(string name = "async_fifo_transaction");
      super.new(name);
      rd_data=0; wfull=0; rempty=1; walmost_full=0;
      ralmost_empty=1; overflow_error=0; underflow_error=0;
      wr_time=0; rd_time=0;
    endfunction
    `uvm_object_param_utils_begin(async_fifo_transaction #(DATA_WIDTH, FIFO_DEPTH))
      `uvm_field_enum(txn_type_e, txn_type,        UVM_ALL_ON)
      `uvm_field_int (wr_data,                      UVM_ALL_ON)
      `uvm_field_int (rd_data,                      UVM_ALL_ON)
      `uvm_field_int (wr_idle_cycles,               UVM_ALL_ON|UVM_DEC)
      `uvm_field_int (rd_idle_cycles,               UVM_ALL_ON|UVM_DEC)
      `uvm_field_int (wfull,                        UVM_ALL_ON)
      `uvm_field_int (rempty,                       UVM_ALL_ON)
      `uvm_field_int (walmost_full,                 UVM_ALL_ON)
      `uvm_field_int (ralmost_empty,                UVM_ALL_ON)
      `uvm_field_int (overflow_error,               UVM_ALL_ON)
      `uvm_field_int (underflow_error,              UVM_ALL_ON)
      `uvm_field_int (wr_time,                      UVM_ALL_ON|UVM_DEC)
      `uvm_field_int (rd_time,                      UVM_ALL_ON|UVM_DEC)
    `uvm_object_utils_end
    function bit is_write();  return (txn_type == FIFO_WRITE);    endfunction
    function bit is_read();   return (txn_type == FIFO_READ);     endfunction
    function bit is_wr_rst(); return (txn_type == FIFO_WR_RESET); endfunction
    function bit is_rd_rst(); return (txn_type == FIFO_RD_RESET); endfunction
  endclass : async_fifo_transaction
