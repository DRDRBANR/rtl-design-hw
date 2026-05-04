`include "sr_cpu.svh"

module cpu_cluster
#(
    parameter nCPUs = 3
)
(
    input                        clk,      // clock
    input                        rst,      // reset

    input   [nCPUs - 1:0][31:0]  rstPC,    // program counter set on reset
    input   [nCPUs - 1:0][ 4:0]  regAddr,  // debug access reg address
    output  [nCPUs - 1:0][31:0]  regData   // debug access reg data
);

    // Запакованные массивы для надежной работы в Icarus Verilog
    wire [nCPUs - 1:0][31:0] imAddr;
    wire [nCPUs - 1:0]       imDataVld;
    wire [31:0]              imData;

    // 1. Генерация 3-х процессоров
    genvar i;
    generate
        for (i = 0; i < nCPUs; i++) begin : cpus
            sr_cpu cpu_inst (
                .clk       ( clk ),
                .rst       ( rst ),
                .rstPC     ( rstPC[i] ),
                .imAddr    ( imAddr[i] ),
                .imData    ( imData ),
                .imDataVld ( imDataVld[i] ),
                .regAddr   ( regAddr[i] ),
                .regData   ( regData[i] )
            );
        end
    endgenerate

    // 2. Арбитр (Round-Robin)
    wire [7:0] req = 8'b0000_0111; // Все 3 ядра всегда готовы читать
    wire [7:0] gnt;

    round_robin_arbiter_8 arbiter (
        .clk ( clk ),
        .rst ( rst ),
        .req ( req ),
        .gnt ( gnt )
    );

    // Выдаем сигнал Valid только победителю арбитража и только когда нет сброса
    assign imDataVld[0] = gnt[0] & ~rst;
    assign imDataVld[1] = gnt[1] & ~rst;
    assign imDataVld[2] = gnt[2] & ~rst;

    // 3. Мультиплексор адреса памяти
    localparam ROM_SIZE = 1024;
    localparam ADDR_W   = $clog2(ROM_SIZE);

    logic [ADDR_W - 1:0] rom_addr;

    always_comb begin
        rom_addr = '0;
        if      (gnt[0]) rom_addr = imAddr[0][ADDR_W-1:0];
        else if (gnt[1]) rom_addr = imAddr[1][ADDR_W-1:0];
        else if (gnt[2]) rom_addr = imAddr[2][ADDR_W-1:0];
    end

    // 4. Общая память
    instruction_rom #(
        .SIZE(ROM_SIZE)
    ) shared_rom (
        .a  ( rom_addr ),
        .rd ( imData )
    );

endmodule