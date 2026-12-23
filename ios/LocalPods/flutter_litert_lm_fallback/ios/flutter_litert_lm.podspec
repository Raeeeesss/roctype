Pod::Spec.new do |s|
  s.name             = 'flutter_litert_lm'
  s.version          = '0.3.0'
  s.summary          = 'ROC Type iOS fallback shim when LiteRTLM.xcframework is not locally built via Bazel (defers to Apple FoundationModels & ROC Deterministic SGEC).'
  s.homepage         = 'https://roc.type'
  s.license          = { :type => 'Apache-2.0' }
  s.author           = { 'ROC Type' => 'engineering@roc.type' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*.swift'
  s.dependency 'Flutter'
  s.platform         = :ios, '16.0'
  s.swift_version    = '5.0'
end
