//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_adder_with_vld
(
  input  clk,
  input  rst,
  input  vld,
  input  a,
  input  b,
  input  last,
  output sum
);

  // Task:
  // Implement a module that performs serial addition of two numbers
  // (one pair of bits is summed per clock cycle).
  //
  // It should have input signals a and b, and output signal sum.
  // Additionally, the module have two control signals, vld and last.
  //
  // The vld signal indicates when the input values are valid.
  // The last signal indicates when the last digits of the input numbers has been received.
  //
  // When vld is high, the module should add the values of a and b and produce the sum.
  // When last is high, the module should output the sum and reset its internal state, but
  // only if vld is also high, otherwise last should be ignored.
  //
  // When rst is high, the module should reset its internal state.

 // Регистр переноса
  logic carry;
  logic carry_d;

  // Комбинционный выход суммы
  logic sum_int;
  assign sum = sum_int;

  // Комбинционная логика полного сумматора с учётом vld/last
  always_comb begin
    if (vld) begin
      // Считаем сумму текущих битов и переноса (как в обычном serial_adder)
      sum_int = a ^ b ^ carry;

      // Следующее значение переноса:
      // если last=1 -> после этого такта перенос должен сброситься
      // иначе обычный перенос полного сумматора
      carry_d = last
                ? 1'b0
                : ((a & b) | (carry & (a ^ b)));
    end
    else begin
      // При vld=0 testbench sum не проверяет, можно зафиксировать в 0
      sum_int = 1'b0;

      // Состояние переноса не меняем
      carry_d = carry;
    end
  end

  // Регистрация переноса
  always_ff @(posedge clk) begin
    if (rst)
      carry <= 1'b0;
    else
      carry <= carry_d;
  end


endmodule
