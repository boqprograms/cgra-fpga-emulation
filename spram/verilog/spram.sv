// FPGA memory with masked writes.

module spram 
#( parameter  WIDTH = 64,
   parameter  SIZE  = 344
)
(
   input                          clk,
   input                          rst_n,
   input                          wen,
   input                          ren,
   input  [$clog2(SIZE) - 1 : 0]  addr,
   input  [WIDTH - 1 : 0]         wdata,
   input  [WIDTH - 1 : 0]         wmask,
   output logic [WIDTH - 1 : 0]   rdata,
   output reg                     ready
);
   // BRAM storage.
   genvar bit_index;
   generate
      for (bit_index = 0; bit_index < WIDTH; bit_index = bit_index + 1) begin : g_bit_plane
         (* ram_style = "block" *) reg mem [0:SIZE-1];
         always @(posedge clk) begin
            if (wen) begin
               if (wmask[bit_index])
                  mem[addr] <= wdata[bit_index];
            end else if (ren) begin
               rdata[bit_index] <= mem[addr];
            end
         end
      end
   endgenerate

   // Read acknowledgement.
   reg ready_n1;

   always @(negedge clk or negedge rst_n) begin
      if(!rst_n) begin
         ready_n1 <= 0;
         ready <= 0;
      end else begin
         ready_n1 <= ren;
         ready <= ready_n1;
      end
   end



endmodule 



