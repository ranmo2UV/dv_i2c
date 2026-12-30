`ifndef _FREQ_TEST
`define _FREQ_TEST

class freq_test extends base_test;

  i2c_allrandom_seq my_seq;
  `uvm_component_utils(freq_test)
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      my_seq = i2c_allrandom_seq::type_id::create("my_seq", this);
      my_seq.start(env.my_agent.m_seqr);

    phase.drop_objection(this);

  endtask

endclass : freq_test

`endif