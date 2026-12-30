import uvm_pkg::*;
`include "uvm_macros.svh"

`include "dut_if.sv"
`include "transaction_i2c.sv"
`include "seq_i2c.sv"
`include "driver_i2c.sv"
`include "monitor_i2c.sv"
`include "agent_i2c.sv"
`include "environment.sv"
`include "base_test.sv"
`include "read_test.sv"
`include "write_test.sv"
`include "freq_test.sv"
`include "read_write_test.sv"
//… other includes


module top;
  dut_if dut_if();
  i2c_slave dut( //in case of system-level verification
  .SDA(dut_if.sdata), //complete interface connections
  .SCL(dut_if.sclk),
  .rst_n(dut_if.reset_n),
  .address(dut_if.address),
  .reg_rd_data(dut_if.reg_rd_data),
  .reg_addr(dut_if.reg_addr),
  .wr1rd0(dut_if.wr1rd0),
  .reg_wr_data(dut_if.reg_wr_data),
  .reg_req(dut_if.reg_req)
  );

  // other instances???
  //clock/reset management???
  initial begin

    //database???
    $dumpfile("dump.vcd"); //save waves
    $dumpvars;
    $shm_open("waves.shm");
    $shm_probe("ASM");
    uvm_config_db#(virtual dut_if)::set(null, "*", "dut_if", dut_if);
    run_test(); //UVM entry point
  end

endmodule : top