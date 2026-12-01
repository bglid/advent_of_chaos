module histogram (
    input wire [15:0] file_input,
    input wire valid,
    input wire input_done,
    input clk,
    input reset,
    input wire [15:0] read_addr,
    output wire [15:0] read_count,
    output wire res
);

  reg [15:0] histogram[65536];
  integer i;
  reg [15:0] idx;

  // using a clock edge tto update the histogram
  always @(posedge clk) begin
    if (reset) begin
      idx <= 0;
      for (i = 0; i < 65536; i = i + 1) begin
        histogram[i] <= 0;
      end

    end else if (!input_done && valid) begin
      histogram[file_input] <= histogram[file_input] + 1;
      idx <= idx + 1;
    end

  end

  assign read_count = histogram[read_addr];
  assign res = !reset && (input_done == 1);


endmodule

module solver (
    input wire clk,
    input wire reset,
    input wire histogram_done,
    input wire [15:0] read_count,
    output reg [15:0] read_addr,
    output [63:0] max_val,
    output [63:0] min_val,
    output reg done
);

  reg [15:0] count_max1, count_max2, count_max3;
  reg [15:0] max1, max2, max3;

  reg [15:0] count_min1, count_min2, count_min3;
  reg [15:0] min1, min2, min3;

  always @(posedge clk) begin
    if (reset) begin
      read_addr <= 0;

      count_max1 <= 0;
      count_max2 <= 0;
      count_max3 <= 0;

      // for min, need to work backwards
      count_min1 <= 16'hFFFF;
      count_min2 <= 16'hFFFF;
      count_min3 <= 16'hFFFF;

      max1 <= 0;
      max2 <= 0;
      max3 <= 0;
      min1 <= 0;
      min2 <= 0;
      min3 <= 0;

      done <= 0;

    end else if (histogram_done && !done) begin
      // doing a compare of the counts
      if (read_count > count_max1) begin
        count_max3 <= count_max2;
        count_max2 <= count_max1;
        count_max1 <= read_count;

        max3 <= max2;
        max2 <= max1;
        max1 <= read_addr;

      end else if (read_count > count_max2) begin
        count_max3 <= count_max2;
        count_max2 <= read_count;

        max3 <= max2;
        max2 <= read_addr;
      end else if (read_count > count_max3) begin
        count_max3 <= read_count;
        max3 <= read_addr;
      end

      // looking at min
      // needs to be greater than 0 at least
      if (read_count != 0) begin
        if (read_count < count_min1) begin
          count_min3 <= count_min2;
          count_min2 <= count_min1;
          count_min1 <= read_count;

          min3 <= min2;
          min2 <= min1;
          min1 <= read_addr;

        end else if (read_count < count_min2) begin
          count_min3 <= count_min2;
          count_min2 <= read_count;

          min3 <= min2;
          min2 <= read_addr;
        end else if (read_count < count_min3) begin
          count_min3 <= read_count;
          min3 <= read_addr;
        end
      end


      // only need to check one register since they're the same size
      if (read_addr == 16'hFFFF) begin
        done <= 1;
      end else begin
        read_addr <= read_addr + 1;
      end

    end
  end

  assign max_val = max1 * max2 * max3;
  assign min_val = min1 * min2 * min3;

endmodule
