`timescale 1ns/1ps
module PATTERN (
    output reg clk, rst, start, mode, wr_en, fault_en,
    output reg [3:0] addr,
    output reg [7:0] din,
    input [7:0] dout,
    input pass, done
);
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end
task pulse_start;
begin
    @(negedge clk); start = 1;
    @(negedge clk); start = 0;
end
endtask
initial begin
    rst=1; start=0; mode=0; wr_en=0; fault_en=0; addr=0; din=0;
    #20; rst=0;
    // Normal write.
    @(negedge clk);
    mode=0; wr_en=1; fault_en=0; addr=4'd3; din=8'h55;
    pulse_start(); wait(done == 1'b1); @(negedge clk);
    // Normal read.
    @(negedge clk);
    mode=0; wr_en=0; fault_en=0; addr=4'd3; din=0;
    pulse_start(); wait(done == 1'b1); @(negedge clk);
    if (dout == 8'h55) $display("Normal Read/Write PASS, dout = %h", dout);
    else $display("Normal Read/Write FAIL, dout = %h", dout);
    // BIST without fault.
    @(negedge clk);
    mode=1; wr_en=0; fault_en=0; addr=0; din=0;
    pulse_start(); wait(done == 1'b1); @(negedge clk);
    if (pass == 1'b1) $display("BIST Without Fault PASS");
    else $display("BIST Without Fault FAIL");
    // BIST with fault injection.
    @(negedge clk);
    mode=1; wr_en=0; fault_en=1; addr=0; din=0;
    pulse_start(); wait(done == 1'b1); @(negedge clk);
    if (pass == 1'b0) $display("BIST With Fault Injection PASS: Fault Detected");
    else $display("BIST With Fault Injection FAIL: Fault Not Detected");
    #50; $finish;
end
endmodule
