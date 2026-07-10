#!/usr/bin/env python3

import argparse
import os
import sys

def clean_task_file(input_filepath, output_filepath):
    """
    Reads a 3-line-per-task file, checks if the corresponding .dlg file exists
    based on the third line (output prefix), and writes the task to a new file
    if it is not yet completed.
    """
    
    total_tasks = 0
    completed_tasks = 0
    tasks_to_run = 0

    print(f"Info: Reading from input file: {input_filepath}")

    try:
        with open(input_filepath, 'r') as f_in, open(output_filepath, 'w') as f_out:
            while True:
                # 3줄씩 하나의 작업 단위로 읽어들임
                receptor_line = f_in.readline()
                ligand_line = f_in.readline()
                output_prefix_line = f_in.readline()

                # 파일의 끝에 도달하면 루프 종료
                if not output_prefix_line:
                    break

                total_tasks += 1
                
                # 출력 경로에서 좌우 공백 및 개행문자 제거
                output_prefix = output_prefix_line.strip()
                
                # 예상되는 결과 파일(.dlg) 경로 생성
                expected_dlg_path = f"{output_prefix}.dlg"
                
                # .dlg 파일이 존재하지 않는 경우 (아직 완료되지 않은 작업)
                if not os.path.exists(expected_dlg_path):
                    # 3줄의 작업 내용을 그대로 새로운 파일에 쓴다
                    f_out.write(receptor_line)
                    f_out.write(ligand_line)
                    f_out.write(output_prefix_line)
                    tasks_to_run += 1
                else:
                    # .dlg 파일이 이미 존재하면 완료된 작업으로 간주하고 건너뜀
                    completed_tasks += 1

    except FileNotFoundError:
        print(f"Error: Input file not found at {input_filepath}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"An error occurred: {e}", file=sys.stderr)
        sys.exit(1)

    print("-" * 40)
    print(f"Finished cleaning file: {input_filepath}")
    print(f"Total tasks read: {total_tasks}")
    print(f"Completed tasks skipped: {completed_tasks}")
    print(f"Tasks to run (written to new file): {tasks_to_run}")
    print(f"New resumable task file created at: {output_filepath}")
    print("-" * 40)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Cleans an existing docking task file by removing entries for which a .dlg result file already exists.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter
    )
    parser.add_argument("-i", "--input", required=True, help="Path to the original task file (e.g., docking_tasks_chunk_0.txt).")
    parser.add_argument("-o", "--output", required=True, help="Path for the new, cleaned task file to be created.")
    
    args = parser.parse_args()
    
    clean_task_file(args.input, args.output)
