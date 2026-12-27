`timescale 1 ns/1 ps

`include "example_sv_pkg.svh"

// SystemVerilog-only testbench for the generated package and sv_dut.
// Intended for slang elaboration and Verilator simulation.
module tb_sv;
   import example_sv_pkg::*;

   localparam int width = `example_data_width;
   localparam int addressWidth = `example_addr_width;
   localparam int nRegs = $size(example_regAddresses);

   logic                      clk;
   logic                      rstn;
   logic                      writeEnable;
   logic                      readEnable;
   logic [addressWidth-1:0]   address;
   logic [width-1:0]          writeData;
   logic [width-1:0]          readData;
   example_struct_type        registers;
   example_struct_type        reset_registers;

   sv_dut #(
            .width(width),
            .addressWidth(addressWidth)
            ) dut (
                   .address(address),
                   .writeEnable(writeEnable),
                   .writeData(writeData),
                   .readEnable(readEnable),
                   .readData(readData),
                   .clk(clk),
                   .rstn(rstn),
                   .registers(registers)
                   );

   initial clk = 1'b0;
   always #5 clk = ~clk;

   task automatic apply_reset();
      writeEnable = 1'b0;
      readEnable = 1'b0;
      writeData = '0;
      address = '0;
      rstn = 1'b0;
      repeat (3) @(posedge clk);
      rstn = 1'b1;
      @(posedge clk);
   endtask

   task automatic write_reg(input logic [addressWidth-1:0] addr,
                            input logic [width-1:0] data);
      @(posedge clk);
      address <= addr;
      writeData <= data;
      writeEnable <= 1'b1;
      readEnable <= 1'b0;
      @(posedge clk);
      writeEnable <= 1'b0;
   endtask

   task automatic read_reg(input logic [addressWidth-1:0] addr,
                           output logic [width-1:0] data);
      @(posedge clk);
      address <= addr;
      writeEnable <= 1'b0;
      readEnable <= 1'b1;
      @(posedge clk);
      #1;
      data = readData;
      readEnable <= 1'b0;
   endtask

   initial begin
      logic [width-1:0] r;
      logic [width-1:0] w;
      logic [width-1:0] expected;
      int               errors;

      errors = 0;
      apply_reset();
      reset_registers = reset_example();

      $display("Check reset values");
      for (int j = 0; j < nRegs; j++) begin
         read_reg(example_regAddresses[j][addressWidth-1:0], r);
         if (example_regUnResetedAddresses[j] == 1'b0) begin
            expected = read_example(reset_registers, example_regAddresses[j]);
            if (r !== expected) begin
               $display("Reset mismatch %s: read %h expected %h",
                        example_regNames[j], r, expected);
               errors++;
            end
         end
      end

      $display("Write and read back each register");
      for (int j = 0; j < nRegs; j++) begin
         w = width'(32'hA5A5_A5A5 ^ example_regAddresses[j]);
         write_reg(example_regAddresses[j][addressWidth-1:0], w);
         read_reg(example_regAddresses[j][addressWidth-1:0], r);
         if (r !== w) begin
            $display("Write/read mismatch %s: wrote %h read %h",
                     example_regNames[j], w, r);
            errors++;
         end
      end

      if (errors != 0) begin
         $fatal(1, "tb_sv failed with %0d error(s)", errors);
      end
      $display("tb_sv passed");
      $finish;
   end
endmodule
