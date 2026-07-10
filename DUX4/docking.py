import os

incomplete_dock = []

for i in range(42):
    name = f'DUX4_job{i}.out'
    path = f'log/{name}'

    if not os.path.exists(path):
        print(f'{name}존재하지 않음.')
        incomplete_dock.append(name)
        continue
    try:
        with open(path, 'r') as f:
            lines = f.readlines()
            if lines:
                last_line = lines[-1]
                if "Time taken" not in last_line:
                    incomplete_dock.append(name)

            else:
                incomplete_dock.append(name)
    except Exception as e:
        print(f'오류: {name}읽는 중 오류-{e}')
        incomplete_dock.append(name)

if incomplete_dock:
    print('\n---완료되지 않은 목록---')
    for file in incomplete_dock:
        print(file)

else:
    print('\n모든 파일 정상 완료')

