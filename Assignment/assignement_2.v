\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   // Connect SV inputs to TLV pipesignals.
   |calc
      @0
         // Student ID: 10436
         // A = 10, B = 4, C = 36
         $A[7:0] = 8'd10;
         $B[7:0] = 8'd4;
         $C[7:0] = 8'd36;

         // Accept input data every cycle.
         $valid_in = 1'b1;

      @1
         // Stage 1: multiplication.
         $product[15:0] = $A * $B;
         $valid_s1 = $valid_in;

      @2
         // Stage 2: carry product and C together.
         $product_s2[15:0] = $product;
         $C_s2[7:0] = $C;
         $valid_s2 = $valid_s1;

      @3
         // Stage 3: addition.
         $Y[15:0] = $product_s2 + $C_s2;
         $valid_out = $valid_s2;
   
   *passed = *cyc_cnt > 40;
   *failed = 1'b0;
\SV
   endmodule
