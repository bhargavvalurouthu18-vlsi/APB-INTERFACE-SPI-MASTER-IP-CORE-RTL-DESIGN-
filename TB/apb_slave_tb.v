module apb_slave_tb();

    reg preset_n;
    reg pclk;
    reg [2:0] paddr_i;
    reg pwrite_i;
    reg psel_i;
    reg penable_i;
    reg [7:0] pwdata_i;
    reg ss_i;
    reg [7:0] miso_data_i;
    reg receive_data_i;
    reg tip_i;

    wire [7:0] prdata_o;
    wire mstr_o;
    wire cpol_o;
    wire cpha_o;
    wire lsbfe_o;
    wire spi_swai_o;
    wire [2:0] spr_o;
    wire [2:0] sppr_o;
    wire spi_interrupt_request_o;
    wire pready_o;
    wire pslverr_o;
    wire send_data_o;
    wire [7:0] mosi_data_o;
    wire [1:0] spi_mode_o;

    apb_slave dut(
        preset_n,
        pclk,
        paddr_i,
        pwrite_i,
        psel_i,
        penable_i,
        pwdata_i,
        ss_i,
        miso_data_i,
        receive_data_i,
        tip_i,
        prdata_o,
        mstr_o,
        cpol_o,
        cpha_o,
        lsbfe_o,
        spi_swai_o,
        spr_o,
        sppr_o,
        spi_interrupt_request_o,
        pready_o,
        pslverr_o,
        send_data_o,
        mosi_data_o,
        spi_mode_o
    );

    always begin
        pclk = 1'b0;
        #5;
        pclk = 1'b1;
        #5;
    end

    task initialise;
    begin
        paddr_i = 3'b000;
        pwrite_i = 1'b0;
        psel_i = 1'b0;
        penable_i = 1'b0;
        pwdata_i = 8'b0;
        ss_i = 1'b1;
        miso_data_i = 8'b0;
        receive_data_i = 1'b0;
        tip_i = 1'b0;
    end
    endtask

    task reset;
    begin
        @(negedge pclk);
        preset_n = 1'b0;
        @(negedge pclk);
        preset_n = 1'b1;
    end
    endtask

    task write(input [2:0] addr, input [7:0] data);
    begin
        @(negedge pclk);
        paddr_i = addr;
        pwrite_i = 1'b1;
        psel_i = 1'b1;
        penable_i = 1'b0;
        pwdata_i = data;
        tip_i = 1'b1;

        @(negedge pclk);
        penable_i = 1'b1;

        @(negedge pclk);
        tip_i = 1'b0;
        penable_i = 1'b0;
        psel_i = 1'b0;
        pwrite_i = 1'b0;
		@(negedge pclk)
		receive_data_i =1;
		@(negedge pclk)
		receive_data_i = 0;
    end
    endtask

    task read(input [2:0] addr);
    begin
        @(negedge pclk);
        paddr_i = addr;
        pwrite_i = 1'b0;
        psel_i = 1'b1;
        penable_i = 1'b0;
        tip_i = 1'b1;

        @(negedge pclk);
        penable_i = 1'b1;

        @(negedge pclk);
        tip_i = 1'b0;
        penable_i = 1'b0;
        psel_i = 1'b0;
    end
    endtask

    task miso_receive(input [7:0] data);
    begin
        @(negedge pclk);
        psel_i = 1'b0;
        penable_i = 1'b0;
        pwrite_i = 1'b0;
        tip_i = 1'b1;
        miso_data_i = data;
        receive_data_i = 1'b1;

        @(negedge pclk);
        tip_i = 1'b0;
        receive_data_i = 1'b0;
    end
    endtask

    initial begin
        preset_n = 1'b1;
        initialise();
        reset();

        write(3'b000, 8'hD4);
        write(3'b001, 8'h10);
        write(3'b010, 8'h25);
        write(3'b101, 8'hA5);

        read(3'b000);
        read(3'b001);
        read(3'b010);
        read(3'b011);
        read(3'b101);

        miso_receive(8'h3C);
        miso_receive(8'h96);

        read(3'b101);

        #20;
        $finish;
    end

endmodule