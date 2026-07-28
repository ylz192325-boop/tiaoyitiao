# -*- coding: utf-8 -*-
"""生成医院跳一跳素材：护士小人 / 药箱顶 / 药箱侧 / 圆柱顶 / 圆柱侧

每个位置一张独立图片，与 index.html 中 ASSETS 的 5 个 key 一一对应：
  player -> player.png      boxTop -> box-top.png    boxSide -> box-side.png
  cylTop -> cylinder-top.jpg   cylSide -> cylinder-side.jpg
"""
from PIL import Image, ImageDraw
import math

DIR = "/Users/xmyz2025/Desktop/项目资料/医院跳一跳/assets"

# ---------- 颜色 ----------
SKIN = (255, 219, 172, 255)
SKIN_D = (240, 196, 148, 255)
HAIR = (90, 60, 40, 255)
WHITE = (255, 255, 255, 255)
UNIFORM = (253, 254, 255, 255)
UNIFORM_SH = (228, 236, 244, 255)
RED = (231, 76, 60, 255)
DARK = (58, 47, 47, 255)
PINK = (248, 180, 200, 255)


# ================= 1. 护士小人 27x40（透明底） =================
def gen_player():
    img = Image.new("RGBA", (27, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # 头发（后脑勺，先画垫底）
    d.rectangle([7, 5, 19, 12], fill=HAIR)

    # 脸
    d.rectangle([8, 7, 18, 15], fill=SKIN)
    d.rectangle([8, 14, 18, 15], fill=SKIN_D)  # 下巴阴影
    # 两侧头发垂下
    d.rectangle([7, 7, 8, 13], fill=HAIR)
    d.rectangle([18, 7, 19, 13], fill=HAIR)

    # 护士帽（白色梯形 + 红十字）
    d.rectangle([8, 2, 18, 6], fill=WHITE)
    d.rectangle([10, 0, 16, 1], fill=WHITE)
    d.rectangle([8, 6, 18, 6], fill=UNIFORM_SH)  # 帽檐阴影
    d.rectangle([12, 1, 14, 5], fill=RED)        # 十字竖
    d.rectangle([10, 2, 16, 4], fill=RED)        # 十字横

    # 眼睛
    d.point([(11, 11), (15, 11)], fill=DARK)
    d.point([(11, 12), (15, 12)], fill=DARK)
    # 腮红
    d.point([(9, 13), (10, 13), (16, 13), (17, 13)], fill=PINK)
    # 微笑
    d.point([(12, 14), (13, 14), (14, 14)], fill=(200, 120, 110, 255))

    # 脖子
    d.rectangle([11, 16, 15, 17], fill=SKIN)

    # 护士服（A 字裙）
    d.rectangle([8, 18, 18, 26], fill=UNIFORM)   # 上身
    d.polygon([(8, 26), (18, 26), (20, 32), (7, 32)], fill=UNIFORM)  # 裙摆
    d.rectangle([7, 31, 20, 32], fill=UNIFORM_SH)  # 裙摆阴影
    # 领口 V
    d.polygon([(11, 18), (15, 18), (13, 21)], fill=PINK)
    # 胸前红十字
    d.rectangle([12, 22, 14, 28], fill=RED)
    d.rectangle([10, 24, 16, 26], fill=RED)

    # 手臂（袖子 + 手）
    d.rectangle([6, 18, 7, 26], fill=UNIFORM)
    d.rectangle([19, 18, 20, 26], fill=UNIFORM)
    d.rectangle([6, 27, 7, 29], fill=SKIN)
    d.rectangle([19, 27, 20, 29], fill=SKIN)

    # 腿（白色长袜）
    d.rectangle([10, 33, 12, 36], fill=WHITE)
    d.rectangle([14, 33, 16, 36], fill=WHITE)

    # 护士鞋
    d.rectangle([9, 37, 12, 39], fill=RED)
    d.rectangle([14, 37, 17, 39], fill=RED)

    img.save(DIR + "/player.png")
    print("player.png", img.size)


# ================= 2. 药箱顶面 64x64 =================
def gen_box_top():
    img = Image.new("RGB", (64, 64), "#f4f7fa")
    d = ImageDraw.Draw(img)

    # 顶盖轻微渐变
    for y in range(64):
        v = int(8 * y / 64)
        d.line([(0, y), (63, y)], fill=(246 - v, 249 - v, 252 - v))

    # 金属包边
    d.rectangle([0, 0, 63, 63], outline="#c8d2dc", width=2)
    d.rectangle([2, 2, 61, 61], outline="#e2e9f0", width=1)

    # 红色边框带
    d.rectangle([5, 5, 58, 58], outline="#e74c3c", width=3)

    # 中央大红十字
    d.rectangle([26, 12, 38, 52], fill="#e74c3c")
    d.rectangle([12, 26, 52, 38], fill="#e74c3c")
    # 十字高光
    d.rectangle([26, 12, 38, 14], fill="#ff8a7a")
    d.rectangle([12, 26, 14, 38], fill="#ff8a7a")

    # 四角铆钉
    for cx, cy in [(8, 8), (55, 8), (8, 55), (55, 55)]:
        d.ellipse([cx - 2, cy - 2, cx + 2, cy + 2], fill="#aab6c2")
        d.ellipse([cx - 1, cy - 1, cx, cy], fill="#dfe6ec")

    img.save(DIR + "/box-top.png")
    print("box-top.png", img.size)


# ================= 3. 药箱侧面 64x64 =================
def gen_box_side():
    img = Image.new("RGB", (64, 64), "#eef2f6")
    d = ImageDraw.Draw(img)

    # 侧板竖向渐变（上亮下暗）
    for y in range(64):
        v = int(26 * y / 64)
        d.line([(0, y), (63, y)], fill=(238 - v, 242 - v, 246 - v))

    # 金属包边
    d.rectangle([0, 0, 63, 63], outline="#bcc7d1", width=2)

    # 顶部盖板接缝线
    d.rectangle([2, 6, 61, 8], fill="#c8d2dc")
    d.rectangle([2, 8, 61, 9], fill="#dde4ea")

    # 中部红色饰带
    d.rectangle([2, 44, 61, 52], fill="#e74c3c")
    d.rectangle([2, 44, 61, 45], fill="#ff8a7a")

    # 左侧小十字标
    d.rectangle([11, 18, 19, 38], fill="#e74c3c")
    d.rectangle([7, 22, 23, 34], fill="#e74c3c")
    d.rectangle([11, 18, 19, 20], fill="#ff8a7a")

    # 右侧锁扣
    d.rectangle([42, 20, 54, 34], fill="#aab6c2", outline="#8b98a5")
    d.rectangle([45, 23, 51, 31], fill="#dfe6ec")
    d.rectangle([47, 26, 49, 34], fill="#8b98a5")

    # 底部包角
    d.rectangle([2, 57, 12, 61], fill="#c8d2dc")
    d.rectangle([51, 57, 61, 61], fill="#c8d2dc")

    img.save(DIR + "/box-side.png")
    print("box-side.png", img.size)


# ================= 4. 圆柱顶面 256x256（圆形药罐盖） =================
def gen_cylinder_top():
    S = 256
    img = Image.new("RGB", (S, S), "#e8eef4")
    d = ImageDraw.Draw(img)
    c = S // 2

    # 同心圆环（从外向内，模拟罐盖层次）
    rings = [
        (128, "#d7e0e8"),
        (118, "#eef3f7"),
        (104, "#e0e8ef"),
        (96, "#f6f9fb"),
    ]
    for r, col in rings:
        d.ellipse([c - r, c - r, c + r, c + r], fill=col)

    # 外圈红色细环
    d.ellipse([c - 110, c - 110, c + 110, c + 110], outline="#e74c3c", width=6)

    # 中央红十字
    d.rectangle([c - 14, c - 48, c + 14, c + 48], fill="#e74c3c")
    d.rectangle([c - 48, c - 14, c + 48, c + 14], fill="#e74c3c")
    d.rectangle([c - 14, c - 48, c + 14, c - 42], fill="#ff8a7a")

    # 顶部柔光
    for i in range(30):
        alpha_col = (255, 255, 255)
        d.arc([c - 90 + i, c - 90 + i, c + 90 - i, c + 90 - i],
              start=200, end=320, fill=alpha_col)

    img.save(DIR + "/cylinder-top.jpg", quality=90)
    print("cylinder-top.jpg", img.size)


# ================= 5. 圆柱侧面 256x256（药瓶身 + 标签带） =================
def gen_cylinder_side():
    S = 256
    img = Image.new("RGB", (S, S), "#eef3f8")
    d = ImageDraw.Draw(img)

    # 瓶身横向圆柱光影（中间亮、两边暗，增强体积感）
    for x in range(S):
        shade = int(28 * abs(x - S / 2) / (S / 2))
        d.line([(x, 0), (x, S - 1)],
               fill=(240 - shade, 244 - shade, 248 - shade))

    # 标签带
    d.rectangle([0, 88, S - 1, 168], fill="#dbe9f4")
    d.rectangle([0, 88, S - 1, 92], fill="#c3d9ea")
    d.rectangle([0, 164, S - 1, 168], fill="#c3d9ea")

    # 标签带上的重复小十字
    cy = 128
    for cx in range(32, S, 64):
        d.rectangle([cx - 5, cy - 16, cx + 5, cy + 16], fill="#e74c3c")
        d.rectangle([cx - 16, cy - 5, cx + 16, cy + 5], fill="#e74c3c")

    # 顶部瓶盖沿
    d.rectangle([0, 0, S - 1, 20], fill="#d7e0e8")
    d.rectangle([0, 20, S - 1, 24], fill="#bcc7d1")

    img.save(DIR + "/cylinder-side.jpg", quality=90)
    print("cylinder-side.jpg", img.size)


gen_player()
gen_box_top()
gen_box_side()
gen_cylinder_top()
gen_cylinder_side()
print("done")
