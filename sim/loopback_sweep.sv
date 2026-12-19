`timescale 1ns/1ps
module loopback_sweep;
  reg clk=0, rst=1, wr_en=0, rdy_clr=0;
  reg [7:0] data_in;
  wire [7:0] data_out;
  wire busy, rdy;
  integer i;
  uart_top dut(.clk(clk),.rst(rst),.wr_en(wr_en),.rdy_clr(rdy_clr),
               .data_in(data_in),.data_out(data_out),.busy(busy),.rdy(rdy));
  always #5 clk=~clk;
  initial begin
    #1000000;
    $fatal(1,"Timeout waiting for byte %0d",i);
  end
  initial begin
    repeat(3) @(negedge clk);
    rst=0;
    for(i=0;i<256;i=i+1) begin
      @(negedge clk);
      if (busy!==0 || rdy!==0) $fatal(1,"Not idle before %0d",i);
      data_in=i[7:0];
      wr_en=1;
      @(negedge clk);
      wr_en=0;
      if(busy!==1) $fatal(1,"No busy after write");
      wait(rdy===1);
      @(negedge clk);
      if(data_out!==i[7:0]) $fatal(1,"Expected %h, got %h",i[7:0],data_out);
      rdy_clr=1;
      @(negedge clk);
      rdy_clr=0;
      if(rdy!==0) $fatal(1,"Ready did not clear");
    end
    $display("PASS: 256 bytes, busy and ready handshakes");
    $finish;
  end
endmodule
