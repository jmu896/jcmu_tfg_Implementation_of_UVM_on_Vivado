`ifndef WAVE_GEN_COVERAGE
`define WAVE_GEN_COVERAGE

class wave_gen_coverage#(type T=wave_gen_ref_model_transaction) extends uvm_subscriber#(T);

///////////////////////////////////////////////////////////////////////////////
// Declaration of Local fields
///////////////////////////////////////////////////////////////////////////////
wave_gen_ref_model_transaction cov_trans;
`uvm_component_utils(wave_gen_coverage)
logic [63:0] vita_delay;
logic [63:0] v_prev_sRun=0;
logic [63:0] v_sRun_delay;
logic [63:0] v_dropsRun;

bit prev_sRun;
bit midPulse=0; // sClk
bit midZeros=0;
logic [63:0] v_config;
logic [15:0] completeCycles=0;

///////////////////////////////////////////////////////////////////////////////
// functional coverage: covergroup for wave_gen
///////////////////////////////////////////////////////////////////////////////
    covergroup sync_sClk_cg;
    option.weight=1;
    option.per_instance=1; // coverage per covergroup
    option.goal=100; // target goal for coverpoint or cross or covergroup instance
        wave_gen_reset: coverpoint cov_trans.reset { 
                            bins reseted = (0=>1);
                            bins dropReset = (1=>0);
        }
        wave_gen_sRun: coverpoint cov_trans.sRun{
                            bins started = (0 => 1);
                            bins stopped = (1 => 0);
        }
        wave_gen_int_midPulse: coverpoint cov_trans.sRun iff(midPulse){
                            bins stopedMidPulse = (1 => 0);
        }
        wave_gen_int_midZeros: coverpoint cov_trans.sRun iff (midZeros){
                            bins stopedMidZeros = (1 => 0);
        }
        
        wave_gen_reset_midPulse: coverpoint cov_trans.reset iff(midPulse){
                            bins resetMidPulse = (1 => 0);
        }
        wave_gen_reset_midZeros: coverpoint cov_trans.reset iff (midZeros){
                            bins resetMidZeros = (1 => 0);
        }
        wave_gen_completeCycle: coverpoint completeCycles iff((cov_trans.vita_time-v_config) == cov_trans.len_PRI){
                            bins n_completeCycles[] = {[1:262]}; // altamente improbable que caiga fuera de este bin el caso más extremo es minimo len_PRI (1000) y maximo sRun_delay (262114)
                           // bins higher_n_completeCycles[256] = {[256:65536]}; // El resto de bins en pasos de 255
        }
    
    
    endgroup



covergroup sync_sRun_cg;
   option.per_instance=1; // coverage per covergroup
   option.goal=100; // target goal for coverpoint or cross or covergroup instance


    wave_gen_type_wave: coverpoint cov_trans.type_wave {
        bins chirp = {0};
        bins tone = {1};
        bins ramp = {2};
    }
    wave_gen_len_PRI: coverpoint cov_trans.len_PRI{
        bins shortest_lenPRI[5] = {[1000:2000]};
        bins short_lenPRI[6] = {[2000:8000]};
        bins med_lenPRI[4] = {[8000:12000]};
        bins long_lenPRI[8] = {[16000:32000]};
    }
    
    wave_gen_duration_wave: coverpoint cov_trans.duration_wave{ // valores ajustados al 20% del minimo y al 90% del maximo len_PRI
        bins shortest_duration_wave[3] = {[200:1800]};
        bins short_duration_wave[3] = {[400:7200]};
        bins med_duration_wave[3] = {[1600:10800]};
        bins long_duration_wave[3] = {[3200:28800]};
    }
    
    // para las ondas hay que ajustar para freq de reloj de test
    wave_gen_bandwidth: coverpoint cov_trans.bandwidth iff(cov_trans.type_wave==0){
        bins   fast_bandwidth[24] = {[32'd25_000_000:32'd50_000_000]};
        bins   med_bandwidth[14] = {[32'd10_000_000:32'd25_000_000]};
        bins   slow_bandwidth[18] = {[32'd1_000_000:32'd10_000_000]};    
    }
    wave_gen_f_signal: coverpoint cov_trans.f_signal iff(cov_trans.type_wave==1){
        bins   fast_f_signal[24] = {[32'd25_000_000:32'd50_000_000]};
        bins   med_f_signal[14] = {[32'd10_000_000:32'd25_000_000]};
        bins   slow_f_signal[18] = {[32'd1_000_000:32'd10_000_000]};   
    }
    wave_gen_t_ramp: coverpoint cov_trans.t_ramp iff(cov_trans.type_wave==2){
        bins   fast_t_ramp[6] = {[32'd3:32'd16]};
        bins   med_t_ramp[10] = {[32'd10:32'd500]};
        bins   slow_t_ramp[10] = {[32'd500:32'd1_000]};    
        
    }
    wave_gen_trigger_delay: coverpoint vita_delay{
        //bins too_short_v_delay[3] = {[0:33]};
        bins short_v_delay[3] = {[34:63]};
        bins mid_v_delay[9] = {[64:127]};
        bins long_v_delay[8] = {[127:255]};
    
    }
    wave_gen_run_delay: coverpoint v_sRun_delay{
        bins short_run_delay[3] = {[1024:2047]};
        bins med_run_delay[3] = {[2048:8191]};
        bins long_run_delay[3] = {[8192:32767]};
        bins longest_run_delay[3] = {[32768:262114]};
    
    }
        wave_gen_run_drop: coverpoint v_dropsRun{
        bins short_run_drop[3] = {[8:12]};
        bins med_run_drop[6] = {[13:49]};
        bins long_run_drop[5] = {[50:80]};
    
    }    
        wave_gen_gain_percent: coverpoint cov_trans.gain_percent{
       // bins lower_than_it_should = {[1:19]};
        bins lower_half[10] = {[20:50]};
        bins higher_half[10] = {[51:80]};
      //  bins higher_than_it_should[3] = {[81:100]};
       // bins danger_zone = {[100:255]};
    
    }        
        wave_gen_f_sample: coverpoint cov_trans.f_sample{
        bins low_freq [15]= {[32'd10_000_000:32'd25_000_000]};
        bins mid_range_freq [55]= {[32'd25_000_000:32'd80_000_000]};
        bins high_freq[20] = {[32'd80_000_000:32'd100_000_000]};
    }     
  
    
endgroup

//////////////////////////////////////////////////////////////////////////////
//constructor
//////////////////////////////////////////////////////////////////////////////
function new(string name="wave_gen_coverage", uvm_component parent);
 super.new(name,parent);
 sync_sRun_cg=new();
 sync_sClk_cg=new();
 cov_trans =new();
endfunction
///////////////////////////////////////////////////////////////////////////////
// Method name : sample
// Description : sampling wave_gen coverage
///////////////////////////////////////////////////////////////////////////////
function void write(T t);
    this.cov_trans = t;
    // cov_trans.print(); // sucedió un error en el que no compilaba los cambios en el archivo
    if(prev_sRun && !cov_trans.sRun) begin
        v_dropsRun=cov_trans.vita_time;
    end  
    if(!prev_sRun && cov_trans.sRun) begin
        
        vita_delay = cov_trans.vita_time_trigger - cov_trans.vita_time;
        v_sRun_delay = cov_trans.vita_time - v_prev_sRun;
        v_prev_sRun = cov_trans.vita_time;
        
        v_config=v_prev_sRun;
        completeCycles=0;
        
        v_dropsRun = cov_trans.vita_time - v_dropsRun;  
        sync_sRun_cg.sample();
    end 
    // Control de interrupciones a traves de flags
    if(( cov_trans.vita_time - v_config )<= cov_trans.duration_wave) begin
        midPulse=1;
        midZeros=0;
        sync_sClk_cg.sample();
    end else if((cov_trans.vita_time-v_config) > cov_trans.duration_wave) begin
        midPulse=0;
        midZeros=1;
        if((cov_trans.vita_time-v_config)>=cov_trans.len_PRI) begin
            completeCycles=completeCycles+1;
            sync_sClk_cg.sample();
            v_config=cov_trans.vita_time;
        end else begin
            sync_sClk_cg.sample();
        end
    end
    
    prev_sRun=cov_trans.sRun;
endfunction
endclass

`endif