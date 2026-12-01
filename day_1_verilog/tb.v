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
  integer i;
  reg [31:0] n;
  // 16 bit register to handle file inputs (luckily)
  reg [15:0] file_inputs[3000];  // testing 3000 elements arbitrarily

  histogram h1 (
      .file_input(file_inputs),
      .n(n),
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
    i = 0;
    reset = 1;

    // file opening sanity
    if (fd == 0) begin
      $display("ERROR opening sample.txt");
      $finish;
    end else begin
      $display("Success opening sample.txt");
    end

    // hardcoding for now... :(
    while (i < 3000 && $fscanf(
        fd, "%d", file_inputs[i]
    ) == 1) begin
      // $display("%d", file_inputs[i]);
      i = i + 1;
    end
    n = i;
    $fclose(fd);

    @(negedge clk);
    reset = 0;

    wait (solver_done == 1'b1);
    $display("Result max: %d", max_val);
    $display("Result min: %d", min_val);
    $finish;
  end


endmodule
