# picoruby-text-canvas

PicoRuby の mrbgem です。テキストの行を `picoruby-vram` に 1 行ずつ描き、横 8 ピクセルを 1 バイトとする 1bpp の行ブロックとして返します。プリンターやディスプレイは知りません。

## 使い方

```ruby
require 'text_canvas'

canvas = TextCanvas.new(["HEAP FREE 102000", "UP MS 2474"])
while (block = canvas.next_block)
  rows = block[0]
  bytes = block[1]
end
```

| 項目 | 内容 |
|---|---|
| `TextCanvas.new(lines, width: 384, font: "8x16", line_height: 16, band_lines: 1)` | `lines` は文字列の配列です。`font` は `picoruby-terminus` のサイズで、`6x12`、`8x16`、`12x24`、`16x32` です。 |
| `next_block` | `band_lines` 行ぶんを描いて、`[rows, bytes]` を返します。最後のあとは `nil` です。`bytes` は `rows * width / 8` バイトで、最上位ビットが左端、1 が黒です。 |

ASCII（0x20 から 0x7e）だけを描けます。`next_block` は、描いたあとに `GC.start` を呼びます。

## Phomemo T02 に印字する

`next_block` を持つオブジェクトは、[picoruby-phomemo-thermal-printer](https://github.com/minishibakobo/picoruby-phomemo-thermal-printer) の `Job` にそのまま渡せます。

```ruby
job = PhomemoThermalPrinter::Job.new(TextCanvas.new(lines), density: 4, feed: 3)
```

## ビルドに加える

```ruby
conf.gem core: "picoruby-vram"
conf.gem core: "picoruby-bdffont"
conf.gem core: "picoruby-terminus"
conf.gem gemdir: "/path/to/picoruby-text-canvas"
```

## テスト

この repo は [`pico`](https://github.com/minishibakobo/picoruby-selfhost) の project です。

```console
picorake test   # または rake test
```

`build_config/host.rb` が、PicoRuby の標準の構成に `picoruby-vram` と、`next_block` を受け取る側の `picoruby-phomemo-thermal-printer` を足します。VM は `.pico/` に作り、初回だけ数分かかります。build には CRuby と C コンパイラと OpenSSL が要ります。版は `pico.yml` と `pico.lock` と `build_config/host.rb` にあります。

## ライセンス

MIT。`LICENSE` を参照してください。
