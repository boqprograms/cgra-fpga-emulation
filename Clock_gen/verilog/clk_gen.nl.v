/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Expert(TM) in wire load mode
// Version   : S-2021.06-SP1
// Date      : Thu Feb 12 20:04:38 2026
/////////////////////////////////////////////////////////////


module delay_cell0 ( din, dout );
  input din;
  output dout;
  wire   sig_12_, sig_11_, sig_10_, sig_9_, sig_8_, sig_7_, sig_6_, sig_5_,
         sig_4_, sig_3_, sig_2_, sig_1_, sig_0_;

  CKBD4 CKBD4_inst0 ( .I(din), .Z(sig_0_) );
  CKBD4 CKBD4_inst1 ( .I(sig_0_), .Z(sig_1_) );
  CKBD4 CKBD4_inst2 ( .I(sig_1_), .Z(sig_2_) );
  CKBD4 CKBD4_inst3 ( .I(sig_2_), .Z(sig_3_) );
  CKBD4 CKBD4_inst4 ( .I(sig_3_), .Z(sig_4_) );
  CKBD4 CKBD4_inst5 ( .I(sig_4_), .Z(sig_5_) );
  CKBD4 CKBD4_inst6 ( .I(sig_5_), .Z(sig_6_) );
  CKBD4 CKBD4_inst7 ( .I(sig_6_), .Z(sig_7_) );
  CKBD4 CKBD4_inst8 ( .I(sig_7_), .Z(sig_8_) );
  CKBD4 CKBD4_inst9 ( .I(sig_8_), .Z(sig_9_) );
  CKBD4 CKBD4_inst10 ( .I(sig_9_), .Z(sig_10_) );
  CKBD4 CKBD4_inst11 ( .I(sig_10_), .Z(sig_11_) );
  CKBD4 CKBD4_inst12 ( .I(sig_11_), .Z(sig_12_) );
  CKBD4 CKBD4_inst13 ( .I(sig_12_), .Z(dout) );
endmodule


module delay_cell1 ( din, dout );
  input din;
  output dout;
  wire   sig_6_, sig_5_, sig_4_, sig_3_, sig_2_, sig_1_, sig_0_;

  CKBD4 CKBD4_inst0 ( .I(din), .Z(sig_0_) );
  CKBD4 CKBD4_inst1 ( .I(sig_0_), .Z(sig_1_) );
  CKBD4 CKBD4_inst2 ( .I(sig_1_), .Z(sig_2_) );
  CKBD4 CKBD4_inst3 ( .I(sig_2_), .Z(sig_3_) );
  CKBD4 CKBD4_inst4 ( .I(sig_3_), .Z(sig_4_) );
  CKBD4 CKBD4_inst5 ( .I(sig_4_), .Z(sig_5_) );
  CKBD4 CKBD4_inst6 ( .I(sig_5_), .Z(sig_6_) );
  CKBD4 CKBD4_inst7 ( .I(sig_6_), .Z(dout) );
endmodule


module delay_mux ( clk_inv, osc_sel, clk_osc );
  input [1:0] osc_sel;
  input clk_inv;
  output clk_osc;
  wire   clk_sig_3_, clk_sig_2_, clk_sig_1_, clk_sig_0_, mux_sig_1_,
         mux_sig_0_;

  delay_cell0 U ( .din(clk_inv), .dout(clk_sig_0_) );
  delay_cell1 U0 ( .din(clk_sig_0_), .dout(clk_sig_1_) );
  delay_cell1 U1 ( .din(clk_sig_1_), .dout(clk_sig_2_) );
  delay_cell1 U2 ( .din(clk_sig_2_), .dout(clk_sig_3_) );
  CKMUX2D2 CKMUX2D2_inst0 ( .I0(clk_sig_0_), .I1(clk_sig_1_), .S(osc_sel[0]), 
        .Z(mux_sig_0_) );
  CKMUX2D2 CKMUX2D2_inst1 ( .I0(clk_sig_2_), .I1(clk_sig_3_), .S(osc_sel[0]), 
        .Z(mux_sig_1_) );
  CKMUX2D2 CKMUX2D2_inst2 ( .I0(mux_sig_0_), .I1(mux_sig_1_), .S(osc_sel[1]), 
        .Z(clk_osc) );
endmodule


module rosc ( rstn_i, clk_osc, osc_sel_i );
  input [1:0] osc_sel_i;
  input rstn_i;
  output clk_osc;
  wire   clk_inv;

  CKND2D4 CKND2D4_inst ( .A1(rstn_i), .A2(clk_osc), .ZN(clk_inv) );
  delay_mux delay_mux_inst ( .clk_inv(clk_inv), .osc_sel(osc_sel_i), .clk_osc(
        clk_osc) );
endmodule


module div_mux ( clk_osc, clk_div2, clk_div4, clk_div8, clk_div16, clk_div, 
        div_sel );
  input [2:0] div_sel;
  input clk_osc, clk_div2, clk_div4, clk_div8, clk_div16;
  output clk_div;
  wire   mux_sig_3_, mux_sig_2_, mux_sig_1_, mux_sig_0_;

  CKMUX2D2 CKMUX2D2_inst0 ( .I0(clk_osc), .I1(clk_div2), .S(div_sel[0]), .Z(
        mux_sig_0_) );
  CKMUX2D2 CKMUX2D2_inst1 ( .I0(clk_div4), .I1(clk_div8), .S(div_sel[0]), .Z(
        mux_sig_1_) );
  CKMUX2D2 CKMUX2D2_inst2 ( .I0(mux_sig_0_), .I1(mux_sig_1_), .S(div_sel[1]), 
        .Z(mux_sig_2_) );
  CKMUX2D2 CKMUX2D2_inst3 ( .I0(mux_sig_2_), .I1(clk_div16), .S(div_sel[2]), 
        .Z(mux_sig_3_) );
  CKBD4 CKBD4_inst0 ( .I(mux_sig_3_), .Z(clk_div) );
endmodule


module freq_div ( rstn_i, clk_osc, clk_div, div_sel_i );
  input [2:0] div_sel_i;
  input rstn_i, clk_osc;
  output clk_div;
  wire   clk_div2, clk_div4, clk_div8, clk_div16, n4, n1, n2, n3, n5;

  div_mux div_mux_inst0 ( .clk_osc(clk_osc), .clk_div2(clk_div2), .clk_div4(
        clk_div4), .clk_div8(clk_div8), .clk_div16(clk_div16), .clk_div(
        clk_div), .div_sel(div_sel_i) );
  DFCNQD1 clk_div2_reg ( .D(n1), .CP(clk_osc), .CDN(rstn_i), .Q(clk_div2) );
  DFCNQD1 clk_div4_reg ( .D(n3), .CP(clk_div2), .CDN(rstn_i), .Q(clk_div4) );
  DFCNQD1 clk_div8_reg ( .D(n5), .CP(clk_div4), .CDN(rstn_i), .Q(clk_div8) );
  DFCND1 clk_div16_reg ( .D(n4), .CP(clk_div8), .CDN(rstn_i), .Q(clk_div16), 
        .QN(n4) );
  CKBD1 U3 ( .I(n2), .Z(n1) );
  INVD1 U4 ( .I(clk_div2), .ZN(n2) );
  INVD1 U5 ( .I(clk_div8), .ZN(n5) );
  INVD1 U6 ( .I(clk_div4), .ZN(n3) );
endmodule


module bypass_mux_DW01_inc_0 ( A, SUM );
  input [9:0] A;
  output [9:0] SUM;
  wire   carry_9_, carry_8_, carry_7_, carry_6_, carry_5_, carry_4_, carry_3_,
         carry_2_;

  HA1D0 U1_1_8 ( .A(A[8]), .B(carry_8_), .CO(carry_9_), .S(SUM[8]) );
  HA1D0 U1_1_1 ( .A(A[1]), .B(A[0]), .CO(carry_2_), .S(SUM[1]) );
  HA1D0 U1_1_3 ( .A(A[3]), .B(carry_3_), .CO(carry_4_), .S(SUM[3]) );
  HA1D0 U1_1_5 ( .A(A[5]), .B(carry_5_), .CO(carry_6_), .S(SUM[5]) );
  HA1D0 U1_1_4 ( .A(A[4]), .B(carry_4_), .CO(carry_5_), .S(SUM[4]) );
  HA1D0 U1_1_2 ( .A(A[2]), .B(carry_2_), .CO(carry_3_), .S(SUM[2]) );
  HA1D0 U1_1_6 ( .A(A[6]), .B(carry_6_), .CO(carry_7_), .S(SUM[6]) );
  HA1D0 U1_1_7 ( .A(A[7]), .B(carry_7_), .CO(carry_8_), .S(SUM[7]) );
  CKXOR2D0 U1 ( .A1(carry_9_), .A2(A[9]), .Z(SUM[9]) );
  CKND0 U2 ( .I(A[0]), .ZN(SUM[0]) );
endmodule


module bypass_mux ( clk_div, clk_i, bypass_i, rstn_i, clk_o, slow_clk_o );
  input clk_div, clk_i, bypass_i, rstn_i;
  output clk_o, slow_clk_o;
  wire   clk_bypass, cnt_9_, cnt_8_, cnt_7_, cnt_6_, cnt_5_, cnt_4_, cnt_3_,
         cnt_2_, cnt_1_, cnt_0_, N5, N6, N7, N8, N9, N10, N11, N12, N13, N14,
         N15, N16, N17, N18, N19, N20, N21, N22, N23, N24, n1, n2, n3, n4, n50,
         n60;

  CKMUX2D2 CKMUX2D2_inst0 ( .I0(clk_div), .I1(clk_i), .S(bypass_i), .Z(
        clk_bypass) );
  CKBD4 CKBD4_inst0 ( .I(clk_bypass), .Z(clk_o) );
  DFCNQD1 cnt_reg_0_ ( .D(N15), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_0_) );
  DFCNQD1 slow_clk_o_reg ( .D(n50), .CP(clk_bypass), .CDN(rstn_i), .Q(
        slow_clk_o) );
  DFCNQD1 cnt_reg_1_ ( .D(N16), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_1_) );
  DFCNQD1 cnt_reg_2_ ( .D(N17), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_2_) );
  DFCNQD1 cnt_reg_3_ ( .D(N18), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_3_) );
  DFCNQD1 cnt_reg_4_ ( .D(N19), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_4_) );
  DFCNQD1 cnt_reg_5_ ( .D(N20), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_5_) );
  DFCNQD1 cnt_reg_6_ ( .D(N21), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_6_) );
  DFCNQD1 cnt_reg_7_ ( .D(N22), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_7_) );
  DFCNQD1 cnt_reg_8_ ( .D(N23), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_8_) );
  DFCNQD1 cnt_reg_9_ ( .D(N24), .CP(clk_bypass), .CDN(rstn_i), .Q(cnt_9_) );
  CKXOR2D1 U3 ( .A1(slow_clk_o), .A2(n1), .Z(n50) );
  bypass_mux_DW01_inc_0 add_28 ( .A({cnt_9_, cnt_8_, cnt_7_, cnt_6_, cnt_5_, 
        cnt_4_, cnt_3_, cnt_2_, cnt_1_, cnt_0_}), .SUM({N14, N13, N12, N11, 
        N10, N9, N8, N7, N6, N5}) );
  CKBD1 U4 ( .I(n1), .Z(n60) );
  INR2D1 U5 ( .A1(N13), .B1(n1), .ZN(N23) );
  INR2D1 U6 ( .A1(N12), .B1(n1), .ZN(N22) );
  INR2D1 U7 ( .A1(N11), .B1(n1), .ZN(N21) );
  INR2D1 U8 ( .A1(N10), .B1(n1), .ZN(N20) );
  INR2D1 U9 ( .A1(N9), .B1(n1), .ZN(N19) );
  INR2D1 U10 ( .A1(N8), .B1(n1), .ZN(N18) );
  INR2D1 U11 ( .A1(N7), .B1(n60), .ZN(N17) );
  INR2D1 U12 ( .A1(N6), .B1(n60), .ZN(N16) );
  INR2D1 U13 ( .A1(N14), .B1(n60), .ZN(N24) );
  AN4XD1 U14 ( .A1(n2), .A2(cnt_7_), .A3(cnt_8_), .A4(n3), .Z(n1) );
  AN3XD1 U15 ( .A1(cnt_5_), .A2(cnt_4_), .A3(cnt_6_), .Z(n2) );
  IINR4D0 U16 ( .A1(cnt_0_), .A2(cnt_1_), .B1(n4), .B2(cnt_9_), .ZN(n3) );
  ND2D1 U17 ( .A1(cnt_3_), .A2(cnt_2_), .ZN(n4) );
  INR2D1 U18 ( .A1(N5), .B1(n60), .ZN(N15) );
endmodule


module clk_gen ( rstn_i, bypass_i, clk_i, clk_o, slow_clk_o, osc_sel_i, 
        div_sel_i );
  input [1:0] osc_sel_i;
  input [2:0] div_sel_i;
  input rstn_i, bypass_i, clk_i;
  output clk_o, slow_clk_o;
  wire   clk_osc, clk_osc_buff, clk_div;

  CKBD4 CKBD4_inst0 ( .I(clk_osc), .Z(clk_osc_buff) );
  rosc rosc_inst0 ( .rstn_i(rstn_i), .clk_osc(clk_osc), .osc_sel_i(osc_sel_i)
         );
  freq_div freq_div_inst0 ( .rstn_i(rstn_i), .clk_osc(clk_osc_buff), .clk_div(
        clk_div), .div_sel_i(div_sel_i) );
  bypass_mux bypass_mux_inst0 ( .clk_div(clk_div), .clk_i(clk_i), .bypass_i(
        bypass_i), .rstn_i(rstn_i), .clk_o(clk_o), .slow_clk_o(slow_clk_o) );
endmodule




