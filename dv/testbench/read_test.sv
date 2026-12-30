`ifndef _READ_TEST
`define _READ_TEST


class read_test extends base_test;

  i2c_read_seq my_seq;
  `uvm_component_utils(read_test)

  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      my_seq = i2c_read_seq::type_id::create("my_seq", this);
      my_seq.start(env.my_agent.m_seqr);

    phase.drop_objection(this);

  endtask

endclass : read_test


`endif