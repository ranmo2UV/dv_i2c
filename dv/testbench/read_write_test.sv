`ifndef _READ_WRITE_TEST
`define _READ_WRITE_TEST


class read_write_test extends base_test;

  i2c_read_seq first_seq;
  i2c_write_seq second_seq;
  `uvm_component_utils(read_write_test)

  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      first_seq = i2c_read_seq::type_id::create("my_seq", this);
      first_seq.start(env.my_agent.m_seqr);
      second_seq = i2c_write_seq::type_id::create("my_seq", this);
      second_seq.start(env.my_agent.m_seqr);
    phase.drop_objection(this);

  endtask

endclass : read_write_test


`endif