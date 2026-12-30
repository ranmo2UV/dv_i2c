`ifndef _BASE_TEST
`define _BASE_TEST
`include "environment.sv"

class base_test extends uvm_test;
  
  environment env;
  i2c_basic_seq my_seq;
  `uvm_component_utils(base_test)
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    env = environment::type_id::create("env", this);

  endfunction
  
  //space for useful function
task wait_unreset();
  begin
    @(posedge env.dut_vif.reset_n);
  end
endtask

endclass



`endif