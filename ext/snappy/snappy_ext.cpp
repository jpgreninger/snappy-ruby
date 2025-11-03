#include <ruby.h>
#include <ruby/encoding.h>
#include <string>
#include <stdexcept>
#include "snappy-src/snappy.h"

static VALUE rb_mSnappy;
static VALUE rb_eSnappyError;

// Helper function to raise Snappy::Error
static void raise_snappy_error(const char* message) {
  rb_raise(rb_eSnappyError, "%s", message);
}

// Snappy.compress(data) -> compressed_string
static VALUE
rb_snappy_compress(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* input_data = RSTRING_PTR(input);
  size_t input_length = RSTRING_LEN(input);

  std::string compressed;
  try {
    snappy::Compress(input_data, input_length, &compressed);
  } catch (const std::exception& e) {
    raise_snappy_error(e.what());
  }

  VALUE result = rb_str_new(compressed.data(), compressed.size());
  rb_enc_associate(result, rb_ascii8bit_encoding());
  return result;
}

// Snappy.uncompress(compressed_data) -> uncompressed_string
static VALUE
rb_snappy_uncompress(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* compressed_data = RSTRING_PTR(input);
  size_t compressed_length = RSTRING_LEN(input);

  std::string uncompressed;
  bool result;

  try {
    result = snappy::Uncompress(compressed_data, compressed_length, &uncompressed);
  } catch (const std::exception& e) {
    raise_snappy_error(e.what());
  }

  if (!result) {
    raise_snappy_error("Failed to uncompress data - data may be corrupted");
  }

  return rb_str_new(uncompressed.data(), uncompressed.size());
}

// Snappy.raw_compress(data) -> compressed_string
static VALUE
rb_snappy_raw_compress(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* input_data = RSTRING_PTR(input);
  size_t input_length = RSTRING_LEN(input);

  // Get maximum possible compressed size
  size_t max_compressed_length = snappy::MaxCompressedLength(input_length);

  // Allocate buffer for compressed data
  char* compressed_buffer = new char[max_compressed_length];
  size_t compressed_length;

  try {
    snappy::RawCompress(input_data, input_length, compressed_buffer, &compressed_length);
  } catch (const std::exception& e) {
    delete[] compressed_buffer;
    raise_snappy_error(e.what());
  }

  VALUE result = rb_str_new(compressed_buffer, compressed_length);
  rb_enc_associate(result, rb_ascii8bit_encoding());

  delete[] compressed_buffer;
  return result;
}

// Snappy.raw_uncompress(compressed_data) -> uncompressed_string
static VALUE
rb_snappy_raw_uncompress(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* compressed_data = RSTRING_PTR(input);
  size_t compressed_length = RSTRING_LEN(input);

  // Get the uncompressed length first
  size_t uncompressed_length;
  bool length_result;

  try {
    length_result = snappy::GetUncompressedLength(compressed_data, compressed_length, &uncompressed_length);
  } catch (const std::exception& e) {
    raise_snappy_error(e.what());
  }

  if (!length_result) {
    raise_snappy_error("Failed to get uncompressed length - data may be corrupted");
  }

  // Allocate buffer for uncompressed data
  char* uncompressed_buffer = new char[uncompressed_length];
  bool uncompress_result;

  try {
    uncompress_result = snappy::RawUncompress(compressed_data, compressed_length, uncompressed_buffer);
  } catch (const std::exception& e) {
    delete[] uncompressed_buffer;
    raise_snappy_error(e.what());
  }

  if (!uncompress_result) {
    delete[] uncompressed_buffer;
    raise_snappy_error("Failed to uncompress data - data may be corrupted");
  }

  VALUE result = rb_str_new(uncompressed_buffer, uncompressed_length);
  delete[] uncompressed_buffer;
  return result;
}

// Snappy.max_compressed_length(source_length) -> integer
static VALUE
rb_snappy_max_compressed_length(VALUE self, VALUE source_length)
{
  Check_Type(source_length, T_FIXNUM);

  long length = NUM2LONG(source_length);
  if (length < 0) {
    rb_raise(rb_eArgError, "source_length must be non-negative");
  }

  size_t max_length = snappy::MaxCompressedLength(length);
  return ULONG2NUM(max_length);
}

// Snappy.uncompressed_length(compressed_data) -> integer
static VALUE
rb_snappy_uncompressed_length(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* compressed_data = RSTRING_PTR(input);
  size_t compressed_length = RSTRING_LEN(input);

  size_t uncompressed_length;
  bool result;

  try {
    result = snappy::GetUncompressedLength(compressed_data, compressed_length, &uncompressed_length);
  } catch (const std::exception& e) {
    raise_snappy_error(e.what());
  }

  if (!result) {
    raise_snappy_error("Failed to get uncompressed length - data may be corrupted");
  }

  return ULONG2NUM(uncompressed_length);
}

// Snappy.valid?(compressed_data) -> true/false
static VALUE
rb_snappy_valid(VALUE self, VALUE input)
{
  Check_Type(input, T_STRING);

  const char* compressed_data = RSTRING_PTR(input);
  size_t compressed_length = RSTRING_LEN(input);

  bool valid;

  try {
    valid = snappy::IsValidCompressedBuffer(compressed_data, compressed_length);
  } catch (const std::exception& e) {
    // If an exception occurs, the data is invalid
    valid = false;
  }

  return valid ? Qtrue : Qfalse;
}

// Initialize the Snappy module
extern "C" void
Init_snappy(void)
{
  rb_mSnappy = rb_define_module("Snappy");
  rb_eSnappyError = rb_define_class_under(rb_mSnappy, "Error", rb_eStandardError);

  // Define module methods (private methods prefixed with underscore)
  rb_define_singleton_method(rb_mSnappy, "_compress",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_compress), 1);
  rb_define_singleton_method(rb_mSnappy, "_uncompress",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_uncompress), 1);
  rb_define_singleton_method(rb_mSnappy, "_raw_compress",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_raw_compress), 1);
  rb_define_singleton_method(rb_mSnappy, "_raw_uncompress",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_raw_uncompress), 1);
  rb_define_singleton_method(rb_mSnappy, "_max_compressed_length",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_max_compressed_length), 1);
  rb_define_singleton_method(rb_mSnappy, "_uncompressed_length",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_uncompressed_length), 1);
  rb_define_singleton_method(rb_mSnappy, "_valid?",
    reinterpret_cast<VALUE(*)(...)>(rb_snappy_valid), 1);
}
