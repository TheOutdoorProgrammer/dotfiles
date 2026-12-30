#!/usr/bin/ruby
require "uri"

print_only = ARGV.first == "--print-url"
ARGV.shift if print_only
abort "Usage: viking-url.rb [--print-url] viking://URI [...]" if ARGV.empty?

ARGV.each do |argument|
  abort "Expected a viking:// URI" unless argument.start_with?("viking://")
  file = URI::DEFAULT_PARSER.unescape(argument).sub(%r{\Aviking://~/}, "viking://user/joey/")
  abort "Expected a nonempty Viking path" if file == "viking://"
  parent = file.end_with?("/") ? file : file.rpartition("/").first + "/"
  encode = ->(value) { URI.encode_www_form_component(value).gsub("+", "%20") }
  url = "https://memories.stout.zone/studio/filesystem?upload=false&uri=#{encode.call(parent)}&file=#{encode.call(file)}"
  if print_only
    puts url
  else
    abort "Could not open Viking in Chrome" unless system("/usr/bin/open", "-b", "com.google.Chrome", url)
  end
end
