# HTVS — TRIM28 & DUX4

High-Throughput Virtual Screening (HTVS) 파이프라인 코드 모음입니다.
Enamine screening library를 대상으로 **AutoDock-GPU** 도킹 후, 딥러닝 기반 재점수화
(AKScore2 / RTMScore / GenScore)와 rank 병합, 물리화학·PAINS 필터링을 거쳐
최종 후보 화합물을 선별합니다. 작업은 **Slurm** 클러스터(CPU/GPU 파티션)에서 배치로 수행됩니다.

대상 단백질:

- **TRIM28** — PHD-Bromo 도메인 (`TRIM28/`)
- **DUX4** — homeodomain, PDB 6E8C (`DUX4/`)

> ⚠️ 이 저장소에는 **코드(스크립트)만** 포함됩니다.
> 단백질 grid map(`*.map`), 리간드 라이브러리, 도킹 결과(`*.dlg`, `*.sdf`, `*.pdbqt`),
> 압축 아카이브(`*.tar.gz`) 등 대용량 데이터는 용량 문제로 제외되어 있습니다 (`.gitignore` 참고).

## 파이프라인 개요

```
1. Grid 준비        prepare_gpf4.py  →  virtual-screening-preparation.py (grid box/center)
2. Job 파일 생성    mk_job.py / make_job_file.py  (리간드 pdbqt 목록을 배치 단위로 분할)
3. 도킹            AutoDock-GPU     run_adgpu_Batch.sh / ADGPU.sh / ADG.sh
4. 결과 변환        dlg → pdbqt → mol2/sdf, 리간드명 부여
                   dlg2pdbqt*.sh, dlg2sdf.sh, sdf2mol2.sh, mol2pdb.sh, sdf_name*
5. 재점수화(rescoring)
                   AKScore2   ak2_c4.sh
                   RTMScore   rtm.sh
                   GenScore   genscore.sh
6. Score 병합/랭킹  rank2.py, ranksum/rankmul, ak_rtm.py, dask_ak_rtm.py
                   → ranksum_score = (docking + rescore) 평균 기반 rank 통합
7. 필터링          lipinski_PAINS.py  (Lipinski Ro5 + PAINS 제거)
8. 결과 점검        docking.py, dlg_result_*.sh, clean_task_file.py
```

## 디렉토리 구성

### `TRIM28/` — PHD-Bromo 도메인 스크리닝
| 파일 | 역할 |
|------|------|
| `prepare_gpf4.py` | AutoDock grid parameter file(GPF) 생성 |
| `mk_job.py` | 도킹 job(filelist) 분할 생성 |
| `run_adgpu_Batch.sh`, `ADGPU.sh` | AutoDock-GPU 배치 도킹 (Slurm) |
| `ak2_c4.sh` | AKScore2 재점수화 배치 |
| `dlg2pdbqt.sh`, `dlg2sdf.sh`, `sdf2mol2.sh`, `mol2pdb.sh` | 도킹 결과 포맷 변환 |
| `sdf_name.py`, `sdf_name.sh` | 리간드명 부여 |
| `dlg_result_all.sh` | 도킹 score 집계 |
| `rank2.py`, `ranksum_smiles.py`, `rankmul_smiles.py` | rank 병합 및 SMILES 매핑 |
| `real_rescore.py` | 재점수화 결과 정리 |
| `lipinski_PAINS.py` | Lipinski Ro5 + PAINS 필터 |
| `gpu_job.sh`, `cpu_job.sh` | Slurm 잡 템플릿 |

### `DUX4/` — homeodomain (6E8C) 스크리닝
| 파일 | 역할 |
|------|------|
| `prep.sh` | grid 준비 + job 파일 생성 |
| `ADG.sh` | AutoDock-GPU 배치 도킹 |
| `ak2_c4.sh`, `rtm.sh`, `genscore.sh` | AKScore2 / RTMScore / GenScore 재점수화 |
| `lig_list.sh` | 리간드 목록 생성 |
| `dlg2pdbqt_new.sh`, `dlg2sdf.sh`, `sdf2mol2.sh`, `mol2pdb.sh`, `sdf_name*` | 결과 변환/명명 |
| `ak_rtm.py`, `dask_ak_rtm.py` | AKScore2·RTMScore score 병합 (pandas / Dask) |
| `lipinski_PAINS.py` | Lipinski Ro5 + PAINS 필터 |
| `docking.py`, `dlg_result_*.sh`, `clean_task_file.py`, `run_clean.sh` | 도킹 완료 점검·정리 |
| `gpu_job.sh`, `cpu_job.sh` | Slurm 잡 템플릿 |

## 요구 환경

- **AutoDock-GPU** (도킹)
- **AKScore2**, **RTMScore**, **GenScore** (딥러닝 rescoring)
- **RDKit** (Lipinski / PAINS 필터)
- **pandas**, **Dask**, **tqdm**
- **Slurm** 스케줄러 클러스터

## 참고

스크립트 내 경로(`/home/minji/...`, `/appl/...`)와 Slurm 파티션(`g4090`, `a5000` 등),
리간드 라이브러리 경로는 실행 환경에 맞게 수정해야 합니다.
