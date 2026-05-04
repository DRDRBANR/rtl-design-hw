//
//  schoolRISCV - small RISC-V CPU
//
//  Originally based on Sarah L. Harris MIPS CPU
//  & schoolMIPS project.
//
//  Copyright (c) 2017-2020 Stanislav Zhelnio & Aleksandr Romanov.
//
//  Modified in 2024 by Yuri Panchul & Mike Kuskov
//  for systemverilog-homework project.
//

`include "sr_cpu.svh"

module sr_mdu
(
    input               clk,
    input        [31:0] srcA,
    input        [31:0] srcB,
    output logic [31:0] result
);
    logic [31:0] st1_result;

    always_ff @(posedge clk) begin
        // Стадия 1: Вычисление
        st1_result <= srcA * srcB;
        // Стадия 2: Результат готов
        result     <= st1_result; 
    end

endmodule

