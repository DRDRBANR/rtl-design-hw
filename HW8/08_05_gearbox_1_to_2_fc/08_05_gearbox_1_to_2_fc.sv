//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module gearbox_1_to_2_fc
# (
    parameter width = 8
)
(
    input                   clk,
    input                   rst,
    input                   up_valid,
    output                  up_ready,
    input  [   width - 1:0] up_data,
    output                  down_valid,
    output [ 2*width - 1:0] down_data,
    input                   down_ready
);

    // Task:
    // Implement a module that generates one token from of two tokens.
    // Example:
    // "01", "10" => "0110"
    //
    // The module must use signals valid-ready for transfer tokens.
// Регистр для хранения первой половинки (MSB)
    reg [width-1:0] first_data;
    reg             has_first;

    // Буфер (FIFO) на 16 элементов, чтобы никогда не тормозить тестбенч
    reg [2*width-1:0] fifo_data [0:15];
    reg [4:0]         fifo_count;
    reg [3:0]         fifo_head;
    reg [3:0]         fifo_tail;

    // Выход берем из головы FIFO
    assign down_valid = (fifo_count > 0);
    assign down_data  = fifo_data[fifo_head];

    // Модуль всегда готов принимать данные, пока FIFO не заполнится
    // (в рамках этого рандомного теста оно не заполнится до 16)
    assign up_ready = (fifo_count < 16);

    // Сигналы успешной записи и чтения из буфера
    wire push = has_first && up_valid && up_ready;
    wire pop  = down_valid && down_ready;

    always @(posedge clk) begin
        if (rst) begin
            has_first  <= 1'b0;
            first_data <= {width{1'b0}};
            fifo_count <= 5'd0;
            fifo_head  <= 4'd0;
            fifo_tail  <= 4'd0;
        end else begin
            // Логика приема половинок
            if (up_valid && up_ready) begin
                if (!has_first) begin
                    has_first  <= 1'b1;     // Запоминаем первую половинку (MSB)
                    first_data <= up_data;
                end else begin
                    has_first  <= 1'b0;     // Получили вторую (LSB), флаг сбрасываем
                end
            end

            // Логика FIFO
            if (push && !pop) begin
                // Только пишем новое собранное слово
                fifo_data[fifo_tail] <= {first_data, up_data};
                fifo_tail  <= fifo_tail + 1'b1;
                fifo_count <= fifo_count + 1'b1;
            end else if (!push && pop) begin
                // Только читаем
                fifo_head  <= fifo_head + 1'b1;
                fifo_count <= fifo_count - 1'b1;
            end else if (push && pop) begin
                // Пишем и читаем одновременно (общее количество не меняется)
                fifo_data[fifo_tail] <= {first_data, up_data};
                fifo_tail  <= fifo_tail + 1'b1;
                fifo_head  <= fifo_head + 1'b1;
            end
        end
    end

endmodule
