`ifndef WAVE_GEN_IN_INTERFACE
`define WAVE_GEN_IN_INTERFACE

interface wave_gen_in_interface(input logic clk);
    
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
    //
    
    ////////////////////////////////////////////////////////////////////////////
    // clocking block and modport declaration for driver
    ////////////////////////////////////////////////////////////////////////////
    clocking dr_cb@(posedge clk);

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

    modport DRV (clocking dr_cb);

    clocking rc_cb@(negedge clk) ;
        input  reset;
        input  sClk;
        input  vita_time;
        input  vita_time_trigger;
        input  len_PRI;
        input  duration_wave;
        input  type_wave;
        input  sRun;
        input  f_signal;
        input  f_sample;
        input  bandwidth;
        input  t_ramp;
        input  gain_percent;
    endclocking
    modport RCV (clocking rc_cb);


endinterface
`endif
