`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2025 10:08:32 PM
// Design Name: 
// Module Name: HDC_test
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////////
// Test Bench Signals
//////////////////////////////////////////////////////////////////////////////////
// Clock and Reset
bit clk = 0, reset_p = 0;
//Simulation output
bit led_1, switch_1;

bit[31:0]  addr, data, switch_state;


bit[31:0]  input_reg0              = 32'h0000_0000;

logic[31:0]  m_axis_output_tdata = 32'h0000_0000;
logic[3:0]   m_axis_output_tkeep  = 3'b000;
logic        m_axis_output_tlast  = 1'b0;
bit          m_axis_output_tready = 1'b0;
logic        m_axis_output_tvalid = 1'b0;

bit[31:0]    s_axis_input_tdata   = 32'h0000_0000;
bit[3:0]     s_axis_input_tkeep   = 3'b000;
bit          s_axis_input_tlast  = 1'b0;
logic        s_axis_input_tready  = 1'b0;
bit          s_axis_input_tvalid  = 1'b0;

// Memory array for storing data in the testbench
bit [31:0] i_memory [0:4096]; // Example size, adjust as needed
bit [31:0] binary_memory [0:4096]; // Example size, adjust as needed

module HDC_test();

design_1_wrapper DUT
(
    .clk               (clk),
    .reset            (reset_p),
    .input_reg0       (input_reg0),
    
    .m_axis_output_tdata(m_axis_output_tdata),
    .m_axis_output_tkeep(m_axis_output_tkeep),
    .m_axis_output_tlast(m_axis_output_tlast),
    .m_axis_output_tready(m_axis_output_tready),
    .m_axis_output_tvalid(m_axis_output_tvalid),

    .s_axis_input_tdata(s_axis_input_tdata),
    .s_axis_input_tkeep(s_axis_input_tkeep),
    .s_axis_input_tlast(s_axis_input_tlast),
    .s_axis_input_tready(s_axis_input_tready),
    .s_axis_input_tvalid(s_axis_input_tvalid)
);

// Generate the clock : 50 MHz    
always #10ns clk = ~clk;


localparam 
	inst_NOP     = 5'b00000,
	inst_BLD     = 5'b00001,
	inst_BSRT    = 5'b00010,
	inst_ILD     = 5'b00011,
	inst_ISRT    = 5'b00100,
	inst_XORLDA  = 5'b00101,
	inst_XORLDB  = 5'b00110,
	inst_XORSTR  = 5'b00111,
	inst_ROTLDB  = 5'b01000,
	inst_ROTLDS  = 5'b01001,
	inst_ROTSTR  = 5'b01010,
	inst_PSUMLDS = 5'b01011, 
	inst_PSUMSTR = 5'b01100,
    inst_MAJLDL  = 5'b01101,
    inst_MAJLDS  = 5'b01110,
    inst_MAJSTR  = 5'b01111,
    // MACRO
    inst_RTL     = 5'b10001,
    inst_XRL     = 5'b10000,
    inst_ACC     = 5'b10010,
    inst_BIN     = 5'b10011;
//////////////////////////////////////////////////////////////////////////////////
// Main Process
//////////////////////////////////////////////////////////////////////////////////
//
initial begin
    reset();

end
//
//////////////////////////////////////////////////////////////////////////////////
// The following part controls the AXI VIP. 
//It follows the "Usefull Coding Guidelines and Examples" section from PG267
//////////////////////////////////////////////////////////////////////////////////
//
// Step 3 - Declare the agent for the master VIP
int XORACC_count = 0;
int XORLOOP_count = 0;
int ROTLOOP_count = 0;
int BINARIZE_count = 0;
//
integer text_micro;
integer text_macro;
integer image_micro;
integer image_macro;
integer mixed_macro;
initial begin    
  text_micro = $fopen("C:/Users/mohse/OneDrive/Desktop/LASCAS2026/Text_Micro.csv", "w");
  text_macro = $fopen("C:/Users/mohse/OneDrive/Desktop/LASCAS2026/Text_Macro.csv", "w");
  image_micro = $fopen("C:/Users/mohse/OneDrive/Desktop/LASCAS2026/Image_Micro.csv", "w");
  image_macro = $fopen("C:/Users/mohse/OneDrive/Desktop/LASCAS2026/Image_Macro.csv", "w");
  mixed_macro = $fopen("C:/Users/mohse/OneDrive/Desktop/LASCAS2026/Mixed_Macro.csv", "w");
  $fwrite(text_micro, "row,\n");
  $fwrite(text_macro, "row,\n");
  $fwrite(image_micro,"row,\n");
  $fwrite(image_macro,"row,\n");
  $fwrite(mixed_macro,"");
    // Step 4 - Create a new agent

    //Wait for the reset to be released
end
localparam int print_instructions=0;

localparam int I=105;// Image size for (Omniglot) 105*105
localparam int QL=128;//Record Level vecotr Quantization factor
localparam int N=8;//N-Gram window size
localparam int T=1000;//Text size
localparam int SLICE_SIZE = 32;
localparam int DIMENSION_SIZE=8192;
task reset();
    
    //Assert the reset
    reset_p = 1;
    
    #340ns
    // Release the reset
    reset_p = 0;
    HDCA_reset();
    MIXED();
    //example_loop_test();
    
    example_image();
    XORACC_count = 0;
    XORLOOP_count = 0;
    ROTLOOP_count = 0;
    BINARIZE_count = 0;
    macro_image();
    $display("\nXORACC_count:%d\nXORLOOP_count:%d\nROTLOOP_count:%d\nBINARIZE_count:%d\n",XORACC_count,XORLOOP_count,ROTLOOP_count,BINARIZE_count);
    //NGRAM TEST
    example_hello_looped_4Gram_64bit();
    XORACC_count = 0;
    XORLOOP_count = 0;
    ROTLOOP_count = 0;
    BINARIZE_count = 0;
    loop_hello_4Gram_64bit();
    $display("\nXORACC_count:%d\nXORLOOP_count:%d\nROTLOOP_count:%d\nBINARIZE_count:%d\n",XORACC_count,XORLOOP_count,ROTLOOP_count,BINARIZE_count);
    data_generate(); 
    HDCA_start();
    $display("\nStart HDCA\n");
    write_instructions(128);
    write_binary(128);
endtask;





task automatic instructions();
    int i;
    i_memory[0] =   {inst_BLD,27'D0};
    i_memory[1] =   {inst_XORLDA,27'D0};
    i_memory[2] =   {inst_XORLDB,27'D1};
    i_memory[3] =   {inst_XORSTR,27'D31};
    i_memory[4] =   {inst_ROTLDB,27'D3};
    i_memory[5] =   {inst_ROTLDS,27'D1};
    i_memory[6] =   {inst_ROTLDS,27'D1};
    i_memory[7] =   {inst_ROTSTR,27'D1};
    i_memory[8] =   {inst_PSUMLDS,27'D31};
    i_memory[9] =   {inst_PSUMLDS,27'D31};
    i_memory[10] =  {inst_PSUMLDS,27'D31};
    i_memory[11] =  {inst_PSUMLDS,27'D31};
    i_memory[12] =  {inst_PSUMLDS,27'D31};
    i_memory[13] =  {inst_PSUMLDS,27'D31};
    i_memory[14] =  {inst_PSUMSTR,27'D0};
    i_memory[15] =  {inst_PSUMLDS,27'D31};
    i_memory[16] =  {inst_PSUMSTR,27'D1};
    i_memory[17] =  {inst_MAJLDL, 27'D3};
    i_memory[18] =  {inst_MAJLDS, 27'D0};
    i_memory[19] =  {inst_MAJSTR, 27'D3};
    for (i = 20; i < 64; i++) begin
        i_memory[i] =  {inst_NOP,27'D0};
    end
endtask

task automatic data_generate();
    int i;
    for (i = 0; i < 27; i++) begin
        binary_memory[i] = $urandom(); // Generate a random 32-bit value
    end
    for (i = 27; i < 128; i++) begin
        binary_memory[i] = 32'HFFFFFFFF;
    end
endtask


// Task to write AXI stream data to the input port (s_axis_input)
task automatic write_instructions(
    input int num_transactions // Number of transactions to write
);
    int i;
    begin
        for (i = 0; i < num_transactions; i++) begin
            // Load data from memory array into AXI stream signals
            s_axis_input_tdata = i_memory[i];
            s_axis_input_tkeep = 4'b1111; // Assume all bytes are valid
            s_axis_input_tlast = (i == num_transactions - 1); // Assert last signal on final transaction
            s_axis_input_tvalid = 1'b1;

            // Wait for DUT to be ready to accept data
            @(posedge clk);
            while (!s_axis_input_tready) @(posedge clk);

            // Deassert valid signal after transaction
            s_axis_input_tvalid = 1'b0;
        end
    end
endtask

// Task to write AXI stream data to the input port (s_axis_input)
task automatic write_binary(
    input int num_transactions // Number of transactions to write
);
    int i;
    begin
        for (i = 0; i < num_transactions; i++) begin
            // Load data from memory array into AXI stream signals
            s_axis_input_tdata = binary_memory[i];
            s_axis_input_tkeep = 4'b1111; // Assume all bytes are valid
            s_axis_input_tlast = (i == num_transactions - 1); // Assert last signal on final transaction
            s_axis_input_tvalid = 1'b1;

            // Wait for DUT to be ready to accept data
            @(posedge clk);
            while (!s_axis_input_tready) @(posedge clk);

            // Deassert valid signal after transaction
            s_axis_input_tvalid = 1'b0;
        end
    end
endtask

// Task to read AXI stream data from the output port (m_axis_output)
task automatic read_axi_stream(
    input int num_transactions // Number of transactions to read
);
    int i;
    begin
        for (i = 0; i < num_transactions; i++) begin
            // Wait for valid data from DUT
            @(posedge clk);
            while (!m_axis_output_tvalid) @(posedge clk);

            // Read data from AXI stream signals into memory array
            binary_memory[i] = m_axis_output_tdata;

            // Assert ready signal to acknowledge receipt of data
            m_axis_output_tready = 1'b1;

            // Deassert ready signal after transaction
            @(posedge clk);
            m_axis_output_tready = 1'b0;
        end
    end
endtask


//
//////////////////////////////////////////////////////////////////////////////////
// HDCA tasks
//////////////////////////////////////////////////////////////////////////////////
//
task HDCA_reset();
    input_reg0 = 32'h00000001;
    repeat(5) @(posedge clk);
    input_reg0 = 32'h00000000;
endtask;
task HDCA_start();
    @(posedge clk);
    input_reg0 = 32'h00000000;
    repeat(5)@(posedge clk);
    input_reg0 = 32'h00000002;
endtask;


//////////////////////////////////////////////////////////////////////////////////
// HDCA test
//////////////////////////////////////////////////////////////////////////////////

int inst_count = 0;
int cycle_count = 0;
// Individual instruction tasks
task automatic BLD(input int i, input int input_val);
    i_memory[i] = {inst_BLD, 27'(input_val)};
    if (print_instructions==1) $display("%d\tBLD\t%d\t%d",inst_count++,input_val,0);
    else inst_count++;
    cycle_count = cycle_count+0;
endtask

task automatic BSRT(input int i, input int input_val);
    i_memory[i] = {inst_BSRT, 27'(input_val)};
    if (print_instructions==1) $display("%d\tBSRT\t%d\t%d",inst_count++,input_val,0);
    else inst_count++;
    cycle_count = cycle_count+0;
endtask

task automatic ILD(input int i, input int input_val);
    i_memory[i] = {inst_ILD, 27'(input_val)};
    if (print_instructions==1) $display("%d\tILD\t%d\t%d",inst_count++,input_val,0);
    else inst_count++;
    cycle_count = cycle_count+0;
endtask

task automatic ISRT(input int i, input int input_val);
    i_memory[i] = {inst_ISRT, 27'(input_val)};
    if (print_instructions==1) $display("%d\tISRT\t%d\t%d",inst_count++,input_val,0);
    else inst_count++;
    cycle_count = cycle_count+0;
endtask

task automatic XORLDA(input int i, input int input_val);
    i_memory[i] = {inst_XORLDA, 27'(input_val)};
    if (print_instructions==1) $display("%d\tXORLDA\t%d\t%d",inst_count++,input_val,3);
    else inst_count++;
    cycle_count = cycle_count+3;
endtask

task automatic XORLDB(input int i, input int input_val);
    i_memory[i] = {inst_XORLDB, 27'(input_val)};
    if (print_instructions==1) $display("%d\tXORLDB\t%d\t%d",inst_count++,input_val,3);
    else inst_count++;
    cycle_count = cycle_count+3;
endtask

task automatic XORSTR(input int i, input int input_val);
    i_memory[i] = {inst_XORSTR, 27'(input_val)};
    if (print_instructions==1) $display("%d\tXORSTR\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic ROTLDB(input int i, input int input_val);
    i_memory[i] = {inst_ROTLDB, 27'(input_val)};
    if (print_instructions==1) $display("%d\tROTLDB\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic ROTLDS(input int i, input int input_val);
    i_memory[i] = {inst_ROTLDS, 27'(input_val)};
    if (print_instructions==1) $display("%d\tROTLDS\t%d\t%d",inst_count++,input_val,3);
    else inst_count++;
    cycle_count = cycle_count+3;
endtask

task automatic ROTSTR(input int i, input int input_val);
    i_memory[i] = {inst_ROTSTR, 27'(input_val)};
    if (print_instructions==1) $display("%d\tROTSTR\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic PSUMLDS(input int i, input int input_val);
    i_memory[i] = {inst_PSUMLDS, 27'(input_val)};
    if (print_instructions==1) $display("%d\tPSUMLDS\t%d\t%d",inst_count++,input_val,3);
    else inst_count++;
    cycle_count = cycle_count+3;
endtask

task automatic PSUMSTR(input int i, input int input_val);
    i_memory[i] = {inst_PSUMSTR, 27'(input_val)};
    if (print_instructions==1) $display("%d\tPSUMSTR\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic MAJLDL(input int i, input int input_val);
    i_memory[i] = {inst_MAJLDL, 27'(input_val)};
    if (print_instructions==1) $display("%d\tMAJLDL\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic MAJLDS(input int i, input int input_val);
    i_memory[i] = {inst_MAJLDS, 27'(input_val)};
    if (print_instructions==1) $display("%d\tMAJLDS\t%d\t%d",inst_count++,input_val,3);
    else inst_count++;
    cycle_count = cycle_count+3;
endtask

task automatic MAJSTR(input int i, input int input_val);
    i_memory[i] = {inst_MAJSTR, 27'(input_val)};
    if (print_instructions==1) $display("%d\tMAJSTR\t%d\t%d",inst_count++,input_val,2);
    else inst_count++;
    cycle_count = cycle_count+2;
endtask

task automatic NOP(input int i);
    i_memory[i] = {inst_NOP, 27'd0};
    if (print_instructions==1) $display("%d\tNOP\t%d",inst_count++,0);
    else inst_count++;
    cycle_count = cycle_count+0;
endtask

/////////////////////////////////
////           MACRO         ////
/////////////////////////////////

task automatic ROTLOOP(input int i,input bit[12:0] src, input bit[12:0] Bit, input bit[12:0] count, input bit[12:0] dest);
    i_memory[i]   = {inst_RTL, 1'b0, src,Bit};
    i_memory[i+1] = {inst_RTL, 1'b1, count,dest};
    if (print_instructions==1) begin $display("%d\tROTLOOP\t%d\t%d\t%d\t%d\t%d",inst_count++,src,Bit,count,dest,2+(count*3)+3); inst_count++; end
    else inst_count= inst_count+2;
    cycle_count = cycle_count+2+(count*3)+3;
    ROTLOOP_count = ROTLOOP_count+1;

endtask
task automatic XORLOOP(input int i,input bit[12:0] src1, input bit[12:0] src2, input bit[12:0] count, input bit[12:0] dest);
    i_memory[i]   = {inst_XRL, 1'b0, src1,src2};
    i_memory[i+1] = {inst_XRL, 1'b1, count,dest};
    if (print_instructions==1)begin $display("%d\tXORLOOP\t%d\t%d\t%d\t%d\t%d",inst_count++,src1,src2,count,dest,2+(count*4)+0);inst_count++; end
    else inst_count= inst_count+2;
    cycle_count = cycle_count+2+(count*4);
        
    XORLOOP_count = XORLOOP_count+1;
    
endtask

task automatic XORACC(input int i,input bit[12:0] src1, input bit[12:0] src2, input bit[12:0] count, input bit[12:0] dest);
    i_memory[i]   = {inst_ACC, 1'b0, src1,src2};
    i_memory[i+1] = {inst_ACC, 1'b1, count,dest};
    if (print_instructions==1) begin $display("%d\tXORACC\t%d\t%d\t%d\t%d\t%d",inst_count++,src1,src2,count,dest,2+(count*5)+2);inst_count++; end
    else inst_count= inst_count+2;
    cycle_count = cycle_count+2+(count*5)+2;
    
    XORACC_count = XORACC_count+1;
endtask
task automatic binarize(input int i,input bit[12:0] src, input bit[12:0] count, input bit[12:0] dest);
    i_memory[i]   = {inst_BIN, 1'b0, src,13'b0};
    i_memory[i+1] = {inst_BIN, 1'b1, count,dest};
    if (print_instructions==1) begin $display("%d\tbinarize\t%d\t%d\t%d\t%d\t%d",inst_count++,src,0,count,dest,2+(count*3));inst_count++; end
    else inst_count= inst_count+2;
    cycle_count = cycle_count+2+(count*3);
    BINARIZE_count = BINARIZE_count+1;
 endtask  
//My notes
//#Macro instructions:
//1-Rotate on list

//Two problems
//1- if dimension is more that 32 bit (more tiles)
//2- Inference
//3- sobol vecors? the issue is its not practical

//#change PSUM to counter bit


//////////////////////////////////////////////
//////////////////////////////////////////////
/////////            IMAGE        ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
task automatic example_image();
    int pc = 0; //program counter
    int i = 0; int j=0;
    
    int binary_index = 0;
    int int_index=0;
    
    int input_image[I][I];
    
    int P[DIMENSION_SIZE/SLICE_SIZE][I][I];
    int L[DIMENSION_SIZE/SLICE_SIZE][QL];//= '{9,10,11,12, 13,14,15,16, 17,18,19,20, 21,22,23,24};
    int Pixel[DIMENSION_SIZE/SLICE_SIZE][I][I];
    int IMAGE[DIMENSION_SIZE/SLICE_SIZE];// = 40;
    inst_count = 0;
    cycle_count = 0;
    $display("Micro_instruction based record for image encoding:\n");
    //initialization
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<I;j++) begin
            for(int i =0; i<I;i++) begin
                P[s][j][i] = binary_index++;
            end
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<QL;j++) begin
            L[s][j] = binary_index++;
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<I;j++) begin
            for(int i =0; i<I;i++) begin
                Pixel[s][j][i] = binary_index++;
            end
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        IMAGE[s] = binary_index++;
    end
    //input image example
    for(int s =0; s<I;s++) begin
        for(i=0;i<I;i++) begin
            input_image[s][i]= $urandom_range(0,QL-1);
        end
    end
    
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(i=0;i<I;i++) begin
            for(j=0;j<I;j++) begin
                //Encode pixel i,j
                XORLDA(pc++, P[s][i][j]);
                XORLDB(pc++, L[s][input_image[i][j]]);
                XORSTR(pc++, Pixel[s][i][j]);
                PSUMLDS(pc++, Pixel[s][i][j]);
                $fwrite(image_micro,"XORLDA;XORLDB;XORSTR;PSUMLDS\n");
            end
        end
        PSUMSTR(pc++, s); //store the value of pixels summation
        $fwrite(image_micro,"PSUMSTR\n");
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        //PSUMSTR(pc++, 0); //store the value of pixels summation
        
        MAJLDL(pc++, I*I);      // define the thresholed value. I choose 5 as we have 9 pixels (9/2)
        MAJLDS(pc++, s);  // calculate the majority from address HELLO
        MAJSTR(pc++, IMAGE[s]);  // store the final result in address hello
        $fwrite(image_micro,"MAJLDL;MAJLDS;MAJSTR\n");
    end
    $fwrite(image_micro,"\n");
    
    $display("inst_count:%d",inst_count);
    $display("Read Requests: %0d", (inst_count + 128 - 1) / 128);
    $display("Exe cycle_count:%d",cycle_count);
    $display("Total cycle_count:%d",cycle_count+(inst_count));
    $display("Code Size(KB):%d",(inst_count*4)/1024);
    $display("Execution cycles vs read cycles:%0.2f",(cycle_count/inst_count));
    $display("Energy consumed: %0.6f mJ", 0.064 * (cycle_count / 1e8)*1000);//100Mhz
    
    $fwrite(image_micro,"inst_count,%d\n",inst_count);
    $fwrite(image_micro,"Read Requests, %0d\n", (inst_count + 128 - 1) / 128);
    $fwrite(image_micro,"Exe cycle_count,%d\n",cycle_count);
    $fwrite(image_micro,"Total cycle_count,%d\n",cycle_count+(inst_count));
    $fwrite(image_micro,"Code Size(KB),%d\n",(inst_count*4)/1024);
    $fwrite(image_micro,"Execution cycles vs read cycles,%0.2f\n",(cycle_count/inst_count));
    $fwrite(image_micro,"Energy consumed, %0.6f mJ\n", 0.064 * (cycle_count / 1e8)*1000);
    
    $fclose(image_micro);
endtask;
//////////////////////////////////////////////
//////////////////////////////////////////////
/////////        MACRO IMAGE      ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
task automatic macro_image();
    int pc = 0; //program counter
    int i = 0; int j=0;
    
    int binary_index = 0;
    int int_index=0;
    
    int input_image[I][I];
    
    int P[DIMENSION_SIZE/SLICE_SIZE][I][I];
    int L[DIMENSION_SIZE/SLICE_SIZE][QL];//= '{9,10,11,12, 13,14,15,16, 17,18,19,20, 21,22,23,24};
    int Pixel[DIMENSION_SIZE/SLICE_SIZE][I][I];
    int IMAGE[DIMENSION_SIZE/SLICE_SIZE];// = 40;
    inst_count = 0;
    cycle_count =0;
    $display("Macro_instruction based record for image encoding:\n");
    //initialization
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<I;j++) begin
            for(int i =0; i<I;i++) begin
                P[s][j][i] = binary_index++;
            end
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<QL;j++) begin
            L[s][j] = binary_index++;
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(int j =0; j<I;j++) begin
            for(int i =0; i<I;i++) begin
                Pixel[s][j][i] = binary_index++;
            end
        end
    end
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        IMAGE[s] = binary_index++;
    end
    //input image example
    for(int s =0; s<I;s++) begin
        for(i=0;i<I;i++) begin
            input_image[s][i]= $urandom_range(0,QL-1);
        end
    end
    
    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(i=0;i<I;i++) begin
                XORACC(pc++, P[s][i][0],L[s][i][0],I,Pixel[s][i][0]);//src1, src2,count, XOR_dest
                $fwrite(image_macro,"XORACC,%d,%d,%d\n",I,4,4*I);
                pc++;
        end
        PSUMSTR(pc++, s); //store the value of pixels summation
        $fwrite(image_macro,"PSUMSTR,%d,%d,%d\n",1,1,1);
    end
    //for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        //PSUMSTR(pc++, 0); //store the value of pixels summation
        
        //MAJLDL(pc++, 9);      // define the thresholed value. I choose 5 as we have 9 pixels (9/2)
        //MAJLDS(pc++, s);  // calculate the majority from address HELLO
        //MAJSTR(pc++, IMAGE[s]);  // store the final result in address hello
    //end
    binarize(pc++,0,DIMENSION_SIZE/SLICE_SIZE,IMAGE[0]);pc++; //read from int cache 0
    $fwrite(image_macro,"binarize,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3);

    $fwrite(image_macro,"inst_count,%d\n",inst_count);
    $fwrite(image_macro,"Read Requests, %0d\n", (inst_count + 128 - 1) / 128);
    $fwrite(image_macro,"Exe cycle_count,%d\n",cycle_count);
    $fwrite(image_macro,"Total cycle_count,%d\n",cycle_count+(inst_count));
    $fwrite(image_macro,"Code Size(KB),%d\n",(inst_count*4)/1024);
    $fwrite(image_macro,"Execution cycles vs read cycles,%0.2f\n",(cycle_count/inst_count));
    $fwrite(image_macro,"Energy consumed, %0.6f mJ\n", 0.064 * (cycle_count / 1e8)*1000);
    $fwrite(image_macro,"\nXORACC_count,%d\nXORLOOP_count,%d\nROTLOOP_count,%d\nBINARIZE_count,%d\n",XORACC_count,XORLOOP_count,ROTLOOP_count,BINARIZE_count);
    
    $fclose(image_macro);
endtask;

/*// Example usage
task automatic example_hello();
    int pc = 0; //program counter
    int H=0;
    int E=1;
    int L=2;
    int O=3;
    
    int rrH=50;
    int rrE=51;
    int rrL=52;
    int rE=30;
    int rL=31;
    
    int HEL = 80;
    int ELL = 81;
    int LLO = 82;
    
    int HELLO= 0; //int cache adress
    
    int hello=100;
    //hello
    
    //Lead the random seed vectors into binary cache
    BLD(pc++, 0);
    //Calculate the first trigam
    //pre-process
    ROTLDB(pc++, 2-1); //2 times rotate set
    ROTLDS(pc++, H); // load seed vector H
    ROTLDS(pc++, H); // load seed vector H
    ROTSTR(pc++, rrH); //store rotated value in address rrH
    
    ROTLDS(pc++, E); // load seed vector E
    ROTLDS(pc++, E); // load seed vector E
    ROTSTR(pc++, rrE); //store rotated value in address rrE
    
    ROTLDS(pc++, L); // load seed vector L
    ROTLDS(pc++, L); // load seed vector L
    ROTSTR(pc++, rrL); //store rotated value in address rrL
    
    ROTLDB(pc++, 1-1); //1 times rotate set
    ROTLDS(pc++, E); // load seed vector E
    ROTLDS(pc++, E); // load seed vector E
    ROTSTR(pc++, rE); //store rotated value in address rE
    
    ROTLDS(pc++, L); // load seed vector L
    ROTLDS(pc++, L); // load seed vector L
    ROTSTR(pc++, rL); //store rotated value in address rE
    
    //HEL: rrH*rE*L
    XORLDA(pc++, rrH); // load rrH as the 1st operand
    XORLDB(pc++, rE);  // load rE  as the 2nd operand
    XORSTR(pc++, HEL); // Store rrH XOR rE into address HEL
    
    XORLDA(pc++, HEL); // load HEL as the 1st operand
    XORLDB(pc++, L);   // load  L  as the 2nd operand
    XORSTR(pc++, HEL); // Store HEL XOR L into address HEL
    
    //ELL: rrE*rL*L
    XORLDA(pc++, rrE); // load rrE as the 1st operand
    XORLDB(pc++, rL);  // load rL  as the 2nd operand
    XORSTR(pc++, ELL); // Store rrE XOR rL into address ELL
    
    XORLDA(pc++, ELL); // load ELL as the 1st operand
    XORLDB(pc++, L);   // load  L  as the 2nd operand
    XORSTR(pc++, ELL); // Store ELL XOR L into address ELL
    
    //LLO: rrL*rL*O
    XORLDA(pc++, rrL); // load rrL as the 1st operand
    XORLDB(pc++, rL);  // load rL  as the 2nd operand
    XORSTR(pc++, LLO); // Store rrL XOR rL into address LLO
    
    XORLDA(pc++, LLO); // load LLO as the 1st operand
    XORLDB(pc++, O);   // load  O  as the 2nd operand
    XORSTR(pc++, LLO); // Store LLO XOR O into address LLO
    
    // Majority: =HEL+ELL+LLO
    PSUMLDS(pc++, HEL);   //calculate 0+HEL
    PSUMLDS(pc++, ELL);   //calculate ELL+HEL
    PSUMLDS(pc++, LLO);   //calculate LLO+ELL+HEL
    PSUMSTR(pc++, HELLO); //store the value of LLO+ELL+HEL in address HELLO
    
    MAJLDL(pc++, 2);      // define the thresholed value. I choose 2 as we have three vectors (LLO,ELL,HEL) only!
    MAJLDS(pc++, HELLO);  // calculate the majority from address HELLO
    MAJSTR(pc++, hello);  // store the final result in address hello
    
    for (int i = pc; i < 128; i++) begin
        NOP(i);
    end
endtask*/

/*task automatic example_hello_looped_3Gram(); //3-Gram
    int pc = 0; //program counter
    //int H=0;
    //int E=1;
    //int L=2;
    //int O=3;
	//input text will represnt the indexes
	int input_text[4]= {0,1,2,3};//Represents Hello
	
	
	//For all the letter it could be:
	//int input_text[5]= {07,04,11,11,14};//Represents Hello
	//int LETTERS[4]  ={00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26};
	//int rLETTERS[4] ={30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56};
	//int rrLETTERS[4]={60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86};
	int LETTERS[4]={0,1,2,3};//Now we have H,E,L,O. In practice we will have all from A to Z + spase
    int rLETTERS[4]={30,31,32,33};
	int rrLETTERS[4]={50,51,52,53};
	int Seed_Size = 4; //for full letters it is 27
	
	//NGRAMS (for trigram)
    //int HEL = 80;
    //int ELL = 81;
    //int LLO = 82;
	int NGrams[3]= {80,81,82};
	int NGRAMS_Size = 3; // NGRAM size is (text size - N+1) here with the word hello it is 5-3+1=3;
	
    int ACCSUM= 0; //int cache adress
    
    int CLASS=100;
    //hello
    
    //Lead the random seed vectors into binary cache
    BLD(pc++, 0);
    //Calculate the first trigram
    //pre-process
    ROTLDB(pc++, 2-1); //2 times rotate set
	for(int i = 0; i<Seed_Size;i++) begin
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTSTR(pc++, rrLETTERS[i]); //store rotated value in address rrH
    end
    
	ROTLDB(pc++, 1-1); //2 times rotate set
	for(int i = 0; i<Seed_Size;i++) begin
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTSTR(pc++, rLETTERS[i]); //store rotated value in address rH
    end
	for(int i =0; i< NGRAMS_Size; i++) begin
		//HEL: rrH*rE*L
		XORLDA(pc++, rrLETTERS[input_text[i]]); // load rrH as the 1st operand
		XORLDB(pc++, rLETTERS[input_text[i+1]]);  // load rE  as the 2nd operand
		XORSTR(pc++, NGrams[i]); // Store rrH XOR rE into address HEL
		
		XORLDA(pc++, NGrams[i]); // load HEL as the 1st operand
		XORLDB(pc++, LETTERS[input_text[i+2]]);   // load  L  as the 2nd operand
		XORSTR(pc++, NGrams[i]); // Store HEL XOR L into address HEL
		
		PSUMLDS(pc++, NGrams[i]);   //calculate 0+HEL
    end
    // Majority: =HEL+ELL+LLO
    PSUMSTR(pc++, ACCSUM); //store the value of LLO+ELL+HEL in address HELLO
    
    MAJLDL(pc++, 2);      // define the thresholed value. I choose 2 as we have three vectors (LLO,ELL,HEL) only!
    MAJLDS(pc++, ACCSUM);  // calculate the majority from address HELLO
    MAJSTR(pc++, CLASS);  // store the final result in address hello
    
    for (int i = pc; i < 128; i++) begin
        NOP(i);
    end
endtask*/

/*task automatic example_hello_looped_4Gram(); //4-Gram
    int pc = 0; //program counter
    //int H=0;
    //int E=1;
    //int L=2;
    //int O=3;
	//input text will represnt the indexes
	int input_text[4]= {0,1,2,3};//Represents Hello
	
	
	//For all the letter it could be:
	//int input_text[5]= {07,04,11,11,14};//Represents Hello
	//int LETTERS[27]   ={00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26};
	//int rLETTERS[27]  ={30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56};
	//int rrLETTERS[27] ={60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86};
	//int rrrLETTERS[27]={80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106};
	int LETTERS[4]   ={0,1,2,3};//Now we have H,E,L,O. In practice we will have all from A to Z + spase
    int rLETTERS[4]  ={30,31,32,33};
	int rrLETTERS[4] ={40,41,42,43};
	int rrrLETTERS[4]={50,51,52,53};
	int Seed_Size = 4; //for full letters it is 27
	
	//NGRAMS (for trigram)
    //int HEL = 80;
    //int ELL = 81;
    //int LLO = 82;
	int NGrams[2]= {80,81};
	int NGRAMS_Size = 2; // NGRAM size is (text size - N+1) here with the word hello it is 5-4+1=2;
	
    int ACCSUM= 0; //int cache adress
    
    int CLASS=100;
    //hello
    
    //Lead the random seed vectors into binary cache
    BLD(pc++, 0);
    //Calculate the first trigram
    //pre-process
    ROTLDB(pc++, 3-1); //3 times rotate set
	for(int i = 0; i<Seed_Size;i++) begin
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTSTR(pc++, rrrLETTERS[i]); //store rotated value in address rrrH
    end
    ROTLDB(pc++, 2-1); //2 times rotate set
	for(int i = 0; i<Seed_Size;i++) begin
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTSTR(pc++, rrLETTERS[i]); //store rotated value in address rrH
    end
    
	ROTLDB(pc++, 1-1); //1 times rotate set
	for(int i = 0; i<Seed_Size;i++) begin
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTLDS(pc++, LETTERS[i]); // load seed vector H
		ROTSTR(pc++, rLETTERS[i]); //store rotated value in address rH
    end
	for(int i =0; i< NGRAMS_Size; i++) begin
		//HEL: rrH*rE*L
		XORLDA(pc++, rrrLETTERS[input_text[i]]); // load rrrH as the 1st operand
		XORLDB(pc++, rrLETTERS[input_text[i+1]]);  // load rrE  as the 2nd operand
		XORSTR(pc++, NGrams[i]); // Store rrH XOR rE into address HEL
		
		XORLDA(pc++, NGrams[i]); // load HEL as the 1st operand
		XORLDB(pc++, rLETTERS[input_text[i+2]]);   // load  rL  as the 2nd operand
		XORSTR(pc++, NGrams[i]); // Store HEL XOR L into address HEL
		
		XORLDA(pc++, NGrams[i]); // load HEL as the 1st operand
		XORLDB(pc++, LETTERS[input_text[i+3]]);   // load  L  as the 2nd operand
		XORSTR(pc++, NGrams[i]); // Store HEL XOR L into address HEL
		
		PSUMLDS(pc++, NGrams[i]);   //calculate 0+HEL
    end
    // Majority: =HEL+ELL+LLO
    PSUMSTR(pc++, ACCSUM); //store the value of LLO+ELL+HEL in address HELLO
    
    MAJLDL(pc++, 1);      // define the thresholed value. I choose 1 as we have two vectors (ELLO,HELL) only!
    MAJLDS(pc++, ACCSUM);  // calculate the majority from address ACCSUM
    MAJSTR(pc++, CLASS);  // store the final result in address CLASS
    
    for (int i = pc; i < 128; i++) begin
        NOP(i);
    end
endtask*/

//////////////////////////////////////////////
//////////////////////////////////////////////
/////////            NGRAM        ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
task automatic example_hello_looped_4Gram_64bit(); //4-Gram
    
    //localparam int SLICE_SIZE = 32;
    //localparam int DIMENSION_SIZE = 1024;
    //localparam int N = 4;
    localparam int Seed_Size = 27; //for full letters it is 27
    int pc = 0; //program counter
    int binary_index = 0;
    int int_index=0;
    //int H=0;
    //int E=1;
    //int L=2;
    //int O=3;
	//input text will represnt the indexes
	int input_text[Seed_Size];// {0,1,2,3};//Represents Hello
	
	int LETTERS[DIMENSION_SIZE/SLICE_SIZE][Seed_Size];//   ='{'{0,1,2,3},'{4,5,6,7}};//Now we have H,E,L,O. In practice we will have all from A to Z + spase
    int rLETTERS[N-1][DIMENSION_SIZE/SLICE_SIZE][Seed_Size];//='{'{'{30,31,32,33},'{34,35,36,37}},'{'{40,41,42,43},'{44,45,46,47}},'{'{50,51,52,53},'{54,55,56,57}}};

    localparam int TEXT_SIZE = T;
	int NGrams[DIMENSION_SIZE/SLICE_SIZE][DIMENSION_SIZE/SLICE_SIZE];//= '{'{80,81},'{82,83}};
	//int NGRAMS_Size = 2; // NGRAM size is (text size - N+1) here with the word hello it is 5-4+1=2;
	
	
    int ACCSUM[DIMENSION_SIZE/SLICE_SIZE];// = {0,1}; //int cache adress
    
    int CLASS[DIMENSION_SIZE/SLICE_SIZE];// = {100,101}; 
    inst_count = 0;
    cycle_count =0;
    $display("Micro_instruction based NGRAM:\n");
    //initialization
    for(int i =0; i<Seed_Size;i++) begin
        input_text[i]= $urandom_range(0,Seed_Size-1);
    end
    for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
        for(int i =0; i<Seed_Size;i++) begin
            LETTERS[j][i]= binary_index++;
        end
    end
    for(int n =0; n<N-1;n++) begin
        for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
            for(int i =0; i<Seed_Size;i++) begin
                rLETTERS[n][j][i] = binary_index++;
            end
        end
    end
    for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
            //for(int i =0; i<Seed_Size;i++) begin
        ACCSUM[j] = int_index++;
        CLASS[j] = binary_index++;
            //end
    end 
    for(int i =0; i<DIMENSION_SIZE/SLICE_SIZE;i++) begin
        for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
            NGrams[i][j]=binary_index++; 
        end
    end
    //hello
    
    //Lead the random seed vectors into binary cache
    BLD(pc++, 0);
    //Calculate the first trigram
    //pre-process
	//Loop for N-1 times rotate function
	//ROTLOOP
	for(int shift=0; shift<N-2;shift++) begin
		ROTLDB(pc++, shift); //3 times rotate sets
		for(int i = 0; i<Seed_Size;i++) begin
			//Calculate the ROTATE for each sloce (first round on all slices)
			for(int j = 0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
				ROTLDS(pc++, LETTERS[j][i]); // load seed vector H
				ROTSTR(pc++, rLETTERS[shift][j][i]); //store rotated value in address rrrH
			end
			//fix the carry-in for the first slice
			ROTLDS(pc++, LETTERS[0][i]); // load seed vector H
			ROTSTR(pc++, rLETTERS[shift][0][i]); //store rotated value in address rrrH
		end
	end
	
	//Encode N-Gram
	for(int slice =0; slice< DIMENSION_SIZE/SLICE_SIZE; slice++) begin
		for(int i =0; i< TEXT_SIZE-N+1; i++) begin
			//HEL: rrH*rE*L
			XORLDA(pc++, rLETTERS[N-2][slice][input_text[i]]); // load rrrH as the 1st operand
			XORLDB(pc++, rLETTERS[N-3][slice][input_text[i+1]]);  // load rrE  as the 2nd operand
			XORSTR(pc++, NGrams[slice][i]); // Store rrH XOR rE into address HEL
			
			for(int j= 0; j<N-3;j++)begin
				XORLDA(pc++, NGrams[slice][i]); // load HEL as the 1st operand
				XORLDB(pc++, rLETTERS[j][slice][input_text[i+2+j]]);   // load  rL  as the 2nd operand
				XORSTR(pc++, NGrams[slice][i]); // Store HEL XOR L into address HEL
			end
			
			XORLDA(pc++, NGrams[slice][i]); // load HEL as the 1st operand
			XORLDB(pc++, LETTERS[slice][input_text[i+N-1]]);   // load  L  as the 2nd operand
			XORSTR(pc++, NGrams[slice][i]); // Store HEL XOR L into address HEL
			
			PSUMLDS(pc++, NGrams[slice][i]);   //calculate 0+HEL
		end
	end
	
    // Majority: =HEL+ELL+LLO
	//Binarize Loop
	for(int i = 0; i< DIMENSION_SIZE/SLICE_SIZE; i++) begin
		PSUMSTR(pc++, ACCSUM[i]); //store the value of LLO+ELL+HEL in address HELLO
		
		MAJLDL(pc++, 1);      // define the thresholed value. I choose 1 as we have two vectors (ELLO,HELL) only!
		MAJLDS(pc++, ACCSUM[i]);  // calculate the majority from address ACCSUM
		MAJSTR(pc++, CLASS[i]);  // store the final result in address CLASS
    end
	
	//Fill with NOP
    for (int i = pc; i < 128; i++) begin
        //NOP(i);
    end
    $display("inst_count:%d",inst_count);
    $display("Read Requests: %0d", (inst_count + 128 - 1) / 128);
    $display("Exe cycle_count:%d",cycle_count);
    $display("Total cycle_count:%d",cycle_count+(inst_count));
    $display("Code Size(KB):%d",(inst_count*4)/1024);
    $display("Execution cycles vs read cycles:%0.2f",(cycle_count/inst_count));
    $display("Energy consumed: %0.6f mJ", 0.064 * (cycle_count / 1e8)*1000);//100Mhz
    
    
    
    
    $fclose(text_micro);
endtask

//////////////////////////////////////////////
//////////////////////////////////////////////
/////////         MACRO NGRAM     ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
task automatic loop_hello_4Gram_64bit(); //4-Gram
    //localparam int SLICE_SIZE = 32;
    //localparam int DIMENSION_SIZE = 1024;
    //localparam int N = 4;
    localparam int Seed_Size = 27; //for full letters it is 27
    int pc = 0; //program counter
    int binary_index = 0;
    int int_index=0;
    //int H=0;
    //int E=1;
    //int L=2;
    //int O=3;
	//input text will represnt the indexes
	int input_text[Seed_Size];//Represents Hello
	
	
	//For all the letter it could be:
	//int input_text[5]= {07,04,11,11,14};//Represents Hello
	//int LETTERS[27]   ={00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26};
	//int rLETTERS[27]  ={30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56};
	//int rrLETTERS[27] ={60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86};
	//int rrrLETTERS[27]={80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106};
	int LETTERS[DIMENSION_SIZE/SLICE_SIZE][Seed_Size];//   ='{'{0,1,2,3},'{4,5,6,7}};//Now we have H,E,L,O. In practice we will have all from A to Z + spase
    int rLETTERS[N-1][DIMENSION_SIZE/SLICE_SIZE][Seed_Size];//='{'{'{30,31,32,33},'{34,35,36,37}},'{'{40,41,42,43},'{44,45,46,47}},'{'{50,51,52,53},'{54,55,56,57}}};
	//int rrLETTERS[2][4] ={{40,41,42,43},{44,45,46,47}};
	//int rrrLETTERS[2][4]={{50,51,52,53},{54,55,56,57}};
	
	
	//NGRAMS (for trigram)
    //int HEL = 80;
    //int ELL = 81; 
    //int LLO = 82;
    localparam int TEXT_SIZE = T;
	//int NGrams[DIMENSION_SIZE/SLICE_SIZE][DIMENSION_SIZE/SLICE_SIZE];//= '{'{80,81},'{82,83}};
	//int NGRAMS_Size = 2; // NGRAM size is (text size - N+1) here with the word hello it is 5-4+1=2;
	
    int ACCSUM[DIMENSION_SIZE/SLICE_SIZE];// = {0,1}; //int cache adress
    
    int CLASS[DIMENSION_SIZE/SLICE_SIZE];// = {100,101}; 
    inst_count = 0;
    cycle_count =0;
    $display("Macro_instruction based NGRAM:\n");
    //initialization
    for(int i =0; i<Seed_Size;i++) begin
        input_text[i]= $urandom_range(0,Seed_Size-1);
    end
    for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
        for(int i =0; i<Seed_Size;i++) begin
            LETTERS[j][i]= binary_index++;
        end
    end
    for(int n =0; n<N-1;n++) begin
        for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
            for(int i =0; i<Seed_Size;i++) begin
                rLETTERS[n][j][i] = binary_index++;
            end
        end
    end
    for(int j =0; j<DIMENSION_SIZE/SLICE_SIZE;j++) begin
            //for(int i =0; i<Seed_Size;i++) begin
        ACCSUM[j] = int_index++;
        CLASS[j] = binary_index++;
            //end
    end
    //hello
    
    //Lead the random seed vectors into binary cache
    BLD(pc++, 0);
    //Calculate the first trigram
    //pre-process
	//Loop for N-1 times rotate function
	//ROTLOOP
	
	
	for(int shift=0; shift<N-2;shift++) begin
	   for(int letter = 0; letter<Seed_Size;letter++) begin
            ROTLOOP(pc++,LETTERS[0][letter],shift,DIMENSION_SIZE/SLICE_SIZE,rLETTERS[shift][0][letter]); pc++;
            $fwrite(text_macro,"ROTLOOP,%d,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3,3*(DIMENSION_SIZE/SLICE_SIZE));
       end 
    end
	
	//Encode N-Gram
	for(int slice =0; slice< DIMENSION_SIZE/SLICE_SIZE; slice++) begin
		for(int i =0; i< TEXT_SIZE-N+1; i++) begin
		    XORLOOP(pc++, input_text[i], input_text[i+1], N-1, input_text[i+2]); pc++;
		    $fwrite(text_macro,"XORLOOP,%d,%d,%d\n",N-1,3,(N-1)*3);
		    /*
			//HEL: rrH*rE*L
			XORLDA(pc++, rLETTERS[N-2][slice][input_text[i]]); // load rrrH as the 1st operand
			XORLDB(pc++, rLETTERS[N-3][slice][input_text[i+1]]);  // load rrE  as the 2nd operand
			XORSTR(pc++, NGrams[slice][i]); // Store rrH XOR rE into address HEL
			
			for(int j= 0; j<N-3;j++)begin
				XORLDA(pc++, NGrams[slice][i]); // load HEL as the 1st operand
				XORLDB(pc++, rLETTERS[j][slice][input_text[i+2+j]]);   // load  rL  as the 2nd operand
				XORSTR(pc++, NGrams[slice][i]); // Store HEL XOR L into address HEL
			end
			// to here its XORLOOP
			XORLDA(pc++, NGrams[slice][i]); // load HEL as the 1st operand
			XORLDB(pc++, LETTERS[slice][input_text[i+N-1]]);   // load  L  as the 2nd operand
			XORSTR(pc++, NGrams[slice][i]); // Store HEL XOR L into address HEL
			
			PSUMLDS(pc++, NGrams[slice][i]);   //calculate 0+HEL
			*/
			PSUMLDS(pc++, 1);//NGrams[slice][i]);   //calculate 0+HEL
			$fwrite(text_macro,"PSUMLDS,%d,%d,%d\n",1,1,1);
		end
		//This is XOR ACC
		//XORACC(pc++, input_text[1], input_text[2], TEXT_SIZE-N+1, input_text[3]); pc++;
		//$fwrite(text_macro,"XORACC,%d,%d,%d\n",TEXT_SIZE-N+1,4,4*(TEXT_SIZE-N+1));
	end
	for(int i = 0; i< DIMENSION_SIZE/SLICE_SIZE; i++) begin
		PSUMSTR(pc++, ACCSUM[i]);
		$fwrite(text_macro,"PSUMSTR,%d,%d,%d\n",1,1,1);
	end
    // Majority: =HEL+ELL+LLO
	//Binarize Loop
	//for(int i = 0; i< DIMENSION_SIZE/SLICE_SIZE; i++) begin
	     binarize(pc++,ACCSUM[0],DIMENSION_SIZE/SLICE_SIZE,CLASS[0]);pc++;
	     $fwrite(text_macro,"binarize,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3);
		/*PSUMSTR(pc++, ACCSUM[i]); //store the value of LLO+ELL+HEL in address HELLO
		
		MAJLDL(pc++, 1);      // define the thresholed value. I choose 1 as we have two vectors (ELLO,HELL) only!
		MAJLDS(pc++, ACCSUM[i]);  // calculate the majority from address ACCSUM
		MAJSTR(pc++, CLASS[i]);  // store the final result in address CLASS*/
    //end
	
	//Fill with NOP
    for (int i = pc; i < 128; i++) begin
        //NOP(i);
    end
    //$display("inst_count:%d",inst_count);
    //$display("Read Requests: %0d", (inst_count + 128 - 1) / 128);
    //$display("Exe cycle_count:%d",cycle_count);
    //$display("Total cycle_count:%d",cycle_count+(inst_count));
    //$display("Code Size(KB):%d",(inst_count*4)/1024);
    //$display("Execution cycles vs read cycles:%0.2f",(cycle_count/inst_count));
    //$display("Energy consumed: %0.6f mJ", 0.068 * (cycle_count / 1e8)*1000);//100Mhz

    $fwrite(text_macro,"inst_count,%d\n",inst_count);
    $fwrite(text_macro,"Read Requests, %0d\n", (inst_count + 128 - 1) / 128);
    $fwrite(text_macro,"Exe cycle_count,%d\n",cycle_count);
    $fwrite(text_macro,"Total cycle_count,%d\n",cycle_count+(inst_count));
    $fwrite(text_macro,"Code Size(KB),%d\n",(inst_count*4)/1024);
    $fwrite(text_macro,"Execution cycles vs read cycles,%0.2f\n",(cycle_count/inst_count));
    $fwrite(text_macro,"Energy consumed, %0.6f mJ\n", 0.064 * (cycle_count / 1e8)*1000);
    $fwrite(text_macro,"\nXORACC_count,%d\nXORLOOP_count,%d\nROTLOOP_count,%d\nBINARIZE_count,%d\n",XORACC_count,XORLOOP_count,ROTLOOP_count,BINARIZE_count);
     
    
    $fclose(text_macro);
endtask

//////////////////////////////////////////////
//////////////////////////////////////////////
/////////           Example       ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
//task automatic example_loop_test(); //4-Gram
//    localparam int SLICE_SIZE = 32;
//    localparam int DIMENSION_SIZE = 64;
//    localparam int N = 4;
//    int pc = 0; //program counter

//	//input text will represnt the indexes
//	int input_text[4]= {0,1,2,3};//Represents Hello
//	int LETTERS[2][4]   ='{'{0,1,2,3},'{4,5,6,7}};//Now we have H,E,L,O. In practice we will have all from A to Z + spase
//    int rLETTERS[N-1][2][4]='{'{'{30,31,32,33},'{34,35,36,37}},'{'{40,41,42,43},'{44,45,46,47}},'{'{50,51,52,53},'{54,55,56,57}}};
//	localparam int Seed_Size = 4; //for full letters it is 27
//    localparam int TEXT_SIZE = 5;
//	int NGrams[DIMENSION_SIZE/SLICE_SIZE][2]= '{'{80,81},'{82,83}};
//	//int NGRAMS_Size = 2; // NGRAM size is (text size - N+1) here with the word hello it is 5-4+1=2;
	
//    int ACCSUM[DIMENSION_SIZE/SLICE_SIZE] = {0,1}; //int cache adress
    
//    int CLASS[DIMENSION_SIZE/SLICE_SIZE] = {100,101};
//    //hello
    
//    //Lead the random seed vectors into binary cache
//    BLD(pc++, 0);
    
//    XORACC(pc++, 13'h00,13'h02,13'h02,13'h40);//src, bits,count, dest
//    pc++;
    
//    ROTLOOP(pc++, 13'h00,13'h03,13'h02,13'h40);//src, bits,count, dest
//    pc++;
//	//Fill with NOP
//    for (int i = pc; i < 128; i++) begin
//        //NOP(i);
//    end
//    $display("inst_count:%d",inst_count);
//    $display("Read Requests: %0d", (inst_count + 128 - 1) / 128);
//    $display("Exe cycle_count:%d",cycle_count);
//    $display("Total cycle_count:%d",cycle_count+(inst_count));
//    $display("Code Size(KB):%d",(inst_count*4)/1024);
//    $display("Execution cycles vs read cycles:%0.2f",(cycle_count/inst_count));
//    $display("Energy consumed: %0.6f mJ", 0.068 * (cycle_count / 1e8)*1000);//100Mhz
    
//endtask

//////////////////////////////////////////////
//////////////////////////////////////////////
/////////         MACRO MIXED     ////////////
//////////////////////////////////////////////
//////////////////////////////////////////////
task automatic MIXED(); //4-Gram
    localparam int MQL = 21;
    localparam int I = 2;
    localparam int history_Size = 10;
    int pc = 0; //program counter
    int i = 0; int j=0;
    
    int binary_index = 0;
    int int_index=0;
    
    //int input_image[I][I];
    
    int Pixel[DIMENSION_SIZE/SLICE_SIZE][I][I];
    int IMAGE[DIMENSION_SIZE/SLICE_SIZE];// = 40;
    inst_count = 0;
    cycle_count =0;
    $display("Macro_instruction based record for Mixed encoding:\n");
    //initialization

    for(int s =0; s<DIMENSION_SIZE/SLICE_SIZE;s++) begin
        for(i=0;i<I;i++) begin
            XORACC(pc++, 5,6,I,4);//src1, src2,count, XOR_dest
            $fwrite(mixed_macro,"XORACC,%d,%d,%d\n",I,4,4*I);
            pc++;
        end
        PSUMSTR(pc++, s); //store the value of pixels summation
        $fwrite(mixed_macro,"PSUMSTR,%d,%d,%d\n",1,1,1);
    end

    binarize(pc++,0,DIMENSION_SIZE/SLICE_SIZE,2);pc++; //read from int cache 0
    $fwrite(mixed_macro,"binarize,%d,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3,3*(DIMENSION_SIZE/SLICE_SIZE));
	//for(int shift=0; shift<N-2;shift++) begin
	   for(int history = 0; history<history_Size;history++) begin
             ROTLOOP(pc++,1,1,DIMENSION_SIZE/SLICE_SIZE,2); pc++;
             $fwrite(mixed_macro,"ROTLOOP,%d,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3,3*(DIMENSION_SIZE/SLICE_SIZE));
       end
    //end
	
	//Encode N-Gram
	for(int slice =0; slice< DIMENSION_SIZE/SLICE_SIZE; slice++) begin
	        XORLOOP(pc++,1,1,DIMENSION_SIZE/SLICE_SIZE,2); pc++;
		    $fwrite(mixed_macro,"XORLOOP,%d,%d,%d\n",history_Size,3,history_Size*3);
		    PSUMLDS(pc++,1);
		    $fwrite(mixed_macro,"PSUMLDS,%d,%d,%d\n",1,1,1);
	end
	binarize(pc++,0,DIMENSION_SIZE/SLICE_SIZE,2);pc++; //read from int cache 0
	$fwrite(mixed_macro,"binarize,%d,%d\n",DIMENSION_SIZE/SLICE_SIZE,3);

    $fwrite(mixed_macro,"inst_count,%d\n",inst_count);
    $fwrite(mixed_macro,"Read Requests, %0d\n", (inst_count + 128 - 1) / 128);
    $fwrite(mixed_macro,"Exe cycle_count,%d\n",cycle_count);
    $fwrite(mixed_macro,"Total cycle_count,%d\n",cycle_count+(inst_count));
    $fwrite(mixed_macro,"Code Size(KB),%d\n",(inst_count*4)/1024);
    $fwrite(mixed_macro,"Execution cycles vs read cycles,%0.2f\n",(cycle_count/inst_count));
    $fwrite(mixed_macro,"Energy consumed, %0.6f mJ\n", 0.064 * (cycle_count / 1e8)*1000);
    $fwrite(mixed_macro,"\nXORACC_count,%d\nXORLOOP_count,%d\nROTLOOP_count,%d\nBINARIZE_count,%d\n",XORACC_count,XORLOOP_count,ROTLOOP_count,BINARIZE_count);
    
    $fclose(mixed_macro);
endtask

endmodule