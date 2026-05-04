//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module one_bit_wide_shift_register_with_reset
# (
    parameter depth = 8
)
(
    input  clk,
    input  rst,
    input  in_data,
    output out_data
);
    logic [depth - 1:0] data;

    always_ff @ (posedge clk)
        if (rst)
            data <= '0;
        else
            data <= { data [depth - 2:0], in_data };

    assign out_data = data [depth - 1];

endmodule

//----------------------------------------------------------------------------

module shift_register
# (
    parameter width = 8, depth = 8
)
(
    input                clk,
    input  [width - 1:0] in_data,
    output [width - 1:0] out_data
);
    logic [width - 1:0] data [0:depth - 1];

    always_ff @ (posedge clk)
    begin
        data [0] <= in_data;

        for (int i = 1; i < depth; i ++)
            data [i] <= data [i - 1];
    end

    assign out_data = data [depth - 1];

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module shift_register_with_valid
# (
    parameter width = 8, depth = 8
)
(
    input                clk,
    input                rst,

    input                in_vld,
    input  [width - 1:0] in_data,

    output               out_vld,
    output [width - 1:0] out_data
);

    // Task:
    //
    // Implement a variant of a shift register module
    // that moves a transfer of data only if this transfer is valid.
    
    generate
        if (depth == 0) begin
            // Если глубина 0, соединяем вход с выходом напрямую
            assign out_vld  = in_vld;
            assign out_data = in_data;
        end else begin
            // Объявление внутренних регистров (памяти)
            logic [depth - 1:0]              vld_pipe;
            logic [depth - 1:0][width - 1:0] data_pipe;

            always_ff @(posedge clk) begin
                if (rst) begin
                    vld_pipe  <= '0;
                    data_pipe <= '0;
                end else begin
                    // 1. Сдвиг сигнала Valid (происходит всегда)
                    // Загружаем вход в нулевую стадию
                    vld_pipe[0] <= in_vld;
                    
                    // Сдвигаем по цепочке: [0]->[1]->...
                    for (int i = 1; i < depth; i++) begin
                        vld_pipe[i] <= vld_pipe[i-1];
                    end

                    // 2. Сдвиг Данных (Data Gating - только при валидности)
                    
                    // Входная стадия обновляется, только если вход валиден
                    if (in_vld) begin
                        data_pipe[0] <= in_data;
                    end

                    // Остальные стадии обновляются, только если предыдущая стадия была валидна
                    for (int i = 1; i < depth; i++) begin
                        if (vld_pipe[i-1]) begin
                            data_pipe[i] <= data_pipe[i-1];
                        end
                    end
                end
            end

            // Подключение выходов к последней стадии конвейера
            assign out_vld  = vld_pipe[depth - 1];
            assign out_data = data_pipe[depth - 1];
        end
    endgenerate

endmodule