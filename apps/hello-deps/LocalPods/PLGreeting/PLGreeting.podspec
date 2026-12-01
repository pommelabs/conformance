Pod::Spec.new do |s|
  s.name         = 'PLGreeting'
  s.version      = '1.0.0'
  s.summary      = 'A one-class Objective-C pod for the hello-deps conformance app.'
  s.homepage     = 'https://github.com/pommelabs/conformance'
  s.license      = { :type => 'MIT' }
  s.author       = 'Pomme Labs'
  s.source       = { :git => 'https://github.com/pommelabs/conformance.git', :tag => s.version.to_s }
  s.platform     = :ios, '15.0'
  s.source_files = 'Sources/*.{h,m}'
  s.public_header_files = 'Sources/*.h'
  s.frameworks   = 'Foundation'
end
