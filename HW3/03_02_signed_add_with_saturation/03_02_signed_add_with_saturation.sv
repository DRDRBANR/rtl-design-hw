//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module add
(
  input  [3:0] a, b,
  output [3:0] sum
);

  assign sum = a + b;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module signed_add_with_saturation
(
  input  [3:0] a, b,
  output [3:0] sum
);
  logic [3:0] raw_sum;

  assign raw_sum = a + b;
  assign overflow = (a[3] == b[3]) && (raw_sum[3] != a[3]);

  assign sum = overflow ? (a[3]? 4'b1000 : 4'b0111) : raw_sum;

endmodule
