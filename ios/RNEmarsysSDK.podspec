require 'json'

package = JSON.parse(File.read(File.join(__dir__, '..', 'package.json')))

Pod::Spec.new do |s|
  s.name           = 'RNEmarsysSDK'
  s.version        = package['version']
  s.summary        = package['description']
  s.description    = package['description']
  s.license        = package['license']
  s.author         = package['author']
  s.homepage       = package['homepage']
  s.platforms      = {
    :ios => '17.0'
  }
  s.swift_version  = '5.4'
  s.source         = { git: 'https://github.com/emartech/react-native-emarsys-sdk' }
  s.static_framework = true

  # Swift/Objective-C compatibility
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
  }

  install_modules_dependencies(s)
  s.dependency 'ExpoModulesCore'

  spm_dependency(s,
    url: 'https://github.com/emartech/ios-emarsys-sdk.git',
    requirement: { kind: 'upToNextMinorVersion', minimumVersion: '3.11.0' },
    products: ['EmarsysSDKLibrary']
  )

  s.source_files = '*/**/*.{h,m,mm,swift,hpp,cpp}'
  s.exclude_files = '{test,expo/NotificationService}/**/*'
end
