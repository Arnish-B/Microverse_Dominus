#!/usr/bin/env python3
import re
import os
from pathlib import Path

# Comprehensive translation dictionary
translations = {
    '交互范围': 'interaction range',
    '交互区域': 'interaction area',
    '当前设置': 'current settings',
    '相机跟随速度': 'camera follow speed',
    '默认缩放级别': 'default zoom level',
    '全局视图': 'global view',
    '显示更多内容': 'show more content',
    '存储所有房间信息': 'store all room information',
    '未命名房间': 'Unnamed Room',
    '这里是一个房间': 'This is a room',
    '游戏存档管理器': 'game save manager',
    '当前存档数据': 'current save data',
    '存档文件路径': 'save file path',
    '按角色分组': 'grouped by character',
    '存储对话历史记录的字典': 'dictionary storing chat history',
    '当前对话的角色列表': 'list of characters in current conversation',
    '对话历史记录文件的基础路径': 'base path for chat history files',
    '历史记录目录存在': 'history directory exists',
    '所有角色和椅子': 'all characters and chairs',
    '跟随角色时的缩放级别': 'zoom level when following character',
    '记录角色朝向': 'record character facing direction',
    '当前靠近的椅子': 'current nearby chair',
    '对话服务实例': 'dialog service instance',
    '兼容性变量': 'compatibility variable',
    '统一管理': 'unified management',
    '游戏设置界面管理': 'game settings UI management',
    '角色人设配置': 'character personality configuration',
    '尝试开始对话': 'try to start conversation',
    '无效的对话参与者': 'invalid conversation participants',
    '对话范围设置': 'conversation range settings',
    '对话服务已初始化': 'dialog service initialized',
    '脚本引用': 'script reference',
    '面板引用': 'panel reference',
    '弹窗引用': 'popup reference',
    '角色详情面板引用': 'character detail panel reference',
    '控件': 'control widget',
    '类型映射': 'type mapping',
    '当前选中的角色名称': 'current selected character name',
    '角色名称': 'character name',
    '存档加载界面管理器': 'save/load UI manager',
    '存档加载界面': 'save/load interface',
    '读档和删除存档的功能': 'load and delete save functionality',
    '地图选择按钮信号': 'map selection button signal',
    '办公室故事背景': 'office story background',
    '办公室场景': 'office scene',
    '主菜单': 'main menu',
    '切换到地图选择场景': 'switch to map selection scene',
    '显示层级': 'display hierarchy',
    '自定义字体': 'custom font',
    '文本标签': 'text label',
    '字体大小': 'font size',
    '变化信号': 'change signal',
    '文件路径': 'file path',
    '设置管理器单例': 'settings manager singleton',
    '统一管理游戏设置': 'unified management of game settings',
    '现在使用': 'now using',
    '延迟获取': 'delayed get',
    '所有可控制的角色': 'all controllable characters',
    '对话管理器引用': 'dialog manager reference',
    '触发对话的距离阈值': 'distance threshold to trigger dialog',
    '这些节点需要在场景中预先创建': 'these nodes need to be pre-created in the scene',
    '节点引用': 'node reference',
    '故事背景数据结构': 'story background data structure',
    '社会规则数据结构': 'social rules data structure',
    '预设的故事背景配置': 'preset story background configuration',
    '游戏公司': 'game company',
    '相关脚本引用': 'related script reference',
    '对话参与者': 'conversation participant',
    '请求对象': 'request object',
    '动态获取': 'dynamically get',
    '如果找不到全局设置': 'if global settings not found',
    '按钮信号': 'button signal',
    '使用全局设置界面': 'use global settings UI',
    '提供游戏存档': 'provide game save',
    '用于在游戏中显示存档界面': 'for displaying save interface in game',
    '用于获取角色独立的': 'for getting character independent',
    '为单例': 'as singleton',
}

def translate_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    for chinese, english in sorted(translations.items(), key=lambda x: len(x[0]), reverse=True):
        content = content.replace(chinese, english)
    
    if content != original:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

script_dir = Path('/Users/dominus/Documents/Arnish/Dev/Microverse/script')
count = 0
for gd_file in script_dir.rglob('*.gd'):
    if translate_file(str(gd_file)):
        count += 1
        print(f'✓ {gd_file.relative_to(script_dir.parent.parent)}')

print(f'\nTotal: {count} files updated')
