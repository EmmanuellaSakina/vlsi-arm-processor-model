---
title: 'VLSI : BUILDING AN ARM PROCESS'

---

## VLSI : VERY LARGE-SCALE INTEGRATION

### Project : Building an ARM processor

The goal of this project is to design a model of an ARM processor, from the RTL design to the physical design (synthesis, placement and route), and to test some instructions on it to validate the model. 
Due to time constraints, we only did the RTL part. The physical design will be done in a future project. 

***
### Technologies used
* **VHDL** to describe the processor
* **ARM assembly** to write the instructions that, 
* **GTKWave** for signals visualization
* **GHDL** to compile and run vhdl code
* **ARM simulator** to execute arm assembly files.

***
### Project Structure

* `src_proc_pipeline/` directory contains:
    * Directories containing .vhdl files to describe the processor pipeline.
        * `IFETCH`
        * `DECOD`
        * `EXEC`
        * `MEM`
    * Additional modules
        * `FIFO` handles communication between pipeline stages.
        * `RAM_CACHE` contains files that describe the cache and the main testbench `main_tb`.
        * `CORE` contains files that describe the whole platerforme: cache and processor pipeline

* `src_isa/` (for Instruction Set Architecture) contains .s files for ARM instructions. Executable versions are stored in `src_isa/executable_isa`
* `C_model` links GHDL to the ARM simulator.


***
### Before building the project
Make sure the following are installed on your system :
* `ghdl`
* An arm simulator if your computer does not have an ARM processor.
* `gtkwave` or any other signal visualizer

All tools are available online and installation depends on your operating system.
***
### How to run the project 
* Clone the project 
* Navigate to the `src_proc_pipeline/RAM_CACHE` directory and run `make` to compile the plateform. A **main_tb** executable file is generated. 
* To run a test : `./main_tb <executable_test_file_path> --vcd=<preferred_name>.vcd`
* Replace `executable_test_file_path` with the path to an executable instruction file. In our case they are stored in `src_isa/executable_isa`. 
To regenarate the executables, run `make` in the `src_isa/` directory where the .s files are stored. In that case you will need to edit the Makefile to set the correct path to your ARM simulator
* A message will be printed in the terminal, if the test runs successfully.
***
### Project Status

This project is a work in progress and is not yet fully functional.  
Only the `add_op2reg` instruction run successfully to the end, because we temporarily disabled the branch instructions. The others are stucked in a loop. I beleive this is due to the branch instruction state machine located in `src_proc_pipeline/DECOD/decod.vhdl`. 
A more detailed explanation of the state machine is provided in the project report.

Despite the limitations, this project allowed me to:
- Deepened my understanding of  processor pipelines, VHDL design and ARM assembly.
- Learned to manage a large codebase with many interdependent files.

***
### Provided by the instructor 

Some parts of the project were provided as a base 
* The `C_model`, `RAM_CACHE/`, `CORE/` and `FIFO/` directories
* Pipeline stages : `MEM` and `IFETCH`

***
### Collaborations

This project was done in a team of two.
I mainly worked on :
* The `DECOD` stage
* The ALU in the `EXEC` stage, 
* Some ARM assembly instructions and test validation.

My teammateworked on the remaining parts of the EXEC stage and most of the assembly instructions.


