`timescale 1 ns/1 ps

`include "example_sv_pkg.svh"

import example_sv_pkg::*;

// This module (sv_dut) is just an example of how to use the generated package in
// a synthesizeable register bank.
module sv_dut#(
	    parameter		   width       = `example_data_width,
	    parameter		   addressWidth = `example_addr_width
	    )(
	      input reg [addressWidth-1:0] address,
	      input reg 		   writeEnable,
	      input reg [width-1:0] 	   writeData,
	      input reg 		   readEnable,
	      output reg [width-1:0] 	   readData,
	      input reg 		   clk,
	      input reg 		   rstn,
	      output 			   example_struct_type registers
	      );
   
   
   
   always@(posedge clk or negedge rstn)
     begin
	if(rstn==0)
	  begin
	     registers <= reset_example();
	     readData <= 0;
	  end
	else
	  begin	     
	     if(readEnable)
	       begin
		  readData <= read_example(registers, int'(address));
	       end
	     else if(writeEnable)
	       begin
		  registers <= write_example(writeData, int'(address), registers);
	       end
	     // If the design, as oppose of the CPU, wants to change the register values,
	     // add code for it here.
	  end
     end

endmodule
