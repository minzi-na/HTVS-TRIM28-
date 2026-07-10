#!/bin/bash

submit_python_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정 및 폴더 생성
    mkdir -p slurm_job_files
    batch_script_name="slurm_job_files/pdbqt_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=skylake_short,rome_short,milan_short
#SBATCH --ntasks=4
#SBATCH --mem=0
# #SBATCH --nodelist=cpu7
#SBATCH --job-name=MJ_pdbqt_$job_index
#SBATCH --output=log/pdbqt_${job_index}.out

start_time=\$(date +%s)

python - << EOF
import os
import glob
import time
import subprocess
from multiprocessing import Pool

# 이 함수는 병렬 처리의 '작업자' 역할을 합니다.
def convert_dlg_to_pdbqt_single(task):
    dlg_file, result_pdbqt_file = task
    
    # 그rep과 cut을 이용한 변환 명령어
    command = f"grep '^DOCKED' \"{dlg_file}\" | cut -c9- > \"{result_pdbqt_file}\""
    
    try:
        # shell=True는 파이프(|)와 리다이렉션(>) 사용을 위해 필요합니다.
        subprocess.run(command, shell=True, check=True, text=True)
        # print(f"파일 {os.path.basename(dlg_file)} 변환 완료.") # 로그가 너무 많이 쌓일 수 있어 주석 처리
    except subprocess.CalledProcessError as e:
        print(f"파일 {os.path.basename(dlg_file)} 변환 중 오류 발생: {e}")
    except FileNotFoundError:
        print(f"오류: grep 또는 cut 명령을 찾을 수 없습니다.")

# 이 함수는 병렬 처리를 총괄하는 '팀장' 역할을 합니다.
def convert_dlg_to_pdbqt_parallel(input_directory, num_processes):
    result_directory = f"/home/minji/DUX4_HD1/pdbqt/{job_index}"
    os.makedirs(result_directory, exist_ok=True)

    # 변환해야 할 작업 목록을 만듭니다. (이미 변환된 파일은 제외)
    tasks = []
    try:
        dlg_files = glob.glob(os.path.join(input_directory, "*.dlg"))
        for dlg_file in dlg_files:
            ligand_name = os.path.splitext(os.path.basename(dlg_file))[0]
            result_pdbqt_file = os.path.join(result_directory, f"{ligand_name}.pdbqt")

            if not os.path.exists(result_pdbqt_file):
                tasks.append((dlg_file, result_pdbqt_file))
    except FileNotFoundError:
        print(f"입력 디렉터리를 찾을 수 없습니다: {input_directory}")
        return

    if not tasks:
        print("모든 파일이 이미 변환되었습니다.")
        return
    
    print(f"총 {len(tasks)}개의 파일을 변환합니다...")

    # multiprocessing.Pool을 사용하여 여러 프로세스에게 작업을 분배합니다.
    with Pool(processes=num_processes) as pool:
        pool.map(convert_dlg_to_pdbqt_single, tasks)

def main():
    start_time_main = time.time()
    print(f"프로그램 시작: {time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(start_time_main))}")

    # SLURM이 할당한 CPU 코어 수를 가져옵니다.
    num_processes = int(os.environ.get('SLURM_NTASKS', 1))
    print(f"사용할 프로세스(코어) 수: {num_processes}")

    input_directory = f"/home/minji/DUX4_HD1/output/{job_index}"
    
    # 병렬 변환 함수 호출
    convert_dlg_to_pdbqt_parallel(input_directory, num_processes)

    end_time_main = time.time()
    elapsed_time = end_time_main - start_time_main
    print(f"프로그램 종료: {time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(end_time_main))}")
    print(f"내부 실행 시간: {elapsed_time:.2f} seconds")


if __name__ == "__main__":
    # job_index는 쉘에서 Python으로 전달된 변수입니다.
    job_index = "$job_index"
    main()
EOF

end_time=\$(date +%s)
echo "Total elapsed time: \$((end_time-start_time)) seconds"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"
}

# 작업 제출
for i in {11..41}; do
    submit_python_slurm_job "$i" 0.1
done
