# frozen_string_literal: true

require 'minitest/autorun'
require 'rubocop'
require_relative '../../../../lib/rubocop/cop/foreman/gettext_interpolation'

# Tests the shared gettext interpolation cop.
class GettextInterpolationTest < Minitest::Test
  COP = RuboCop::Cop::Foreman::GettextInterpolation

  def test_flags_interpolation_in_runtime_translation
    assert_offense("_(\"Invalid value: \#{value}\")")
  end

  def test_flags_interpolation_in_extraction_marker
    assert_offense("N_(\"Invalid value: \#{value}\")")
  end

  def test_flags_interpolation_in_both_plural_messages
    assert_offense("n_(\"One \#{value}\", \"Many \#{value}\", count)", count: 2)
  end

  def test_flags_interpolation_in_namespaced_translation
    assert_offense("s_(\"Invalid value: \#{value}\")")
  end

  def test_flags_interpolation_in_plural_namespaced_messages
    assert_offense("ns_(\"One \#{value}\", \"Many \#{value}\", count)", count: 2)
  end

  def test_accepts_literal_translation_with_formatting
    assert_no_offense('_("Invalid value: %s") % value')
  end

  def test_accepts_concatenated_literal_translation
    assert_no_offense('_("plain" " continued")')
  end

  def test_ignores_interpolation_in_plural_count_argument
    assert_no_offense("n_('One item', 'Many items', \"\#{count}\")")
  end

  def test_ignores_interpolation_outside_gettext_calls
    assert_no_offense("message(\"Invalid value: \#{value}\")")
  end

  private

  def assert_offense(source, count: 1)
    offenses = investigate(source)
    assert_equal count, offenses.length
    assert_equal COP::MSG, offenses.first.message
  end

  def assert_no_offense(source)
    assert_empty investigate(source)
  end

  def investigate(source)
    processed_source = RuboCop::ProcessedSource.new(source, 3.0)
    config = RuboCop::Config.new({ 'AllCops' => { 'TargetRubyVersion' => 3.0 } }, '/tmp/.rubocop.yml')
    cop = COP.new(config)
    RuboCop::Cop::Commissioner.new([cop]).investigate(processed_source).offenses
  end
end
