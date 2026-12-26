module serial_clk(preset_n, pclk, cpol_i, cpha_i, ss_i, spiswai_i, spi_mode_i, spr_i, sppr_i, sclk_o, miso_receive_sclk_o, miso_receive_sclk0_o, mosi_send_sclk_o, mosi_send_sclk0_o, baudratedivisor);
input preset_n,pclk,cpol_i,cpha_i,ss_i,spiswai_i;
input [1:0] spi_mode_i;
input [2:0] sppr_i,spr_i;
output reg miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o;
output reg sclk_o;
output [11:0] baudratedivisor;
reg [11:0] count_s ;
wire pre_clk;


assign pre_clk = cpol_i? 1'b1:1'b0;
assign baudratedivisor = (sppr_i+1)*(2**(spr_i+1));


/////// process for count_s

		always@(posedge pclk or negedge preset_n)
			begin 
				if(!preset_n)
					count_s <= 0;
				else if ((!ss_i) && (!spiswai_i) && ((spi_mode_i == 2'b00) || (spi_mode_i == 2'b01)))
					begin
						if((count_s == (baudratedivisor/2)-1))
							count_s <= 0;
						else 
							count_s <= count_s+1'b1;
					end
				else 
					count_s <=12'd0;
			end
			
///////// process for sclk_o

			
		always@(posedge pclk or negedge preset_n)
			begin
				if (!preset_n)
					sclk_o <= pre_clk;
				else if ((!ss_i) && (!spiswai_i) && ((spi_mode_i == 2'b00) || (spi_mode_i == 2'b01)))
					begin 
						if((count_s == (baudratedivisor/2)-1))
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
										if(count_s == (baudratedivisor/2)-2'd2)
											mosi_send_sclk_o <= 1'b1;
										else
											mosi_send_sclk_o <= 1'b0;
									end		
								else
									mosi_send_sclk_o <= 1'b0;
								
							end
						else if(cpol_i != cpha_i)
							begin
								if(sclk_o)
									begin
										if(count_s == (baudratedivisor/2)-2'd2)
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
										if(count_s == (baudratedivisor/2)-2'd1)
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
										if(count_s == (baudratedivisor/2)-2'd1)
											miso_receive_sclk0_o  <= 1'b1;
										else
											miso_receive_sclk0_o  <= 1'b0;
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
			
endmodule
			