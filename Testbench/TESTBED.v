`timescale 1ns/1ps
module TESTBED;
wire clk, rst, start, mode, wr_en, fault_en, pass, done;
wire [3:0] addr;
wire [7:0] din, dout;
DFC U_DFC (.clk(clk), .rst(rst), .start(start), .mode(mode),
    .wr_en(wr_en), .fault_en(fault_en), .addr(addr), .din(din),
    .dout(dout), .pass(pass), .done(done));
PATTERN U_PATTERN (.clk(clk), .rst(rst), .start(start), .mode(mode),
    .wr_en(wr_en), .fault_en(fault_en), .addr(addr), .din(din),
    .dout(dout), .pass(pass), .done(done));
initial begin
`ifdef FSDB
    $fsdbDumpfile("SRAM_Controller.fsdb");
    $fsdbDumpvars(0, TESTBED);
`else
    $dumpfile("SRAM_Controller.vcd");
    $dumpvars(0, TESTBED);
`endif
end
endmodule
