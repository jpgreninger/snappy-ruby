# snappy-ruby

Ruby bindings for Google's Snappy compression library.

[![Gem Version](https://badge.fury.io/rb/snappy-ruby.svg)](https://badge.fury.io/rb/snappy-ruby)

## Overview

snappy-ruby provides native Ruby bindings for [Google's Snappy](https://github.com/google/snappy) compression library. Snappy is a compression/decompression library focused on speed rather than maximum compression, making it ideal for applications that need fast compression with reasonable compression ratios.

The gem bundles the Snappy C++ source code (v1.2.2) and compiles it as a native extension, so you don't need to install Snappy separately.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'snappy-ruby'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install snappy-ruby
```

## Usage

### Basic Compression and Decompression

```ruby
require 'snappy'

# Compress data
data = "Hello, World! " * 100
compressed = Snappy.compress(data)

# Decompress data
uncompressed = Snappy.uncompress(compressed)
# or use the alias
uncompressed = Snappy.decompress(compressed)
```

### Raw Compression API

The raw compression API provides compression without framing, useful when you need custom framing:

```ruby
# Raw compress
compressed = Snappy.raw_compress(data)

# Raw uncompress
uncompressed = Snappy.raw_uncompress(compressed)
```

### Utility Functions

```ruby
# Get maximum possible size of compressed output
max_size = Snappy.max_compressed_length(data.bytesize)

# Get uncompressed length from compressed data
compressed = Snappy.compress(data)
length = Snappy.uncompressed_length(compressed)

# Validate compressed data
if Snappy.valid?(compressed)
  puts "Data is valid Snappy compressed data"
end
```

## API Reference

### Compression Methods

- `Snappy.compress(data)` - Compress data using Snappy compression
- `Snappy.uncompress(data)` / `Snappy.decompress(data)` - Decompress Snappy compressed data
- `Snappy.raw_compress(data)` - Raw compression without framing
- `Snappy.raw_uncompress(data)` - Raw decompression without framing

### Utility Methods

- `Snappy.max_compressed_length(source_length)` - Get maximum possible compressed size
- `Snappy.uncompressed_length(compressed)` - Get uncompressed length from compressed data
- `Snappy.valid?(compressed)` - Check if data is valid Snappy compressed data

### Error Handling

All methods raise `Snappy::Error` when encountering invalid or corrupted data:

```ruby
begin
  Snappy.uncompress("invalid data")
rescue Snappy::Error => e
  puts "Decompression failed: #{e.message}"
end
```

## Requirements

- Ruby >= 2.5.0
- C++ compiler (g++ or clang++)

## Development

After checking out the repo, run:

```bash
# Install dependencies
bundle install

# Compile the extension
bundle exec rake compile

# Run tests
bundle exec rake test

# Build the gem
gem build snappy-ruby.gemspec
```

## Testing

The gem includes a comprehensive test suite:

```bash
# Run all tests
bundle exec rake test

# Run a specific test file
ruby -Ilib:test test/test_snappy.rb

# Run a specific test
ruby -Ilib:test test/test_snappy.rb -n test_compress
```

## Performance

Snappy is designed for speed. While it doesn't achieve the highest compression ratios, it's significantly faster than algorithms like zlib:

- Compression speed: ~250-500 MB/s per core
- Decompression speed: ~500-1500 MB/s per core
- Typical compression ratio: 1.5-2x for text data

## License

This gem is released under the BSD-3-Clause license. The bundled Snappy library is also BSD-3-Clause licensed.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/jgreninger/snappy-ruby.

## Acknowledgments

- Google's Snappy compression library: https://github.com/google/snappy
- Based on the original Snappy design by Jeff Dean and Sanjay Ghemawat
