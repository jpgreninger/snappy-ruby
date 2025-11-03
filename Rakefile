require "bundler/gem_tasks"
require "rake/testtask"
require "rake/extensiontask"

# Define the extension task
Rake::ExtensionTask.new("snappy") do |ext|
  ext.lib_dir = "lib/snappy"
  ext.ext_dir = "ext/snappy"
end

# Define the test task
Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/test_*.rb"]
  t.verbose = true
end

# Make sure to compile before testing
task :test => :compile

# Default task
task :default => [:compile, :test]

# Clean tasks
require 'rake/clean'
CLEAN.include('ext/**/*.o', 'ext/**/*.so', 'ext/**/*.bundle', 'lib/**/*.so', 'lib/**/*.bundle')
CLOBBER.include('ext/**/Makefile', 'ext/**/mkmf.log', 'pkg')
