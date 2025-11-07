#!/usr/bin/env python3
"""
生成应用图标 PNG（app_icon.png）到项目根目录。
不依赖外部库，仅使用 PyQt6 的 QImage/QPainter 绘制，且不创建 GUI 应用，适合无界面环境。
"""
from __future__ import annotations

from pathlib import Path
import math

from PyQt6 import QtGui, QtCore


def generate_app_icon(save_path: Path, size: int = 512) -> None:
    # 透明画布
    img = QtGui.QImage(size, size, QtGui.QImage.Format.Format_ARGB32)
    img.fill(QtCore.Qt.GlobalColor.transparent)

    p = QtGui.QPainter(img)
    p.setRenderHint(QtGui.QPainter.RenderHint.Antialiasing, True)

    # 圆角背景（青色渐变）
    radius = int(size * 0.16)
    path = QtGui.QPainterPath()
    path.addRoundedRect(0, 0, size, size, radius, radius)

    grad = QtGui.QLinearGradient(0, 0, 0, size)
    grad.setColorAt(0.0, QtGui.QColor("#1ABC9C"))  # 浅青
    grad.setColorAt(1.0, QtGui.QColor("#16A085"))  # 深青
    p.fillPath(path, QtGui.QBrush(grad))

    # 白色波形（代表串口数据/波形）
    wave_path = QtGui.QPainterPath()
    margin = int(size * 0.10)
    w = size - margin * 2
    cy = size // 2
    amp = int((size - margin * 2) * 0.22)
    freq = 2.5  # 周期数
    steps = 256
    for i in range(steps + 1):
        t = i / steps
        x = margin + int(w * t)
        y = cy + int(math.sin(2 * math.pi * freq * t) * amp)
        if i == 0:
            wave_path.moveTo(x, y)
        else:
            wave_path.lineTo(x, y)
    pen = QtGui.QPen(QtGui.QColor(255, 255, 255, 235))
    pen.setWidthF(max(2.0, size * 0.035))
    pen.setCapStyle(QtCore.Qt.PenCapStyle.RoundCap)
    pen.setJoinStyle(QtCore.Qt.PenJoinStyle.RoundJoin)
    p.setPen(pen)
    p.drawPath(wave_path)

    p.end()

    # 保存 PNG
    save_path.parent.mkdir(parents=True, exist_ok=True)
    if not img.save(str(save_path), "PNG"):
        raise RuntimeError(f"保存图标失败: {save_path}")


def main() -> None:
    repo_root = Path(__file__).resolve().parent
    out_path = repo_root / "app_icon.png"
    generate_app_icon(out_path)
    print(f"图标已生成: {out_path}")


if __name__ == "__main__":
    main()

