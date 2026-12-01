module tb;

  reg clk;
  initial clk = 0;
  always #5 clk = ~clk;
  reg reset;

  wire [15:0] read_addr;
  wire [15:0] read_count;
  wire histogram_done;
  wire solver_done;
  wire [63:0] max_val;
  wire [63:0] min_val;

  integer fd;
  integer status;
  // 16 bit register to handle file inputs (luckily)
  reg [15:0] file_input;
  reg valid;
  initial valid = 0;
  reg input_done;
  initial input_done = 0;

  histogram h1 (
      .file_input(file_input),
      .valid(valid),
      .input_done(input_done),
      .clk(clk),
      .reset(reset),
      .read_addr(read_addr),
      .read_count(read_count),
      .res(histogram_done)
  );

  solver s1 (
      .clk(clk),
      .reset(reset),
      .histogram_done(histogram_done),
      .read_addr(read_addr),
      .read_count(read_count),
      .max_val(max_val),
      .min_val(min_val),
      .done(solver_done)
  );

  initial begin
    // opening the sample.txt file
    // fd = $fopen("sample.txt", "r");
    fd = $fopen("input.txt", "r");
    reset = 1;

    // file opening sanity
    if (fd == 0) begin
      $display("ERROR opening sample.txt");
      $finish;
    end else begin
      $display("Success opening sample.txt");
    end

    @(negedge clk);
    reset = 0;
    while (!$feof(
        fd
    )) begin
      @(negedge clk);
      status = $fscanf(fd, "%d", file_input);
      if (status != 1) begin
        valid = 1'b0;
      end else begin
        valid = 1'b1;
      end
    end

    input_done = 1'b1;
    $fclose(fd);


    wait (solver_done == 1'b1);
    $display("Result max: %d", max_val);
    $display("Result min: %d", min_val);
    $finish;
  end

endmodule
