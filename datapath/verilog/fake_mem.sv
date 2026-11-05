`include "sys_defs.svh"

module fake_mem #(
    parameter string INIT_FILE = ""
)(
    input   logic clk, 
    input   logic resetn,
    input   logic CEB, 
    input   logic WEB,
    input   MEMORY_ADDRESS A, 
    input   logic [(`N*`SIZE)-1:0] D,
    output  logic [(`N*`SIZE)-1:0] Q
);

    logic [(`N*`SIZE)-1:0] memory [`MEMORY_SIZE-1:0];
    logic [(`N*`SIZE)-1:0] initial_memory [`MEMORY_SIZE-1:0];
    logic [(`N*`SIZE)-1:0] n_memory [`MEMORY_SIZE-1:0];
    logic [(`N*`SIZE)-1:0] n_Q;

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, initial_memory);
        end
    end


    always_comb begin

        if (~CEB) begin
            if (WEB) begin // READ
                n_Q = memory[A];
                n_memory = memory;  // keep memory unchanged
            end else begin // WRITE
                n_memory = memory;
                n_memory[A] = D;
                n_Q = `SIZE'hDEAD;
            end
        end else begin
            n_memory = memory;
            n_Q = `SIZE'hDEAD;
        end


    end

    always_ff @(posedge clk) begin
        if (~resetn) begin
            memory  <=  initial_memory;
            Q     <=  `SIZE'hDEAD; 
        end else begin
            memory  <=  n_memory;  // ONLY driver of memory
            Q       <=  n_Q;
        end
    end







endmodule



