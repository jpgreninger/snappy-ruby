require 'snappy/version'
require 'snappy/snappy'

module Snappy
  # Error class for Snappy-related errors
  class Error < StandardError; end

  class << self
    # Compress data using Snappy compression
    #
    # @param data [String] The data to compress
    # @return [String] The compressed data (binary encoding)
    # @raise [TypeError] If data is not a String
    def compress(data)
      raise TypeError, "data must be a String" unless data.is_a?(String)
      _compress(data)
    end

    # Uncompress data that was compressed with Snappy
    #
    # @param data [String] The compressed data
    # @return [String] The uncompressed data
    # @raise [TypeError] If data is not a String
    # @raise [Snappy::Error] If the data is corrupted or invalid
    def uncompress(data)
      raise TypeError, "data must be a String" unless data.is_a?(String)
      _uncompress(data)
    end

    # Alias for uncompress
    alias_method :decompress, :uncompress

    # Compress data using raw Snappy compression (without framing)
    #
    # @param data [String] The data to compress
    # @return [String] The compressed data (binary encoding)
    # @raise [TypeError] If data is not a String
    def raw_compress(data)
      raise TypeError, "data must be a String" unless data.is_a?(String)
      _raw_compress(data)
    end

    # Uncompress raw Snappy compressed data (without framing)
    #
    # @param data [String] The compressed data
    # @return [String] The uncompressed data
    # @raise [TypeError] If data is not a String
    # @raise [Snappy::Error] If the data is corrupted or invalid
    def raw_uncompress(data)
      raise TypeError, "data must be a String" unless data.is_a?(String)
      _raw_uncompress(data)
    end

    # Get the maximum possible compressed size for data of given length
    #
    # @param source_length [Integer] The length of uncompressed data
    # @return [Integer] Maximum possible size of compressed output
    # @raise [TypeError] If source_length is not an Integer
    # @raise [ArgumentError] If source_length is negative
    def max_compressed_length(source_length)
      unless source_length.is_a?(Integer) || source_length.is_a?(Numeric)
        raise TypeError, "source_length must be an Integer"
      end

      source_length = source_length.to_i

      if source_length < 0
        raise ArgumentError, "source_length must be non-negative"
      end

      _max_compressed_length(source_length)
    end

    # Get the uncompressed length from compressed data
    #
    # @param compressed [String] The compressed data
    # @return [Integer] The length of the uncompressed data
    # @raise [TypeError] If compressed is not a String
    # @raise [Snappy::Error] If the data is corrupted or invalid
    def uncompressed_length(compressed)
      raise TypeError, "compressed must be a String" unless compressed.is_a?(String)
      _uncompressed_length(compressed)
    end

    # Check if compressed data is valid
    #
    # @param compressed [String] The compressed data to validate
    # @return [Boolean] true if valid, false otherwise
    # @raise [TypeError] If compressed is not a String
    def valid?(compressed)
      raise TypeError, "compressed must be a String" unless compressed.is_a?(String)
      _valid?(compressed)
    end
  end
end
