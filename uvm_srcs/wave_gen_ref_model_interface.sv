`ifndef WAVE_GEN_REF_MODEL_INTERFACE
`define WAVE_GEN_REF_MODEL_INTERFACE
interface wave_gen_ref_model_interface(input logic clk);

    logic signed [15:0] o_tdataI;
    logic signed [15:0] o_tdataQ;
    logic o_tvalid;
    logic system_ready;
    
    logic [63:0] o_phase; // dato para analisis posterior
    
    
    logic reset;
    logic sClk;
    logic [63:0] vita_time;
    logic [63:0] vita_time_trigger;
    logic [31:0] len_PRI;
    logic [31:0] duration_wave;
    logic [2:0]  type_wave;
    logic sRun;
    logic [31:0] f_signal;
    logic [31:0] f_sample;
    logic [31:0] bandwidth;
    logic [31:0] t_ramp;
    logic [7:0] gain_percent;
    
  clocking dr_sb@(posedge clk) ;
  
        input  o_tdataI;
        input  o_tdataQ;
        input o_tvalid;
        input o_phase;
        input system_ready;
        
        output reset;
        output sClk;
        output vita_time;
        output vita_time_trigger;
        output len_PRI;
        output duration_wave;
        output type_wave;
        output sRun;
        output f_signal;
        output f_sample;
        output bandwidth;
        output t_ramp;
        output gain_percent;
    endclocking
    
    modport DRV (clocking dr_sb);
  clocking rc_sb@(negedge clk);
 
    input 	o_tdataI;
    input 	o_tdataQ;
	input 	o_tvalid;
	input system_ready;
	
	input   o_phase;
    
    input   reset;
    input   sClk;
    input   vita_time;
    input   vita_time_trigger;
    input   len_PRI;
    input   duration_wave;
    input   type_wave;
    input   sRun;
    input   f_signal;
    input   f_sample;
    input   bandwidth;
    input   t_ramp;
    input gain_percent;
 
  endclocking
 
  modport RCV (clocking rc_sb) ;
  
endinterface
`endif