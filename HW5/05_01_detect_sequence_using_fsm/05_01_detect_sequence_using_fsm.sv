//----------------------------------------------------------------------------
// Example
//----------------------------------------------------------------------------

module detect_4_bit_sequence_using_fsm
(
  input  clk,
  input  rst,
  input  a,
  output detected
);

  // Detection of the "1010" sequence

  // States (F — First, S — Second)
  enum logic[2:0]
  {
     IDLE = 3'b000,
     F1   = 3'b001,
     F0   = 3'b010,
     S1   = 3'b011,
     S0   = 3'b100
  }
  state, new_state;

  // State transition logic
  always_comb
  begin
    new_state = state;

    // This lint warning is bogus because we assign the default value above
    // verilator lint_off CASEINCOMPLETE

    case (state)
      IDLE: if (  a) new_state = F1;
      F1:   if (~ a) new_state = F0;
      F0:   if (  a) new_state = S1;
            else     new_state = IDLE;
      S1:   if (~ a) new_state = S0;
            else     new_state = F1;
      S0:   if (  a) new_state = S1;
            else     new_state = IDLE;
    endcase

    // verilator lint_on CASEINCOMPLETE

  end

  // Output logic (depends only on the current state)
  assign detected = (state == S0);

  // State update
  always_ff @ (posedge clk)
    if (rst)
      state <= IDLE;
    else
      state <= new_state;

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module detect_6_bit_sequence_using_fsm
(
  input  clk,
  input  rst,
  input  a,
  output detected
);

  // Task:
  // Implement a module that detects the "110011" input sequence

  // States definition representing the progress of matching "110011"
  enum logic[2:0]
  {
      IDLE      = 3'b000, // No sequence detected
      S_1       = 3'b001, // Detected "1"
      S_11      = 3'b010, // Detected "11"
      S_110     = 3'b011, // Detected "110"
      S_1100    = 3'b100, // Detected "1100"
      S_11001   = 3'b101, // Detected "11001"
      S_110011  = 3'b110  // Detected "110011" (Target)
  }
  state, new_state;

  // State transition logic
  always_comb
  begin
    new_state = state;

    // verilator lint_off CASEINCOMPLETE

    case (state)
      IDLE:     if ( a) new_state = S_1;
      
      S_1:      if ( a) new_state = S_11;
                else    new_state = IDLE; // got 10... reset

      S_11:     if (~a) new_state = S_110;
                else    new_state = S_11; // got 111... stay in 11 (overlap)

      S_110:    if (~a) new_state = S_1100;
                else    new_state = S_1;  // got 1101... current 1 is start of new seq

      S_1100:   if ( a) new_state = S_11001;
                else    new_state = IDLE; // got 11000... reset

      S_11001:  if ( a) new_state = S_110011;
                else    new_state = IDLE; // got 110010... reset

      S_110011: if ( a) new_state = S_11;   // got ...110011[1] -> overlaps with start (11)
                else    new_state = S_110;  // got ...110011[0] -> overlaps with start (110)
    endcase

    // verilator lint_on CASEINCOMPLETE
  end

  // Output logic: Signal is high when we are in the final state
  assign detected = (state == S_110011);

  // State update
  always_ff @ (posedge clk)
    if (rst)
      state <= IDLE;
    else
      state <= new_state;

endmodule
