Pod::Spec.new do |s|
  s.name             = 'SwiftFlutterBloc'
  s.version          = '0.1.0'
  s.summary          = 'Flutter-like Bloc/Cubit for SwiftUI.'
  s.description      = <<-DESC
Flutter-style Bloc and Cubit for SwiftUI with BlocProvider, BlocBuilder,
BlocListener, BlocConsumer, BlocSelector, context.read/watch,
RepositoryProvider, and an Observer API.
  DESC
  s.homepage         = 'https://github.com/<your-username>/SwiftFlutterBloc'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Your Name' => '<your-email>' }
  s.source           = { :git => 'https://github.com/<your-username>/SwiftFlutterBloc.git', :tag => s.version }
  s.platform     = :ios, '16.0'
  s.ios.deployment_target = '16.0'
  s.macos.deployment_target = '13.0'
  s.swift_versions = ['5.9', '5.10']
  s.source_files = 'Sources/SwiftFlutterBloc/**/*.{swift}'
  s.requires_arc = true
end
