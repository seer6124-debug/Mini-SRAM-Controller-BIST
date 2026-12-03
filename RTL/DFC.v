module DFC (
    input clk, rst, start, mode, wr_en, fault_en,
    input [3:0] addr,
    input [7:0] din,
    output reg [7:0] dout,
    output reg pass, done
);
reg [7:0] mem [0:15];
reg [3:0] bist_addr;
reg [2:0] state;
parameter IDLE=3'd0, NORMAL=3'd1, BIST_WRITE=3'd2,
          BIST_READ=3'd3, DONE_STATE=3'd4;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        dout <= 0; pass <= 0; done <= 0;
        bist_addr <= 0; state <= IDLE;
    end else begin
        done <= 0;
        case (state)
            IDLE: begin
                bist_addr <= 0;
                if (start) begin
                    pass <= 1;
                    if (mode) state <= BIST_WRITE;
                    else state <= NORMAL;
                end
            end
            NORMAL: begin
                if (wr_en) mem[addr] <= din;
                else dout <= mem[addr];
                done <= 1; state <= DONE_STATE;
            end
            BIST_WRITE: begin
                // Inject incorrect data at address 5 when enabled.
                if (fault_en && bist_addr == 4'd5)
                    mem[bist_addr] <= 8'h00;
                else mem[bist_addr] <= {4'b1010, bist_addr};
                if (bist_addr == 4'd15) begin
                    bist_addr <= 0; state <= BIST_READ;
                end else bist_addr <= bist_addr + 4'd1;
            end
            BIST_READ: begin
                if (mem[bist_addr] != {4'b1010, bist_addr}) pass <= 0;
                if (bist_addr == 4'd15) begin
                    done <= 1; state <= DONE_STATE;
                end else bist_addr <= bist_addr + 4'd1;
            end
            DONE_STATE: state <= IDLE;
            default: state <= IDLE;
        endcase
    end
end
endmodule
