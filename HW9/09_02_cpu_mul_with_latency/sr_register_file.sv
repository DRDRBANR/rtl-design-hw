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

module sr_register_file
(
    input         clk,
    input  [ 4:0] a0,
    input  [ 4:0] a1,
    input  [ 4:0] a2,
    input  [ 4:0] a3,
    input  [ 4:0] a4,      // Адрес записи для MDU
    output [31:0] rd0,
    output [31:0] rd1,
    output [31:0] rd2,
    input  [31:0] wd3,
    input         we3,
    input  [31:0] wd4,     // Данные записи для MDU
    input         we4      // Разрешение записи для MDU
);
    logic [31:0] rf [0:31];

    assign rd0 = (a0 != 0) ? rf [a0] : 32'b0;
    assign rd1 = (a1 != 0) ? rf [a1] : 32'b0;
    assign rd2 = (a2 != 0) ? rf [a2] : 32'b0;

    always_ff @ (posedge clk) begin
        // Защита от коллизии: если оба порта пишут в один регистр, 
        // приоритет у АЛУ (we3), так как эта инструкция "моложе" по коду.
        if (we4 && a4 != 0 && (!we3 || a3 != a4)) 
            rf [a4] <= wd4;
            
        if (we3 && a3 != 0) 
            rf [a3] <= wd3;
    end

endmodule
