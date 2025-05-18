#! /usr/bin/env python3

# Standard Libary
from argparse import ArgumentParser
from tempfile import gettempdir
from time import time_ns
from os.path import join

# External Library
from PIL import Image, ImageFont, ImageDraw


parser = ArgumentParser()

parser.add_argument('text', type=str)
parser.add_argument(
    '--font',
    type=str,
    default='/usr/share/fonts/textimg/Vazirmatn-Regular.ttf')
parser.add_argument('--size', type=int, default=20)
parser.add_argument('--color', type=str, default='#ffffff')

args = parser.parse_args()


if __name__ == '__main__':
    font = ImageFont.truetype(args.font, int(args.size * 1.44))
    width, height = font.getsize(args.text)

    image = Image.new('RGBA', (width, height), (0, 0, 0, 0))

    draw = ImageDraw.Draw(image)
    color = (*[int(args.color.lstrip('#')[index: index + 2], 16)
             for index in (0, 2, 4)], 255)
    draw.text((0, 0), args.text, font=font, fill=color)

    image.save(path := join(gettempdir(), str(time_ns()) + '.png'))

    print(path)

