import os
import pandas as pd

AK_directory = '/home/soowon/guide/minji/4M/rescoring/AK2_results'
sorted_directory = '/home/soowon/guide/minji/4M/rescoring/top1k/sorted_csv'
output_directory = '/home/soowon/guide/minji/4M/rescoring/top1k/AK2'

AK_files = [f for f in os.listdir(AK_directory) if f.endswith('.csv')]
sort_files = [f for f in os.listdir(sorted_directory) if f.endswith('.csv')]

merged_dfs = []  # 병합된 데이터프레임을 저장할 리스트

for AK_file_name in AK_files:
    AK_file_path = os.path.join(AK_directory, AK_file_name)

    # AK_file_name에서 공통 식별자 추출
    common_identifier = AK_file_name.split('_')[0]

    # 해당 식별자를 기반으로 정렬 파일명 찾기
    sort_file_name = f"sorted_{common_identifier}_output.csv"
    sort_file_path = os.path.join(sorted_directory, sort_file_name)

    if sort_file_name in sort_files:
        # CSV 파일을 DataFrame으로 읽어오기
        df1 = pd.read_csv(AK_file_path)
        df2 = pd.read_csv(sort_file_path)

        # 수치로 변환할 컬럼의 데이터 타입을 변경
        df1['akscore2_ens'] = pd.to_numeric(df1['akscore2_ens'], errors='coerce')
        df2['Score'] = pd.to_numeric(df2['Score'], errors='coerce')

        # 각 행의 해당 열 값을 더하여 새로운 컬럼 생성
        merged_df = pd.DataFrame()
        merged_df['merged_score'] = df1['akscore2_ens'] + df2['Score'] * 0.6

        # 결과를 리스트에 추가
        merged_dfs.append(merged_df)

# 모든 병합된 데이터프레임을 하나로 연결(concatenate)
final_merged_df = pd.concat(merged_dfs, ignore_index=True, axis=0)

# 병합된 데이터프레임을 CSV 파일로 저장
output_csv_path = os.path.join(output_directory, f'{common_identifier}.csv')
final_merged_df.to_csv(output_csv_path, index=False)

