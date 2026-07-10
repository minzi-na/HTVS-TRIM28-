#!/bin/bash
#SBATCH --partition=rome_short
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_python_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="pdbqt_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=rome_short
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --job-name=Minji_pdbqt_$job_index
#SBATCH --output=Minji_pdbqt_${job_index}.out

start_time=\$(date)
echo "Start processing directory number: $job_index at \$(date)"

python - << EOF
import os
import glob
import time

def main():
    # 처음 실행된 시간 기록
    start_time = time.time()
    print(f"전체 프로그램이 시작된 시간: {time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(start_time))}")

    input_directory = "/home/minji/TRIM28/PHD-Bromo2/dlg/$job_index"

    # input_directory에 있는 모든 dlg 파일을 pdbqt로 변환
    convert_dlg_to_pdbqt(input_directory)

    # 전체 프로그램이 종료된 시간 기록
    end_time = time.time()
    elapsed_time = end_time - start_time
    print(f"전체 프로그램이 종료된 시간: {time.strftime('%Y-%m-%d %H:%M:%S', time.localtime(end_time))}")
    print(f"전체 실행 시간: {elapsed_time} seconds")

def convert_dlg_to_pdbqt(input_directory):
    dlg_files = glob.glob(os.path.join(input_directory, "*.dlg"))
    result_directory = f"/home/minji/TRIM28/PHD-Bromo2/pdbqt/$job_index"
    
    # 결과 디렉토리 생성
    os.makedirs(result_directory, exist_ok=True)

    for dlg_file in dlg_files:
        ligand_name = os.path.splitext(os.path.basename(dlg_file))[0]
        pdbqt_file = os.path.join(input_directory, f"{ligand_name}.pdbqt")
        result_pdbqt_file = os.path.join(result_directory, f"{ligand_name}.pdbqt")

        # 이미 변환된 파일이 있는지 확인
        if os.path.exists(result_pdbqt_file):
            continue

        # dlg 파일을 pdbqt로 변환
        convert_dlg_to_pdbqt_single(dlg_file, result_pdbqt_file)

def convert_dlg_to_pdbqt_single(dlg_file, pdbqt_file):
    # 코드 실행 시간 기록
    convert_start_time = time.time()

    command = f"grep '^DOCKED' {dlg_file} | cut -c9- > {pdbqt_file}"
    os.system(command)

    # 변환 완료 및 실행 시간 출력
    convert_end_time = time.time()
    convert_elapsed_time = convert_end_time - convert_start_time
    print(f"파일 {dlg_file} 변환 완료: {convert_elapsed_time} seconds 소요")

if __name__ == "__main__":
    main()
EOF

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 2부터 9까지 Slurm 작업 제출
for i in {0..10}; do
    submit_python_slurm_job "$i" 90  # 120초 간격으로 작업 제출
done

