load File.join(MRUBY_ROOT, "build_config", "default.rb")
MRuby.targets["host"].instance_eval do
  gem core: "picoruby-vram"
  gem github: "minishibakobo/picoruby-phomemo-thermal-printer", checksum_hash: "8878353f166ad1929e7b1d492e8c59c84f2f3496" do |spec|
    spec.dependencies.reject! { |dependency| dependency[:gem] == "picoruby-ble" }
    spec.rbfiles.reject! { |file| File.basename(file) == "transport.rb" }
  end
end
