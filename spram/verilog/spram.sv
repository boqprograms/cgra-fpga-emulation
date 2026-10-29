// FPGA synchronous single-port RAM with active-high per-bit write enables.
// Writes take priority over reads. Read data holds when no read is requested.

module spram 
#( parameter  WIDTH = 64,
   parameter  SIZE  = 344
)
(
   input                          clk,// inputs latched on posedge of clock
   input                          rst_n, // asynch reset, active low
   input                          wen,// 1 for write
   input                          ren,// 1 for read
   input  [$clog2(SIZE) - 1 : 0]  addr,//address to read or write to 
   input  [WIDTH - 1 : 0]         wdata,// data to be written
   input  [WIDTH - 1 : 0]         wmask,// data to be written mask
   output logic [WIDTH - 1 : 0]   rdata,// data output
   output reg                     ready //set to high after one clock cycle
);
   // One BRAM-backed bit plane per mask bit preserves arbitrary bit writes.
   // This favors interface compatibility over BRAM packing efficiency.
   // Neither the memory nor its output is reset, allowing BRAM inference.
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

   // Preserve the original read acknowledgement pipeline.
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
