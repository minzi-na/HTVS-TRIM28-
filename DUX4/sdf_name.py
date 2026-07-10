import sys
import os
from rdkit import Chem



def add_molecule_names_to_sdf(sdf_file, output_directory):
    """
    SDF 파일 하나를 읽어 각 분자에 이름을 붙인 후, 지정된 출력 디렉토리에 저장합니다.
    """
    try:
        os.makedirs(output_directory, exist_ok=True)
        base_name = os.path.basename(sdf_file)
        output_filename = base_name.replace(".sdf", "_named.sdf")
        output_sdf_file = os.path.join(output_directory, output_filename)
        suppl = Chem.SDMolSupplier(sdf_file, removeHs=False)
        if suppl is None:
            print(f"Error: Could not read SDF file {sdf_file}")
            return
        writer = Chem.SDWriter(output_sdf_file)
        
        # --- 이 부분 수정 ---
        # 파일명에서 확장자인 '.sdf'만 제거하여 기본 이름을 추출합니다.
        mol_base_name = os.path.basename(sdf_file).replace(".sdf", "")
        
        for i, mol in enumerate(suppl, start=1):
            if mol is not None:
                # 기본 이름에서 '_docked'를 제거하고 숫자를 붙입니다.
                mol_name = f"{mol_base_name.replace('_docked', '')}_{i}"
                mol.SetProp("_Name", mol_name)
                writer.write(mol)
            else:
                print(f"Warning: Invalid molecule found in {sdf_file} at pose {i}")

        writer.close()
        print(f"Successfully processed and saved to {output_sdf_file}")

    except Exception as e:
        print(f"An error occurred while processing file {os.path.basename(sdf_file)}: {e}")

# sdf_name.py의 맨 아래 부분

if __name__ == "__main__":
    # 인자 개수 확인
    if len(sys.argv) != 3:
        print("Usage: python sdf_name.py <input_directory> <output_directory>")
        sys.exit(1)

    input_directory = sys.argv[1]
    output_directory = sys.argv[2]

    if not os.path.isdir(input_directory):
        print(f"Error: Input directory does not exist - {input_directory}")
        sys.exit(1)

    # --- 이 부분이 수정된 핵심 로직 ---
    for sdf_filename in os.listdir(input_directory):
        if sdf_filename.endswith(".sdf"):
            # 처리 시작을 표준 에러(stderr)에 출력
            print(f"--- Processing file: {sdf_filename} ---", file=sys.stderr)
            
            sdf_file_path = os.path.join(input_directory, sdf_filename)
            add_molecule_names_to_sdf(sdf_file_path, output_directory)
            
            # 처리 완료를 표준 에러(stderr)에 출력
            print(f"--- Finished file: {sdf_filename} ---", file=sys.stderr)
