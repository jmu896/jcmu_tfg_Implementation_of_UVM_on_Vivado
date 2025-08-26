`ifndef WAVE_GEN_BASIC_TEST 
`define WAVE_GEN_BASIC_TEST

class wave_gen_basic_test extends uvm_test;
    // PLANTILLA DE TEST, NO SE USA DIRECTAMENTE, ESTÁ PENSADO PARA EXTENDERLO A TESTS
  ////////////////////////////////////////////////////////////////////
  //declaring component utils for the basic test-case 
  ////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_basic_test)
 
    wave_gen_environment    env;
    wave_gen_in_seq_customRandTest#("cfg_t") seq_in;   
  //  wave_gen_out_basic_seq  seqout;     
     wave_gen_clk_seq#("cfg_t") clk_seq;
  ////////////////////////////////////////////////////////////////////
  // Method name : new
  // Decription: Constructor 
  ////////////////////////////////////////////////////////////////////
  function new(string name = "wave_gen_basic_test",uvm_component parent=null);
    super.new(name,parent);
  endfunction : new
  ////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Decription: Construct the components and objects 
  ////////////////////////////////////////////////////////////////////
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
 
    env = wave_gen_environment::type_id::create("env", this);
    clk_seq = wave_gen_clk_seq#("cfg_t")::type_id::create("clk_seq");
    // las seq no se crean aquí, se crean en cada test
    /*
    if (!uvm_config_db#(uvm_sequence_base)::get(this, "", "seqout", seqout)) begin
      `uvm_fatal("NO_SEQ_OUT", "No sequence configured via uvm_config_db")
    end
    */
    if (!uvm_config_db#(uvm_sequence_base)::get(this, "", "seq_in", seq_in)) begin // Se configura como uvm_sequence_base para flexibilixar el uso del basic test
      `uvm_fatal("NO_SEQ_IN", "No sequence configured via uvm_config_db")
    end
    
  endfunction : build_phase
  ////////////////////////////////////////////////////////////////////
  // Method name : run_phase 
  // Decription: Trigger the sequences to run 
  ////////////////////////////////////////////////////////////////////

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    fork 
        clk_seq.start(env.wave_gen_clk_agnt.sequencer);
        seq_in.start(env.wave_gen_in_agnt.sequencer); // Para utilizar una seq en otro agente bastaría con añadirla dentro de un fork-join junto a esta linea 
    join
    phase.drop_objection(this);
  endtask : run_phase


endclass : wave_gen_basic_test

`endif

