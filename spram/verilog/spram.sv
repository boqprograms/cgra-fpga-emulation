// wrapper of sram, same cycle read and write with low enough clock speed
// inputs latched at posedge of clock, should pass in ~clk as input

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
   reg ready_n1;
   TS1N65LPLL344X64M4 sram_inst1( 
      .AWT(1'b0),
	   .CLK(clk),//gets read at posedge clock 
      .CEB(!(ren | wen)),
      .WEB(!wen),
      .A(addr), 
      .D(wdata), 
      .BWEB(~wmask),
	   .Q(rdata),
	   .TSEL(2'b01),

      .BIST('0),
      .CEBM('1),//disregard, for built in self test
      .WEBM('1),
      .AM('0), 
      .DM('0), 
      .BWEBM('0)
   );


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
