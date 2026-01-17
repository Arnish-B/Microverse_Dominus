#!/usr/bin/env python3
"""
Convert all Chinese comments in GDScript files to English
"""

import os
import re
from pathlib import Path

# Translation dictionary for common terms
TRANSLATIONS = {
    # Comments and descriptions
    '# 记忆': '# Memory',
    '# 类型枚举': '# Type enumeration',
    '# 个人记忆': '# Personal memory',
    '# 互动记忆': '# Interaction memory',
    '# 任务记忆': '# Task memory',
    '# 情感记忆': '# Emotional memory',
    '# 事件记忆': '# Event memory',
    '# 重要性等级': '# Importance levels',
    '# 获取': '# Get',
    '# 添加': '# Add',
    '# 删除': '# Delete',
    '# 保存': '# Save',
    '# 加载': '# Load',
    '# 初始化': '# Initialize',
    '# 检查': '# Check',
    '# 处理': '# Handle',
    '# 更新': '# Update',
    '# 创建': '# Create',
    '# 清理': '# Clean up',
    '# 格式化': '# Format',
    '# 解析': '# Parse',
    '# 搜索': '# Search',
    '# 生成': '# Generate',
    '# 修改': '# Modify',
    '# 设置': '# Set',
    '# 获取所有': '# Get all',
    '# 获取当前': '# Get current',
    '# 确保': '# Ensure',
    '# 计算': '# Calculate',
    '# 转换': '# Convert',
    '# 迭代': '# Iterate',
    '# 应用': '# Apply',
    '# 收集': '# Collect',
    '# 发出': '# Emit',
    '# 连接': '# Connect',
    '# 断开': '# Disconnect',
    '# 查找': '# Find',
    '# 移除': '# Remove',
    '# 附加': '# Append',
    '# 插入': '# Insert',
    '# 排序': '# Sort',
    '# 过滤': '# Filter',
    '# 验证': '# Validate',
    '# 缓存': '# Cache',
    '# 日志': '# Log',
    '# 错误': '# Error',
    '# 警告': '# Warning',
    '# 信息': '# Info',
    '# 调试': '# Debug',
    '# 绘制': '# Draw',
    '# 动画': '# Animation',
    '# 物理': '# Physics',
    '# 碰撞': '# Collision',
    '# 距离': '# Distance',
    '# 位置': '# Position',
    '# 旋转': '# Rotation',
    '# 缩放': '# Scale',
    '# 颜色': '# Color',
    '# 文本': '# Text',
    '# 大小': '# Size',
    '# 宽度': '# Width',
    '# 高度': '# Height',
    '# 深度': '# Depth',
    '# X坐标': '# X coordinate',
    '# Y坐标': '# Y coordinate',
    '# Z坐标': '# Z coordinate',
    '# 透明度': '# Alpha',
    '# 速度': '# Velocity',
    '# 加速度': '# Acceleration',
    '# 时间': '# Time',
    '# 帧': '# Frame',
    '# 事件': '# Event',
    '# 信号': '# Signal',
    '# 变量': '# Variable',
    '# 常量': '# Constant',
    '# 参数': '# Parameter',
    '# 返回': '# Return',
    '# 值': '# Value',
    '# 类型': '# Type',
    '# 数组': '# Array',
    '# 字典': '# Dictionary',
    '# 列表': '# List',
    '# 计数': '# Count',
    '# 索引': '# Index',
    '# 键': '# Key',
    '# 对象': '# Object',
    '# 节点': '# Node',
    '# 场景': '# Scene',
    '# 树': '# Tree',
    '# 根': '# Root',
    '# 父': '# Parent',
    '# 子': '# Child',
    '# 兄弟': '# Sibling',
    '# 组': '# Group',
    '# 路径': '# Path',
    '# 名称': '# Name',
    '# 描述': '# Description',
    '# 配置': '# Configuration',
    '# 选项': '# Option',
    '# 设置': '# Settings',
    '# 属性': '# Property',
    '# 方法': '# Method',
    '# 函数': '# Function',
    '# 回调': '# Callback',
    '# 监听器': '# Listener',
    '# 观察者': '# Observer',
    '# 主题': '# Subject',
    '# 全局': '# Global',
    '# 本地': '# Local',
    '# 临时': '# Temporary',
    '# 永久': '# Permanent',
    '# 活跃': '# Active',
    '# 非活跃': '# Inactive',
    '# 可见': '# Visible',
    '# 隐藏': '# Hidden',
    '# 启用': '# Enabled',
    '# 禁用': '# Disabled',
    '# 打开': '# Open',
    '# 关闭': '# Close',
    '# 开始': '# Start',
    '# 结束': '# End',
    '# 继续': '# Continue',
    '# 暂停': '# Pause',
    '# 停止': '# Stop',
    '# 重启': '# Restart',
    '# 重置': '# Reset',
    '# 清空': '# Clear',
    '# 复制': '# Copy',
    '# 粘贴': '# Paste',
    '# 剪切': '# Cut',
    '# 撤销': '# Undo',
    '# 重做': '# Redo',
    '# 导入': '# Import',
    '# 导出': '# Export',
    '# 压缩': '# Compress',
    '# 解压': '# Decompress',
}

def translate_chinese_comments(file_path):
    """Translate Chinese comments in a GDScript file."""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Apply direct translations
        for chinese, english in TRANSLATIONS.items():
            content = content.replace(chinese, english)
        
        # Check if there are still Chinese characters
        # Pattern to find Chinese characters
        chinese_pattern = re.compile(r'[\u4e00-\u9fff]+')
        matches = chinese_pattern.findall(content)
        
        if matches:
            print(f"Warning: {file_path} still contains Chinese characters after translation")
            print(f"  Found: {set(matches[:5])}")  # Show first 5 unique matches
        
        # Only write if content changed
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            return True
        return False
        
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        return False

def main():
    """Main function to translate all GDScript files."""
    script_dir = Path("/Users/dominus/Documents/Arnish/Dev/Microverse/script")
    
    gd_files = list(script_dir.rglob("*.gd"))
    print(f"Found {len(gd_files)} GDScript files")
    
    translated_count = 0
    for gd_file in gd_files:
        if translate_chinese_comments(str(gd_file)):
            translated_count += 1
            print(f"✓ Translated: {gd_file.relative_to(script_dir.parent)}")
    
    print(f"\nCompleted: {translated_count} files translated")

if __name__ == "__main__":
    main()
