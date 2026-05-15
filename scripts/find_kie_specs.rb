#!/usr/bin/env ruby
# frozen_string_literal: true

require "yaml"

query = ARGV.join(" ").downcase
if query.empty?
  warn "Usage: find_kie_specs.rb <search terms>"
  exit 1
end

openapi_dir = ENV.fetch("KIE_OPENAPI_DIR", File.join(Dir.home, ".kie-ai-openapi"))
manifest_path = ENV.fetch("KIE_OPENAPI_MANIFEST", File.join(openapi_dir, "manifest.yaml"))
unless File.exist?(manifest_path)
  warn "Missing manifest: #{manifest_path}"
  warn "Run scripts/harvest_kie_openapi.rb or scripts/setup_ocli_profile.sh first."
  exit 1
end

manifest = YAML.load_file(manifest_path)

matches = manifest.select do |entry|
  haystack = [
    entry["source"],
    entry["file"],
    Array(entry["paths"]).join(" "),
    Array(entry["servers"]).join(" ")
  ].join(" ").downcase
  query.split.all? { |term| haystack.include?(term) }
end

matches.first(25).each do |entry|
  puts entry["file"]
  puts "  source: #{entry["source"]}"
  puts "  paths: #{Array(entry["paths"]).join(", ")}"
end

warn "No matching specs found." if matches.empty?
