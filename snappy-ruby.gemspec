require_relative 'lib/snappy/version'

Gem::Specification.new do |spec|
  spec.name          = "snappy-ruby"
  spec.version       = Snappy::VERSION
  spec.authors       = ["John Greninger"]
  spec.email         = ["jgreninger@hotmail.com"]

  spec.summary       = %q{Ruby bindings for Google's Snappy compression library}
  spec.description   = %q{Snappy-ruby provides native Ruby bindings for Google's Snappy compression library. The gem bundles the Snappy C++ source code and compiles it as a native extension, providing fast and efficient compression/decompression with a simple Ruby API.}
  spec.homepage      = "https://github.com/jgreninger/snappy-ruby"
  spec.license       = "BSD-3-Clause"
  spec.required_ruby_version = Gem::Requirement.new(">= 2.5.0")

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/jgreninger/snappy-ruby"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.glob("{lib,ext}/**/*") +
               Dir.glob("ext/snappy/snappy-src/**/*") +
               %w[CLAUDE.md]

  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
  spec.extensions    = ["ext/snappy/extconf.rb"]

  # Development dependencies
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rake-compiler", "~> 1.2"
  spec.add_development_dependency "minitest", "~> 5.0"
end
