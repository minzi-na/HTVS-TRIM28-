#!/bin/bash
#SBATCH --partition=skylake_short
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_python_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="result_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=skylake_short
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --job-name=Minji_dlg_$job_index
#SBATCH --output=Minji_dlg_${job_index}.out

start_time=\$(date)
echo "Start processing directory number: $job_index at \$(date)"

python - << EOF
import os
import csv

# job_index를 문자열로 받아옴
job_index = "$job_index"

# 디렉토리 경로와 결과 파일 경로 설정 (동적으로 설정됨)
directory_path = f'/home/minji/TRIM28/PHD-Bromo2/dlg/{job_index}'
output_csv_path = f'/home/minji/TRIM28/PHD-Bromo2/dlg_csv/result_{job_index}.csv'

dlg_files = [f for f in os.listdir(directory_path) if f.endswith('.dlg')]

# CSV 파일 열기 및 헤더 작성
with open(output_csv_path, 'w', newline='') as csv_file:
    csv_writer = csv.writer(csv_file)
    csv_writer.writerow(['File Name', 'nrun', 'Binding Energy'])  # CSV 파일의 헤더

    for file_name in dlg_files:
        file_path = os.path.join(directory_path, file_name)

        try:
            # .dlg 파일 읽기 (인코딩 에러 감지)
            with open(file_path, 'r', errors='replace') as file:
                lines = file.readlines()

            # 비정상적인 문자가 있는지 확인 (인코딩 에러 확인)
            if '\ufffd' in ''.join(lines):
                print(f"Skipping file {file_name} due to encoding error.")
                continue  # 파일 건너뛰기

            # dlg 파일명에서 앞부분 추출 (예: Z1681368248.dlg -> Z1681368248)
            dlg_prefix = file_name.split('.dlg')[0]

            # Ligand 파일명을 찾고 그 앞부분을 추출
            ligand_prefix = None
            for line in lines:
                if line.startswith("Ligand file:"):
                    ligand_file = line.split()[-1]  # Ligand 파일 경로를 추출
                    ligand_prefix = os.path.basename(ligand_file).split('.pdbqt')[0]  # .pdbqt 이전 부분 추출
                    break

            # dlg 파일명과 .pdbqt 파일명의 앞부분이 일치하는지 확인
            if dlg_prefix == ligand_prefix:
                # 'Run time'과 'Idle time'을 확인 (파일의 끝에서 10줄 내에서 찾기)
                if any("Run time" in line for line in lines[-10:]) and any("Idle time" in line for line in lines[-10:]):
                    # 온전한 파일이므로 'RMSD TABLE'을 찾아서 데이터 추출
                    for i, line in enumerate(lines):
                        if '    RMSD TABLE' in line:
                            # 테이블이 있는지 확인하고 9번째 줄 추출
                            if i + 9 < len(lines):
                                row = lines[i + 9].strip()
                                numbers = row.split()
                                
                                # 충분한 숫자가 있는지 확인
                                if len(numbers) >= 4:
                                    nrun = numbers[2]  # nrun
                                    binding_energy = numbers[3]  # Binding Energy
                                    csv_writer.writerow([file_name, nrun, binding_energy])
                                else:
                                    print(f"Incomplete data in file {file_name}: {row} (not enough numbers in row).")
                            else:
                                print(f"Incomplete data in file {file_name}: less than 9 lines after 'RMSD TABLE'.")
                            break  # 'RMSD TABLE' 이후 처리 완료 후 나가기
                else:
                    # 'Run time'이나 'Idle time'이 없으면 파일이 불완전하다고 간주
                    print(f"File {file_name} is incomplete, skipping.")
            else:
                # dlg 파일명과 .pdbqt 파일명의 앞부분이 일치하지 않으면 스킵
                print(f"File {file_name} is skipped due to mismatch with ligand file.")

        except Exception as e:
            # 기타 오류가 발생할 경우 오류와 파일명을 출력
            print(f"An error occurred while processing file {file_name}: {e}")

EOF

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 작업 제출 (1부터 42까지 Slurm 작업 제출)
for i in {1..42}; do
    submit_python_slurm_job "$i" 120  # 120초 간격으로 작업 제출
done

