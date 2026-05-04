module put_in_order
# (
    parameter width    = 16,
              n_inputs = 4
)
(
    input                       clk,
    input                       rst,

    input  [ n_inputs - 1 : 0 ] up_vlds,
    input  [ n_inputs - 1 : 0 ]
           [ width    - 1 : 0 ] up_data,

    output                      down_vld,
    output [ width   - 1 : 0 ]  down_data
);

    // Task:
    //
    // Implement a module that accepts many outputs of the computational blocks
    // and outputs them one by one in order. Input signals "up_vlds" and "up_data"
    // are coming from an array of non-pipelined computational blocks.
    // These external computational blocks have a variable latency.
    //
    // The order of incoming "up_vlds" is not determent, and the task is to
    // output "down_vld" and corresponding data in a round-robin manner,
    // one after another, in order.
    //
    // Comment:
    // The idea of the block is kinda similar to the "parallel_to_serial" block
    // from Homework 2, but here block should also preserve the output order.

    // Внутренние регистры для логики
    logic                      down_vld_reg;
    logic [ width - 1 : 0 ]    down_data_reg;

    // Буферы + указатель
    logic [n_inputs - 1 : 0][width - 1 : 0] saved_data;
    logic [n_inputs - 1 : 0]                saved_vld;
    logic [$clog2(n_inputs) - 1 : 0]        current_idx;

    always_ff @(posedge clk) begin
        if (rst) begin
            saved_vld     <= '0;
            saved_data    <= '0;
            current_idx   <= '0;
            down_vld_reg  <= 1'b0;
            down_data_reg <= '0;
        end else begin
            // Сброс валидности на выходе 
            down_vld_reg <= 1'b0;

            // 1.Сохранение  
            for (int i = 0; i < n_inputs; i++) begin
                if (up_vlds[i]) begin
                    // Пришли данные — сохраняем
                    saved_data[i] <= up_data[i];
                    
                    // Если это не наша очередь -> в буфер
                    if (i != current_idx)
                        saved_vld[i] <= 1'b1;
                    // Если наша очередь -> сразу на выход (флаг не нужен)
                    else
                        saved_vld[i] <= 1'b0;
                end 
                else if (i == current_idx) begin
                    // Если мы в этом такте отдаем данные из буфера (или просто прошли мимо - буфер нужно очистить)
                    saved_vld[i] <= 1'b0;
                end
            end

            // 2.Выдача 
            
            // Если есть данные (в буфере или на входе) для текущего канала
            if (saved_vld[current_idx] || up_vlds[current_idx]) begin
                down_vld_reg <= 1'b1; // Пишем в регистр

                // Приоритет входу (bypass)
                if (up_vlds[current_idx])
                    down_data_reg <= up_data[current_idx]; // Пишем в регистр
                else
                    down_data_reg <= saved_data[current_idx]; // Пишем в регистр

                // Сдвигаем очередь
                if (current_idx == n_inputs - 1)
                    current_idx <= '0;
                else
                    current_idx <= current_idx + 1'b1;
            end
        end
    end

    // 3. Подключение регистров к выходным портам
    assign down_vld  = down_vld_reg;
    assign down_data = down_data_reg;

endmodule