//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module round_robin_arbiter_with_2_requests
(
    input        clk,
    input        rst,
    input  [1:0] requests,
    output [1:0] grants
);
    // Task:
    // Implement a "arbiter" module that accepts up to two requests
    // and grants one of them to operate in a round-robin manner.
    //
    // The module should maintain an internal register
    // to keep track of which requester is next in line for a grant.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.
    //
    // Example:
    // requests -> 01 00 10 11 11 00 11 00 11 11
    // grants   -> 01 00 10 01 10 00 01 00 10 01
    // Внутренняя логика: кто сейчас первый по приоритету
    // 0 — сначала обслуживаем req[0], 1 — сначала req[1]
    logic        next_priority, next_priority_d;

    // Комбинционный вектор разрешений
    logic [1:0] grants_c;

    // Выводим комбинционный результат наружу (grants — wire по умолчанию)
    assign grants = grants_c;

    // Комбинционная логика арбитра
    always_comb begin
        // По умолчанию — никому не даём grant, приоритет не меняем
        grants_c        = 2'b00;
        next_priority_d = next_priority;

        case (requests)
            2'b01: begin
                // Запрашивает только 0-й
                grants_c        = 2'b01;
                next_priority_d = 1'b1;   // в следующий раз сначала 1-й
            end

            2'b10: begin
                // Запрашивает только 1-й
                grants_c        = 2'b10;
                next_priority_d = 1'b0;   // в следующий раз сначала 0-й
            end

            2'b11: begin
                // Оба запросили — применяем round-robin
                if (next_priority == 1'b0) begin
                    grants_c        = 2'b01; // сначала 0-й
                    next_priority_d = 1'b1;  // в следующий раз начать с 1-го
                end
                else begin
                    grants_c        = 2'b10; // сначала 1-й
                    next_priority_d = 1'b0;  // в следующий раз начать с 0-го
                end
            end

            default: begin
                // 2'b00 — запросов нет, состояние не меняем
                grants_c        = 2'b00;
                next_priority_d = next_priority;
            end
        endcase
    end

    // Регистр приоритета
    always_ff @(posedge clk) begin
        if (rst)
            next_priority <= 1'b0;   // при старте первым обслуживаем 0-й
        else
            next_priority <= next_priority_d;
    end

endmodule
