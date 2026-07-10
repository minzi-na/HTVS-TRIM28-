import sys
import os
from rdkit import Chem

def add_molecule_names_to_sdf(sdf_file):
    output_sdf_file = sdf_file.replace(".sdf", "_named.sdf")
    #sdf파일 읽기
    suppl = Chem.SDMolSupplier(sdf_file, removeHs=False)
    writer = Chem.SDWriter(output_sdf_file)
    #파일이름에서 기본 이름 추출
    base_name = os.path.basename(sdf_file).replace("_docked.sdf", "")
    #각 분자에 고유이름 추가
    for i, mol in enumerate(suppl, start=1):
        if mol is not None:
            mol_name = f"{base_name}_{i}"
            mol.SetProp("_Name", mol_name)
            writer.write(mol)
        else:
            print(f"Warning: Invalid molecule found in {sdf_file} at pose {i}")

    writer.close()
    print(f"Molecule names added to SDF file and saved as {output_sdf_file}")

if __name__ == "__main__":
    # 첫 번째 인자로 디렉토리 경로를 받음
    if len(sys.argv) != 2:
        print("Usage: python sdf_name.py <sdf_directory>")
        sys.exit(1)

    sdf_directory = sys.argv[1]
    if not os.path.isdir(sdf_directory):
        print(f"Error: Directory does not exist - {sdf_directory}")
        sys.exit(1)

    for sdf_filename in os.listdir(sdf_directory):
        if sdf_filename.endswith(".sdf"):
            sdf_file_path = os.path.join(sdf_directory, sdf_filename)
            add_molecule_names_to_sdf(sdf_file_path)

