# Host test: every default macOS version Darling advertises is the same release.
# usage: ruby tests/os-version-agree.rb [REPO_ROOT [EMULATION_CMAKELISTS]]
# Sources checked (five values from four sources):
#   - kern.osproductversion (DARLING_DEFAULT_OS_PRODUCT_VERSION in the xnu
#     submodule), which libxpc's _availability_version_check, Gestalt and every
#     `#available` / __builtin_available check read;
#   - SystemVersion.plist ProductVersion and ProductUserVisibleVersion, which
#     sw_vers, CoreFoundation and NSProcessInfo read;
#   - the launcher's DARLING_DEFAULT_OS_VERSION, and that every place in
#     startup/darling.c that writes or prints the default uses it instead of
#     a quoted version literal;
#   - the system_profiler fallback.
# If they differ, applications that consult different sources disagree about
# which OS they run on.
root = ARGV.fetch(0, File.expand_path('..', __dir__))
cmake = ARGV.fetch(1, "#{root}/src/external/xnu/darling/src/libsystem_kernel/emulation/CMakeLists.txt")
launcher = "#{root}/src/startup/darling.c"

def grab(path, pattern, what)
  abort "#{path} missing" unless File.exist?(path)
  File.read(path)[pattern, 1] or abort "#{what} not found in #{path}"
end

found = {
  'kern.osproductversion default (xnu CMakeLists.txt)' =>
    grab(cmake, /set\(DARLING_DEFAULT_OS_PRODUCT_VERSION "([\d.]+)"/, 'DARLING_DEFAULT_OS_PRODUCT_VERSION'),
  'SystemVersion.plist ProductVersion' =>
    grab("#{root}/src/frameworks/CoreServices/SystemVersion.plist",
         %r{<key>ProductVersion</key>\s*<string>([\d.]+)</string>}, 'ProductVersion'),
  'SystemVersion.plist ProductUserVisibleVersion' =>
    grab("#{root}/src/frameworks/CoreServices/SystemVersion.plist",
         %r{<key>ProductUserVisibleVersion</key>\s*<string>([\d.]+)</string>}, 'ProductUserVisibleVersion'),
  'darling launcher DARLING_DEFAULT_OS_VERSION' =>
    grab(launcher, /#define DARLING_DEFAULT_OS_VERSION "([\d.]+)"/, 'DARLING_DEFAULT_OS_VERSION'),
  'system_profiler fallback' =>
    grab("#{root}/src/tools/system_profiler.c", /const char \*prod_vers = "([\d.]+)";/, 'prod_vers'),
}
found.each { |name, v| puts format('%-52s %s', name, v) }
failures = []
failures << 'default macOS versions disagree' unless found.values.uniq.size == 1

# The launcher must not carry its own copy of the default.
code = File.read(launcher)
calls = []
code.scan(/writeSystemVersionPlist\(/) do
  start = Regexp.last_match.end(0)
  next if code[0...Regexp.last_match.begin(0)].end_with?('bool ') # the definition
  depth = 1
  i = start
  while depth > 0
    depth += 1 if code[i] == '('
    depth -= 1 if code[i] == ')'
    i += 1
  end
  calls << code[start...(i - 1)].split(',').map(&:strip)
end
calls.each do |args|
  next if args[1] =~ /\A[A-Za-z_]\w*\z/ && args[1] !~ /\A["']/
  failures << "writeSystemVersionPlist is passed #{args[1].inspect}, not an identifier or DARLING_DEFAULT_OS_VERSION"
end
from_default = calls.count { |args| args[1] == 'DARLING_DEFAULT_OS_VERSION' }
failures << "expected writeSystemVersionPlist to use DARLING_DEFAULT_OS_VERSION twice (new prefix, os-version reset), found #{from_default}" unless from_default == 2
failures << 'os-version get must fall back to DARLING_DEFAULT_OS_VERSION' unless code =~ /cur \? cur : DARLING_DEFAULT_OS_VERSION\)/
code.scan(/printf\("[^"\n]*default \([^"\n]*"[^;]*;/).each do |line|
  failures << "os-version reset message hard-codes a version: #{line}" if line =~ /default \(\d/
end

abort "FAIL: #{failures.join('; ')}" unless failures.empty?
puts "PASS: all default macOS versions are #{found.values.first}"
