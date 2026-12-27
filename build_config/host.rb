load File.join(MRUBY_ROOT, "build_config", "default.rb")
MRuby.targets["host"].instance_eval do
  gem core: "picoruby-vram"
  gem github: "minishibakobo/picoruby-phomemo-thermal-printer", checksum_hash: "0cffb0f8a4e4fdb1a827c307c0b4e71c89da88ed" do |spec|
    spec.dependencies.reject! { |dependency| dependency[:gem] == "picoruby-ble" }
    spec.rbfiles.reject! { |file| File.basename(file) == "transport.rb" }
  end
end
