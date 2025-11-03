require 'mkmf'

# Set C++ compiler
CONFIG['CC'] = 'g++'
CONFIG['CXX'] = 'g++'
CONFIG['LDSHARED'] = 'g++ -shared'

# Add Snappy source directory to include path
$INCFLAGS << " -I$(srcdir)/snappy-src"

# Add C++11 standard flag
$CXXFLAGS << " -std=c++11"

# Add optimization flags
$CXXFLAGS << " -O2"

# Add VPATH for source files
$VPATH << "$(srcdir)/snappy-src"

# Source files to compile (without path prefix, since we're using VPATH)
snappy_sources = %w[
  snappy.cc
  snappy-sinksource.cc
  snappy-stubs-internal.cc
  snappy-c.cc
]

# Set the object files list
$objs = snappy_sources.map { |src| src.sub(/\.cc$/, '.o') }
$objs << 'snappy_ext.o'

# Create Makefile
create_makefile('snappy/snappy')
