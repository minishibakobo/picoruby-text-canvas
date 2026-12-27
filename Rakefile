require "digest"

VM_INPUTS = Dir["build_config/host.rb", "pico.lock"].sort
VM = ".pico/picoruby/build/host/bin/picoruby"
VM_STAMP = ".pico/inputs"

task default: :test

desc "Build the PicoRuby VM of build_config/host.rb into .pico/ when the content of its inputs changed"
task :build do
  inputs = Digest::SHA256.hexdigest(VM_INPUTS.map { |file| "#{file}\n#{File.read(file)}" }.join)
  next if File.exist?(VM) && File.exist?(VM_STAMP) && File.read(VM_STAMP) == inputs
  sh "pico", "build"
  File.open(VM_STAMP, "w") { |file| file.write(inputs) }
end

desc "Run test/ on that VM (FILTER=<file substring>)"
task test: :build do
  sh "pico", "test", *[ENV["FILTER"]].compact
end
