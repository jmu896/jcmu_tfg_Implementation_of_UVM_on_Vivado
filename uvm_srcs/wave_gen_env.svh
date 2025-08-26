`ifndef WAVE_GEN_ENV
`define WAVE_GEN_ENV

class wave_gen_environment extends uvm_env;
 
  //////////////////////////////////////////////////////////////////////////////
  //Declaration components
  //////////////////////////////////////////////////////////////////////////////
  wave_gen_in_agent wave_gen_in_agnt;
  wave_gen_out_agent wave_gen_out_agnt;
    wave_gen_clk_agent wave_gen_clk_agnt;
  wave_gen_scoreboard  sb;
  wave_gen_coverage#(wave_gen_ref_model_transaction) coverage;  
  
   
  //////////////////////////////////////////////////////////////////////////////
  //Declaration of component utils to register with factory
  //////////////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_environment)
     
  //////////////////////////////////////////////////////////////////////////////
  // Method name : new 
  // Description : constructor
  //////////////////////////////////////////////////////////////////////////////
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  //////////////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Description : constructor
  //////////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
	wave_gen_out_agnt = wave_gen_out_agent::type_id::create("wave_gen_out_agent", this);
	wave_gen_in_agnt = wave_gen_in_agent::type_id::create("wave_gen_in_agent", this);
    coverage = wave_gen_coverage#(wave_gen_ref_model_transaction)::type_id::create("coverage", this);
    sb = wave_gen_scoreboard::type_id::create("sb", this);
    wave_gen_clk_agnt = wave_gen_clk_agent::type_id::create("wave_gen_clk_agent",this);
  
  endfunction : build_phase
  //////////////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Description : constructor
  //////////////////////////////////////////////////////////////////////////////
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase); 
    wave_gen_in_agnt.monitor.mon2sb_port.connect(sb.input_port); 	         // mon_in->scoreboard conexiones para analisis 
    wave_gen_out_agnt.monitor.mon2sb_port.connect(sb.output_port);      // mon_out->scoreboard
    sb.sb2cov_port.connect(coverage.analysis_export);               // ref_model -> coverage
  endfunction : connect_phase

endclass : wave_gen_environment

`endif
