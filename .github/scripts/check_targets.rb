# frozen_string_literal: true

require 'rubocop'

candidate_path, candidate_version, config_path, ruby_target = ARGV
shared_gem = Gem.loaded_specs.fetch('theforeman-rubocop')
actual_path = File.realpath(shared_gem.full_gem_path)
expected_path = File.realpath(candidate_path)
abort "Expected theforeman-rubocop at #{expected_path}, got #{actual_path}" unless actual_path == expected_path
abort "Expected theforeman-rubocop #{candidate_version}, got #{shared_gem.version}" unless shared_gem.version.to_s == candidate_version

config = RuboCop::ConfigLoader.load_file(config_path)
abort "Expected Ruby #{ruby_target}, got #{config.target_ruby_version}" unless config.target_ruby_version == Float(ruby_target)

rails_target = config.for_all_cops.fetch('TargetRailsVersion')
abort "Expected Rails 7.0, got #{rails_target}" unless rails_target == 7.0

puts "theforeman-rubocop #{shared_gem.version}, Ruby target #{config.target_ruby_version}, Rails target #{rails_target}"
