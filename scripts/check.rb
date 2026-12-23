#!/usr/bin/env ruby
# Checks what `claude plugin validate` lets through: marketplace entries that point
# nowhere or drift from plugin.json, unreadable frontmatter, missing reference files.
# Run from anywhere: ruby scripts/check.rb
Encoding.default_external = Encoding::UTF_8
require "json"
require "yaml"

Dir.chdir(File.expand_path("..", __dir__))
bad = []
plugins = JSON.parse(File.read(".claude-plugin/marketplace.json"))["plugins"]

plugins.each do |entry|
  manifest = File.join(entry["source"], ".claude-plugin/plugin.json")
  next bad << "#{entry["name"]}: #{manifest} not found" unless File.exist?(manifest)
  plugin = JSON.parse(File.read(manifest))
  %w[name description version].each do |key|
    bad << "#{entry["name"]}: #{key} differs between marketplace.json and plugin.json" if entry[key] != plugin[key]
  end
end
listed = plugins.map { |p| File.basename(p["source"]) }
(Dir.children("plugins").reject { |d| d.start_with?(".") } - listed).each { |d| bad << "plugins/#{d}: not in marketplace.json" }

definitions = Dir["plugins/*/agents/*.md"] + Dir["plugins/*/skills/*/SKILL.md"]
definitions.each do |file|
  expected = file.end_with?("SKILL.md") ? File.basename(File.dirname(file)) : File.basename(file, ".md")
  front = begin
    YAML.safe_load(File.read(file)[/\A---\n(.*?)\n---\n/m, 1].to_s)
  rescue Psych::SyntaxError => e
    bad << "#{file}: frontmatter: #{e.message}"
    next
  end
  next bad << "#{file}: no frontmatter" unless front.is_a?(Hash)
  bad << "#{file}: name is #{front["name"].inspect}, expected #{expected}" if front["name"] != expected
  bad << "#{file}: no description" if front["description"].to_s.strip.empty?
end

Dir["plugins/**/*.md"].each do |file|
  File.read(file).scan(%r{references/[\w.-]+\.md}).uniq.each do |ref|
    bad << "#{file}: #{ref} not found" unless File.exist?(File.join(File.dirname(file), ref))
  end
end

puts bad.empty? ? "ok: #{plugins.size} plugins, #{definitions.size} definitions" : bad
exit bad.empty?
