# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

snappy-ruby is a Ruby gem that provides bindings to Google's Snappy compression library. The gem bundles the Snappy C++ source code and provides a complete Ruby interface for all external functions defined in snappy.h.

## Repository Structure

- `ext/snappy/` - Native C extension code that wraps the Snappy library
  - `snappy-src/` - Bundled Google Snappy C++ source code
  - `extconf.rb` - Configuration script for building the native extension
- `lib/snappy/` - Ruby code and version information
- `test/` - Test suite using Minitest or RSpec
- `snappy-ruby.gemspec` - Gem specification file

## Development Commands

### Building the Extension

```bash
# Build the native extension
cd ext/snappy
ruby extconf.rb
make
cd ../..

# Or use rake to build
rake compile
```

### Running Tests

```bash
# Run the full test suite
rake test

# Run a single test file
ruby -Ilib:test test/test_snappy.rb

# Run a specific test method
ruby -Ilib:test test/test_snappy.rb -n test_compress
```

### Building the Gem

```bash
# Build the gem package
gem build snappy-ruby.gemspec

# Install the gem locally for testing
gem install ./snappy-ruby-1.0.1.gem

# Clean build artifacts
rake clean
rake clobber
```

### Git Operations

Git is configured with:
- User: John Greninger
- Email: jgreninger@hotmail.com

## Architecture

### Native Extension Layer

The C extension (`ext/snappy/snappy_ext.c`) provides Ruby method bindings for all Snappy operations:
- Compression: `Snappy.compress(data)`
- Decompression: `Snappy.uncompress(data)` / `Snappy.decompress(data)`
- Raw compression: `Snappy.raw_compress(data)`
- Raw decompression: `Snappy.raw_uncompress(data)`
- Utilities: `Snappy.max_compressed_length(source_length)`, `Snappy.uncompressed_length(compressed)`
- Validation: `Snappy.valid?(compressed_data)`

All snappy.h external interfaces are mapped to corresponding Ruby methods.

### Ruby Layer

The Ruby layer (`lib/snappy.rb`) provides:
- Module structure and organization
- Version information
- High-level convenience methods
- Error handling and type validation

### Bundled Source Code

The Snappy C++ source code is bundled in `ext/snappy/snappy-src/`. During gem installation, the extension is compiled against this bundled source, ensuring the gem works without requiring system-level Snappy installation.

## Testing Strategy

Tests are organized to cover:
1. Basic compression/decompression operations
2. All snappy.h interface methods
3. Edge cases (empty data, invalid data, large data)
4. Error handling and validation
5. Round-trip compression/decompression verification
6. Raw compression API
7. Utility functions (length calculations, validation)

## Gem Publishing Configuration

The gem is configured for RubyGems.org publication:
- Version: 1.0.1
- Name: snappy-ruby
- Required Ruby version and dependencies specified in gemspec
- Native extension properly configured for compilation during installation

## Important Implementation Details

- The native extension must properly handle memory management for C++ objects
- Ruby strings need proper encoding handling (BINARY/ASCII-8BIT for compressed data)
- Error handling must convert C++ exceptions to Ruby exceptions
- Buffer size calculations must use Snappy's provided functions to avoid overflows
- The gemspec must include all necessary files (lib, ext, bundled source) in the package
