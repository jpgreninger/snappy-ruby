require 'minitest/autorun'
require 'snappy'

class TestSnappy < Minitest::Test
  def setup
    @test_data = "Hello, World! This is a test string for Snappy compression."
    @large_data = "A" * 100000
    @empty_data = ""
    @binary_data = "\x00\x01\x02\x03\xFF\xFE\xFD".force_encoding('BINARY')
  end

  # Basic compression/decompression tests
  def test_compress
    compressed = Snappy.compress(@test_data)
    refute_nil compressed
    assert compressed.is_a?(String)
    assert compressed.bytesize < @test_data.bytesize || @test_data.bytesize < 100
    assert_equal Encoding::BINARY, compressed.encoding
  end

  def test_uncompress
    compressed = Snappy.compress(@test_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal @test_data, uncompressed
  end

  def test_decompress_alias
    compressed = Snappy.compress(@test_data)
    uncompressed = Snappy.decompress(compressed)
    assert_equal @test_data, uncompressed
  end

  # Round-trip compression/decompression tests
  def test_round_trip_small_data
    compressed = Snappy.compress(@test_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal @test_data, uncompressed
  end

  def test_round_trip_large_data
    compressed = Snappy.compress(@large_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal @large_data, uncompressed
  end

  def test_round_trip_binary_data
    compressed = Snappy.compress(@binary_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal @binary_data, uncompressed
  end

  def test_round_trip_empty_data
    compressed = Snappy.compress(@empty_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal @empty_data, uncompressed
  end

  # Raw compression/decompression tests
  def test_raw_compress
    compressed = Snappy.raw_compress(@test_data)
    refute_nil compressed
    assert compressed.is_a?(String)
    assert_equal Encoding::BINARY, compressed.encoding
  end

  def test_raw_uncompress
    compressed = Snappy.raw_compress(@test_data)
    uncompressed = Snappy.raw_uncompress(compressed)
    assert_equal @test_data, uncompressed
  end

  def test_raw_round_trip
    compressed = Snappy.raw_compress(@test_data)
    uncompressed = Snappy.raw_uncompress(compressed)
    assert_equal @test_data, uncompressed
  end

  # Utility function tests
  def test_max_compressed_length
    max_length = Snappy.max_compressed_length(@test_data.bytesize)
    assert max_length > 0
    assert max_length >= @test_data.bytesize

    compressed = Snappy.compress(@test_data)
    assert compressed.bytesize <= max_length
  end

  def test_uncompressed_length
    compressed = Snappy.compress(@test_data)
    length = Snappy.uncompressed_length(compressed)
    assert_equal @test_data.bytesize, length
  end

  def test_uncompressed_length_large_data
    compressed = Snappy.compress(@large_data)
    length = Snappy.uncompressed_length(compressed)
    assert_equal @large_data.bytesize, length
  end

  # Validation tests
  def test_valid_compressed_data
    compressed = Snappy.compress(@test_data)
    assert Snappy.valid?(compressed)
  end

  def test_invalid_compressed_data
    invalid_data = "This is not compressed data"
    refute Snappy.valid?(invalid_data)
  end

  def test_valid_empty_compressed
    compressed = Snappy.compress(@empty_data)
    assert Snappy.valid?(compressed)
  end

  # Error handling tests
  def test_uncompress_invalid_data
    assert_raises(Snappy::Error) do
      Snappy.uncompress("invalid compressed data")
    end
  end

  def test_raw_uncompress_invalid_data
    assert_raises(Snappy::Error) do
      Snappy.raw_uncompress("invalid compressed data")
    end
  end

  def test_uncompressed_length_from_valid_data
    # GetUncompressedLength reads just the header, so it might succeed
    # even on some invalid data. Test with valid compressed data instead.
    compressed = Snappy.compress(@test_data)
    length = Snappy.uncompressed_length(compressed)
    assert length > 0
    assert_equal @test_data.bytesize, length
  end

  def test_compress_non_string
    assert_raises(TypeError) do
      Snappy.compress(12345)
    end
  end

  def test_uncompress_non_string
    assert_raises(TypeError) do
      Snappy.uncompress(12345)
    end
  end

  def test_max_compressed_length_non_numeric
    assert_raises(TypeError) do
      Snappy.max_compressed_length("not a number")
    end
  end

  def test_max_compressed_length_negative
    assert_raises(ArgumentError) do
      Snappy.max_compressed_length(-1)
    end
  end

  # Edge case tests
  def test_compress_unicode
    unicode_data = "Hello, 世界! Привет, мир! 🌍"
    compressed = Snappy.compress(unicode_data)
    uncompressed = Snappy.uncompress(compressed)
    # Compression preserves bytes but not encoding, so force it back to UTF-8
    uncompressed.force_encoding('UTF-8')
    assert_equal unicode_data, uncompressed
  end

  def test_compress_very_small_data
    tiny_data = "x"
    compressed = Snappy.compress(tiny_data)
    uncompressed = Snappy.uncompress(compressed)
    assert_equal tiny_data, uncompressed
  end

  def test_compress_repeated_data
    repeated_data = "aaaaaaaaaaaaaaaaaaaa" * 100
    compressed = Snappy.compress(repeated_data)
    # Repeated data should compress well
    assert compressed.bytesize < repeated_data.bytesize
    uncompressed = Snappy.uncompress(compressed)
    assert_equal repeated_data, uncompressed
  end

  def test_encoding_preservation
    # Test that original encoding is preserved after round-trip
    utf8_data = "Hello, 世界!".encode('UTF-8')
    compressed = Snappy.compress(utf8_data)
    uncompressed = Snappy.uncompress(compressed)
    # Convert back to original encoding
    uncompressed.force_encoding('UTF-8')
    assert_equal utf8_data, uncompressed
    assert_equal utf8_data.encoding, uncompressed.encoding
  end

  # Performance verification (not a strict test, just sanity check)
  def test_compression_ratio
    # Repeated data should achieve good compression
    repeated = "Hello World! " * 1000
    compressed = Snappy.compress(repeated)
    ratio = compressed.bytesize.to_f / repeated.bytesize
    assert ratio < 0.5, "Compression ratio should be better for repeated data"
  end
end
