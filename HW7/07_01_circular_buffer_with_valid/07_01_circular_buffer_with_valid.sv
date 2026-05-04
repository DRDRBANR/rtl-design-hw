//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module one_bit_wide_circular_buffer
# (
    parameter depth = 8
)
(
    input  clk,
    input  rst,

    input  in_data,
    output out_data
);

    localparam pointer_width = $clog2 (depth);
    localparam [pointer_width - 1:0] max_ptr = pointer_width' (depth - 1);

    logic [pointer_width - 1:0] ptr;

    always_ff @ (posedge clk or posedge rst)
        if (rst)
            ptr <= '0;
        else
            ptr <= ( ptr == max_ptr ) ? '0 : ptr + 1'b1;

    //------------------------------------------------------------------------

    logic [depth - 1:0] data;

    always_ff @ (posedge clk or posedge rst)
        if (rst)
            data <= '0;
        else
            data [ptr] <= in_data;

    assign out_data = data [ptr];

endmodule

//----------------------------------------------------------------------------

module circular_buffer
# (
    parameter width = 8, depth = 8
)
(
    input                clk,
    input                rst,

    input  [width - 1:0] in_data,
    output [width - 1:0] out_data
);

    localparam pointer_width = $clog2 (depth);
    localparam [pointer_width - 1:0] max_ptr = pointer_width' (depth - 1);

    logic [pointer_width - 1:0] ptr;

    always_ff @ (posedge clk or posedge rst)
        if (rst)
            ptr <= '0;
        else
            ptr <= ( ptr == max_ptr ) ? '0 : ptr + 1'b1;

    //------------------------------------------------------------------------

    logic [width - 1:0] data [0: depth - 1];

    always_ff @ (posedge clk)
        data [ptr] <= in_data;

    assign out_data  = data [ptr];

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module circular_buffer_with_valid
# (
    parameter width = 8, depth = 8
)
(
    input                clk,
    input                rst,

    input                in_valid,
    input  [width - 1:0] in_data,

    output               out_valid,
    output [width - 1:0] out_data
);

    // Task:
    // Implement a variant of a circular buffer module
    // with support for valid interface. A module should move
    // the pointer only in cases of valid data transfer.

// Сдвиговый регистр для сигнала valid.
    // Задерживает in_valid ровно на 'depth'.
    logic [depth - 1:0] valid_sr;

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            valid_sr <= '0;
        else
            valid_sr <= {valid_sr[depth - 2:0], in_valid};
    end

    assign out_valid = valid_sr[depth - 1];

    // Определение параметров указателей
    localparam pointer_width = $clog2 (depth);
    localparam [pointer_width - 1:0] max_ptr = pointer_width'(depth - 1);

    // Указатель записи (двигается когда есть входные данные)
    logic [pointer_width - 1:0] write_ptr;
    
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            write_ptr <= '0;
        else if (in_valid)
            write_ptr <= (write_ptr == max_ptr) ? '0 : write_ptr + 1'b1;
    end

    // Указатель чтения
    logic [pointer_width - 1:0] read_ptr;

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            read_ptr <= '0;
        else if (out_valid)
            read_ptr <= (read_ptr == max_ptr) ? '0 : read_ptr + 1'b1;
    end

    // Память кольцевого буфера
    logic [width - 1:0] data [0: depth - 1];

    always_ff @(posedge clk) begin
        if (in_valid)
            data[write_ptr] <= in_data;
    end

    // Данные на выход по указателю чтения
    assign out_data = data[read_ptr];

endmodule
