`ifndef _DUT_IF
`define _DUT_IF

interface dut_if();

  //outputs
  logic clk;		//chip clock
  logic reset_n;	//chip reset
  logic [7:0]reg_rd_data;
  logic [6:0]address;
  //inputs
  logic wr1rd0;
  logic reg_req;
  logic [7:0]reg_addr;
  logic [7:0]reg_wr_data;


  tri1 sclk;
  tri1 sdata;   //be aware with inout signals. It is an opendrain that must be driven by someone continiuously
  
  //internal variables to manage inout signals
  logic sda_drive;			//I2C interface. data
  logic scl_drive;			//I2C interface. clock
      
  logic sda_val; //Value driven by dut
  logic scl_val; //CLK driven by dut
  
  //glue logic
  assign sdata = sda_drive ? sda_val : 'z; //if sda_drive=1, dut drives sda 
  assign sclk = scl_drive ? scl_val : 'z; //if scl_drive=1, dut drives clk

endinterface

`endif // _DUT_IF
