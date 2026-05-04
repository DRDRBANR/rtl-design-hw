//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_to_parallel
# (
    parameter width = 8
)
(
    input                      clk,
    input                      rst,

    input                      serial_valid,
    input                      serial_data,

    output logic               parallel_valid,
    output logic [width - 1:0] parallel_data
);
    // Task:
    // Implement a module that converts single-bit serial data to the multi-bit parallel value.
    //
    // The module should accept one-bit values with valid interface in a serial manner.
    // After accumulating 'width' bits and receiving last 'serial_valid' input,
    // the module should assert the 'parallel_valid' at the same clock cycle
    // and output 'parallel_data' value.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.

        // Сдвиговый регистр для накопления сериал-битов
    logic [width - 1:0] shift_reg;

    // Счётчик количества уже принятых валидных бит
    localparam int CNT_W = (width <= 1) ? 1 : $clog2(width);
    logic [CNT_W-1:0] bit_cnt;

    always_ff @(posedge clk) begin
        if (rst) begin
            shift_reg       <= '0;
            bit_cnt         <= '0;
            parallel_valid  <= 1'b0;
            parallel_data   <= '0;
        end else begin
            // по умолчанию параллельный результат не валиден
            parallel_valid <= 1'b0;

            if (serial_valid) begin
                // Сдвигаем влево, младший бит — свежий serial_data.
                // В итоге первый пришедший бит окажется в MSB.
                shift_reg <= {serial_data, shift_reg[width-1:1]};

                if (bit_cnt == width-1) begin
                    // Набрано width бит: текущий serial_data уже вошёл в shift_reg
                    parallel_data  <= {serial_data, shift_reg[width-1:1]};
                    parallel_valid <= 1'b1;   // валидно на этом же такте
                    bit_cnt        <= '0;     // начинаем следующий набор
                end 
                else begin
                    bit_cnt <= bit_cnt + 1'b1;
                end
            end
            // если serial_valid = 0 — ничего не делаем, просто ждём следующего бита
        end
    end

endmodule
