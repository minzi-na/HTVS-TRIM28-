#!/bin/bash

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_python_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="slurm_job_files/result_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=rome_short,skylake_short,milan_short
#SBATCH --ntasks=4 # <--- CPU 코어 수를 적절히 조절
#SBATCH --mem=0
#SBATCH --job-name=MJ_$job_index
#SBATCH --output=log/MJ_$job_index.out

start_time=\$(date +%s)
echo "Start processing directory $job_index with \${SLURM_NTASKS} cores at \$(date)"

python - << EOF
import os
import csv
import multiprocessing

# --- 하나의 .dlg 파일을 처리하는 함수 ---
def process_file(file_path):
    try:
        with open(file_path, 'r', errors='replace') as file:
            lines = file.readlines()

        file_name = os.path.basename(file_path)
        dlg_prefix = file_name.split('.dlg')[0]

        # Ligand 파일명 일치 여부 확인 (기존과 동일)
        ligand_prefix = None
        for line in lines:
            if line.startswith("Ligand file:"):
                ligand_file = line.split()[-1]
                ligand_prefix = os.path.basename(ligand_file).split('.pdbqt')[0]
                break
        
        if dlg_prefix != ligand_prefix:
            return []

        # =======================================================
        # ## SMILES 추출 로직 개선 ##
        # =======================================================
        smiles = None
        # 'INPUT LIGAND' 섹션을 먼저 찾음
        for i, line in enumerate(lines):
            if line.strip() == "INPUT LIGAND PDBQT FILE:":
                # 그 다음 몇 줄 내에서 'REMARK SMILES'를 검색 (더 안정적인 방법)
                for j in range(i + 1, min(i + 10, len(lines))):
                    if "REMARK SMILES" in lines[j]:
                        smiles = lines[j].split("REMARK SMILES")[-1].strip()
                        break # SMILES 찾았으면 내부 루프 탈출
                break # 'INPUT LIGAND' 섹션 찾았으면 외부 루프 탈출
        # =======================================================

        # RMSD TABLE 데이터 추출
        extracted_data = []
        for i, line in enumerate(lines):
            if '   RMSD TABLE' in line:
                for j in range(i + 9, len(lines)):
                    row = lines[j].strip()
                    if not row or "RANKING" not in row:
                        break
                    columns = row.split()
                    if len(columns) >= 4:
                        run = int(columns[2])
                        binding_energy = float(columns[3])
                        # 여기서 smiles 변수는 위에서 찾은 값을 사용
                        extracted_data.append([dlg_prefix, smiles, run, binding_energy])
                # 테이블을 찾아서 처리했으면 더 이상 파일 전체를 읽을 필요가 없으므로 break
                break
        
        return extracted_data
    except Exception as e:
        print(f"Error processing file {os.path.basename(file_path)}: {e}")
        return []

# --- 메인 실행 부분 (기존과 동일) ---
if __name__ == '__main__':
    job_index = "$job_index"
    directory_path = f'/home/minji/DUX4_HD1/output/{job_index}'
    output_csv_path = f'/home/minji/DUX4_HD1/output/dlg_csv/result_{job_index}.csv'

    try:
        dlg_files_full_path = [os.path.join(directory_path, f) for f in os.listdir(directory_path) if f.endswith('.dlg')]
    except FileNotFoundError:
        print(f"Directory not found: {directory_path}")
        dlg_files_full_path = []

    if dlg_files_full_path:
        num_processes = int(os.environ.get('SLURM_NTASKS', 2))
        
        with multiprocessing.Pool(processes=num_processes) as pool:
            results = pool.map(process_file, dlg_files_full_path)

        with open(output_csv_path, 'w', newline='') as csv_file:
            csv_writer = csv.writer(csv_file)
            csv_writer.writerow(['File Name', 'SMILES', 'Run', 'Binding Energy'])
            
            all_data = []
            for res in results:
                all_data.extend(res)
            
            all_data.sort(key=lambda x: (x[0], x[2]))
            csv_writer.writerows(all_data)
EOF

end_time=\$(date +%s)
echo "Completed directory $job_index"
echo "Time taken for \$((end_time - start_time)) seconds"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"
}

# 작업 제출
for i in {21..41}; do
    submit_python_slurm_job "$i" 0.1
done
