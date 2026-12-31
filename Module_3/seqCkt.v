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
   // $q = $reset ? 1'b0 : >>1$d;
   
   // $reset = *reset;
   // $count[1:0] = *cyc_cnt[1:0];
   // $sum[2:0] = >>1$count + >>2$count;
   // /counter
   //    $up_down = *cyc_cnt[3];
   //    $count[2:0] = *reset ? 0 :
   //                  $up_down ? (>>1$count + 1) : (>>1$count -1);
   
   $reset = *reset;
   |pipe
      @1
         $a[7:0] = 1;
         $b[7:0] = 2;
         $valid = 1;
      ?$valid
         @2
            $sum[8:0] = $a + $b;
   
   
   //...
   
   // Assert these to end simulation (before the cycle limit).
   *passed = *cyc_cnt > 10;
   *failed = 1'b0;
\SV
   endmodule
