//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module mux_2_1
(
  input  [3:0] d0, d1,
  input        sel,
  output [3:0] y
);

  assign y = sel ? d1 : d0;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module mux_4_1
(
  input  [3:0] d0, d1, d2, d3,
  input  [1:0] sel,
  output [3:0] y
);

  // Task:
  // Implement mux_4_1 using three instances of mux_2_1
  
  wire [3:0] y01; // select do d1 sel by [0]
  wire [3:0] y23; // select d2 d3 sel by [0] 

  mux_2_1 mux_0_1(
    .d0   (d0),
    .d1   (d1),
    .sel  (sel[0]),
    .y    (y01)
  );

  mux_2_1 mux_2_3(
    .d0   (d2),
    .d1   (d3),
    .sel  (sel[0]),
    .y    (y23)
  );

  mux_2_1 mux_top(
    .d0   (y01),
    .d1   (y23),
    .sel  (sel[1]),
    .y    (y)  
  );
endmodule
