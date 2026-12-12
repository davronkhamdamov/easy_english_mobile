input, output = ARGV
registrant = File.read(input)

# Match only the generated import block and registration call for the Android ad plugin.
registrant.gsub!(/^#if __has_include\(<google_mobile_ads\/[^>]+>\)\n.*?^#endif\n/m, '')
registrant.gsub!(/^[ \t]*\[FLTGoogleMobileAdsPlugin registerWithRegistrar:.*\n/, '')
abort 'Unable to exclude Google Mobile Ads from the iOS plugin registrant' if registrant.match?(/google_mobile_ads|FLTGoogleMobileAdsPlugin/)

header = File.expand_path('GeneratedPluginRegistrant.h', File.dirname(input))
registrant.sub!('"GeneratedPluginRegistrant.h"', header.inspect)
File.write(output, registrant)
