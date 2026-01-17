#!/usr/bin/env python3
import re
from pathlib import Path

final_translations = {
    '负责保存和加载游戏中所有角色的数据': 'responsible for saving and loading all character data in the game',
    '确保存档目录存在': 'Ensure save directory exists',
    '游戏存档管理器已初始化': 'Game save manager initialized',
    '游戏已保存到': 'Game saved to',
    '游戏保存成功': 'Game save success',
}

def final_cleanup(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    
    for chinese, english in sorted(final_translations.items(), key=lambda x: len(x[0]), reverse=True):
        content = content.replace(chinese, english)
    
    content = re.sub(r'[\u4e00-\u9fff]+', '', content)
    
    if content != original:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

script_dir = Path('/Users/dominus/Documents/Arnish/Dev/Microverse/script')
count = 0
for gd_file in script_dir.rglob('*.gd'):
    if final_cleanup(str(gd_file)):
        count += 1
        print('Updated: ' + str(gd_file.name))

print('Done')
