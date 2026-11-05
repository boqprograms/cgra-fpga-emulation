/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Expert(TM) in wire load mode
// Version   : V-2023.12-SP5
// Date      : Sun Feb 22 18:56:19 2026
/////////////////////////////////////////////////////////////


module rwctr ( clk, rst_n, id_valid, static_wen, static_ren, static_addr, 
        static_wdata, static_ready, static_rdata, scan_wen, scan_ren, 
        scan_addr, scan_wdata, scan_rdata, scan_ready );
  input [13:0] static_addr;
  input [31:0] static_wdata;
  output [31:0] static_rdata;
  output [13:0] scan_addr;
  output [31:0] scan_wdata;
  input [31:0] scan_rdata;
  input clk, rst_n, id_valid, static_wen, static_ren, scan_ready;
  output static_ready, scan_wen, scan_ren;
  wire   holding, static_ready_w, static_rdata_w_31_, static_rdata_w_30_,
         static_rdata_w_29_, static_rdata_w_28_, static_rdata_w_27_,
         static_rdata_w_26_, static_rdata_w_25_, static_rdata_w_24_,
         static_rdata_w_23_, static_rdata_w_22_, static_rdata_w_21_,
         static_rdata_w_20_, static_rdata_w_19_, static_rdata_w_18_,
         static_rdata_w_17_, static_rdata_w_16_, static_rdata_w_15_,
         static_rdata_w_14_, static_rdata_w_13_, static_rdata_w_12_,
         static_rdata_w_11_, static_rdata_w_10_, static_rdata_w_9_,
         static_rdata_w_8_, static_rdata_w_7_, static_rdata_w_6_,
         static_rdata_w_5_, static_rdata_w_4_, static_rdata_w_3_,
         static_rdata_w_2_, static_rdata_w_1_, static_rdata_w_0_, scan_wen_w,
         scan_addr_w_13_, scan_addr_w_12_, scan_addr_w_11_, scan_addr_w_10_,
         scan_addr_w_9_, scan_addr_w_8_, scan_addr_w_7_, scan_addr_w_6_,
         scan_addr_w_5_, scan_addr_w_4_, scan_addr_w_3_, scan_addr_w_2_,
         scan_addr_w_1_, scan_addr_w_0_, scan_wdata_w_31_, scan_wdata_w_30_,
         scan_wdata_w_29_, scan_wdata_w_28_, scan_wdata_w_27_,
         scan_wdata_w_26_, scan_wdata_w_25_, scan_wdata_w_24_,
         scan_wdata_w_23_, scan_wdata_w_22_, scan_wdata_w_21_,
         scan_wdata_w_20_, scan_wdata_w_19_, scan_wdata_w_18_,
         scan_wdata_w_17_, scan_wdata_w_16_, scan_wdata_w_15_,
         scan_wdata_w_14_, scan_wdata_w_13_, scan_wdata_w_12_,
         scan_wdata_w_11_, scan_wdata_w_10_, scan_wdata_w_9_, scan_wdata_w_8_,
         scan_wdata_w_7_, scan_wdata_w_6_, scan_wdata_w_5_, scan_wdata_w_4_,
         scan_wdata_w_3_, scan_wdata_w_2_, scan_wdata_w_1_, scan_wdata_w_0_,
         n1, n3, n4, n5, n6, n7, n2, n8, n9, n10, n11, n12, n13, n14, n15, n16,
         n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28;

  DFCNQD1 holding_reg ( .D(n23), .CP(clk), .CDN(rst_n), .Q(holding) );
  DFCNQD1 static_rdata_reg_9_ ( .D(static_rdata_w_9_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[9]) );
  DFCNQD1 static_rdata_reg_8_ ( .D(static_rdata_w_8_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[8]) );
  DFCNQD1 static_rdata_reg_7_ ( .D(static_rdata_w_7_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[7]) );
  DFCNQD1 static_rdata_reg_6_ ( .D(static_rdata_w_6_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[6]) );
  DFCNQD1 static_rdata_reg_5_ ( .D(static_rdata_w_5_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[5]) );
  DFCNQD1 static_rdata_reg_4_ ( .D(static_rdata_w_4_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[4]) );
  DFCNQD1 static_rdata_reg_3_ ( .D(static_rdata_w_3_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[3]) );
  DFCNQD1 static_rdata_reg_31_ ( .D(static_rdata_w_31_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[31]) );
  DFCNQD1 static_rdata_reg_30_ ( .D(static_rdata_w_30_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[30]) );
  DFCNQD1 static_rdata_reg_2_ ( .D(static_rdata_w_2_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[2]) );
  DFCNQD1 static_rdata_reg_29_ ( .D(static_rdata_w_29_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[29]) );
  DFCNQD1 static_rdata_reg_28_ ( .D(static_rdata_w_28_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[28]) );
  DFCNQD1 static_rdata_reg_27_ ( .D(static_rdata_w_27_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[27]) );
  DFCNQD1 static_rdata_reg_26_ ( .D(static_rdata_w_26_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[26]) );
  DFCNQD1 static_rdata_reg_25_ ( .D(static_rdata_w_25_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[25]) );
  DFCNQD1 static_rdata_reg_24_ ( .D(static_rdata_w_24_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[24]) );
  DFCNQD1 static_rdata_reg_23_ ( .D(static_rdata_w_23_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[23]) );
  DFCNQD1 static_rdata_reg_22_ ( .D(static_rdata_w_22_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[22]) );
  DFCNQD1 static_rdata_reg_21_ ( .D(static_rdata_w_21_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[21]) );
  DFCNQD1 static_rdata_reg_20_ ( .D(static_rdata_w_20_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[20]) );
  DFCNQD1 static_rdata_reg_1_ ( .D(static_rdata_w_1_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[1]) );
  DFCNQD1 static_rdata_reg_19_ ( .D(static_rdata_w_19_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[19]) );
  DFCNQD1 static_rdata_reg_18_ ( .D(static_rdata_w_18_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[18]) );
  DFCNQD1 static_rdata_reg_17_ ( .D(static_rdata_w_17_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[17]) );
  DFCNQD1 static_rdata_reg_16_ ( .D(static_rdata_w_16_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[16]) );
  DFCNQD1 static_rdata_reg_15_ ( .D(static_rdata_w_15_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[15]) );
  DFCNQD1 static_rdata_reg_14_ ( .D(static_rdata_w_14_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[14]) );
  DFCNQD1 static_rdata_reg_13_ ( .D(static_rdata_w_13_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[13]) );
  DFCNQD1 static_rdata_reg_12_ ( .D(static_rdata_w_12_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[12]) );
  DFCNQD1 static_rdata_reg_11_ ( .D(static_rdata_w_11_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[11]) );
  DFCNQD1 static_rdata_reg_10_ ( .D(static_rdata_w_10_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[10]) );
  DFCNQD1 static_rdata_reg_0_ ( .D(static_rdata_w_0_), .CP(clk), .CDN(rst_n), 
        .Q(static_rdata[0]) );
  DFCNQD1 scan_wen_reg ( .D(scan_wen_w), .CP(clk), .CDN(rst_n), .Q(scan_wen)
         );
  DFCNQD1 scan_ren_reg ( .D(n1), .CP(clk), .CDN(rst_n), .Q(scan_ren) );
  DFCNQD1 scan_addr_reg_12_ ( .D(scan_addr_w_12_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[12]) );
  DFCNQD1 scan_addr_reg_11_ ( .D(scan_addr_w_11_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[11]) );
  DFCNQD1 scan_addr_reg_10_ ( .D(scan_addr_w_10_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[10]) );
  DFCNQD1 scan_addr_reg_9_ ( .D(scan_addr_w_9_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[9]) );
  DFCNQD1 scan_addr_reg_8_ ( .D(scan_addr_w_8_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[8]) );
  DFCNQD1 scan_addr_reg_7_ ( .D(scan_addr_w_7_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[7]) );
  DFCNQD1 scan_addr_reg_6_ ( .D(scan_addr_w_6_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[6]) );
  DFCNQD1 scan_addr_reg_5_ ( .D(scan_addr_w_5_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[5]) );
  DFCNQD1 scan_addr_reg_4_ ( .D(scan_addr_w_4_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[4]) );
  DFCNQD1 scan_addr_reg_3_ ( .D(scan_addr_w_3_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[3]) );
  DFCNQD1 scan_addr_reg_2_ ( .D(scan_addr_w_2_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[2]) );
  DFCNQD1 scan_addr_reg_0_ ( .D(scan_addr_w_0_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[0]) );
  DFCNQD1 scan_wdata_reg_31_ ( .D(scan_wdata_w_31_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[31]) );
  DFCNQD1 scan_wdata_reg_30_ ( .D(scan_wdata_w_30_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[30]) );
  DFCNQD1 scan_wdata_reg_29_ ( .D(scan_wdata_w_29_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[29]) );
  DFCNQD1 scan_wdata_reg_28_ ( .D(scan_wdata_w_28_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[28]) );
  DFCNQD1 scan_wdata_reg_27_ ( .D(scan_wdata_w_27_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[27]) );
  DFCNQD1 scan_wdata_reg_26_ ( .D(scan_wdata_w_26_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[26]) );
  DFCNQD1 scan_wdata_reg_25_ ( .D(scan_wdata_w_25_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[25]) );
  DFCNQD1 scan_wdata_reg_24_ ( .D(scan_wdata_w_24_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[24]) );
  DFCNQD1 scan_wdata_reg_23_ ( .D(scan_wdata_w_23_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[23]) );
  DFCNQD1 scan_wdata_reg_22_ ( .D(scan_wdata_w_22_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[22]) );
  DFCNQD1 scan_wdata_reg_21_ ( .D(scan_wdata_w_21_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[21]) );
  DFCNQD1 scan_wdata_reg_20_ ( .D(scan_wdata_w_20_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[20]) );
  DFCNQD1 scan_wdata_reg_19_ ( .D(scan_wdata_w_19_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[19]) );
  DFCNQD1 scan_wdata_reg_18_ ( .D(scan_wdata_w_18_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[18]) );
  DFCNQD1 scan_wdata_reg_17_ ( .D(scan_wdata_w_17_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[17]) );
  DFCNQD1 scan_wdata_reg_16_ ( .D(scan_wdata_w_16_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[16]) );
  DFCNQD1 scan_wdata_reg_15_ ( .D(scan_wdata_w_15_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[15]) );
  DFCNQD1 scan_wdata_reg_14_ ( .D(scan_wdata_w_14_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[14]) );
  DFCNQD1 scan_wdata_reg_13_ ( .D(scan_wdata_w_13_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[13]) );
  DFCNQD1 scan_wdata_reg_12_ ( .D(scan_wdata_w_12_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[12]) );
  DFCNQD1 scan_wdata_reg_11_ ( .D(scan_wdata_w_11_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[11]) );
  DFCNQD1 scan_wdata_reg_10_ ( .D(scan_wdata_w_10_), .CP(clk), .CDN(rst_n), 
        .Q(scan_wdata[10]) );
  DFCNQD1 scan_wdata_reg_9_ ( .D(scan_wdata_w_9_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[9]) );
  DFCNQD1 scan_wdata_reg_8_ ( .D(scan_wdata_w_8_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[8]) );
  DFCNQD1 scan_wdata_reg_7_ ( .D(scan_wdata_w_7_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[7]) );
  DFCNQD1 scan_wdata_reg_6_ ( .D(scan_wdata_w_6_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[6]) );
  DFCNQD1 scan_wdata_reg_5_ ( .D(scan_wdata_w_5_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[5]) );
  DFCNQD1 scan_wdata_reg_4_ ( .D(scan_wdata_w_4_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[4]) );
  DFCNQD1 scan_wdata_reg_3_ ( .D(scan_wdata_w_3_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[3]) );
  DFCNQD1 scan_wdata_reg_2_ ( .D(scan_wdata_w_2_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[2]) );
  DFCNQD1 scan_wdata_reg_1_ ( .D(scan_wdata_w_1_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[1]) );
  DFCNQD1 scan_wdata_reg_0_ ( .D(scan_wdata_w_0_), .CP(clk), .CDN(rst_n), .Q(
        scan_wdata[0]) );
  DFCNQD1 static_ready_reg ( .D(static_ready_w), .CP(clk), .CDN(rst_n), .Q(
        static_ready) );
  OA21D1 U3 ( .A1(n18), .A2(static_ready), .B(n4), .Z(static_ready_w) );
  DFCNQD4 scan_addr_reg_13_ ( .D(scan_addr_w_13_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[13]) );
  DFCNQD2 scan_addr_reg_1_ ( .D(scan_addr_w_1_), .CP(clk), .CDN(rst_n), .Q(
        scan_addr[1]) );
  BUFFD2 U4 ( .I(n19), .Z(n13) );
  INVD1 U5 ( .I(n9), .ZN(n19) );
  ND2D1 U6 ( .A1(scan_ready), .A2(n6), .ZN(n5) );
  BUFFD2 U7 ( .I(n5), .Z(n9) );
  CKND2D2 U8 ( .A1(n7), .A2(id_valid), .ZN(n4) );
  CKND1 U9 ( .I(n13), .ZN(n2) );
  CKBD1 U10 ( .I(n3), .Z(n20) );
  INVD1 U11 ( .I(n4), .ZN(n8) );
  CKBD0 U12 ( .I(n3), .Z(n22) );
  CKBD0 U13 ( .I(n3), .Z(n21) );
  CKND0 U14 ( .I(n9), .ZN(n18) );
  CKND0 U15 ( .I(n6), .ZN(n1) );
  CKBD1 U16 ( .I(n20), .Z(n23) );
  INVD1 U17 ( .I(n13), .ZN(n10) );
  INVD1 U18 ( .I(n13), .ZN(n11) );
  INVD1 U19 ( .I(n13), .ZN(n12) );
  CKBD1 U20 ( .I(n22), .Z(n28) );
  CKBD1 U21 ( .I(n21), .Z(n25) );
  CKBD1 U22 ( .I(n20), .Z(n24) );
  CKBD1 U23 ( .I(n22), .Z(n27) );
  CKBD1 U24 ( .I(n21), .Z(n26) );
  CKBD1 U25 ( .I(n19), .Z(n14) );
  CKBD1 U26 ( .I(n18), .Z(n15) );
  CKBD1 U27 ( .I(n18), .Z(n16) );
  CKBD1 U28 ( .I(n18), .Z(n17) );
  INVD1 U29 ( .I(n4), .ZN(n3) );
  ND2D1 U30 ( .A1(static_ren), .A2(n8), .ZN(n6) );
  IAO21D1 U31 ( .A1(static_wen), .A2(static_ren), .B(holding), .ZN(n7) );
  AO22D0 U32 ( .A1(scan_rdata[17]), .A2(n14), .B1(static_rdata[17]), .B2(n10), 
        .Z(static_rdata_w_17_) );
  AO22D0 U33 ( .A1(scan_rdata[18]), .A2(n15), .B1(static_rdata[18]), .B2(n10), 
        .Z(static_rdata_w_18_) );
  AO22D0 U34 ( .A1(scan_rdata[19]), .A2(n15), .B1(static_rdata[19]), .B2(n10), 
        .Z(static_rdata_w_19_) );
  AO22D0 U35 ( .A1(scan_rdata[1]), .A2(n15), .B1(static_rdata[1]), .B2(n10), 
        .Z(static_rdata_w_1_) );
  AO22D0 U36 ( .A1(scan_rdata[20]), .A2(n15), .B1(static_rdata[20]), .B2(n10), 
        .Z(static_rdata_w_20_) );
  AO22D0 U37 ( .A1(scan_rdata[21]), .A2(n15), .B1(static_rdata[21]), .B2(n10), 
        .Z(static_rdata_w_21_) );
  AO22D0 U38 ( .A1(scan_rdata[22]), .A2(n15), .B1(static_rdata[22]), .B2(n10), 
        .Z(static_rdata_w_22_) );
  AO22D0 U39 ( .A1(scan_rdata[23]), .A2(n15), .B1(static_rdata[23]), .B2(n10), 
        .Z(static_rdata_w_23_) );
  AO22D0 U40 ( .A1(scan_rdata[24]), .A2(n15), .B1(static_rdata[24]), .B2(n11), 
        .Z(static_rdata_w_24_) );
  AO22D0 U41 ( .A1(scan_rdata[25]), .A2(n16), .B1(static_rdata[25]), .B2(n11), 
        .Z(static_rdata_w_25_) );
  AO22D0 U42 ( .A1(scan_rdata[26]), .A2(n16), .B1(static_rdata[26]), .B2(n11), 
        .Z(static_rdata_w_26_) );
  AO22D0 U43 ( .A1(scan_rdata[27]), .A2(n16), .B1(static_rdata[27]), .B2(n11), 
        .Z(static_rdata_w_27_) );
  AO22D0 U44 ( .A1(scan_rdata[28]), .A2(n16), .B1(static_rdata[28]), .B2(n11), 
        .Z(static_rdata_w_28_) );
  AO22D0 U45 ( .A1(scan_rdata[29]), .A2(n16), .B1(static_rdata[29]), .B2(n11), 
        .Z(static_rdata_w_29_) );
  AO22D0 U46 ( .A1(scan_rdata[2]), .A2(n16), .B1(static_rdata[2]), .B2(n11), 
        .Z(static_rdata_w_2_) );
  AO22D0 U47 ( .A1(scan_rdata[30]), .A2(n16), .B1(static_rdata[30]), .B2(n11), 
        .Z(static_rdata_w_30_) );
  AO22D0 U48 ( .A1(scan_rdata[31]), .A2(n17), .B1(static_rdata[31]), .B2(n12), 
        .Z(static_rdata_w_31_) );
  AO22D0 U49 ( .A1(scan_rdata[3]), .A2(n17), .B1(static_rdata[3]), .B2(n12), 
        .Z(static_rdata_w_3_) );
  AO22D0 U50 ( .A1(scan_rdata[4]), .A2(n17), .B1(static_rdata[4]), .B2(n12), 
        .Z(static_rdata_w_4_) );
  AO22D0 U51 ( .A1(scan_rdata[5]), .A2(n17), .B1(static_rdata[5]), .B2(n12), 
        .Z(static_rdata_w_5_) );
  AO22D0 U52 ( .A1(scan_rdata[6]), .A2(n17), .B1(static_rdata[6]), .B2(n12), 
        .Z(static_rdata_w_6_) );
  AO22D0 U53 ( .A1(scan_rdata[7]), .A2(n17), .B1(static_rdata[7]), .B2(n12), 
        .Z(static_rdata_w_7_) );
  AO22D0 U54 ( .A1(scan_rdata[8]), .A2(n17), .B1(static_rdata[8]), .B2(n12), 
        .Z(static_rdata_w_8_) );
  AO22D0 U55 ( .A1(scan_rdata[9]), .A2(n17), .B1(static_rdata[9]), .B2(n12), 
        .Z(static_rdata_w_9_) );
  AO22D0 U56 ( .A1(scan_rdata[0]), .A2(n16), .B1(static_rdata[0]), .B2(n2), 
        .Z(static_rdata_w_0_) );
  AO22D0 U57 ( .A1(scan_rdata[10]), .A2(n13), .B1(static_rdata[10]), .B2(n2), 
        .Z(static_rdata_w_10_) );
  AO22D0 U58 ( .A1(scan_rdata[11]), .A2(n14), .B1(static_rdata[11]), .B2(n2), 
        .Z(static_rdata_w_11_) );
  AO22D0 U59 ( .A1(scan_rdata[12]), .A2(n14), .B1(static_rdata[12]), .B2(n2), 
        .Z(static_rdata_w_12_) );
  AO22D0 U60 ( .A1(scan_rdata[13]), .A2(n14), .B1(static_rdata[13]), .B2(n2), 
        .Z(static_rdata_w_13_) );
  AO22D0 U61 ( .A1(scan_rdata[14]), .A2(n14), .B1(static_rdata[14]), .B2(n2), 
        .Z(static_rdata_w_14_) );
  AO22D0 U62 ( .A1(scan_rdata[15]), .A2(n14), .B1(static_rdata[15]), .B2(n2), 
        .Z(static_rdata_w_15_) );
  AO22D0 U63 ( .A1(scan_rdata[16]), .A2(n14), .B1(static_rdata[16]), .B2(n2), 
        .Z(static_rdata_w_16_) );
  AN2XD1 U64 ( .A1(static_addr[13]), .A2(n28), .Z(scan_addr_w_13_) );
  AN2XD1 U65 ( .A1(static_wdata[3]), .A2(n23), .Z(scan_wdata_w_3_) );
  AN2XD1 U66 ( .A1(static_wdata[4]), .A2(n23), .Z(scan_wdata_w_4_) );
  AN2XD1 U67 ( .A1(static_wdata[5]), .A2(n23), .Z(scan_wdata_w_5_) );
  AN2XD1 U68 ( .A1(static_wdata[6]), .A2(n23), .Z(scan_wdata_w_6_) );
  AN2XD1 U69 ( .A1(static_wdata[7]), .A2(n23), .Z(scan_wdata_w_7_) );
  AN2XD1 U70 ( .A1(static_wdata[8]), .A2(n23), .Z(scan_wdata_w_8_) );
  AN2XD1 U71 ( .A1(static_wdata[9]), .A2(n23), .Z(scan_wdata_w_9_) );
  AN2XD1 U72 ( .A1(static_wdata[0]), .A2(n27), .Z(scan_wdata_w_0_) );
  AN2XD1 U73 ( .A1(static_wdata[1]), .A2(n25), .Z(scan_wdata_w_1_) );
  AN2XD1 U74 ( .A1(static_wdata[2]), .A2(n24), .Z(scan_wdata_w_2_) );
  AN2XD1 U75 ( .A1(static_wdata[10]), .A2(n27), .Z(scan_wdata_w_10_) );
  AN2XD1 U76 ( .A1(static_wdata[11]), .A2(n26), .Z(scan_wdata_w_11_) );
  AN2XD1 U77 ( .A1(static_wdata[12]), .A2(n26), .Z(scan_wdata_w_12_) );
  AN2XD1 U78 ( .A1(static_wdata[13]), .A2(n26), .Z(scan_wdata_w_13_) );
  AN2XD1 U79 ( .A1(static_wdata[14]), .A2(n26), .Z(scan_wdata_w_14_) );
  AN2XD1 U80 ( .A1(static_wdata[15]), .A2(n26), .Z(scan_wdata_w_15_) );
  AN2XD1 U81 ( .A1(static_wdata[16]), .A2(n26), .Z(scan_wdata_w_16_) );
  AN2XD1 U82 ( .A1(static_wdata[17]), .A2(n26), .Z(scan_wdata_w_17_) );
  AN2XD1 U83 ( .A1(static_wdata[18]), .A2(n25), .Z(scan_wdata_w_18_) );
  AN2XD1 U84 ( .A1(static_wdata[19]), .A2(n25), .Z(scan_wdata_w_19_) );
  AN2XD1 U85 ( .A1(static_wdata[20]), .A2(n25), .Z(scan_wdata_w_20_) );
  AN2XD1 U86 ( .A1(static_wdata[21]), .A2(n25), .Z(scan_wdata_w_21_) );
  AN2XD1 U87 ( .A1(static_wdata[22]), .A2(n25), .Z(scan_wdata_w_22_) );
  AN2XD1 U88 ( .A1(static_wdata[23]), .A2(n25), .Z(scan_wdata_w_23_) );
  AN2XD1 U89 ( .A1(static_wdata[24]), .A2(n25), .Z(scan_wdata_w_24_) );
  AN2XD1 U90 ( .A1(static_wdata[25]), .A2(n24), .Z(scan_wdata_w_25_) );
  AN2XD1 U91 ( .A1(static_wdata[26]), .A2(n24), .Z(scan_wdata_w_26_) );
  AN2XD1 U92 ( .A1(static_wdata[27]), .A2(n24), .Z(scan_wdata_w_27_) );
  AN2XD1 U93 ( .A1(static_wdata[28]), .A2(n24), .Z(scan_wdata_w_28_) );
  AN2XD1 U94 ( .A1(static_wdata[29]), .A2(n24), .Z(scan_wdata_w_29_) );
  AN2XD1 U95 ( .A1(static_wdata[30]), .A2(n24), .Z(scan_wdata_w_30_) );
  AN2XD1 U96 ( .A1(static_wdata[31]), .A2(n24), .Z(scan_wdata_w_31_) );
  AN2XD1 U97 ( .A1(static_addr[0]), .A2(n28), .Z(scan_addr_w_0_) );
  AN2XD1 U98 ( .A1(static_addr[1]), .A2(n28), .Z(scan_addr_w_1_) );
  AN2XD1 U99 ( .A1(static_addr[2]), .A2(n28), .Z(scan_addr_w_2_) );
  AN2XD1 U100 ( .A1(static_addr[3]), .A2(n28), .Z(scan_addr_w_3_) );
  AN2XD1 U101 ( .A1(static_addr[4]), .A2(n27), .Z(scan_addr_w_4_) );
  AN2XD1 U102 ( .A1(static_addr[5]), .A2(n27), .Z(scan_addr_w_5_) );
  AN2XD1 U103 ( .A1(static_addr[6]), .A2(n27), .Z(scan_addr_w_6_) );
  AN2XD1 U104 ( .A1(static_addr[7]), .A2(n27), .Z(scan_addr_w_7_) );
  AN2XD1 U105 ( .A1(static_addr[8]), .A2(n27), .Z(scan_addr_w_8_) );
  AN2XD1 U106 ( .A1(static_addr[9]), .A2(n27), .Z(scan_addr_w_9_) );
  AN2XD1 U107 ( .A1(static_addr[10]), .A2(n28), .Z(scan_addr_w_10_) );
  AN2XD1 U108 ( .A1(static_addr[11]), .A2(n28), .Z(scan_addr_w_11_) );
  AN2XD1 U109 ( .A1(static_addr[12]), .A2(n28), .Z(scan_addr_w_12_) );
  AN2XD1 U110 ( .A1(static_wen), .A2(n26), .Z(scan_wen_w) );
endmodule


module mem_reg_mux ( scan_ren, scan_wen, scan_addr, scan_wdata, scan_rdata, 
        scan_ready, sramA_ren, sramA_wen, sramB_ren, sramB_wen, sramC_ren, 
        sramC_wen, sram_wdata, sram_wmask, sram_addr, sram_rdata, sram_ready, 
        reg_wen, reg_ren, reg_addr, reg_wdata, reg_ready, reg_rdata );
  input [13:0] scan_addr;
  input [31:0] scan_wdata;
  output [31:0] scan_rdata;
  output [95:0] sram_wdata;
  output [95:0] sram_wmask;
  output [8:0] sram_addr;
  input [95:0] sram_rdata;
  output [2:0] reg_addr;
  output [31:0] reg_wdata;
  input [31:0] reg_rdata;
  input scan_ren, scan_wen, sram_ready, reg_ready;
  output scan_ready, sramA_ren, sramA_wen, sramB_ren, sramB_wen, sramC_ren,
         sramC_wen, reg_wen, reg_ren;
  wire   n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18,
         n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31, n32,
         n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46,
         n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n60,
         n61, n62, n63, n64, n65, n66, n67, n68, n69, n70, n71, n72, n73, n74,
         n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n2, n3, n87, n88,
         n89, n92, n151, n181, n182, n183, n184, n185, n186, n187, n188, n189,
         n190, n191, n193, n194, n195, n196, n197, n198, n201, n202, n203,
         n204, n205, n206, n208, n209, n210, n211, n212, n213, n214, n215,
         n216, n217, n218, n219, n220, n221, n222, n223, n224, n225, n226,
         n227, n228, n229;

  ND2D2 U42 ( .A1(scan_addr[1]), .A2(n222), .ZN(n42) );
  ND2D2 U104 ( .A1(n46), .A2(n221), .ZN(n44) );
  OR2D1 U122 ( .A1(sram_ready), .A2(n229), .Z(scan_ready) );
  AN2D4 U3 ( .A1(n84), .A2(scan_addr[1]), .Z(n52) );
  CKBD3 U4 ( .I(n52), .Z(n88) );
  CKBD3 U5 ( .I(n52), .Z(n183) );
  CKBD3 U6 ( .I(n52), .Z(n182) );
  BUFFD2 U7 ( .I(n44), .Z(n194) );
  BUFFD2 U8 ( .I(n42), .Z(n209) );
  BUFFD4 U9 ( .I(reg_ready), .Z(n225) );
  INVD2 U10 ( .I(scan_addr[13]), .ZN(n6) );
  BUFFD2 U11 ( .I(n6), .Z(n221) );
  INVD1 U12 ( .I(n193), .ZN(n92) );
  INVD1 U13 ( .I(n208), .ZN(n151) );
  AO22D0 U14 ( .A1(reg_rdata[13]), .A2(n225), .B1(sram_rdata[77]), .B2(n182), 
        .Z(n79) );
  AO22D0 U15 ( .A1(reg_rdata[14]), .A2(n225), .B1(sram_rdata[78]), .B2(n183), 
        .Z(n78) );
  INVD1 U16 ( .I(n202), .ZN(n201) );
  BUFFD2 U17 ( .I(n43), .Z(n202) );
  INVD2 U18 ( .I(n202), .ZN(sram_wmask[33]) );
  ND2D2 U19 ( .A1(n45), .A2(n221), .ZN(n43) );
  INR2D1 U20 ( .A1(scan_addr[0]), .B1(scan_addr[1]), .ZN(n45) );
  INVD1 U21 ( .I(n209), .ZN(n208) );
  CKBD0 U22 ( .I(n43), .Z(n2) );
  CKBD0 U23 ( .I(n43), .Z(n3) );
  CKBD0 U24 ( .I(n6), .Z(n216) );
  INR2D4 U25 ( .A1(sram_ready), .B1(n225), .ZN(n84) );
  INVD1 U26 ( .I(n194), .ZN(sram_wmask[20]) );
  INVD1 U27 ( .I(n194), .ZN(sram_wmask[7]) );
  BUFFD1 U28 ( .I(n52), .Z(n87) );
  INVD2 U29 ( .I(n202), .ZN(sram_wmask[52]) );
  INVD2 U30 ( .I(n202), .ZN(sram_wmask[39]) );
  INVD1 U31 ( .I(n209), .ZN(sram_wmask[71]) );
  INVD1 U32 ( .I(n209), .ZN(sram_wmask[84]) );
  BUFFD0 U33 ( .I(n42), .Z(n212) );
  BUFFD0 U34 ( .I(n42), .Z(n210) );
  BUFFD0 U35 ( .I(n42), .Z(n211) );
  NR2D0 U36 ( .A1(n32), .A2(n209), .ZN(sram_wdata[73]) );
  BUFFD1 U37 ( .I(n52), .Z(n89) );
  CKBD0 U38 ( .I(n44), .Z(n195) );
  CKBD0 U39 ( .I(n44), .Z(n196) );
  CKBD0 U40 ( .I(n44), .Z(n197) );
  CKBD0 U41 ( .I(n44), .Z(n198) );
  NR2D0 U43 ( .A1(n41), .A2(n202), .ZN(sram_wdata[32]) );
  CKBD0 U44 ( .I(scan_addr[13]), .Z(n181) );
  INVD1 U45 ( .I(n194), .ZN(sram_wmask[1]) );
  CKBD0 U46 ( .I(n6), .Z(n222) );
  CKBD0 U47 ( .I(n43), .Z(n203) );
  CKBD0 U48 ( .I(n43), .Z(n204) );
  CKBD0 U49 ( .I(n43), .Z(n205) );
  CKBD0 U50 ( .I(n43), .Z(n206) );
  INVD1 U51 ( .I(n209), .ZN(sram_wmask[65]) );
  NR2XD0 U52 ( .A1(n40), .A2(n3), .ZN(sram_wdata[33]) );
  NR2XD0 U53 ( .A1(n39), .A2(n2), .ZN(sram_wdata[34]) );
  NR2XD0 U54 ( .A1(n38), .A2(n206), .ZN(sram_wdata[35]) );
  NR2XD0 U55 ( .A1(n37), .A2(n204), .ZN(sram_wdata[36]) );
  NR2XD0 U56 ( .A1(n36), .A2(n203), .ZN(sram_wdata[37]) );
  NR2XD0 U57 ( .A1(n35), .A2(n205), .ZN(sram_wdata[38]) );
  NR2XD0 U58 ( .A1(n34), .A2(n3), .ZN(sram_wdata[39]) );
  NR2XD0 U59 ( .A1(n33), .A2(n2), .ZN(sram_wdata[40]) );
  NR2XD0 U60 ( .A1(n32), .A2(n3), .ZN(sram_wdata[41]) );
  NR2XD0 U61 ( .A1(n31), .A2(n202), .ZN(sram_wdata[42]) );
  NR2XD0 U62 ( .A1(n30), .A2(n202), .ZN(sram_wdata[43]) );
  NR2XD0 U63 ( .A1(n29), .A2(n202), .ZN(sram_wdata[44]) );
  NR2XD0 U64 ( .A1(n28), .A2(n206), .ZN(sram_wdata[45]) );
  NR2XD0 U65 ( .A1(n27), .A2(n204), .ZN(sram_wdata[46]) );
  NR2XD0 U66 ( .A1(n26), .A2(n203), .ZN(sram_wdata[47]) );
  NR2XD0 U67 ( .A1(n25), .A2(n205), .ZN(sram_wdata[48]) );
  NR2XD0 U68 ( .A1(n24), .A2(n204), .ZN(sram_wdata[49]) );
  NR2XD0 U69 ( .A1(n23), .A2(n203), .ZN(sram_wdata[50]) );
  NR2XD0 U70 ( .A1(n22), .A2(n205), .ZN(sram_wdata[51]) );
  NR2XD0 U71 ( .A1(n21), .A2(n3), .ZN(sram_wdata[52]) );
  NR2XD0 U72 ( .A1(n20), .A2(n2), .ZN(sram_wdata[53]) );
  NR2XD0 U73 ( .A1(n19), .A2(n206), .ZN(sram_wdata[54]) );
  NR2XD0 U74 ( .A1(n18), .A2(n204), .ZN(sram_wdata[55]) );
  NR2XD0 U75 ( .A1(n17), .A2(n203), .ZN(sram_wdata[56]) );
  NR2XD0 U76 ( .A1(n16), .A2(n206), .ZN(sram_wdata[57]) );
  NR2XD0 U77 ( .A1(n15), .A2(n204), .ZN(sram_wdata[58]) );
  NR2XD0 U78 ( .A1(n14), .A2(n203), .ZN(sram_wdata[59]) );
  NR2XD0 U79 ( .A1(n13), .A2(n205), .ZN(sram_wdata[60]) );
  NR2XD0 U80 ( .A1(n12), .A2(n3), .ZN(sram_wdata[61]) );
  NR2XD0 U81 ( .A1(n11), .A2(n2), .ZN(sram_wdata[62]) );
  NR2XD0 U82 ( .A1(n10), .A2(n206), .ZN(sram_wdata[63]) );
  CKND2D0 U83 ( .A1(n7), .A2(n221), .ZN(n48) );
  NR2D0 U84 ( .A1(n194), .A2(n41), .ZN(sram_wdata[0]) );
  NR2XD0 U85 ( .A1(n210), .A2(n41), .ZN(sram_wdata[64]) );
  NR2XD0 U86 ( .A1(n212), .A2(n33), .ZN(sram_wdata[72]) );
  NR2XD0 U87 ( .A1(n212), .A2(n31), .ZN(sram_wdata[74]) );
  NR2XD0 U88 ( .A1(n212), .A2(n30), .ZN(sram_wdata[75]) );
  NR2XD0 U89 ( .A1(n212), .A2(n29), .ZN(sram_wdata[76]) );
  NR2XD0 U90 ( .A1(n212), .A2(n28), .ZN(sram_wdata[77]) );
  NR2XD0 U91 ( .A1(n212), .A2(n27), .ZN(sram_wdata[78]) );
  NR2XD0 U92 ( .A1(n212), .A2(n26), .ZN(sram_wdata[79]) );
  NR2XD0 U93 ( .A1(n212), .A2(n25), .ZN(sram_wdata[80]) );
  NR2XD0 U94 ( .A1(n211), .A2(n24), .ZN(sram_wdata[81]) );
  NR2XD0 U95 ( .A1(n211), .A2(n23), .ZN(sram_wdata[82]) );
  NR2XD0 U96 ( .A1(n211), .A2(n22), .ZN(sram_wdata[83]) );
  NR2XD0 U97 ( .A1(n211), .A2(n21), .ZN(sram_wdata[84]) );
  NR2XD0 U98 ( .A1(n211), .A2(n20), .ZN(sram_wdata[85]) );
  NR2XD0 U99 ( .A1(n211), .A2(n19), .ZN(sram_wdata[86]) );
  NR2XD0 U100 ( .A1(n210), .A2(n18), .ZN(sram_wdata[87]) );
  NR2XD0 U101 ( .A1(n210), .A2(n17), .ZN(sram_wdata[88]) );
  NR2XD0 U102 ( .A1(n211), .A2(n16), .ZN(sram_wdata[89]) );
  NR2XD0 U103 ( .A1(n210), .A2(n15), .ZN(sram_wdata[90]) );
  NR2XD0 U105 ( .A1(n210), .A2(n14), .ZN(sram_wdata[91]) );
  NR2XD0 U106 ( .A1(n210), .A2(n13), .ZN(sram_wdata[92]) );
  NR2XD0 U107 ( .A1(n210), .A2(n12), .ZN(sram_wdata[93]) );
  NR2XD0 U108 ( .A1(n210), .A2(n11), .ZN(sram_wdata[94]) );
  NR2XD0 U109 ( .A1(n211), .A2(n10), .ZN(sram_wdata[95]) );
  NR2XD0 U110 ( .A1(n213), .A2(n40), .ZN(sram_wdata[65]) );
  NR2XD0 U111 ( .A1(n213), .A2(n39), .ZN(sram_wdata[66]) );
  NR2XD0 U112 ( .A1(n213), .A2(n38), .ZN(sram_wdata[67]) );
  NR2XD0 U113 ( .A1(n213), .A2(n37), .ZN(sram_wdata[68]) );
  NR2XD0 U114 ( .A1(n213), .A2(n36), .ZN(sram_wdata[69]) );
  NR2XD0 U115 ( .A1(n213), .A2(n35), .ZN(sram_wdata[70]) );
  NR2XD0 U116 ( .A1(n213), .A2(n34), .ZN(sram_wdata[71]) );
  CKBD0 U117 ( .I(n42), .Z(n213) );
  NR2D0 U118 ( .A1(n41), .A2(n221), .ZN(reg_wdata[0]) );
  NR2D0 U119 ( .A1(n31), .A2(n221), .ZN(reg_wdata[10]) );
  NR2D0 U120 ( .A1(n30), .A2(n221), .ZN(reg_wdata[11]) );
  NR2D0 U121 ( .A1(n7), .A2(n221), .ZN(reg_addr[2]) );
  NR2D0 U123 ( .A1(n4), .A2(n221), .ZN(reg_ren) );
  NR2D0 U124 ( .A1(scan_addr[13]), .A2(n9), .ZN(sram_addr[8]) );
  ND3D0 U125 ( .A1(n8), .A2(n222), .A3(scan_addr[12]), .ZN(n47) );
  INR2D0 U126 ( .A1(scan_addr[2]), .B1(n181), .ZN(sram_addr[0]) );
  INR2D0 U127 ( .A1(scan_addr[3]), .B1(n181), .ZN(sram_addr[1]) );
  INR2D0 U128 ( .A1(scan_addr[4]), .B1(n181), .ZN(sram_addr[2]) );
  INR2D0 U129 ( .A1(scan_addr[5]), .B1(n181), .ZN(sram_addr[3]) );
  INR2D0 U130 ( .A1(scan_addr[6]), .B1(n181), .ZN(sram_addr[4]) );
  INR2D0 U131 ( .A1(scan_addr[7]), .B1(n181), .ZN(sram_addr[5]) );
  INR2D0 U132 ( .A1(scan_addr[8]), .B1(n181), .ZN(sram_addr[6]) );
  INR2D0 U133 ( .A1(scan_addr[9]), .B1(n181), .ZN(sram_addr[7]) );
  INVD1 U134 ( .I(n92), .ZN(sram_wmask[0]) );
  INVD1 U135 ( .I(n92), .ZN(sram_wmask[2]) );
  INVD1 U136 ( .I(n92), .ZN(sram_wmask[3]) );
  INVD1 U137 ( .I(n92), .ZN(sram_wmask[4]) );
  INVD1 U138 ( .I(n92), .ZN(sram_wmask[5]) );
  INVD1 U139 ( .I(n2), .ZN(sram_wmask[32]) );
  INVD1 U140 ( .I(n205), .ZN(sram_wmask[34]) );
  INVD1 U141 ( .I(n2), .ZN(sram_wmask[35]) );
  INVD1 U142 ( .I(n205), .ZN(sram_wmask[36]) );
  INVD1 U143 ( .I(n3), .ZN(sram_wmask[37]) );
  CKBD1 U144 ( .I(sram_wmask[7]), .Z(sram_wmask[6]) );
  CKBD1 U145 ( .I(sram_wmask[20]), .Z(sram_wmask[8]) );
  CKBD1 U146 ( .I(sram_wmask[7]), .Z(sram_wmask[9]) );
  CKBD1 U147 ( .I(sram_wmask[1]), .Z(sram_wmask[10]) );
  CKBD1 U148 ( .I(sram_wmask[7]), .Z(sram_wmask[11]) );
  CKBD1 U149 ( .I(sram_wmask[20]), .Z(sram_wmask[12]) );
  CKBD1 U150 ( .I(sram_wmask[1]), .Z(sram_wmask[13]) );
  CKBD1 U151 ( .I(sram_wmask[20]), .Z(sram_wmask[14]) );
  CKBD1 U152 ( .I(sram_wmask[7]), .Z(sram_wmask[15]) );
  CKBD1 U153 ( .I(sram_wmask[1]), .Z(sram_wmask[16]) );
  CKBD1 U154 ( .I(n193), .Z(sram_wmask[17]) );
  CKBD1 U155 ( .I(sram_wmask[1]), .Z(sram_wmask[18]) );
  CKBD1 U156 ( .I(n193), .Z(sram_wmask[19]) );
  CKBD1 U157 ( .I(n193), .Z(sram_wmask[21]) );
  CKBD1 U158 ( .I(n193), .Z(sram_wmask[22]) );
  CKBD1 U159 ( .I(n193), .Z(sram_wmask[23]) );
  CKBD1 U160 ( .I(n193), .Z(sram_wmask[24]) );
  CKBD1 U161 ( .I(sram_wmask[7]), .Z(sram_wmask[25]) );
  CKBD1 U162 ( .I(sram_wmask[20]), .Z(sram_wmask[26]) );
  CKBD1 U163 ( .I(sram_wmask[1]), .Z(sram_wmask[27]) );
  CKBD1 U164 ( .I(sram_wmask[7]), .Z(sram_wmask[28]) );
  CKBD1 U165 ( .I(sram_wmask[20]), .Z(sram_wmask[29]) );
  CKBD1 U166 ( .I(sram_wmask[20]), .Z(sram_wmask[30]) );
  CKBD1 U167 ( .I(sram_wmask[1]), .Z(sram_wmask[31]) );
  CKBD1 U168 ( .I(n201), .Z(sram_wmask[51]) );
  CKBD1 U169 ( .I(n201), .Z(sram_wmask[53]) );
  CKBD1 U170 ( .I(n201), .Z(sram_wmask[54]) );
  CKBD1 U171 ( .I(sram_wmask[39]), .Z(sram_wmask[55]) );
  CKBD1 U172 ( .I(sram_wmask[52]), .Z(sram_wmask[56]) );
  CKBD1 U173 ( .I(sram_wmask[33]), .Z(sram_wmask[57]) );
  CKBD1 U174 ( .I(sram_wmask[39]), .Z(sram_wmask[58]) );
  CKBD1 U175 ( .I(sram_wmask[52]), .Z(sram_wmask[59]) );
  CKBD1 U176 ( .I(sram_wmask[33]), .Z(sram_wmask[60]) );
  CKBD1 U177 ( .I(sram_wmask[39]), .Z(sram_wmask[61]) );
  CKBD1 U178 ( .I(sram_wmask[52]), .Z(sram_wmask[62]) );
  CKBD1 U179 ( .I(sram_wmask[33]), .Z(sram_wmask[63]) );
  INVD1 U180 ( .I(n151), .ZN(sram_wmask[64]) );
  INVD1 U181 ( .I(n151), .ZN(sram_wmask[66]) );
  INVD1 U182 ( .I(n151), .ZN(sram_wmask[67]) );
  INVD1 U183 ( .I(n151), .ZN(sram_wmask[68]) );
  INVD1 U184 ( .I(n151), .ZN(sram_wmask[69]) );
  CKBD1 U185 ( .I(sram_wmask[39]), .Z(sram_wmask[38]) );
  CKBD1 U186 ( .I(sram_wmask[52]), .Z(sram_wmask[40]) );
  CKBD1 U187 ( .I(sram_wmask[33]), .Z(sram_wmask[41]) );
  CKBD1 U188 ( .I(sram_wmask[39]), .Z(sram_wmask[42]) );
  CKBD1 U189 ( .I(sram_wmask[52]), .Z(sram_wmask[43]) );
  CKBD1 U190 ( .I(sram_wmask[33]), .Z(sram_wmask[44]) );
  CKBD1 U191 ( .I(sram_wmask[39]), .Z(sram_wmask[45]) );
  CKBD1 U192 ( .I(sram_wmask[52]), .Z(sram_wmask[46]) );
  CKBD1 U193 ( .I(sram_wmask[33]), .Z(sram_wmask[47]) );
  CKBD1 U194 ( .I(sram_wmask[39]), .Z(sram_wmask[48]) );
  CKBD1 U195 ( .I(sram_wmask[52]), .Z(sram_wmask[49]) );
  CKBD1 U196 ( .I(sram_wmask[33]), .Z(sram_wmask[50]) );
  CKBD1 U197 ( .I(sram_wmask[71]), .Z(sram_wmask[70]) );
  CKBD1 U198 ( .I(sram_wmask[84]), .Z(sram_wmask[72]) );
  CKBD1 U199 ( .I(sram_wmask[71]), .Z(sram_wmask[73]) );
  CKBD1 U200 ( .I(sram_wmask[65]), .Z(sram_wmask[74]) );
  CKBD1 U201 ( .I(sram_wmask[71]), .Z(sram_wmask[75]) );
  CKBD1 U202 ( .I(sram_wmask[84]), .Z(sram_wmask[76]) );
  CKBD1 U203 ( .I(sram_wmask[65]), .Z(sram_wmask[77]) );
  CKBD1 U204 ( .I(sram_wmask[84]), .Z(sram_wmask[78]) );
  CKBD1 U205 ( .I(sram_wmask[71]), .Z(sram_wmask[79]) );
  CKBD1 U206 ( .I(sram_wmask[65]), .Z(sram_wmask[80]) );
  CKBD1 U207 ( .I(n208), .Z(sram_wmask[81]) );
  CKBD1 U208 ( .I(sram_wmask[65]), .Z(sram_wmask[82]) );
  CKBD1 U209 ( .I(n208), .Z(sram_wmask[83]) );
  CKBD1 U210 ( .I(n208), .Z(sram_wmask[85]) );
  CKBD1 U211 ( .I(n208), .Z(sram_wmask[86]) );
  CKBD1 U212 ( .I(n208), .Z(sram_wmask[87]) );
  CKBD1 U213 ( .I(n208), .Z(sram_wmask[88]) );
  CKBD1 U214 ( .I(sram_wmask[71]), .Z(sram_wmask[89]) );
  CKBD1 U215 ( .I(sram_wmask[84]), .Z(sram_wmask[90]) );
  CKBD1 U216 ( .I(sram_wmask[65]), .Z(sram_wmask[91]) );
  CKBD1 U217 ( .I(sram_wmask[71]), .Z(sram_wmask[92]) );
  CKBD1 U218 ( .I(sram_wmask[84]), .Z(sram_wmask[93]) );
  CKBD1 U219 ( .I(sram_wmask[84]), .Z(sram_wmask[94]) );
  CKBD1 U220 ( .I(sram_wmask[65]), .Z(sram_wmask[95]) );
  INVD1 U221 ( .I(n194), .ZN(n193) );
  CKBD1 U222 ( .I(n215), .Z(n219) );
  CKBD1 U223 ( .I(n214), .Z(n218) );
  CKBD1 U224 ( .I(n215), .Z(n220) );
  CKBD1 U225 ( .I(n214), .Z(n217) );
  CKBD1 U226 ( .I(n50), .Z(n184) );
  CKBD1 U227 ( .I(n50), .Z(n185) );
  CKBD1 U228 ( .I(n50), .Z(n186) );
  CKBD1 U229 ( .I(n50), .Z(n187) );
  CKBD1 U230 ( .I(n49), .Z(n188) );
  CKBD1 U231 ( .I(n49), .Z(n189) );
  CKBD1 U232 ( .I(n49), .Z(n190) );
  CKBD1 U233 ( .I(n49), .Z(n191) );
  CKBD1 U234 ( .I(n216), .Z(n215) );
  CKBD1 U235 ( .I(n216), .Z(n214) );
  NR2XD0 U236 ( .A1(n196), .A2(n40), .ZN(sram_wdata[1]) );
  NR2XD0 U237 ( .A1(n197), .A2(n39), .ZN(sram_wdata[2]) );
  NR2XD0 U238 ( .A1(n195), .A2(n31), .ZN(sram_wdata[10]) );
  NR2XD0 U239 ( .A1(n195), .A2(n30), .ZN(sram_wdata[11]) );
  NR2XD0 U240 ( .A1(n195), .A2(n29), .ZN(sram_wdata[12]) );
  NR2XD0 U241 ( .A1(n195), .A2(n28), .ZN(sram_wdata[13]) );
  NR2XD0 U242 ( .A1(n195), .A2(n27), .ZN(sram_wdata[14]) );
  NR2XD0 U243 ( .A1(n195), .A2(n26), .ZN(sram_wdata[15]) );
  NR2XD0 U244 ( .A1(n195), .A2(n25), .ZN(sram_wdata[16]) );
  NR2XD0 U245 ( .A1(n195), .A2(n24), .ZN(sram_wdata[17]) );
  NR2XD0 U246 ( .A1(n196), .A2(n23), .ZN(sram_wdata[18]) );
  NR2XD0 U247 ( .A1(n196), .A2(n22), .ZN(sram_wdata[19]) );
  NR2XD0 U248 ( .A1(n196), .A2(n21), .ZN(sram_wdata[20]) );
  NR2XD0 U249 ( .A1(n196), .A2(n20), .ZN(sram_wdata[21]) );
  NR2XD0 U250 ( .A1(n196), .A2(n19), .ZN(sram_wdata[22]) );
  NR2XD0 U251 ( .A1(n196), .A2(n18), .ZN(sram_wdata[23]) );
  NR2XD0 U252 ( .A1(n197), .A2(n16), .ZN(sram_wdata[25]) );
  NR2XD0 U253 ( .A1(n197), .A2(n15), .ZN(sram_wdata[26]) );
  NR2XD0 U254 ( .A1(n197), .A2(n14), .ZN(sram_wdata[27]) );
  NR2XD0 U255 ( .A1(n197), .A2(n13), .ZN(sram_wdata[28]) );
  NR2XD0 U256 ( .A1(n197), .A2(n12), .ZN(sram_wdata[29]) );
  NR2XD0 U257 ( .A1(n197), .A2(n11), .ZN(sram_wdata[30]) );
  NR2XD0 U258 ( .A1(n197), .A2(n10), .ZN(sram_wdata[31]) );
  NR2XD0 U259 ( .A1(n196), .A2(n17), .ZN(sram_wdata[24]) );
  NR2XD0 U260 ( .A1(n198), .A2(n38), .ZN(sram_wdata[3]) );
  NR2XD0 U261 ( .A1(n198), .A2(n37), .ZN(sram_wdata[4]) );
  NR2XD0 U262 ( .A1(n198), .A2(n36), .ZN(sram_wdata[5]) );
  NR2XD0 U263 ( .A1(n198), .A2(n35), .ZN(sram_wdata[6]) );
  NR2XD0 U264 ( .A1(n198), .A2(n34), .ZN(sram_wdata[7]) );
  NR2XD0 U265 ( .A1(n198), .A2(n33), .ZN(sram_wdata[8]) );
  NR2XD0 U266 ( .A1(n198), .A2(n32), .ZN(sram_wdata[9]) );
  NR3D0 U267 ( .A1(n8), .A2(n5), .A3(n48), .ZN(sramB_wen) );
  NR3D0 U268 ( .A1(n8), .A2(n4), .A3(n48), .ZN(sramB_ren) );
  AN2XD1 U269 ( .A1(n84), .A2(n45), .Z(n50) );
  NR2D1 U270 ( .A1(n47), .A2(n5), .ZN(sramC_wen) );
  NR2D1 U271 ( .A1(n47), .A2(n4), .ZN(sramC_ren) );
  AN2XD1 U272 ( .A1(n84), .A2(n46), .Z(n49) );
  NR2D1 U273 ( .A1(n8), .A2(n220), .ZN(reg_addr[1]) );
  NR2D1 U274 ( .A1(n40), .A2(n219), .ZN(reg_wdata[1]) );
  NR2D1 U275 ( .A1(n39), .A2(n218), .ZN(reg_wdata[2]) );
  NR2D1 U276 ( .A1(n38), .A2(n217), .ZN(reg_wdata[3]) );
  NR2D1 U277 ( .A1(n37), .A2(n217), .ZN(reg_wdata[4]) );
  NR2D1 U278 ( .A1(n36), .A2(n219), .ZN(reg_wdata[5]) );
  NR2D1 U279 ( .A1(n35), .A2(n217), .ZN(reg_wdata[6]) );
  NR2D1 U280 ( .A1(n34), .A2(n217), .ZN(reg_wdata[7]) );
  NR2D1 U281 ( .A1(n33), .A2(n217), .ZN(reg_wdata[8]) );
  NR2D1 U282 ( .A1(n29), .A2(n220), .ZN(reg_wdata[12]) );
  NR2D1 U283 ( .A1(n28), .A2(n220), .ZN(reg_wdata[13]) );
  NR2D1 U284 ( .A1(n27), .A2(n220), .ZN(reg_wdata[14]) );
  NR2D1 U285 ( .A1(n26), .A2(n220), .ZN(reg_wdata[15]) );
  NR2D1 U286 ( .A1(n25), .A2(n220), .ZN(reg_wdata[16]) );
  NR2D1 U287 ( .A1(n24), .A2(n220), .ZN(reg_wdata[17]) );
  NR2D1 U288 ( .A1(n23), .A2(n220), .ZN(reg_wdata[18]) );
  NR2D1 U289 ( .A1(n22), .A2(n219), .ZN(reg_wdata[19]) );
  NR2D1 U290 ( .A1(n21), .A2(n219), .ZN(reg_wdata[20]) );
  NR2D1 U291 ( .A1(n20), .A2(n219), .ZN(reg_wdata[21]) );
  NR2D1 U292 ( .A1(n19), .A2(n219), .ZN(reg_wdata[22]) );
  NR2D1 U293 ( .A1(n18), .A2(n219), .ZN(reg_wdata[23]) );
  NR2D1 U294 ( .A1(n16), .A2(n218), .ZN(reg_wdata[25]) );
  NR2D1 U295 ( .A1(n15), .A2(n218), .ZN(reg_wdata[26]) );
  NR2D1 U296 ( .A1(n14), .A2(n218), .ZN(reg_wdata[27]) );
  NR2D1 U297 ( .A1(n13), .A2(n218), .ZN(reg_wdata[28]) );
  NR2D1 U298 ( .A1(n12), .A2(n218), .ZN(reg_wdata[29]) );
  NR2D1 U299 ( .A1(n11), .A2(n218), .ZN(reg_wdata[30]) );
  NR2D1 U300 ( .A1(n10), .A2(n218), .ZN(reg_wdata[31]) );
  NR2D1 U301 ( .A1(n5), .A2(n217), .ZN(reg_wen) );
  NR2D1 U302 ( .A1(n32), .A2(n217), .ZN(reg_wdata[9]) );
  NR2D1 U303 ( .A1(n17), .A2(n219), .ZN(reg_wdata[24]) );
  NR2D1 U304 ( .A1(n9), .A2(n217), .ZN(reg_addr[0]) );
  CKBD1 U305 ( .I(n223), .Z(n226) );
  CKBD1 U306 ( .I(n223), .Z(n227) );
  CKBD1 U307 ( .I(n223), .Z(n228) );
  AO221D0 U308 ( .A1(sram_rdata[17]), .A2(n189), .B1(sram_rdata[49]), .B2(n185), .C(n75), .Z(scan_rdata[17]) );
  AO22D0 U309 ( .A1(reg_rdata[17]), .A2(n226), .B1(sram_rdata[81]), .B2(n88), 
        .Z(n75) );
  AO221D0 U310 ( .A1(sram_rdata[18]), .A2(n189), .B1(sram_rdata[50]), .B2(n185), .C(n74), .Z(scan_rdata[18]) );
  AO22D0 U311 ( .A1(reg_rdata[18]), .A2(n226), .B1(sram_rdata[82]), .B2(n52), 
        .Z(n74) );
  AO221D0 U312 ( .A1(sram_rdata[19]), .A2(n189), .B1(sram_rdata[51]), .B2(n185), .C(n73), .Z(scan_rdata[19]) );
  AO22D0 U313 ( .A1(reg_rdata[19]), .A2(n226), .B1(sram_rdata[83]), .B2(n88), 
        .Z(n73) );
  AO221D0 U314 ( .A1(sram_rdata[1]), .A2(n189), .B1(sram_rdata[33]), .B2(n185), 
        .C(n72), .Z(scan_rdata[1]) );
  AO22D0 U315 ( .A1(reg_rdata[1]), .A2(n226), .B1(sram_rdata[65]), .B2(n183), 
        .Z(n72) );
  AO221D0 U316 ( .A1(sram_rdata[20]), .A2(n189), .B1(sram_rdata[52]), .B2(n185), .C(n71), .Z(scan_rdata[20]) );
  AO22D0 U317 ( .A1(reg_rdata[20]), .A2(n226), .B1(sram_rdata[84]), .B2(n182), 
        .Z(n71) );
  AO221D0 U318 ( .A1(sram_rdata[21]), .A2(n189), .B1(sram_rdata[53]), .B2(n185), .C(n70), .Z(scan_rdata[21]) );
  AO22D0 U319 ( .A1(reg_rdata[21]), .A2(n226), .B1(sram_rdata[85]), .B2(n89), 
        .Z(n70) );
  AO221D0 U320 ( .A1(sram_rdata[22]), .A2(n189), .B1(sram_rdata[54]), .B2(n185), .C(n69), .Z(scan_rdata[22]) );
  AO22D0 U321 ( .A1(reg_rdata[22]), .A2(n226), .B1(sram_rdata[86]), .B2(n89), 
        .Z(n69) );
  AO221D0 U322 ( .A1(sram_rdata[23]), .A2(n189), .B1(sram_rdata[55]), .B2(n185), .C(n68), .Z(scan_rdata[23]) );
  AO22D0 U323 ( .A1(reg_rdata[23]), .A2(n227), .B1(sram_rdata[87]), .B2(n87), 
        .Z(n68) );
  AO221D0 U324 ( .A1(sram_rdata[24]), .A2(n190), .B1(sram_rdata[56]), .B2(n186), .C(n67), .Z(scan_rdata[24]) );
  AO22D0 U325 ( .A1(reg_rdata[24]), .A2(n227), .B1(sram_rdata[88]), .B2(n183), 
        .Z(n67) );
  AO221D0 U326 ( .A1(sram_rdata[25]), .A2(n190), .B1(sram_rdata[57]), .B2(n186), .C(n66), .Z(scan_rdata[25]) );
  AO22D0 U327 ( .A1(reg_rdata[25]), .A2(n227), .B1(sram_rdata[89]), .B2(n182), 
        .Z(n66) );
  AO221D0 U328 ( .A1(sram_rdata[26]), .A2(n190), .B1(sram_rdata[58]), .B2(n186), .C(n65), .Z(scan_rdata[26]) );
  AO22D0 U329 ( .A1(reg_rdata[26]), .A2(n227), .B1(sram_rdata[90]), .B2(n182), 
        .Z(n65) );
  AO221D0 U330 ( .A1(sram_rdata[27]), .A2(n190), .B1(sram_rdata[59]), .B2(n186), .C(n64), .Z(scan_rdata[27]) );
  AO22D0 U331 ( .A1(reg_rdata[27]), .A2(n227), .B1(sram_rdata[91]), .B2(n182), 
        .Z(n64) );
  AO221D0 U332 ( .A1(sram_rdata[28]), .A2(n190), .B1(sram_rdata[60]), .B2(n186), .C(n63), .Z(scan_rdata[28]) );
  AO22D0 U333 ( .A1(reg_rdata[28]), .A2(n227), .B1(sram_rdata[92]), .B2(n182), 
        .Z(n63) );
  AO221D0 U334 ( .A1(sram_rdata[29]), .A2(n190), .B1(sram_rdata[61]), .B2(n186), .C(n62), .Z(scan_rdata[29]) );
  AO22D0 U335 ( .A1(reg_rdata[29]), .A2(n227), .B1(sram_rdata[93]), .B2(n182), 
        .Z(n62) );
  AO221D0 U336 ( .A1(sram_rdata[2]), .A2(n190), .B1(sram_rdata[34]), .B2(n186), 
        .C(n61), .Z(scan_rdata[2]) );
  AO22D0 U337 ( .A1(reg_rdata[2]), .A2(n227), .B1(sram_rdata[66]), .B2(n87), 
        .Z(n61) );
  AO221D0 U338 ( .A1(sram_rdata[30]), .A2(n190), .B1(sram_rdata[62]), .B2(n186), .C(n60), .Z(scan_rdata[30]) );
  AO22D0 U339 ( .A1(reg_rdata[30]), .A2(n228), .B1(sram_rdata[94]), .B2(n183), 
        .Z(n60) );
  AO221D0 U340 ( .A1(sram_rdata[31]), .A2(n191), .B1(sram_rdata[63]), .B2(n187), .C(n59), .Z(scan_rdata[31]) );
  AO22D0 U341 ( .A1(reg_rdata[31]), .A2(n228), .B1(sram_rdata[95]), .B2(n88), 
        .Z(n59) );
  AO221D0 U342 ( .A1(sram_rdata[3]), .A2(n191), .B1(sram_rdata[35]), .B2(n187), 
        .C(n58), .Z(scan_rdata[3]) );
  AO22D0 U343 ( .A1(reg_rdata[3]), .A2(n228), .B1(sram_rdata[67]), .B2(n88), 
        .Z(n58) );
  AO221D0 U344 ( .A1(sram_rdata[4]), .A2(n191), .B1(sram_rdata[36]), .B2(n187), 
        .C(n57), .Z(scan_rdata[4]) );
  AO22D0 U345 ( .A1(reg_rdata[4]), .A2(n228), .B1(sram_rdata[68]), .B2(n183), 
        .Z(n57) );
  AO221D0 U346 ( .A1(sram_rdata[5]), .A2(n191), .B1(sram_rdata[37]), .B2(n187), 
        .C(n56), .Z(scan_rdata[5]) );
  AO22D0 U347 ( .A1(reg_rdata[5]), .A2(n228), .B1(sram_rdata[69]), .B2(n182), 
        .Z(n56) );
  AO221D0 U348 ( .A1(sram_rdata[6]), .A2(n191), .B1(sram_rdata[38]), .B2(n187), 
        .C(n55), .Z(scan_rdata[6]) );
  AO22D0 U349 ( .A1(reg_rdata[6]), .A2(n228), .B1(sram_rdata[70]), .B2(n87), 
        .Z(n55) );
  AO221D0 U350 ( .A1(sram_rdata[7]), .A2(n191), .B1(sram_rdata[39]), .B2(n187), 
        .C(n54), .Z(scan_rdata[7]) );
  AO22D0 U351 ( .A1(reg_rdata[7]), .A2(n228), .B1(sram_rdata[71]), .B2(n89), 
        .Z(n54) );
  AO221D0 U352 ( .A1(sram_rdata[8]), .A2(n191), .B1(sram_rdata[40]), .B2(n187), 
        .C(n53), .Z(scan_rdata[8]) );
  AO22D0 U353 ( .A1(reg_rdata[8]), .A2(n228), .B1(sram_rdata[72]), .B2(n183), 
        .Z(n53) );
  AO221D0 U354 ( .A1(sram_rdata[9]), .A2(n191), .B1(sram_rdata[41]), .B2(n187), 
        .C(n51), .Z(scan_rdata[9]) );
  AO22D0 U355 ( .A1(n229), .A2(reg_rdata[9]), .B1(sram_rdata[73]), .B2(n88), 
        .Z(n51) );
  AO221D0 U356 ( .A1(sram_rdata[0]), .A2(n188), .B1(sram_rdata[32]), .B2(n184), 
        .C(n83), .Z(scan_rdata[0]) );
  AO22D0 U357 ( .A1(reg_rdata[0]), .A2(n225), .B1(sram_rdata[64]), .B2(n88), 
        .Z(n83) );
  AO221D0 U358 ( .A1(sram_rdata[10]), .A2(n188), .B1(sram_rdata[42]), .B2(n184), .C(n82), .Z(scan_rdata[10]) );
  AO22D0 U359 ( .A1(reg_rdata[10]), .A2(n225), .B1(sram_rdata[74]), .B2(n183), 
        .Z(n82) );
  AO221D0 U360 ( .A1(sram_rdata[11]), .A2(n188), .B1(sram_rdata[43]), .B2(n184), .C(n81), .Z(scan_rdata[11]) );
  AO22D0 U361 ( .A1(reg_rdata[11]), .A2(n225), .B1(sram_rdata[75]), .B2(n183), 
        .Z(n81) );
  AO221D0 U362 ( .A1(sram_rdata[12]), .A2(n188), .B1(sram_rdata[44]), .B2(n184), .C(n80), .Z(scan_rdata[12]) );
  AO22D0 U363 ( .A1(reg_rdata[12]), .A2(n225), .B1(sram_rdata[76]), .B2(n87), 
        .Z(n80) );
  AO221D0 U364 ( .A1(sram_rdata[13]), .A2(n188), .B1(sram_rdata[45]), .B2(n184), .C(n79), .Z(scan_rdata[13]) );
  AO221D0 U365 ( .A1(sram_rdata[14]), .A2(n188), .B1(sram_rdata[46]), .B2(n184), .C(n78), .Z(scan_rdata[14]) );
  AO221D0 U366 ( .A1(sram_rdata[15]), .A2(n188), .B1(sram_rdata[47]), .B2(n184), .C(n77), .Z(scan_rdata[15]) );
  AO22D0 U367 ( .A1(reg_rdata[15]), .A2(n225), .B1(sram_rdata[79]), .B2(n88), 
        .Z(n77) );
  AO221D0 U368 ( .A1(sram_rdata[16]), .A2(n188), .B1(sram_rdata[48]), .B2(n184), .C(n76), .Z(scan_rdata[16]) );
  AO22D0 U369 ( .A1(reg_rdata[16]), .A2(n226), .B1(sram_rdata[80]), .B2(n89), 
        .Z(n76) );
  NR2D1 U370 ( .A1(scan_addr[0]), .A2(scan_addr[1]), .ZN(n46) );
  NR3D0 U371 ( .A1(n48), .A2(scan_addr[11]), .A3(n5), .ZN(sramA_wen) );
  NR3D0 U372 ( .A1(n48), .A2(scan_addr[11]), .A3(n4), .ZN(sramA_ren) );
  CKBD1 U373 ( .I(n224), .Z(n229) );
  CKBD1 U374 ( .I(reg_ready), .Z(n224) );
  CKBD1 U375 ( .I(reg_ready), .Z(n223) );
  INVD1 U376 ( .I(scan_addr[11]), .ZN(n8) );
  INVD1 U377 ( .I(scan_addr[12]), .ZN(n7) );
  INVD1 U378 ( .I(scan_wen), .ZN(n5) );
  INVD1 U379 ( .I(scan_ren), .ZN(n4) );
  INVD1 U380 ( .I(scan_wdata[24]), .ZN(n17) );
  INVD1 U381 ( .I(scan_wdata[0]), .ZN(n41) );
  INVD1 U382 ( .I(scan_wdata[1]), .ZN(n40) );
  INVD1 U383 ( .I(scan_wdata[2]), .ZN(n39) );
  INVD1 U384 ( .I(scan_wdata[3]), .ZN(n38) );
  INVD1 U385 ( .I(scan_wdata[4]), .ZN(n37) );
  INVD1 U386 ( .I(scan_wdata[5]), .ZN(n36) );
  INVD1 U387 ( .I(scan_wdata[6]), .ZN(n35) );
  INVD1 U388 ( .I(scan_wdata[7]), .ZN(n34) );
  INVD1 U389 ( .I(scan_wdata[8]), .ZN(n33) );
  INVD1 U390 ( .I(scan_wdata[10]), .ZN(n31) );
  INVD1 U391 ( .I(scan_wdata[11]), .ZN(n30) );
  INVD1 U392 ( .I(scan_wdata[12]), .ZN(n29) );
  INVD1 U393 ( .I(scan_wdata[13]), .ZN(n28) );
  INVD1 U394 ( .I(scan_wdata[14]), .ZN(n27) );
  INVD1 U395 ( .I(scan_wdata[15]), .ZN(n26) );
  INVD1 U396 ( .I(scan_wdata[16]), .ZN(n25) );
  INVD1 U397 ( .I(scan_wdata[17]), .ZN(n24) );
  INVD1 U398 ( .I(scan_wdata[18]), .ZN(n23) );
  INVD1 U399 ( .I(scan_wdata[19]), .ZN(n22) );
  INVD1 U400 ( .I(scan_wdata[20]), .ZN(n21) );
  INVD1 U401 ( .I(scan_wdata[21]), .ZN(n20) );
  INVD1 U402 ( .I(scan_wdata[22]), .ZN(n19) );
  INVD1 U403 ( .I(scan_wdata[23]), .ZN(n18) );
  INVD1 U404 ( .I(scan_wdata[25]), .ZN(n16) );
  INVD1 U405 ( .I(scan_wdata[26]), .ZN(n15) );
  INVD1 U406 ( .I(scan_wdata[27]), .ZN(n14) );
  INVD1 U407 ( .I(scan_wdata[28]), .ZN(n13) );
  INVD1 U408 ( .I(scan_wdata[29]), .ZN(n12) );
  INVD1 U409 ( .I(scan_wdata[30]), .ZN(n11) );
  INVD1 U410 ( .I(scan_wdata[31]), .ZN(n10) );
  INVD1 U411 ( .I(scan_wdata[9]), .ZN(n32) );
  INVD1 U412 ( .I(scan_addr[10]), .ZN(n9) );
endmodule


module syn_pulse_gen ( clk, rst_n, scan_id, id_valid );
  input clk, rst_n, scan_id;
  output id_valid;
  wire   scan_id_d, scan_id_2d, id_hold;

  DFCNQD1 scan_id_d_reg ( .D(scan_id), .CP(clk), .CDN(rst_n), .Q(scan_id_d) );
  DFCNQD1 scan_id_2d_reg ( .D(scan_id_d), .CP(clk), .CDN(rst_n), .Q(scan_id_2d) );
  DFCNQD1 id_hold_reg ( .D(scan_id_2d), .CP(clk), .CDN(rst_n), .Q(id_hold) );
  CKXOR2D1 U3 ( .A1(scan_id_2d), .A2(id_hold), .Z(id_valid) );
endmodule


module group_scan_mem_reg_if ( clk, rst_n, static_wen_group_mux, 
        static_ren_group_mux, static_addr_group_mux, static_wdata_group_mux, 
        static_rdata_group_mux, static_ready_group_mux, scan_id_group_mux, 
        sramA_ren, sramA_wen, sramB_ren, sramB_wen, sramC_ren, sramC_wen, 
        sram_wdata, sram_wmask, sram_addr, sram_rdata, sram_ready, reg_wen, 
        reg_ren, reg_addr, reg_wdata, reg_ready, reg_rdata );
  input [19:0] static_addr_group_mux;
  input [31:0] static_wdata_group_mux;
  output [31:0] static_rdata_group_mux;
  output [95:0] sram_wdata;
  output [95:0] sram_wmask;
  output [8:0] sram_addr;
  input [95:0] sram_rdata;
  output [2:0] reg_addr;
  output [31:0] reg_wdata;
  input [31:0] reg_rdata;
  input clk, rst_n, static_wen_group_mux, static_ren_group_mux,
         scan_id_group_mux, sram_ready, reg_ready;
  output static_ready_group_mux, sramA_ren, sramA_wen, sramB_ren, sramB_wen,
         sramC_ren, sramC_wen, reg_wen, reg_ren;
  wire   id_valid, scan_wen, scan_ren, scan_addr_13_0, scan_addr_12_0,
         scan_addr_11_0, scan_addr_10_0, scan_addr_9_0, scan_addr_8_0,
         scan_addr_7_0, scan_addr_6_0, scan_addr_5_0, scan_addr_4_0,
         scan_addr_3_0, scan_addr_2_0, scan_addr_1_0, scan_addr_0_0,
         scan_wdata_31_0, scan_wdata_30_0, scan_wdata_29_0, scan_wdata_28_0,
         scan_wdata_27_0, scan_wdata_26_0, scan_wdata_25_0, scan_wdata_24_0,
         scan_wdata_23_0, scan_wdata_22_0, scan_wdata_21_0, scan_wdata_20_0,
         scan_wdata_19_0, scan_wdata_18_0, scan_wdata_17_0, scan_wdata_16_0,
         scan_wdata_15_0, scan_wdata_14_0, scan_wdata_13_0, scan_wdata_12_0,
         scan_wdata_11_0, scan_wdata_10_0, scan_wdata_9_0, scan_wdata_8_0,
         scan_wdata_7_0, scan_wdata_6_0, scan_wdata_5_0, scan_wdata_4_0,
         scan_wdata_3_0, scan_wdata_2_0, scan_wdata_1_0, scan_wdata_0_0,
         scan_rdata_31_0, scan_rdata_30_0, scan_rdata_29_0, scan_rdata_28_0,
         scan_rdata_27_0, scan_rdata_26_0, scan_rdata_25_0, scan_rdata_24_0,
         scan_rdata_23_0, scan_rdata_22_0, scan_rdata_21_0, scan_rdata_20_0,
         scan_rdata_19_0, scan_rdata_18_0, scan_rdata_17_0, scan_rdata_16_0,
         scan_rdata_15_0, scan_rdata_14_0, scan_rdata_13_0, scan_rdata_12_0,
         scan_rdata_11_0, scan_rdata_10_0, scan_rdata_9_0, scan_rdata_8_0,
         scan_rdata_7_0, scan_rdata_6_0, scan_rdata_5_0, scan_rdata_4_0,
         scan_rdata_3_0, scan_rdata_2_0, scan_rdata_1_0, scan_rdata_0_0,
         scan_ready;

  rwctr rwctr_inst ( .clk(clk), .rst_n(rst_n), .id_valid(id_valid), 
        .static_wen(static_wen_group_mux), .static_ren(static_ren_group_mux), 
        .static_addr(static_addr_group_mux[13:0]), .static_wdata(
        static_wdata_group_mux), .static_ready(static_ready_group_mux), 
        .static_rdata(static_rdata_group_mux), .scan_wen(scan_wen), .scan_ren(
        scan_ren), .scan_addr({scan_addr_13_0, scan_addr_12_0, scan_addr_11_0, 
        scan_addr_10_0, scan_addr_9_0, scan_addr_8_0, scan_addr_7_0, 
        scan_addr_6_0, scan_addr_5_0, scan_addr_4_0, scan_addr_3_0, 
        scan_addr_2_0, scan_addr_1_0, scan_addr_0_0}), .scan_wdata({
        scan_wdata_31_0, scan_wdata_30_0, scan_wdata_29_0, scan_wdata_28_0, 
        scan_wdata_27_0, scan_wdata_26_0, scan_wdata_25_0, scan_wdata_24_0, 
        scan_wdata_23_0, scan_wdata_22_0, scan_wdata_21_0, scan_wdata_20_0, 
        scan_wdata_19_0, scan_wdata_18_0, scan_wdata_17_0, scan_wdata_16_0, 
        scan_wdata_15_0, scan_wdata_14_0, scan_wdata_13_0, scan_wdata_12_0, 
        scan_wdata_11_0, scan_wdata_10_0, scan_wdata_9_0, scan_wdata_8_0, 
        scan_wdata_7_0, scan_wdata_6_0, scan_wdata_5_0, scan_wdata_4_0, 
        scan_wdata_3_0, scan_wdata_2_0, scan_wdata_1_0, scan_wdata_0_0}), 
        .scan_rdata({scan_rdata_31_0, scan_rdata_30_0, scan_rdata_29_0, 
        scan_rdata_28_0, scan_rdata_27_0, scan_rdata_26_0, scan_rdata_25_0, 
        scan_rdata_24_0, scan_rdata_23_0, scan_rdata_22_0, scan_rdata_21_0, 
        scan_rdata_20_0, scan_rdata_19_0, scan_rdata_18_0, scan_rdata_17_0, 
        scan_rdata_16_0, scan_rdata_15_0, scan_rdata_14_0, scan_rdata_13_0, 
        scan_rdata_12_0, scan_rdata_11_0, scan_rdata_10_0, scan_rdata_9_0, 
        scan_rdata_8_0, scan_rdata_7_0, scan_rdata_6_0, scan_rdata_5_0, 
        scan_rdata_4_0, scan_rdata_3_0, scan_rdata_2_0, scan_rdata_1_0, 
        scan_rdata_0_0}), .scan_ready(scan_ready) );
  mem_reg_mux mem_reg_mux_inst ( .scan_ren(scan_ren), .scan_wen(scan_wen), 
        .scan_addr({scan_addr_13_0, scan_addr_12_0, scan_addr_11_0, 
        scan_addr_10_0, scan_addr_9_0, scan_addr_8_0, scan_addr_7_0, 
        scan_addr_6_0, scan_addr_5_0, scan_addr_4_0, scan_addr_3_0, 
        scan_addr_2_0, scan_addr_1_0, scan_addr_0_0}), .scan_wdata({
        scan_wdata_31_0, scan_wdata_30_0, scan_wdata_29_0, scan_wdata_28_0, 
        scan_wdata_27_0, scan_wdata_26_0, scan_wdata_25_0, scan_wdata_24_0, 
        scan_wdata_23_0, scan_wdata_22_0, scan_wdata_21_0, scan_wdata_20_0, 
        scan_wdata_19_0, scan_wdata_18_0, scan_wdata_17_0, scan_wdata_16_0, 
        scan_wdata_15_0, scan_wdata_14_0, scan_wdata_13_0, scan_wdata_12_0, 
        scan_wdata_11_0, scan_wdata_10_0, scan_wdata_9_0, scan_wdata_8_0, 
        scan_wdata_7_0, scan_wdata_6_0, scan_wdata_5_0, scan_wdata_4_0, 
        scan_wdata_3_0, scan_wdata_2_0, scan_wdata_1_0, scan_wdata_0_0}), 
        .scan_rdata({scan_rdata_31_0, scan_rdata_30_0, scan_rdata_29_0, 
        scan_rdata_28_0, scan_rdata_27_0, scan_rdata_26_0, scan_rdata_25_0, 
        scan_rdata_24_0, scan_rdata_23_0, scan_rdata_22_0, scan_rdata_21_0, 
        scan_rdata_20_0, scan_rdata_19_0, scan_rdata_18_0, scan_rdata_17_0, 
        scan_rdata_16_0, scan_rdata_15_0, scan_rdata_14_0, scan_rdata_13_0, 
        scan_rdata_12_0, scan_rdata_11_0, scan_rdata_10_0, scan_rdata_9_0, 
        scan_rdata_8_0, scan_rdata_7_0, scan_rdata_6_0, scan_rdata_5_0, 
        scan_rdata_4_0, scan_rdata_3_0, scan_rdata_2_0, scan_rdata_1_0, 
        scan_rdata_0_0}), .scan_ready(scan_ready), .sramA_ren(sramA_ren), 
        .sramA_wen(sramA_wen), .sramB_ren(sramB_ren), .sramB_wen(sramB_wen), 
        .sramC_ren(sramC_ren), .sramC_wen(sramC_wen), .sram_wdata(sram_wdata), 
        .sram_wmask(sram_wmask), .sram_addr(sram_addr), .sram_rdata(sram_rdata), .sram_ready(sram_ready), .reg_wen(reg_wen), .reg_ren(reg_ren), .reg_addr(
        reg_addr), .reg_wdata(reg_wdata), .reg_ready(reg_ready), .reg_rdata(
        reg_rdata) );
  syn_pulse_gen syn_pulse_gen_inst ( .clk(clk), .rst_n(rst_n), .scan_id(
        scan_id_group_mux), .id_valid(id_valid) );
endmodule




