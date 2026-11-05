`timescale 1ns/1ps
`define SCAN_DELAY #500

module test_scan(
   input               clk_i,
   input               rst_n,
   output   logic      scan_phi,
   output   logic      scan_phi_bar,
   output   logic      scan_data_in,
   output   logic      scan_load_chip,
   output   logic      scan_load_chain,
   input               scan_data_out,
   output   logic      scan_id
);
   
   // Scan
   initial scan_phi = 0;
   initial scan_phi_bar = 0;
   initial scan_data_in = 0;
   initial scan_load_chip = 0;
   initial scan_load_chain = 0;
   initial scan_id = 0;
   //-----------------------------------------
   //  Scan Chain Registers and Tasks
   //-----------------------------------------

   // Scan Registers and Initializations
   
`define SCAN_CHAIN_LENGTH 87

   reg [1-1:0] static_wen;
   reg [1-1:0] static_wen_read;
   initial static_wen      = 1'd0;
   initial static_wen_read = 1'd0;
   reg [1-1:0] static_ren;
   reg [1-1:0] static_ren_read;
   initial static_ren      = 1'd0;
   initial static_ren_read = 1'd0;
   reg [20-1:0] static_addr;
   reg [20-1:0] static_addr_read;
   initial static_addr      = 20'd0;
   initial static_addr_read = 20'd0;
   reg [32-1:0] static_wdata;
   reg [32-1:0] static_wdata_read;
   initial static_wdata      = 32'd0;
   initial static_wdata_read = 32'd0;
   reg [32-1:0] static_rdata;
   reg [32-1:0] static_rdata_read;
   initial static_rdata      = 32'd0;
   initial static_rdata_read = 32'd0;
   reg [1-1:0] static_ready;
   reg [1-1:0] static_ready_read;
   initial static_ready      = 1'd0;
   initial static_ready_read = 1'd0;
   // Scan chain tasks
   
   task load_chip;
      begin
         `SCAN_DELAY scan_load_chip = 1;
         `SCAN_DELAY scan_load_chip = 0;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
      end
   endtask

   task load_chain;
      begin
         `SCAN_DELAY scan_load_chain = 1;
         `SCAN_DELAY scan_phi = 1;
         `SCAN_DELAY scan_phi = 0;
         `SCAN_DELAY scan_phi_bar = 1;
         `SCAN_DELAY scan_phi_bar = 0;
         `SCAN_DELAY scan_load_chain = 0;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
         `SCAN_DELAY;
      end
   endtask

   task rotate_chain;
      
      integer i;
      
      reg [`SCAN_CHAIN_LENGTH-1:0] data_in;
      reg [`SCAN_CHAIN_LENGTH-1:0] data_out;
      
      begin
         data_in[0:0] = static_wen;
         data_in[1:1] = static_ren;
         data_in[21:2] = static_addr;
         data_in[53:22] = static_wdata;
         data_in[85:54] = static_rdata;
         data_in[86:86] = static_ready;

         for (i = 0; i < `SCAN_CHAIN_LENGTH; i=i+1) begin
            scan_data_in = data_in[0];
            data_out     = {scan_data_out, data_out[`SCAN_CHAIN_LENGTH-1:1]};
            `SCAN_DELAY scan_phi = 1;
            `SCAN_DELAY scan_phi = 0;
            `SCAN_DELAY scan_phi_bar = 1;
            `SCAN_DELAY scan_phi_bar = 0;
            `SCAN_DELAY data_in = data_in >> 1;
         end

         static_wen_read = data_out[0:0];
         static_ren_read = data_out[1:1];
         static_addr_read = data_out[21:2];
         static_wdata_read = data_out[53:22];
         static_rdata_read = data_out[85:54];
         static_ready_read = data_out[86:86];
      end
      
   endtask

   task write_stuff ();
      input [19:0]   addr_in;
      input [31:0]  wdata_in;
      begin
         static_wen = 1;
         static_ren = 0;
         static_addr = addr_in;
         static_wdata = wdata_in;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         scan_id = ~scan_id;
      end 
   endtask
   
   logic dummy;

   task read_stuff ();
      input [19:0]  addr_in; // modify
      begin
         static_wen = 0;
         static_ren = 1;
         static_addr = addr_in;
         static_wdata = 0;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         repeat(4) begin
         @(negedge clk_i)
         dummy = 1;
         end
         scan_id = ~scan_id;
         repeat(20) begin
         @(negedge clk_i)
         dummy = 1;
         end
         load_chain();
         rotate_chain();
      end 
   endtask
  
   initial begin
      #(`RESET_CYCLE*`CLK_CYCLE);
      dummy = 1;
      #(10*`CLK_CYCLE)

      //read control packet lower bits before stuff happens later
      read_stuff ({2'b00,18'h03000});
      #(10*`CLK_CYCLE)

      //read control packet middle bits before stuff happens later
      read_stuff ({2'b00,18'h03400});
      #(10*`CLK_CYCLE)

      //read control packet upper bits before stuff happens later
      read_stuff ({2'b00,18'h03800});
      #(10*`CLK_CYCLE);


      //1. write AAAABBBB SRAM B [31-0] address 67
      write_stuff ({2'b00,18'h0090C}, 32'hAAAABBBB);
      #(10*`CLK_CYCLE)

      //2. write CCCCDDDD to SRAM B [63:32] address 67
      write_stuff ({2'b00,18'h0090D}, 32'hCCCCDDDD);
      #(10*`CLK_CYCLE)

      //3. write EEEEFFFF SRAM B [95-64] address 67
      write_stuff ({2'b00,18'h0090E}, 32'hEEEEFFFF);
      #(10*`CLK_CYCLE)

      //4. Read EEEEFFFF from SRAM B adddress 67 most significant third
      read_stuff ({2'b00,18'h0090E});
      #(10*`CLK_CYCLE)

      //5. Read CCCCDDDD from SRAM B adddress 67 middle third
      read_stuff ({2'b00,18'h0090D});
      #(10*`CLK_CYCLE)

      //6. Read AAAABBBB from SRAM B adddress 67 least significant third
      read_stuff ({2'b00,18'h0090C});
      #(10*`CLK_CYCLE)

      //read control packet lower bits after state change
      read_stuff ({2'b00,18'h03000});
      #(10*`CLK_CYCLE)

      //read control packet middle bits after state change
      read_stuff ({2'b00,18'h03400});
      #(10*`CLK_CYCLE)

      //read control packet upper bits after state change
      read_stuff ({2'b00,18'h03800});
      #(10*`CLK_CYCLE);


      //write to control register, provide initial state to controller least significant third
      write_stuff ({2'b00,18'h02000}, 32'hFACEFACE);
      #(10*`CLK_CYCLE)

      //write to control register, provide initial state to controller middle third
      write_stuff ({2'b00,18'h02400}, 32'hBEEFBEEF);
      #(10*`CLK_CYCLE)

      //write to control register, provide initial state to controller most significant third
      write_stuff ({2'b00,18'h02800}, 32'hCAFECAFE);
      #(10*`CLK_CYCLE)

      //write to start control register
      write_stuff ({2'b00,18'h02C00}, 32'h00000001);
      #(10*`CLK_CYCLE);


      //READ THE CONTORL REGISTERS, this should not have a real use case

      //read controller least significant third
      read_stuff ({2'b00,18'h02000});
      #(10*`CLK_CYCLE)

      //read controller middle third
      read_stuff ({2'b00,18'h02400});
      #(10*`CLK_CYCLE)

      //read controller most significant third
      read_stuff ({2'b00,18'h02800});
      #(10*`CLK_CYCLE)

      //read start control register
      read_stuff ({2'b00,18'h02C00});
      #(10*`CLK_CYCLE);      
      
   end
 
endmodule // tbench	


//write to SRAM 1
//READ from SRAM 1

//write to SRAM 2
//READ from SRAM 2

//write to SRAM 3
//READ from SRAM 3




