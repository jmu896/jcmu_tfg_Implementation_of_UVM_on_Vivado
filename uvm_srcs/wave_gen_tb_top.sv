`timescale 1ns/1ps 
`ifndef WAVE_GEN_TB_TOP
`define WAVE_GEN_TB_TOP
 `include "uvm_macros.svh"
 `include "wave_gen_defines.svh"
 `include "wave_gen_in_interface.sv"
 `include "wave_gen_out_interface.sv"
 `include "wave_gen_ref_model_interface.sv"
 `include "wave_gen_clk_interface.sv"
import uvm_pkg::*;

module wave_gen_tb_top;
  import wave_gen_test_list::*;


   logic inner_clk;

  //////////////////////////////////////////////////////////////////////////////
  //creatinng instance of interface, inorder to connect DUT and testcase
  //////////////////////////////////////////////////////////////////////////////  
  wave_gen_clk_interface  wave_gen_clk_intf();
  assign inner_clk = wave_gen_clk_intf.clk;
  wave_gen_out_interface wave_gen_out_intf(inner_clk);
  wave_gen_in_interface wave_gen_in_intf(inner_clk);
  wave_gen_ref_model_interface wave_gen_ref_model_intf(inner_clk);
  
  //////////////////////////////////////////////////////////////////////////////
  /*********************wave generator DUT Instantation **********************************/
  //////////////////////////////////////////////////////////////////////////////
top_level realMod(
              .dac_i(wave_gen_out_intf.o_tdataI),
              .dac_q(wave_gen_out_intf.o_tdataQ),
			  .valid_out(wave_gen_out_intf.o_tvalid),	 
			  .reset(wave_gen_in_intf.reset),
			  .clk(wave_gen_in_intf.sClk), 
			  .vita_time(wave_gen_in_intf.vita_time),
			  .vita_trigger_time(wave_gen_in_intf.vita_time_trigger),
			  .len_PRI(wave_gen_in_intf.len_PRI),
			  .duration_wave(wave_gen_in_intf.duration_wave),
			  .type_wave(wave_gen_in_intf.type_wave),
			  .run_stop_ext(wave_gen_in_intf.sRun),
			  .freq_tone(wave_gen_in_intf.f_signal),
			  .Fs(wave_gen_in_intf.f_sample),
			  .bandwidth(wave_gen_in_intf.bandwidth),
			  .ramp_period(wave_gen_in_intf.t_ramp),
			  .dac_ready(1'b1),
			  .system_ready(wave_gen_out_intf.system_ready),
			  .gain_percent(wave_gen_in_intf.gain_percent)
);
     
refModel wave_gen_ref_model(
              .o_tdataI(wave_gen_ref_model_intf.o_tdataI),
              .o_tdataQ(wave_gen_ref_model_intf.o_tdataQ),
			  .o_tvalid(wave_gen_ref_model_intf.o_tvalid),
			  .o_phase(wave_gen_ref_model_intf.o_phase), // salida ficticia para recogida de datos en SB
              .reset(wave_gen_ref_model_intf.reset),
			  .sClk(wave_gen_ref_model_intf.sClk), 
			  .vita_time(wave_gen_ref_model_intf.vita_time),
			  .vita_time_trigger(wave_gen_ref_model_intf.vita_time_trigger),
			  .len_PRI(wave_gen_ref_model_intf.len_PRI),
			  .duration_wave(wave_gen_ref_model_intf.duration_wave),
			  .type_wave(wave_gen_ref_model_intf.type_wave),
			  .sRun(wave_gen_ref_model_intf.sRun),
			  .f_signal(wave_gen_ref_model_intf.f_signal),
			  .f_sample(wave_gen_ref_model_intf.f_sample),
			  .bandwidth(wave_gen_ref_model_intf.bandwidth),
			  .t_ramp(wave_gen_ref_model_intf.t_ramp),
              .system_ready(wave_gen_ref_model_intf.system_ready),
			  .gain_percent(wave_gen_ref_model_intf.gain_percent)
);  
  //////////////////////////////////////////////////////////////////////////////
  /*********************starting the execution uvm phases**********************/
  //////////////////////////////////////////////////////////////////////////////
  initial begin
    //run_test("wave_gen_test_lenTest");
    //run_test("wave_gen_test_freqSweepTest");
    //run_test("wave_gen_test_guidedRandomizedTest");
    run_test("wave_gen_test_customRandTest");
    //run_test("wave_gen_test_compoundTest");
  end
  //////////////////////////////////////////////////////////////////////////////
  /**********Set the Interface instance Using Configuration Database***********/
  //////////////////////////////////////////////////////////////////////////////
  initial begin
       uvm_config_db#(virtual wave_gen_in_interface)::set(uvm_root::get(),"*","intf_in",wave_gen_in_intf);
       uvm_config_db#(virtual wave_gen_out_interface)::set(uvm_root::get(),"*","intf_out",wave_gen_out_intf);
       uvm_config_db#(virtual wave_gen_ref_model_interface)::set(uvm_root::get(),"*","intf_ref",wave_gen_ref_model_intf);
       uvm_config_db#(virtual wave_gen_clk_interface)::set(uvm_root::get(),"*","intf_clk",wave_gen_clk_intf);
  end
endmodule

`endif
