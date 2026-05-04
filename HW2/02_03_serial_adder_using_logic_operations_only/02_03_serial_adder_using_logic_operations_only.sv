//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module serial_adder
(
  input  clk,
  input  rst,
  input  a,
  input  b,
  output sum
);

  // Note:
  // carry_d represents the combinational data input to the carry register.

  logic carry;
  wire carry_d;

  assign { carry_d, sum } = a + b + carry;

  always_ff @ (posedge clk)
    if (rst)
      carry <= '0;
    else
      carry <= carry_d;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_adder_using_logic_operations_only
(
  input  clk,
  input  rst,
  input  a,
  input  b,
  output sum
);

  // Task:
  // Implement a serial adder using only ^ (XOR), | (OR), & (AND), ~ (NOT) bitwise operations.
  //
  // Notes:
  // See Harris & Harris book
  // or https://en.wikipedia.org/wiki/Adder_(electronics)#Full_adder webpage
  // for information about the 1-bit full adder implementation.
  //
  // See the testbench for the output format ($display task).

  // Перенос во флип-флопе
  logic carry;
  // Комбинационный вход для регистра переноса
  wire  carry_d;

  // 1-битный полный сумматор через логические операции:
  // sum     = a ⊕ b ⊕ carry
  // carry_d = (a & b) | (carry & (a ⊕ b))

  assign sum     = a ^ b ^ carry;
  assign carry_d = (a & b) | (carry & (a ^ b));

  always_ff @(posedge clk)
    if (rst)
      carry <= '0;
    else
      carry <= carry_d;

endmodule
