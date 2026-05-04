//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module convert_first_to_last_with_flow_control
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    output               up_ready,
    input                up_first,
    input  [width - 1:0] up_data,

    output               down_valid,
    input                down_ready,
    output               down_last,
    output [width - 1:0] down_data
);

    // Task:
    // Implement a module that converts 'first' input status signal
    // to the 'last' output status signal.
    //
    // The module should respect and set correct valid and ready signals
    // to control flow from the upstream and to the downstream.

// Буфер для хранения предыдущего (текущего на выдачу) токена
    reg               pending_valid;
    reg [width - 1:0] pending_data;

    
    assign down_valid = pending_valid & up_valid;
    assign down_data  = pending_data;
    
    assign down_last  = up_first;

    assign up_ready   = ~pending_valid | down_ready;

    // Сигнал успешной транзакции на входе
    wire up_hs = up_valid & up_ready;

    always @(posedge clock) begin
        if (reset) begin
            pending_valid <= 1'b0;
            pending_data  <= {width{1'b0}};
        end else begin
            
            if (up_hs) begin
                pending_valid <= 1'b1;
                pending_data  <= up_data;
            end
        end
    end
endmodule
