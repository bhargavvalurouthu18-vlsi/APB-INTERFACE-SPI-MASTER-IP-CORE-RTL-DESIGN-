module spi_shift_reg_tb();
	reg pclk;
	reg preset_n;
	reg ss_i;
	reg send_data_i;
	reg lsbfe_i;
	reg cpha_i;
	reg cpol_i;
	reg miso_receive_sclk_i;
	reg miso_receive_sclk0_i;
	reg mosi_send_sclk_i;
	reg mosi_send_sclk0_i;
	reg [7:0] data_mosi_i;
	reg miso_i;
	reg receive_data_i;
	
	wire mosi_o;
	wire [7:0] data_miso_o;
	
	reg miso_receive_sclk0_o,miso_receive_sclk_o;
	reg mosi_send_sclk_o,mosi_send_sclk0_o;
	
	spi_shift_reg DUT(.pclk(pclk),
		.preset_n(preset_n),
		.ss_i(ss_i),
		.send_data_i(send_data_i),
		.lsbfe_i(lsbfe_i),
		.cpha_i(cpha_i), 
		.cpol_i(cpol_i),
		.miso_receive_sclk_i(miso_receive_sclk_o), 
		.miso_receive_sclk0_i(miso_receive_sclk0_o), 
		.mosi_send_sclk_i(mosi_send_sclk_o), 
		.mosi_send_sclk0_i(mosi_send_sclk0_o),
		.data_mosi_i(data_mosi_i),
		.miso_i(miso_i),
		.receive_data_i(receive_data_i), 
		.mosi_o(mosi_o),
		.data_miso_o(data_miso_o)
		);

	reg spiswai_i;
	reg [1:0] spi_mode;
	reg [2:0] sppr_i,spr_i;
	reg sclk_o;
	wire [11:0] baudrateDivisor;
	reg [11:0] count_sclk;
	wire pre_clk;
	integer i;

	assign pre_clk = cpol_i ? 1'b1:1'b0;
	assign baudrateDivisor = (sppr_i+1)*(2**(spr_i+1));

	always@(posedge pclk or negedge preset_n)
		begin 
			if(!preset_n)
				count_sclk <= 0;
			else if ((!ss_i) && (!spiswai_i) && ((spi_mode == 2'b00) || (spi_mode == 2'b01)))
				begin
					if((count_sclk == (baudrateDivisor/2)-1))
						count_sclk <= 0;
					else 
						count_sclk <= count_sclk+1'b1;
				end
			else 
				count_sclk <=12'd0;
		end

	always@(posedge pclk or negedge preset_n)
		begin
			if (!preset_n)
				sclk_o <= pre_clk;
			else if ((!ss_i) && (!spiswai_i) && ((spi_mode == 2'b00) || (spi_mode == 2'b01)))
				begin 
					if((count_sclk == (baudrateDivisor/2)-1))
						sclk_o <= ~sclk_o;
					else 
						sclk_o <= sclk_o;
				end
			else
				sclk_o <= pre_clk;
		end 

	always@(posedge pclk or negedge preset_n)
		begin
			if(!preset_n)
				begin
					mosi_send_sclk_o <= 0;
					mosi_send_sclk0_o <= 0;
				end
			else 
				begin
					if(cpol_i == cpha_i)
						begin
							if(!sclk_o)
								begin
									if(count_sclk == (baudrateDivisor/2)-2'd2)
										mosi_send_sclk_o <= 1'b1;
									else
										mosi_send_sclk_o <= 1'b0;
								end		
							else
								mosi_send_sclk_o <= 1'b0;
						end
					else if (cpol_i != cpha_i)
						begin
							if(sclk_o)
								begin
									if(count_sclk == (baudrateDivisor/2)-2'd2)
										mosi_send_sclk0_o <= 1'b1;
									else
										mosi_send_sclk0_o <= 1'b0;
								end		
							else
								mosi_send_sclk0_o <= 1'b0;
						end
					else	
						begin
							mosi_send_sclk_o <= 0;
							mosi_send_sclk0_o <= 0;
						end
				end
		end

	always@(posedge pclk or negedge preset_n)
		begin
			if(!preset_n)
				begin
					miso_receive_sclk_o <= 0;
					miso_receive_sclk0_o <= 0;
				end
			else 
				begin
					if(cpol_i == cpha_i)
						begin
							if(!sclk_o)
								begin
									if(count_sclk == (baudrateDivisor/2)-2'd1)
										miso_receive_sclk_o <= 1'b1;
									else
										miso_receive_sclk_o<= 1'b0;
								end		
							else
								miso_receive_sclk_o <= 1'b0;
						end
					else if (cpol_i != cpha_i)
						begin
							if(sclk_o)
								begin
									if(count_sclk == (baudrateDivisor/2)-2'd1)
										miso_receive_sclk0_o <= 1'b1;
									else
										miso_receive_sclk0_o <= 1'b0;
								end		
							else
								miso_receive_sclk0_o <= 1'b0;
						end
					else	
						begin
							miso_receive_sclk_o <= 0;
							miso_receive_sclk0_o <= 0;
						end
				end
		end
			
	always
		begin
			pclk = 1'b1;
			#5;
			pclk = 1'b0;
			#5;
		end
		
	task initialise();
		begin
			{cpol_i, cpha_i, ss_i,send_data_i,receive_data_i,data_mosi_i,miso_i,lsbfe_i,sclk_o, miso_receive_sclk_i,spiswai_i,
						miso_receive_sclk0_i,
						mosi_send_sclk_i,
						mosi_send_sclk0_i} = 1'b0;
		end
	endtask
	
	task reset();
		begin
			@(negedge pclk)
			preset_n = 1'b0;
			@(negedge pclk)
			@(negedge pclk)
			@(negedge pclk)
			preset_n = 1'b1;
		end
	endtask
			
	task st(input a,b);
		begin
			cpha_i = a;
			cpol_i = b;
			ss_i = 1'b0;
			spi_mode = 2'b01;
			sppr_i = 3'b001;
			spr_i = 3'b001;
		end
	endtask	
	
	task send(input[7:0] l);
		begin
			send_data_i = 1'b1;
			
			@(negedge sclk_o)
			data_mosi_i = l;
			
			@(posedge sclk_o)
			send_data_i = 1'b0;

			if(cpol_i == cpha_i)
				begin
					repeat(8)
						@(posedge mosi_send_sclk_o);
					@(posedge pclk);
					#1;
					ss_i = 1'b1;
				end
			else
				begin
					repeat(8)
						@(posedge mosi_send_sclk0_o);
					@(posedge pclk);
					#1;
					ss_i = 1'b1;
				end
		end
	endtask
	
	task receive;
		begin
			miso_i = 1;
			for(i=0;i<8;i=i+1)
				@(negedge sclk_o)
				miso_i=~miso_i;
		end
	endtask
	
	initial
		begin
			reset;
			initialise;
			st(0,1);
			
			fork
				send(8'd7);
				receive();
			join
			
			receive_data_i = 1'b1;
			#1500 $finish;
		end
endmodule