`ifndef WAVE_GEN_OUT_INTERFACE
`define WAVE_GEN_OUT_INTERFACE

interface wave_gen_out_interface(input logic clk);
  
  logic [15:0] o_tdataI;
  logic [15:0] o_tdataQ;
  logic o_tvalid;
  logic system_ready;
  
  
    ////////////////////////////////////////////////////////////////////////////
  // clocking block and modport declaration for driver 
  ////////////////////////////////////////////////////////////////////////////
  // Si no hay o_tready no hace falta driver
  /*
  clocking dr_cb@(posedge clk) ;
 
    input 	o_tdataI;
    input 	o_tdataQ;
	input 	o_tvalid;
	output 	o_tready;
	 
 
  endclocking
  
  modport DRV (clocking dr_cb,input clk) ;
*/
  ////////////////////////////////////////////////////////////////////////////
  // clocking block and modport declaration for monitor 
  ////////////////////////////////////////////////////////////////////////////
  clocking rc_cb@(negedge clk) ;
    input 	o_tdataI;
    input 	o_tdataQ;
	input 	o_tvalid;
    input   system_ready;

  endclocking
  
  modport RCV (clocking rc_cb,input clk);
  
  
endinterface
`endif