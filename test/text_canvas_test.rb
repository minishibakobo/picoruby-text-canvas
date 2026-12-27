require "text_canvas"
require "phomemo_thermal_printer"

class TextCanvasTest < Picotest::Test
  def blocks(canvas)
    out = []
    while (block = canvas.next_block)
      out << block
    end
    out
  end

  def test_one_block_per_line_by_default
    list = blocks(TextCanvas.new(["A", "B", "C"]))
    assert_equal 3, list.size
    assert_equal 16, list[0][0]
    assert_equal 48 * 16, list[0][1].bytesize
  end

  def test_band_lines_group_lines_and_the_last_band_is_short
    list = blocks(TextCanvas.new(["A", "B", "C"], band_lines: 2))
    assert_equal [32, 16], [list[0][0], list[1][0]]
    assert_equal 48 * 16, list[1][1].bytesize
    assert_equal 2 * 16, blocks(TextCanvas.new(["A", "B", "C"], width: 16, band_lines: 2))[1][1].bytesize
  end

  def test_a_band_is_its_lines_one_below_the_other
    lines = ["HI", "LO"]
    single = blocks(TextCanvas.new(lines))
    band = TextCanvas.new(lines, band_lines: 2).next_block
    assert_equal single[0][1] + single[1][1], band[1]
  end

  def test_the_top_bit_of_the_first_byte_is_the_left_edge
    bytes = TextCanvas.new(["L"], width: 16).next_block[1]
    assert_equal 2 * 16, bytes.bytesize
    stem = 0b01000000
    foot = 0b01111110
    assert_equal [stem, 0], [bytes.getbyte(4 * 2), bytes.getbyte(4 * 2 + 1)]
    assert_equal [foot, 0], [bytes.getbyte(11 * 2), bytes.getbyte(11 * 2 + 1)]
  end

  def test_empty_line_has_no_ink
    block = TextCanvas.new([""]).next_block
    assert_equal "\x00" * (48 * 16), block[1]
  end

  def test_text_leaves_ink
    block = TextCanvas.new(["HI"]).next_block
    assert block[1] != "\x00" * (48 * 16)
  end

  def test_each_band_is_drawn_fresh
    list = blocks(TextCanvas.new(["HI", ""]))
    assert list[0][1] != "\x00" * (48 * 16)
    assert_equal "\x00" * (48 * 16), list[1][1]
  end

  def test_same_text_gives_the_same_bytes
    list = blocks(TextCanvas.new(["HEAP FREE 1", "HEAP FREE 1"]))
    assert_equal list[0][1], list[1][1]
  end

  def test_returns_nil_after_the_last_block
    canvas = TextCanvas.new(["A"])
    canvas.next_block
    assert canvas.next_block.nil?
  end

  def test_blocks_feed_the_phomemo_job
    job = PhomemoThermalPrinter::Job.new(TextCanvas.new(["A", "B"]), density: 4, feed: 3)
    segments = 0
    while job.next_segment
      segments += 1
    end
    assert_equal 32, job.rows
    assert_equal 2, job.blocks
    assert_equal 4, segments
  end
end
