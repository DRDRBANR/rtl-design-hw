//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

// A non-parameterized module
// that implements the signed multiplication of 4-bit numbers
// which produces 8-bit result

module signed_mul_4
(
  input  signed [3:0] a, b,
  output signed [7:0] res
);

  assign res = a * b;

endmodule

// A parameterized module
// that implements the unsigned multiplication of N-bit numbers
// which produces 2N-bit result

module unsigned_mul
# (
  parameter n = 8
)
(
  input  [    n - 1:0] a, b,
  output [2 * n - 1:0] res
);

  assign res = a * b;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

// Task:
//
// Implement a parameterized module
// that produces either signed or unsigned result
// of the multiplication depending on the 'signed_mul' input bit.

module signed_or_unsigned_mul
# (
  parameter n = 8
)
(
  input  [    n - 1:0] a, b,
  input                signed_mul,
  output [2 * n - 1:0] res
);

// -------------------------------------------------------
// Var_1 CASUAL
// -------------------------------------------------------

/*logic signed [2*n-1:0] signed_res;
logic        [2*n-1:0] unsigned_res;
logic signed [n-1:0] a_signed, b_signed;
assign a_signed   = a;
assign b_signed   = b;
assign signed_res = a_signed * b_signed;
assign unsigned_res = a * b;
assign res = signed_mul ? signed_res : unsigned_res;
*/

// -------------------------------------------------------
//Var_2.1 UNCORRECT
// -------------------------------------------------------

// logic sa, sb;

// //input bit signs
// assign sa = a[n-1];
// assign sb = b[n-1];

// //module's ABS
// logic [n-1 : 0] mag_a, mag_b;
// assign mag_a = sa ? (~a + 1'b1) : a;
// assign mag_b = sb ? (~b + 1'b1) : b;

// //multiply results
// logic [2*n-1 : 0] mag_res;
// assign mag_res = mag_a * mag_b;

// // result's sign : "1" if dif results
// logic s_res;
// assign s_res = sa ^ sb;

// //compile result
// // 0 ---> module
// // 1 ---> module + ... (negative)

// assign res = s_res ? (~mag_res + 1'b1) : mag_res;

// -------------------------------------------------------
// Var_2.2 CORRECT
// -------------------------------------------------------

  // 1) unsigned результат
  logic [2*n-1:0] unsigned_res;
  assign unsigned_res = a * b;

  // 2) ручной signed-результат
  logic           sa, sb;
  logic [n-1:0]   mag_a, mag_b;
  logic [2*n-1:0] mag_res;
  logic           s_res;
  logic [2*n-1:0] signed_res;

  assign sa = a[n-1];
  assign sb = b[n-1];

  assign mag_a = sa ? (~a + 1'b1) : a;
  assign mag_b = sb ? (~b + 1'b1) : b;

  assign mag_res = mag_a * mag_b;

  assign s_res = sa ^ sb;

  assign signed_res = s_res ? (~mag_res + 1'b1) : mag_res;

  // 3) выбор, что пойдёт на выход
  assign res = signed_mul ? signed_res : unsigned_res;

endmodule
