transcript on
if {[file exists gate_work]} {
	vdel -lib gate_work -all
}
vlib gate_work
vmap work gate_work

vlog -sv -work work +incdir+. {FFT_SV_FINAL.svo}

vlog -sv -work work +incdir+C:/class/courssefiles/DDaMPC/Quartus\ projects/FFT_SV_FINAL {C:/class/courssefiles/DDaMPC/Quartus projects/FFT_SV_FINAL/tb_w_calculator.sv}

vsim -t 1ps +transport_int_delays +transport_path_delays -L altera_ver -L cycloneive_ver -L gate_work -L work -voptargs="+acc"  tb_w_calculator

add wave *
view structure
view signals
run -all
