#!/usr/bin/env ruby

$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/xcodeproj-1.27.0/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/nanaimo-0.4.0/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/claide-1.1.0/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/colored2-3.1.2/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/CFPropertyList-3.0.9/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("../tools/gems/gems/atomos-0.1.3/lib", __dir__))

require "xcodeproj"
require "fileutils"
require "pathname"

ROOT = File.expand_path("..", __dir__)
PROJECT_PATH = File.join(ROOT, "IZANOApp.xcodeproj")
APP_DIR = File.join(ROOT, "IZANOApp")
TESTS_DIR = File.join(ROOT, "IZANOAppTests")

def relative_to_root(path)
  Pathname.new(path).relative_path_from(Pathname.new(ROOT)).to_s
end

def add_group_files(project, parent_group, base_path, target: nil, include_resources: false)
  entries = Dir.children(base_path).sort
  entries.each do |entry|
    next if entry.start_with?(".")
    absolute = File.join(base_path, entry)
    if File.directory?(absolute)
      if include_resources && entry == "Resources"
        next
      else
        subgroup = parent_group.find_subpath(entry, true)
        subgroup.set_source_tree("<group>")
        add_group_files(project, subgroup, absolute, target: target, include_resources: include_resources)
      end
    elsif File.extname(entry) == ".swift"
      file_ref = parent_group.new_file(relative_to_root(absolute))
      target.add_file_references([file_ref]) if target
    elsif include_resources && [".json", ".svg"].include?(File.extname(entry))
      parent_group.new_file(relative_to_root(absolute))
    end
  end
end

FileUtils.rm_rf(PROJECT_PATH)

project = Xcodeproj::Project.new(PROJECT_PATH)
project.root_object.attributes["LastSwiftUpdateCheck"] = "2600"
project.root_object.attributes["LastUpgradeCheck"] = "2600"

app_target = project.new_target(:application, "IZANOApp", :osx, "14.0")
tests_target = project.new_target(:unit_test_bundle, "IZANOAppTests", :osx, "14.0")
tests_target.add_dependency(app_target)

app_group = project.main_group.find_subpath("IZANOApp", true)
app_group.set_source_tree("<group>")
tests_group = project.main_group.find_subpath("IZANOAppTests", true)
tests_group.set_source_tree("<group>")

add_group_files(project, app_group, APP_DIR, target: app_target, include_resources: true)
add_group_files(project, tests_group, TESTS_DIR, target: tests_target)

resources_ref = app_group.new_reference("IZANOApp/Data/Resources", :group)
app_target.resources_build_phase.add_file_reference(resources_ref) if resources_ref
tests_target.resources_build_phase.add_file_reference(resources_ref) if resources_ref

[app_target, tests_target].each do |target|
  target.build_configurations.each do |config|
    config.build_settings["SWIFT_VERSION"] = "6.0"
    config.build_settings["MACOSX_DEPLOYMENT_TARGET"] = "14.0"
    config.build_settings["CLANG_ENABLE_MODULES"] = "YES"
    config.build_settings["ENABLE_APP_SANDBOX"] = "YES" if target == app_target
    config.build_settings["CODE_SIGN_STYLE"] = "Automatic"
    config.build_settings["GENERATE_INFOPLIST_FILE"] = "YES"
    config.build_settings["ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS"] = "NO"
  end
end

app_target.build_configurations.each do |config|
  config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.izano.IZANOApp"
  config.build_settings["PRODUCT_NAME"] = "IZANOApp"
  config.build_settings["CODE_SIGN_ENTITLEMENTS"] = "IZANOApp/IZANOApp.entitlements"
  config.build_settings["INFOPLIST_KEY_CFBundleDisplayName"] = "IZANOApp"
  config.build_settings["INFOPLIST_KEY_LSApplicationCategoryType"] = "public.app-category.education"
  config.build_settings["INFOPLIST_KEY_NSHumanReadableCopyright"] = "Metodo IZANO"
  config.build_settings["OTHER_LDFLAGS"] = "$(inherited)"
end

tests_target.build_configurations.each do |config|
  config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.izano.IZANOAppTests"
  config.build_settings["PRODUCT_NAME"] = "IZANOAppTests"
  config.build_settings["TEST_HOST"] = "$(BUILT_PRODUCTS_DIR)/IZANOApp.app/Contents/MacOS/IZANOApp"
  config.build_settings["BUNDLE_LOADER"] = "$(TEST_HOST)"
  config.build_settings["TEST_TARGET_NAME"] = "IZANOApp"
  config.build_settings["LD_RUNPATH_SEARCH_PATHS"] = "$(inherited) @executable_path/../Frameworks @loader_path/../Frameworks"
end

project.save

scheme_dir = File.join(PROJECT_PATH, "xcshareddata", "xcschemes")
FileUtils.mkdir_p(scheme_dir)
scheme_path = File.join(scheme_dir, "IZANOApp.xcscheme")

scheme_xml = <<~XML
  <?xml version="1.0" encoding="UTF-8"?>
  <Scheme
     LastUpgradeVersion = "2600"
     version = "1.7">
     <BuildAction
        parallelizeBuildables = "YES"
        buildImplicitDependencies = "YES">
        <BuildActionEntries>
           <BuildActionEntry
              buildForTesting = "YES"
              buildForRunning = "YES"
              buildForProfiling = "YES"
              buildForArchiving = "YES"
              buildForAnalyzing = "YES">
              <BuildableReference
                 BuildableIdentifier = "primary"
                 BlueprintIdentifier = "#{app_target.uuid}"
                 BuildableName = "IZANOApp.app"
                 BlueprintName = "IZANOApp"
                 ReferencedContainer = "container:IZANOApp.xcodeproj">
              </BuildableReference>
           </BuildActionEntry>
           <BuildActionEntry
              buildForTesting = "YES"
              buildForRunning = "NO"
              buildForProfiling = "NO"
              buildForArchiving = "NO"
              buildForAnalyzing = "YES">
              <BuildableReference
                 BuildableIdentifier = "primary"
                 BlueprintIdentifier = "#{tests_target.uuid}"
                 BuildableName = "IZANOAppTests.xctest"
                 BlueprintName = "IZANOAppTests"
                 ReferencedContainer = "container:IZANOApp.xcodeproj">
              </BuildableReference>
           </BuildActionEntry>
        </BuildActionEntries>
     </BuildAction>
     <TestAction
        buildConfiguration = "Debug"
        selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
        selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
        shouldUseLaunchSchemeArgsEnv = "YES">
        <Testables>
           <TestableReference
              skipped = "NO">
              <BuildableReference
                 BuildableIdentifier = "primary"
                 BlueprintIdentifier = "#{tests_target.uuid}"
                 BuildableName = "IZANOAppTests.xctest"
                 BlueprintName = "IZANOAppTests"
                 ReferencedContainer = "container:IZANOApp.xcodeproj">
              </BuildableReference>
           </TestableReference>
        </Testables>
     </TestAction>
     <LaunchAction
        buildConfiguration = "Debug"
        selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
        selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
        launchStyle = "0"
        useCustomWorkingDirectory = "NO"
        ignoresPersistentStateOnLaunch = "NO"
        debugDocumentVersioning = "YES"
        debugServiceExtension = "internal"
        allowLocationSimulation = "YES">
        <BuildableProductRunnable
           runnableDebuggingMode = "0">
           <BuildableReference
              BuildableIdentifier = "primary"
              BlueprintIdentifier = "#{app_target.uuid}"
              BuildableName = "IZANOApp.app"
              BlueprintName = "IZANOApp"
              ReferencedContainer = "container:IZANOApp.xcodeproj">
           </BuildableReference>
        </BuildableProductRunnable>
     </LaunchAction>
     <ProfileAction
        buildConfiguration = "Release"
        shouldUseLaunchSchemeArgsEnv = "YES"
        savedToolIdentifier = ""
        useCustomWorkingDirectory = "NO"
        debugDocumentVersioning = "YES">
        <BuildableProductRunnable
           runnableDebuggingMode = "0">
           <BuildableReference
              BuildableIdentifier = "primary"
              BlueprintIdentifier = "#{app_target.uuid}"
              BuildableName = "IZANOApp.app"
              BlueprintName = "IZANOApp"
              ReferencedContainer = "container:IZANOApp.xcodeproj">
           </BuildableReference>
        </BuildableProductRunnable>
     </ProfileAction>
     <AnalyzeAction
        buildConfiguration = "Debug">
     </AnalyzeAction>
     <ArchiveAction
        buildConfiguration = "Release"
        revealArchiveInOrganizer = "YES">
     </ArchiveAction>
  </Scheme>
XML

File.write(scheme_path, scheme_xml)
