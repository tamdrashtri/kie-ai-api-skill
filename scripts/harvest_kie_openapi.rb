#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "net/http"
require "set"
require "uri"
require "yaml"

ROOT = File.expand_path(ENV.fetch("KIE_OPENAPI_DIR", Dir.pwd))
SPECS_DIR = File.join(ROOT, "specs")
INDEX_URL = "https://docs.kie.ai/llms.txt"

FileUtils.mkdir_p(SPECS_DIR)

def fetch(url)
  uri = URI(url)
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
    http.open_timeout = 8
    http.read_timeout = 12
    request = Net::HTTP::Get.new(uri)
    request["User-Agent"] = "kie-openapi-harvester"
    http.request(request)
  end
  raise "GET #{url} failed: #{response.code}" unless response.is_a?(Net::HTTPSuccess)

  response.body
end

def slug_for(url)
  URI(url).path.sub(%r{^/}, "").sub(/\.md$/, "").gsub(%r{[^A-Za-z0-9]+}, "-").gsub(/^-|-$/, "")
end

index = fetch(INDEX_URL)
urls = index.scan(%r{https://docs\.kie\.ai/[^\s)]+\.md}).uniq
urls.reject! { |url| URI(url).path.start_with?("/cn/") || URI(url).path == "/cn.md" }

merged = {
  "openapi" => "3.0.1",
  "info" => {
    "title" => "Kie.ai API",
    "version" => Time.now.utc.strftime("%Y-%m-%d"),
    "description" => "Merged from OpenAPI blocks embedded in Kie.ai public docs."
  },
  "servers" => [],
  "security" => [{ "BearerAuth" => [] }],
  "paths" => {},
  "components" => { "schemas" => {}, "securitySchemes" => {} }
}

seen_servers = Set.new
manifest = []

urls.each do |url|
  slug = slug_for(url)
  raw_path = File.join(SPECS_DIR, "#{slug}.yaml")

  spec =
    if File.exist?(raw_path)
      YAML.safe_load(File.read(raw_path), aliases: true)
    else
      markdown = fetch(url)
      match = markdown.match(/## OpenAPI Specification\s*```ya?ml\s*(.*?)```/m)
      next unless match

      YAML.safe_load(match[1], aliases: true).tap do |loaded|
        File.write(raw_path, loaded.to_yaml)
      end
    end
  next unless spec.is_a?(Hash) && spec["paths"].is_a?(Hash)

  (spec["servers"] || []).each do |server|
    next unless server.is_a?(Hash) && server["url"]
    key = server["url"]
    next if seen_servers.include?(key)

    seen_servers.add(key)
    merged["servers"] << server
  end

  (spec.dig("components", "securitySchemes") || {}).each do |name, scheme|
    merged["components"]["securitySchemes"][name] ||= scheme
  end

  rename = {}
  (spec.dig("components", "schemas") || {}).each do |name, schema|
    target = name
    if merged["components"]["schemas"].key?(target) && merged["components"]["schemas"][target] != schema
      target = "#{slug.gsub("-", "_")}_#{name}"
      rename[name] = target
    end
    merged["components"]["schemas"][target] ||= schema
  end

  yaml = spec["paths"].to_yaml
  rename.each do |from, to|
    yaml = yaml.gsub("#/components/schemas/#{from}", "#/components/schemas/#{to}")
  end
  paths = YAML.safe_load(yaml, aliases: true)

  paths.each do |path, methods|
    if merged["paths"].key?(path)
      methods.each do |method, operation|
        merged["paths"][path][method] ||= operation
      end
    else
      merged["paths"][path] = methods
    end
  end

  manifest << {
    "source" => url,
    "file" => raw_path,
    "paths" => spec["paths"].keys,
    "servers" => (spec["servers"] || []).map { |server| server["url"] }.compact
  }

  warn "processed #{manifest.length} specs..." if (manifest.length % 25).zero?
rescue StandardError => e
  warn "skipping #{url}: #{e.message}"
end

merged["servers"] = [{ "url" => "https://api.kie.ai" }] if merged["servers"].empty?
File.write(File.join(ROOT, "kie-ai-openapi.yaml"), merged.to_yaml)
File.write(File.join(ROOT, "manifest.yaml"), manifest.to_yaml)

puts "Fetched #{urls.length} English docs pages"
puts "Extracted #{manifest.length} OpenAPI specs"
puts "Merged #{merged["paths"].length} paths"
puts "Wrote #{File.join(ROOT, "kie-ai-openapi.yaml")}"
