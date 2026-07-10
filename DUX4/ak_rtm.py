import pandas as pd
import os

# 파일 경로를 사용자 환경에 맞게 수정하세요.
ak_file_path = '/home/minji/DUX4_HD1/ak/final_ak_all.csv'
rtm_file_path = '/home/minji/DUX4_HD1/rtm/rtm_all.csv'
output_file_path = '/home/minji/DUX4_HD1/result/ak_rtm_all.csv'

# 파일을 덩어리로 읽을 크기 (메모리 상황에 따라 조절 가능)
chunksize = 1000000

# 1. rtm_all.csv 파일을 청크 단위로 읽어 딕셔너리 생성
# 'id' 컬럼의 '-' 앞부분을 key로, 'score'를 value로 저장
print("rtm_all.csv 파일에서 조회를 위한 딕셔너리를 생성하는 중...")
rtm_scores = {}
try:
    for chunk in pd.read_csv(rtm_file_path, usecols=['id', 'score'], chunksize=chunksize):
        chunk['join_key'] = chunk['id'].str.split('-').str[0]
        # 같은 키가 여러 번 등장할 경우, 마지막 값으로 덮어씁니다.
        rtm_scores.update(dict(zip(chunk['join_key'], chunk['score'])))
    print("딕셔너리 생성이 완료되었습니다.")
except Exception as e:
    print(f"rtm_all.csv 처리 중 오류가 발생했습니다: {e}")
    exit()

# 2. final_ak_all.csv 파일을 덩어리로 읽어 딕셔너리 조회 및 병합
print("\nfinal_ak_all.csv 파일을 병합하는 중...")
try:
    with open(output_file_path, 'w', newline='') as f:
        f.write('names,adg_score,akscore2,score\n')

    for ak_chunk in pd.read_csv(ak_file_path, chunksize=chunksize):
        # 'names' 값을 key로 사용하여 딕셔너리에서 'score' 값 매핑
        ak_chunk['score'] = ak_chunk['names'].map(rtm_scores)
        
        # 'score' 값이 매핑된 (즉, 일치하는) 행만 선택
        merged_chunk = ak_chunk.dropna(subset=['score'])

        # 결과 파일에 이어서 쓰기
        if not merged_chunk.empty:
            merged_chunk[['names', 'adg_score', 'akscore2', 'score']].to_csv(
                output_file_path, mode='a', header=False, index=False
            )
    print("\n작업이 완료되었습니다. 병합된 데이터는 ak_rtm_all.csv에 저장되었습니다.")
except Exception as e:
    print(f"ak_all.csv 처리 중 오류가 발생했습니다: {e}")
    if os.path.exists(output_file_path):
        os.remove(output_file_path)
    exit()
