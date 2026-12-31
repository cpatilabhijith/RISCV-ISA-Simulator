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

   // /mux
   //    $y = $sel ? $b : $a;
   /side_mux
      $out[7:0] =
         $sel[0]
            ? $case0[7:0] :
         $sel[1]
            ? $case1[7:0] :
              $default[7:0];
      
   // /halfadd
   //    $sum = $a ^ $b;
   //    $carry = $a && $b;
   // /fulladd
   //    $sum = $a ^ $b ^ $c;
   //    $carry = $a && $b || $b && $c || $a && $c;
   // /inv
   //    $out = !$in;
   // /and
   //    $out = $a && $b;
   // /or
   //    $out = $a || $b;
   // /nor
   //    $out = !($a || $b);
   // /nand
   //    $out = !($a && $b);
   // /xor
   //    $out = ($a && !$b) || (!$a && $b);
   // /xnor
   //    $out = !(($a && !$b) || (!$a && $b));
   // /input
   //    // $inp1 = 3;
   //    // $inp2 = 5;
   //    // $out = $inp1 + $inp2;
   //    $inp1[2:0] = *cyc_cnt[2:0];
   //    $inp2[2:0] = 5;
   //    $out[3:0] = $inp1 + $inp2;
   
   //...
   
   // Assert these to end simulation (before the cycle limit).
   *passed = (*cyc_cnt > 10);
   *failed = 1'b0;

   endmodule
