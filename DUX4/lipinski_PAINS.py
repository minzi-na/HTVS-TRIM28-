from rdkit import Chem
from rdkit.Chem import Descriptors, Crippen
from rdkit.Chem.FilterCatalog import FilterCatalog, FilterCatalogParams
import pandas as pd
from tqdm.auto import tqdm

# PAINS 필터 초기화
def initialize_pains_filter():
    params = FilterCatalogParams()
    params.AddCatalog(FilterCatalogParams.FilterCatalogs.PAINS)
    return FilterCatalog(params)

catalog = initialize_pains_filter()

# 물리화학적 필터링 함수
def advanced_filter(mol):
    if mol is None:
        return False
    # 물리화학적 특성 계산
    logp = Crippen.MolLogP(mol)  # LogP
    mw = Descriptors.MolWt(mol)  # 분자량
    rotatable_bonds = Descriptors.NumRotatableBonds(mol)  # 회전 가능한 결합
    h_donors = Descriptors.NumHDonors(mol)  # 수소 결합 공여자
    h_acceptors = Descriptors.NumHAcceptors(mol)  # 수소 결합 수용자
    # 필터링 기준
    return (
        logp <= 5 and
        mw <= 500 and
        rotatable_bonds <= 10 and
        h_donors <= 5 and
        h_acceptors <= 10
    )

# PAINS 필터링 함수
def pains_filter(mol):
    if mol is None:
        return False
    return catalog.HasMatch(mol)  # PAINS 패턴 매칭 여부 확인

# SMILES 데이터 필터링 함수
def filter_smiles(data):
    results = []
    for _, row in tqdm(data.iterrows(), total=len(data), desc="Filtering molecules"):
        smiles = row['SMILES']
        mol = Chem.MolFromSmiles(smiles)
        if mol is None:
            continue  # SMILES 변환 실패 시 스킵
        if advanced_filter(mol) and not pains_filter(mol):  # 물리화학적 조건 + PAINS
            # 결과에 SMILES 외 나머지 열 포함
            results.append({
                "name": row['names'],  # 추가 열
                "RS": row['ranksum'],  # 추가 열 #
#"RM": row['rankmul'],  # 추가 열
                "ADG": row['adg_score'],  # 추가 열
                "AK2": row['akscore2'],
                "RTM": row['score'],  # 추가 열
                "SMILES": smiles,
                "LogP": Crippen.MolLogP(mol),  # 필터링 정보
                "Molecular_Weight": Descriptors.MolWt(mol),  # 필터링 정보
                "Rotatable_Bonds": Descriptors.NumRotatableBonds(mol),  # 필터링 정보
                "H_Bond_Donors": Descriptors.NumHDonors(mol),  # 필터링 정보
                "H_Bond_Acceptors": Descriptors.NumHAcceptors(mol)  # 필터링 정보
            })
    return pd.DataFrame(results)

# 메인 실행 코드
if __name__ == "__main__":
    # 입력 데이터 (CSV 파일)
    input_csv = "result/smi_ranksum_top100k_2.csv"  # SMILES 열이 포함된 CSV 파일
    output_csv = "result/filter_ranksum.csv"

    # CSV 읽기
    data = pd.read_csv(input_csv)
    if "SMILES" not in data.columns:
        raise ValueError("Input CSV must contain a 'SMILES' column.")

    # 필터링 수행
    filtered_data = filter_smiles(data)

    # 결과 저장
    filtered_data.to_csv(output_csv, index=False)
    print(f"Filtered molecules saved to '{output_csv}'")

