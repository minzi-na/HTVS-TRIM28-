import dask.dataframe as dd
import time
import os

# 파일 경로를 사용자 환경에 맞게 수정하세요.
ak_file_path = '/home/minji/DUX4_HD1/ak/final_ak_all.csv'
rtm_file_path = '/home/minji/DUX4_HD1/rtm/rtm_all.csv'
output_file_path = '/home/minji/DUX4_HD1/result22/ak_rtm_all.csv'

# Dask를 사용하여 CSV 파일 로드 (메모리에 전체 로드하지 않음)
print("1. Dask DataFrame으로 파일 로드 중...")
ak_ddf = dd.read_csv(ak_file_path)
rtm_ddf = dd.read_csv(rtm_file_path)

# rtm_ddf의 'id' 컬럼을 '-' 기준으로 앞부분을 잘라 'join_key' 생성
# to_string()을 사용하여 명시적으로 문자열 타입으로 변환
rtm_ddf['join_key'] = rtm_ddf['id'].str.split('-').str[0].astype('string')

# ak_ddf의 'names' 컬럼을 기준으로 rtm_ddf의 'join_key'와 병합
print("\n2. Dask DataFrame 병합 및 필터링 중...")
merged_ddf = dd.merge(ak_ddf, rtm_ddf, left_on='names', right_on='join_key', how='inner')

# 필요한 컬럼만 선택하여 새로운 CSV 파일로 저장
print("\n3. 최종 결과 저장 중...")
result_ddf = merged_ddf[['names', 'adg_score', 'akscore2', 'score']]
result_ddf.to_csv(output_file_path, single_file=True, index=False)

print("\n작업이 완료되었습니다. 병합된 데이터는 ak_rtm_all.csv에 저장되었습니다.")
