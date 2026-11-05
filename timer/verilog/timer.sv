`include "sys_defs.svh"

module timer ( // 0 indexed. Target of 3 means that 0 -> 1 -> 2 -> (DONE/0)
    input  logic    clk,
    input  TIME     target, 
    input  logic    resetn,
    input  logic    enable,
    output TIME     next_count,
    output logic    done
);

    TIME count;
    
    always_comb begin
        if (enable) begin
            if (count == target-1) begin
                next_count = '0;
            end else if (done) begin
                next_count = '0;
            end else begin
                next_count = count+1;
            end
        end else begin
            next_count = 'd0;
        end

    end

    logic done_n;

    always_comb begin
        if (enable) begin

            if (done) begin

                done_n = 1'b0;

            end else if (count == target - 1) begin

                done_n  = 1'b1;

            end else begin

                done_n  = 1'b0;

            end

        end else begin

            done_n  = 1'b0;

        end
    end

    always_ff @(posedge clk or negedge resetn) begin
        if(~resetn) begin
            count <= '0;
            done <= 1'b0;
        end else begin
            count <= next_count;
            done <= done_n;
        end
    end

endmodule



