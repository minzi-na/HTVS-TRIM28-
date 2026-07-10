import pandas as pd
import os

# 경로 설정
ak_path = '/home/minji/TRIM28/PHD-Bromo2/real_AK/'
rtm_path = '/home/minji/TRIM28/PHD-Bromo2/new_rtm/'
result_path = '/home/minji/TRIM28/PHD-Bromo2/result/'

# 결과 저장 디렉토리 생성
os.makedirs(result_path, exist_ok=True)

# 1부터 42까지 반복
for i in range(1, 11):
    ak_file = os.path.join(ak_path, f'real_ak2_{i}.csv')
    rtm_file = os.path.join(rtm_path, f'merged_{i}.csv')
    result_file = os.path.join(result_path, f'result_{i}.csv')
    
    if os.path.exists(ak_file) and os.path.exists(rtm_file):
        ak_df = pd.read_csv(ak_file)
        rtm_df = pd.read_csv(rtm_file)
        
        ak_df['key'] = ak_df['molecule_name']
        rtm_df['key'] = rtm_df['id'].str.split('-').str[0]
        
        # 병합
        merged_df = pd.merge(ak_df, rtm_df, on='key', how='inner')
        
        # 일치하지 않는 데이터 확인
        unmatched_ak = ak_df[~ak_df['key'].isin(merged_df['key'])]
        unmatched_rtm = rtm_df[~rtm_df['key'].isin(merged_df['key'])]
        
        if not unmatched_ak.empty or not unmatched_rtm.empty:
            print(f"Unmatched data found in iteration {i}:")
            print(f"Unmatched AK: {len(unmatched_ak)} rows")
            print(f"Unmatched RTM: {len(unmatched_rtm)} rows")
            
            # 일치하지 않는 데이터 저장
            unmatched_ak.to_csv(os.path.join(result_path, f'unmatched_ak_{i}.csv'), index=False)
            unmatched_rtm.to_csv(os.path.join(result_path, f'unmatched_rtm_{i}.csv'), index=False)
        
        # ranksum_score 및 rankmul_score 계산
        merged_df['ranksum_score'] = (merged_df['Adjusted_Score'] + merged_df['score']) / 2
        merged_df['rankmul_score'] = (merged_df['score'] * merged_df['Adjusted_Score']) / 2
        
        # 결과 저장
        output_df = merged_df[['key', 'ranksum_score', 'rankmul_score']]
        output_df.to_csv(result_file, index=False)
        print(f"Saved: {result_file}")
    else:
        print(f"File missing: {ak_file} or {rtm_file}")

