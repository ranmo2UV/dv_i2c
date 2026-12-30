`ifndef _WRITE_TEST
`define _WRITE_TEST


class write_test extends base_test;

  i2c_write_seq my_seq;
  `uvm_component_utils(write_test)
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      my_seq = i2c_write_seq::type_id::create("my_seq", this);
      my_seq.start(env.my_agent.m_seqr);

    phase.drop_objection(this);

  endtask

endclass : write_test

`endif