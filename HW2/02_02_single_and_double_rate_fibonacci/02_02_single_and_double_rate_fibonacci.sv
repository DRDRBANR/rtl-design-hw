//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module fibonacci
(
  input               clk,
  input               rst,
  output logic [15:0] num
);

  logic [15:0] num2;

  always_ff @ (posedge clk)
    if (rst)
      { num, num2 } <= { 16'd1, 16'd1 };
    else
      { num, num2 } <= { num2, num + num2 };

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module fibonacci_2
(
  input               clk,
  input               rst,
  output logic [15:0] num,
  output logic [15:0] num2
);

  // Состояние: (num, num2) = (F_n, F_{n+1})
  // Один такт: переходим к (F_{n+2}, F_{n+3}):
  //   F_{n+2} = F_n + F_{n+1}
  //   F_{n+3} = F_{n+1} + F_{n+2} = F_n + 2*F_{n+1}

  always_ff @(posedge clk) begin
    if (rst) begin
      // Под сбросом: сразу даём первые два числа последовательности,
      // как их "видит" testbench у эталонного модуля.
      num  <= 16'd1; // F1
      num2 <= 16'd1; // F2
    end
    else begin
      // Используются СТАРЫЕ значения num и num2 (из прошлого такта),
      // т.к. это неблокирующие присваивания.
      logic [15:0] sum;

      sum  = num + num2;      // F_{n+2}
      num  <= sum;            // F_{n+2}
      num2 <= sum + num2;     // F_{n+3} = F_n + 2*F_{n+1}
    end
  end

endmodule
