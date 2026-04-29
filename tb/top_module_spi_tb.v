`timescale 1ms/1ms
module top_module_spi_tb();
reg pclk,presetn,pwrite_i,psel_i,penable_i,miso_i;
reg [2:0]paddr_i;
reg [7:0]pwdata_i;
wire ss_o,sclk_o,spi_interrupt_request_o,mosi_o,pready_o,pslverr_o;
wire [7:0]prdata_o;
parameter t=40;
integer i;
top_module_spi DUT(pclk,presetn,paddr_i,pwrite_i,psel_i,penable_i,pwdata_i,miso_i,ss_o,sclk_o,spi_interrupt_request_o,mosi_o,prdata_o,pready_o,pslverr_o);

initial
begin
	pclk=1'b0;
	forever #(t/2) pclk=~pclk;
end

task reset();
	begin
		@(negedge pclk)
		presetn=1'b0;
		@(negedge pclk)
		presetn=1'b1;
	end
endtask

task initialize();
	begin
		pclk=1'b0;
		presetn=1'b0;
		paddr_i=3'b000;
		pwrite_i=1'b0;
		psel_i=1'b0;
		penable_i=1'b0;
		pwdata_i=1'b0;
		miso_i=1'b0;
	end
endtask


task configure_write(input [2:0]addr,input [7:0]data);
	begin
		@(negedge pclk)
		psel_i=1'b1;
		penable_i=1'b0;
		pwdata_i=data;
		paddr_i=addr;
		pwrite_i=1'b1;
		@(negedge pclk)
		penable_i=1'b1;
		wait(!pready_o)
		@(negedge pclk)
		penable_i=1'b0;
		psel_i=1'b0;
	end
endtask

task configure_read(input [2:0]rd_addr);
	begin
		@(negedge pclk)
		psel_i=1'b1;
		penable_i=1'b0;
		paddr_i=rd_addr;
		pwrite_i=1'b0;
		@(negedge pclk)
		penable_i=1'b1;
		wait(!pready_o)
		@(negedge pclk)
		psel_i=1'b0;
		penable_i=1'b0;
	end
endtask
/*task configure_miso_write(input [2:0]addr,input d);
	begin
		@(negedge pclk)
		psel_i=1'b1;
		penable_i=1'b0;
		miso_i=d;
		paddr_i=addr;
		pwrite_i=1'b1;
		@(negedge pclk)
		penable_i=1'b1;
		wait(!pready_o)
		@(negedge pclk)
		penable_i=1'b0;
		psel_i=1'b0;
	end
endtask*/

task configure_miso_write(input [7:0]d);
begin
	wait(~ss_o)
	for(i=7;i>=0;i=i-1)
		begin
			@(posedge sclk_o)
			miso_i=d[i];
		end
end
endtask


initial
begin
	initialize();
	reset();
	configure_write(3'b010,8'h01);//br
	#100;
	configure_write(3'b000,8'b0101_1100);//cr1
	#100;
	configure_write(3'b001,8'b0000_0000);//cr2
	#100;
	configure_write(3'b101,8'b1010_1010);//dr
	#100;
	configure_miso_write(8'b1111_0101);
	configure_read(3'b011);//sr
	configure_read(3'b011);
	configure_read(3'b011);
	configure_read(3'b011);
	configure_read(3'b011);
	
	
end

endmodule

