import pandas as pd

# CSV 파일 읽기
real_ak2_all = pd.read_csv('real_AK/real_ak2_all.csv')
top100_rankmul = pd.read_csv('top100_rankmul.csv')

# 'molecule_name' 열과 'key' 열의 이름이 일치하는 경우 병합
merged_df = top100_rankmul.merge(real_ak2_all[['molecule_name', 'SMILES']], 
                                 left_on='key', right_on='molecule_name', how='left')

# 필요 없는 'molecule_name' 열 제거 (중복 방지)
merged_df = merged_df.drop(columns=['molecule_name'])

# 결과 저장
merged_df.to_csv('top100_rankmul_with_SMILES.csv', index=False)

print("SMILES가 추가된 CSV 파일이 'top100_rankmul_with_SMILES.csv'에 저장되었습니다.")

