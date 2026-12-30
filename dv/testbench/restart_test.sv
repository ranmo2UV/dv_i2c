`ifndef _RANDOM_TEST
`define _RANDOM_TEST


class random_test extends base_test; 

  i2c_rand_dev_addr_seq my_seq; // CHANGE SEQ (OBSOLETE)
  `uvm_component_utils(random_test)

  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
      my_seq = i2c_rand_dev_addr_seq::type_id::create("my_seq", this);
      my_seq.start(env.my_agent.m_seqr);

    phase.drop_objection(this);

  endtask

endclass : random_test


`endif