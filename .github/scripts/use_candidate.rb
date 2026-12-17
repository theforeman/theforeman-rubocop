# frozen_string_literal: true

gemfile, candidate = ARGV
candidate = File.realpath(candidate)
declaration = /^([ \t]*gem ['"]theforeman-rubocop['"]),[ \t]*['"]~> 0\.[^'"]+['"]/
contents = File.read(gemfile)
abort "Expected one theforeman-rubocop declaration in #{gemfile}" unless contents.scan(declaration).size == 1

contents.sub!(declaration) { "#{Regexp.last_match(1)}, path: #{candidate.inspect}" }
File.write(gemfile, contents)
