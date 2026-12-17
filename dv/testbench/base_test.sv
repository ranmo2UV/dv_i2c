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

class random_test extends base_test;

  i2c_random_dev_addr_seq my_seq;
  `uvm_component_utils(random_test)

  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      my_seq = seq_i2c::type_id::create("my_seq", this);
      my_seq.start(env.i2c_agent.m_seqr);

    phase.drop_objection(this);

  endtask

endclass : random_test


