module apb_slave_interface_tb();
	reg pclk,preset_n,pwrite_i,psel_i,penable_i,ss_i,receive_data_i,tip_i;
	reg [2:0]paddr_i;
	reg [7:0]pwdata_i,miso_data_i;
	
	wire  mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,pready_o,pslverr_o;
	wire send_data_o,spi_interrupt_request_o;
	wire  [7:0]prdata_o;
	wire  [7:0]mosi_data_o;
	wire  [2:0]sppr_o,spr_o;
	wire  [1:0]spi_mode_o;
	
	apb_slave_interface dut(
							pclk,preset_n,pwrite_i,psel_i,penable_i,ss_i,receive_data_i,tip_i,
							paddr_i,
							pwdata_i,miso_data_i,
							mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,pready_o,pslverr_o,
							send_data_o,spi_interrupt_request_o,
							prdata_o,
							mosi_data_o,
							sppr_o,spr_o,
							spi_mode_o);
							
	always
		begin
			pclk=1;
			#5;
			pclk=~pclk;
			#5;
		end
		
	task initilise;
		begin	
			{pwrite_i,psel_i,penable_i,ss_i,receive_data_i,tip_i,paddr_i,pwdata_i,miso_data_i}=0;
		end
	endtask
	
	task reset;
		begin
			@(negedge pclk)
			preset_n=0;
			@(negedge pclk)
			preset_n=1;
		end
	endtask
	
	task write_stim(input [2:0]wa,input [7:0]data);
		begin
			ss_i=0;
			@(negedge pclk) 
			paddr_i=wa;
			pwdata_i=data;
			
			
			tip_i=1;
			receive_data_i=0;
			psel_i=1;
			pwrite_i=1;
			penable_i=0;
		
			@(negedge pclk)
			psel_i=1'b1;
			penable_i=1;
			@(negedge pclk)
			psel_i=0;
			penable_i=0;	
		end
	endtask
	
	task read_stim(input [2:0]ra);
			//input [7:0]b,c);
		begin
			@(negedge pclk)
			ss_i=0;
			paddr_i=ra;
			receive_data_i=1;
			psel_i=1;
			pwrite_i=0;
			penable_i=0;
			tip_i=0; //0
			@(negedge pclk)
			
			penable_i=1;
			psel_i=1'b1;
			//pwdata_i=b;
			//miso_data_i=c;
			@(negedge pclk)	
			psel_i=1'b0;
			penable_i=1'b0;
			end
	endtask

	task slave_stim(input [7:0]miso,input [2:0]ma);
		begin
			@(negedge pclk) 
			paddr_i=ma;
			miso_data_i=miso;
			receive_data_i=1'b1;
		end
	endtask
	
	
	initial 
		begin
			initilise;
			reset;
			
			write_stim(3'b000,8'b11110011);//CR1 configuration 
			
			write_stim(3'b001,8'b00101001);//CR2 configuration
			
			write_stim(3'b010,8'b0001_0001);//BR configuration
			
			write_stim(3'b101,8'b11111111);// Data register
			
			read_stim(3'b010 );
			
			slave_stim(8'd7,3'b101);
			
			read_stim(3'b101);
	
		end
		
	initial 	
		begin
			$monitor("value of pwdata_i=%b,prdata_o=%b",pwdata_i,prdata_o);
		end
endmodule
