require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
	s.name          = "RNEmarsysWrapper"
	s.version       = package['version']
	s.summary       = "RNEmarsysWrapper"
	s.description   = <<-DESC
						RNEmarsysWrapper
						DESC
	s.homepage      = "https://git@github.com/emartech/react-native-emarsys-sdk"
	s.license       = "MIT"
	# s.license     = { :type => "MIT", :file => "FILE_LICENSE" }
	s.author        = { "author" => "author@domain.cn" }
	s.platform      = :ios, "17.0"
	s.source = { :git => "https://git@github.com/emartech/react-native-emarsys-sdk.git",  :tag => "#{s.version}" }
	s.source_files  = "ios/*.{h,m}"
	s.requires_arc  = true
	s.dependency "React", ">= 0.75.0"

	spm_dependency(s,
		url: "https://github.com/emartech/ios-emarsys-sdk.git",
		requirement: { kind: "upToNextMinorVersion", minimumVersion: "3.11.0" },
		products: ["EmarsysSDKLibrary"]
	)

end
